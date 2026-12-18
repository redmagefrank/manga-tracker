// Cover copies in Cloudflare R2: a saved copy of each volume's checked cover, so a publisher
// link that breaks later never leaves a blank. The server job uploads them (see catalogLinks in
// volume-alerts); the app loads them from COVER_COPY_URL. Pure helpers, tested on their own.

/** Where the app loads cover copies from (the R2 bucket, on the owner's own domain). */
export const COVER_COPY_URL = 'https://covers.fmangatracker.com';

/** Stop gaps, under R2's free plan (10 GB stored, 1 million uploads a month). */
export const COVER_COPY_MAX_BYTES = 9e9;
export const COVER_COPY_MAX_UPLOADS_PER_MONTH = 800_000;

/** The copy's address, for the app. */
export const coverCopyUrl = (key: string) => `${COVER_COPY_URL}/${key}`;

/**
 * The object name for a volume's copy: a new name each time (as for Supabase copies), so phones
 * and Cloudflare's cache never show an older picture.
 */
export function coverCopyKey(volumeId: string, contentType: string, now = Date.now()): string {
  const ext = (contentType.split('/')[1] ?? 'jpg').replace('jpeg', 'jpg').replace(/[^a-z0-9]/gi, '') || 'jpg';
  return `v/${volumeId}-${now.toString(36)}.${ext}`;
}

export type CoverCopyState = {
  /** The owner's switch (admin.settings cover_copies): 'on', 'off' (default) or anything else = off. */
  setting: string | null;
  /** Bytes held now: every volume's copy plus copies waiting to be deleted. */
  storedBytes: number;
  /** Uploads made this calendar month (UTC). */
  uploadsThisMonth: number;
  /** All four R2 secrets are set. */
  configured: boolean;
};

/**
 * How many copies this run may upload, and why not when it's none. The caps are checked
 * again before each upload with the bytes and uploads counted so far (see mayUpload).
 */
export function coverCopyAllowance(s: CoverCopyState): { allowed: boolean; reason?: string } {
  if (!s.configured) return { allowed: false, reason: 'R2 secrets not set' };
  if (s.setting !== 'on') return { allowed: false, reason: 'switched off (admin.settings cover_copies)' };
  if (s.storedBytes >= COVER_COPY_MAX_BYTES) return { allowed: false, reason: 'storage cap reached (9 GB)' };
  if (s.uploadsThisMonth >= COVER_COPY_MAX_UPLOADS_PER_MONTH)
    return { allowed: false, reason: 'monthly upload cap reached (800,000)' };
  return { allowed: true };
}

/** One more upload of `bytes` stays under both caps. */
export const mayUpload = (storedBytes: number, uploads: number, bytes: number) =>
  storedBytes + bytes <= COVER_COPY_MAX_BYTES && uploads + 1 <= COVER_COPY_MAX_UPLOADS_PER_MONTH;
