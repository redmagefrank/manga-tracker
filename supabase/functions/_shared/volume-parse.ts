// Turns book listings (Google Books) into a clean list of English volumes for one series.
// Pure functions with no imports beyond titles.ts helpers duplicated here, so Node tests run them directly.

export type BookListing = {
  title: string;
  subtitle?: string | null;
  language?: string | null;
  publisher?: string | null;
  authors?: string[];
  publishedDate?: string | null; // "2024", "2024-05" or "2024-05-14"
  /** A full publishedDate that stands for its month: the last day of a month still to come. */
  approximateDate?: boolean;
  isbn13?: string | null;
  thumbnail?: string | null;
  /** The catalogue it came from. */
  source?: string;
};

export type ParsedVolume = {
  number: number;
  releaseDate: string | null; // full ISO date, or null when only "released" is known
  approximateDate: boolean; // true when the source gave only a year or month
  isbn: string | null;
  coverUrl: string | null;
  inferred: boolean; // true when the volume was missing from the listings but lies below a known released volume
};

const SPECIAL_EDITION =
  /\b(box ?set|omnibus|strategy guide|game guide|player'?s guide|official (?:strategy |game |collector'?s )?guide|walkthrough|prima|bradygames|hyrule historia|encyclopa?edia|arts? (?:and|&) artifacts|art of|creating a champion|\d+-in-\d+|collector'?s|deluxe|complete collection|light novel|novel|artbook|art book|fanbook|guidebook|coloring|anthology|official guide|anniversary|limited edition|variant cover|special edition|black edition|all[- ]in[- ]one|vols?\.?\s*\d+\s*[-–&]\s*\d+)\b/i;
