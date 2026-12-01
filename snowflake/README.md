# snowflake

Everything in this folder is deployed to Snowflake, by Claude or by CoCo, from this repository only. Nothing outside this folder is deployed.

| Folder | What it holds | Step |
|---|---|---|
| `setup/` | Database, schemas, roles and grants for the harness | 6, 11 |
| `profiles/` | The CoWork profile: the main agent and its subagents list | 3 |
| `agents/` | One folder per agent with its specification (`spec.yaml`) | 4 |
| `skills/` | One folder per skill with its `SKILL.md`, uploaded to a stage | 5 |
| `tools/` | Semantic views, functions, procedures and MCP servers the agents use | 6 |
| `evals/` | Test questions and expected answers | 10 |
| `deploy/` | Deploy order and scripts | 11 |

Working pattern: Claude prepares the SQL here, Matija runs it, Claude verifies through the read connection.
