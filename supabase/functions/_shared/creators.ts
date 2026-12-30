// Who made a series, to tell its books from others of the same name, a light novel's above all:
// the novel names its own writer and illustrator, never the manga's artist. From AniList (many
// series in one request) or MangaUpdates. Server only.

/** One person: each way their name is written, as the words to look for in a book's authors. */
export type Person = string[][];
export type Creators = {
  /** Everyone credited with the story or the art. */
  all: Person[];
  /** Those who drew the manga, without the novel's writer and its character designer. */
  artists: Person[];
  /** Who designed the characters: usually the novel's illustrator, whom its record names. */
  designers?: Person[];
  /** The story is also a (light) novel, which may carry the same English title. */
  novel: boolean;
  /** Titles of the manga it comes from (or follows), and of the ones that come from it. */
  parents?: string[];
  spinOffs?: string[];
  /** How many volumes those have, by title, where it's known. */
  lengths?: Record<string, number>;
};

const QUERY = `query ($ids: [Int]) { Page(perPage: 50) { media(id_in: $ids, type: MANGA) {
  id source(version: 3) staff(perPage: 15) { edges { role node { name { full last native } } } }
  relations { edges { relationType(version: 2) node { type format volumes title { english romaji } } } } } } }`;

type Edge = { role?: string | null; node?: { name?: { full?: string | null; last?: string | null; native?: string | null } | null } | null };
export type AniListMedia = {
  id: number;
  source?: string | null;
  staff?: { edges?: Edge[] | null } | null;
  relations?: {
    edges?:
      | {
          relationType?: string | null;
          node?: {
            type?: string | null;
            format?: string | null;
            volumes?: number | null;
            title?: { english?: string | null; romaji?: string | null } | null;
          } | null;
        }[]
      | null;
  } | null;
};

/** A name's words, spelled one way: "Kouji Ōta" and "Koji Ota" are the same. */
export function nameWords(name: string): string[] {
  return name
    .normalize('NFD')
    .replace(/[\u0300-\u036f]/g, '')
    .toLowerCase()
    .replace(/ou|oo|oh(?![aeiouy])/g, 'o')
    .replace(/uu/g, 'u')
    .split(/[^\p{L}\p{N}]+/u)
    .filter(Boolean);
}

export const samePerson = (a: Person, b: Person) => a[0].join(' ') === b[0].join(' ');

/** Whether a book's authors include one of these people. */
export function namesOne(authors: readonly string[], people: readonly Person[]): boolean {
  const given = authors.map((a) => [...nameWords(a), nameWords(a).join('')]);
  return people.some((p) => p.some((name) => given.some((a) => name.every((w) => a.includes(w)))));
}

function sortCreators(people: { name: Person; role: string }[], novel: boolean): Creators {
  const known = people
    .map((p) => ({ ...p, name: p.name.filter((n) => n.join('').length >= 2) }))
    .filter((p) => p.name.length);
  const of = (re: RegExp) => known.filter((p) => re.test(p.role)).map((p) => p.name);
  const theirs = of(/original (?:story|creator|work|character)/i); // the novel's own people
  const drew = of(/\bart\b|artist/i).filter((a) => !theirs.some((t) => samePerson(a, t)));
  return {
    all: of(/story|art|original|author/i),
    artists: drew,
    designers: of(/character design/i).filter((d) => !drew.some((a) => samePerson(a, d))),
    novel,
  };
}

export function aniListCreators(m: AniListMedia): Creators {
  const people = (m.staff?.edges ?? [])
    .filter((e) => !/translat|edit|letter|assist|touch/i.test(e.role ?? ''))
    // The family name is enough beside the title; a pen name is used whole.
    .map((e) => ({
      role: e.role ?? '',
      name: [
        nameWords(e.node?.name?.last || e.node?.name?.full || ''),
        [nameWords(e.node?.name?.native ?? '').join('')],
      ],
    }));
  const novel =
    /NOVEL/.test((m.source ?? '').replace('VISUAL_NOVEL', '')) ||
    (m.relations?.edges ?? []).some(
      (e) => e.node?.format === 'NOVEL' && /^(?:SOURCE|ADAPTATION|ALTERNATIVE|PARENT)$/.test(e.relationType ?? ''),
    );
  const related = (re: RegExp) =>
    (m.relations?.edges ?? [])
      .filter((e) => re.test(e.relationType ?? '') && e.node?.type === 'MANGA' && e.node.format !== 'NOVEL')
      .flatMap((e) => [e.node?.title?.english, e.node?.title?.romaji])
      .filter((t): t is string => Boolean(t));
  return {
    ...sortCreators(people, novel),
    parents: related(/^(?:PARENT|PREQUEL|SOURCE)$/),
    spinOffs: related(/^(?:SIDE_STORY|SPIN_OFF|SEQUEL|ALTERNATIVE)$/),
    lengths: Object.fromEntries(
      (m.relations?.edges ?? []).flatMap(({ node }) =>
        node?.volumes ? [node.title?.english, node.title?.romaji].filter(Boolean).map((t) => [t, node.volumes]) : [],
      ),
    ),
  };
}

export type MangaUpdatesSeries = {
  authors?: { name?: string; type?: string }[];
  related_series?: { related_series_name?: string }[];
};

export function mangaUpdatesCreators(d: MangaUpdatesSeries): Creators {
  const people = (d.authors ?? []).map((a) => {
    // "ODA Eiichiro": the family name is in capitals. A name without one is used whole.
    const name = a.name ?? '';
    const family = name.split(/\s+/).filter((w) => w.length > 1 && w === w.toUpperCase() && /\p{L}/u.test(w));
    return { role: a.type ?? '', name: [nameWords(family.length ? family.join(' ') : name)] };
  });
  const related = (d.related_series ?? []).map((r) => r.related_series_name ?? '').filter(Boolean);
  return {
    ...sortCreators(people, related.some((r) => /\bnovel\)/i.test(r))),
    spinOffs: related.filter((r) => !/\bnovel\)/i.test(r)),
  };
}

/** Creators by series id. A series whose source didn't answer is missing, so it can be tried later. */
export async function creatorsOf(
  series: readonly { id: string; anilist_id: number | null; mu_id: number | null }[],
): Promise<Map<string, Creators>> {
  const out = new Map<string, Creators>();
  const ids = series.map((s) => s.anilist_id).filter((n): n is number => Boolean(n));
  for (let i = 0; i < ids.length; i += 50) {
    const res = await fetch('https://graphql.anilist.co', {
      method: 'POST',
      headers: { 'Content-Type': 'application/json', Accept: 'application/json' },
      body: JSON.stringify({ query: QUERY, variables: { ids: ids.slice(i, i + 50) } }),
      signal: AbortSignal.timeout(15000),
    }).catch(() => null);
    const media: AniListMedia[] = res?.ok ? ((await res.json().catch(() => null))?.data?.Page?.media ?? []) : [];
    if (res && !res.ok) await res.body?.cancel();
    for (const s of series) {
      const m = media.find((x) => x.id === s.anilist_id);
      if (m) out.set(s.id, aniListCreators(m));
    }
  }
  for (const s of series) {
    if (s.anilist_id || !s.mu_id) continue;
    const res = await fetch(`https://api.mangaupdates.com/v1/series/${s.mu_id}`, {
      signal: AbortSignal.timeout(10000),
    }).catch(() => null);
    if (res?.ok) {
      const d = await res.json().catch(() => null);
      if (d) out.set(s.id, mangaUpdatesCreators(d));
    } else await res?.body?.cancel();
  }
  return out;
}
