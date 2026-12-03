# Architecture (step 3)

Status: revision 2 (3 December 2026), for review. Describes the **base harness**: the agents every deployment gets, whatever the use case. A use-case pack specialises the worker slots and adds its own tools and data (`snowflake/use-cases/`).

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

## How the agents are wired

1. **Each subagent is a standalone agent.** Developer and Reviewer, and any use-case worker such as an Analyst, are each created beforehand with `CREATE AGENT ... FROM SPECIFICATION`, with their own instructions, tools, skills and budget. Each can be opened and tested on its own before it is wired to the Lead. Files: `snowflake/base/agents/<agent>.yaml`.
2. **The Lead lists them in its specification.** The Lead has an `agent_router` tool; under `tool_resources` it lists the subagents, each with its full name and a description. The router reads the descriptions to choose; an agent that is not on the list cannot be reached. File: `snowflake/base/profiles/lead.yaml`.
3. **The Lead's instructions say when and how to use them.** For example: on the change path, give each task to the Developer, then send its report to the Reviewer, and loop until pass or three rounds. This is the process from `docs/process-map.md`, written as instructions.

The list makes the subagents reachable; the instructions say how to use them. The person using the Lead needs USAGE on every subagent, or the router skips it or the call fails. Until the sandbox test shows whether a subagent sees the conversation, the Lead passes the brief and the task explicitly in every hand-over.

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

## To test in the sandbox before the agent specifications

- Can the Lead call more than one subagent in one turn, and in parallel? If not, plan tasks run one per turn and waves become a sequence.
- Can a procedure call another agent (`DATA_AGENT_RUN`) from inside an agent's tool? If yes, the loop and the waves can be driven by code instead of routing.
- Does a subagent see the conversation, or only the question? This decides how the brief and the findings are passed on.
- How is a G2 approval recorded by the person, so the agent never records its own gate: a reply in the chat, a procedure the person calls, or a button?
- The exact way to register a stored procedure as a custom tool in the agent specification.
