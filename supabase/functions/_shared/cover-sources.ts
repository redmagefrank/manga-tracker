// Where volume covers come from, shared by the app and the alert job (which copies a
// verified cover of each volume into Supabase Storage, so every device loads the same one).

/** Google Books thumbnails: force https and drop the page-curl effect. */
export function cleanGoogleCover(url: string): string {
  return url
    .replace(/^http:/, 'https:')
    .replace(/&edge=curl/g, '')
    .replace(/zoom=\d/, 'zoom=1');
}

function toIsbn10(isbn13: string): string {
  const core = isbn13.slice(3, 12);
  const sum = [...core].reduce((acc, d, i) => acc + Number(d) * (10 - i), 0);
  const check = (11 - (sum % 11)) % 11;
  return core + (check === 10 ? 'X' : String(check));
}

/** Cover image URLs for a volume, best first. */
export function coverCandidates(v: { cover_url: string | null; isbn: string | null; source?: string }): string[] {
  const out: string[] = [];
  // A cover link you added yourself comes first.
  if (v.source === 'manual' && v.cover_url) out.push(v.cover_url);
  const isbn = v.isbn?.replace(/[^\dX]/gi, '') || null;
  // Penguin Random House's cover service has most English manga (it distributes Kodansha,
  // Seven Seas and others, and carries VIZ and Yen Press covers too) at a good size.
  if (isbn) out.push(`https://images.penguinrandomhouse.com/cover/${isbn}`);
  // Amazon's image service by ISBN-10 (only 978 ISBNs have one); unknown ones give a 1x1 image.
  // Its pictures come from the publishers.
  const isbn10 = isbn && isbn.startsWith('978') ? toIsbn10(isbn) : null;
  if (isbn10) out.push(`https://m.media-amazon.com/images/P/${isbn10}.01._SCLZZZZZZZ_.jpg`);
  if (v.cover_url) out.push(v.cover_url.includes('books.google') ? cleanGoogleCover(v.cover_url) : v.cover_url);
  // Google Books by ISBN, without an API key: publisher pictures too, if small.
  if (isbn) out.push(`https://books.google.com/books/content?vid=ISBN${isbn}&printsec=frontcover&img=1&zoom=1`);
  // Open Library last: anyone can upload its covers, and some are photos of a reader's own
  // copy (stickers, glare). default=false returns 404 instead of a blank image.
  if (isbn) out.push(`https://covers.openlibrary.org/b/isbn/${isbn}-M.jpg?default=false`);
  return [...new Set(out)];
}

/**
 * Some services answer an unknown ISBN with a stand-in image instead of an error.
 * They come in fixed sizes, so they can be told apart from real covers by size.
 */
export function isPlaceholderCover(url: string, width: number, height: number): boolean {
  if (width <= 1 || height <= 1) return true;
  if (url.includes('images.penguinrandomhouse.com')) return (width === 297 && height === 449) || width === height;
  if (url.includes('books.google.com/books/content?vid=')) return width === 128 && (height === 170 || height === 178);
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
