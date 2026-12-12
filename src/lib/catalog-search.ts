// Search beyond AniList: English editions built into the app (ones the catalogues can't tell
// apart from another edition), and series found in Open Library's book catalogue (for ones
// AniList doesn't have, like the American manga Devil's Candy).

import { matchKey, openLibraryListings, splitVolume } from '@shared/volume-parse.ts';

export type KnownEdition = {
  key: string;
  title: string;
  note: string;
  publisher: string;
  /** Names it's searched by. */
  names: string[];
  /** Volume ISBNs in order, volume 1 first. */
  isbns: string[];
};

export const KNOWN_EDITIONS: KnownEdition[] = [
  {
    key: 'pretty-guardian-sailor-moon-kodansha',
    title: 'Pretty Guardian Sailor Moon',
    note: 'Kodansha edition, 12 volumes (2011–2013)',
    publisher: 'Kodansha',
    names: ['Pretty Guardian Sailor Moon', 'Sailor Moon', 'Bishoujo Senshi Sailor Moon', 'Pretty Soldier Sailor Moon'],
    isbns: [
      '9781935429746',
      '9781935429753',
      '9781935429760',
      '9781612620008',
      '9781612620015',
      '9781612620022',
      '9781612620039',
      '9781612620046',
      '9781612620053',
      '9781612620060',
      '9781612620077',
      '9781612620084',
    ],
  },
];

/** Built-in editions whose names contain what was typed (or the other way round). */
export function knownEditions(query: string): KnownEdition[] {
  const q = matchKey(query);
  if (q.length < 4) return [];
  return KNOWN_EDITIONS.filter((e) => e.names.some((n) => matchKey(n).includes(q) || q.includes(matchKey(n))));
}

export type CatalogSeries = { name: string; volumes: number; coverIsbn: string | null };

/** Series with numbered English volumes in Open Library whose name matches the search. */
export async function searchCatalog(query: string): Promise<CatalogSeries[]> {
  const params = new URLSearchParams({
    q: query,
    fields: 'title,subtitle,publish_date,isbn,language,cover_i',
    limit: '80',
  });
  const res = await fetch(`https://openlibrary.org/search.json?${params}`);
  if (!res.ok) return [];
  const json = await res.json();
  const q = matchKey(query);
  const groups = new Map<string, { names: Map<string, number>; numbers: Map<number, string | null> }>();
  for (const l of openLibraryListings(json.docs ?? [])) {
    if (l.language && l.language !== 'en') continue;
    const split = splitVolume(l.title);
    if (!split) continue;
    const name = split.base.replace(/[\s,:;-]+$/, '').trim();
    const key = matchKey(name);
    if (key.length < 3 || !(key.includes(q) || q.includes(key))) continue;
    const g = groups.get(key) ?? { names: new Map(), numbers: new Map() };
    g.names.set(name, (g.names.get(name) ?? 0) + 1);
    if (!g.numbers.get(split.number)) g.numbers.set(split.number, l.isbn13);
    groups.set(key, g);
  }
  return [...groups.values()]
    .filter((g) => g.numbers.size >= 2) // a lone "2" is usually a novel sequel, not a manga series
    .map((g) => ({
      name: [...g.names.entries()].sort((a, b) => b[1] - a[1])[0][0],
      volumes: Math.max(...g.numbers.keys()),
      coverIsbn: g.numbers.get(Math.min(...g.numbers.keys())) ?? null,
    }))
    .sort((a, b) => b.volumes - a.volumes)
    .slice(0, 8);
}
