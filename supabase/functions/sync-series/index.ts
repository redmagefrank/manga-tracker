/// <reference lib="deno.ns" />
// Looks up a series' English volumes and saves them, for the app (role-based access stage 2,
// docs/rbac/README.md). Phones used to run this lookup themselves and write the shared catalog
// directly; now the server does, with its own Google Books key, so phones only read the catalog.
// Called with the person's sign-in. Only for a series they follow (or by an admin), and a
// series synced in the last minute is skipped, so one account can't keep the server busy.

import { createClient } from 'npm:@supabase/supabase-js@2';

import { syncEnglishVolumes } from '../_shared/volume-lookup.ts';

const env = (k: string) => Deno.env.get(k) ?? '';
const RECENT_MS = 60 * 1000;
const cors = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type',
};
const reply = (body: unknown, status = 200) => Response.json(body, { status, headers: cors });

Deno.serve(async (req: Request) => {
  if (req.method === 'OPTIONS') return new Response('ok', { headers: cors });
  const db = createClient(env('SUPABASE_URL'), env('SUPABASE_SERVICE_ROLE_KEY'), { auth: { persistSession: false } });
  const jwt = (req.headers.get('Authorization') ?? '').replace(/^Bearer /, '');
  const { data: auth } = await db.auth.getUser(jwt);
  const userId = auth?.user?.id;
  if (!userId) return reply({ error: 'not signed in' }, 401);

  const { seriesId } = await req.json().catch(() => ({}));
  if (typeof seriesId !== 'string' || !/^[0-9a-f-]{36}$/i.test(seriesId)) return reply({ error: 'no series' }, 400);

  const [{ data: follow }, { data: role }] = await Promise.all([
    db.from('user_series').select('series_id').eq('user_id', userId).eq('series_id', seriesId).maybeSingle(),
    db.from('user_roles').select('role').eq('user_id', userId).eq('role', 'admin').maybeSingle(),
  ]);
  if (!follow && !role) return reply({ error: 'Add this series to your library first.' }, 403);

  const { data: series } = await db.from('series').select('*').eq('id', seriesId).maybeSingle();
  if (!series) return reply({ error: 'series not found' }, 404);
  const synced = series.volumes_synced_at ? Date.parse(series.volumes_synced_at) : 0;
  if (Date.now() - synced < RECENT_MS) return reply({ found: 0, added: 0, updated: 0, skipped: true });

  const { data: titles } = await db.from('series_titles').select('title').eq('series_id', seriesId);
  try {
    const result = await syncEnglishVolumes(
      db,
      series,
      (titles ?? []).map((t: { title: string }) => t.title),
      { googleKey: env('GOOGLE_BOOKS_API_KEY') },
    );
    return reply(result);
  } catch (e) {
    return reply({ error: e instanceof Error ? e.message : String(e) }, 500);
  }
});
