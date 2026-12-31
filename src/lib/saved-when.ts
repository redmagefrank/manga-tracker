/** "2:14 PM today", "9:05 AM yesterday" or "2:14 PM on Dec 28", in the phone's own time. */
export function savedWhen(iso: string, now: Date): string {
  const d = new Date(iso);
  const h = d.getHours();
  const time = `${h % 12 || 12}:${String(d.getMinutes()).padStart(2, '0')} ${h < 12 ? 'AM' : 'PM'}`;
  const midnight = (x: Date) => new Date(x.getFullYear(), x.getMonth(), x.getDate()).getTime();
  const days = Math.round((midnight(now) - midnight(d)) / 86400e3);
  if (days <= 0) return `${time} today`;
  if (days === 1) return `${time} yesterday`;
  const month = 'Jan Feb Mar Apr May Jun Jul Aug Sep Oct Nov Dec'.split(' ')[d.getMonth()];
  return `${time} on ${month} ${d.getDate()}`;
}
