# Step 1: key pair for the service user CLAUDE_BUILD_SRV. Changes your PC: creates two key files.
# - Never overwrites an existing key.
# - Private key: no passphrase (the connector runs unattended), readable only by your Windows user.
# - Writes claude_build_public.txt next to this script: the PUBLIC key only, which Claude puts into the SQL.
# Set $folder to the same keys folder the RBAC button used for the read user, if you know it.
$folder = "$env:USERPROFILE\.snowflake\keys"
$out = Join-Path $PSScriptRoot '1_make_key_result.txt'
$ssl = (Get-Command openssl -ErrorAction SilentlyContinue).Source
if (-not $ssl) { $ssl = 'C:\Program Files\Git\usr\bin\openssl.exe' }
$log = @("openssl: $ssl", "Keys folder: $folder")
New-Item -ItemType Directory -Force -Path $folder | Out-Null
$p8 = Join-Path $folder 'claude_build.p8'; $pb = Join-Path $folder 'claude_build.pub'
if (Test-Path $p8) { $log += 'claude_build.p8 exists: kept (not overwritten)' }
else {
  & $ssl genpkey -algorithm RSA -pkeyopt rsa_keygen_bits:2048 -out $p8 2>&1 | Out-Null
  & icacls $p8 /inheritance:r /grant:r "$($env:USERNAME):R" | Out-Null
  $log += "claude_build.p8 created, readable only by $env:USERNAME"
}
if (-not (Test-Path $pb)) { & $ssl pkey -in $p8 -pubout -out $pb 2>&1 | Out-Null; $log += 'claude_build.pub created' }
$line = (Get-Content $pb | Where-Object { $_ -notmatch 'PUBLIC KEY' }) -join ''
[IO.File]::WriteAllText((Join-Path $PSScriptRoot 'claude_build_public.txt'), "$line`n")
$log += 'claude_build_public.txt written (public key only)'
$log; [IO.File]::WriteAllLines($out, [string[]]$log)