// "Vol. 3", "Volume 03", "Book 3", "#3"
const VOLUME_KEYWORD = /[,:;]?\s*\b(?:vol(?:ume)?\.?|book|#)\s*0*(\d{1,3})(?!\d)/i;
// "Title 07", "Title 15 (Manga)"
const TRAILING_NUMBER = /^(.*?\D)\s+0*(\d{1,3})\s*(?:\((?:manga|graphic novel|comic)\))?\s*$/i;
// Words publishers add around the series name: "(Manga)", "Manga", "The Manga"
const NAME_NOISE = /\s*\((?:manga|graphic novel|comic)\)|\s+(?:the\s+)?manga$/gi;

// English-language ISBN ranges: 978-0, 978-1 and 979-8.
export const ENGLISH_ISBN = /^(?:9780|9781|9798)/;

function norm(s: string): string {
  return (
    s
      .normalize('NFKC')
      .normalize('NFD')
      .replace(/[\u0300-\u036f]/g, '')
      .toLowerCase()
      .replace(/['’‘`]/g, '')
      .replace(/&/g, ' and ')
      // "+" is part of some names: .hack//G.U.+ is not .hack//G.U., +Anima is not Anima.
      .replace(/\+/g, ' plus ')
      .replace(/[^\p{L}\p{N}]+/gu, ' ')
      .replace(/\s+/g, ' ')
      .trim()
  );
}

/** Normalized series-name key used for matching listings, ignoring "The" and "(Manga)". */
export function nameKey(s: string): string {
  return (
    norm(s.replace(NAME_NOISE, ' '))
      .replace(/\bmanga$/, '')
      .replace(/^the /, '')
      // Brand names publishers put in front ("Disney Twisted-Wonderland", "Marvel's ...").
      .replace(/^(?:disneys?|marvels?) (?=\S)/, '')
      .trim()
  );
}

/**
 * A test for special-edition words ("anthology", "novel", ...) that ignores the words
 * which are part of the series' own name, so "Twisted-Wonderland: The Manga - Anthology"
 * isn't thrown out as an anthology of some other series.
 */
export function editionFilter(re: RegExp, seriesTitles: string[]): (s: string) => boolean {
  const all = new RegExp(re.source, re.flags.includes('g') ? re.flags : `${re.flags}g`);
  const own = new Set(seriesTitles.flatMap((t) => (t.match(all) ?? []).map((m) => m.toLowerCase())));
  if (!own.size) return (s) => re.test(s);
  return (s) => re.test(s.replace(all, (m) => (own.has(m.toLowerCase()) ? ' ' : m)));
}

/**
 * Key that ignores spacing and punctuation, so "YuYu Hakusho", "Yu Yu Hakusho" and
 * "Yu-Yu Hakusho" match. Publishers and catalogues often space a name differently
 * from AniList.
 */
export function matchKey(s: string): string {
  return nameKey(s).replace(/ /g, '');
}

/** "Main name: Subtitle" or "Main name - Subtitle". */
const SUBTITLE_SPLIT = /\s*:\s*|\s+[-–—]\s+/;

/**
 * True when a book name (a matchKey key) has the same subtitle as a series title and shares a
 * word of its main name. AniList and the publisher sometimes write the main name differently:
 * AniList's "Alice in the Country of the Heart: My Fanatic Rabbit" is Yen Press's "Alice in
 * the Country of Hearts: My Fanatic Rabbit". Short subtitles ("Side Story") don't count.
 */
export function sameSubtitle(title: string, bookKey: string): boolean {
  const [main, ...rest] = title.split(SUBTITLE_SPLIT);
  if (!rest.length) return false;
  const sub = matchKey(rest.join(' '));
  if (sub.length < 10 || bookKey.length <= sub.length || !bookKey.endsWith(sub)) return false;
  const front = bookKey.slice(0, -sub.length);
  // Our name with a word left out is another line's: VIZ sells "Pokémon Black and White" next to
  // "Pokémon Adventures: Black & White", with its own numbering.
  if (matchKey(main) !== front && matchKey(main).startsWith(front)) return false;
  return nameKey(main)
    .split(' ')
    .some((w) => w.length >= 4 && front.includes(w));
}

/**
 * Series names from book listings that have the same subtitle as one of the series' titles
 * (see sameSubtitle), for a series whose main name the catalogues write another way.
 */
export function subtitleTwins(listings: BookListing[], seriesTitles: string[]): string[] {
  const titles = seriesTitles.filter((t) => SUBTITLE_SPLIT.test(t));
  if (!titles.length) return [];
  const own = new Set(seriesTitles.map(matchKey));
  const out = new Map<string, string>();
  for (const l of listings) {
    const name = (splitVolume(l.title)?.base ?? l.title).replace(/[\s,:;-]+$/, '').trim();
    const k = matchKey(name);
    if (!k || own.has(k) || out.has(k)) continue;
    if (titles.some((t) => sameSubtitle(t, k))) out.set(k, name);
  }
  return [...out.values()];
}

/** Long-vowel spellings of a series name ("Yuu Yuu" -> "Yu Yu", "Shoujo" -> "Shojo"). Used only on the series' own names. */
function longVowelKeys(s: string): string[] {
  const k = matchKey(s);
  const collapsed = k
    .replace(/ou/g, 'o')
    .replace(/uu/g, 'u')
    .replace(/oo/g, 'o')
    .replace(/aa/g, 'a')
    .replace(/ii/g, 'i');
  return collapsed === k ? [k] : [k, collapsed];
}

/** Keys a listing's series name may have to count as this series. */
export function wantedKeys(seriesTitles: string[]): Set<string> {
  return new Set(seriesTitles.filter(Boolean).flatMap(longVowelKeys).filter(Boolean));
}

const LATIN = /^[\p{Script=Latin}\p{N}\p{P}\p{S}\s]+$/u;

/**
 * The names worth searching book catalogues with: the series' Latin-script names, plus
 * each name with its runs of short words joined ("Yu Yu Hakusho" -> "YuYu Hakusho"),
 * because catalogue search is word-based and won't find one spelling from the other.
 * The first name stays first; at most `limit` names are returned.
 */
export function searchNames(names: string[], limit = 6): string[] {
  const out: string[] = [];
  const seen = new Set<string>();
  const add = (n: string) => {
    const t = n.replace(/\s+/g, ' ').trim();
    const k = norm(t);
    if (!t || !k || seen.has(k) || !LATIN.test(t)) return;
    seen.add(k);
    out.push(t);
  };
  for (const n of names) {
    add(n);
    const words = n
      .replace(/[☆★♥♡・\-]+/g, ' ')
      .split(/\s+/)
      .filter(Boolean);
    const isShort = (w: string) => /^\p{L}{1,3}$/u.test(w.replace(/[^\p{L}]/gu, ''));
    const joined: string[] = [];
    let run: string[] = [];
    const flush = () => {
      if (run.length > 1) joined.push(run[0] + run.slice(1).join('').toLowerCase());
      else joined.push(...run);
      run = [];
    };
    for (const w of words) {
      if (isShort(w)) run.push(w);
      else {
        flush();
        joined.push(w);
      }
    }
    flush();
    add(joined.join(' '));
  }
  return out.slice(0, limit);
}

/** "2024" -> "2024-12-31" is wrong for upcoming checks; use the first day and flag it approximate. */
export function toIsoDate(d: string | null | undefined): { date: string | null; approximate: boolean } {
  if (!d) return { date: null, approximate: false };
  if (/^\d{4}-\d{2}-\d{2}$/.test(d)) return { date: d, approximate: false };
  if (/^\d{4}-\d{2}$/.test(d)) return { date: `${d}-01`, approximate: true };
  if (/^\d{4}$/.test(d)) return { date: `${d}-01-01`, approximate: true };
  return { date: null, approximate: false };
}

/** A listing's date, see toIsoDate and BookListing.approximateDate. */
function listingDate(l: BookListing): { date: string | null; approximate: boolean } {
  const { date, approximate } = toIsoDate(l.publishedDate);
  return { date, approximate: approximate || Boolean(date && l.approximateDate) };
}

/** Pulls the volume number out of a listing title and returns the series-name part before it. */
export function splitVolume(fullTitle: string): { base: string; number: number } | null {
  const title = fullTitle.trim();
  let base: string | null = null;
  let number = NaN;
  const kw = title.match(VOLUME_KEYWORD);
  if (kw && kw.index !== undefined) {
    base = title.slice(0, kw.index);
    number = Number(kw[1]);
  } else {
    const tr = title.match(TRAILING_NUMBER);
    if (tr) {
      base = tr[1];
      number = Number(tr[2]);
    }
  }
  if (base === null || !Number.isFinite(number) || number <= 0 || number > 300) return null;
  return { base, number };
}

/**
 * The publisher part of an ISBN, roughly: publishers' ranges differ in length, but the first
 * seven digits ("9781974" for VIZ's recent books) tell two publishers apart well enough.
 */
export function isbnPublisher(isbn: string): string {
  return isbn.slice(0, 7);
}

/**
 * An ISBN for volume `number` from another publisher than the nearest volumes on both sides of
 * it, when those two agree (the same rule as the "different publisher" health check). A refill
 * like that was another book with the same name: Vampire Hunter D's manga (Digital Manga,
 * 978-1-56970) got Dark Horse's novels (978-1-59582) in its gaps. A run that moves to a new
 * publisher prefix isn't affected, since the volumes on either side then differ.
 */
export function oddPublisherIsbn(
  singles: readonly { number: number; isbn: string | null }[],
  number: number,
  isbn: string,
): boolean {
  const known = singles.filter((s) => s.isbn && s.number !== number);
  const before = known.filter((s) => s.number < number).sort((a, b) => b.number - a.number)[0];
  const after = known.filter((s) => s.number > number).sort((a, b) => a.number - b.number)[0];
  if (!before || !after) return false;
  const p = isbnPublisher(before.isbn!);
  return isbnPublisher(after.isbn!) === p && isbnPublisher(isbn) !== p;
}

/**
 * Library-binding reprints (Turtleback, Paw Prints and the like): the same book rebound for
 * libraries under the rebinder's own ISBN, which cover sites rarely have a picture for.
 */
const REBIND_PREFIXES = ['9780606', '9780613', '97814176', '97814177', '97814178', '97814287', '97814352', '97814517'];
export function isRebindIsbn(isbn: string | null | undefined): boolean {
  return Boolean(isbn) && REBIND_PREFIXES.some((p) => isbn!.startsWith(p));
}

/**
 * Volumes whose ISBN looks like another book with the same name. Generic names such as
 * "Perfect World" or "Roses and Champagne" also belong to unrelated books, and a catalogue's
 * "Volume 1" of one of those can be taken for the manga's. Such a volume:
 * - has a publisher part used by no other volume, while one publisher has at least two;
 * - has a main-publisher volume after it (a publisher change for the newest volumes, such as
 *   a new 979 ISBN range, is real);
 * - and its date doesn't fit: none, after the next volume's, or over two years before it
 *   (older series do mix publisher parts, but their first volumes came out on schedule).
 */
export function strayIsbns(
  volumes: { number: number; isbn: string | null; releaseDate?: string | null }[],
): Set<number> {
  const count = new Map<string, number>();
  for (const v of volumes) if (v.isbn) count.set(isbnPublisher(v.isbn), (count.get(isbnPublisher(v.isbn)) ?? 0) + 1);
  const top = Math.max(0, ...count.values());
  const out = new Set<number>();
  if (top < 2) return out;
  const main = [...count].filter(([, n]) => n === top).map(([p]) => p);
  const lastMain = Math.max(
    ...volumes.filter((v) => v.isbn && main.includes(isbnPublisher(v.isbn))).map((v) => v.number),
  );
  const sorted = [...volumes].sort((x, y) => x.number - y.number);
  for (const v of sorted) {
    if (!v.isbn || count.get(isbnPublisher(v.isbn)) !== 1 || v.number >= lastMain) continue;
    const next = sorted.find((n) => n.number > v.number && n.releaseDate)?.releaseDate;
    const date = v.releaseDate;
    const fits =
      date && next && date <= next && Date.parse(next.slice(0, 7)) - Date.parse(date.slice(0, 7)) <= 2 * 366 * 864e5;
    if (!fits) out.add(v.number);
  }
  return out;
}

/**
 * Keys for the series-name part of a listing title. A trailing bracket is tried without it
 * too: catalogues file some books as "Model (Model), Vol. 1 (Model)".
 */
export function baseKeys(base: string): string[] {
  const bare = base.replace(/\s*\([^()]*\)\s*$/, '');
  return [...new Set([matchKey(base), matchKey(bare)])].filter(Boolean);
}

/** Lines and older names of one publisher, so a reprint by another company can be told apart. */
const PUBLISHER_GROUPS: [string, RegExp][] = [
  ['viz', /\bviz\b|\bsublime\b|shonen jump|shojo beat/i],
  ['yen', /\byen press\b|\bize press\b/i],
  ['kodansha', /\bkodansha\b|\bvertical\b/i],
  ['del rey', /\bdel rey\b/i],
  ['seven seas', /\bseven seas\b|\bghost ship\b|\bsteamship\b/i],
  ['dark horse', /\bdark horse\b/i],
  ['tokyopop', /\btokyopop\b/i],
  ['square enix', /\bsquare enix\b/i],
  ['titan', /\btitan (?:manga|comics)\b/i],
  ['udon', /\budon\b/i],
  ['one peace', /\bone peace\b/i],
  ['digital manga', /\bdigital manga\b|\bjune\b|\b801 media\b/i],
  ['media blasters', /\bmedia blasters\b/i],
  ['adv', /\badv manga\b/i],
  ['cmx', /\bcmx\b/i],
  ['cpm', /\bcentral park media\b|\bcpm\b/i],
];

/** The manga publisher a listing names ("VIZ Media LLC" is 'viz'); null when none, or several. */
export function publisherGroup(publisher: string | null | undefined): string | null {
  const name = (publisher ?? '').normalize('NFD').replace(/[\u0300-\u036f]/g, '');
  const hits = PUBLISHER_GROUPS.filter(([, re]) => re.test(name));
  return hits.length === 1 ? hits[0][0] : null;
}

/**
 * Whether a book that only has the series' name in common may be the series: it's from a manga
 * publisher, or one MangaUpdates lists for the English edition. A listing that names no
 * publisher can't be judged and passes. Romance novels a manga was adapted from fail it.
 */
export function mangaPublisherFits(publisher: string | null | undefined, expected: readonly string[]): boolean {
  if (!publisher?.trim()) return true;
  if (publisherGroup(publisher) || PRINT_PUBLISHERS.test(publisher)) return true;
  const key = nameKey(publisher);
  return expected.some((e) => {
    const k = nameKey(e);
    return k.length >= 3 && (key.includes(k) || k.includes(key));
  });
}

// Video game guide and reference publishers: their books share a game's name with its manga.
const GUIDE_PUBLISHER = /\b(prima|bradygames|brady games|piggyback|future press|dorling kindersley|dk publishing)\b/i;

const NOT_A_VOLUME =
  /\b(box ?set|strategy guide|game guide|player'?s guide|official (?:strategy |game |collector'?s )?guide|walkthrough|prima|bradygames|hyrule historia|encyclopa?edia|arts? (?:and|&) artifacts|art of|creating a champion|light novel|novel|artbook|art book|fanbook|guidebook|character book|data ?book|coloring|anthology|calendar|poster|sticker|summary of)\b/i;

/**
 * For a series printed as one book (a one-shot such as "Dr. STONE Reboot: Byakuya"), whose
 * listing has no volume number: an English book whose title is the series' name becomes
 * volume 1. With `shortTitle` (the series is known to be one volume), a title that is the
 * name without its subtitle also counts ("Dr. STONE Reboot"), since that is often how the
 * book is catalogued.
 */
export function singleVolume(listings: BookListing[], seriesTitles: string[], shortTitle = false): ParsedVolume | null {
  const wanted = wantedKeys(seriesTitles);
  if (shortTitle)
    for (const t of seriesTitles) {
      const head = t.split(/\s*[:\u2013\u2014]\s+|\s+-\s+|:\s*/)[0];
      // At least two words, so a bare "Dr." or "One" can't stand in for the series; and not
      // the series a spin-off comes from ("Death Note" for "Death Note: Short Stories").
      if (head && head !== t && head.trim().split(/\s+/).length >= 2 && !SPIN_OFF_SUBTITLE.test(t.slice(head.length)))
        wanted.add(matchKey(head));
    }
  const notVolume = editionFilter(NOT_A_VOLUME, seriesTitles);
  const special = editionFilter(SPECIAL_EDITION, seriesTitles);
  let best: ParsedVolume | null = null;
  for (const l of listings) {
    if (!l.isbn13 || !ENGLISH_ISBN.test(l.isbn13)) continue;
    if (l.language && !['en', 'eng'].includes(l.language)) continue;
    if (notVolume(`${l.title} ${l.subtitle ?? ''}`) || special(l.title)) continue;
    if (l.publisher && GUIDE_PUBLISHER.test(l.publisher)) continue;
    if (splitVolume(l.title)) continue; // numbered: handled by parseVolumes
    const keys = [...baseKeys(l.title), ...(l.subtitle ? baseKeys(`${l.title} ${l.subtitle}`) : [])];
    if (!keys.some((k) => wanted.has(k))) continue;
    const { date, approximate } = listingDate(l);
    if (best && (!date || (best.releaseDate && best.releaseDate <= date))) {
      if (!best.coverUrl && l.thumbnail && best.isbn === l.isbn13) best.coverUrl = l.thumbnail;
      continue;
    }
    best = {
      number: 1,
      releaseDate: date,
      approximateDate: approximate,
      isbn: l.isbn13,
      coverUrl: l.thumbnail ?? null,
      inferred: false,
    };
  }
  return best;
}

/**
 * Keeps listings whose title (minus the volume part) is exactly the series' English title,
 * so spin-offs ("Frieren -Prelude-"), novels and box sets are left out.
 * Several listings per volume (print, ebook, reprints) collapse to one, keeping the
 * earliest date and the first ISBN and cover. English volumes are numbered without gaps,
 * so volumes missing from the listings but numbered below a known volume are filled in
 * (marked inferred) and treated as released with no date.
 */
export function parseVolumes(
  listings: BookListing[],
  seriesTitles: string[],
  reference: ParsedVolume[] = [],
  finishedCount?: number | null,
): ParsedVolume[] {
  const wanted = wantedKeys(seriesTitles);
  // Reference volumes (from a Wikipedia volume list) come first; their dates and ISBNs win.
  const byNumber = new Map<number, ParsedVolume>(reference.map((v) => [v.number, { ...v }]));
  const locked = new Set(reference.filter((v) => v.releaseDate && !v.approximateDate).map((v) => v.number));
  // Listings may run a little past the reference list (it can lag new releases), but a
  // number far beyond it is a different edition or format (e.g. light novels).
  // A finished series with a known volume count stops there (or at the end of Wikipedia's
  // list, if longer): a higher number is its sequel ("Godchild 6" for The Cain Saga's 5).
  const refMax = reference.length ? Math.max(...reference.map((v) => v.number)) : 0;
  // Without a Wikipedia list the count isn't trusted to cut anything (it may be the Japanese
  // count, and English editions are sometimes split differently).
  const ceiling = reference.length ? (finishedCount ? Math.max(finishedCount, refMax) : refMax + 2) : Infinity;
  const isbnsByNumber = new Map<number, { isbn: string; cover: string | null }[]>();
  const special = editionFilter(SPECIAL_EDITION, seriesTitles);

  // A library rebind's ISBN is a last resort: the publisher's own listing for the same volume
  // comes first, since the first ISBN found for a volume is the one kept.
  const ordered = [...listings].sort((a, b) => Number(isRebindIsbn(a.isbn13)) - Number(isRebindIsbn(b.isbn13)));
  for (const l of ordered) {
    if (l.language && !['en', 'eng'].includes(l.language)) continue;
    if (l.isbn13 && !ENGLISH_ISBN.test(l.isbn13)) continue; // e.g. Brazilian or Spanish editions
    // Subtitles sometimes carry the volume ("Vol. 2"); sometimes a real subtitle follows it.
    const candidates = [l.title, [l.title, l.subtitle].filter(Boolean).join(', ')];
    if (candidates.some(special)) continue;
    // "Vol. 9: Includes Vols. 25, 26, 27 And 28" is a collected book, not single 9.
    if (candidates.some(includesSeveral)) continue;
    if (l.publisher && GUIDE_PUBLISHER.test(l.publisher)) continue;
    let split: { base: string; number: number } | null = null;
    for (const c of candidates) {
      const sp = splitVolume(c);
      if (sp && baseKeys(sp.base).some((k) => wanted.has(k))) {
        split = sp;
        break;
      }
    }
    if (!split || split.number > ceiling) continue;
    // Past the end of Wikipedia's English list, only a listing with an English ISBN counts:
    // anything else is usually the Japanese edition, not yet published in English.
    if (reference.length && split.number > refMax && !l.isbn13) continue;

    const { date, approximate } = listingDate(l);
    if (l.isbn13) {
      const list = isbnsByNumber.get(split.number) ?? [];
      const same = list.find((c) => c.isbn === l.isbn13);
      if (!same) list.push({ isbn: l.isbn13, cover: l.thumbnail ?? null });
      else if (!same.cover && l.thumbnail) same.cover = l.thumbnail;
      isbnsByNumber.set(split.number, list);
    }
    const prev = byNumber.get(split.number);
    if (!prev) {
      byNumber.set(split.number, {
        number: split.number,
        releaseDate: date,
        approximateDate: approximate,
        isbn: l.isbn13 ?? null,
        coverUrl: l.thumbnail ?? null,
        inferred: false,
      });
      continue;
    }
    // Prefer an exact date over an approximate one, then the earliest date.
    const better =
      !locked.has(split.number) &&
      date &&
      (!prev.releaseDate ||
        (prev.approximateDate && !approximate) ||
        (prev.approximateDate === approximate && date < prev.releaseDate));
    if (better) {
      prev.releaseDate = date;
      prev.approximateDate = approximate;
    }
    // A cover only belongs to this volume if it comes from the same book (or the ISBN is unknown).
    if (!prev.coverUrl && l.thumbnail && (!prev.isbn || !l.isbn13 || prev.isbn === l.isbn13))
      prev.coverUrl = l.thumbnail;
    prev.isbn ??= l.isbn13 ?? null;
  }

  // Two books listed under one number (another publisher's book with the same name, such as
  // a webcomic called Devil's Candy): keep the one from the publisher of most other volumes,
  // told apart by the publisher part of the ISBN.
  const prefixCount = new Map<string, number>();
  for (const list of isbnsByNumber.values())
    for (const p of new Set(list.map((c) => isbnPublisher(c.isbn)))) prefixCount.set(p, (prefixCount.get(p) ?? 0) + 1);
  const fromReference = new Set(reference.filter((v) => v.isbn).map((v) => v.number));
  for (const [n, list] of isbnsByNumber) {
    const v = byNumber.get(n);
    if (!v || fromReference.has(n) || list.length < 2) continue;
    // A library rebind only when nothing else is listed for that volume.
    const score = (c: { isbn: string }) => (isRebindIsbn(c.isbn) ? -1 : (prefixCount.get(isbnPublisher(c.isbn)) ?? 0));
    const best = list.reduce((a, b) => (score(b) > score(a) ? b : a));
    if (best.isbn !== v.isbn) {
      v.isbn = best.isbn;
      v.coverUrl = best.cover;
    }
  }

  // Another book with the same name taken for one volume: forget its ISBN, cover and date.
  const stray = strayIsbns([...byNumber.values()].filter((v) => !fromReference.has(v.number)));
  for (const n of stray) {
    const v = byNumber.get(n)!;
    Object.assign(v, { isbn: null, coverUrl: null, releaseDate: null, approximateDate: false, inferred: true });
  }

  const highestKnown = Math.max(0, ...byNumber.keys());
  for (let n = 1; n < highestKnown; n++) {
    if (!byNumber.has(n)) {
      byNumber.set(n, {
        number: n,
        releaseDate: null,
        approximateDate: false,
        isbn: null,
        coverUrl: null,
        inferred: true,
      });
    }
  }
  return [...byNumber.values()].sort((a, b) => a.number - b.number);
}

export type OpenLibraryDoc = {
  title?: string;
  subtitle?: string;
  publish_date?: string[];
  isbn?: string[];
  language?: string[];
  cover_i?: number;
  publisher?: string[];
  author_name?: string[];
  format?: string[];
  /** On the work: its subjects, which tag the kind of book ("series:オーバーロード (light novel)"). */
  subject?: string[];
  // The edition that best matches the search. Its subtitle often carries the volume
  // ("the Manga - Anthology, Vol. 2") when the work record has only the bare title.
  editions?: { docs?: OpenLibraryDoc[] };
};

/** Open Library search fields: the work, plus its best-matching edition (needs `key`). */
export const OPEN_LIBRARY_FIELDS =
  'key,title,subtitle,publish_date,isbn,language,cover_i,subject,publisher,author_name,' +
  'editions,editions.key,editions.title,editions.subtitle,editions.isbn,editions.language,editions.publish_date,editions.cover_i,' +
  'editions.publisher,editions.format';

/**
 * Imprints that print only light novels or audiobooks, never manga: Yen On and Yen Audio (Yen
 * Press' novel and audio lines), Airship (Seven Seas' novels), J-Novel Club, and the audiobook
 * houses. Overlord's manga row held Yen On hardcovers and Yen Audio books; Mushoku Tensei's
 * held Airship's novels.
 */
const NOVEL_OR_AUDIO_PUBLISHER =
  /^(?:yen on|yen audio|airship|j-novel club|j-novel heart|tantor(?: media| audio)?|recorded books|dreamscape(?: media)?|podium(?: audio| publishing)?|audible(?: studios)?|blackstone(?: audio| publishing)?|brilliance(?: audio| publishing)?|hachette audio|random house audio|penguin random house audio|listening library|macmillan audio|harperaudio|simon & schuster audio|oasis audio|graphic audio|graphicaudio)\b/i;
/** A book's kind, as a catalogue tags it: a (light) novel or an audiobook. */
const NOVEL_TAG = /\blight novels?\b|\((?:light )?novel\)|^novels?$/i;
const AUDIO_FORMAT = /\baudio|\bmp3\b|\bcd\b|\bcassette\b/i;
/** An edition Open Library files as an ebook. */
const EBOOK_FORMAT = /\be-?book|\bkindle\b|\bepub\b|\belectronic\b|\bdigital\b/i;

/**
 * A light novel, prose novel or audiobook rather than manga, going by what the catalogue says
 * about the book itself (not its title, which often reads the same: Yen Press calls both the
 * Overlord manga and its novels "Overlord, Vol. 1"): its publisher is a novel or audio imprint,
 * its format is audio, or Open Library's work is tagged as a novel series. Comic and manga tags
 * win, since a work record sometimes merges both ("Comics & graphic novels" is not a novel).
 */
export function notMangaBook(book: {
  publisher?: string | string[] | null;
  format?: string[] | null;
  subject?: string[] | null;
  workTitle?: string | null;
}): boolean {
  const publishers = (Array.isArray(book.publisher) ? book.publisher : book.publisher ? [book.publisher] : []).map(
    (p) => p.trim(),
  );
  if (publishers.length && publishers.every((p) => NOVEL_OR_AUDIO_PUBLISHER.test(p))) return true;
  if (book.format?.length && book.format.every((f) => AUDIO_FORMAT.test(f))) return true;
  const tags = [...(book.subject ?? []), book.workTitle ?? ''].filter(Boolean);
  const manga = tags.some((t) => /\((?:manga|comic)\)|^series:.*\bmanga\b/i.test(t));
  return !manga && tags.some((t) => NOVEL_TAG.test(t.trim()));
}

/** Open Library dates come as "2023-11-28", "Nov 28, 2023", "May 2004" or "2023". Keeps the earliest, preferring full dates. */
export function openLibraryDate(dates: string[] | undefined): string | null {
  let best: string | null = null;
  for (const d of dates ?? []) {
    let iso: string | null = null;
    if (/^\d{4}-\d{2}-\d{2}$/.test(d)) iso = d;
    else if (/^\d{4}$/.test(d)) iso = d;
    else if (/^[A-Za-z]+\.? \d{4}$/.test(d)) {
      const t = Date.parse(`1 ${d} UTC`);
      if (!Number.isNaN(t)) iso = new Date(t).toISOString().slice(0, 7); // month only
    } else {
      const t = Date.parse(`${d} UTC`);
      if (!Number.isNaN(t)) iso = new Date(t).toISOString().slice(0, 10);
    }
    if (!iso) continue;
    if (!best || iso.length > best.length || (iso.length === best.length && iso < best)) best = iso;
  }
  return best;
}

export function openLibraryListings(docs: OpenLibraryDoc[]): BookListing[] {
  const out: BookListing[] = [];
  const all = docs.flatMap((d) => {
    const e = d.editions?.docs?.[0];
    // A light novel or audiobook (the whole work, or the edition that answered the search).
    if (notMangaBook({ subject: d.subject, workTitle: d.title })) return [];
    if (e && notMangaBook({ publisher: e.publisher, format: e.format })) return [];
    if (e?.format?.length && e.format.every((f) => EBOOK_FORMAT.test(f))) return [];
    const differs = e?.title && (e.title !== d.title || (e.subtitle ?? '') !== (d.subtitle ?? ''));
    return differs ? [d, e] : [d];
  });
  for (const d of all) {
    if (!d.title) continue;
    const isbns = (d.isbn ?? []).filter((i) => i.length === 13);
    // An ebook's record (every ISBN an ebook's, see isDigitalIsbn): no shelf copy, so no listing.
    if (isbns.length && isbns.every((i) => isDigitalIsbn(i))) continue;
    out.push({
      title: d.title,
      subtitle: d.subtitle,
      ...(d.publisher?.length ? { publisher: d.publisher.join('; ') } : {}),
      ...(d.author_name?.length ? { authors: d.author_name } : {}),
      language: d.language?.includes('eng') ? 'en' : d.language?.length ? d.language[0] : null,
      publishedDate: openLibraryDate(d.publish_date),
      // The publisher's own edition before a library rebind of it.
      // Never an ebook's ISBN, which Open Library may file beside the print one.
      isbn13:
        isbns.find((i) => ENGLISH_ISBN.test(i) && !isRebindIsbn(i) && !isDigitalIsbn(i)) ??
        isbns.find((i) => ENGLISH_ISBN.test(i) && !isDigitalIsbn(i)) ??
        isbns.find((i) => !isDigitalIsbn(i)) ??
        null,
      // Open Library merges editions in several languages; its cover is only safe for English-only records.
      thumbnail:
        d.cover_i && d.language?.length === 1 && d.language[0] === 'eng'
          ? `https://covers.openlibrary.org/b/id/${d.cover_i}-M.jpg`
          : null,
    });
  }
  return out;
}

// ---------------------------------------------------------------------------
// Wikipedia volume lists
//
// "List of <series> chapters/volumes" articles keep one {{Graphic novel list}}
// template per volume, with the English release date (LicensedRelDate) and
// English ISBN (LicensedISBN), including announced upcoming volumes.
// ---------------------------------------------------------------------------

export type WikiSection = {
  heading: string;
  path: string[];
  volumes: ParsedVolume[];
  /** Volumes the list says came out in English only as ebooks: no printed single exists. */
  digital: number[];
};

function stripRefs(s: string): string {
  return s
    .replace(/<!--[\s\S]*?-->/g, '')
    .replace(/<ref[^>/]*\/>/gi, '')
    .replace(/<ref[^>]*>[\s\S]*?<\/ref>/gi, '');
}

/** Index just past the "}}" that closes the template opening at `start`. */
function templateEnd(text: string, start: number): number {
  let depth = 0;
  for (let i = start; i < text.length - 1; i++) {
    if (text[i] === '{' && text[i + 1] === '{') {
      depth++;
      i++;
    } else if (text[i] === '}' && text[i + 1] === '}') {
      depth--;
      i++;
      if (depth === 0) return i + 1;
    }
  }
  return text.length;
}

/** Top-level `key = value` parameters of a template body (without the outer braces). */
export function templateParams(body: string): Record<string, string> {
  const parts: string[] = [];
  let depth = 0;
  let cur = '';
  for (let i = 0; i < body.length; i++) {
    const two = body.slice(i, i + 2);
    if (two === '{{' || two === '[[') {
      depth++;
      cur += two;
      i++;
    } else if ((two === '}}' || two === ']]') && depth > 0) {
      depth--;
      cur += two;
      i++;
    } else if (body[i] === '|' && depth === 0) {
      parts.push(cur);
      cur = '';
    } else cur += body[i];
  }
  parts.push(cur);
  const out: Record<string, string> = {};
  for (const p of parts.slice(1)) {
    const eq = p.indexOf('=');
    if (eq > 0) out[p.slice(0, eq).trim().toLowerCase()] = p.slice(eq + 1).trim();
  }
  return out;
}

const MONTHS = [
  'january',
  'february',
  'march',
  'april',
  'may',
  'june',
  'july',
  'august',
  'september',
  'october',
  'november',
  'december',
];

/** "August 22, 2017", "22 August 2017", "{{Start date|2017|08|22}}", "2017-08-22", "August 2017", "2017". */
export function wikiDate(raw: string | undefined): { date: string | null; approximate: boolean } {
  if (!raw) return { date: null, approximate: false };
  // Several dates ("March 16, 2021 (digital)<br>June 21, 2022 (print)"): the print one is the shelf date.
  const lines = stripRefs(raw)
    .split(/<br\s*\/?>|\n/i)
    .filter((l) => l.trim());
  const s =
    lines.find((l) => /\b(?:print|physical|paperback)\b/i.test(l)) ??
    lines.find((l) => !/digital/i.test(l)) ??
    lines[0] ??
    '';
  const tpl = s.match(/\{\{\s*(?:start date|dts|date)\s*\|\s*(\d{4})\s*(?:\|\s*(\d{1,2})\s*)?(?:\|\s*(\d{1,2})\s*)?/i);
  const pad = (n: string | number) => String(n).padStart(2, '0');
  if (tpl) {
    const [, y, m, d] = tpl;
    if (d) return { date: `${y}-${pad(m)}-${pad(d)}`, approximate: false };
    if (m) return { date: `${y}-${pad(m)}-01`, approximate: true };
    return { date: `${y}-01-01`, approximate: true };
  }
  const text = s.replace(/\{\{[^}]*\}\}/g, ' ').replace(/\[\[(?:[^|\]]*\|)?([^\]]*)\]\]/g, '$1');
  let m = text.match(/(\d{4})-(\d{2})-(\d{2})/);
  if (m) return { date: `${m[1]}-${m[2]}-${m[3]}`, approximate: false };
  const month = (w: string) => MONTHS.findIndex((x) => x.startsWith(w.toLowerCase().slice(0, 3))) + 1;
  m = text.match(/([A-Za-z]{3,9})\.?\s+(\d{1,2}),?\s+(\d{4})/);
  if (m && month(m[1]) > 0) return { date: `${m[3]}-${pad(month(m[1]))}-${pad(m[2])}`, approximate: false };
  m = text.match(/(\d{1,2})\s+([A-Za-z]{3,9})\.?\s+(\d{4})/);
  if (m && month(m[2]) > 0) return { date: `${m[3]}-${pad(month(m[2]))}-${pad(m[1])}`, approximate: false };
  m = text.match(/([A-Za-z]{3,9})\.?\s+(\d{4})/);
  if (m && month(m[1]) > 0) return { date: `${m[2]}-${pad(month(m[1]))}-01`, approximate: true };
  m = text.match(/\b(19|20)(\d{2})\b/);
  if (m) return { date: `${m[1]}${m[2]}-01-01`, approximate: true };
  return { date: null, approximate: false };
}

/** ISBN-13 from "978-1-63236-506-4" or an ISBN-10. */
export function isbn13(raw: string | undefined): string | null {
  if (!raw) return null;
  const s = stripRefs(raw).replace(/\{\{\s*isbn\s*\|([^}]*)\}\}/i, '$1');
  const m = s.replace(/[\s-]/g, '').match(/97[89]\d{10}|\d{9}[\dXx]/);
  if (!m) return null;
  if (m[0].length === 13) return m[0];
  const core = '978' + m[0].slice(0, 9);
  const sum = [...core].reduce((acc, d, i) => acc + Number(d) * (i % 2 ? 3 : 1), 0);
  return core + ((10 - (sum % 10)) % 10);
}

