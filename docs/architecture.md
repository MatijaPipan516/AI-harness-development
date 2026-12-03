# Architecture (step 3)

Status: revision 3 (3 December 2026), for review: sandbox test results and models added. Describes the **base harness**: the agents every deployment gets, whatever the use case. A use-case pack specialises the worker slots and adds its own tools and data (`snowflake/use-cases/`).

## In short

One main agent (Lead) that runs the process from `docs/process-map.md` and also analyses and designs with the person, two subagents (Developer and Reviewer), and one tool that does the risky part, promotion, in code. Nothing reaches the target without the G2 approval, which the promote tool checks. A use case adds workers where needed, for example an Analyst for heavy or domain-specific analysis.

## What CoWork gives us

- **The main agent is a profile.** A CoWork profile is itself an agent. It answers with its own tools or hands the question to a subagent through its `agent_router` tool.
- **Routing is one level deep.** Each question goes to one agent in the subagents list, chosen by the agent's description. A subagent has no router of its own, so subagents cannot call each other: every hop goes through the Lead.
- **Agents run with the caller's role.** The caller needs USAGE on the profile and on each subagent; a profile does not grant access to data. Separation between agents therefore comes from their tools, not their roles (step 6).
- **Rules do not pass down.** Each subagent needs its own instructions; the profile cannot pass its rules on.
- **Not in the documentation:** whether one turn can call several subagents (in sequence or in parallel), whether a subagent sees the conversation or only the question, and approvals. These are tested in the sandbox (below).

Sources (Snowflake documentation):

- About profiles in Snowflake CoWork: https://docs.snowflake.com/user-guide/snowflake-cortex/snowflake-cowork/about-cowork-profiles
- Route questions between agents with the agent router: https://docs.snowflake.com/user-guide/snowflake-cortex/cortex-agents-router
- Multi-agent orchestration with a CoWork profile, design guidance: https://docs.snowflake.com/en/developer-guide/cortex-ai-cookbook/multi-agent-orchestration/design-guidance

## Diagram

```mermaid
flowchart TB
  P([Person: request, answers, G1 and G2]) <--> L[Lead: CoWork profile, main agent; analyses and designs]
  L --> RT[(Run tables: RUNS, PLAN_TASKS, RUN_LOG, GATE_DECISIONS)]
  L -.-> A[Analyst, optional use-case worker: heavy or domain analysis, read-only]
  L --> D[Developer: builds, runs and self-checks in the sandbox]
  L --> R[Reviewer: independent, read-only testing]
  D --> SB[(Sandbox: dev schema or clone)]
  R -. reads .-> SB
  D --> PT{{Promote tool: procedure, checks G2}}
  PT --> T[(Target schema on DEV)]
```

Subagents never call each other: every hop goes through the Lead and is logged in `RUN_LOG`. Only the promote tool writes to the target, and only with a G2 approval for the exact approved script.

## Default agents

| Agent | Snowflake object | Job | Stages | Used on | Can change things? |
|---|---|---|---|---|---|
| Lead | CoWork profile (Cortex Agent with `agent_router`) | Clarifies the request; checks the data and advises how to do something; designs with the person (for example a data model, its sources and how each table is loaded); writes the brief and plan; presents G1 and G2; routes tasks; runs the developer and reviewer loop; reviews the final report; records the run | 0, 1, 2, G1, 3 and 4 (answer), G2, 5, 6 | Every run; does the answer-path work itself | No; read-only tools and design skills, and it writes only the run tables, through tools |
| Developer | Subagent (Cortex Agent) | Builds the change, runs and checks it in the sandbox, fixes findings, reports; promotes after G2 through the promote tool | 3, 5 (change) | Change path, always | Sandbox only; the target only through the promote tool |
| Reviewer | Subagent (Cortex Agent) | Tests the Developer's work independently, returns pass or findings, builds the review bundle | 4 | Change path, always; answer path only if the use case requires it | No, read-only |
| Analyst (optional, use-case worker) | Subagent (Cortex Agent) | Heavy or parallel analysis tasks in a plan (for example profiling many sources), or one Analyst per data domain with its own semantic views | 3 | Both paths, when the plan hands it a task | No |
| Promote tool | Stored procedure with owner's rights, a custom tool of the Developer | Checks `GATE_DECISIONS` for a G2 approval of this run and plan version, checks the script matches the approved checksum, runs it in the target schema, runs the post-check, logs to `RUN_LOG` | 5 (change) | Change path, after G2 | Yes, only after G2 and only the approved script |

Which agents a run uses depends on its path. On the answer path the Lead does the work itself: it checks the data, answers, and works through designs with the person. On the change path the Lead, Developer and Reviewer are always used. An Analyst, when a use case adds one, can take read-only tasks on either path.

**Why the Lead analyses.** Clarifying the scope and the brief means checking the data all the time; sending each check to a subagent adds an extra agent run, time and credits, and the subagent may not see the conversation. Snowflake's design guidance recommends a flat profile (tools attached directly) as the starting point, and domain subagents only when a profile grows past a few dozen semantic views or a domain needs its own owner, because cost grows with the number of tools one agent carries. So the Lead gets read-only tools and design skills that load only when needed (for example data modelling and source-to-target mapping), and a use case adds an Analyst when the data grows.

