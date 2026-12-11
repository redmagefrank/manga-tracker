# Sends app changes to the Android app over the air, without a new build. The app picks
# them up the next time it's opened (close it fully and open it again to see them now).
# Run it from the project folder:
#
#   powershell -ExecutionPolicy Bypass -File scripts\update-phone.ps1
#
# Only works for changes to the app's code. Changes to app.json, icons, or new libraries
# need a new build: scripts\build-android.ps1 -BuildOnly

$ErrorActionPreference = 'Stop'
Set-Location (Split-Path -Parent $PSScriptRoot)

function Fail($text) { Write-Host ''; Write-Host "Stopped: $text" -ForegroundColor Red; exit 1 }

$env:Path = [Environment]::GetEnvironmentVariable('Path', 'Machine') + ';' + [Environment]::GetEnvironmentVariable('Path', 'User')
$env:EAS_NO_VCS = '1'
$env:EAS_PROJECT_ROOT = (Get-Location).Path

if (-not (Test-Path '.env.local')) { Fail '.env.local is missing. The app needs it to sign in.' }

# EAS doesn't read .env.local for updates, so pass its settings (your Supabase project and
# Google Books key) along directly. Without them the app can't find your project.
$loaded = 0
foreach ($line in Get-Content '.env.local') {
  if ($line -match '^\s*(EXPO_PUBLIC_[A-Z0-9_]+)\s*=\s*(.*)$') {
    Set-Item -Path "Env:$($Matches[1])" -Value $Matches[2].Trim().Trim('"')
    $loaded++
  }
}
if (-not $env:EXPO_PUBLIC_SUPABASE_URL -or -not $env:EXPO_PUBLIC_SUPABASE_ANON_KEY) {
  Fail '.env.local needs EXPO_PUBLIC_SUPABASE_URL and EXPO_PUBLIC_SUPABASE_ANON_KEY.'
}
Write-Host "   Using $loaded settings from .env.local"

Write-Host '== Installing the latest app libraries (npm install)' -ForegroundColor Cyan
& npm install --no-audit --no-fund
if ($LASTEXITCODE -ne 0) { Fail 'npm install failed.' }

Write-Host ''
Write-Host '== Sending the update (a minute or two)' -ForegroundColor Cyan
& npx --yes eas-cli@latest update --channel phone --environment preview --platform android --message "Update from $(Get-Date -Format 'yyyy-MM-dd HH:mm')"
if ($LASTEXITCODE -ne 0) { Fail 'the update failed. Copy the red text above and send it to Claude.' }

Write-Host ''
Write-Host 'Done. On your phone, close Manga Tracker fully (swipe it away), then open it.' -ForegroundColor Green
Write-Host 'It downloads the update in the background; if nothing changed yet, close and open it once more.'