/**
 * The ISBN of the printed book. Some lists give a digital ISBN per volume and put the print
 * one in a note ("978-1-64212-515-3 (digital)<br>{{ISBNT|978-1-63858-571-8}} (physical)"):
 * when volumes are printed two to a book, that print ISBN is shared, which marks the 2-in-1.
 */
export function shelfIsbn(main: string | undefined, note: string | undefined): string | null {
  const segments = [main ?? '', note ?? '']
    .join(' ')
    .split(/<br\s*\/?>|\n/i)
    .filter((l) => isbn13(l));
  const printed = segments.find((l) => /\b(?:print|physical|paperback|hardcover|omnibus)\b/i.test(l));
  if (printed && !isDigitalIsbn(isbn13(printed))) return isbn13(printed);
  // Only a digital ISBN ("978-1-64212-515-3 (digital)"): there is no printed book.
  if (segments.length && segments.every((l) => DIGITAL_ONLY.test(l))) return null;
  // An ebook's ISBN with no note (Perfect World lists Kodansha's digital ones): no print ISBN known.
  const isbn = isbn13(main);
  return isDigitalIsbn(isbn) ? null : isbn;
}

const PART_OF = /\b(?:part of|included in|collected in|contained in)\b[^)]*\b(?:omnibus|vol(?:ume)?\.?|book|edition)/i;

