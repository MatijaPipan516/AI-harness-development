# AI harness development

Building a complete AI agent harness in Snowflake CoWork, step by step, and turning what we learn into a reusable harness skill or plugin.

- Method and terms: [AI Agent Methodology](https://claude.ai/artifact/6X9FZy1Mi47Pa14UbZquKM) (section 13: the twelve harness steps; section 14: glossary)
- Working page for this test: [CoWork Harness Test](https://claude.ai/artifact/VQ4EHbZfXHhCnN97RJ62RQ)

## Charter (step 1)

Agreed and settled on 1 December 2026.

| Item | Content |
|---|---|
| Purpose | Build a complete harness in Snowflake CoWork (main agent, subagents, skills, tools, loops, stop conditions and human gates) by following the methodology step by step, and produce a reusable recipe: what the harness is made of and where each part is defined. |
| Why a test | To prove the methodology on a real platform and feed what we learn back into it. |
| Owner | Matija |
| Readers | Consultants and engineers who set up agent harnesses on project implementations. |
| Use case | Chosen at the end, once the method is defined. Until then the steps are defined generically. |
| Runtime | Snowflake CoWork: Cortex Agents, with a CoWork profile as the main agent that routes to subagents. |
| Build and deploy | This repository holds every harness file and is the only source for deployment. Deployment stays open by design: through Claude (if the customer permits it) or through CoCo in Snowflake (the repository is then connected to Snowflake first). |
| Environment | A separate Snowflake sandbox account. No customer data. |
| Access | Set up with the RBAC button skill before step 2: DCM-managed roles and warehouses, and Claude's read-only connection. Harness grants are added through the RBAC change routine (step 6). |
| Working pattern | Claude prepares files and SQL; Matija reviews, runs the SQL and commits; Claude checks the result through the read connection and helps debug. A read and write connection for Claude is planned for later. |
| Risk level | Low: sandbox only, no production systems, no customer data. |
| In scope | All twelve harness steps for CoWork; the files that define each part; tests in the sandbox. |
| Out of scope | Production deployment; customer data; choosing the business use case before the method is defined. |
| Done when | All twelve steps are settled, the harness is deployed in the sandbox and passes its checks, and the lessons are added to the methodology. |

## Repository layout

| Folder | What it holds | Deployed to Snowflake? |
|---|---|---|
| `docs/` | The design of this harness: process map, architecture, loops, gates, state, operations | No |
| `snowflake/` | Everything that is deployed to Snowflake: `setup/` and `deploy/`, the base harness in `base/` (same in every deployment) and use-case packs in `use-cases/<name>/` | Yes |
| `harness-kit/` | The reusable part: one guide per harness step, blank templates, and the skill or plugin we package at the end | No |

Each folder has a README that says what belongs in it.

## The twelve steps and where their files go

| Step | Output | Files |
|---|---|---|
| 1. Charter | Charter | `README.md` (this file) |
| 2. Process map | Process diagram and stage table | `docs/process-map.md` |
| 3. Architecture | Agent register and diagram | `docs/architecture.md`, `snowflake/base/profiles/` |
| 4. Agent specifications | One specification per agent | `snowflake/base/profiles/lead.yaml`, `snowflake/base/agents/<agent>.yaml` |
| 5. Skills | One SKILL.md per skill | `snowflake/base/skills/<skill>/SKILL.md` |
| 6. Tools and access | Tool register, access roles | `snowflake/base/tools/`, `snowflake/setup/` |
| 7. Loops and stop conditions | Loop table per agent | `docs/loops-and-stops.md` |
| 8. Gates and triggers | Gate and trigger table | `docs/gates-and-triggers.md` |
| 9. State, memory and evidence | Log, memory and review bundle formats | `docs/state-and-evidence.md` |
| 10. Checks and evaluations | Test cases, evaluation set | `snowflake/base/evals/` |
| 11. Deploy and version | Deploy order and scripts | `snowflake/deploy/` |
| 12. Operate and improve | Review routine, promotion rules | `docs/operations.md` |

Use-case files go into `snowflake/use-cases/<name>/` with the same subfolders as `base/`.

When a step is finished here, its generic version goes into `harness-kit/`: a guide in `method/` and a blank template in `templates/`.

## Rules for this repository

- Every file is plain text and reviewed before it is committed. Claude writes; Matija reviews the diff and commits.
- Nothing secret goes into the repository: no keys, passwords, tokens or account credentials (see `.gitignore`).
- No customer data.
- No em dashes in any file; use a colon, a semicolon or a plain dash.
