# Builds the Android app with Expo's free cloud build service and gives you a link to
# install it on your phone. Run it from the project folder:
#
#   powershell -ExecutionPolicy Bypass -File scripts\build-android.ps1
#
# The first run also sets up phone notifications (database table, alert job, Firebase key).
# To rebuild later after app changes, add -BuildOnly to skip straight to the build.

param([switch]$BuildOnly)

$ErrorActionPreference = 'Stop'
Set-Location (Split-Path -Parent $PSScriptRoot)

$PackageName = 'com.redmagefrank.mangatracker'

# Pick up programs installed since this window was opened (for example Git), without
# needing a new PowerShell window.
$env:Path = [Environment]::GetEnvironmentVariable('Path', 'Machine') + ';' + [Environment]::GetEnvironmentVariable('Path', 'User')

# Upload the project folder as it is, using .easignore for what to leave out, instead of
# going through Git. That way the build gets .env.local and google-services.json (which
# stay out of Git), and works even where Git isn't installed.
$env:EAS_NO_VCS = '1'
$env:EAS_PROJECT_ROOT = (Get-Location).Path

function Step($text) { Write-Host ''; Write-Host "== $text" -ForegroundColor Cyan }
function Ok($text) { Write-Host "   OK: $text" -ForegroundColor Green }
function Fail($text) { Write-Host ''; Write-Host "Stopped: $text" -ForegroundColor Red; exit 1 }
function Check($text) { if ($LASTEXITCODE -ne 0) { Fail $text } }

if (-not (Test-Path 'app.json') -or -not (Test-Path 'eas.json')) { Fail 'run this from the manga-tracker folder (the one with package.json).' }
if (-not (Get-Command npx -ErrorAction SilentlyContinue)) { Fail 'Node.js is not installed (npx was not found).' }

# --- 1. Files the build needs ---------------------------------------------------------
Step '1/7  Checking your settings files'
Write-Host '   Installing the latest app libraries (npm install)...'
& npm install --no-audit --no-fund
Check 'npm install failed.'
$ref = ''
if (Test-Path '.env.local') {
  $m = Select-String -Path '.env.local' -Pattern 'https://([a-z0-9]+)\.supabase\.co' | Select-Object -First 1
  if ($m) { $ref = $m.Matches[0].Groups[1].Value }
}
if (-not $ref) { Fail '.env.local is missing or has no Supabase URL. The app needs it to sign in.' }
Ok ".env.local found (Supabase project $ref). It goes into the app so it can sign in."

