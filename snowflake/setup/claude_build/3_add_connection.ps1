# Step 3: Snowflake CLI profile 'claude_build' for the service user. Changes your PC: adds a profile to your
# Snowflake CLI configuration (an existing profile with the same name is kept) and tests it.
# Undo: snow connection remove claude_build
$out = Join-Path $PSScriptRoot '3_add_connection_result.txt'
$env:PYTHONUTF8 = '1'
$folder = "$env:USERPROFILE\.snowflake\keys"   # same folder as in 1_make_key.ps1
$snow = "$env:USERPROFILE\.local\bin\snow.exe"
if (-not (Test-Path $snow)) { $c = Get-Command snow -ErrorAction SilentlyContinue; $snow = $(if ($c) { $c.Source } else { 'snow' }) }
$log = @("snow: $snow")
$existing = (& $snow connection list --format json 2>$null | ConvertFrom-Json).connection_name
if ($existing -contains 'claude_build') { $log += 'claude_build: exists, kept' }
else {
  & $snow connection add --connection-name claude_build --account ZRHATMN-IN516HT_CLAUDE --user CLAUDE_BUILD_SRV --role CLAUDE_BUILD --warehouse DEV_ENGINEER_WH --database DEV_DB --schema SANDBOX --authenticator SNOWFLAKE_JWT --private-key-file "$folder\claude_build.p8" --no-interactive 2>&1 | Out-Null
  $log += 'claude_build: added'
}
# Keep the session alive so the connector's sign-in does not expire when idle (as for claude_read)
foreach ($pair in @(@("$env:USERPROFILE\.snowflake\connections.toml", '[claude_build]'), @("$env:USERPROFILE\.snowflake\config.toml", '[connections.claude_build]'))) {
  $f = $pair[0]; $hdr = $pair[1]
  if (-not (Test-Path $f)) { continue }
  $txt = Get-Content $f -Raw
  if ($txt -notmatch ('(?m)^' + [regex]::Escape($hdr) + '\s*$')) { continue }
  if ($txt -match ('(?s)' + [regex]::Escape($hdr) + '[^\[]*client_session_keep_alive')) { $log += "keep-alive already set ($f)"; break }
  $new = ([regex]('(?m)^' + [regex]::Escape($hdr) + '\s*$')).Replace($txt, $hdr + "`r`nclient_session_keep_alive = true", 1)
  [IO.File]::WriteAllText($f, $new); $log += "keep-alive set ($f)"; break
}
$t = & $snow connection test -c claude_build --format json 2>&1 | Out-String
$log += ('claude_build test: ' + $(if ($t -cmatch '"Status"\s*:\s*"OK"') { 'OK' } else { "FAILED`n$t" }))
$log; [IO.File]::WriteAllLines($out, [string[]]$log)
