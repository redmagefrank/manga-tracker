// Where volume covers come from, shared by the app and the alert job (which copies a
// verified cover of each volume into Supabase Storage, so every device loads the same one).

// Google Books serves a 128-pixel-wide thumbnail unless asked for more: fife=w800 gets up to
// 800 pixels wide when Google has a larger scan.
const GOOGLE_SIZE = '&fife=w800';

/** Google Books thumbnails: force https, drop the page-curl effect and ask for a large copy. */
export function cleanGoogleCover(url: string): string {
  const clean = url
    .replace(/^http:/, 'https:')
    .replace(/&edge=curl/g, '')
    .replace(/zoom=\d/, 'zoom=1')
    .replace(/&fife=[^&]*/g, '');
  return clean + GOOGLE_SIZE;
}

export function toIsbn10(isbn13: string): string {
  const core = isbn13.slice(3, 12);
  const sum = [...core].reduce((acc, d, i) => acc + Number(d) * (10 - i), 0);
  const check = (11 - (sum % 11)) % 11;
  return core + (check === 10 ? 'X' : String(check));
}

/**
 * Cover image URLs for a volume, best first: a link set for the volume in the database, then
 * the publisher scans Amazon and Penguin Random House serve by ISBN, then Google Books. Open
 * Library is never used: anyone can upload its covers, and many are photos of a reader's copy
 * or the wrong book. The server saves the best of these after its checks (see pickBestCover).
 */
export function coverCandidates(v: { cover_url: string | null; isbn: string | null; source?: string }): string[] {
  const out: string[] = [];
  // A cover link set for this volume by the developer (a database fix) comes first.
  if (v.source === 'manual' && v.cover_url) out.push(v.cover_url);
  const isbn = v.isbn?.replace(/[^\dX]/gi, '') || null;
  // Amazon's image service by ISBN-10 (only 978 ISBNs have one). Its pictures come from the
  // publishers, and the _SCRMZZZZZZ_ form is the full-size scan (900 pixels wide here, sharp
  // on any phone); unknown ones give a 1x1 image. Some older books only have the 500-pixel
  // copy, so that one is tried after Penguin Random House.
  const isbn10 = isbn && isbn.startsWith('978') ? toIsbn10(isbn) : null;
  if (isbn10) out.push(`https://m.media-amazon.com/images/P/${isbn10}.01._SCRMZZZZZZ_SX900_.jpg`);
  // Penguin Random House's cover service has most English manga (it distributes Kodansha,
  // Seven Seas and others, and carries VIZ and Yen Press covers too), at 400 pixels tall.
  if (isbn) out.push(`https://images.penguinrandomhouse.com/cover/${isbn}`);
  if (isbn10) out.push(`https://m.media-amazon.com/images/P/${isbn10}.01._SCLZZZZZZZ_.jpg`);
  // Google Books last: the book listing's own thumbnail, then Google's picture by ISBN. Needed
  // for 979-8 ISBNs, which have no ISBN-10 for Amazon, when Penguin Random House doesn't carry
  // the book. (979-8 books are printed too: ebook ISBNs are never saved, see isDigitalIsbn.)
  if (v.cover_url && v.source !== 'manual' && v.cover_url.includes('books.google'))
    out.push(cleanGoogleCover(v.cover_url));
  if (isbn)
    out.push(`https://books.google.com/books/content?vid=ISBN${isbn}&printsec=frontcover&img=1&zoom=1${GOOGLE_SIZE}`);
  return [...new Set(out)];
}

/**
 * Amazon sometimes stores a broken scan: the top of the cover, then flat mid-grey (128,128,128)
 * where the rest of the picture should be (Demon Slayer 5 is 62% grey, at every size Amazon
 * serves). The server checks Amazon's 100-pixel copy of the same scan for that, which costs
 * almost nothing to decode. Null for other sources.
 */
export function amazonPreviewUrl(url: string): string | null {
  if (!url.includes('media-amazon.com/images/P/')) return null;
  return url.replace(/\.01\.[^/]*\.jpg$/, '.01._SCRMZZZZZZ_SX100_.jpg');
}

