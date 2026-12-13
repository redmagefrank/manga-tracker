# Shows everything about one volume's cover, to track down a wrong or grey one: what the
# database has for it (ISBN, cover link, saved file), and what the saved file and each cover
# site actually send back to the server. Run it from the project folder:
#
#   powershell -ExecutionPolicy Bypass -File scripts\inspect-cover.ps1 "Yu Yu Hakusho" 19
#
# The full report is copied to the clipboard, ready to paste to Claude, and the saved cover
# opens in your browser.

param([string]$Title, [int]$Number)
$ErrorActionPreference = 'Stop'
Set-Location (Split-Path -Parent $PSScriptRoot)
function Fail($text) { Write-Host ''; Write-Host "Stopped: $text" -ForegroundColor Red; exit 1 }
$env:Path = [Environment]::GetEnvironmentVariable('Path', 'Machine') + ';' + [Environment]::GetEnvironmentVariable('Path', 'User')

if (-not $Title) { $Title = Read-Host 'Series name (part of it is fine)' }
if (-not $Number) { $Number = [int](Read-Host 'Volume number') }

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

$body = @{ mode = 'inspect'; title = $Title; number = $Number } | ConvertTo-Json -Compress
function Inspect {
  try {
    return Invoke-RestMethod -Method Post -Uri "https://$ref.supabase.co/functions/v1/volume-alerts" `
      -ContentType 'application/json' -Headers @{ 'x-alerts-secret' = $secret } -Body $body -TimeoutSec 120
  } catch {
    $detail = $_.ErrorDetails.Message
    if (-not $detail) { $detail = $_.Exception.Message }
    Fail "the alert job answered with an error: $detail"
  }
}

$r = Inspect
if ($null -eq $r.inspect) {
  # The alert job on Supabase is older than this script: update it once, then ask again.
  Write-Host 'Updating the alert job (it does the checking)...'
  $ErrorActionPreference = 'Continue' # the Supabase tool prints warnings that aren't errors
  & npx --yes supabase functions deploy volume-alerts --no-verify-jwt --use-api --project-ref $ref
  if ($LASTEXITCODE -ne 0) { & npx --yes supabase functions deploy volume-alerts --no-verify-jwt --project-ref $ref }
  $deployed = $LASTEXITCODE -eq 0
  $ErrorActionPreference = 'Stop'
  if (-not $deployed) { Fail 'the upload failed. If it says you are not logged in, run: npx supabase login' }
  $r = Inspect
}

function Show($label, $p) {
  if (-not $p) { Write-Host "   ${label}: none"; return }
  if ($p.error) { Write-Host "   ${label}: failed ($($p.error))" -ForegroundColor Yellow; return }
  $flags = @()
  if ($p.placeholderSize) { $flags += 'placeholder size' }
  if ($p.blank) { $flags += 'looks blank' }
  $flag = if ($flags.Count) { "  <-- $($flags -join ', ')" } else { '' }
  Write-Host "   ${label}: HTTP $($p.status), $($p.contentType), $($p.bytes) bytes, $($p.dimensions)$flag"
  Write-Host "      $($p.url)" -ForegroundColor DarkGray
}

if (-not $r.inspect.Count) { Fail "no volume $Number found in a series matching ""$Title""." }
foreach ($v in $r.inspect) {
  Write-Host ''
  if (-not $v.volume) {
    # The series itself: its AniList entry and its own picture (shown on My Manga).
    Write-Host "== $($v.series) (series)" -ForegroundColor Cyan
    Write-Host "   AniList: $($v.anilistUrl)   publisher: $($v.publisher)"
    Show 'series picture' $v.seriesCover
    continue
  }
  Write-Host "== $($v.series), $($v.volume.edition) $($v.volume.number)" -ForegroundColor Cyan
  Write-Host "   ISBN: $($v.volume.isbn)   source: $($v.volume.source)"
  Write-Host "   cover link: $($v.coverUrl)"
  Write-Host "   saved file: $($v.coverPath)   checked: $($v.coverCheckedAt)"
  Show 'saved copy' $v.saved
  $i = 1
  foreach ($s in $v.sources) { Show "source $i" $s; $i++ }
  if ($v.saved -and $v.saved.url) { Start-Process $v.saved.url }
}

$r | ConvertTo-Json -Depth 8 | Set-Clipboard
Write-Host ''
Write-Host 'The full report is copied: paste it to Claude.' -ForegroundColor Green
