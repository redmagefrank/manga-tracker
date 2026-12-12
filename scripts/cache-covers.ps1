# Fixes missing covers across your whole library in one go:
#   1. updates the alert job on Supabase,
#   2. re-reads the English volume list of every series you follow (fills in ISBNs that an
#      earlier read missed),
#   3. looks for a cover for every volume in five places and saves the ones it finds into
#      your Supabase storage, so the phone and the web load the same images,
#   4. lists what is still missing, and why,
#   5. sends the matching app update to your phone.
# Run it from the project folder:
#
#   powershell -ExecutionPolicy Bypass -File scripts\cache-covers.ps1
#
# Anything still missing afterwards can be fixed in the app: tap "Why no cover?" on the
# grey box, then type the ISBN from the back of the book or paste an image link.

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

$url = "https://$ref.supabase.co/functions/v1/volume-alerts"
function CallJob($body) {
  try {
    return Invoke-RestMethod -Method Post -Uri $url -ContentType 'application/json' `
      -Headers @{ 'x-alerts-secret' = $secret } -Body $body -TimeoutSec 300
  } catch {
    $detail = $_.ErrorDetails.Message
    if (-not $detail) { $detail = $_.Exception.Message }
    Fail "the alert job answered with an error: $detail"
  }
}

Step '1/5  Updating the alert job'
& npx --yes supabase functions deploy volume-alerts --no-verify-jwt --use-api --project-ref $ref
if ($LASTEXITCODE -ne 0) {
  & npx --yes supabase functions deploy volume-alerts --no-verify-jwt --project-ref $ref
  if ($LASTEXITCODE -ne 0) { Fail 'the upload failed. If it says you are not logged in, run: npx supabase login   then run this script again.' }
}
Ok 'alert job updated'

Step '2/5  Re-reading the volume list of every series you follow (a few seconds each)'
$start = (Get-Date).ToUniversalTime().ToString('yyyy-MM-ddTHH:mm:ss.fffZ')
$after = ''; $read = 0; $isbns = 0; $muOk = 0; $muFailed = 0; $noWiki = @(); $readFailed = @()
for ($round = 1; $round -le 200; $round++) {
  $r = CallJob (@{ mode = 'resync'; batch = 2; before = $start; after = $after } | ConvertTo-Json -Compress)
  $s = $r.resync
  $read += @($s.done).Count
  $isbns += [int]$s.isbnsFound
  if ($s.mangaUpdates) { $muOk += [int]$s.mangaUpdates.answered; $muFailed += [int]$s.mangaUpdates.failed }
  if ($s.wikipediaUnreachable) { $noWiki += $s.wikipediaUnreachable }
  if ($s.failed) { $readFailed += $s.failed }
  Write-Host "   $read read, $isbns missing ISBNs found, $($s.remaining) to go"
  $after = $s.next
  if ($s.remaining -eq 0) { break }
}
Ok "series re-read, $isbns missing ISBNs filled in"
if ($muOk -or $muFailed) { Write-Host "   MangaUpdates answered for $muOk series$(if ($muFailed) { ", and turned away $muFailed" })." }
if ($readFailed.Count) {
  Write-Host '   These could not be read:' -ForegroundColor Yellow
  $readFailed | ForEach-Object { Write-Host "     $_" }
}
if ($noWiki.Count) {
  Write-Host "   Wikipedia didn't answer for $($noWiki.Count) of them, so they kept their old list: $($noWiki -join ', ')" -ForegroundColor Yellow
  Write-Host '   Running this script again later usually fixes that.'
}

Step '3/5  Finding and saving covers (about a minute per 30 volumes)'
$saved = 0; $none = 0; $missing = @()
for ($round = 1; $round -le 100; $round++) {
  # The first round also looks again at volumes where no cover was found before.
  $body = if ($round -eq 1) { '{"mode": "covers", "batch": 30, "recheck": true}' } else { '{"mode": "covers", "batch": 30}' }
  $r = CallJob $body
  $c = $r.covers
  if ($c -is [string]) {
    # The cover columns aren't in the database yet: add them once, then carry on.
    Set-Clipboard -Value (Get-Content 'supabase\migrations\20261214000000_cover_cache.sql' -Raw)
    Write-Host '   Your database needs a place for the covers first. The SQL is copied and the'
    Write-Host '   Supabase SQL editor is opening: press Ctrl+V, click Run ("Success. No rows returned").'
    Start-Process "https://supabase.com/dashboard/project/$ref/sql/new"
    Read-Host '   Press Enter here once it has run' | Out-Null
    $round = 0
    continue
  }
  if ($c.failed) { Fail "saving to storage failed: $($c.failed -join '; ')" }
  $saved += $c.saved; $none += $c.noCoverYet
  if ($c.noCover) { $missing += $c.noCover }
  Write-Host "   $saved saved, $none with no cover anywhere yet, $($c.stillToCheck) to go"
  if ($c.stillToCheck -eq 0) { break }
}
Ok "$saved covers saved"

Step '4/5  What is still missing'
if (-not $missing.Count) {
  Ok 'every volume has a cover'
} else {
  $noIsbn = @($missing | Where-Object { $_ -like '*(no ISBN or cover link)' })
  $linkOnly = @($missing | Where-Object { $_ -like '*(cover link only)' })
  $withIsbn = @($missing | Where-Object { $_ -like '*(ISBN *' })
  if ($noIsbn.Count) {
    Write-Host "   Released, but no ISBN known ($($noIsbn.Count)): add the ISBN from the back of the book in the app." -ForegroundColor Yellow
    $noIsbn | ForEach-Object { Write-Host "     $($_ -replace ' \(no ISBN or cover link\)$', '')" }
  }
  if ($withIsbn.Count) {
    Write-Host "   Has an ISBN, but no cover site has a picture yet ($($withIsbn.Count)): paste an image link in the app." -ForegroundColor Yellow
    $withIsbn | ForEach-Object { Write-Host "     $_" }
  }
  if ($linkOnly.Count) {
    Write-Host "   Saved cover link doesn't work ($($linkOnly.Count)): add the ISBN or a new link in the app." -ForegroundColor Yellow
    $linkOnly | ForEach-Object { Write-Host "     $($_ -replace ' \(cover link only\)$', '')" }
  }
  Write-Host '   To fix one: open the series in the app, tap "Why no cover?" on its grey box.'
  Write-Host '   Or copy this list and send it to Claude.'
}

Step '5/5  Sending the app update to your phone'
& powershell -ExecutionPolicy Bypass -File scripts\update-phone.ps1
if ($LASTEXITCODE -ne 0) { Fail 'the phone update failed (see above).' }