if (-not (Test-Path 'google-services.json')) {
  Write-Host '   google-services.json is missing. Get it from Firebase (README, "Phone app" part B, step 2):'
  Write-Host "   add an Android app with package name $PackageName, download the file and put it in"
  Write-Host "   $((Get-Location).Path)"
  Start-Process 'https://console.firebase.google.com/'
  Fail 'add google-services.json, then run this again.'
}
$gs = Get-Content 'google-services.json' -Raw
if ($gs -notmatch [regex]::Escape("`"$PackageName`"")) {
  Fail "google-services.json is for a different app. In Firebase, add an Android app with package name $PackageName and download its file."
}
Ok 'google-services.json found and matches the app'

if (-not $BuildOnly) {
  # --- 2. Database table for phone tokens -------------------------------------------
  Step '2/7  Database: a table for your phone'
  $sql = Get-Content 'supabase\migrations\20261213000000_push_tokens.sql' -Raw
  Set-Clipboard -Value $sql
  Write-Host '   The SQL is copied. The Supabase SQL editor is opening: press Ctrl+V, click Run.'
  Write-Host '   Success is "Success. No rows returned" (click "Run this query" if it shows a warning).'
  Start-Process "https://supabase.com/dashboard/project/$ref/sql/new"
  Read-Host '   Press Enter here once it has run' | Out-Null
  Ok 'database ready'

  # --- 3. Alert job that also sends phone notifications ------------------------------
  Step '3/7  Updating the alert job so it also notifies your phone'
  & npx --yes supabase functions deploy volume-alerts --no-verify-jwt --use-api --project-ref $ref
  if ($LASTEXITCODE -ne 0) {
    & npx --yes supabase functions deploy volume-alerts --no-verify-jwt --project-ref $ref
    Check 'the upload failed. If it says you are not logged in, run: npx supabase login   then run this script again.'
  }
  Ok 'alert job updated'
}

# --- 4. Expo account ----------------------------------------------------------------
Step '4/7  Signing in to Expo (the free service that builds the app)'
$who = & npx --yes eas-cli@latest whoami
if ($LASTEXITCODE -ne 0) {
  Write-Host '   Type your Expo username or email, then your password (the password stays hidden).'
  & npx --yes eas-cli@latest login
  Check 'Expo sign-in did not finish. Run the script again.'
}
Ok 'signed in to Expo'

# --- 5. Expo project ----------------------------------------------------------------
Step '5/7  Linking this folder to an Expo project'
$app = Get-Content 'app.json' -Raw | ConvertFrom-Json
if (-not $app.expo.extra.eas.projectId) {
  # eas init records the project in app.json. These settings let "git pull" keep that change
  # when you download updates.
  if (Test-Path '.git') {
    git config pull.rebase true
    git config rebase.autoStash true
  }
  Write-Host '   If it asks to create a project for @you/manga-tracker, press Enter (Yes).'
  & npx --yes eas-cli@latest init
  Check 'could not create the Expo project.'
  $app = Get-Content 'app.json' -Raw | ConvertFrom-Json
}
$owner = $app.expo.owner
if (-not $owner) { $owner = ((& npx --yes eas-cli@latest whoami) | Select-Object -First 1).Trim() }
Ok "project linked (ID $($app.expo.extra.eas.projectId))"

# --- 6. Build -----------------------------------------------------------------------
Step '6/7  Building the app in the cloud (usually 10 to 20 minutes)'
Write-Host '   If it asks to generate a new Android Keystore, press Enter (Yes). That is the app''s'
Write-Host '   signing key; Expo keeps it for you.'
& npx --yes eas-cli@latest build --platform android --profile phone
Check 'the build failed. The link above shows the build log; copy the red text and send it to Claude.'

if (-not $BuildOnly) {
  # --- 7. Firebase key for notifications --------------------------------------------
  # Done after the build: the build creates the app's entry on expo.dev (with its signing
  # key), and the notification key is only needed when notifications are sent.
  Step '7/7  Giving Expo your Firebase key, so it can deliver notifications'
  Write-Host '   Your Expo project''s Credentials page is opening. There:'
  Write-Host "     1. Under Android, click $PackageName (the build just added it)."
  Write-Host "     2. Under 'FCM V1 service account key', click 'Add a service account key'."
  Write-Host '     3. Upload the private key file from Firebase (a .json file in Downloads with'
  Write-Host "        'firebase-adminsdk' in its name), then click Save."
  Write-Host '   If a "Choose Android upload keystore" form appears instead, close it: you clicked'
  Write-Host '   "Add application identifier". Click the existing identifier instead.'
  Start-Process "https://expo.dev/accounts/$owner/projects/manga-tracker/credentials"
  Read-Host '   Press Enter here once the key shows as added' | Out-Null
  Ok 'notification key added'
}

Write-Host ''
Write-Host 'Done. To install it:' -ForegroundColor Green
Write-Host '   Point your phone''s camera at the QR code from step 6 (scroll up), or open'
Write-Host '   expo.dev on your phone and go to the manga-tracker project, then Builds.'
Write-Host '   Tap Download (or Install), then Install. If Android asks, allow installing apps from your browser.'
Write-Host '   Open Manga Tracker, sign in, and tap Allow when it asks about notifications.'
