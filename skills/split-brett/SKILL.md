---
name: split-brett
description: Split an accepted PRD into Linear tickets, one per verifiable PR, using pstack architect and the throughput checkpoint; Brett approves the list before any ticket is created (Brett's split flow)
argument-hint: "<prd-path>"
---

# PRD → Linear tickets

pstack creates no tickets: Poteto treats the PR as the record. Brett plans ahead, so this skill adds only the ticket step. In Claude Code, read `<pstack>/docs/harness/claude-code.md` once, then run pstack skills by reading `<pstack>/skills/<name>/SKILL.md`.

**Input:** $ARGUMENTS (the PRD path; the brief sits next to it).

## 1. Shape

1. Read the PRD and its brief. Trace the affected subsystem.
2. Run pstack `architect` for the shape.
3. Write the throughput checkpoint from the pstack Feature playbook: blocking first steps, independent workstreams, shared mutable state, smallest safe decomposition.

## 2. Draft the tickets

Apply pstack `principle-sequence-verifiable-units`. One ticket is one PR that ends in a check. Order the tickets so each one lands on a verified base.

Each ticket has:

- **Title:** `type(scope): subject`, the same as its future PR.
- **Why:** one line, with a link to the PRD.
- **The one change** and the result a user or a test can see.
- **Files** it may touch. Two tickets that write the same file must not run in parallel.
- **Depends on:** the ticket ids that must merge first.
- **Check:** how the agent proves it works on the real surface.
- **UI:** yes or no. A yes ticket stops for Brett's manual test.

If the PRD fits in one or two files with an obvious approach, make one ticket.

## 3. Approval

Ask Brett once with `AskUserQuestion`: show the ticket list and the dependency order, and ask for the Linear team and project. Change the list until he approves it.

## 4. Create

1. With the Linear MCP, create one parent issue for the PRD, then one child issue per ticket.
2. Set the blocking relations from **Depends on**.
3. Do not invent labels, owners, priority, or estimates.
4. Report the ticket ids in landing order. Tell Brett to start each one with `/pstack:poteto-mode <ticket-id>`.
