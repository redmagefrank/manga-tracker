// Cover image sources for a volume, best first. The tile tries each in turn and skips
// any that fails to load or turns out to be a "no cover" placeholder.

/** Google Books thumbnails: force https and drop the page-curl effect. */
export function cleanGoogleCover(url: string): string {
  return url
    .replace(/^http:/, 'https:')
    .replace(/&edge=curl/g, '')
    .replace(/zoom=\d/, 'zoom=1');
}

export function volumeCoverSources(v: { cover_url: string | null; isbn: string | null }): string[] {
  const out: string[] = [];
  const isbn = v.isbn?.replace(/[^\dX]/gi, '') || null;
  // Penguin Random House's cover service has most English manga (it distributes Kodansha,
  // Seven Seas and others, and carries VIZ and Yen Press covers too) at a good size.
  if (isbn) out.push(`https://images.penguinrandomhouse.com/cover/${isbn}`);
  // Open Library serves covers by ISBN; default=false returns 404 instead of a blank image.
  if (isbn) out.push(`https://covers.openlibrary.org/b/isbn/${isbn}-M.jpg?default=false`);
  if (v.cover_url) out.push(v.cover_url.includes('books.google') ? cleanGoogleCover(v.cover_url) : v.cover_url);
  // Google Books by ISBN, without an API key.
  if (isbn) out.push(`https://books.google.com/books/content?vid=ISBN${isbn}&printsec=frontcover&img=1&zoom=1`);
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
