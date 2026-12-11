# Saves a verified cover for every volume into your Supabase storage, so the phone and the
# web load the same images from one place, then sends the matching app update to your
# phone. Run it from the project folder:
#
#   powershell -ExecutionPolicy Bypass -File scripts\cache-covers.ps1
#
# After this, new volumes get their covers saved automatically by the hourly alert job.

$ErrorActionPreference = 'Stop'
Set-Location (Split-Path -Parent $PSScriptRoot)

function Step($text) { Write-Host ''; Write-Host "== $text" -ForegroundColor Cyan }
function Ok($text) { Write-Host "   OK: $text" -ForegroundColor Green }
function Fail($text) { Write-Host ''; Write-Host "Stopped: $text" -ForegroundColor Red; exit 1 }

$env:Path = [Environment]::GetEnvironmentVariable('Path', 'Machine') + ';' + [Environment]::GetEnvironmentVariable('Path', 'User')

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

Step '1/4  Database: a place for the covers'
Set-Clipboard -Value (Get-Content 'supabase\migrations\20261214000000_cover_cache.sql' -Raw)
Write-Host '   The SQL is copied. The Supabase SQL editor is opening: press Ctrl+V, click Run.'
Write-Host '   Success is "Success. No rows returned".'
Start-Process "https://supabase.com/dashboard/project/$ref/sql/new"
Read-Host '   Press Enter here once it has run' | Out-Null
Ok 'database ready'

Step '2/4  Updating the alert job (it saves the covers)'
& npx --yes supabase functions deploy volume-alerts --no-verify-jwt --use-api --project-ref $ref
if ($LASTEXITCODE -ne 0) {
  & npx --yes supabase functions deploy volume-alerts --no-verify-jwt --project-ref $ref
  if ($LASTEXITCODE -ne 0) { Fail 'the upload failed. If it says you are not logged in, run: npx supabase login   then run this script again.' }
}
Ok 'alert job updated'

Step '3/4  Saving covers (about a minute per 30 volumes)'
$url = "https://$ref.supabase.co/functions/v1/volume-alerts"
$saved = 0; $none = 0; $missing = @()
for ($round = 1; $round -le 60; $round++) {
  # The first round also looks again at volumes where no cover was found before.
  $body = if ($round -eq 1) { '{"mode": "covers", "batch": 30, "recheck": true}' } else { '{"mode": "covers", "batch": 30}' }
  try {
    $r = Invoke-RestMethod -Method Post -Uri $url -ContentType 'application/json' `
      -Headers @{ 'x-alerts-secret' = $secret } -Body $body -TimeoutSec 300
  } catch {
    $detail = $_.ErrorDetails.Message
    if (-not $detail) { $detail = $_.Exception.Message }
    Fail "the alert job answered with an error: $detail"
  }
  $c = $r.covers
  if ($c -is [string]) { Fail "the alert job says: $c. Run step 1's SQL, then this script again." }
  if ($c.failed) { Fail "saving to storage failed: $($c.failed -join '; ')" }
  $saved += $c.saved; $none += $c.noCoverYet
  if ($c.noCover) { $missing += $c.noCover }
  Write-Host "   $saved saved, $none with no cover anywhere yet, $($c.stillToCheck) to go"
  if ($c.stillToCheck -eq 0) { break }
}
Ok 'covers saved'
if ($missing.Count) {
  Write-Host '   No cover found anywhere for (first ones listed; send this list to Claude if it looks wrong):'
  $missing | Select-Object -First 40 | ForEach-Object { Write-Host "     $_" }
}

Step '4/4  Sending the app update to your phone'
& powershell -ExecutionPolicy Bypass -File scripts\update-phone.ps1
if ($LASTEXITCODE -ne 0) { Fail 'the phone update failed (see above).' }
