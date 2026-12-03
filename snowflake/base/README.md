# base

The base harness: what every deployment gets, whatever the use case (step 3, docs/architecture.md).

| Part | Snowflake object | Folder |
|---|---|---|
| Lead (main agent) | CoWork profile: a Cortex Agent with an `agent_router` tool | `profiles/` |
| Developer, Reviewer | Cortex Agents (subagents) | `agents/` |
| Promote tool and run-table procedures | Stored procedures used as custom tools | `tools/` |
| Base skills (clarify and brief, plan, review, record, design skills for the Lead) | SKILL.md files on a stage or in Git | `skills/` |
| Base evaluation cases | Test questions and expected behaviour | `evals/` |

The Lead also analyses and designs with the person. The Developer is a worker slot: a use-case pack can specialise it or add workers, such as an Analyst for heavy or domain analysis. Lead, Reviewer and the promote tool stay the same.
