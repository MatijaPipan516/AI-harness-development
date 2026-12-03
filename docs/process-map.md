# Process map (step 2)

Status: draft for review, revision 5 (2 December 2026). Generic: the skeleton every CoWork harness follows, whatever the use case. Parts marked **[use case]** are filled in when the use case is chosen.

## The idea in one paragraph

A request comes in. The main agent asks questions until it understands the request, then writes a brief and a plan: which tasks, which agent and skill for each, what depends on what, and the budget. A person reviews the plan, talks it through and approves it (gate G1). The subagents carry out the tasks, in parallel where the plan allows, and every step goes into the run log. The results are checked independently. An answer is delivered directly. A change is built and tested in a sandbox and promoted to the target only after a person approves the result (gate G2); then it is checked. Every run is recorded; problems become improvement candidates that the harness owner reviews in batches (gate G3). At any point the person can cancel, and the work goes to a person when it is out of scope, information is missing or a budget is spent.

## Two paths

**Path:** the route a run takes through the process. The main agent picks it at stage 1 (Clarify), when the brief is complete, and the path decides which gates apply. If a run on the answer path turns out to need a change, it switches to the change path and goes back to G1.

| Path | What it is | Example | G1: approve plan | G2: approve result |
|---|---|---|---|---|
| Answer path | The run only produces information: an answer, an analysis or a draft. Nothing in Snowflake or any other system changes | "Which roles can read the SALES schema?" | The plan is shown; the agent continues unless the person stops it. **[use case]** can make it mandatory | None |
| Change path | The run changes something: data, Snowflake objects, another system, or a message sent outside. Changes are built and tested in a sandbox first and promoted to the target only after G2 | "Grant ANALYST read on the SALES schema" | Mandatory | Mandatory |

## Diagram

```mermaid
flowchart LR
  S0[0 Trigger] --> S1[1 Clarify]
  S1 -->|more questions| S1
  S1 --> S2[2 Brief and plan]
  S2 --> G1{{G1 Approve plan}}
  G1 -->|changes requested| S2
  G1 -->|new information needed| S1
  G1 -->|approved| S3[3 Execute in waves]
  S3 --> S4[4 Verify]
  S4 -->|checks fail, within budget| S3
  S3 -->|plan no longer works| G1
  S4 -->|answer path| S5[5 Deliver or promote]
  S4 -->|change path| G2{{G2 Approve result}}
  G2 -->|approved| S5
  G2 -->|rejected or sent back| S2
  S5 --> S6[6 Record]
  S6 -.->|improvement candidates| G3{{G3 Promote harness change}}
```

## Stages and gates

| # | Stage | Who | What happens | Output | Done when | Gate or escalation |
|---|---|---|---|---|---|---|
| 0 | Trigger | Person, schedule or event | A request arrives: a question in CoWork, a scheduled run or an event | Request with requester, time and input | The request is recorded | None |
| 1 | Clarify | Main agent, with the person | Reads the request and asks questions, one at a time, until the brief checklist is complete: goal, inputs, boundaries, done-when, path | Answers to the checklist | The checklist is complete, or the person says enough | Out of scope or still unclear: hand to a person |
| 2 | Brief and plan | Main agent | Writes the brief and the plan (task table below): tasks, agent and skill per task, dependencies, waves, done-when and budget per task | Brief and plan | Every task has an agent, a skill, its dependencies, a done-when and a budget; tasks in the same wave share no objects, data or names | None |
| G1 | Approve plan | Requester or named approver | The person reviews the brief and plan, discusses them, asks for changes and approves | Approved plan, with name and time | The plan is approved | Changes: back to 2; new information needed: back to 1 |
| 3 | Execute | Subagents | Tasks run in waves: every task whose dependencies are done runs, in parallel with the others in its wave. Each subagent works through its task loop and collects evidence. On the change path, changes are built, run and tested only in a sandbox (a dev schema or a clone), never in the target | Task results, evidence, run log | Every task's checks pass, or a budget is spent | Budget spent: hand to a person with what was tried. Plan no longer works: back to G1 |
| 4 | Verify | Checks and a reviewer agent | Automated checks run; an independent, read-only reviewer checks the results, evidence and run log; the review bundle is built | Review bundle | All checks pass and there are no blocking findings | Fails within budget: back to 3; repeated failure: hand to a person |
| G2 | Approve result | Named approver | Change path only: the approver reads the review bundle and approves promotion to the target, rejects or sends back | Decision, with name and time | A decision is recorded | Rejected or sent back: back to 2 with the reason |
| 5 | Deliver or promote | Main agent or a subagent | Answer path: deliver the answer. Change path: promote the approved change to the target with the promote tool, which checks the G2 approval, then check it took effect | Delivered answer, or promoted change with a post-check | The requester has the result; a change is confirmed by its post-check | Post-check fails: stop, report, hand to a person |
| 6 | Record | Harness | Saves the run record: request, brief, plan, run log, evidence, decisions, result, feedback. Problems become improvement candidates | Run record | The record is complete | Feeds the improvement loop |

