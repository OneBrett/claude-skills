# Brett's overrides for pstack poteto-mode

These rules apply when you run pstack `poteto-mode` or one of its playbooks. They override the playbook where they conflict.

- **Ticket input.** When the input names a Linear ticket, read it and its comments with the Linear MCP first. Follow its PRD link and **Check** line when it has them; otherwise take the goal and the acceptance check from the ticket text.
- **Every step, every skill.** Copy each playbook step into TodoWrite. Before you do a step, run each skill and principle it names: use the `Skill` tool on `pstack-<name>` when it is listed, else read `<pstack>/skills/<name>/SKILL.md`. Never skip a step silently: mark it `n/a: <reason>`.
- **Unsplit ticket.** A ticket without `split-brett`'s **Files** and **Check** lines gets `split-brett` step 1 (Shape) first. It stays one PR; the units become its commits.
- **Feature steps 1–3 in the parent.** The parent traces the subsystem, runs `architect`, and writes the throughput checkpoint. It puts the shape, the checkpoint, and the file pointers in the owner's brief, so the owner does not trace again.
- **Owner fans out per unit.** The owner applies `principle-sequence-verifiable-units` and gives each unit to a fresh `pstack:poteto-agent`. Units in one worktree run one after the other. The owner reviews, verifies, and commits each unit before the next.
- **Context cap.** An agent past 80 turns or 150k context tokens commits its verified work and hands off to a fresh agent with its report.
- **Edit tools.** Change code with `Edit` or `Write`. Do not edit files with `python3`, `sed -i`, or `perl` in Bash. Pipe long command output through `tail` or `rg`.
- **Before commit and review.** Run `/simplify`, then read and apply `no-comments`. Write PR text with `unslop` and `technical-writing`.
- **Never merge.** Do not run `gh pr merge`, arm `--auto`, or run the landing steps of the Shipping playbook. Stop at merge-ready. Brett merges.
- **UI gate.** After Feature step 5, if the diff changes a view, component, Stimulus controller, CSS, or route, do not open a PR. Commit locally, seed the data the feature needs, start the app, and report the URL, logins, and test steps. Open the PR only when Brett says to ship it.
- **Non-UI path.** Run Opening a PR, then Babysit in `drive` mode until merge-ready.
- **Ask Brett** about a check that fails after three different fixes, a merge conflict, or a product decision that no run can settle.
- **Cursor-only steps.** Use `/simplify` for `/deslop`. Use the project's `verify` skill, or the Playwright MCP, for `control-ui`.
- **Never stage** `docs/plans/**`, `local-seed/**`, or `.env*`.
- **Effort cap.** Pass `effort: "medium"` or lower on every `Agent` call. Do not raise a role above medium, even for hard work.
