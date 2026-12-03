# use-cases

One folder per use case: `<name>/`, with the same subfolders as `../base/` (`agents/`, `skills/`, `tools/`, `evals/`) plus a `README.md` that fills in the `[use case]` values from docs/process-map.md:

- accepted request types and what is out of scope
- which requests take the change path
- whether G1 is mandatory on the answer path too
- the named approvers for G1 and G2
- budgets per task
- where results are delivered

A pack never changes the base harness; it adds to it. The use case for this test is chosen at the end.
