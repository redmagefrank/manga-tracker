// Cover image sources for a volume, best first. The tile tries each in turn.

/** Google Books thumbnails: force https and drop the page-curl effect. */
export function cleanGoogleCover(url: string): string {
  return url
    .replace(/^http:/, 'https:')
    .replace(/&edge=curl/g, '')
    .replace(/zoom=\d/, 'zoom=1');
}

export function volumeCoverSources(v: { cover_url: string | null; isbn: string | null }): string[] {
  const out: string[] = [];
  if (v.cover_url) out.push(v.cover_url.includes('books.google') ? cleanGoogleCover(v.cover_url) : v.cover_url);
  // Open Library serves covers by ISBN; default=false returns 404 instead of a blank image.
  if (v.isbn) out.push(`https://covers.openlibrary.org/b/isbn/${v.isbn}-M.jpg?default=false`);
  return out;
}