/** True when the bottom of the picture (at least 5% of its height) is flat mid-grey. Takes RGBA bytes. */
export function looksCutOff(rgba: Uint8Array | Uint8ClampedArray, width: number, height: number): boolean {
  if (!width || !height || rgba.length < width * height * 4) return false;
  const grey = (v: number) => Math.abs(v - 128) <= 8;
  let rows = 0;
  for (let y = height - 1; y >= 0; y--) {
    let flat = true;
    for (let x = 0; x < width && flat; x++) {
      const i = (y * width + x) * 4;
      flat = grey(rgba[i]) && grey(rgba[i + 1]) && grey(rgba[i + 2]);
    }
    if (!flat) break;
    rows++;
  }
  return rows >= Math.max(2, height * 0.05);
}

/** A Google Books picture: the server checks these for a printed page before using one. */
export const isGoogleCover = (url: string) => /books\.google|googleusercontent/.test(url);

/**
 * True when decoded pixels look like a printed page rather than a cover: Google Books sometimes
 * sends a book's title page, back cover or contents page as its "front cover". Those are almost
 * all white and colourless (measured: 84-96% white, no colour), while real covers, even
 * black-and-white ones on a white background, came out at 42% white at most. Takes RGBA bytes.
 */
export function looksLikePrintedPage(rgba: Uint8Array | Uint8ClampedArray): boolean {
  let n = 0;
  let white = 0;
  let colour = 0;
  // Every 4th pixel is plenty for a 300x450 picture.
  for (let i = 0; i + 2 < rgba.length; i += 16) {
    const r = rgba[i];
    const g = rgba[i + 1];
    const b = rgba[i + 2];
    n++;
    if (r > 225 && g > 225 && b > 225) white++;
    colour += Math.max(r, g, b) - Math.min(r, g, b);
  }
  if (!n) return false;
  return white / n > 0.7 && colour / n < 12;
}

/**
 * Covers the server saved before Dec 14, 2026 were picked without today's checks (some are
 * readers' photos or white cards). The app skips those saved copies, and goes straight to the
 * publisher pictures, until the server has checked the volume again.
 */
export const OFFICIAL_COVERS_SINCE = Date.parse('2026-12-14T15:00:00Z');

/**
 * The mark in the file name of covers the server saves under today's rules (no Open Library
 * picks): "<volume id>-c3-<base-36 time>.jpg". The app shows only saved copies with it.
 */
export const SAVED_COVER_MARK = 'c4';
export const isCurrentSavedCover = (path: string) => path.includes(`-${SAVED_COVER_MARK}-`);

/** When a saved cover was stored, from its file name ("<volume id>-<base-36 time>.jpg"). */
export function savedAt(path: string): number | null {
  const m = path.match(/-([0-9a-z]{7,9})\.[a-z]+$/);
  if (!m) return null;
  const t = parseInt(m[1], 36);
  return Number.isFinite(t) && t > 1.6e12 && t < 4e12 ? t : null;
}

/**
 * Some services answer an unknown ISBN with a stand-in image instead of an error.
 * They come in fixed sizes, so they can be told apart from real covers by size.
 */
export function isPlaceholderCover(url: string, width: number, height: number): boolean {
  if (width <= 1 || height <= 1) return true;
  if (url.includes('images.penguinrandomhouse.com')) return (width === 297 && height === 449) || width === height;
  if (url.includes('books.google.com/books/content?vid=')) {
    // The "image not available" card: 128x170, 128x178 or 128x184, or 800x1115 when asked for 800 wide.
    return (width === 128 && (height === 170 || height === 178 || height === 184)) || (width === 800 && height === 1115);
  }
  return false;
}

/**
 * True for an image that is almost one flat colour, such as a grey "no image" box: those
 * compress to a few bytes per hundred pixels, while a real cover takes well over ten.
 * Tiny thumbnails are left alone, since small images compress less.
 */
