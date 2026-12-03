# Sandbox tests before the agent specifications (step 4)

Small tests that answer the open questions from `docs/architecture.md` before we write the real agent specifications. Everything runs in `DEV_DB.SANDBOX` with the build connection (role `CLAUDE_BUILD`), uses dummy agents prefixed `HT_`, and touches no real data.

## What each test answers

| Test | Question | How | What to look for |
|---|---|---|---|
| E | Can a stored procedure be registered as a custom tool? | `HT_DEV` has one tool, `echo`, backed by `HT_ECHO_TOOL` (owner's rights) | A row in `HT_TOOL_LOG`; `RUN_ROLE` shows whose rights the procedure ran with |
| A | Does the Lead route one task to one subagent? | `HT_LEAD` (router) is asked to send a text to the developer | One `agent_router` tool call with `subagent_name` = `HT_DEV` |
| B | Can the Lead call several subagents in one turn, and in parallel? | `HT_LEAD` is asked to send ALPHA to the developer and BETA to the reviewer | Two `agent_router` calls in one response, or only one; their order and timestamps in the trace |
| C | Does a subagent see the conversation, or only what it is handed? | Two turns in one thread; turn 1 holds a code word, turn 2 asks the developer for it | `HT_DEV EARLIER MESSAGES:` lists turn 1, or says NONE |
| D1 | Can a procedure call an agent? | `HT_ASK_DEVELOPER` calls `HT_DEV` through `DATA_AGENT_RUN` | The developer's reply, or an error |
| D2 | Can an agent's tool call another agent? | `HT_LEAD_CODE` reaches `HT_DEV` only through that procedure | The developer's reply inside the tool result |
| Traces | Do subagent calls appear under the Lead's trace? | Monitoring events for `HT_LEAD` and `HT_DEV` | Subagent spans in the Lead's trace, or separate traces |

Not covered here, because it needs the CoWork chat: how a person records a G2 approval, and whether a direct conversation with a subagent is logged. These are tested by hand in CoWork once the real agents exist.

## Files

| File | What it does |
|---|---|
| `01_setup.sql` | Creates the test objects: two tables, three procedures, four agents |
| `02_run_tests.sql` | Runs the tests (stores each raw response in `HT_RESULTS`) and reads the results |
| `03_cleanup.sql` | Drops the test objects; `HT_RESULTS` is kept until the findings are written into `docs/architecture.md` |

## How to run

Review the files first. Then either of us runs them with the build connection, in order. Claude runs them statement by statement through `snowflake-build`; you can run them in Snowsight as `CLAUDE_BUILD` or with `snow sql -c claude_build -f <file>`.

Cost: a handful of agent runs on `auto` model selection, each capped per request at 120 seconds and 16,000 tokens (Leads) or 60 seconds and 8,000 tokens (subagents), plus an extra-small warehouse for the tool calls.

## If something fails

- `CREATE AGENT` refused: check `CREATE AGENT` on `DEV_DB.SANDBOX` for `CLAUDE_BUILD`.
- A tool call fails with a privilege error: the role needs `USAGE` on the procedure (the owner has it) and on the warehouse.
- Error 399518: the key under `tool_resources` does not match the router tool's name.
- `DATA_AGENT_RUN` inside a procedure refused: that answers test D; note the error text.

## Results (3 December 2026)

| Test | Result |
|---|---|
| E | **Yes.** A stored procedure works as a custom tool (`type: generic` with `tool_resources: type: procedure`). It ran as the caller's user (`CLAUDE_BUILD_SRV`); `CURRENT_ROLE()` returns NULL inside an owner's-rights procedure, so tools should log `CURRENT_USER()` |
| A | **Yes.** The router sent the task to `HT_DEV`. The router passes only a `query` text it extracts from the request, not the request itself |
| B | **Yes, several per turn.** The Lead issued both router calls (developer and reviewer) in one step, before either result came back, so they very likely ran in parallel (4 s and 23 s). The router call lists `planned_followup_tools_and_agents` |
| C | **The subagent sees only what it is handed.** In a two-turn thread, the developer did not know the code word from turn 1. Each subagent call runs in its own new thread (`subagent_thread_id`), separate from the Lead's thread |
| D1 | **Yes.** A procedure can call an agent through `DATA_AGENT_RUN` and gets the full response |
| D2 | **Yes.** An agent's tool (that procedure) can call another agent, so code-driven orchestration is possible |
| Traces | The Lead's trace has one span per routed call (`AgentRouterTool_<subagent>`); the subagent's own work is a separate trace under the subagent. The router's tool result carries `request_id`, `subagent_thread_id`, duration and token counts, which link them |

Also found:
- **Model:** Claude models are not available to agents with the cross-region setting `AZURE_EU` (error 399504). Available: `openai-gpt-5.4`, `openai-gpt-5.1`, `openai-gpt-5`, `mistral-large2`, Llama 3.1. `auto` picked `openai-gpt-5.4`.
- **Message ids:** the next turn in a thread takes `parent_message_id` = `metadata:assistant_message_id` of the previous response.
- **Hidden context:** Snowflake adds its own system reminders (skills index, formatting rules) to every request; an instruction to repeat "everything you received" leaks them. Agent instructions should never ask for that.
- **Cost:** about 10,000 to 26,000 input tokens per run (half or more from cache) and under 1,000 output tokens; the whole test set stayed well under 1 USD.

### Rerun with Claude (same day)

After `CORTEX_ENABLED_CROSS_REGION` was widened to `AWS_EU,AZURE_EU`, Claude models became available to agents (`claude-sonnet-4-6` and `claude-sonnet-5-5` tested). The model can be set only in the agent specification; a `models` field in the request is ignored. Tests E, A, B and C were rerun with `claude-sonnet-5-5`:

| Test | GPT-5.4 | Claude Sonnet 5.5 |
|---|---|---|
| E (procedure as tool) | Works; the agent quoted Snowflake's hidden reminders as "the user's message" | Works; quoted exactly the user's message |
| A (routing) | Routed correctly; subagent took 31 s | Routed correctly; subagent took 3 s |
| B (two subagents in one turn) | Both calls in one step; 4 s and 23 s | Both calls in one step; 1 s and 3 s |
| C (what a subagent sees) | Only the handed query (UNKNOWN) | Only the handed query (UNKNOWN) |
| Input tokens per run | about 10,000 to 26,000 | about 20,000 to 39,000, mostly from cache |

Same architecture answers with both models; Claude followed the instructions more exactly and was faster. Results with GPT are kept in `HT_RESULTS` with the suffix `_GPT`.
