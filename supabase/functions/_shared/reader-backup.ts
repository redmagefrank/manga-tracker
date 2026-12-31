// The daily copy of what readers entered (see docs/backups.md). Pure helpers, tested on their own.

export const BACKUP_BUCKET = 'reader-backups';
export const BACKUP_KEEP_DAYS = 30;

const DAY_MS = 86_400_000;
const FILE = /^readers-(\d{4}-\d{2}-\d{2})\.json\.gz$/;

export type ReaderCopy = { version: number; taken_at: string; user_series: unknown[]; user_volumes: unknown[] } & Record<string, unknown>;
export type BackupRow = { day: string; marks: number; second_copy: string | null; error: string | null; saved_at: string };

export const backupDay = (now: number) => new Date(now).toISOString().slice(0, 10);
export const backupFile = (day: string) => `readers-${day}.json.gz`;

/** Copies past their 30 days. Anything not named like a copy is left alone. */
export function oldBackups(files: string[], now: number): string[] {
  const oldest = backupDay(now - BACKUP_KEEP_DAYS * DAY_MS);
  return files.filter((f) => {
    const day = FILE.exec(f)?.[1];
    return day !== undefined && day < oldest;
  });
}

export async function packCopy(copy: ReaderCopy): Promise<Uint8Array> {
  const stream = new Blob([JSON.stringify(copy)]).stream().pipeThrough(new CompressionStream('gzip'));
  return new Uint8Array(await new Response(stream).arrayBuffer());
}

/** Reads a saved copy; throws when it is cut off or isn't one. */
export async function unpackCopy(bytes: Uint8Array): Promise<ReaderCopy> {
  const stream = new Blob([bytes.slice()]).stream().pipeThrough(new DecompressionStream('gzip'));
  const copy = JSON.parse(await new Response(stream).text()) as ReaderCopy;
  if (copy.version !== 1 || !Array.isArray(copy.user_volumes) || !Array.isArray(copy.user_series))
    throw new Error('not a readable copy');
  return copy;
}

/** What the owner should hear about, or null. `rows` are the latest days, newest first. */
export function backupProblem(rows: BackupRow[], now: number): string | null {
  const good = rows.filter((r) => !r.error);
  if (!good.length || now - Date.parse(good[0].saved_at) > 1.5 * DAY_MS)
    return `No copy of everyone's collections has been saved since ${good[0]?.day ?? 'backups were set up'}. Last error: ${rows[0]?.error ?? 'none noted; the job may not be running'}.`;
  // Half the marks gone overnight is more likely a mistake than people clearing their shelves.
  if (good[1] && good[0].marks < good[1].marks / 2)
    return `The copy of ${good[0].day} has ${good[0].marks} owned and read marks, down from ${good[1].marks} on ${good[1].day}. If nobody cleared their collection, restore from the older copy.`;
  const second = good[0].second_copy;
  if (second && second !== 'saved' && second !== 'not set up')
    return `Today's copy is saved in Supabase, but the second one in Cloudflare failed: ${second}.`;
  return null;
}
