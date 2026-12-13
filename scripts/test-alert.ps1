# Sends YOUR account a sample alert right now (email, plus a phone notification on each
# phone signed in to it), to check that alerts reach you. No one else gets anything: it first
# lists the accounts (emails shortened), then asks for the email you sign in with.
# Run it from the project folder, after setup-alerts.ps1:
#
#   powershell -ExecutionPolicy Bypass -File scripts\test-alert.ps1
#
# The sample lists the next announced volume (or else the newest) of a few series you follow. Nothing is recorded,
# so your real alerts carry on as before. The job is uploaded automatically on every change; -Upload re-uploads it by hand.

param([switch]$Upload, [string]$Email = '')

$ErrorActionPreference = 'Stop'
Set-Location (Split-Path -Parent $PSScriptRoot)

function Fail($text) { Write-Host ''; Write-Host "Stopped: $text" -ForegroundColor Red; exit 1 }

$ref = ''
if (Test-Path '.env.local') {
  $m = Select-String -Path '.env.local' -Pattern 'https://([a-z0-9]+)\.supabase\.co' | Select-Object -First 1
  if ($m) { $ref = $m.Matches[0].Groups[1].Value }
}
if (-not $ref) { Fail 'could not find your Supabase URL in .env.local.' }

$secret = ''
if (Test-Path 'alerts-setup.local.sql') {
  $m = Select-String -Path 'alerts-setup.local.sql' -Pattern "'x-alerts-secret', '([0-9a-f]+)'" | Select-Object -First 1
  if ($m) { $secret = $m.Matches[0].Groups[1].Value }
}
if (-not $secret) { Fail 'alerts-setup.local.sql is missing. Run scripts\setup-alerts.ps1 first.' }

if ($Upload) {
  # Makes sure Supabase has the latest version of the alert job (which includes the test).
  Write-Host '== Uploading the latest alert job' -ForegroundColor Cyan
  & npx --yes supabase functions deploy volume-alerts --no-verify-jwt --use-api --project-ref $ref
  if ($LASTEXITCODE -ne 0) {
    & npx --yes supabase functions deploy volume-alerts --no-verify-jwt --project-ref $ref
    if ($LASTEXITCODE -ne 0) { Fail 'the upload failed. Copy the red text above and send it to Claude.' }
  }
}

function CallJob($body) {
  try {
    return Invoke-RestMethod -Method Post -Uri "https://$ref.supabase.co/functions/v1/volume-alerts" `
      -ContentType 'application/json' -Headers @{ 'x-alerts-secret' = $secret } `
      -Body ($body | ConvertTo-Json -Compress) -TimeoutSec 120
  } catch {
    $detail = $_.ErrorDetails.Message
    if (-not $detail -and $_.Exception.Response) {
      # Windows PowerShell 5 leaves the job's own explanation in the response body.
      try { $detail = (New-Object System.IO.StreamReader($_.Exception.Response.GetResponseStream())).ReadToEnd() } catch {}
    }
    if (-not $detail) { $detail = $_.Exception.Message }
    Fail "the alert job answered with an error: $detail"
  }
}

# The app's Firebase file and the key uploaded to Expo must come from the same Firebase
# project, or Google turns phone notifications down. Shows both project names (not secret).
if (Test-Path 'google-services.json') {
  $appProject = (Get-Content 'google-services.json' -Raw | ConvertFrom-Json).project_info.project_id
  Write-Host ''
  Write-Host "== Firebase project built into the app: $appProject" -ForegroundColor Cyan
  $keys = Get-ChildItem "$env:USERPROFILE\Downloads" -Filter '*firebase-adminsdk*.json' -ErrorAction SilentlyContinue |
    Sort-Object LastWriteTime -Descending
  foreach ($k in $keys) {
    $keyProject = (Get-Content $k.FullName -Raw | ConvertFrom-Json).project_id
    $color = if ($keyProject -eq $appProject) { 'Green' } else { 'Red' }
    Write-Host ("   Key file {0}: project {1}" -f $k.Name, $keyProject) -ForegroundColor $color
  }
  if (-not $keys) { Write-Host '   (no firebase-adminsdk key file in Downloads to compare)' }
}

Write-Host ''
Write-Host '== Accounts in the app' -ForegroundColor Cyan
$list = CallJob @{ mode = 'accounts' }
foreach ($a in $list.accounts) {
  Write-Host ("   {0}   phones: {1}   series with alerts: {2}" -f $a.email, $a.phones, $a.seriesWithAlerts)
}

Write-Host ''
if (-not $Email) { $Email = Read-Host 'Type the email you sign in to the app with (only that account gets the test)' }
if (-not $Email.Trim()) { Fail 'no email typed, so nothing was sent.' }

Write-Host ''
Write-Host '== Sending a test alert to that account only' -ForegroundColor Cyan
$r = CallJob @{ mode = 'test'; email = $Email.Trim() }
Write-Host "   Account: $($r.account)"

foreach ($e in $r.emails) {
  if ($e.emailed) { Write-Host "   Email sent to $($e.to): $($e.subject)" -ForegroundColor Green }
  elseif ($e.error) { Write-Host "   Email not sent: $($e.error)" -ForegroundColor Red }
  elseif ($e.emailSkipped) { Write-Host "   No email: $($e.emailSkipped)" -ForegroundColor Yellow }
  if ($e.pushed) {
    Write-Host "   Phone notification sent to $($e.pushed) phone(s)" -ForegroundColor Green
    foreach ($rc in $e.receipts) {
      $color = if ($rc -like 'handed to Google*') { 'Green' } elseif ($rc -like 'no receipt*') { 'Yellow' } else { 'Red' }
      Write-Host "   Receipt: $rc" -ForegroundColor $color
    }
    foreach ($rc in $e.plainReceipts) {
      $color = if ($rc -like 'handed to Google*') { 'Green' } else { 'Red' }
      Write-Host "   Plain test notification: $rc" -ForegroundColor $color
    }
  }
  elseif ($e.pushError) { Write-Host "   Phone notification failed: $($e.pushError)" -ForegroundColor Red }
  elseif (-not $e.phones) { Write-Host '   No phone yet: install the Android app and allow notifications to get these on your phone too.' }
}
Write-Host ''
Write-Host 'How the real alerts are doing for that account:'
Write-Host "   Series with alerts on:           $($r.followed)"
Write-Host "   Of those, checked at least once: $($r.alertsStarted)  (all of them within about a day of setup)"
Write-Host "   News waiting for the next email: $($r.waitingForNextEmail)  (sent at 13:00 UTC)"
Write-Host ''
Write-Host 'Check your inbox (and spam folder) and your phone for the alert marked [Test]. It can take a minute.'
