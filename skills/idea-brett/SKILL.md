---
name: idea-brett
description: Talk through a product problem with Brett, research it in the code and read-only prod data, and hand him a research brief; then review the PRD he writes (Brett's idea flow)
argument-hint: "[problem in a few words]"
---

# Idea → brief → Brett's PRD

pstack has no planning or PRD skill on purpose. This skill fills only that gap and uses pstack for the rest. In Claude Code, read `<pstack>/docs/harness/claude-code.md` once, then run pstack skills by reading `<pstack>/skills/<name>/SKILL.md`.

Brett owns the decisions. You collect facts and test his reasoning. Do not propose a solution in the brief.

**Input:** $ARGUMENTS

## 1. Talk

1. Play back the problem in your own words (pstack `in-your-own-words`). Name it in expert terms with `reframe`.
2. Ask Brett at most one round of questions: who has the problem, how often, and what he already believes.

## 2. Research

Run these in parallel subagents. Each returns facts with a source.

- **Code.** Where the behavior lives today, its data model, and recent changes (pstack `how` and `why`).
- **History.** Past PRs, tickets, and reverts on this area (pstack `recall`, Linear MCP).
- **Prod data.** Only through the read-only path below.

WARNING: A prod query can expose customer data or load the live database. Run it only through a read-only replica role.

- Use `$READONLY_DATABASE_URL`. If it is not set, skip prod data and say so in the brief.
- Postgres: run with `PGOPTIONS='-c default_transaction_read_only=on -c statement_timeout=30s'`. Use `SELECT` only.
- Return counts, rates, and distributions. Never copy rows with names, emails, phones, or addresses into the brief.
- Apply pstack `principle-explain-the-number` before you report a number.

## 3. Brief

Write `docs/plans/<yyyy-mm-dd>-<slug>-brief.md` (never staged or committed). At most one page:

- **Problem** as Brett stated it, and the reframed name.
- **Evidence:** each number, the query that made it, and what it does not prove.
- **Code today:** the files and data shape involved, with `file:line`.
- **Constraints and risks** you found.
- **Open questions** that only Brett can answer.

Give Brett the path and a three-line summary. Stop. He writes the PRD.

## 4. Review Brett's PRD

When Brett gives a PRD path (problems, implementation, possible design):

1. Run pstack `principle-attack-the-premise` and `ce-doc-review` on it, against the brief.
2. Report only real gaps: a claim the evidence does not support, a missing success number, scope that does not earn its place, or a design that conflicts with the code.
3. Do not edit the PRD. When Brett accepts it, tell him to run `/split-brett <prd-path>`.
