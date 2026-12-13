// Sends a test notification to your phones straight through Google (Firebase Cloud
// Messaging), skipping Expo, and prints Google's exact answer. Use it when the test alert's
// receipts say only "DeveloperError". Run it from the project folder:
//
//   node scripts/diagnose-push.mjs
//
// It reads your Supabase settings (.env.local, alerts-setup.local.sql) and the newest
// firebase-adminsdk key file in Downloads. Nothing leaves your computer except the request to
// your own alert job (to look up your phones) and the requests to Google.

import crypto from 'node:crypto';
import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import readline from 'node:readline/promises';

const fail = (text) => {
  console.log(`\nStopped: ${text}`);
  process.exit(1);
};
const read = (file) => (fs.existsSync(file) ? fs.readFileSync(file, 'utf8') : '');

const ref = read('.env.local').match(/https:\/\/([a-z0-9]+)\.supabase\.co/)?.[1];
if (!ref) fail('could not find your Supabase URL in .env.local. Run this from the manga-tracker folder.');
const secret = read('alerts-setup.local.sql').match(/'x-alerts-secret', '([0-9a-f]+)'/)?.[1];
if (!secret) fail('alerts-setup.local.sql is missing. Run scripts\\setup-alerts.ps1 first.');

const appProject = JSON.parse(read('google-services.json') || '{}').project_info?.project_id;
console.log(`== Firebase project built into the app: ${appProject ?? '(google-services.json not found)'}`);
const downloads = path.join(os.homedir(), 'Downloads');
const keyFile = fs
  .readdirSync(downloads)
  .filter((f) => f.includes('firebase-adminsdk') && f.endsWith('.json'))
  .map((f) => path.join(downloads, f))
  .sort((a, b) => fs.statSync(b).mtimeMs - fs.statSync(a).mtimeMs)[0];
if (!keyFile) fail('no firebase-adminsdk key file in Downloads.');
const key = JSON.parse(read(keyFile));
console.log(`   Key file: ${path.basename(keyFile)} (project ${key.project_id})`);

const rl = readline.createInterface({ input: process.stdin, output: process.stdout });
const email = (await rl.question('\nType the email you sign in to the app with: ')).trim();
rl.close();
if (!email) fail('no email typed.');

const job = await fetch(`https://${ref}.supabase.co/functions/v1/volume-alerts`, {
  method: 'POST',
  headers: { 'Content-Type': 'application/json', 'x-alerts-secret': secret },
  body: JSON.stringify({ mode: 'devices', email }),
});
const info = await job.json().catch(() => ({}));
if (!job.ok) fail(`the alert job answered with an error: ${info.error ?? job.status}`);

console.log(`\n== Phones registered for ${info.account}`);
for (const d of info.devices) {
  console.log(`   ${d.platform}: first seen ${d.created_at.slice(0, 16)}, last seen ${d.updated_at.slice(0, 16)}`);
  console.log(`      Expo token:     ${d.token.slice(0, 32)}…`);
  console.log(`      Firebase token: ${d.device_token ? d.device_token.slice(0, 24) + '…' : 'not saved yet: open the app on this phone, then run this again'}`);
}

// A Google sign-in for the key, as Firebase's own libraries do it.
const b64 = (v) => Buffer.from(typeof v === 'string' ? v : JSON.stringify(v)).toString('base64url');
const now = Math.floor(Date.now() / 1000);
const claim = {
  iss: key.client_email,
  scope: 'https://www.googleapis.com/auth/firebase.messaging',
  aud: key.token_uri,
  iat: now,
  exp: now + 3600,
};
const unsigned = `${b64({ alg: 'RS256', typ: 'JWT' })}.${b64(claim)}`;
const signature = crypto.createSign('RSA-SHA256').update(unsigned).sign(key.private_key, 'base64url');
const auth = await fetch(key.token_uri, {
  method: 'POST',
  headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
  body: new URLSearchParams({
    grant_type: 'urn:ietf:params:oauth:grant-type:jwt-bearer',
    assertion: `${unsigned}.${signature}`,
  }),
});
const authJson = await auth.json().catch(() => ({}));
if (!authJson.access_token) {
  fail(`Google would not accept the key file: ${JSON.stringify(authJson)}\n   Make a new key in Firebase and upload it to Expo too.`);
}
console.log('\n== Google accepted the key file');

for (const d of info.devices.filter((x) => x.device_token)) {
  const res = await fetch(`https://fcm.googleapis.com/v1/projects/${key.project_id}/messages:send`, {
    method: 'POST',
    headers: { Authorization: `Bearer ${authJson.access_token}`, 'Content-Type': 'application/json' },
    body: JSON.stringify({
      message: {
        token: d.device_token,
        notification: { title: '[Test] Straight from Google', body: 'If you see this, Firebase works.' },
        android: { priority: 'high', notification: { channel_id: 'new-volumes' } },
      },
    }),
  });
  const out = await res.text();
  console.log(`\n== Sent to phone ${d.device_token.slice(0, 12)}…: ${res.ok ? 'delivered to Google' : `refused (${res.status})`}`);
  console.log(`   ${out.slice(0, 1500)}`);
}
console.log('\nCopy everything above (it holds no passwords or keys) and send it to Claude.');
