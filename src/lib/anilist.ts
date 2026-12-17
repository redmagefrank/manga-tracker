// AniList GraphQL client: series search and details.
// Docs: https://anilist.gitbook.io/anilist-apiv2-docs

import { suggestSpelling } from '@shared/spelling.ts';

const ENDPOINT = 'https://graphql.anilist.co';

export type AniListManga = {
  id: number;
  title: { romaji: string | null; english: string | null; native: string | null };
  synonyms: string[];
  coverImage: { extraLarge: string | null; large: string | null; color: string | null };
  status: string | null;
  format: string | null;
  countryOfOrigin: string | null;
  volumes: number | null;
  chapters: number | null;
  startDate: { year: number | null } | null;
  externalLinks?: { site?: string | null; language: string | null }[] | null;
  isAdult?: boolean | null;
  popularity?: number | null;
  genres?: string[] | null;
};

const FIELDS = `
  id
  title { romaji english native }
  synonyms
  coverImage { extraLarge large color }
  status(version: 2)
  format
  countryOfOrigin
  volumes
  chapters
  startDate { year }
  externalLinks { site language }
  isAdult
  popularity
  genres
`;

async function query<T>(q: string, variables: Record<string, unknown>): Promise<T> {
  const res = await fetch(ENDPOINT, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json', Accept: 'application/json' },
    body: JSON.stringify({ query: q, variables }),
  });
  if (res.status === 429) throw new Error('AniList is rate limiting requests. Try again in a minute.');
  const json = await res.json();
  if (!res.ok || json.errors) {
    throw new Error(json.errors?.[0]?.message ?? `AniList request failed (${res.status})`);
  }
  return json.data as T;
}

/**
 * True when the series has an official English release. AniList only fills in the
 * English title for officially licensed works, and lists English publisher pages
 * (VIZ, Yen Press, Kodansha USA, ...) under external links.
 */
export function hasEnglishRelease(m: Pick<AniListManga, 'title' | 'externalLinks'>): boolean {
  return Boolean(m.title.english) || Boolean(m.externalLinks?.some((l) => l.language === 'English'));
}

/**
 * Searches manga, manhwa and manhua by any title (English, romaji or Japanese).
 * Light novels are left out. Series AniList knows to be out in English come first; the search
 * screen then keeps only the ones with English volumes (hasEnglishVolumes).
 */
export async function searchManga(search: string): Promise<AniListManga[]> {
  const media = await searchAniList(search);
  if (media.length || search.trim().length < 4) return media;
  // Nothing at all: perhaps a misspelling ("Rosen Maiden"). Search the name Wikipedia suggests.
  const fixed = await suggestSpelling(search);
  if (fixed) {
    const found = await searchAniList(fixed);
    if (found.length) return found;
  }
  // Still nothing: AniList may write the main name differently from the book ("Alice in the
  // Country of Hearts: My Fanatic Rabbit" is "...of the Heart: My Fanatic Rabbit" there), so
  // search the subtitle alone.
  const subtitle = search.split(/\s*:\s*|\s+[-–—]\s+/).slice(1).join(' ').trim();
  return subtitle.length >= 6 ? searchAniList(subtitle) : media;
}

async function searchAniList(search: string): Promise<AniListManga[]> {
  const data = await query<{ Page: { media: AniListManga[] } }>(
    `query ($search: String) {
      Page(perPage: 50) {
        media(search: $search, type: MANGA, format_in: [MANGA, ONE_SHOT], sort: SEARCH_MATCH) { ${FIELDS} }
      }
    }`,
    { search },
  );
  const media = data.Page.media;
  return [...media.filter(hasEnglishRelease), ...media.filter((m) => !hasEnglishRelease(m))];
}

/** Full details for these AniList ids, in one request (at most 50). */
export async function mangaByIds(ids: number[]): Promise<AniListManga[]> {
  if (!ids.length) return [];
  const data = await query<{ Page: { media: AniListManga[] } }>(
    `query ($ids: [Int]) { Page(perPage: 50) { media(id_in: $ids, type: MANGA) { ${FIELDS} } } }`,
    { ids: ids.slice(0, 50) },
  );
  return data.Page.media;
}

/**
 * Genres and main tags (rank 60+, no spoilers) for these AniList ids, 50 per request, for
 * the genre filter. The same rule the server uses.
 */
export async function genresAndTags(ids: number[]): Promise<Map<number, { genres: string[]; tags: string[] }>> {
  const out = new Map<number, { genres: string[]; tags: string[] }>();
  for (let i = 0; i < ids.length; i += 50) {
    const data = await query<{
      Page: {
        media: {
          id: number;
          genres: string[] | null;
          tags: { name: string; rank: number; isMediaSpoiler: boolean }[] | null;
        }[];
      };
    }>(
      `query ($ids: [Int]) { Page(perPage: 50) { media(id_in: $ids, type: MANGA) { id genres tags { name rank isMediaSpoiler } } } }`,
      { ids: ids.slice(i, i + 50) },
    );
    for (const m of data.Page.media) {
      out.set(m.id, {
        genres: m.genres ?? [],
        tags: (m.tags ?? []).filter((t) => t.rank >= 60 && !t.isMediaSpoiler).map((t) => t.name),
      });
    }
  }
  return out;
}

export async function getManga(id: number): Promise<AniListManga> {
  const data = await query<{ Media: AniListManga }>(`query ($id: Int) { Media(id: $id, type: MANGA) { ${FIELDS} } }`, {
    id,
  });
  return data.Media;
}

export function displayTitle(m: Pick<AniListManga, 'title'>): string {
  return m.title.english ?? m.title.romaji ?? m.title.native ?? 'Untitled';
}

/**
 * For the series with these AniList ids: their genres and the series AniList readers
 * recommend for them (top 10 each). Asked 50 at a time.
 */
export async function recommendationsFor(ids: number[]): Promise<
  {
    id: number;
    genres: string[];
    recommendations: {
      nodes: { rating: number; mediaRecommendation: (AniListManga & { genres?: string[] }) | null }[];
    };
  }[]
> {
  const out = [];
  for (let i = 0; i < ids.length; i += 50) {
    const data = await query<{ Page: { media: Awaited<ReturnType<typeof recommendationsFor>> } }>(
      `query ($ids: [Int]) {
        Page(perPage: 50) {
          media(id_in: $ids, type: MANGA) {
            id
            genres
            recommendations(perPage: 10, sort: RATING_DESC) {
              nodes { rating mediaRecommendation { ${FIELDS} genres } }
            }
          }
        }
      }`,
      { ids: ids.slice(i, i + 50) },
    );
    out.push(...data.Page.media);
  }
  return out;
}
