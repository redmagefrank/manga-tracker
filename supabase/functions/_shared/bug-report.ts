// Emails a bug report to the app's owner. Used by the bug-report function (right after a
// report is sent) and by the hourly alert job (for any report that couldn't be emailed then).

// eslint-disable-next-line @typescript-eslint/no-explicit-any
type Client = any;

const env = (k: string) => Deno.env.get(k) ?? '';
/** What's wrong with a series, as picked on its "Report a problem" screen. */
const PROBLEMS: Record<string, string> = {
  missing_volumes: 'Missing volumes',
  wrong_cover: 'Wrong cover',
  wrong_details: 'Wrong title or details',
  other: 'Something else',
};

const escapeHtml = (s: string) =>
  s.replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;').replace(/"/g, '&quot;');

/**
 * Who gets bug reports: BUG_REPORTS_TO if set, else ALERTS_TO (the older setting that held
 * the owner's address), else the account that signed up first (the person who set the app up).
 * Only bug reports use these: new-volume alerts always go to each person's own email.
 */
export async function ownerEmail(db: Client): Promise<string> {
  const set = env('BUG_REPORTS_TO') || env('ALERTS_TO');
  if (set) return set;
  const { data } = await db.auth.admin.listUsers({ page: 1, perPage: 1000 });
  const users = [...(data?.users ?? [])].sort((a, b) => a.created_at.localeCompare(b.created_at));
  return users[0]?.email ?? '';
}

export async function emailBugReport(db: Client, id: string): Promise<{ sent: boolean; error?: string }> {
  const { data: r, error } = await db.from('bug_reports').select('*').eq('id', id).maybeSingle();
  if (error || !r) return { sent: false, error: error?.message ?? 'report not found' };
  if (r.emailed_at) return { sent: true };
  const to = await ownerEmail(db);
  if (!to) {
    console.error(`Bug report ${id}: no address to send it to`);
    return { sent: false, error: 'no address to send bug reports to' };
  }
  if (!env('RESEND_API_KEY')) {
    console.error(`Bug report ${id}: RESEND_API_KEY is not set`);
    return { sent: false, error: 'RESEND_API_KEY is not set' };
  }

  const { data: who } = await db.auth.admin.getUserById(r.user_id);
  const from = who?.user?.email ?? 'unknown account';
  // A link to the screenshot that works for a week, without making the bucket public.
  let shot = '';
  if (r.screenshot_path) {
    const { data } = await db.storage.from('bug-screenshots').createSignedUrl(r.screenshot_path, 7 * 86400);
    shot = data?.signedUrl ?? '';
  }
  // A report from a series page ("Report a problem"): which series, and what's wrong with it.
  let series: { title_display: string; anilist_id: number | null } | null = null;
  if (r.series_id) {
    const { data } = await db.from('series').select('title_display, anilist_id').eq('id', r.series_id).maybeSingle();
    series = data;
  }
  const problem = PROBLEMS[r.problem as string] ?? null;
  const details = [
    ...(r.series_id
      ? [
          `Series: ${series?.title_display ?? 'deleted'} (id ${r.series_id})`,
          ...(series?.anilist_id ? [`AniList: https://anilist.co/manga/${series.anilist_id}`] : []),
          ...(problem ? [`Problem: ${problem}`] : []),
        ]
      : []),
    `From: ${from}`,
    `App version: ${r.app_version ?? 'unknown'}`,
    `Phone: ${r.device ?? 'unknown'} (${r.platform ?? '?'})`,
    `Sent: ${new Date(r.created_at).toUTCString()}`,
  ];
  const firstLine = String(r.message).split('\n')[0].slice(0, 60);
  const subject = r.series_id
    ? `Manga Tracker series report: ${series?.title_display ?? 'a series'}${problem ? ` (${problem})` : ''}`
    : `Manga Tracker bug report: ${firstLine}${r.message.length > 60 ? '…' : ''}`;
  const text = `${r.message}\n\n${details.join('\n')}${shot ? `\nScreenshot (link works for 7 days): ${shot}` : ''}`;
  const html =
    `<p style="white-space:pre-wrap;font-size:15px">${escapeHtml(r.message)}</p>` +
    (shot
      ? `<p><a href="${escapeHtml(shot)}"><img src="${escapeHtml(shot)}" alt="Screenshot" style="max-width:360px;border:1px solid #ddd;border-radius:8px"></a></p>`
      : '') +
    `<p style="color:#666;font-size:13px">${details.map(escapeHtml).join('<br>')}</p>`;

  const res = await fetch(env('RESEND_API_URL') || 'https://api.resend.com/emails', {
    method: 'POST',
    headers: { Authorization: `Bearer ${env('RESEND_API_KEY')}`, 'Content-Type': 'application/json' },
    body: JSON.stringify({
      from: env('ALERTS_FROM') || 'Manga Tracker <onboarding@resend.dev>',
      to: [to],
      reply_to: who?.user?.email ? [who.user.email] : undefined,
      subject,
      text,
      html,
    }),
  });
  if (!res.ok) {
    // Shown in Supabase > Edge Functions > Logs, so a refused email (wrong key, unverified
    // sender, test sender to another address) can be seen without reading the code.
    const reason = (await res.text().catch(() => '')).slice(0, 300);
    console.error(`Bug report ${id}: Resend refused the email (${res.status}) ${reason}`);
    return { sent: false, error: `email failed (${res.status}) ${reason}`.trim() };
  }
  await db.from('bug_reports').update({ emailed_at: new Date().toISOString() }).eq('id', id);
  return { sent: true };
}

/** Emails any report that wasn't emailed when it was sent (for example, email was down). */
export async function emailPendingBugReports(db: Client): Promise<number> {
  const before = new Date(Date.now() - 10 * 60e3).toISOString();
  const { data, error } = await db
    .from('bug_reports')
    .select('id')
    .is('emailed_at', null)
    .lt('created_at', before)
    .limit(20);
  if (error) return 0; // before the migration
  let sent = 0;
  for (const { id } of data ?? []) if ((await emailBugReport(db, id)).sent) sent++;
  return sent;
}

/** A plain email to the owner (usage warnings). Errors are returned, not thrown. */
export async function emailOwner(db: Client, subject: string, text: string): Promise<{ sent: boolean; error?: string }> {
  if (!env('RESEND_API_KEY')) return { sent: false, error: 'RESEND_API_KEY is not set' };
  const to = await ownerEmail(db);
  if (!to) return { sent: false, error: 'no owner address' };
  const res = await fetch(env('RESEND_API_URL') || 'https://api.resend.com/emails', {
    method: 'POST',
    headers: { Authorization: `Bearer ${env('RESEND_API_KEY')}`, 'Content-Type': 'application/json' },
    body: JSON.stringify({ from: env('ALERTS_FROM') || 'Manga Tracker <onboarding@resend.dev>', to: [to], subject, text }),
  }).catch(() => null);
  if (!res?.ok) {
    const reason = res ? (await res.text().catch(() => '')).slice(0, 300) : 'no answer';
    console.error(`Usage warning: Resend refused the email (${res?.status ?? '-'}) ${reason}`);
    return { sent: false, error: `email failed (${res?.status ?? '-'})` };
  }
  return { sent: true };
}
