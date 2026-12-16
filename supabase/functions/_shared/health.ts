// Spots series whose volume list or covers look wrong, in words for the person. Used by the
// alert job's weekly health check (which retries first and records what's left) and tested
// on its own.

export type HealthVolume = {
  number: number;
  edition: string;
  isbn: string | null;
  source: string;
  release_date: string | null;
  cover_path: string | null;
  cover_checked_at: string | null;
  /** Collected editions: the single volumes inside. */
  covers_from?: number | null;
  covers_to?: number | null;
};

export type HealthInput = {
  volumes: HealthVolume[];
  /** English volumes MangaUpdates lists, when it gives a count. */
  englishVolumes?: number | null;
  today: string;
};

/** What's wrong with a series' list, or [] when it looks fine. */
export function healthProblems({ volumes, englishVolumes, today }: HealthInput): string[] {
  const out: string[] = [];
  const books = volumes.filter((v) => v.isbn || v.source === 'manual');
  if (!books.length) {
    out.push('No English volumes found');
    return out;
  }
  const standard = volumes.filter((v) => v.edition === 'standard');
  const highest = Math.max(0, ...standard.filter((v) => v.isbn || v.source === 'manual').map((v) => v.number));
  // Singles printed in English only inside a collected book (Air Gear 15-17 came out as one
  // 3-in-1) have no book of their own, and that's right.
  const inCollected = (n: number) =>
    volumes.some(
      (o) =>
        o.edition !== 'standard' &&
        o.isbn &&
        o.covers_from != null &&
        o.covers_to != null &&
        o.covers_from <= n &&
        n <= o.covers_to,
    );
  const gaps = standard
    .filter((v) => v.number < highest && !v.isbn && v.source !== 'manual' && !inCollected(v.number))
    .map((v) => v.number)
    .sort((a, b) => a - b);
  if (gaps.length) out.push(`No book found for ${volumeList(gaps)}`);
  // Collected editions are numbered their own way, so the count is only compared for singles.
  const collected = books.some((v) => v.edition !== 'standard');
  if (englishVolumes && !collected && highest < englishVolumes)
    out.push(`MangaUpdates lists ${englishVolumes} English volumes; books found up to vol. ${highest}`);
  // Collected books saved without the volumes they hold: owning one can't fill in the singles.
  // Checked per line of editions. Not flagged: a line of one book (a one-off printing, such as
  // a lone collector's or anniversary edition, Naruto's), or a line with more books than could
  // each hold two of these singles (Rozen Maiden's seven Collector's Editions gather a revised,
  // longer run than Tokyopop's eight volumes): neither is a set of omnibuses of these singles.
  const noRange: number[] = [];
  if (standard.length) {
    for (const edition of new Set(volumes.filter((v) => v.edition !== 'standard').map((v) => v.edition))) {
      const line = volumes.filter((v) => v.edition === edition);
      const missing = line.filter((v) => v.covers_from == null);
      if (!missing.length || line.length < 2 || line.length * 2 > standard.length) continue;
      noRange.push(...missing.map((v) => v.number));
    }
    noRange.sort((a, b) => a - b);
  }
  if (noRange.length) out.push(`Not known which volumes are inside the collected books, for ${volumeList(noRange)}`);
  // A single whose ISBN comes from another publisher than the volumes on both sides of it, when
  // those two agree: most likely another book's or edition's number (a box set, a library
  // rebind, a different printing), which gives a real-looking but wrong cover. A change of
  // publisher part for a run of volumes (VIZ moved from 1-59116 to 1-4215) isn't flagged, and
  // ISBNs set by hand are trusted.
  const withIsbn = standard.filter((v) => v.isbn).sort((a, b) => a.number - b.number);
  const prefix = (isbn: string) => isbn.replace(/[^\dX]/gi, '').slice(0, 7);
  const oddPublisher = withIsbn
    .filter((v, i) => {
      const before = withIsbn[i - 1];
      const after = withIsbn[i + 1];
      if (!before || !after || v.source === 'manual') return false;
      const p = prefix(v.isbn!);
      return prefix(before.isbn!) === prefix(after.isbn!) && p !== prefix(before.isbn!);
    })
    .map((v) => v.number);
  if (oddPublisher.length)
    out.push(`ISBN from a different publisher than the volumes around it, for ${volumeList(oddPublisher)}`);
  // Released books the cover search has looked at and found nothing for.
  const noCover = volumes
    .filter((v) => v.isbn && !v.cover_path && v.cover_checked_at && v.release_date && v.release_date <= today)
    .map((v) => v.number)
    .sort((a, b) => a - b);
  if (noCover.length) out.push(`No cover found for ${volumeList(noCover)}`);
  return out;
}

/**
 * Problems the app shows as soon as a series is opened, without waiting for the weekly check:
 * volumes listed but not one book (ISBN) found for any of them, as for Barrage, which looked
 * finished with a lone vol. 1 and no cover.
 */
export function immediateProblems(volumes: Pick<HealthVolume, 'isbn' | 'source'>[]): string[] {
  return volumes.length && !volumes.some((v) => v.isbn || v.source === 'manual') ? ['No English volumes found'] : [];
}

/** [1,2,3,5] → "vol. 1–3, 5" */
export function volumeList(numbers: number[]): string {
  const parts: string[] = [];
  for (let i = 0; i < numbers.length; i++) {
    let j = i;
    while (j + 1 < numbers.length && numbers[j + 1] === numbers[j] + 1) j++;
    parts.push(j > i ? `${numbers[i]}–${numbers[j]}` : String(numbers[i]));
    i = j;
  }
  return `vol. ${parts.slice(0, 6).join(', ')}${parts.length > 6 ? '…' : ''}`;
}

/**
 * The stored problems that the series' volumes still show now. Used when the app loads a
 * series, so a warning goes away as soon as its cause is fixed, not at the next weekly check.
 * Never adds a problem the check didn't report.
 */
export function stillProblems(stored: string[], input: HealthInput): string[] {
  if (!stored.length) return stored;
  const now = healthProblems(input);
  const kind = (p: string) => p.replace(/ for .*$/, '');
  const highest = Math.max(
    0,
    ...input.volumes.filter((v) => v.edition === 'standard' && (v.isbn || v.source === 'manual')).map((v) => v.number),
  );
  return stored.flatMap((p) => {
    const count = p.match(/^MangaUpdates lists (\d+)/);
    if (count) return highest < Number(count[1]) ? [p] : [];
    const fresh = now.find((n) => kind(n) === kind(p));
    return fresh ? [fresh] : [];
  });
}
