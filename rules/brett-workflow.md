# Brett's overrides for pstack poteto-mode

These rules apply when you run pstack `poteto-mode` or one of its playbooks. They override the playbook where they conflict.

- **Ticket input.** When the input names a Linear ticket, read it and its comments with the Linear MCP first. Follow its PRD link and **Check** line when it has them; otherwise take the goal and the acceptance check from the ticket text.
- **Every step, needed skills only.** Copy each playbook step into TodoWrite. Run a named skill only when its trigger applies to this ticket. Mark a skipped step `n/a: <reason>`.
- **Principles.** Read a principle leaf only when it changes a decision. Do not read leaves only to cite them.
- **Small ticket.** A ticket of one unit in three files or fewer skips `architect` and the checkpoint. The parent does the work itself, with no subagent.
- **Unsplit ticket.** A ticket without `split-brett`'s **Files** and **Check** lines gets `split-brett` step 1 (Shape) first. It stays one PR; the units become its commits.
- **Feature steps 1–3 in the parent.** The parent traces the subsystem, runs `architect`, and writes the throughput checkpoint.
- **No owner layer.** The parent gives each unit to a fresh `pstack:poteto-agent`, one after the other. The brief holds the shape, the checkpoint, and file pointers. The parent reviews, verifies, and commits each unit.
- **No arena by default.** Feature step 4 delegates to one agent. Use `arena` only when Brett asks. Use `interrogate` only when Brett asks or the diff touches a `REVIEW.md` High-risk path.
- **Context cap.** An agent past 60 turns or 120k context tokens commits its verified work and hands off to a fresh agent with its report.
- **Edit tools.** Change code with `Edit` or `Write`. Do not edit files with `python3`, `sed -i`, or `perl` in Bash. Pipe long command output through `tail` or `rg`.
- **Before review, once per PR.** Run `/simplify`, then `no-comments`, on the full diff, not per unit. Write PR text with `unslop` and `technical-writing`.
- **Never merge.** Do not run `gh pr merge`, arm `--auto`, or run the landing steps of the Shipping playbook. Stop at merge-ready. Brett merges.
- **UI gate.** After Feature step 5, if the diff changes a view, component, Stimulus controller, CSS, or route, do not open a PR. Commit locally, seed the data the feature needs, start the app, and report the URL, logins, and test steps. Open the PR only when Brett says to ship it.
- **Non-UI path.** Run Opening a PR, then Babysit in `drive` mode until merge-ready. Wait on CI with `Monitor` or `gh pr checks --watch`, not with repeated polls.
- **Ask Brett** about a check that fails after three different fixes, a merge conflict, or a product decision that no run can settle.
- **Cursor-only steps.** Use `/simplify` for `/deslop`. Use the project's `verify` skill, or the Playwright MCP, for `control-ui`.
- **Never stage** `docs/plans/**`, `local-seed/**`, or `.env*`.
- **Models.** Use the role lines in `pstack-models.md`. Implementation agents use `sonnet`, or `haiku` for light mechanical edits. Use `haiku` for search-only work.
- **Effort cap.** Pass `effort: "medium"` or lower on every `Agent` call. Use `low` for mechanical edits and search.