## The three gates

| Gate | When | Who decides | Rule |
|---|---|---|---|
| G1: Approve plan | After the brief and plan are presented | Requester or named approver | Mandatory on the change path. On the answer path the plan is shown and the agent continues unless stopped, unless the use case makes it mandatory |
| G2: Approve result | After verification, before anything reaches the target | Named approver | Mandatory on the change path |
| G3: Promote harness change | In the improvement loop, outside the run, reviewed in batches (for example weekly) | Harness owner | A change to the harness (instructions, skills, tools) is promoted only after it is tested against the evaluation set. Not every run produces one |

## Run register (all stages)

One row per run. The Run ID is given at stage 0 (for example `R-20261202-001`) and stays the same for the whole run, even when the run spans several sessions: for example a change run approved at G2 the next day, or by another person in their own session. Sessions and threads are attached to the run, not the other way round. The plan and the run log are the detail under each run, linked by Run ID.

| Run ID | Trigger | Requester | Path | Threads | Started | Finished | Plan version | G1 by, at | G2 by, at | Status | Result, feedback |
|---|---|---|---|---|---|---|---|---|---|---|---|
| R-20261202-001 | person | ... | change | thread ids | ... | ... | 2 | ... | ... | done | ... |

Status values: running, waiting for G1, waiting for G2, done, cancelled, handed over.

How much is recorded depends on the path; the first tests will tell us whether this is right.

| Record | Change path | Answer path |
|---|---|---|
| Run register row | Yes | Yes, mostly filled from Snowflake's own traces (below) |
| Plan | Yes, versioned | Only if the agent made a plan with several tasks |
| Run log | Yes, every task | Only if subagents were used |
| Review bundle | Yes | No |

### What Snowflake already records

Cortex Agent monitoring (Snowflake Intelligence, CoWork agents and the Agent API) writes to `SNOWFLAKE.LOCAL.AI_OBSERVABILITY_EVENTS`, read with `SNOWFLAKE.LOCAL.GET_AI_OBSERVABILITY_EVENTS`.

- **Thread** (`thread_id`): one conversation.
- **Turn:** one user message and the agent's full answer (one `agent:run` request).
- **Trace** (`trace_id`): one per turn, made of **spans** for planning, tool calls, SQL execution and response generation.
- Also kept: conversation history, inputs and outputs of each span, the user, the agent version, token use, latency and user feedback.

So for the answer path the harness only needs to store the Run ID with the thread and trace ids; the rest can be read from Snowflake.

Access: MONITOR (or OWNERSHIP) on the agent plus the `SNOWFLAKE.CORTEX_USER` database role. Full text, not only metadata, needs the account privilege `READ UNREDACTED AI OBSERVABILITY EVENTS TABLE`, granted by an account administrator.

Not yet known: how long traces are kept, whether subagent calls in CoWork appear in the parent trace, and whether CoWork shows a link to a thread.

