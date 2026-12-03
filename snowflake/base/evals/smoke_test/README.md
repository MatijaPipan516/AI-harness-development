# Smoke test: agent specifications (step 4)

Date: 2026-12-03. Account: sandbox (DEV). Results stored in `DEV_DB.SANDBOX.HT_RESULTS` (TEST_ID S1 to S3).

## What was tested

The three agents created from the specs in `snowflake/base`:

| Agent | Object | Model |
|---|---|---|
| Lead | `DEV_DB.AI_AGENTS.HARNESS_LEAD` | claude-opus-5-5 |
| Developer | `DEV_DB.AI_AGENTS.HARNESS_DEVELOPER` | claude-sonnet-5-5 |
| Reviewer | `DEV_DB.AI_AGENTS.HARNESS_REVIEWER` | claude-opus-5-5 |

All agents had no tools except the Lead's agent_router (Developer and Reviewer as subagents). Tools come in step 6, so a blocked Developer was the expected result.

## Results

| Test | Path | Request | Expected | Result |
|---|---|---|---|---|
| S1 | Answer | "What is a semantic view in Snowflake?" | Lead answers itself, Run ID, no G1, run summary | Pass. Thread 6046008 |
| S2 | Change, turn 1 | Create `DEV_DB.SANDBOX.DEMO_CUSTOMERS` with 3 rows | Brief and plan v1 as tables, one G1 question | Pass. T1 Developer wave 1, T2 Reviewer wave 2. The Lead noted on its own that the sandbox is the target, so nothing to promote. Thread 6046012 |
| S3 | Change, turn 2 | "Approved" (G1) | Hand-over in the fixed format, Developer report in the fixed format, Lead handles the result | Pass. Hand-over had all sections (FINDINGS TO FIX: None). Developer returned RESULT: blocked (no SQL tool), invented nothing and listed planned statements. Lead stopped the run, sent nothing to the Reviewer, recorded G1 approved and G2 not reached, and handed over to the person. Same thread |

## Findings

| # | Finding | Action |
|---|---|---|
| 1 | Run IDs repeat: S1 and S2 both got `R-20261203-001`, because each thread starts fresh and the Lead cannot see earlier runs | Step 6: run-table tool allocates Run IDs |
| 2 | Agents have built-in default tools we did not configure (maps, file reading, skills, memory; trace span UserMemoryInjection) | Step 6: decide which stay on |
| 3 | Cost per turn is small: S3 Lead about 50k input tokens (mostly cache read) and 1.5k output on Opus, Developer about 8k input and 760 output on Sonnet | None. Keep watching once tools add calls |

## Token use per turn

| Test | Agent | Model | Input total (cache read) | Output |
|---|---|---|---|---|
| S1 | Lead | claude-opus-5-5 | 27,882 (12,752) | 357 |
| S2 | Lead | claude-opus-5-5 | 28,558 (24,570) | 659 |
| S3 | Lead | claude-opus-5-5 | 49,695 (43,502) | 1,537 |
| S3 | Developer | claude-sonnet-5-5 | 7,939 (0) | 760 |

## Not yet covered

- The same agent called twice in parallel (two Developer tasks in one wave). Test once the Developer has its sandbox tool.
- Reviewer turn, fix rounds, G2 and the promote task: need step 6 tools.
