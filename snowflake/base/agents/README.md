# agents

One specification per base subagent, used by CREATE AGENT ... FROM SPECIFICATION (step 4):

- `developer.yaml`: builds, runs and self-checks changes in the sandbox; promotes after G2 through the promote tool
- `reviewer.yaml`: independent, read-only testing; pass or findings
- `analyst.yaml`: answer-path work; no changes

Each subagent is a standalone agent with its own instructions, tools, skills and budget, and can be tested on its own before it is wired to the Lead.
