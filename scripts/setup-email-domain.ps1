# Lets the app email everyone, not just you: password reset codes, sign-up emails and
# new-volume alerts are sent from your own domain through Resend. Run it from the project
# folder, with your domain (one you own):
#
#   powershell -ExecutionPolicy Bypass -File scripts\setup-email-domain.ps1 -Domain example.com
#
# It walks you through adding the domain in Resend, then asks for a Resend key and a Supabase
# access token (both pasted hidden, used for this run only, saved nowhere) and sets Supabase
# to send through Resend from noreply@ your domain. It also asks where bug reports should go
# (you), and removes the old ALERTS_TO setting, so every person's new-volume alerts go to the
# email they signed up with.

param([string]$Domain = '')

$ErrorActionPreference = 'Stop'
Set-Location (Split-Path -Parent $PSScriptRoot)
function Fail($text) { Write-Host ''; Write-Host "Stopped: $text" -ForegroundColor Red; exit 1 }
function Ok($text) { Write-Host "   OK: $text" -ForegroundColor Green }
function Hidden($prompt) {
  $secure = Read-Host $prompt -AsSecureString
  return [Runtime.InteropServices.Marshal]::PtrToStringAuto([Runtime.InteropServices.Marshal]::SecureStringToBSTR($secure)).Trim()
}

$ref = ''
if (Test-Path '.env.local') {
  $m = Select-String -Path '.env.local' -Pattern 'https://([a-z0-9]+)\.supabase\.co' | Select-Object -First 1
  if ($m) { $ref = $m.Matches[0].Groups[1].Value }
}
if (-not $ref) { Fail 'could not find your Supabase URL in .env.local.' }

if (-not $Domain) { $Domain = Read-Host 'Your domain (for example mangashelf.com)' }
$Domain = $Domain.Trim().ToLower() -replace '^https?://', '' -replace '^www\.', '' -replace '/.*$', ''
if ($Domain -notmatch '^[a-z0-9-]+(\.[a-z0-9-]+)+$') { Fail "'$Domain' doesn't look like a domain." }
$sender = "noreply@$Domain"

Write-Host ''
Write-Host "== 1 of 3: add $Domain to Resend" -ForegroundColor Cyan
Start-Process 'https://resend.com/domains'
Write-Host '   On the Resend page that opened: click "Add domain", type' -NoNewline
Write-Host " $Domain" -ForegroundColor Yellow -NoNewline
Write-Host ', click Add.'
Write-Host '   If your domain is on Cloudflare, click "Auto configure" and approve. Otherwise copy the'
Write-Host '   records it lists into your domain seller''s DNS page.'
Write-Host '   Wait until Resend shows "Verified" (usually a few minutes, sometimes up to an hour).'
Read-Host '   Press Enter here once it says Verified (if it already does, just press Enter)'

Write-Host ''
Write-Host '== 2 of 3: a Resend key for Supabase' -ForegroundColor Cyan
Start-Process 'https://resend.com/api-keys'
Write-Host '   Click "Create API key", name it Manga Tracker, Permission: Sending access,'
Write-Host "   Domain: $Domain, click Add, then copy the key (it starts with re_)."
Write-Host '   (Resend shows a key only once. If you made one on an earlier try, make a new one.)'
$resendKey = Hidden '   Paste it here and press Enter (it stays hidden)'
if ($resendKey -notmatch '^re_') { Fail 'that does not look like a Resend key (it should start with re_).' }

Write-Host ''
Write-Host '== 3 of 3: a Supabase access token (for this run only)' -ForegroundColor Cyan
Start-Process 'https://supabase.com/dashboard/account/tokens'
Write-Host '   Click "Generate new token", name it email setup, any expiry (7 days is fine), and give it'
Write-Host '   only these three permissions, each set to Read and write:'
Write-Host '     Auth config, Project settings, Edge function secrets' -ForegroundColor Yellow
$token = Hidden '   Copy the token, paste it here and press Enter (it stays hidden)'
if (-not $token) { Fail 'no token was pasted.' }
$headers = @{ Authorization = "Bearer $token" }

function Call($method, $path, $body) {
  try {
    $uri = "https://api.supabase.com/v1/projects/$ref/$path"
    if ($null -ne $body) {
      return Invoke-RestMethod -Method $method -Uri $uri -Headers $headers -ContentType 'application/json' -Body (ConvertTo-Json -InputObject $body -Compress -Depth 5)
    }
    return Invoke-RestMethod -Method $method -Uri $uri -Headers $headers
  } catch {
    $detail = $_.ErrorDetails.Message
    if (-not $detail) { $detail = $_.Exception.Message }
    if ($detail -match 'Unauthorized|401') { Fail 'Supabase did not accept that token. Copy it again (all of it) and rerun.' }
    if ($detail -match 'Forbidden|403') { Fail 'the token is missing a permission: make a new one with Auth config, Project settings and Edge function secrets, each Read and write.' }
    Fail "Supabase answered: $detail"
  }
}

$bugTo = (Read-Host '   Your email address, for bug reports from the app').Trim()
if ($bugTo -notmatch '^[^@\s]+@[^@\s]+\.[^@\s]+$') { Fail "'$bugTo' doesn't look like an email address." }

Write-Host ''
Write-Host '== Setting up Supabase' -ForegroundColor Cyan
# Sign-in emails (reset codes, sign-up confirmations) go through Resend's mail server.
Call 'Patch' 'config/auth' @{
  smtp_host             = 'smtp.resend.com'
  smtp_port             = '465'
  smtp_user             = 'resend'
  smtp_pass             = $resendKey
  smtp_admin_email      = $sender
  smtp_sender_name      = 'Manga Tracker'
  rate_limit_email_sent = 30
} | Out-Null
$auth = Call 'Get' 'config/auth' $null
if ($auth.smtp_admin_email -ne $sender) { Fail 'Supabase kept the old email settings. Send Claude a screenshot of this window.' }
Ok "sign-in emails come from $sender"

# New-volume alert emails, sent by the alert job.
Call 'Post' 'secrets' @(
  @{ name = 'ALERTS_FROM'; value = "Manga Tracker <$sender>" },
  @{ name = 'RESEND_API_KEY'; value = $resendKey },
  @{ name = 'BUG_REPORTS_TO'; value = $bugTo }
) | Out-Null
Ok "volume alerts come from $sender"
Ok "bug reports go to $bugTo"

# The old ALERTS_TO setting sent everyone's alerts to one inbox. The alert job ignores it now;
# removing it keeps the settings list clear. (Not there: nothing to remove.)
$names = @((Call 'Get' 'secrets' $null) | ForEach-Object { $_.name })
if ($names -contains 'ALERTS_TO') {
  Call 'Delete' 'secrets' @('ALERTS_TO') | Out-Null
  Ok 'removed the old ALERTS_TO setting'
}
Ok "each person's alerts go to the email they signed up with"

Write-Host ''
Write-Host 'Done. To try it, sign out in the app, tap "Forgot password?" and enter any email of yours' -ForegroundColor Green
Write-Host 'other than the one Resend knows: the code should arrive within a minute.' -ForegroundColor Green
Write-Host 'You can revoke the Supabase token now (Supabase account page, Access tokens); it is not needed again.'