Source: Snowflake docs, "Monitor Cortex Agent requests" (https://docs.snowflake.com/en/user-guide/snowflake-cortex/cortex-agents-monitor).

## Plan format (output of stage 2)

A task is identified by Run ID and Task (`R-20261202-001 / T3`). When the plan changes at G1 it gets a new version; the run log records which version the tasks ran against.

| Run ID | Plan version | Task | What | Agent | Skill | Depends on | Wave | Done when | Budget |
|---|---|---|---|---|---|---|---|---|---|
| R-20261202-001 | 2 | T1 | ... | ... | ... | none | 1 | ... | ... |
| R-20261202-001 | 2 | T2 | ... | ... | ... | none | 1 | ... | ... |
| R-20261202-001 | 2 | T3 | ... | ... | ... | T1, T2 | 2 | ... | ... |

Tasks in the same wave run in parallel; a wave starts when the tasks it depends on are done.

**Rule: parallel tasks must not interfere.** Tasks in the same wave must not create, change or delete the same objects (tables, views, procedures, functions, stages), the same data, or objects with the same name. The What column names the objects each task creates or changes, and the hand-over limits the subagent to those objects. If two tasks would share any, they go in different waves or one depends on the other. The person checks this at G1.

## Run log format (filled during stages 3 and 4)

| Run ID | Plan version | Task | Agent | Started | Finished | Attempts | Tool calls | Checks | Result | Evidence | Trace id |
|---|---|---|---|---|---|---|---|---|---|---|---|

The run log is part of the review bundle the approver sees at G2. Each row links to the plan by Run ID, plan version and Task, and to Snowflake's trace by trace id. Where CoWork does not record this itself, the harness writes it (step 9).

## Gate decisions format (G1 and G2)

One row per decision, so the full approval trail is kept: every G1 round on every plan version, and every G2 decision, including rejections and send-backs with the reason. The run register shows only the latest decision.

| Run ID | Gate | Plan version | Decision | By | At | Thread | Reason |
|---|---|---|---|---|---|---|---|
| R-20261202-001 | G1 | 1 | changes requested | ... | ... | ... | ... |
| R-20261202-001 | G1 | 2 | approved | ... | ... | ... | ... |
| R-20261202-001 | G2 | 2 | approved | ... | ... | ... | ... |

Decision values: approved, changes requested, rejected, sent back, cancelled.

## Where this lives in Snowflake

Four harness tables, linked by Run ID; columns and database are designed in step 9.

| Table | One row per | Key | Format above |
|---|---|---|---|
| `RUNS` | run | `RUN_ID` | Run register |
| `PLAN_TASKS` | task in a plan version | `RUN_ID`, `PLAN_VERSION`, `TASK_ID` | Plan format |
| `RUN_LOG` | task attempt | `RUN_ID`, `TASK_ID`, `ATTEMPT` | Run log format |
| `GATE_DECISIONS` | gate decision | `RUN_ID`, `GATE`, decision time | Gate decisions format |

```mermaid
erDiagram
  RUNS ||--o{ PLAN_TASKS : "plans"
  PLAN_TASKS ||--o{ RUN_LOG : "attempts"
  RUNS ||--o{ GATE_DECISIONS : "approvals"
```

Snowflake's own `SNOWFLAKE.LOCAL.AI_OBSERVABILITY_EVENTS` is read, never copied, and joined on thread id and trace id. Review bundles are files on a stage, linked from `RUNS`. Improvement candidates for G3 get their own table in step 12.

## Rules that apply at every stage

- **One Run ID per run.** It is given at stage 0 and kept to the end, across sessions; every plan, log row and gate decision carries it.
- **Cancel at any time.** The person can cancel at a gate or during a run; agents stop at the next safe point and record where they were.
- **Sandbox before G2, promote after.** On the change path work runs only in the sandbox and nothing reaches the target before G2, so a cancelled or rejected run leaves the target untouched. Promotion goes only through the promote tool, which checks the G2 approval and that the script is the approved one.
- **Re-approve a changed plan.** If the plan has to change materially during execution, the run goes back to G1.
- **Stop and hand over** when the request is out of scope, information is missing, a budget is spent or a check fails repeatedly. The hand-over says what was done, what is missing and what the agent suggests.
- **No self-approval.** An agent never approves its own work; the reviewer is independent of the agents that did the work.
- **Evidence travels with the work.** The approver sees the review bundle and run log, not the agents' full working history.

## To fill in when the use case is chosen [use case]

- Request types the harness accepts, and what is out of scope
- Which requests take the change path
- Whether G1 is mandatory on the answer path too
- The named approvers for G1 and G2
- Budgets per task (time, tokens, attempts)
- Where the result is delivered (CoWork answer, table, file, other system)

## Open questions

The questions about CoWork (parallel subagents, how much it records, approvals) moved to step 3; see the sandbox tests in `docs/architecture.md`.
