# One-time setup for automatic updates. After this, every change Claude pushes to GitHub is
# checked, then sent out by itself: database changes and the alert job go to Supabase, and
# the app update goes to your phone. No more scripts to run after a change.
#
# It walks you through adding five secrets (passwords GitHub keeps for the update job and
# never shows again) in your browser. Run it from the project folder:
#
#   powershell -ExecutionPolicy Bypass -File scripts\setup-auto-updates.ps1
#
# Nothing is sent anywhere by this script: it only opens web pages and copies values from
# your .env.local to the clipboard for you to paste.

$ErrorActionPreference = 'Stop'
Set-Location (Split-Path -Parent $PSScriptRoot)

function Fail($text) { Write-Host ''; Write-Host "Stopped: $text" -ForegroundColor Red; exit 1 }

if (-not (Test-Path '.env.local')) { Fail '.env.local is missing. Run this from the manga-tracker folder.' }
$settings = @{}
foreach ($line in Get-Content '.env.local') {
  if ($line -match '^\s*(EXPO_PUBLIC_[A-Z0-9_]+)\s*=\s*(.*)$') { $settings[$Matches[1]] = $Matches[2].Trim().Trim('"') }
}
if (-not $settings['EXPO_PUBLIC_SUPABASE_URL'] -or -not $settings['EXPO_PUBLIC_SUPABASE_ANON_KEY']) {
  Fail '.env.local needs EXPO_PUBLIC_SUPABASE_URL and EXPO_PUBLIC_SUPABASE_ANON_KEY.'
}

$repo = 'redmagefrank/manga-tracker'
$remote = (& git remote get-url origin 2>$null)
if ($remote -match 'github\.com[/:]([^/]+/[^/.]+)') { $repo = $Matches[1] }
$newSecret = "https://github.com/$repo/settings/secrets/actions/new"

function AddSecret($name, $step, $total, $howToGetValue) {
  Write-Host ''
  Write-Host "== Secret $step of ${total}: $name" -ForegroundColor Cyan
  & $howToGetValue
  Start-Process $newSecret
  Write-Host "   On the GitHub page that just opened:"
  Write-Host "     Name:   $name" -ForegroundColor Yellow
  Write-Host '     Secret: press Ctrl+V'
  Write-Host '   then click "Add secret".'
  Read-Host '   Press Enter here when it is added'
}

$total = if ($settings['EXPO_PUBLIC_GOOGLE_BOOKS_API_KEY']) { 6 } else { 5 }
Write-Host 'This takes about five minutes. Sign in to GitHub in your browser if it asks.' -ForegroundColor Green

$n = 0
foreach ($name in @('EXPO_PUBLIC_SUPABASE_URL', 'EXPO_PUBLIC_SUPABASE_ANON_KEY', 'EXPO_PUBLIC_GOOGLE_BOOKS_API_KEY')) {
  if (-not $settings[$name]) { continue }
  $n++
  $value = $settings[$name]
  $copy = { Set-Clipboard -Value $value; Write-Host '   Copied from your .env.local.' }.GetNewClosure()
  AddSecret $name $n $total $copy
}

$n++
AddSecret 'SUPABASE_ACCESS_TOKEN' $n $total {
  Start-Process 'https://supabase.com/dashboard/account/tokens'
  Write-Host '   A Supabase page opened. Click "Generate new token", name it GitHub updates,'
  Write-Host '   then click the copy button next to the new token.'
  Read-Host '   Press Enter here once it is copied'
}

$n++
AddSecret 'EXPO_TOKEN' $n $total {
  Start-Process 'https://expo.dev/settings/access-tokens'
  Write-Host '   An Expo page opened. Click "Create token", name it GitHub updates, click Generate,'
  Write-Host '   then copy the token it shows.'
  Read-Host '   Press Enter here once it is copied'
}
Set-Clipboard -Value ' ' # don't leave a token on the clipboard

Write-Host ''
Write-Host '== Last step: send out what is waiting' -ForegroundColor Cyan
Start-Process "https://github.com/$repo/actions/workflows/ship.yml"
Write-Host '   On the GitHub page that opened, click "Run workflow" (right side), then the green'
Write-Host '   "Run workflow" button. In about five minutes a green tick means it worked.'
Write-Host ''
Write-Host 'Done. From now on changes go out by themselves: just restart the app on your phone' -ForegroundColor Green
Write-Host '(twice) to pick them up. If a run ever shows a red X, send Claude a screenshot.'
