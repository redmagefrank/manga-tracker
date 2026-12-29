// English Wikipedia volume lists: the most complete public source for English release
// dates and ISBNs, including announced upcoming volumes. The API allows browser calls
// with origin=*.

import {
  matchKey,
  searchNames,
  wikiEditions,
  wikiTitleMatches,
  type ParsedOmnibus,
  type ParsedVolume,
} from './volume-parse.ts';

const API = 'https://en.wikipedia.org/w/api.php';

// Wikimedia refuses requests without a descriptive user agent. Browsers send their own and
// let scripts add Api-User-Agent; the phone app and the server job send User-Agent too.
const AGENT = 'MangaTracker/1.0 (personal manga collection tracker)';
const inBrowser = typeof (globalThis as { document?: unknown }).document !== 'undefined';

async function api<T>(params: Record<string, string>): Promise<T> {
  const res = await fetch(
    `${API}?${new URLSearchParams({ origin: '*', format: 'json', formatversion: '2', ...params })}`,
    { headers: inBrowser ? { 'Api-User-Agent': AGENT } : { 'Api-User-Agent': AGENT, 'User-Agent': AGENT } },
  );
  if (!res.ok) throw new Error(`Wikipedia request failed (${res.status})`);
  return res.json();
}

async function search(q: string): Promise<string[]> {
  const r = await api<{ query?: { search: { title: string }[] } }>({
    action: 'query',
    list: 'search',
    srsearch: q,
    srlimit: '8',
  });
  return r.query?.search.map((s) => s.title) ?? [];
}

/** An article's text, and its title after redirects; empty when there is no such article. */
async function article(title: string): Promise<{ title: string; text: string }> {
  const r = await api<{ parse?: { title?: string; wikitext: string } }>({
    action: 'parse',
    page: title,
    prop: 'wikitext',
    redirects: '1',
  });
  return { title: r.parse?.title ?? title, text: r.parse?.wikitext ?? '' };
}

const wikitext = async (title: string): Promise<string> => (await article(title)).text;

/** Other parts of a split list, e.g. "List of One Piece chapters (1–186)", "(187–388)". */
async function listParts(title: string): Promise<string[]> {
  const base = title.replace(/\s*\(.*\)$/, '');
  const r = await api<{ query?: { allpages: { title: string }[] } }>({
    action: 'query',
    list: 'allpages',
    apprefix: base,
    apfilterredir: 'nonredirects',
    aplimit: '50',
  });
  const parts = (r.query?.allpages ?? []).map((p) => p.title).filter((t) => t === base || t.startsWith(`${base} (`));
  return parts.length ? parts : [title];
}

/**
 * Finds the series' volume list on Wikipedia and returns its English volumes and omnibuses.
 * Tries "List of … chapters/volumes" articles first, then the series' own article.
 * Returns empty lists when nothing matches, and sets `failed` when Wikipedia couldn't be
 * reached (so a refresh doesn't replace good data with weaker sources'); never throws.
 */
export type WikiEditions = {
  volumes: ParsedVolume[];
  omnibuses: ParsedOmnibus[];
  /** Volumes the list says came out in English only as ebooks. */
  digital?: number[];
  failed?: boolean;
};

export async function wikipediaVolumes(names: string[]): Promise<WikiEditions> {
  try {
    const queries = searchNames(names, 3);
    const lists: string[] = [];
    const articles: string[] = [];
    // Lists about a related work, which can hold this series in a section of its own
    // (Godchild is in "List of Earl Cain chapters"): tried last, by section name only.
    const related: string[] = [];
    for (const q of queries) {
      for (const t of await search(`List of ${q} chapters`)) {
        if (!wikiTitleMatches(t, names)) {
          if (/^List of .+ (chapters|volumes)$/i.test(t) && !related.includes(t)) related.push(t);
          continue;
        }
        if (/^List of /i.test(t)) {
          if (/(chapters|volumes)( \(.*\))?$/i.test(t) && !lists.includes(t)) lists.push(t);
        } else if (!articles.includes(t)) articles.push(t);
      }
      if (lists.length) break;
    }
    // Prefer the list whose subject is the series' own name over a shorter, broader one.
    lists.sort((a, b) => matchKey(b).length - matchKey(a).length);
    for (const list of lists.slice(0, 2)) {
      const parts = await listParts(list);
      const texts = await Promise.all(parts.slice(0, 15).map(wikitext));
      const eds = wikiEditions(texts.join('\n'), names);
      if (eds.volumes.length || eds.omnibuses.length || eds.digital.length) return eds;
    }
    for (const title of articles.slice(0, 2)) {
      const eds = wikiEditions(await wikitext(title), names);
      if (eds.volumes.length || eds.omnibuses.length || eds.digital.length) return eds;
    }
    // The search above asks for a list, and often leaves out the series' own article: for "List of
    // Moriarty the Patriot chapters" it gives Professor Moriarty, and for "Barrage" the artillery
    // one, not "Barrage (manga)". So the article is asked for by name too.
    if (!articles.length)
      for (const title of queries.slice(0, 2).flatMap((q) => [`${q} (manga)`, q])) {
        const found = await article(title);
        if (!found.text) continue;
        // A bare name that leads to another article (a spin-off's to its parent series) is read by
        // section name only, so the parent's volumes aren't taken for this series'. "Pluto (manga)"
        // leads to an article under its longer name, and is this series' all the same.
        const elsewhere = !title.endsWith(' (manga)') && !wikiTitleMatches(found.title, names);
        const eds = wikiEditions(found.text, names, elsewhere);
        if (eds.volumes.length || eds.omnibuses.length || eds.digital.length) return eds;
      }
    for (const list of related.slice(0, 3)) {
      const eds = wikiEditions(await wikitext(list), names, true);
      if (eds.volumes.length || eds.omnibuses.length || eds.digital.length) return eds;
    }
  } catch {
    // Wikipedia couldn't be reached; the other sources still apply.
    return { volumes: [], omnibuses: [], failed: true };
  }
  return { volumes: [], omnibuses: [] };
}
