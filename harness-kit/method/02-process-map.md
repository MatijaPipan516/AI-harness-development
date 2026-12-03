# Step 2: Process map

**Decides:** the stages of the work, where a person must approve, what "done" means at each stage, and what every run records.
**Output:** a filled-in process map (`templates/process-map.md`).
**Lives in:** `docs/process-map.md` in the harness repository.

No agents yet: this step draws the work itself. Which agent does which stage is step 3.

## The generic process

Start from this skeleton and only change it with a reason.

| # | Stage | Who | What happens |
|---|---|---|---|
| 0 | Trigger | Person, schedule or event | A request arrives and gets a Run ID |
| 1 | Clarify | Main agent, with the person | Questions one at a time until the brief checklist is complete: goal, inputs, boundaries, done-when, path |
| 2 | Brief and plan | Main agent | Tasks, agent and skill per task, dependencies, waves, done-when and budget per task |
| G1 | Approve plan | Requester or named approver | Discuss, change and approve the plan |
| 3 | Execute | Subagents | Tasks run in waves; parallel tasks never share objects, data or names; on the change path only in a sandbox |
| 4 | Verify | Checks and an independent reviewer | Pass or findings; the review bundle is built |
| G2 | Approve result | Named approver | Change path only: approve promotion to the target |
| 5 | Deliver or promote | Main agent or a subagent | Deliver the answer, or promote the approved change and check it |
| 6 | Record | Harness | Save the run record; problems become improvement candidates |
| G3 | Promote harness change | Harness owner | Outside the run, in batches: tested changes to instructions, skills or tools |

## Two paths

Every run takes one path, picked at stage 1:

- **Answer path:** the run only produces information. G1 is shown and the agent continues unless stopped (the use case can make it mandatory); no G2.
- **Change path:** the run changes something (data, objects, another system, a message sent outside). G1 and G2 are mandatory; work runs only in a sandbox until G2.

A run that turns out to need a change switches to the change path and goes back to G1.

## What every run records

Four records, linked by Run ID. The Run ID is given at stage 0 and kept to the end, across sessions.

| Record | One row per | Change path | Answer path |
|---|---|---|---|
| Run register | run | Yes | Yes, filled from the platform's own traces where possible |
| Plan | task in a plan version | Yes, versioned | Only for a multi-task plan |
| Run log | task attempt | Yes | Only if subagents were used |
| Gate decisions | G1 or G2 decision | Yes, every decision with reason | G1 only, if it was a real decision |

Check first what the platform already records; store only the link (thread and trace ids) and write the rest yourself.

## Rules that apply at every stage

- One Run ID per run; every plan row, log row and gate decision carries it.
- The person can cancel at any time; agents stop at the next safe point.
- On the change path nothing reaches the target before G2.
- A materially changed plan goes back to G1.
- Stop and hand over with what was done, what is missing and a suggestion.
- No agent approves its own work.
- The approver sees the review bundle and the run log, not the agents' full working history.

## What the use case fills in

Accepted request types and what is out of scope; which requests take the change path; whether G1 is mandatory on the answer path; named approvers for G1 and G2; budgets per task; where results are delivered.

## Checks before you settle it

- Every stage has a "done when" and an escalation.
- Every gate has a named decider, and no agent decides a gate.
- The change path cannot reach the target without G2.
- The records answer: who asked, what was planned, who approved, what ran, what came out.

## Snowflake CoWork notes

- Cortex Agent monitoring already records threads, traces (one per turn), tool calls, tokens and feedback in `SNOWFLAKE.LOCAL.AI_OBSERVABILITY_EVENTS`; read it with `GET_AI_OBSERVABILITY_EVENTS`. Reading needs MONITOR on the agent; full text needs an account-level privilege.
- The four records become harness tables: `RUNS`, `PLAN_TASKS`, `RUN_LOG`, `GATE_DECISIONS` (designed in step 9).
