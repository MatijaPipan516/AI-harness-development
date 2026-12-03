# Step 3: Architecture

**Decides:** which agents exist, which one is the main agent, who routes work to whom, and which part does the risky actions.
**Output:** an agent register and a diagram (`templates/architecture.md`).
**Lives in:** `docs/architecture.md`; the agents themselves are defined in step 4.

## The default architecture

Start from this base harness. It covers the generic process from step 2.

| Agent | Job | Used on | Can change things? |
|---|---|---|---|
| Lead (main agent) | Clarify; check the data and advise; design with the person; brief and plan; present the gates; route tasks; run the developer and reviewer loop; record the run | Every run; does the answer-path work itself | No; read-only tools, only writes the run records |
| Developer (worker slot) | Build, run and self-check in a sandbox; fix findings; promote after G2 through the promote tool | Change path | Sandbox only |
| Reviewer | Independent, read-only testing: pass or findings; builds the review bundle | Change path; answer path if the use case requires | No |
| Analyst (optional, use-case worker) | Heavy or parallel analysis tasks, or one per data domain | Both paths, when the plan hands it a task | No |
| Promote tool | Code, not an agent: checks the G2 approval and the approved script, then promotes and post-checks | Change path, after G2 | Yes, only after G2 |

Principles behind it:

- **One main agent that also analyses.** It owns the process and the conversation with the person, and does the analysis and design work itself, so data checks during clarification need no extra hop. Design skills load only when needed.
- **Split analysis out only when it grows.** Add an Analyst (or one per data domain) when the main agent carries too many data tools, or when a domain needs its own owner.
- **Maker and checker are different agents.** The Reviewer never builds; the Developer never approves.
- **The risky action is code.** Whatever writes to the target checks the gate itself, so an agent cannot skip G2 even by mistake.
- **Worker slots are for the use case.** A use case specialises the Developer or adds workers such as Analysts; Lead, Reviewer and the promote tool stay the same.
- **Design first, then build.** Designing something new (for example a data model) is an answer-path run with the main agent; building it is a separate change-path run with the agreed design as input.

## The developer and reviewer loop

Lead gives a task to the Developer; the Developer builds, runs and self-checks in the sandbox and reports; the Lead passes the report to the Reviewer; the Reviewer returns pass or findings; on findings the Lead sends them back to the Developer. It ends on pass, or hands over to a person after a maximum number of rounds (proposed: 3), when the budget is spent, when the same finding comes back twice, or when only a person can decide.

## Questions to answer for the platform

1. What is the main agent on this platform, and how does it reach subagents?
2. How deep can routing go? Can subagents call each other?
3. Can one turn call several subagents, in sequence or in parallel?
4. Does a subagent see the conversation, or only what it is handed?
5. Whose rights does a subagent run with: the caller's, or its own?
6. Can a tool (a procedure) call an agent?
7. How can a person record an approval so the agent never records its own gate?

Answer them from the documentation, and test what the documentation does not say before writing the agent specifications. Use dummy agents that reply with short markers (never "repeat everything you received": platforms add hidden context that then leaks), and a code word in an earlier turn to test what a subagent sees. Example tests: `snowflake/base/evals/sandbox_tests/`.

## Choosing models

Pick per agent, by the kind of work: judging roles (main agent, reviewer) benefit most from the strongest model; the maker (developer) iterates most and does well on a fast, strong coding model. A different model for maker and checker makes the check more independent. Check which models the platform actually offers in the region before deciding, and measure the choice with the evaluation set (step 10).

## Checks before you settle it

- Every stage from step 2 has exactly one owning agent.
- No agent both makes and approves the same work.
- Only code writes to the target, and it checks the gate.
- Every hop between agents can be logged.

## Snowflake CoWork notes

- Snowflake's design guidance starts with a flat profile (tools on the profile itself) and moves to domain subagents when the profile grows past a few dozen semantic views or a domain needs its own owner; cost grows with the number of tools one agent carries.
- The Lead is a CoWork profile: a Cortex Agent with an `agent_router` tool. Subagents are standalone Cortex Agents created beforehand and listed under `tool_resources` with a full name and a description; the router uses the descriptions to choose.
- Routing is one level deep: subagents cannot call each other, so the developer and reviewer loop runs through the Lead.
- Agents run with the caller's role, and the caller needs USAGE on every subagent. Separation therefore comes from narrow tools (owner's-rights procedures), not from agent roles.
- Each subagent needs its own instructions; the profile cannot pass its rules on.
- Harness promotion stays inside DEV; TEST and PROD go through the normal Git and deploy route.
- Tested (sandbox, December 2026): procedures work as tools; the router can call several subagents in one turn; a subagent sees only the query the Lead writes, in a new thread of its own; procedures and agent tools can call agents (`DATA_AGENT_RUN`); each routed call shows in the Lead's trace with the subagent's request and thread ids.
- Models: set per agent in the specification. Claude models need `CORTEX_ENABLED_CROSS_REGION` to include an AWS region set (for example `AWS_EU`); with `AZURE_EU` only, OpenAI models are the strongest available.
