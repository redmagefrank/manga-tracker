// One-off: a run of volumes printed in English only as one book, shown on the series page as
// a single entry among the singles ("Vol. 15–17") instead of three gaps plus an omnibus row.
// Keyed by AniList id. Other series and omnibus lines are left as they are.

export type CombinedBook = { from: number; to: number };

export const COMBINED_BOOKS: Record<number, CombinedBook[]> = {
  // Air Gear: Del Rey published vols. 15, 16 and 17 together as "Air Gear 15/16/17".
  30074: [{ from: 15, to: 17 }],
  // The Wallflower (Yamato Nadeshiko Shichihenge): Kodansha published vols. 22, 23 and 24 together.
  30422: [{ from: 22, to: 24 }],
  // Don't Be Cruel: VIZ printed vols. 1-2 and 3-4 as 2-in-1s, then vols. 5 on singly.
  31964: [
    { from: 1, to: 2 },
    { from: 3, to: 4 },
  ],
};

/**
 * Series whose singles were filed in the same line as their combined books (the lookup saw
 * "2-in-1 Edition" on the first ones and took the whole run as one collected line): each book
 * of that line holding one volume is shown as that single ("Vol. 5"), after the combined ones.
 */
export const SINGLES_IN_COLLECTED_LINE = new Set([31964]);

/**
 * Turns each such book into an ordinary single numbered by its first volume (it keeps its
 * covers_from/to, so it can be labelled "Vol. 15–17"), and drops the empty singles it holds.
 */
export function withCombinedBooks<
  V extends {
    edition: string;
    number: number;
    covers_from: number | null;
    covers_to: number | null;
    source: string | null;
  },
>(anilistId: number | null | undefined, volumes: V[]): V[] {
  let out = volumes;
  const line = anilistId != null && SINGLES_IN_COLLECTED_LINE.has(anilistId);
  for (const { from, to } of combinedBooks(anilistId)) {
    const book = out.find((v) => v.edition !== 'standard' && v.covers_from === from && v.covers_to === to);
    if (!book) continue;
    out = out
      .filter((v) => !(v.edition === 'standard' && v.number >= from && v.number <= to && v.source !== 'manual'))
      .map((v) => (v === book ? { ...v, edition: 'standard', number: from } : v));
  }
  if (line) {
    const taken = new Set(out.filter((v) => v.edition === 'standard').map((v) => v.number));
    out = out.map((v) =>
      v.edition !== 'standard' && v.covers_from != null && v.covers_from === v.covers_to && !taken.has(v.covers_from)
        ? { ...v, edition: 'standard', number: v.covers_from }
        : v,
    );
  }
  return out;
}

export function combinedBooks(anilistId: number | null | undefined): CombinedBook[] {
  return anilistId != null ? (COMBINED_BOOKS[anilistId] ?? []) : [];
}