const NOT_RELEASED = /^\s*(?:[-—–]|n\/?a|tba|tbd|none|unreleased)?\s*$/i;

/** Digital-only stores and wording (not the print publisher Digital Manga). The app lists printed English books only. */
export const DIGITAL_ONLY =
  /\b(?:digital(?:ly)?(?!\s+manga)|comixology|kindle|e-?books?|webtoons?|k manga|manga plus|mangaplus|inkypen|book ?walker|izneo|mangamo|online)\b/i;

/**
 * ISBN blocks that only ever hold ebooks: Kodansha USA's digital imprint (978-1-68233,
 * 978-1-64212, 978-1-64659), used for its digital-only runs (DAYS, Yozakura Quartet 6-26,
 * Beck 13-34, Initial D 48) and for the digital release of books printed later under other
 * ISBNs (Perfect World). Penguin Random House, which carries every Kodansha print book, has
 * only its "Cover Coming Soon" stand-in for each of them. The app lists printed books only, so
 * such an ISBN is never saved.
 */
const DIGITAL_ISBN = /^978(?:168233|164212|164659)/;

/** Whether an ISBN belongs to an ebook (see DIGITAL_ISBN). */
export function isDigitalIsbn(isbn: string | null | undefined): boolean {
  return Boolean(isbn && DIGITAL_ISBN.test(isbn.replace(/[^\dX]/gi, '')));
}

/** English publishers that only sell digital books (their entries often have no notes). */
export const DIGITAL_PUBLISHERS =
  /\b(?:(?:ebook)?renta|coolmic|comikey|lezhin|tapas(?:tic)?|tappytoon|pocket comics|inkr|futekiya|emaqi|toomics|manta|manga ?up|mangamo|j-novel|cmoa|manga\.? ?club|honto|ebookjapan|kodansha us(?:a)? digital|line manga|piccoma|manga ?plaza|manga ?planet|manga ?million|manga reborn|manga mirai|manga ?box|manga ?toon|medibang|media do|s(?:oft)?b(?:ank)? creative|harlequin k\.? ?k|digital manga guild|dmg|lalatoon|copin|bisoubisou|dlsite|book ?walker|crunchyroll|day comics|spottoon|honeytoon|toptoon|kross komics|bilibili|webcomics|webnovel|dashtoon|g2comix|yaoicat|irodori|number nine|j comic terrace|eonebook|yuri hub|fakku|orange inc|shusuisha|beaglee|no\.? ?9)\b/i;

/**
 * English publishers that print their manga. Their entries count as printed even with no notes
 * ("Drawn & Quarterly", "Kuma"); any other publisher has to say so (see printedPublisher). Not
 * here: Juné and Animate International, which sell most of their titles as ebooks only.
 */
const PRINT_PUBLISHERS =
  /\b(?:viz|vizbig|shonen jump|shojo beat|shonen sunday|sublime|yen press|ize press|jy|kodansha|vertical|del rey|seven seas|ghost ship|steamship|dark horse|tokyopop|blu|square enix|titan|udon|denpa|kuma|one peace|digital manga|dmp|801|doki ?doki|media blasters|cmx|go! ?comi|aurora|deux|adv|central park media|be beautiful|infinity studios|ice kunion|drmaster|yaoi press|broccoli|bandai|fanfare|ponent mon|drawn (?:and|&) quarterly|fantagraphics|last gasp|top shelf|nbm|kana|abrams|pantheon|ablaze|star fruit|glacier bay|kaiten|tuttle|papercutz|ginger blossom|inklore|webtoon unscrolled|rocketship|shogakukan asia|gempak|chuang yi|comicsone|net ?comics|kodama|breakdown press|picturebox|uncivilized|the beguiling|living the line|floating world|new york review|stone bridge|first second|image comics|idw|oni press|penguin|harpercollins|scholastic|graphix|simon (?:and|&) schuster|tyndale|nintendo|crossed hearts|ink pop|manga mavericks|azuki|omoi|alien books|nakama press|antarctic press|marvel|dc comics|retrofit|blast books|blaft|devil'?s due|first comics|gen manga|no starch|nis america|peow2?|comix india|british museum press|asiapac|jademan|jr comics|mahjong pros|bubbles zine|bamboo press)\b/i;
/** Notes that count books, not chapters: "12 Vols - Complete", "1 Omnibus Volume", "Masterpiece Edition". */
export const COUNTS_BOOKS = /\bvols?\b|\bvolumes?\b|\bomnibus|\bedition/i;

/**
 * Notes that mention a digital edition beside a printed one: "10 Volumes; Early Digital" (the
 * ebook came first), "Published, 2 Volumes - Ongoing / Online, 8 Volumes" (NETCOMICS), or a part
 * of its own that counts books next to one about the digital edition ("Digital simulpub | 13
 * Volumes - Ongoing"). A bare "Digital" part describes the whole entry ("22 Volumes | Digital").
 */
function printedBesideDigital(notes: string): boolean {
  if (/\bearly digital\b/i.test(notes) || /\bpublished,\s*(?:\d+\s+vol|vol)/i.test(notes)) return true;
  const parts = notes.split('|').map((n) => n.trim()).filter(Boolean);
  const digital = parts.filter((n) => DIGITAL_ONLY.test(n));
  if (!digital.length || digital.some((n) => /^\W*digital(?:\s+only)?\W*$/i.test(n))) return false;
  return parts.some((n) => !DIGITAL_ONLY.test(n) && COUNTS_BOOKS.test(n) && !/\b(?:cancel|dropped|unreleased)/i.test(n));
}

/**
 * Whether one of a series' MangaUpdates publisher entries is a printed edition. Notes that name
 * print ("Print & Digital", "7 Physical Volumes") settle it. Otherwise the notes don't say digital only ("Digital",
 * "Webtoon Version"), the publisher doesn't only sell ebooks, and it either is a known print
 * publisher or its notes count volumes ("27 Vols - Complete"). An unknown name with no notes is
 * nearly always an ebook store or a chapter app: counting those as printed marked thousands of
 * Harlequin and webtoon titles printed, and the lookup then saved the prose novels they adapt.
 */
export function printedPublisher(p: { publisher_name?: string; notes?: string }): boolean {
  // "Juné" as "June": accents would end a word early.
  const name = (p.publisher_name ?? '').normalize('NFD').replace(/[\u0300-\u036f]/g, '');
  const notes = p.notes ?? '';
  if (/\b(?:print|physical|webtoon unscrolled)/i.test(`${name} ${notes}`)) return true;
  if (DIGITAL_ONLY.test(name) || DIGITAL_PUBLISHERS.test(name)) return false;
  if (DIGITAL_ONLY.test(notes)) return PRINT_PUBLISHERS.test(name) && printedBesideDigital(notes);
  return PRINT_PUBLISHERS.test(name) || COUNTS_BOOKS.test(notes);
}

/**
 * An English release that was digital only: every release line names a digital store
 * ("July 5, 2018 (ComiXology)", Beck 13-34), and no print ISBN is given.
 */
export function digitalOnlyRelease(rel: string, printIsbn: string | null): boolean {
  if (printIsbn) return false;
  const lines = rel
    .split(/<br\s*\/?>|\n/i)
    .map((l) => l.replace(/<[^>]+>|\{\{[^}]*\}\}/g, ' ').trim())
    .filter(Boolean);
  return lines.length > 0 && lines.every((l) => DIGITAL_ONLY.test(l));
}

