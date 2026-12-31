// Yen Press gives its ebooks numbers like its paperbacks', often the very next one, and the cover
// sites can have a picture for both. Its own title pages say which is which. Its sitemap lists
// every title; the server job reads the pages a few at a time (mode "isbn-check"). Server only.

const SITEMAP = 'https://yenpress.com/sitemap.xml';

export type YenKind = 'print' | 'ebook' | 'novel';

/** ISBN blocks only Yen Press uses (978-1-9753, 979-8-8554). It has others inside Hachette's. */
export const YEN_ISBN = /^(?:97819753|97988554)/;

/** The titles in its sitemap: ISBN and address. A novel's address says so ("...-vol-5-light-novel"). */
export function yenTitles(sitemap: string): { isbn: string; path: string; novel: boolean }[] {
  const out = new Map<string, string>();
  for (const [, path, isbn] of sitemap.matchAll(/https:\/\/yenpress\.com(\/titles\/(97[89]\d{10})[^\s<]*)/g))
    out.set(isbn, path);
  return [...out].map(([isbn, path]) => ({ isbn, path, novel: /-novel(?:(?:-vol|-volume|-omnibus)?-\d+|-version)?$/.test(path) && !/graphic-novel/.test(path) }));
}

/** The ISBNs on a title's page. The page has one block of details for the ebook and one for the paper book.
 *  Yen On is its novel imprint: some of those addresses don't say "novel". */
export function yenPage(html: string): { isbn: string; kind: YenKind }[] {
  const out: { isbn: string; kind: YenKind }[] = [];
  for (const [, label, block] of html.matchAll(/<!-- (Digital|Main) -->([\s\S]*?)(?=<!-- (?:Digital|Main) -->|$)/g)) {
    const isbn = block.match(/>ISBN<\/span>\s*<p[^>]*>\s*(97[89]\d{10})\s*</)?.[1];
    // Only paper has a size: a block without one isn't taken for a paper book's.
    if (isbn && />Imprint<\/span>\s*<p[^>]*>\s*Yen On\s*</.test(block)) out.push({ isbn, kind: 'novel' });
    else if (isbn && label === 'Digital') out.push({ isbn, kind: 'ebook' });
    else if (isbn && />Trim Size</.test(block)) out.push({ isbn, kind: 'print' });
  }
  // One number for both says nothing.
  return out.filter((b) => !out.some((o) => o.isbn === b.isbn && o.kind !== b.kind));
}

async function get(url: string): Promise<string | null> {
  const res = await fetch(url, { signal: AbortSignal.timeout(20e3) });
  if (res.ok) return await res.text();
  await res.body?.cancel();
  if (res.status === 404) return null;
  throw new Error(`Yen Press said ${res.status}`);
}

export const yenSitemap = () => get(SITEMAP);
export const yenTitlePage = (path: string) => get(`https://yenpress.com${path}`);