**Design first, then build.** Designing something new, such as a data model, is one run on the answer path: the person and the Lead work through the business scope, tables, sources and loading rules until the design is agreed. Building it is a second run on the change path, with the agreed design as input to the brief.

The Developer is a worker slot: a use case can rename or specialise it (for example an RBAC developer) and add more workers, such as Analysts, with their own skills and tools. Lead, Reviewer and the promote tool stay the same in every deployment. Promotion by the harness stays inside DEV; moving to TEST and PROD goes through the usual Git and DCM plan and deploy route.

## Models

| Agent | Model | Why |
|---|---|---|
| Lead | `claude-opus-5-5` | Judgment-heavy: vague requests, design, planning, running the loop; mistakes here spread downstream |
| Developer | `claude-sonnet-5-5` | Strong at code and SQL, faster and cheaper for the many iterations of the loop |
| Reviewer | `claude-opus-5-5` | Finding what is wrong is a judging task; a different model from the Developer gives a more independent check |

"Strong judges, fast maker." The model is set in each agent's specification; a model given in a request is ignored. Claude models need `CORTEX_ENABLED_CROSS_REGION` to include `AWS_EU` (set to `AWS_EU,AZURE_EU` on 3 December 2026; processing stays in the EU). With `AZURE_EU` only, Claude is not available to agents and the fallback is `openai-gpt-5.4`. Whether Opus is worth it for the Lead and the Reviewer is measured with the evaluation set in step 10; switching is one line in the specification.

## How the agents are wired

1. **Each subagent is a standalone agent.** Developer and Reviewer, and any use-case worker such as an Analyst, are each created beforehand with `CREATE AGENT ... FROM SPECIFICATION`, with their own instructions, tools, skills and budget. Each can be opened and tested on its own before it is wired to the Lead. Files: `snowflake/base/agents/<agent>.yaml`.
2. **The Lead lists them in its specification.** The Lead has an `agent_router` tool; under `tool_resources` it lists the subagents, each with its full name and a description. The router reads the descriptions to choose; an agent that is not on the list cannot be reached. File: `snowflake/base/profiles/lead.yaml`.
3. **The Lead's instructions say when and how to use them.** For example: on the change path, give each task to the Developer, then send its report to the Reviewer, and loop until pass or three rounds. This is the process from `docs/process-map.md`, written as instructions.

The list makes the subagents reachable; the instructions say how to use them. The person using the Lead needs USAGE on every subagent, or the router skips it or the call fails. A subagent sees only what the Lead hands it (tested), so every hand-over carries the brief, the task, the done-when and, in the loop, the Reviewer's findings.

## The developer and reviewer loop

| Step | Who | What |
|---|---|---|
| 1 | Lead | Gives a task from the approved plan to the Developer, with the brief |
| 2 | Developer | Builds in the sandbox, runs it, checks it itself, returns a report with evidence |
| 3 | Lead | Passes the report to the Reviewer |
| 4 | Reviewer | Tests independently and read-only; returns pass or findings |
| 5 | Lead | Findings: back to step 2 with the findings. Pass: next task, or the final report |
| 6 | Lead | Reviews the final report and presents it to the person at G2 |

The loop ends when the Reviewer passes the work. It hands over to a person when a maximum number of rounds is reached (proposed: 3), the budget is spent, the same finding comes back twice, or the Reviewer raises something only a person can decide. Details in step 7.

## Sandbox test results (3 December 2026)

Dummy agents in `DEV_DB.SANDBOX`, called through SQL with a router agent in place of the CoWork profile; run once with `openai-gpt-5.4` and once with `claude-sonnet-5-5`, with the same answers. Scripts and full results: `snowflake/base/evals/sandbox_tests/`.

| Question | Answer | What it means for the design |
|---|---|---|
| Can a stored procedure be a tool? | Yes (`type: generic`, `tool_resources` `type: procedure`). It runs as the caller's user; `CURRENT_ROLE()` is NULL inside an owner's-rights procedure | The promote tool and the run-table tools work as planned; they log `CURRENT_USER()` |
| Does the Lead route to the right subagent? | Yes. The router passes only a query text the Lead writes, not the request | The Lead writes every hand-over in full |
| Several subagents in one turn, in parallel? | Yes: both calls are issued in one step, before either result returns | Plan waves work natively |
| Does a subagent see the conversation? | No. Each subagent call runs in a new thread of its own and sees only the handed text | Hand-overs carry brief, task, done-when and findings |
| Can a procedure, or an agent's tool, call an agent? | Yes, both | Code-driven orchestration is available as a fallback (for example a loop in code); not used by default |
| How do subagent calls appear in the traces? | One span per routed call in the Lead's trace; the subagent's work is a separate trace. The router result carries request id, subagent thread id, duration and tokens | `RUN_LOG` stores the request id and thread id per hop |

Also learned: Snowflake adds its own hidden reminders to every request, so instructions must never ask an agent to repeat everything it received; and the next turn in a thread takes `parent_message_id` = `assistant_message_id` of the previous response.

Still open, because they need the CoWork chat: how a person records a G2 approval, and whether a CoWork profile behaves exactly like the router agent tested here.
