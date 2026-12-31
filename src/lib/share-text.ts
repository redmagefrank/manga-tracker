// The wishlist as plain text, for sending to friends through the phone's share menu,
// and lists of volume numbers in words.

import { editionLabel, isCollected, type VolumeInput } from './collection.ts';

export type WishLine = { title: string; note?: string | null; releasedCount: number };
export type MissingLine = { title: string; numbers: number[]; word: 'Vol.' | 'Omnibus' };

/** [1, 2, 3, 5, 7, 8] → "1–3, 5, 7–8". */
export function numberRanges(numbers: number[]): string {
  const sorted = [...new Set(numbers)].sort((a, b) => a - b);
  const parts: string[] = [];
  for (let i = 0; i < sorted.length; ) {
    let j = i;
    while (j + 1 < sorted.length && sorted[j + 1] === sorted[j] + 1) j++;
    parts.push(j > i ? `${sorted[i]}–${sorted[j]}` : `${sorted[i]}`);
    i = j + 1;
  }
  return parts.join(', ');
}

/**
 * Missing volumes in the publisher's English numbering, runs as ranges: "vol. 1, 5–27". For a
 * series published as 2-in-1s that is the 2-in-1s' own numbers; other collected-only lines say
 * their name and what they hold ("deluxe 2–3 (vols. 4–9)"). Expects them in order.
 */
export function missingLabel(vols: Pick<VolumeInput, 'number' | 'edition' | 'coversFrom' | 'coversTo'>[]): string {
  const edition = vols[0]?.edition;
  const named = isCollected(edition) && edition !== 'omnibus';
  // Books in a row, each with the volumes it holds when those are shown.
  const runs: { numbers: number[]; from: number | null; to: number | null }[] = [];
  for (const v of vols) {
    const several = v.coversFrom != null && v.coversTo != null && v.coversTo > v.coversFrom;
    // One book among the singles holding several of them (Air Gear 15–17) is named by its volumes.
    const combined = !isCollected(v.edition) && several;
    const from = named || combined ? (v.coversFrom ?? null) : null;
    const to = from === null ? null : (v.coversTo ?? from);
    const last = runs.at(-1);
    const follows =
      last &&
      v.number === last.numbers.at(-1)! + 1 &&
      (from === null ? last.from === null : named && last.to !== null && from === last.to + 1);
    if (follows) {
      last.numbers.push(v.number);
      last.to = to;
    } else runs.push({ numbers: [v.number], from, to });
  }
  const parts = runs.map(({ numbers, from, to }) => {
    if (from === null) return numberRanges(numbers);
    const holds = from === to ? `${from}` : `${from}–${to}`;
    return named ? `${numberRanges(numbers)} (${from === to ? 'vol.' : 'vols.'} ${holds})` : holds;
  });
  return `${named ? (editionLabel(edition) ?? 'edition').toLowerCase() : 'vol.'} ${parts.join(', ')}`;
}

export function wishlistText(wish: WishLine[], missing: MissingLine[]): string {
  const lines = ['📚 My manga wishlist', ''];
  if (wish.length) {
    lines.push('Series I want to start:');
    for (const w of wish) {
      const out =
        w.releasedCount > 0
          ? ` (${w.releasedCount} volume${w.releasedCount === 1 ? '' : 's'} out, start at Vol. 1)`
          : '';
      lines.push(`• ${w.title}${out}`);
      const note = w.note?.trim();
      if (note) lines.push(`   Note: ${note}`);
    }
  }
  if (missing.length) {
    if (wish.length) lines.push('');
    lines.push('Missing from series I collect:');
    for (const m of missing) {
      const plural =
        m.word === 'Vol.'
          ? m.numbers.length === 1
            ? 'Vol.'
            : 'Vols.'
          : m.numbers.length === 1
            ? 'Omnibus'
            : 'Omnibuses';
      lines.push(`• ${m.title}: ${plural} ${numberRanges(m.numbers)}`);
    }
  }
  if (!wish.length && !missing.length) lines.push('Nothing on it right now.');
  return lines.join('\n');
}
