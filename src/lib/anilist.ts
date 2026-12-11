// AniList GraphQL client: series search and details.
// Docs: https://anilist.gitbook.io/anilist-apiv2-docs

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
};

const FIELDS = `
  id
  title { romaji english native }
  synonyms
  coverImage { extraLarge large color }
  status
  format
  countryOfOrigin
  volumes
  chapters
  startDate { year }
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

/** Searches manga, manhwa, manhua and light novels by any title (English, romaji or Japanese). */
export async function searchManga(search: string): Promise<AniListManga[]> {
  const data = await query<{ Page: { media: AniListManga[] } }>(
    `query ($search: String) {
      Page(perPage: 20) {
        media(search: $search, type: MANGA, sort: SEARCH_MATCH) { ${FIELDS} }
      }
    }`,
    { search },
  );
  return data.Page.media;
}

export async function getManga(id: number): Promise<AniListManga> {
  const data = await query<{ Media: AniListManga }>(
    `query ($id: Int) { Media(id: $id, type: MANGA) { ${FIELDS} } }`,
    { id },
  );
  return data.Media;
}

export function displayTitle(m: Pick<AniListManga, 'title'>): string {
  return m.title.english ?? m.title.romaji ?? m.title.native ?? 'Untitled';
}
