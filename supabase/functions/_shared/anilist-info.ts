// The writers and artists of a series and its volume count, from AniList. Used to search the
// book catalogues by author when a series' name alone is too common to find its books
// ("Model"). Works in the app and on the server. Never throws.

export type AniListInfo = {
  authors: string[];
  volumes: number | null;
  format: string | null;
  status: string | null;
  /** Year the series began in Japan: no English edition of it can be older. */
  startYear: number | null;
};

const QUERY = `query ($id: Int) { Media(id: $id, type: MANGA) {
  volumes format status(version: 2) startDate { year } staff(perPage: 10) { edges { role node { name { full last } } } } } }`;

type Edge = { role?: string; node?: { name?: { full?: string | null; last?: string | null } } };

/** Family names of the people credited with the story or art (not translators or editors). */
export function creatorSurnames(edges: Edge[]): string[] {
  const out: string[] = [];
  for (const e of edges) {
    const role = e.role ?? '';
    if (!/story|art|original/i.test(role) || /translat|edit|letter|assist/i.test(role)) continue;
    const full = e.node?.name?.full?.trim() ?? '';
    // AniList writes names given name first; a single name (a pen name) is used whole.
    const last = e.node?.name?.last?.trim() || full.split(/\s+/).pop() || '';
    if (last.length >= 2 && !out.includes(last)) out.push(last);
  }
  return out.slice(0, 2);
}

export async function aniListInfo(id: number | null | undefined): Promise<AniListInfo | null> {
  if (!id) return null;
  try {
    const res = await fetch('https://graphql.anilist.co', {
      method: 'POST',
      headers: { 'Content-Type': 'application/json', Accept: 'application/json' },
      body: JSON.stringify({ query: QUERY, variables: { id } }),
      signal: AbortSignal.timeout(10000),
    });
    if (!res.ok) {
      await res.body?.cancel();
      return null;
    }
    const m = (await res.json())?.data?.Media;
    if (!m) return null;
    return {
      authors: creatorSurnames(m.staff?.edges ?? []),
      volumes: m.volumes ?? null,
      format: m.format ?? null,
      status: m.status ?? null,
      startYear: m.startDate?.year ?? null,
    };
  } catch {
    return null;
  }
}
