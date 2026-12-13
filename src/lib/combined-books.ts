// One-off: a run of volumes printed in English only as one book, shown on the series page as
// a single entry among the singles ("Vol. 15–17") instead of three gaps plus an omnibus row.
// Keyed by AniList id. Other series and omnibus lines are left as they are.

export type CombinedBook = { from: number; to: number };

export const COMBINED_BOOKS: Record<number, CombinedBook[]> = {
  // Air Gear: Del Rey published vols. 15, 16 and 17 together as "Air Gear 15/16/17".
  30074: [{ from: 15, to: 17 }],
};

export function combinedBooks(anilistId: number | null | undefined): CombinedBook[] {
  return anilistId != null ? (COMBINED_BOOKS[anilistId] ?? []) : [];
}
