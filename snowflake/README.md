# snowflake

Everything in this folder is deployed to Snowflake, by Claude or by CoCo, from this repository only. Nothing outside this folder is deployed.

The harness has two layers:

- **Base harness** (`base/`): the same in every deployment. The Lead (CoWork profile, which also analyses and designs), the Developer and Reviewer subagents, the promote tool, the run tables and the gate rules.
- **Use-case packs** (`use-cases/<name>/`): added per project. Specialised workers (for example an Analyst), domain skills, tools and data, the `[use case]` values and the evaluation cases.

| Folder | What it holds | Step |
|---|---|---|
| `setup/` | Database, schemas, roles and grants for the harness (shared by base and use cases) | 6, 11 |
| `base/profiles/` | The Lead: the CoWork profile with its router tool and subagents list | 3, 4 |
| `base/agents/` | One specification per base subagent | 4 |
| `base/skills/` | Base skills, one folder per skill with its `SKILL.md` | 5 |
| `base/tools/` | Base tools: the promote tool, run-table procedures, read-only checks | 6 |
| `base/evals/` | Evaluation cases for the base harness | 10 |
| `use-cases/<name>/` | One use-case pack, with the same subfolders as `base/` | 3 to 10 |
| `deploy/` | Deploy order and scripts: base first, then the use-case pack | 11 |

Working pattern: Claude prepares the SQL here, Matija runs it, Claude verifies through the read connection.
