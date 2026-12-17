// MangaUpdates (Baka-Updates Manga): other names a series is known by, and how many volumes
// its English edition has. Its API is meant for servers (it turns browsers away), so only the
// alert job uses it. Never throws: anything unexpected just means no extra data.

import { DIGITAL_ONLY, matchKey, wantedKeys } from './volume-parse.ts';

const API = 'https://api.mangaupdates.com/v1';
const LATIN = /^[\p{Script=Latin}\p{N}\p{P}\p{S}\s]+$/u;

export type MangaUpdatesInfo = {
  /** Other Latin-script names (English titles a series was released under, romaji). */
  names: string[];
  /** Volumes in the longest English edition, when MangaUpdates gives a count. */
  englishVolumes: number | null;
  /** An English edition is marked complete ("12 Volumes (Complete)"). */
  englishComplete?: boolean;
  /** Publishers of its printed English editions ("VIZ Media", "Yen Press"). */
  englishPublishers?: string[];
  failed?: boolean;
};

type Detail = {
  title?: string;
  associated?: { title?: string }[];
  publishers?: { publisher_name?: string; type?: string; notes?: string }[];
};

/** Volume count in a publisher note such as "12 Volumes (Complete)" or "Vol 1-18". */
export function volumesInNote(note: string | undefined): number | null {
  if (!note) return null;
  const n = note.match(/(\d{1,3})\s*vol/i) ?? note.match(/vols?\.?\s*\d{1,3}\s*[-–]\s*(\d{1,3})/i);
  return n ? Number(n[1]) : null;
}

export function englishVolumes(detail: Detail): number | null {
  const counts = (detail.publishers ?? [])
    .filter((p) => /english/i.test(p.type ?? ''))
    // Printed editions only: a digital edition ("34 Volumes (Complete) - Digital") isn't on a shelf.
    .filter((p) => !DIGITAL_ONLY.test(`${p.publisher_name ?? ''} ${p.notes ?? ''}`))
    .map((p) => volumesInNote(p.notes))
    .filter((n): n is number => n !== null);
  return counts.length ? Math.max(...counts) : null;
}

export function englishComplete(detail: Detail): boolean {
  return (detail.publishers ?? []).some(
    (p) =>
      /english/i.test(p.type ?? '') &&
      /\bcomplete/i.test(p.notes ?? '') &&
      !DIGITAL_ONLY.test(`${p.publisher_name ?? ''} ${p.notes ?? ''}`),
  );
}

export function englishPublishers(detail: Detail): string[] {
  return (detail.publishers ?? [])
    .filter((p) => /english/i.test(p.type ?? '') && p.publisher_name)
    .filter((p) => !DIGITAL_ONLY.test(`${p.publisher_name ?? ''} ${p.notes ?? ''}`))
    .map((p) => p.publisher_name!.trim());
}

export async function mangaUpdatesInfo(names: string[]): Promise<MangaUpdatesInfo> {
  const wanted = wantedKeys(names);
  try {
    for (const name of names.slice(0, 2)) {
      const res = await fetch(`${API}/series/search`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json', Accept: 'application/json' },
        body: JSON.stringify({ search: name, perpage: 10 }),
        signal: AbortSignal.timeout(10000),
      });
      if (!res.ok) {
        await res.body?.cancel();
        return { names: [], englishVolumes: null, failed: true };
      }
      const json = await res.json();
      const hits: { record?: { series_id?: number; title?: string }; hit_title?: string }[] = json.results ?? [];
      const hit = hits.find(
        (h) => wanted.has(matchKey(h.record?.title ?? '')) || wanted.has(matchKey(h.hit_title ?? '')),
      );
      if (!hit?.record?.series_id) continue;
      const d = await fetch(`${API}/series/${hit.record.series_id}`, { signal: AbortSignal.timeout(10000) });
      if (!d.ok) return { names: [], englishVolumes: null, failed: true };
      const detail: Detail = await d.json();
      const other = [detail.title, ...(detail.associated ?? []).map((a) => a.title)]
        .filter((t): t is string => Boolean(t && LATIN.test(t)))
        .filter((t) => !wanted.has(matchKey(t)));
      return {
        names: [...new Set(other)].slice(0, 6),
        englishVolumes: englishVolumes(detail),
        englishComplete: englishComplete(detail),
        englishPublishers: englishPublishers(detail),
      };
    }
    return { names: [], englishVolumes: null };
  } catch {
    return { names: [], englishVolumes: null, failed: true };
  }
}
