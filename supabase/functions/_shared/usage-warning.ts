// Warnings to the app's owner before the free plan's limits are reached: cover storage against
// the cap we set (coverStorageLimit, 900 MB by default, of the plan's 1 GB) and the database
// against the plan's 500 MB. One email each time a measure crosses a step (75%, 90%, 100%);
// none again for that step until it has dropped back below it. Pure, tested on its own.

export type UsageMeasure = { key: string; label: string; used: number; limit: number };

export const USAGE_STEPS = [75, 90, 100];

/** The highest step reached (0 when below the first). */
export function usageStep(used: number, limit: number): number {
  const pct = limit > 0 ? (used / limit) * 100 : 0;
  return [...USAGE_STEPS].reverse().find((s) => pct >= s) ?? 0;
}

/**
 * Which measures need an email now, given the step each was last warned at, and the steps
 * to remember afterwards (a drop below a step lowers it, so crossing again warns again).
 */
export function usageWarnings(
  measures: UsageMeasure[],
  warned: Record<string, number>,
): { send: (UsageMeasure & { step: number; pct: number })[]; steps: Record<string, number> } {
  const send: (UsageMeasure & { step: number; pct: number })[] = [];
  const steps: Record<string, number> = {};
  for (const m of measures) {
    const step = usageStep(m.used, m.limit);
    steps[m.key] = step;
    if (step > (warned[m.key] ?? 0)) send.push({ ...m, step, pct: Math.round((m.used / m.limit) * 100) });
  }
  return { send, steps };
}

const mb = (bytes: number) => `${Math.round(bytes / 1e6)} MB`;

/** The email's subject and text. */
export function usageEmail(send: (UsageMeasure & { step: number; pct: number })[]): { subject: string; text: string } {
  const top = Math.max(...send.map((s) => s.step));
  const subject =
    top >= 100
      ? 'Manga Tracker: a storage limit is reached'
      : `Manga Tracker: ${send.map((s) => s.label.toLowerCase()).join(' and ')} at ${Math.max(...send.map((s) => s.pct))}%`;
  const lines = send.map((s) => `${s.label}: ${mb(s.used)} of ${mb(s.limit)} (${s.pct}%)`);
  const after = send.some((s) => s.key === 'covers' && s.step >= 100)
    ? 'Cover copies have stopped; covers keep showing from their links. Nothing is charged.'
    : send.some((s) => s.key === 'database')
      ? 'The free plan allows 500 MB. Past it Supabase may pause writes until you upgrade or clear space.'
      : 'At the cap, cover copies stop by themselves and covers show from their links. Nothing is charged.';
  return { subject, text: [...lines, '', after, '', 'You get this once per step (75%, 90%, 100%).'].join('\n') };
}