/**
 * Some lists name the digital store only in a release date's footnote ("April 17, 2019" citing
 * comiXology, Initial D 34-48), and footnotes are stripped before the date is read. A footnote
 * of a LicensedRelDate that cites a digital store is kept as "(digital)", so digitalOnlyRelease
 * sees it. It still needs a blank print ISBN to drop the volume.
 */
function markDigitalReleaseRefs(wikitext: string): string {
  return wikitext
    .split(/\n(?=\s*\|\s*[A-Za-z_]+\s*=)/)
    .map((chunk) =>
      /^\s*\|\s*licensedreldate\s*=/i.test(chunk)
        ? chunk.replace(/<ref[^>]*>([\s\S]*?)<\/ref>/gi, (ref, body: string) =>
            DIGITAL_ONLY.test(body) ? ' (digital)' : ref,
          )
        : chunk,
    )
    .join('\n');
}

const NOTE = /\{\{\s*(?:efn|refn)\s*\|([^{}]*)\}\}/gi;
const noteName = (body: string) =>
  body
    .match(/\bname\s*=\s*"?([^|"}]+)"?/i)?.[1]
    ?.trim()
    .toLowerCase();
const noteText = (body: string) => body.replace(/\bname\s*=\s*"?[^|"}]+"?\s*\|?/i, '');

/**
 * Names of the article's notes ({{efn}}) that say a volume's English date and ISBN are the
 * digital release's ("English release dates and ISBN numbers represent the digital release",
 * Perfect World, which was printed later under other ISBNs). Later volumes cite such a note by
 * name alone ({{efn|name=digital}}).
 */
function digitalNoteNames(wikitext: string): Set<string> {
  const out = new Set<string>();
  for (const m of wikitext.matchAll(NOTE)) {
    const name = noteName(m[1]);
    if (name && DIGITAL_ONLY.test(noteText(m[1]))) out.add(name);
  }
  return out;
}

/** Whether a volume's entry cites a note saying its date and ISBN are the digital release's. */
function citesDigitalNote(entry: string, names: Set<string>): boolean {
  return [...entry.matchAll(NOTE)].some((m) => names.has(noteName(m[1]) ?? '') || DIGITAL_ONLY.test(noteText(m[1])));
}

/**
 * Reads every {{Graphic novel list}} in an article and groups the English volumes by
 * the section they sit in. Volumes with no English release date or ISBN are left out.
 */
export function wikiSections(wikitext: string): WikiSection[] {
  const digitalNotes = digitalNoteNames(wikitext);
  const text = stripRefs(markDigitalReleaseRefs(wikitext));
  const headings: { at: number; level: number; title: string }[] = [];
  for (const m of text.matchAll(/^(={2,6})\s*(.+?)\s*\1\s*$/gm))
    headings.push({ at: m.index!, level: m[1].length, title: m[2] });
  const sections = new Map<number, WikiSection>();
  const start = /\{\{\s*Graphic novel list\s*(?=\|)/gi;
  for (const m of text.matchAll(start)) {
    const end = templateEnd(text, m.index!);
    const params = templateParams(text.slice(m.index! + 2, end - 2));
    const number = Number((params.volumenumber ?? '').replace(/\{\{[^}]*\}\}|<[^>]+>/g, '').match(/\d+/)?.[0]);
    if (!Number.isFinite(number) || number <= 0) continue;
    // A date and ISBN that a note says are the digital release's: the volume was printed (or
    // its date would say digital only), but on a date and under an ISBN the list doesn't give.
    const digitalListing = citesDigitalNote(text.slice(m.index!, end), digitalNotes);
    const rel = digitalListing ? '' : (params.licensedreldate ?? '');
    const isbn = digitalListing ? null : shelfIsbn(params.licensedisbn, params.licensedisbn_note);
    const relText = rel
      .replace(/\{\{\s*(?:start date|dts|date)[^}]*\}\}/gi, 'DATE')
      .replace(/<[^>]+>|\{\{[^}]*\}\}/g, '');
    // A volume printed inside the previous one's English book ("N/A (Part of omnibus volume
    // 1)", Karneval's 2-in-1s): it shares that book's ISBN and date, which marks the omnibus.
    const partOf = !isbn && PART_OF.test(relText);
    if (NOT_RELEASED.test(relText) && !isbn && !partOf && !digitalListing) continue;
    // Section path: the nearest heading of each level above this template.
    const above = headings.filter((h) => h.at < m.index!);
    const path: string[] = [];
    let level = 99;
    let headAt = -1;
    for (let i = above.length - 1; i >= 0; i--) {
      if (above[i].level < level) {
        if (headAt < 0) headAt = above[i].at;
        path.unshift(above[i].title);
        level = above[i].level;
      }
    }
    let sec = sections.get(headAt);
    if (!sec) {
      sec = { heading: path[path.length - 1] ?? '', path, volumes: [], digital: [] };
      sections.set(headAt, sec);
    }
    // Only sold as an ebook: remembered, so a store's ebook listing doesn't bring it back. That
    // includes a volume whose only ISBN is an ebook's (see isDigitalIsbn): the list would give
    // the print one if there were one (Yozakura Quartet 6-26, ALIVE 9-21).
    const ebookIsbn = !isbn && !digitalListing && isDigitalIsbn(isbn13(params.licensedisbn));
    if (digitalOnlyRelease(rel, isbn) || ebookIsbn) {
      if (!sec.digital.includes(number)) sec.digital.push(number);
      continue;
    }
    const { date, approximate } = partOf ? { date: null, approximate: false } : wikiDate(rel);
    if (sec.volumes.some((v) => v.number === number)) continue;
    if (partOf) {
      const prev = sec.volumes.find((v) => v.number === number - 1);
      if (prev?.isbn) sec.volumes.push({ ...prev, number });
      continue;
    }
    sec.volumes.push({
      number,
      releaseDate: date,
      approximateDate: approximate,
      isbn: isbn && ENGLISH_ISBN.test(isbn) ? isbn : null,
      coverUrl: null,
      inferred: false,
    });
  }
  return [...sections.values()];
}

const NOVEL_HEADING = /novel|prose|artbook|fanbook|guide ?book/i;
const plainHeading = (h: string) =>
  h
    .replace(/'{2,}/g, '')
    .replace(/\[\[(?:[^|\]]*\|)?([^\]]*)\]\]/g, '$1')
    .replace(/\s+(?:manga\s+)?(?:volumes|chapters|tankobon|tankōbon)$/i, '')
    .trim();

/**
 * Picks the English volumes of this series from an article's sections. Novel sections are
 * skipped. When sections are named after works (spin-offs on the same page), only the one
 * named like the series counts; generic sections ("Volumes", "Volumes 1–20") all count.
 */
export function wikiVolumes(wikitext: string, seriesTitles: string[], namedOnly = false): ParsedVolume[] {
  return wikiChosen(wikitext, seriesTitles, namedOnly).volumes;
}

