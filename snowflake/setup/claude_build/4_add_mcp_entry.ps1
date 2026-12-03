# Step 4: adds (or updates) the snowflake-build entry in the Claude Desktop config. Changes your PC:
# makes a backup first and keeps every other setting, including snowflake-read. Undo: restore the .bak file.
$result = Join-Path $PSScriptRoot '4_add_mcp_entry_result.txt'
Set-Content $result '' -Encoding ASCII
function Log($m) { $m; Add-Content $result $m }
$cfg = (Resolve-Path "$env:LOCALAPPDATA\Claude-Data\claude_*\claude_desktop_config.json" -ErrorAction SilentlyContinue | Select-Object -First 1).Path
if (-not $cfg) { $cfg = (Resolve-Path "$env:APPDATA\Claude\claude_desktop_config.json" -ErrorAction SilentlyContinue).Path }
if (-not $cfg) { Log 'Claude Desktop config not found. Nothing changed.'; exit 1 }
Log "Config file: $cfg"
$backup = "$cfg.bak-" + (Get-Date -Format 'yyyyMMdd-HHmmss'); Copy-Item $cfg $backup; Log "Backup:      $backup"
try { $j = Get-Content $cfg -Raw | ConvertFrom-Json } catch { Log 'Existing config is not valid JSON; nothing changed.'; exit 1 }
$uvx = "$env:USERPROFILE\.local\bin\uvx.exe"
$entry = [pscustomobject]@{ command = $uvx; args = @('--python', '3.12', 'snowflake-labs-mcp', '--service-config-file', (Join-Path $PSScriptRoot 'tools_build.yaml'), '--connection-name', 'claude_build'); env = [pscustomobject]@{ PYTHONUTF8 = '1' } }
if (-not $j.PSObject.Properties['mcpServers']) { $j | Add-Member -NotePropertyName 'mcpServers' -NotePropertyValue ([pscustomobject]@{}) }
if ($j.mcpServers.PSObject.Properties['snowflake-build']) { $j.mcpServers.'snowflake-build' = $entry; Log 'Updated the snowflake-build entry.' }
else { $j.mcpServers | Add-Member -NotePropertyName 'snowflake-build' -NotePropertyValue $entry; Log 'Added the snowflake-build entry.' }
[System.IO.File]::WriteAllText($cfg, ($j | ConvertTo-Json -Depth 50), (New-Object System.Text.UTF8Encoding $false))
try { $null = Get-Content $cfg -Raw | ConvertFrom-Json; Log 'Saved and valid.' } catch { Copy-Item $backup $cfg -Force; Log 'Written file was not valid JSON; the backup was restored.' }
Log "Next: quit Claude Desktop from the tray icon, start it again, then tell Claude."
