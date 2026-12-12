# Makes the sign-up and "Forgot password?" emails send a 6-digit code (typed into the app)
# instead of Supabase's standard link, which opens a web page that doesn't exist for this
# app. Sets both emails through the Supabase API, so there's nothing to edit in the dashboard. Run it from the project folder:
#
#   powershell -ExecutionPolicy Bypass -File scripts\setup-reset-email.ps1
#
# It asks for a Supabase access token once (made on your Supabase account page). The token
# is used for this run only and isn't saved anywhere.

$ErrorActionPreference = 'Stop'
Set-Location (Split-Path -Parent $PSScriptRoot)
function Fail($text) { Write-Host ''; Write-Host "Stopped: $text" -ForegroundColor Red; exit 1 }
function Ok($text) { Write-Host "   OK: $text" -ForegroundColor Green }

$ref = ''
if (Test-Path '.env.local') {
  $m = Select-String -Path '.env.local' -Pattern 'https://([a-z0-9]+)\.supabase\.co' | Select-Object -First 1
  if ($m) { $ref = $m.Matches[0].Groups[1].Value }
}
if (-not $ref) { Fail 'could not find your Supabase URL in .env.local.' }

Write-Host ''
Write-Host '== A Supabase access token (for this run only)' -ForegroundColor Cyan
Write-Host '   Your Supabase account page is opening. Click "Generate new token", name it'
Write-Host '   "email codes", any expiry (7 days is fine), and give it only these two permissions,'
Write-Host '   each set to Read and write:' -NoNewline
Write-Host ' Auth config, Project settings' -ForegroundColor Yellow
Write-Host '   Click Generate and copy the token (it starts with sbp_).'
Start-Process 'https://supabase.com/dashboard/account/tokens'
$secure = Read-Host '   Paste the token here and press Enter (it stays hidden)' -AsSecureString
$token = [Runtime.InteropServices.Marshal]::PtrToStringAuto([Runtime.InteropServices.Marshal]::SecureStringToBSTR($secure))
if (-not $token.Trim()) { Fail 'no token was pasted.' }
$headers = @{ Authorization = "Bearer $($token.Trim())" }
$api = "https://api.supabase.com/v1/projects/$ref/config/auth"

function Call($method, $body) {
  try {
    if ($body) {
      return Invoke-RestMethod -Method $method -Uri $api -Headers $headers -ContentType 'application/json' -Body ($body | ConvertTo-Json -Compress)
    }
    return Invoke-RestMethod -Method $method -Uri $api -Headers $headers
  } catch {
    $detail = $_.ErrorDetails.Message
    if (-not $detail) { $detail = $_.Exception.Message }
    if ($detail -match 'Unauthorized|401') { Fail 'Supabase did not accept that token. Copy it again (all of it) and rerun.' }
    if ($detail -match 'permission') { Fail 'the token is missing a permission: make a new one with Auth config and Project settings, both Read and write.' }
    Fail "Supabase answered: $detail"
  }
}

Write-Host ''
Write-Host '== Checking your email settings' -ForegroundColor Cyan
$auth = Call 'Get' $null
if ($auth.smtp_host) { Ok "emails are sent through $($auth.smtp_host)" }
else { Write-Host '   No custom email sender (SMTP) is set, so Supabase may refuse to change the email. Trying anyway.' -ForegroundColor Yellow }

Write-Host ''
Write-Host '== Setting the sign-up and "Reset password" emails to send a code' -ForegroundColor Cyan
$body = @{
  mailer_subjects_confirmation          = 'Your Manga Tracker sign-up code'
  mailer_templates_confirmation_content = '<h2>Welcome to Manga Tracker</h2><p>Your code is <strong>{{ .Token }}</strong></p><p>Enter it in the app to finish creating your account. If you didn''t sign up, ignore this email.</p>'
  mailer_subjects_recovery          = 'Your Manga Tracker reset code'
  mailer_templates_recovery_content = '<h2>Reset your Manga Tracker password</h2><p>Your code is <strong>{{ .Token }}</strong></p><p>Enter it in the app with your new password. It expires in an hour. If you didn''t ask for this, ignore this email.</p>'
}
Call 'Patch' $body | Out-Null

$check = Call 'Get' $null
if ($check.mailer_templates_recovery_content -notmatch '\.Token') { Fail 'Supabase kept the old email. Send Claude a screenshot of this window.' }
if ($check.mailer_templates_confirmation_content -notmatch '\.Token') { Fail 'Supabase kept the old sign-up email. Send Claude a screenshot of this window.' }
Ok 'the sign-up and reset emails now send a code'

Write-Host ''
Write-Host 'Done. New accounts now get a code to type into the app. Emails sent before this still' -ForegroundColor Green
Write-Host 'have the old link: tapping it already confirmed the account, so that person can just sign in.' -ForegroundColor Green
Write-Host 'You can delete the token on the Supabase page now (Revoke); this script does not need it again.'
