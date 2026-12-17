# One-time setup for new-volume email alerts. Run it from the project folder:
#
#   powershell -ExecutionPolicy Bypass -File scripts\setup-alerts.ps1
#
# It signs in to Supabase, stores the alert settings as Supabase secrets, uploads the
# alert job, then copies one block of SQL for you to paste into the Supabase SQL editor.
# Safe to run again (for example to change the email address or the Resend key).

$ErrorActionPreference = 'Stop'
Set-Location (Split-Path -Parent $PSScriptRoot)

function Step($text) { Write-Host ''; Write-Host "== $text" -ForegroundColor Cyan }
function Ok($text) { Write-Host "   OK: $text" -ForegroundColor Green }
function Fail($text) { Write-Host ''; Write-Host "Stopped: $text" -ForegroundColor Red; exit 1 }

# Call right after a supabase command; stops with $text if that command failed.
function Check($text) { if ($LASTEXITCODE -ne 0) { Fail $text } }

# Reads NAME=value from .env.local, or '' if it isn't there.
function EnvValue($name) {
  if (-not (Test-Path '.env.local')) { return '' }
  foreach ($line in Get-Content '.env.local') {
    if ($line -match "^\s*$name\s*=\s*(.*)$") { return $Matches[1].Trim().Trim('"') }
  }
  return ''
}

if (-not (Test-Path 'supabase\functions\volume-alerts\index.ts')) {
  Fail 'run this from the manga-tracker folder (the one with package.json).'
}
if (-not (Get-Command npx -ErrorAction SilentlyContinue)) {
  Fail 'Node.js is not installed (npx was not found).'
}

# --- 1. Project ref -----------------------------------------------------------------
Step '1/6  Finding your Supabase project'
$ref = ''
if ((EnvValue 'EXPO_PUBLIC_SUPABASE_URL') -match 'https://([a-z0-9]+)\.supabase\.co') { $ref = $Matches[1] }
if ($ref) {
  Ok "project ref $ref (from .env.local)"
} else {
  Write-Host '   Open your project at https://supabase.com/dashboard. The ref is the code in the'
  Write-Host '   address bar after /project/ (also under Project Settings > General > Project ID).'
  $ref = (Read-Host '   Project ref').Trim()
  if ($ref -notmatch '^[a-z0-9]{10,}$') { Fail "'$ref' doesn't look like a project ref." }
}

# --- 2. Sign in and link ------------------------------------------------------------
Step '2/6  Signing in to Supabase'
Write-Host '   A browser window opens. Approve it there, then come back here.'
Write-Host '   (The first run downloads the Supabase tool, which can take a minute.)'
& npx --yes supabase login
Check 'Supabase sign-in did not finish. Run the script again.'
Ok 'signed in'

Step '3/6  Linking this folder to your project'
Write-Host '   If it asks for a database password, just press Enter to skip.'
& npx --yes supabase link --project-ref $ref
Check "could not link to project $ref. Check the ref and run again."
Ok 'linked'

# --- 3. Secrets ---------------------------------------------------------------------
Step '4/6  Alert settings'
$sqlFile = 'alerts-setup.local.sql'
$secret = ''
if (Test-Path $sqlFile) {
  $m = Select-String -Path $sqlFile -Pattern "'x-alerts-secret', '([0-9a-f]+)'" | Select-Object -First 1
  if ($m) { $secret = $m.Matches[0].Groups[1].Value }
}
if ($secret) {
  Ok 'reusing the alert secret from your last run'
} else {
  # A long random password that only Supabase's scheduler knows, so nobody else can trigger the job.
  $secret = (New-Guid).ToString('N') + (New-Guid).ToString('N')
  Ok 'made a new alert secret (you never need to type it)'
}

# Bug reports come to this address. Alerts always go to each person's own sign-in email.
$email = (Read-Host '   Your email address, for bug reports from the app').Trim()
if ($email -notmatch '^[^@\s]+@[^@\s]+\.[^@\s]+$') { Fail "'$email' doesn't look like an email address." }

$keyBox = Read-Host '   Resend API key, starts with re_ (paste it; it stays hidden; Enter keeps the saved one)' -AsSecureString
$bstr = [Runtime.InteropServices.Marshal]::SecureStringToBSTR($keyBox)
$resendKey = [Runtime.InteropServices.Marshal]::PtrToStringBSTR($bstr).Trim()
[Runtime.InteropServices.Marshal]::ZeroFreeBSTR($bstr)

