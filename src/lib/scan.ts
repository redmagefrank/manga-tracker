// Barcode scanning: which barcodes are book ISBNs, and the answer to "do I own it?".
// Pure (importing only other pure files) so it can be unit tested with plain Node.

import { bookLabel } from './calendar.ts';
import { classifyVolumes, isCollected, type VolumeInput } from './collection.ts';
import { exactlyHeld } from './exact-contents.ts';

/** The last digit of an EAN-13, worked out from the first twelve. */
const checkDigit13 = (body: string) =>
  (10 - ([...body].reduce((sum, d, i) => sum + Number(d) * (i % 2 ? 3 : 1), 0) % 10)) % 10;

const validEan13 = (s: string) => /^\d{13}$/.test(s) && checkDigit13(s.slice(0, 12)) === Number(s[12]);

/** A book's EAN-13: 978 or 979, except 979-0, which is printed music. */
const isBookEan = (s: string) => validEan13(s) && /^97(8|9[1-9])/.test(s);

/**
 * What a scanned barcode is: a book's ISBN, 'store' for any other product barcode (older manga
 * have a shop's UPC on the back and the ISBN inside the front cover), or null for a misread.
 */
export function readBarcode(data: string): { isbn: string } | 'store' | null {
  const digits = data.trim();
  if (isBookEan(digits)) return { isbn: digits };
  if (/^\d{12}$/.test(digits)) return validEan13(`0${digits}`) ? 'store' : null;
  return validEan13(digits) ? 'store' : null;
}

/** The ISBN-13 for a typed ISBN (10 or 13 digits, dashes and spaces ignored), or null when it isn't one. */
export function typedIsbn(text: string): string | null {
  const s = text.replace(/[\s\-‐-–]/g, '').toUpperCase();
  if (isBookEan(s)) return s;
  if (!/^\d{9}[\dX]$/.test(s)) return null;
  const sum = [...s].reduce((acc, d, i) => acc + (d === 'X' ? 10 : Number(d)) * (10 - i), 0);
  if (sum % 11) return null;
  const body = `978${s.slice(0, 9)}`;
  return body + checkDigit13(body);
}

/** "Vol. 3", "Vol. 15–17" (volumes printed as one book) or "Omnibus 2 (vols. 4–6)". */
export function scanLabel(v: Pick<VolumeInput, 'number' | 'edition' | 'coversFrom' | 'coversTo'>): string {
  const from = v.coversFrom ?? null;
  const to = v.coversTo ?? null;
  if (!isCollected(v.edition) && from != null && to != null && to > from) return `Vol. ${from}–${to}`;
  return bookLabel({ number: v.number, edition: v.edition ?? 'standard', coversFrom: from, coversTo: to });
}

/** "vol. 4", "vols. 4–6", "vols. 1, 3 and 5–7". */
export function volumeList(numbers: number[]): string {
  const runs: [number, number][] = [];
  for (const n of [...numbers].sort((a, b) => a - b)) {
    const last = runs[runs.length - 1];
    if (last && n === last[1] + 1) last[1] = n;
    else runs.push([n, n]);
  }
  const parts = runs.map(([a, b]) => (a === b ? String(a) : `${a}–${b}`));
  const text = parts.length > 1 ? `${parts.slice(0, -1).join(', ')} and ${parts[parts.length - 1]}` : parts[0];
  return `${numbers.length === 1 ? 'vol.' : 'vols.'} ${text}`;
}

export type ScanAnswer = {
  /**
   * yes: this very book is marked owned. inside: not this book, but everything in it is on the
   * shelf another way. part: some of it is. no: none of it.
   */
  own: 'yes' | 'inside' | 'part' | 'no';
  title: string;
  detail: string | null;
};

/**
 * "Do I own it?" for one of a series' books. Pass every book of the series: a single can be
 * owned inside an omnibus, and an omnibus can hold singles you already have. Only collected books
 * whose volume list is exact count either way (see exact-contents).
 */
export function scanAnswer<V extends VolumeInput>(volumes: V[], book: V, today: string): ScanAnswer {
  if (book.owned) return { own: 'yes', title: 'You own it', detail: null };
  const waiting = book.preordered ? 'You marked it preordered.' : null;
  const views = classifyVolumes(volumes, today);

  if (!isCollected(book.edition)) {
    const view = views.find((v) => !isCollected(v.edition) && v.edition === book.edition && v.number === book.number);
    if (view?.viaOmnibus)
      return { own: 'inside', title: 'You have it in another book', detail: `It's inside your ${view.omnibusLabel}.` };
    if (view?.partial)
      return {
        own: 'part',
        title: 'You have part of it',
        detail: `Your ${view.partial.owned.join(' and ')} holds some of it; the rest is in ${view.partial.missing.join(' and ')}.`,
      };
    return { own: 'no', title: "You don't own it", detail: waiting };
  }

  const rows = volumes.map((v) => ({
    v,
    number: v.number,
    edition: v.edition ?? 'standard',
    source: v.source ?? null,
    covers_from: v.coversFrom ?? null,
    covers_to: v.coversTo ?? null,
  }));
  const holds = [...exactlyHeld(rows)].find(([r]) => r.v === book)?.[1] ?? [];
  const singles = views.filter((v) => (!v.edition || v.edition === 'standard') && holds.includes(v.number));
  const have = singles.filter((v) => v.state === 'owned').map((v) => v.number);
  if (have.length && have.length === holds.length)
    return {
      own: 'inside',
      title: "You have what's in it",
      detail: `You don't own this book, but you already have ${volumeList(have)}.`,
    };
  if (have.length)
    return {
      own: 'part',
      title: 'You have part of it',
      detail: `You already have ${volumeList(have)}, and not ${volumeList(holds.filter((n) => !have.includes(n)))}.`,
    };
  return { own: 'no', title: "You don't own it", detail: waiting };
}

/** How long a barcode must be out of view before the same one counts as scanned again. */
export const RESCAN_MS = 3000;

/** The camera reports a barcode many times a second: true only when it has newly come into view. */
export function newlySeen(last: { code: string; at: number } | null, code: string, now: number): boolean {
  return !last || last.code !== code || now - last.at > RESCAN_MS;
}
