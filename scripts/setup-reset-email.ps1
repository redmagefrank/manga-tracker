# Sets up the app's two account emails through the Supabase API, so there's nothing to edit in
# the dashboard:
# - "Forgot password?" sends a 6-digit code, typed into the app with the new password.
# - Sign-up sends a confirmation link that opens the app's "Account confirmed" page on the
#   phone (instead of Supabase's standard web address, which doesn't exist for this app).
# - An invite (Supabase > Authentication > Users > Invite user) sends a 6-digit code, typed into
#   the app under "Got an invite?" with the new person's password. Run it from the project folder:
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
Write-Host '== Setting the sign-up link and the "Reset password" code' -ForegroundColor Cyan
# The app's own links (mangatracker://...) may be opened after confirming, and are where links
# lead by default.
$allow = @($auth.uri_allow_list -split ',' | ForEach-Object { $_.Trim() } | Where-Object { $_ })
if ($allow -notcontains 'mangatracker://**') { $allow += 'mangatracker://**' }
$body = @{
  site_url                              = 'mangatracker://confirmed'
  uri_allow_list                        = ($allow -join ',')
  mailer_subjects_confirmation          = 'Confirm your Manga Tracker account'
  mailer_templates_confirmation_content = '<h2>Welcome to Manga Tracker</h2><p>Tap the link below on your phone to confirm your account. It opens the app and signs you in.</p><p><a href="{{ .ConfirmationURL }}">Confirm my account</a></p><p>If you didn''t sign up, ignore this email.</p>'
  mailer_subjects_recovery          = 'Your Manga Tracker reset code'
  mailer_templates_recovery_content = '<h2>Reset your Manga Tracker password</h2><p>Your code is <strong>{{ .Token }}</strong></p><p>Enter it in the app with your new password. It expires in an hour. If you didn''t ask for this, ignore this email.</p>'
  mailer_subjects_invite            = 'You''re invited to Manga Tracker'
  mailer_templates_invite_content   = '<h2>You''re invited to Manga Tracker</h2><p>Your invite code is <strong>{{ .Token }}</strong></p><p>Open the Manga Tracker app, tap <strong>Got an invite? Set up your account</strong>, and enter this email address, the code and a password. The code expires in an hour; if it runs out, ask for a new invite.</p>'
}
Call 'Patch' $body | Out-Null

$check = Call 'Get' $null
if ($check.mailer_templates_recovery_content -notmatch '\.Token') { Fail 'Supabase kept the old email. Send Claude a screenshot of this window.' }
if ($check.mailer_templates_confirmation_content -notmatch 'ConfirmationURL') { Fail 'Supabase kept the old sign-up email. Send Claude a screenshot of this window.' }
if ($check.mailer_templates_invite_content -notmatch '\.Token') { Fail 'Supabase kept the old invite email. Send Claude a screenshot of this window.' }
Ok 'sign-up sends a confirmation link that opens the app; Forgot password and invites send a code'

Write-Host ''
Write-Host 'Done. New accounts get a link that opens the app on the phone, confirmed and signed in.' -ForegroundColor Green
Write-Host 'You can delete the token on the Supabase page now (Revoke); this script does not need it again.'
