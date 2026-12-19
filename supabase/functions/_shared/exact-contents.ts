// Which collected books say exactly which single volumes they hold. Only those may mark a
// single as owned (or read), hide an empty single, or stop the sweep from looking one up.
// Pure, no imports: the same file is copied to supabase/functions/_shared/exact-contents.ts for
// the server (a test checks the two match).
//
// A book's list is exact when either:
// - it was entered by hand from the publisher's own listing (source 'manual'), or
// - its line is a plain N-in-1 of consecutive volumes: book k holds ((k-1)N+1)..kN, and only the
//   line's last book may hold fewer or more (Tokyo Revengers' last 2-in-1 holds 29-31).
// Either way, a line that reaches past the series' last single is numbered another way (Ranma ½'s
// 2-in-1s follow the 38 Japanese volumes, VIZ's singles stop at 36; Dragon Ball's 3-in-1s run
// on through Dragon Ball Z), so none of its books marks a single.
// Ranges worked out any other way (a page-count guess, one listing's wording, a gap filled by
// elimination) are kept and shown, but they don't stand for the singles.

export type ContentsRow = {
  number: number;
  edition: string;
  source?: string | null;
  covers_from?: number | null;
  covers_to?: number | null;
};

const ranged = (r: ContentsRow) => r.covers_from != null && r.covers_to != null && r.covers_to >= r.covers_from;

/** Why a line's books don't count, or null when they may (each book is then checked on its own). */
export function lineMismatch(rows: ContentsRow[], edition: string): string | null {
  const singles = rows.filter((r) => r.edition === 'standard');
  if (!singles.length) return null;
  const lastSingle = Math.max(...singles.map((r) => r.number));
  const reach = Math.max(0, ...rows.filter((r) => r.edition === edition && ranged(r)).map((r) => r.covers_to!));
  return reach > lastSingle ? `reaches vol. ${reach}, past the last single (vol. ${lastSingle})` : null;
}

/** True when the line is a plain N-in-1 run of consecutive volumes, as far as its books say. */
export function isPlainRun(rows: ContentsRow[], edition: string): boolean {
  const line = rows.filter((r) => r.edition === edition && ranged(r)).sort((a, b) => a.number - b.number);
  if (!line.length) return false;
  const first = line[0];
  const size = first.covers_to! - first.covers_from! + 1;
  const last = Math.max(...rows.filter((r) => r.edition === edition).map((r) => r.number));
  return line.every((r) => {
    if (r.covers_from !== (r.number - 1) * size + 1) return false;
    return r.number === last || r.covers_to! - r.covers_from! + 1 === size;
  });
}

/**
 * The collected books of a series whose volume lists are exact (see the top of this file),
 * as a test on a row. Rows of other series must not be passed in together.
 */
export function exactContents<R extends ContentsRow>(rows: R[]): (r: R) => boolean {
  const verdict = new Map<string, { plain: boolean; ok: boolean }>();
  for (const edition of new Set(rows.filter((r) => r.edition !== 'standard').map((r) => r.edition)))
    verdict.set(edition, { plain: isPlainRun(rows, edition), ok: !lineMismatch(rows, edition) });
  // Two books of a line may share one volume where one ends and the next begins (Hellsing
  // Deluxe 2 holds vols. 5-8 and Deluxe 3 vols. 8-10, each part of vol. 8). Sharing more than
  // that means one of the two lists is wrong (Bleach 3-in-1 25 once said 49-50, inside 17's
  // 49-51), and neither book counts until it's fixed.
  const clash = new Set<R>();
  const books = rows.filter((r) => r.edition !== 'standard' && ranged(r));
  for (const a of books)
    for (const b of books) {
      if (a === b || a.edition !== b.edition) continue;
      const shared = Math.min(a.covers_to!, b.covers_to!) - Math.max(a.covers_from!, b.covers_from!) + 1;
      const edge = shared === 1 && (a.covers_to === b.covers_from || b.covers_to === a.covers_from);
      if (shared > 0 && !edge) clash.add(a);
    }
  return (r) => {
    if (r.edition === 'standard' || !ranged(r) || clash.has(r)) return false;
    const line = verdict.get(r.edition);
    if (!line?.ok) return false;
    return r.source === 'manual' || line.plain;
  };
}

/**
 * Single-volume numbers each exact collected book holds, by book. A volume held by two books of
 * the same line (Hellsing Deluxe 2 and 3 each hold part of vol. 8) is listed under both.
 */
export function exactlyHeld<R extends ContentsRow>(rows: R[]): Map<R, number[]> {
  const exact = exactContents(rows);
  const out = new Map<R, number[]>();
  for (const r of rows) {
    if (!exact(r)) continue;
    const nums: number[] = [];
    for (let n = r.covers_from!; n <= r.covers_to!; n++) nums.push(n);
    out.set(r, nums);
  }
  return out;
}
