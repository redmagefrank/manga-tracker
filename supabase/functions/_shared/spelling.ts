// "Rosen Maiden" → "Rozen Maiden": when a title search finds nothing, Wikipedia's search
// (which forgives small misspellings) suggests the name the series is really known by.

import { matchKey } from './volume-parse.ts';

/** Edit distance between two strings (insertions, deletions, substitutions). */
export function editDistance(a: string, b: string): number {
  let prev = Array.from({ length: b.length + 1 }, (_, i) => i);
  for (let i = 1; i <= a.length; i++) {
    const cur = [i];
    for (let j = 1; j <= b.length; j++)
      cur[j] = Math.min(prev[j] + 1, cur[j - 1] + 1, prev[j - 1] + (a[i - 1] === b[j - 1] ? 0 : 1));
    prev = cur;
  }
  return prev[b.length];
}

/** A series name Wikipedia knows that is a small misspelling away from what was typed, or null. */
export function closestName(typed: string, candidates: string[]): string | null {
  const t = matchKey(typed);
  if (t.length < 6) return null; // short names ("Model") are too easy to mistake for another word
  // Up to one slip per six letters ("rosenmaiden" → "rozenmaiden" is one).
  const allowed = Math.max(1, Math.floor(t.length / 6));
  let best: { name: string; d: number } | null = null;
  for (const raw of candidates) {
    const name = raw
      .replace(/^List of (.+?) (chapters|volumes|characters|episodes)( \(.*\))?$/i, '$1')
      .replace(/\s*\(.*\)$/, '')
      .trim();
    const k = matchKey(name);
    if (!k || k === t) continue;
    const d = editDistance(t, k);
    if (d <= allowed && (!best || d < best.d)) best = { name, d };
  }
  return best?.name ?? null;
}

/** Asks Wikipedia what a misspelled manga title is probably called. Never throws. */
export async function suggestSpelling(typed: string): Promise<string | null> {
  try {
    const params = new URLSearchParams({
      origin: '*',
      format: 'json',
      formatversion: '2',
      action: 'query',
      list: 'search',
      srsearch: `${typed} manga`,
      srlimit: '8',
      srinfo: 'suggestion',
    });
    const res = await fetch(`https://en.wikipedia.org/w/api.php?${params}`);
    if (!res.ok) return null;
    const json = await res.json();
    const titles: string[] = (json.query?.search ?? []).map((s: { title: string }) => s.title);
    const suggestion: string | undefined = json.query?.searchinfo?.suggestion;
    return closestName(typed, [...titles, ...(suggestion ? [suggestion.replace(/\s+manga$/i, '')] : [])]);
  } catch {
    return null;
  }
}