export function looksBlank(bytes: number, width: number, height: number): boolean {
  const pixels = width * height;
  return pixels >= 40000 && bytes / pixels < 0.05;
}

/**
 * The server's checks on one downloaded picture, true when it is not a cover: a stand-in
 * card, a flat grey box, a Google "cover" that is really a printed page, or one of Amazon's
 * cut-off scans. The pixel checks are done by the caller (they need the picture decoded).
 */
export function rejectCover(
  url: string,
  o: { width: number; height: number; bytes: number; printedPage?: boolean; cutOff?: boolean },
): boolean {
  return (
    o.bytes < 1000 ||
    isPlaceholderCover(url, o.width, o.height) ||
    looksBlank(o.bytes, o.width, o.height) ||
    (isGoogleCover(url) && Boolean(o.printedPage)) ||
    (url.includes('media-amazon.com') && Boolean(o.cutOff))
  );
}

/** Width and height of a JPEG, PNG, GIF or WebP image, read from its header; null if unknown. */
export function imageSize(b: Uint8Array): { width: number; height: number; type: string } | null {
  const u16 = (i: number) => (b[i] << 8) | b[i + 1];
  const le16 = (i: number) => b[i] | (b[i + 1] << 8);
  if (b.length > 24 && b[0] === 0x89 && b[1] === 0x50 && b[2] === 0x4e && b[3] === 0x47) {
    return { width: (u16(16) << 16) | u16(18), height: (u16(20) << 16) | u16(22), type: 'image/png' };
  }
  if (b.length > 10 && b[0] === 0x47 && b[1] === 0x49 && b[2] === 0x46) {
    return { width: le16(6), height: le16(8), type: 'image/gif' };
  }
  if (b.length > 30 && b[0] === 0x52 && b[1] === 0x49 && b[8] === 0x57 && b[9] === 0x45) {
    const kind = String.fromCharCode(b[12], b[13], b[14], b[15]);
    if (kind === 'VP8 ') return { width: le16(26) & 0x3fff, height: le16(28) & 0x3fff, type: 'image/webp' };
    if (kind === 'VP8L') {
      const bits = b[21] | (b[22] << 8) | (b[23] << 16) | (b[24] << 24);
      return { width: (bits & 0x3fff) + 1, height: ((bits >> 14) & 0x3fff) + 1, type: 'image/webp' };
    }
    if (kind === 'VP8X') {
      return {
        width: 1 + (b[24] | (b[25] << 8) | (b[26] << 16)),
        height: 1 + (b[27] | (b[28] << 8) | (b[29] << 16)),
        type: 'image/webp',
      };
    }
    return null;
  }
  if (b.length > 4 && b[0] === 0xff && b[1] === 0xd8) {
    let i = 2;
    while (i + 9 < b.length) {
      if (b[i] !== 0xff) {
        i++;
        continue;
      }
      const marker = b[i + 1];
      if (marker === 0xd8 || marker === 0x01 || (marker >= 0xd0 && marker <= 0xd7)) {
        i += 2;
        continue;
      }
      const len = u16(i + 2);
      // Start-of-frame markers carry the size (C0–CF, except C4 DHT, C8 JPG, CC DAC).
      if (marker >= 0xc0 && marker <= 0xcf && marker !== 0xc4 && marker !== 0xc8 && marker !== 0xcc) {
        return { width: u16(i + 7), height: u16(i + 5), type: 'image/jpeg' };
      }
      i += 2 + len;
    }
  }
  return null;
}

/** One picture a cover source answered with, as the server measured it. */
export type CoverOption = { url: string; width: number; height: number; bytes: number; saved?: boolean };

/**
 * How much a source is trusted to show the publisher's own scan, lower is better:
 * 0 a link you set yourself, 1 the publisher pictures (Amazon, Penguin Random House),
 * 2 other catalogue links and Google Books, 3 Open Library (anyone can upload there, and some
 * are photos of a reader's copy), 4 the copy saved earlier, kept only when nothing answers.
 */