$secrets = @("ALERTS_SECRET=$secret", "BUG_REPORTS_TO=$email")
if ($resendKey) {
  if (-not $resendKey.StartsWith('re_')) { Fail "that Resend key doesn't start with re_." }
  $secrets += "RESEND_API_KEY=$resendKey"
}
$googleKey = EnvValue 'EXPO_PUBLIC_GOOGLE_BOOKS_API_KEY'
if ($googleKey -and $googleKey -ne 'YOUR-GOOGLE-BOOKS-KEY') { $secrets += "GOOGLE_BOOKS_API_KEY=$googleKey" }

& npx --yes supabase secrets set @secrets
Check 'could not save the settings to Supabase.'
Ok 'settings saved in Supabase (Edge Functions > Secrets)'

# --- 4. Upload the job --------------------------------------------------------------
Step '5/6  Uploading the alert job'
& npx --yes supabase functions deploy volume-alerts --no-verify-jwt --use-api
if ($LASTEXITCODE -ne 0) {
  Write-Host '   Trying again another way...'
  & npx --yes supabase functions deploy volume-alerts --no-verify-jwt
  Check 'the upload failed. Copy the red text above and send it to Claude.'
}
Ok 'volume-alerts is live (Edge Functions in the dashboard)'

# --- 5. Database SQL ----------------------------------------------------------------
Step '6/6  Database tables and schedule'
$url = "https://$ref.supabase.co/functions/v1/volume-alerts"
$schedule = @"

-- Schedule: every hour, re-check a few followed series; once a day at 13:00 UTC
-- (8 AM Eastern), email one digest of everything new. Re-running replaces these jobs.
create extension if not exists pg_cron;
create extension if not exists pg_net;

select cron.schedule('volume-alerts-refresh', '0 * * * *', `$`$
  select net.http_post(
    url := '$url',
    headers := jsonb_build_object('Content-Type', 'application/json', 'x-alerts-secret', '$secret'),
    body := '{"mode": "refresh"}'::jsonb,
    timeout_milliseconds := 300000);
`$`$);

select cron.schedule('volume-alerts-send', '0 13 * * *', `$`$
  select net.http_post(
    url := '$url',
    headers := jsonb_build_object('Content-Type', 'application/json', 'x-alerts-secret', '$secret'),
    body := '{"mode": "send"}'::jsonb,
    timeout_milliseconds := 300000);
`$`$);
"@
$sql = (Get-Content 'supabase\migrations\20261212000000_omnibus.sql' -Raw) + "`n" +
       (Get-Content 'supabase\migrations\20261212010000_volume_alerts.sql' -Raw) + $schedule
Set-Content -Path $sqlFile -Value $sql -Encoding UTF8
Set-Clipboard -Value $sql
Ok "the SQL is copied to your clipboard (also saved in $sqlFile)"
Write-Host ''
Write-Host '   The Supabase SQL editor is opening in your browser. There:'
Write-Host '     1. Click in the editor and press Ctrl+V to paste.'
Write-Host '     2. Click Run (bottom right).'
Write-Host '     3. Success looks like a results table with one number, or "Success. No rows returned".'
Write-Host '        If it warns about a "destructive operation", click "Run this query" - it only'
Write-Host '        replaces the alert permission rule.'
Start-Process "https://supabase.com/dashboard/project/$ref/sql/new"
Read-Host '   Press Enter here once it has run' | Out-Null

# --- Check ----------------------------------------------------------------------------
Write-Host ''
Write-Host '== Checking that it works (a dry run: it looks, but sends and changes nothing)' -ForegroundColor Cyan
try {
  $result = Invoke-RestMethod -Method Post -Uri $url -ContentType 'application/json' `
    -Headers @{ 'x-alerts-secret' = $secret } -Body '{"dry_run": true}' -TimeoutSec 300
} catch {
  Fail "the alert job answered with an error: $($_.Exception.Message)"
}
$result | ConvertTo-Json -Depth 5 | Write-Host
Write-Host ''
Write-Host 'All set.' -ForegroundColor Green
Write-Host 'Over the next day the job notes the volumes your followed series already have (no email for'
Write-Host 'those). After that you get one email a day, only when something new is announced or comes out.'
