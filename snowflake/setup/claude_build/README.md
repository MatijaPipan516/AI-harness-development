# Claude build connection (snowflake-build)

A second Snowflake connection for Claude next to the read connection from the RBAC button, so Claude can also run scripts. Same pattern as the read connection: a service user with a key pair, a Snowflake CLI profile and an entry for the snowflake-labs-mcp server in Claude Desktop.

What Claude can do with it is decided by the CLAUDE_BUILD role. Grants are added only when needed, after review. Working pattern: Claude prepares a script, Matija reviews it, then either of us runs it.

Temporary setup: made outside DCM. Later it becomes a "build" level in the RBAC button (claude_level: read | build | none), and the drift check will show these grants as extra until then.

## Steps (Matija, on Windows)

| # | What | File | Runs as |
|---|---|---|---|
| 1 | Create the key pair for CLAUDE_BUILD_SRV (private key stays on your PC, readable only by you) | `1_make_key.ps1` | You, in PowerShell |
| 2 | Tell Claude; Claude writes `2_create_user_role.filled.sql` with the public key in it (not committed). Run that file in Snowsight | `2_create_user_role.sql` (template) | ACCOUNTADMIN (SECURITYADMIN and USERADMIN parts are marked) |
| 3 | Add the CLI profile `claude_build` and test it | `3_add_connection.ps1` | You, in PowerShell |
| 4 | Add the `snowflake-build` entry to Claude Desktop, then quit Claude Desktop from the tray and start it again | `4_add_mcp_entry.ps1` | You, in PowerShell |

Run each .ps1 from PowerShell with `powershell -ExecutionPolicy Bypass -File <script>` if script execution is blocked. Each script writes a `*_result.txt` next to itself, so Claude can read what happened. None of them prints or copies the private key.

Undo: `snow connection remove claude_build`; restore the Claude Desktop config from its `.bak-` file; `DROP USER CLAUDE_BUILD_SRV; DROP ROLE CLAUDE_BUILD;` in Snowflake; delete the key files.
