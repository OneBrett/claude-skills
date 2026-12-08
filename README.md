# claude-skills

Brett's thin layer on top of [pstack](https://github.com/cursor/plugins/tree/main/pstack).
pstack does the building; this repo adds only what pstack leaves out: ideation, PRD review, and Linear tickets.

## Install

```sh
./install.sh
```

It installs pstack and links `CLAUDE.md` into `~/.claude/`, `skills/` into `~/.claude/skills/`, and `rules/` into `~/.claude/rules/`.

## Flow

1. `/idea-brett <problem>`: talk, research code and read-only prod data, get a brief. Brett writes the PRD. The skill reviews it.
2. `/split-brett <prd-path>`: Brett approves a ticket list; the skill creates one Linear ticket per PR.
3. `/pstack:poteto-mode <ticket-id>`: Feature playbook. UI changes stop for Brett's test; other changes go to a merge-ready PR.
4. Brett merges.

## Contents

- `CLAUDE.md`: global Claude Code instructions (STE prose, explanation level, comments, commits).
- `skills/idea-brett`, `skills/split-brett`: the two skills pstack does not have.
- `skills/status-check-brett`: a short status report on the current branch and PR.
- `rules/brett-workflow.md`: overrides for poteto-mode (never merge, UI gate, when to ask).
- `rules/pstack-models.md`: pstack model roles for Claude Code. Rerun `/pstack:setup-pstack` to change.
- `references/pstack-poteto-research.md`: research on pstack and Poteto's workflow.

## Not set up yet

- A read-only prod role and `READONLY_DATABASE_URL` for `idea-brett`.
- A project `verify` skill: run `/pstack:create-verification-skill` in each app repo.