/** The series' sections of a Wikipedia list: their English volumes, and the ebook-only numbers. */
function wikiChosen(
  wikitext: string,
  seriesTitles: string[],
  namedOnly: boolean,
): { volumes: ParsedVolume[]; digital: number[] } {
  const wanted = wantedKeys(seriesTitles);
  const sections = wikiSections(wikitext).filter((s) => !s.path.some((h) => NOVEL_HEADING.test(h)));
  const named = (s: WikiSection) => s.path.some((h) => wanted.has(matchKey(plainHeading(h))));
  const isWorkTitle = (h: string) => /^''[^']/.test(h.trim()) || /^\[\[/.test(h.trim());
  let chosen = sections.filter(named);
  if (!chosen.length && namedOnly) return { volumes: [], digital: [] };
  if (!chosen.length) chosen = sections.filter((s) => !s.path.some(isWorkTitle));
  const byNumber = new Map<number, ParsedVolume>();
  for (const s of chosen) for (const v of s.volumes) if (!byNumber.has(v.number)) byNumber.set(v.number, v);
  const ebooks = [...new Set(chosen.flatMap((s) => s.digital))].sort((a, b) => a - b);
  const digital = ebooks.filter((n) => !byNumber.has(n));
  // The article says the English edition went digital-only ("Kodansha USA publishes the manga in
  // a digital-only format", DAYS; "revived ... as a digital-only series", Yozakura Quartet): every
  // volume from the first digital one on is digital too, whatever ISBN the list gives it.
  if (!namedOnly && ebooks.length && DIGITAL_ONLY_LEAD.test(articleLead(wikitext))) {
    for (const n of [...byNumber.keys()].filter((n) => n >= ebooks[0])) {
      byNumber.delete(n);
      digital.push(n);
    }
    digital.sort((a, b) => a - b);
  }
  return { volumes: [...byNumber.values()].sort((a, b) => a.number - b.number), digital };
}

const DIGITAL_ONLY_LEAD = /\bdigital[- ]only\b/i;

/** An article's opening text, before its first section heading, without footnotes. */
function articleLead(wikitext: string): string {
  return stripRefs(wikitext.split(/^==[^=]/m)[0] ?? '');
}

/** The series name a "List of … chapters" article is about, for matching it to a series. */
export function wikiListSubject(pageTitle: string): string | null {
  const m = pageTitle.match(/^List of (.+?) (?:manga )?(?:chapters|volumes)(?: \(.*\))?$/i);
  return m ? m[1] : null;
}

/** True when the article title names this series (or a shorter form of its name, like "Frieren"). */
export function wikiTitleMatches(pageTitle: string, seriesTitles: string[]): boolean {
  const subject = wikiListSubject(pageTitle) ?? pageTitle.replace(/\s*\((?:manga|.*series)\)$/i, '');
  const key = matchKey(subject);
  if (key.length < 3) return false;
  if (wantedKeys(seriesTitles).has(key)) return true;
  // A shorter list title counts only when it is the series' name before a subtitle
  // ("Frieren" for "Frieren: Beyond Journey's End"), never a leading word of the name
  // ("Monster" for "The Monster & The Ghost").
  return key.length >= 5 && nameHeads(seriesTitles).has(key);
}

/**
 * A subtitle that marks a spin-off of another series ("Death Note: Short Stories"): the
 * name before it is the other series, not this one.
 */
export const SPIN_OFF_SUBTITLE =
  /\b(short stor(y|ies)|side stor(y|ies)|gaiden|spin-?off|one-?shots?|anthology|tanpen(shuu?)?|bangai(hen)?|special|extras?|prequel|sequel|another|academy|gakuen|official|guide(book)?|fan ?book|novel|picture book|chibi)\b/i;

/**
 * A series' other names (Japanese title, synonyms) without the ones that name the work it
 * spun off from, or a guide book it was printed in. Bleach's Short Story Edition has "BLEACH" as its Japanese title and "Bleach 0"
 * as a synonym: searching those finds every Bleach volume. A name is dropped when one of the
 * series' own titles is that name plus spin-off words ("Short Story Edition", "Gaiden"...).
 */
export function ownNames(mainTitles: (string | null | undefined)[], otherNames: string[]): string[] {
  const titles = mainTitles.filter((t): t is string => Boolean(t));
  const mains = titles.map(nameKey);
  return otherNames.filter((n) => {
    const name = nameKey(n);
    // A name of another book it was printed in ("Bleach Official Character Book SoulS"), unless
    // the series itself is that kind of book.
    if (NOT_A_VOLUME.test(n) && !titles.some((t) => NOT_A_VOLUME.test(t))) return false;
    // "Bleach 0" (a pilot numbered 0) is Bleach's name with a number.
    const base = nameKey((splitVolume(n)?.base ?? n).replace(/\s+\d+$/, ''));
    if (mains.includes(name)) return true;
    return !mains.some((m) =>
      [name, base].some((k) => k && m.startsWith(`${k} `) && SPIN_OFF_SUBTITLE.test(m.slice(k.length))),
    );
  });
}

const SUBTITLE_SEP = /\s*[:\u2013\u2014]\s*|\s+-\s+|\s*\(/;

/**
 * Other names that are the leading words of this series' own name, cut short before the end of
 * the part before any subtitle ("Negima!?" for "Negima!? Neo: Magister Negi Magi", "Moriarty"
 * for "Moriarty the Patriot"). Usually a nickname, but when another series in the catalogue
 * goes by it, it is that series' name, and a search for it finds the parent's books (Neo's
 * 3-38 were filled with Negima! volumes). The sync drops those (see withoutParentNames).
 */
export function shortenedNames(mainTitles: (string | null | undefined)[], otherNames: string[]): string[] {
  const titles = mainTitles.filter((t): t is string => Boolean(t));
  const mains = titles.map(nameKey);
  const cores = titles.map((t) => nameKey(t.split(SUBTITLE_SEP)[0]));
  return otherNames.filter((n) => {
    const name = nameKey(n);
    // One of its own main names ("Full Moon"), however another title starts.
    if (!name || mains.includes(name)) return false;
    return cores.some((c) => c.startsWith(`${name} `));
  });
}
const LATIN_NAME = /^[\p{Script=Latin}\p{N}\p{P}\p{S}\s]+$/u;

/**
 * Keys for each name's part before a subtitle: "Frieren: Beyond Journey's End" -> "frieren".
 * Only when the subtitle was added for the English edition. A subtitle that is part of the
 * series' own name means the part before it is another series, the one it comes from:
 * - another name carries the subtitle too ("FAIRY TAIL CITY HERO" for "Fairy Tail: City Hero"),
 * - another name has a subtitle of its own ("Higurashi no Naku Koro ni: Onikakushi-hen" for
 *   "Higurashi When They Cry: Abducted by Demons Arc", "Tsuki no Toiki: Ai no Kizu" for
 *   "Tail of the Moon: The Other Hanzo(u)"),
 * - or another name is the part before it plus spin-off words ("Tail of the Moon Prequel").
 * Frieren's other names ("Sousou no Frieren") have none of these.
 */
function nameHeads(seriesTitles: string[]): Set<string> {
  return new Set(shortNames(seriesTitles).map(matchKey));
}

/** The names themselves for nameHeads' keys ("Higehiro" for "Higehiro: After Being Rejected..."). */
export function shortNames(seriesTitles: string[]): string[] {
  const out = new Map<string, string>();
  // "(Manga)" at the end says what the book is; it isn't a subtitle.
  const names = seriesTitles.filter(Boolean).map((t) => t.replace(/\s*\((?:manga|graphic novel|comic)\)\s*$/i, ''));
  for (const t of names) {
    const [head] = t.split(SUBTITLE_SEP);
    if (!head || head.trim() === t.trim()) continue;
    const sub = t.slice(head.length);
    if (SPIN_OFF_SUBTITLE.test(sub)) continue;
    const subKey = matchKey(sub);
    const headName = nameKey(head);
    const hasSubtitle = (n: string) => n.split(SUBTITLE_SEP)[0].trim() !== n.trim();
    // The same name written another way ("FRIEREN: BEYOND JOURNEY'S END") says nothing new;
    // the same words without the colon ("FAIRY TAIL CITY HERO") do.
    const others = names.filter((n) => LATIN_NAME.test(n) && !(matchKey(n) === matchKey(t) && hasSubtitle(n)));
    const ownSubtitle = others.some(
      (n) =>
        (subKey.length >= 3 && matchKey(n).includes(subKey)) ||
        hasSubtitle(n) ||
        (nameKey(n).startsWith(`${headName} `) && SPIN_OFF_SUBTITLE.test(nameKey(n).slice(headName.length))),
    );
    if (ownSubtitle) continue;
    if (!out.has(matchKey(head))) out.set(matchKey(head), head.trim());
  }
  return [...out.values()];
}

// ---------------------------------------------------------------------------
// Collected editions: omnibuses ("(Omnibus) Vol. 1-2", "3-in-1 Edition, Vol. 2 (Includes
// Vols. 4, 5 & 6)"), deluxe hardcovers ("Deluxe Edition 1 (Vol. 1-3 Hardcover Omnibus)"),
// collector's, perfect and complete editions, named lines such as Death Note's Black Edition
// (2-in-1s), and a whole series in one book ("All-in-One Edition"). Each line is numbered on
// its own.
// ---------------------------------------------------------------------------

/** Collected-edition lines, stored as the volume's `edition`. */
export const COLLECTED_EDITIONS = [
  'omnibus',
  'deluxe',
  'collector',
  'perfect',
  'complete',
  'special',
  'black',
  'allinone',
] as const;
/**
 * A known line, or a line the publisher names in its own way ("Fullmetal Edition", "VIZBIG
 * Edition"): stored as "named:" and the name, and shown under that name.
 */
export type CollectedEdition = (typeof COLLECTED_EDITIONS)[number] | `named:${string}`;
export const NAMED_EDITION_PREFIX = 'named:';

export type ParsedOmnibus = ParsedVolume & {
  /** Which line of collected editions it belongs to. */
  line: CollectedEdition;
  /** First and last single volume collected in it, when known. */
  coversFrom: number | null;
  coversTo: number | null;
  /**
   * The range was worked out ("3-in-1", book 4 → vols. 10-12), not stated by the listing.
   * A stated range wins: a final book is often bigger (Rurouni Kenshin's 3-in-1 no. 9 is
   * vols. 25-28, though one store calls it "4-in-1").
   */
  derivedRange?: boolean;
};

const NOT_OMNIBUS = /\b(box ?set|light novel|novel|artbook|art book|fanbook|guidebook|coloring|anthology)\b/i;
const RANGE = /\b(?:vols?\.?|volumes?|books?)\s*0*(\d{1,3})\s*(?:-|–|—|&|and|to)\s*0*(\d{1,3})\b/i;
const INCLUDES = /\b(?:includes?|contains?|collects?)\s+(?:vols?\.?|volumes?)\s*([\d\s,&–-]+(?:and\s+\d+)?)/i;
/** Says it includes several volumes: a collected book. */
function includesSeveral(text: string): boolean {
  return (text.match(INCLUDES)?.[1].match(/\d+/g)?.length ?? 0) >= 2;
}
/** One-off printings of one volume: anniversary, limited, variant-cover and special editions. */
const SPECIAL_PRINTING =
  /\b(?:\d+(?:st|nd|rd|th)\s+)?anniversary(?:\s+edition)?\b|\blimited edition\b|\bvariant(?: cover)? edition\b|\bspecial edition\b/i;
const LINE_WORDS =
  /\b(?:black\s+edition|all[- ]in[- ]one(?:\s+edition)?|\d+(?:st|nd|rd|th)\s+anniversary(?:\s+edition)?|anniversary(?:\s+edition)?|limited\s+edition|variant(?:\s+cover)?\s+edition|special\s+edition)\b|\b(?:hard ?cover|paperback|deluxe(?:\s+edition)?|collector'?s(?:\s+edition)?|perfect(?:\s+edition)?|complete(?:\s+edition)?|kanzenban|omnibus(?:\s+edition)?|[2-9][- ]in[- ]1(?:\s+edition)?|edition)\b/gi;

function lineOf(text: string): CollectedEdition | null {
  // A one-off printing of a single volume ("Bleach 20th Anniversary Edition, Vol. 1").
  if (SPECIAL_PRINTING.test(text)) return 'special';
  if (/\ball[- ]in[- ]one\b/i.test(text)) return 'allinone';
  if (/\bblack edition\b/i.test(text)) return 'black';
  if (/\bdeluxe\b/i.test(text)) return 'deluxe';
  if (/\bcollector'?s\b/i.test(text)) return 'collector';
  if (/\bperfect edition\b/i.test(text)) return 'perfect';
  if (/\bcomplete edition\b|\bkanzenban\b/i.test(text)) return 'complete';
  if (/\bomnibus\b|\b[2-9][- ]in[- ]1\b/i.test(text)) return 'omnibus';
  const named = namedEdition(text);
  return named ? `${NAMED_EDITION_PREFIX}${named}` : null;
}

/** Words before "Edition" that don't name a line of books: formats, languages, printings. */
const NOT_A_LINE =
  /^(?:english|japanese|digital|kindle|ebook|e-book|paperback|hardcover|hardback|standard|regular|first|second|third|new|revised|reprint|library|international|us|uk|american|british|media|viz|yen|kodansha|tokyopop|vertical|seven|seas|dark|horse|press|comics|print|mass market|trade|value|school|reissue|anniversary)$/i;

/**
 * A line of books the publisher names its own way: "Fullmetal Alchemist (Fullmetal Edition),
 * Vol. 1" gives "Fullmetal Edition". One or two capitalised words before "Edition".
 */
const VIZBIG = 'VIZBIG Edition';
const NAMED_LINE = /\b((?:[A-Z][A-Za-z']*\s+)?[A-Z][A-Za-z']*)\s+Edition\b/;
function namedEdition(text: string): string | null {
  const m = text.match(NAMED_LINE);
  if (!m) return null;
  const words = m[1].split(/\s+/).filter((w) => !NOT_A_LINE.test(w));
  if (!words.length || NOT_A_LINE.test(m[1])) return null;
  // VIZ's 3-in-1 line, however a listing spells it ("Vizbig", "VizBig", "Kenshin Vizbig"):
  // one line, so the same books aren't split over three.
  if (words.some((w) => /^vizbig$/i.test(w))) return VIZBIG;
  return `${words.join(' ')} Edition`;
}

type OmnibusParts = {
  line: CollectedEdition;
  base: string;
  number: number | null;
  from: number | null;
  to: number | null;
  /** from/to were worked out from "N-in-1" and the number, not stated. */
  derived: boolean;
};

export function omnibusParts(text: string): OmnibusParts | null {
  // A book that says it includes several volumes is a collected one, even with no line named
  // ("Rurouni Kenshin, Vol. 9: Includes Vols. 25, 26, 27 And 28").
  const line = lineOf(text) ?? (includesSeveral(text) ? 'omnibus' : null);
  if (!line) return null;
  // Death Note's Black Edition is always two volumes a book, VIZ's VIZBIG Edition three.
  const perBook =
    Number(text.match(/\b([2-9])[- ]in[- ]1\b/i)?.[1]) ||
    (line === 'black' ? 2 : line === `${NAMED_EDITION_PREFIX}${VIZBIG}` ? 3 : null);
  let from: number | null = null;
  let to: number | null = null;
  let rest = text;
  let rangeAtVolume = false;
  const inc = rest.match(INCLUDES);
  if (inc && inc.index !== undefined) {
    const nums = (inc[1].match(/\d+/g) ?? []).map(Number);
    if (nums.length >= 2) [from, to] = [Math.min(...nums), Math.max(...nums)];
    rest = rest.slice(0, inc.index).replace(/[\s(,:;-]+$/, '');
  } else {
    const range = rest.match(RANGE);
    if (range && range.index !== undefined) {
      from = Number(range[1]);
      to = Number(range[2]);
      const open = rest.lastIndexOf('(', range.index);
      const close = rest.indexOf(')', range.index);
      if (open >= 0 && close > range.index && !rest.slice(open + 1, range.index).includes(')')) {
        // "(Vol. 1-3 Hardcover Omnibus)": drop the whole note.
        rest = rest.slice(0, open) + rest.slice(close + 1);
      } else {
        // "(Omnibus) Vol. 1-2": the range stands where the volume number would.
        rest = rest.slice(0, range.index);
        rangeAtVolume = true;
      }
    }
  }
  // The words that named the line ("Kenshin Vizbig Edition"), as lineOf read them.
  if (line.startsWith(NAMED_EDITION_PREFIX)) rest = rest.replace(NAMED_LINE, ' ');
  rest = rest
    .replace(LINE_WORDS, ' ')
    .replace(/[([]\s*[)\]]/g, ' ')
    .replace(/\s+/g, ' ')
    .trim();
  let base = rest;
  let number: number | null = null;
  const sp = rangeAtVolume ? null : splitVolume(rest);
  if (sp) {
    base = sp.base;
    number = sp.number;
  }
  if (from !== null && (to === null || to < from || to - from > 10)) [from, to] = [null, null];
  // The whole series in one book: book 1, holding every volume (how many isn't known here).
  if (line === 'allinone') return { line, base, number: 1, from: null, to: null, derived: false };
  if (number === null && from === null) return null;
  const stated = from !== null;
  if (number !== null && from === null && perBook) [from, to] = [(number - 1) * perBook + 1, number * perBook];
  // A special printing reprints the volume it's numbered as.
  if (line === 'special' && number !== null && from === null) [from, to] = [number, number];
  return { line, base, number, from, to, derived: !stated && from !== null };
}

/** Numbers one line of collected editions, merges duplicates and fills gaps in a regular run. */
function numberLine(line: CollectedEdition, list: ParsedOmnibus[]): ParsedOmnibus[] {
  // Special printings exist only for some volumes: numbered by the volume, no gaps filled.
  if (line === 'special') {
    const byVolume = new Map<number, ParsedOmnibus>();
    for (const o of list) if (o.number > 0 && !byVolume.has(o.number)) byVolume.set(o.number, o);
    return [...byVolume.values()].sort((a, b) => a.number - b.number);
  }
  // The same book found once with the volumes its listing states and once with worked-out ones.
  const stated = new Set(list.filter((o) => o.coversFrom !== null && !o.derivedRange && o.number).map((o) => o.number));
  list = list.filter((o) => !o.derivedRange || !stated.has(o.number));
  // The same book found once by number and once by range.
  const ranged = new Set(list.filter((o) => o.coversFrom !== null && o.number).map((o) => o.number));
  list = list.filter((o) => o.coversFrom !== null || !ranged.has(o.number));

  const withRange = list.filter((o) => o.coversFrom !== null).sort((a, b) => a.coversFrom! - b.coversFrom!);
  const size = withRange.length ? withRange[0].coversTo! - withRange[0].coversFrom! + 1 : 0;
  const uniform =
    size > 1 && withRange.every((o) => o.coversTo! - o.coversFrom! + 1 === size && (o.coversFrom! - 1) % size === 0);
  if (uniform) {
    for (const o of list) {
      if (!o.number && o.coversFrom !== null) o.number = (o.coversFrom - 1) / size + 1;
      if (o.coversFrom === null && o.number) [o.coversFrom, o.coversTo] = [(o.number - 1) * size + 1, o.number * size];
    }
  } else {
    let n = 0;
    for (const o of withRange) if (!o.number) o.number = ++n;
  }
  const out = new Map<number, ParsedOmnibus>();
  for (const o of list) {
    if (!(o.number > 0)) continue;
    const have = out.get(o.number);
    if (!have) {
      out.set(o.number, o);
      continue;
    }
    // The same book listed under two names: one copy, with what either listing knew.
    have.isbn ??= o.isbn;
    have.coverUrl ??= o.coverUrl;
    have.releaseDate ??= o.releaseDate;
    if (have.coversFrom === null && o.coversFrom !== null)
      [have.coversFrom, have.coversTo] = [o.coversFrom, o.coversTo];
  }
  const highest = Math.max(0, ...out.keys());
  for (let n = 1; n < highest; n++) {
    if (out.has(n)) continue;
    let [from, to] = uniform ? [(n - 1) * size + 1, n * size] : [null, null];
    // One book missing between two known ones, the gap the same size as a neighbour: it holds
    // the volumes in between (Shaman King's omnibus 9 is 25-27, between 22-24 and 28-30, though
    // the last books are 2-in-1s so the line isn't regular).
    const before = out.get(n - 1);
    const after = out.get(n + 1);
    if (from === null && before?.coversTo != null && after?.coversFrom != null) {
      const gap = after.coversFrom - before.coversTo - 1;
      const sizes = [before, after].map((o) => o.coversTo! - o.coversFrom! + 1);
      if (gap > 0 && sizes.includes(gap)) [from, to] = [before.coversTo + 1, after.coversFrom - 1];
    }
    out.set(n, {
      line,
      number: n,
      coversFrom: from,
      coversTo: to,
      releaseDate: null,
      approximateDate: false,
      isbn: null,
      coverUrl: null,
      inferred: true,
    });
  }
  return [...out.values()].sort((a, b) => a.number - b.number);
}

/**
 * A book listed both in a publisher's named line and as a plain omnibus ("Dragonball 3-in-1
 * Edition 3" is VIZBIG Edition 3, ISBN and all) belongs to the named line only.
 */
function withoutNamedIsbns(all: ParsedOmnibus[]): ParsedOmnibus[] {
  const named = new Set(all.filter((o) => o.line.startsWith(NAMED_EDITION_PREFIX) && o.isbn).map((o) => o.isbn));
  return all.filter((o) => o.line.startsWith(NAMED_EDITION_PREFIX) || !o.isbn || !named.has(o.isbn));
}

/**
 * One line holding two parts of a series, published separately: VIZ's Dragon Ball VIZBIG 1-5
 * and Dragon Ball Z VIZBIG 1-9 both come out as "VIZBIG Edition" for Dragon Ball (which covers
 * both). Books listed under a longer name ("Dragon Ball Z" after "Dragon Ball"), numbered over
 * the same numbers with other ISBNs, get a line of their own ("Dragon Ball Z VIZBIG Edition").
 * Their numbers count from the start of that part, so the volumes they hold are left unknown.
 */
function splitParts(all: ParsedOmnibus[], bases: Map<ParsedOmnibus, string>): ParsedOmnibus[] {
  for (const line of new Set(all.map((o) => o.line))) {
    const inLine = all.filter((o) => o.line === line && bases.has(o));
    const keys = [...new Set(inLine.map((o) => bases.get(o)!))];
    for (const longer of keys) {
      const shorter = keys.find((k) => k !== longer && longer.startsWith(`${k} `));
      if (!shorter) continue;
      const part = inLine.filter((o) => bases.get(o) === longer);
      const main = inLine.filter((o) => bases.get(o) === shorter);
      const mainIsbns = new Set(main.map((o) => o.isbn).filter(Boolean));
      if (part.some((o) => o.isbn && mainIsbns.has(o.isbn))) continue; // the same books, named two ways
      const clash = part.some((o) => o.isbn && main.some((m) => m.number === o.number && m.isbn && m.isbn !== o.isbn));
      if (!clash) continue;
      const label = line.startsWith(NAMED_EDITION_PREFIX)
        ? line.slice(NAMED_EDITION_PREFIX.length)
        : `${line[0].toUpperCase()}${line.slice(1)}`;
      const name = titleCase(longer);
      for (const o of part) {
        o.line = `${NAMED_EDITION_PREFIX}${name} ${label}`;
        o.coversFrom = null;
        o.coversTo = null;
        delete o.derivedRange;
      }
    }
  }
  return all;
}

/**
 * English collected editions of a series, from book listings. The singles each one
 * collects are kept when the listing says (or when "N-in-1" and the number give them).
 */
export function parseOmnibuses(listings: BookListing[], seriesTitles: string[]): ParsedOmnibus[] {
  const wanted = wantedKeys(seriesTitles);
  const found = new Map<string, ParsedOmnibus>();
  /** The name each book was listed under (a nameKey), for telling a series' parts apart. */
  const bases = new Map<ParsedOmnibus, string>();
  const notOmnibus = editionFilter(NOT_OMNIBUS, seriesTitles);
  for (const l of listings) {
    if (l.language && !['en', 'eng'].includes(l.language)) continue;
    if (l.isbn13 && !ENGLISH_ISBN.test(l.isbn13)) continue;
    const candidates = [l.title, [l.title, l.subtitle].filter(Boolean).join(', ')];
    if (candidates.some(notOmnibus)) continue;
    let parts: OmnibusParts | null = null;
    // The volumes a book holds are often only in the subtitle ("One Piece (Omnibus Edition),
    // Vol. 1" / "Includes vols. 1, 2 & 3"), so a reading with a range wins over the title alone.
    const rank = (x: OmnibusParts) => (x.from === null ? 0 : x.derived ? 1 : 2);
    for (const c of candidates) {
      const p = omnibusParts(c);
      if (!p || !wanted.has(matchKey(p.base))) continue;
      if (!parts || rank(p) > rank(parts)) parts = p;
      if (rank(parts) === 2) break;
    }
    if (!parts) continue;
    // Kept apart by the name it's listed under, so two parts of a series stay apart (see splitParts).
    const key = `${parts.line}|${nameKey(parts.base)}|${parts.from !== null ? `r${parts.from}-${parts.to}` : `n${parts.number}`}`;
    const { date, approximate } = listingDate(l);
    const prev = found.get(key);
    if (!prev) {
      found.set(key, {
        line: parts.line,
        number: parts.number ?? 0,
        coversFrom: parts.from,
        coversTo: parts.to,
        ...(parts.derived ? { derivedRange: true } : {}),
        releaseDate: date,
        approximateDate: approximate,
        isbn: l.isbn13 ?? null,
        coverUrl: l.thumbnail ?? null,
        inferred: false,
      });
      bases.set(found.get(key)!, nameKey(parts.base));
      continue;
    }
    if (
      date &&
      (!prev.releaseDate ||
        (prev.approximateDate && !approximate) ||
        (prev.approximateDate === approximate && date < prev.releaseDate))
    ) {
      prev.releaseDate = date;
      prev.approximateDate = approximate;
    }
    if (!prev.coverUrl && l.thumbnail && (!prev.isbn || !l.isbn13 || prev.isbn === l.isbn13))
      prev.coverUrl = l.thumbnail;
    prev.isbn ??= l.isbn13 ?? null;
    if (!prev.number && parts.number) prev.number = parts.number;
  }
  const all = splitParts(withoutNamedIsbns([...found.values()]), bases);
  const lines = [
    ...COLLECTED_EDITIONS,
    ...new Set(all.map((o) => o.line).filter((l) => l.startsWith(NAMED_EDITION_PREFIX))),
  ];
  return lines.flatMap((line) => {
    const list = all.filter((o) => o.line === line);
    return list.length ? numberLine(line, list) : [];
  });
}

/**
 * Splits a Wikipedia volume list into single volumes and omnibus editions. Wikipedia lists
 * Japanese volumes; when consecutive volumes share one English ISBN, they were published
 * together in English (e.g. Seven Seas' 2-in-1 editions).
 */
export function wikiEditions(
  wikitext: string,
  seriesTitles: string[],
  /** Only volumes in a section named after the series (for a list about a related work). */
  namedOnly = false,
): { volumes: ParsedVolume[]; omnibuses: ParsedOmnibus[]; digital: number[] } {
  const { volumes: all, digital } = wikiChosen(wikitext, seriesTitles, namedOnly);
  const volumes: ParsedVolume[] = [];
  const omnibuses: ParsedOmnibus[] = [];
  for (let i = 0; i < all.length; ) {
    const v = all[i];
    let j = i + 1;
    // Same book: same ISBN and same release date (a list sometimes repeats an ISBN by mistake).
    while (
      v.isbn &&
      j < all.length &&
      all[j].isbn === v.isbn &&
      all[j].number === all[j - 1].number + 1 &&
      (!v.releaseDate || !all[j].releaseDate || all[j].releaseDate === v.releaseDate)
    )
      j++;
    if (j - i > 1) {
      // An ISBN already used by an earlier book is a copy-paste slip: better no ISBN than a wrong cover.
      const reused = omnibuses.some((o) => o.isbn === v.isbn);
      omnibuses.push({
        ...v,
        isbn: reused ? null : v.isbn,
        line: 'omnibus',
        number: omnibuses.length + 1,
        coversFrom: v.number,
        coversTo: all[j - 1].number,
        coverUrl: null,
      });
    } else volumes.push(v);
    i = j;
  }
  // A series published in English as 2-in-1s often has its newest volume listed alone until
  // its partner is out (Vinland Saga 29). Count it as the next omnibus, not a lone single.
  const lastCovered = omnibuses.at(-1)?.coversTo ?? Infinity;
  if (omnibuses.length >= 2 && volumes.length && volumes.every((v) => v.number > lastCovered && v.isbn)) {
    for (const v of volumes.splice(0)) {
      omnibuses.push({
        ...v,
        line: 'omnibus',
        number: omnibuses.length + 1,
        coversFrom: v.number,
        coversTo: v.number,
        coverUrl: null,
      });
    }
  }
  return { volumes, omnibuses, digital };
}

/** Adds collected editions found in book listings to a reference list (from Wikipedia), matched by the volumes they collect. */
export function mergeOmnibuses(reference: ParsedOmnibus[], found: ParsedOmnibus[]): ParsedOmnibus[] {
  if (!reference.length) return found;
  const out = reference.map((o) => ({ ...o }));
  for (const f of found) {
    const sameLine = out.filter((o) => o.line === f.line);
    if (!sameLine.length) {
      out.push(f); // another line entirely (e.g. deluxe editions next to Wikipedia's omnibuses)
      continue;
    }
    if (f.inferred) continue;
    const same = sameLine.find(
      (o) => (f.coversFrom != null && o.coversFrom === f.coversFrom) || (f.isbn && o.isbn === f.isbn),
    );
    if (same) {
      if (!same.coverUrl && f.coverUrl && (!same.isbn || !f.isbn || same.isbn === f.isbn)) same.coverUrl = f.coverUrl;
      same.isbn ??= f.isbn;
    } else if (f.coversFrom != null && f.coversFrom > Math.max(...sameLine.map((o) => o.coversTo ?? 0))) {
      out.push({ ...f, number: sameLine.length + 1 });
    }
  }
  return out;
}

const SMALL_WORDS = new Set([
  'a',
  'an',
  'and',
  'as',
  'at',
  'but',
  'by',
  'for',
  'in',
  'of',
  'on',
  'or',
  'the',
  'to',
  'vs',
]);

/** "the devil's candy" → "The Devil's Candy"; names already in mixed case are kept. */
export function titleCase(name: string): string {
  if (/[A-Z]/.test(name) && /[a-z]/.test(name) && name !== name.toLowerCase()) return name;
  return name
    .toLowerCase()
    .split(/(\s+)/)
    .map((w, i) => (i > 0 && SMALL_WORDS.has(w) ? w : w.replace(/^\p{L}/u, (c) => c.toUpperCase())))
    .join('');
}

/** One row of a series' volumes, as the collected-books check reads it. */
export type ShelfRow = {
  number: number;
  edition: string;
  isbn: string | null;
  release_date: string | null;
  covers_from: number | null;
  covers_to: number | null;
};

/**
 * The books a regular N-in-1 omnibus line should have, worked out from the ones already known:
 * when most known books hold the same number of volumes, numbered in order (book n holds
 * volumes (n-1)*N+1 to n*N), the line runs until it covers the last English single, the final
 * book holding what's left (Bleach 3-in-1 25 is vols. 73-74). Returns each book that is missing,
 * has no ISBN, or doesn't say which volumes it holds. Empty for irregular lines.
 */
export function collectedGaps(
  rows: ShelfRow[],
  today: string,
  edition = 'omnibus',
): { size: number; gaps: { number: number; from: number; to: number; hasRow: boolean; hasIsbn: boolean }[] } {
  const omni = rows.filter((r) => r.edition === edition);
  const ranged = omni.filter((r) => r.covers_from != null && r.covers_to != null);
  if (ranged.length < 2) return { size: 0, gaps: [] };
  const counts = new Map<number, number>();
  for (const r of ranged) {
    const n = r.covers_to! - r.covers_from! + 1;
    counts.set(n, (counts.get(n) ?? 0) + 1);
  }
  const [size, agree] = [...counts.entries()].sort((a, b) => b[1] - a[1])[0];
  if (size < 2 || agree < 2) return { size: 0, gaps: [] };
  // Every book with a range must sit where the pattern puts it, or the line isn't regular.
  if (ranged.some((r) => r.covers_from !== (r.number - 1) * size + 1)) return { size: 0, gaps: [] };
  const last = Math.max(
    0,
    ...rows
      .filter((r) => r.edition === 'standard' && (r.isbn || (r.release_date && r.release_date <= today)))
      .map((r) => r.number),
  );
  if (!last) return { size: 0, gaps: [] };
  const gaps = [];
  for (let n = 1; n <= Math.ceil(last / size); n++) {
    const from = (n - 1) * size + 1;
    const to = Math.min(n * size, last);
    const row = omni.find((r) => r.number === n);
    if (row?.isbn && row.covers_from != null) continue;
    gaps.push({ number: n, from, to, hasRow: Boolean(row), hasIsbn: Boolean(row?.isbn) });
  }
  return { size, gaps };
}

/** A book a collected line is missing; from/to are null when the line isn't a regular N-in-1. */
export type LineGap = {
  edition: string;
  number: number;
  from: number | null;
  to: number | null;
  hasRow: boolean;
  hasIsbn: boolean;
  /** The line's regular size, or 0 for an irregular line. */
  size: number;
};

/**
 * The books missing from every numbered line of collected editions, not just the plain
 * omnibus: Deluxe, Collector's, Perfect, Complete, Black Edition and named lines (VIZBIG,
 * Colossal) too. A regular N-in-1 line is read as collectedGaps reads it, so it runs until it
 * covers the last single. Any other line of two or more known books runs at least to its
 * highest known book, so each number below that without a book is missing (Blade of the
 * Immortal Deluxe 6 holds vols. 16-19, so the line isn't regular, but book 5 can still be
 * missing). One-off printings (special, all-in-one) aren't numbered runs and aren't checked.
 */
export function lineGaps(
  rows: ShelfRow[],
  today: string,
  /** Collected books that came out in English only as ebooks ("omnibus:10", series.digital_only_books). */
  digitalOnly: readonly string[] = [],
  /** Lines that ended at a given book ("omnibus:3", series.line_ends): no book past it is missing. */
  lineEnds: readonly string[] = [],
): LineGap[] {
  const skip = new Set(digitalOnly);
  const ends = new Map(
    lineEnds.map((e) => [e.slice(0, e.lastIndexOf(':')), Number(e.slice(e.lastIndexOf(':') + 1))] as const),
  );
  return allLineGaps(rows, today).filter(
    (g) => !skip.has(`${g.edition}:${g.number}`) && !(g.number > (ends.get(g.edition) ?? Infinity)),
  );
}

function allLineGaps(rows: ShelfRow[], today: string): LineGap[] {
  const out: LineGap[] = [];
  const editions = new Set(
    rows.map((r) => r.edition).filter((e) => e !== 'standard' && e !== 'special' && e !== 'allinone'),
  );
  for (const edition of editions) {
    const regular = collectedGaps(rows, today, edition);
    if (regular.size) {
      for (const g of regular.gaps) out.push({ edition, size: regular.size, ...g });
      continue;
    }
    const line = rows.filter((r) => r.edition === edition);
    const known = line.filter((r) => r.isbn);
    if (known.length < 2) continue;
    const highest = Math.max(...known.map((r) => r.number));
    for (let n = 1; n < highest; n++) {
      const row = line.find((r) => r.number === n);
      if (row?.isbn) continue;
      out.push({
        edition,
        number: n,
        from: row?.covers_from ?? null,
        to: row?.covers_to ?? null,
        hasRow: Boolean(row),
        hasIsbn: false,
        size: 0,
      });
    }
  }
  return out;
}

/** What a publisher calls a line in a search ("Berserk Deluxe Edition 3"). */
export function lineSearchName(edition: string): string {
  if (edition.startsWith(NAMED_EDITION_PREFIX)) return edition.slice(NAMED_EDITION_PREFIX.length);
  const names: Record<string, string> = {
    omnibus: 'Omnibus',
    deluxe: 'Deluxe Edition',
    collector: "Collector's Edition",
    perfect: 'Perfect Edition',
    complete: 'Complete Edition',
    black: 'Black Edition',
  };
  return names[edition] ?? edition;
}
