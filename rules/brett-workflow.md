# Brett's overrides for pstack poteto-mode

These rules apply when you run pstack `poteto-mode` or one of its playbooks. They override the playbook where they conflict.

- **Ticket input.** When the input names a Linear ticket, read it and its comments with the Linear MCP first. Follow its PRD link and **Check** line when it has them; otherwise take the goal and the acceptance check from the ticket text.
- **Never merge.** Do not run `gh pr merge`, arm `--auto`, or run the landing steps of the Shipping playbook. Stop at merge-ready. Brett merges.
- **UI gate.** After Feature step 5, if the diff changes a view, component, Stimulus controller, CSS, or route, do not open a PR. Commit locally, seed the data the feature needs, start the app, and report the URL, logins, and test steps. Open the PR only when Brett says to ship it.
- **Non-UI path.** Run Opening a PR, then Babysit in `drive` mode until merge-ready.
- **Ask Brett** about a check that fails after three different fixes, a merge conflict, or a product decision that no run can settle.
- **Cursor-only steps.** Use `/simplify` for `/deslop`. Use the project's `verify` skill, or the Playwright MCP, for `control-ui`.
- **Never stage** `docs/plans/**`, `local-seed/**`, or `.env*`.
- **Effort cap.** Pass `effort: "medium"` or lower on every `Agent` call. Do not raise a role above medium, even for hard work.
