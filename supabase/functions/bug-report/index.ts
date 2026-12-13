/// <reference lib="deno.ns" />
// Emails a bug report to the app's owner right after the app saves it. Called by the app with
// the person's sign-in; it only sends that person's own report.

import { createClient } from 'npm:@supabase/supabase-js@2';

import { emailBugReport } from '../_shared/bug-report.ts';

const env = (k: string) => Deno.env.get(k) ?? '';
const cors = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type',
};

Deno.serve(async (req: Request) => {
  if (req.method === 'OPTIONS') return new Response('ok', { headers: cors });
  const db = createClient(env('SUPABASE_URL'), env('SUPABASE_SERVICE_ROLE_KEY'), { auth: { persistSession: false } });
  const jwt = (req.headers.get('Authorization') ?? '').replace(/^Bearer /, '');
  const { data: auth } = await db.auth.getUser(jwt);
  if (!auth?.user) return Response.json({ error: 'not signed in' }, { status: 401, headers: cors });
  const { id } = await req.json().catch(() => ({}));
  const { data: report } = await db
    .from('bug_reports')
    .select('id, user_id')
    .eq('id', String(id ?? ''))
    .maybeSingle();
  if (!report || report.user_id !== auth.user.id)
    return Response.json({ error: 'report not found' }, { status: 404, headers: cors });
  const result = await emailBugReport(db, report.id);
  return Response.json(result, { headers: cors });
});
