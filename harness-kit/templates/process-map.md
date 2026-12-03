# Process map: <harness name>

Status: draft | settled on <date>. Based on the generic process in `harness-kit/method/02-process-map.md`; changes from it are listed at the end.

## Paths

| Path | What it is | Example | G1 | G2 |
|---|---|---|---|---|
| Answer path | Only produces information | <example request> | Shown, continues unless stopped / mandatory | None |
| Change path | Changes something | <example request> | Mandatory | Mandatory |

## Stages

| # | Stage | Who | What happens | Done when | Gate or escalation |
|---|---|---|---|---|---|
| 0 | Trigger | <person, schedule, event> | <...> | <...> | <...> |
| 1 | Clarify | <...> | <...> | <...> | <...> |
| 2 | Brief and plan | <...> | <...> | <...> | <...> |
| G1 | Approve plan | <named approver> | <...> | <...> | <...> |
| 3 | Execute | <...> | <...> | <...> | <...> |
| 4 | Verify | <...> | <...> | <...> | <...> |
| G2 | Approve result | <named approver> | <...> | <...> | <...> |
| 5 | Deliver or promote | <...> | <...> | <...> | <...> |
| 6 | Record | <...> | <...> | <...> | <...> |
| G3 | Promote harness change | <harness owner> | <...> | <...> | <...> |

## Records

| Record | Where it lives | Written by | Answer path | Change path |
|---|---|---|---|---|
| Run register | <table> | <...> | <...> | <...> |
| Plan | <table> | <...> | <...> | <...> |
| Run log | <table> | <...> | <...> | <...> |
| Gate decisions | <table> | <...> | <...> | <...> |
| Platform traces | <where the platform keeps them> | Platform | <...> | <...> |

## Use-case values

- Accepted request types: <...>
- Out of scope: <...>
- Requests that take the change path: <...>
- G1 on the answer path: <shown / mandatory>
- Approvers: G1 <...>, G2 <...>
- Budgets per task: <time, tokens, attempts>
- Where results are delivered: <...>

## Changes from the generic process

- <change, and why>
