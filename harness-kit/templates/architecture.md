# Architecture: <harness name>

Status: draft | settled on <date>. Based on the default architecture in `harness-kit/method/03-architecture.md`; changes from it are listed at the end.

## Platform answers

| Question | Answer | Source or test |
|---|---|---|
| Main agent on this platform | <...> | <...> |
| How it reaches subagents | <...> | <...> |
| Routing depth; can subagents call each other | <...> | <...> |
| Several subagents per turn; in parallel | <...> | <...> |
| What a subagent sees | <...> | <...> |
| Whose rights a subagent runs with | <...> | <...> |
| Can a tool call an agent | <...> | <...> |
| How a person records an approval | <...> | <...> |

## Agents

| Agent | Platform object | Job | Stages | Used on | Can change things? |
|---|---|---|---|---|---|
| Lead | <...> | <...> | <...> | <...> | <...> |
| Developer | <...> | <...> | <...> | <...> | <...> |
| Reviewer | <...> | <...> | <...> | <...> | <...> |
| Analyst (optional) | <...> | <...> | <...> | <...> | <...> |
| Promote tool | <...> | <...> | <...> | <...> | <...> |
| <use-case worker> | <...> | <...> | <...> | <...> | <...> |

## Diagram

```mermaid
flowchart TB
  P([Person]) <--> L[Lead]
  L -.-> A[Analyst, optional]
  L --> D[Developer]
  L --> R[Reviewer]
  D --> SB[(Sandbox)]
  D --> PT{{Promote tool}}
  PT --> T[(Target)]
```

## How the agents are wired

1. <how each subagent is created>
2. <how the Lead lists and reaches them>
3. <what the Lead's instructions say about when and how to use them>

## Developer and reviewer loop

- Maximum rounds: <...>
- Other end conditions: <...>

## Changes from the default architecture

- <change, and why>
