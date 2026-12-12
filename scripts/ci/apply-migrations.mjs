// Runs database changes (supabase/migrations) that haven't been run on your Supabase project
// yet, through Supabase's Management API. Used by the automatic deploy on GitHub.
// Needs SUPABASE_ACCESS_TOKEN and SUPABASE_REF in the environment.
//
// Earlier changes were pasted into the SQL editor by hand, so on its first run it records
// those as done (everything up to the cover cache) without running them again.

import fs from 'node:fs';
import path from 'node:path';

const token = process.env.SUPABASE_ACCESS_TOKEN;
const ref = process.env.SUPABASE_REF;
if (!token || !ref) throw new Error('SUPABASE_ACCESS_TOKEN and SUPABASE_REF are needed');
const ALREADY_RUN_BY_HAND = '20261214000000_cover_cache.sql';

async function sql(query) {
  const res = await fetch(`https://api.supabase.com/v1/projects/${ref}/database/query`, {
    method: 'POST',
    headers: { Authorization: `Bearer ${token}`, 'Content-Type': 'application/json' },
    body: JSON.stringify({ query }),
  });
  const text = await res.text();
  if (!res.ok) throw new Error(`Supabase said ${res.status}: ${text.slice(0, 500)}`);
  return text ? JSON.parse(text) : [];
}

const quote = (s) => `'${s.replace(/'/g, "''")}'`;
const dir = 'supabase/migrations';
const files = fs
  .readdirSync(dir)
  .filter((f) => f.endsWith('.sql'))
  .sort();

// Its own schema, so the app's API never shows it.
await sql(`create schema if not exists ci;
create table if not exists ci.applied_migrations (name text primary key, applied_at timestamptz not null default now());`);
let done = new Set((await sql('select name from ci.applied_migrations')).map((r) => r.name));
if (done.size === 0) {
  const byHand = files.filter((f) => f <= ALREADY_RUN_BY_HAND);
  await sql(
    `insert into ci.applied_migrations (name) values ${byHand.map((f) => `(${quote(f)})`).join(', ')} on conflict do nothing;`,
  );
  done = new Set(byHand);
  console.log(`First run: recorded ${byHand.length} earlier changes as already done.`);
}
const todo = files.filter((f) => !done.has(f));
for (const f of todo) {
  const body = fs.readFileSync(path.join(dir, f), 'utf8');
  console.log(`Running ${f}`);
  await sql(`begin;\n${body}\n;\ninsert into ci.applied_migrations (name) values (${quote(f)});\ncommit;`);
}
console.log(todo.length ? `Ran ${todo.length} database change(s).` : 'Database already up to date.');
