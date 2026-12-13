// The wishlist as plain text, for sending to friends through the phone's share menu.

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