export function coverTrust(url: string, manualUrl: string | null, saved = false): number {
  if (saved) return 4;
  if (manualUrl && url === manualUrl) return 0;
  if (url.includes('media-amazon.com') || url.includes('images.penguinrandomhouse.com')) return 1;
  if (url.includes('openlibrary.org')) return 3;
  // Google's picture looked up by ISBN comes after the link saved with the book's own listing.
  if (url.includes('books/content?vid=ISBN')) return 2.5;
  return 2;
}

/** Two pictures with the same width-to-height ratio, within 1% (rounding at 400 pixels is 0.2%). */
export function sameShape(a: { width: number; height: number }, b: { width: number; height: number }): boolean {
  const ra = a.width / a.height;
  const rb = b.width / b.height;
  return Math.abs(ra - rb) / rb <= 0.01;
}

/** A manga cover is portrait, about 2:3; a photo of a book on a table usually isn't. */
export function coverShapeOk(width: number, height: number): boolean {
  const r = width / height;
  return r >= 0.55 && r <= 0.8;
}

/**
 * The best of the pictures found for a volume: the most trusted source first (a wrong shape
 * counts as one step less trusted), then the sharpest picture among equally trusted ones.
 * Placeholders and blank boxes are expected to be filtered out already.
 */
export function pickBestCover<T extends CoverOption>(options: T[], manualUrl: string | null): T | null {
  // A fallback (Google Books, Open Library) counts only if it is shaped like a cover and big
  // enough to be a real scan: photos of a book on a table, thumbnails and odd crops are dropped.
  const usable = options.filter(
    (o) => coverTrust(o.url, manualUrl, o.saved) < 2 || (coverShapeOk(o.width, o.height) && o.width >= 250),
  );
  // Penguin Random House always sends the flat publisher cover. When an Amazon picture of the
  // same book is shaped differently (angled photos with the spine showing, as for Bleach 48,
  // are wider), it's not the flat cover, so the flat one comes first. Google's picture is no
  // yardstick: its crops vary by a few percent, so it would beat Amazon's sharp flat cover
  // (+Anima 2), and it's only ever the last resort.
  const flat = usable.find((o) => o.url.includes('images.penguinrandomhouse.com'));
  const notFlat = (o: CoverOption) =>
    Boolean(flat) && o.url.includes('media-amazon.com') && !(manualUrl && o.url === manualUrl) && !sameShape(o, flat!);
  const rank = (o: CoverOption) =>
    coverTrust(o.url, manualUrl, o.saved) + (coverShapeOk(o.width, o.height) ? 0 : 1) + (notFlat(o) ? 2 : 0);
  return [...usable].sort((a, b) => rank(a) - rank(b) || b.width * b.height - a.width * a.height)[0] ?? null;
}

/** One file in the covers bucket, as Storage lists it. */
export type StoredFile = { name: string; id: string | null; created_at?: string | null; metadata?: { size?: number } | null };

/**
 * Saved cover files no volume points to any more: left behind when a database fix cleared a
 * volume's cover (a new ISBN, say) before the server saved a new one. Files newer than a day
 * are kept, so a cover being saved right now is never caught between its upload and the
 * database update. Folders (no id) are skipped.
 */
export function unusedCoverFiles(files: StoredFile[], inUse: Set<string>, now: number, minAgeMs = 86_400_000): StoredFile[] {
  return files.filter((f) => {
    if (!f.id || inUse.has(f.name)) return false;
    const made = f.created_at ? Date.parse(f.created_at) : NaN;
    return Number.isFinite(made) && now - made > minAgeMs;
  });
}

/**
 * The most the covers bucket may hold, in bytes: COVERS_STORAGE_LIMIT_MB when set, else 900 MB,
 * which leaves room under the free plan's 1 GB of file storage. Past it, no new cover is
 * uploaded: the app shows the publisher's picture by its link instead (see coverCandidates).
 */
export function coverStorageLimit(setting: string | undefined | null): number {
  const mb = Number(setting);
  return (Number.isFinite(mb) && mb > 0 ? mb : 900) * 1e6;
}
