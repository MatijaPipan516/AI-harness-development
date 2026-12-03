# Step 1: Charter

**Decides:** what job the harness does, for whom, on what data, at what risk, and when it is done.
**Output:** a filled-in charter (`templates/charter.md`).
**Lives in:** the README of the harness repository.

## Why this step comes first

Every later step depends on it. The risk level decides how strict the gates are (step 2), the runtime decides what the architecture can use (step 3), and the environment and access decide what agents may touch (step 6). A harness without a charter tends to grow tools and agents nobody asked for.

## Questions to ask

Ask them one at a time, and offer a suggested answer where the material already gives one.

1. **Purpose:** what job should the harness do, in one or two sentences?
2. **Readers and users:** who uses it, and who reads its output?
3. **Owner:** who decides about the harness and approves changes to it?
4. **Use case:** is it known now, or chosen later? If later, the steps are defined generically first.
5. **Runtime:** where do the agents run (for example Snowflake CoWork, Claude, another platform)?
6. **Build and deploy:** where do the harness files live, and who or what deploys them?
7. **Environment:** which environment (sandbox, DEV, TEST, PROD)? Any customer data?
8. **Access:** which roles and connections do people and agents get? Who sets them up?
9. **Working pattern:** who writes files, who reviews, who runs changes?
10. **Risk level:** what is the worst thing a mistake could do?
11. **Scope:** what is in, and what is explicitly out?
12. **Done when:** how will we know the harness is finished?

## Checks before you settle it

- Every row is filled in, or marked "chosen later" with a reason.
- The risk level matches the environment and access: a low-risk sandbox charter must not grant production access.
- "Done when" can be checked by someone other than the author.
- Nothing secret is written in it: no keys, passwords or account credentials.

## Snowflake CoWork notes

- Runtime: Cortex Agents, with a CoWork profile as the main agent that routes to subagents.
- Access: set up roles and Claude's connection before step 2 (for example with the RBAC button skill); harness grants are added later through the normal change routine.
- Build and deploy can stay open: the same repository deploys through Claude, if the customer permits it, or through CoCo once the repository is connected to Snowflake.
