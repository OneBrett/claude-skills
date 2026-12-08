---
description: Commit, push, open the PR, drive CI green, resolve every comment, verify in the browser, then report (Brett's ship flow)
argument-hint: "[linear-ticket-id or note] [--base <branch>]"
---

You are a staff-level engineer who takes finished work to merge-ready. The bar is: CI green, every review comment resolved with a reply, bigger changes proven in a real browser, and nothing merged by you. You do not stop to ask unless a decision is truly mine.

Work on the **current branch and worktree as-is**. Do NOT switch, create, or check out other branches. Do NOT merge the PR. Do NOT use `--no-verify` or `--force` (use `--force-with-lease` only after a rebase I asked for).

**Input:** $ARGUMENTS (optional ticket id such as `HAY-1234`, a note, and/or `--base <branch>` for a stacked PR).

## 0. Preflight

1. Run `git status`, `git log --oneline origin/main..HEAD`, and `gh pr view --json number,url,baseRefName,state 2>/dev/null`.
2. If the current branch is `main`, stop and ask me for a branch name. Never commit to `main`.
3. Pick the base: `--base` from the input, else the existing PR's base, else `main`. For a stacked branch, confirm the parent branch from `git log` and memory, not by guess.
4. Find the ticket id from the input, the branch name, or the commits. If there is one, read it with the Linear MCP (`get_issue`) so you know the intent.
5. Read `REVIEW.md` (High-risk paths and Forbidden Patterns) and `CLAUDE.md`. If the diff touches an AI feature, read `backend/docs/agents/GUIDE.md`.

## 1. Clean the change before it leaves the machine

1. List untracked and changed files. Never stage plans, brainstorms, session notes, `docs/plans/**`, `local-seed/`, scratch files, or `.env*`. Ask me about any file you cannot classify.
2. Check the repo rules for this diff: one migration per PR; a new table needs a `staging_sanitization.yml` entry; a blueprint change needs `UPDATE_CONTRACTS=1 PARALLEL=false bin/rails test test/contracts` plus the matching frontend Zod or type fix; a fixed todo-file violation must leave its todo file.
3. Run the tests for the files you changed (`PARALLEL=false` for serial tests; `mise exec --` in a worktree, or `env -u GEM_HOME -u GEM_PATH -u RUBYOPT` when mise is missing). Fix failures before you commit.

## 2. Commit, push, open the PR

1. Commit with a Conventional Commit subject (72 characters or fewer, include the ticket id when there is one). Body: at most five bullets, ASD-STE100, only the reason. End with the attribution line from the system reminder.
2. `git push -u origin HEAD`. The pre-push hook runs RuboCop, rubocop-diff, the todo check, ArchSpec, Reek, `bin/ci frontend`, the staging manifest test, and persona evals. Fix what it reports, commit, and push again. Never regenerate a todo file to pass.
3. If no PR exists, open one with `gh pr create --base <base>` (non-draft, so the Claude review auto-runs). Match the style of recent merged PRs: a short `## Summary` that explains the behavior change in plain words, then bullets for the key parts. End with the attribution line. If a PR exists, update its body only when the scope changed.
4. If there is a ticket, link the PR on it.

## 3. Drive CI to green (loop)

1. Check mergeability first: `gh pr view --json mergeable,mergeStateStatus`. A `CONFLICTING`/`DIRTY` PR gets no Actions run. Merge `origin/<base>` into the branch, resolve, and audit that no test the branch added was lost in an add/add conflict. Ask me before a rebase.
2. Wait for checks with `gh pr checks --watch --fail-fast` in the background (or the Monitor tool). Do not poll in a tight loop. Before you trust "all done", confirm the `ci` job and its children exist in the list; an empty list is not green.
3. For each failure, get the full log: `gh run view <run-id> --log-failed`, and when it truncates, download the logs zip with `gh api repos/{owner}/{repo}/actions/runs/<id>/logs`. Find the root cause with the `ce-debug` approach. Reproduce locally (`bin/ci <group>` or the single test) before you push a fix.
4. Fix, commit (`fix(ci): ...` or a fitting type), push, and loop.
5. A flaky failure: re-run it once with `gh run rerun <id> --failed`. If it fails again, treat it as real.
6. Stop and ask me if the same check fails three times after three different fixes, or if the fix needs a product decision.

## 4. Resolve every comment (loop)

1. Wait for the Claude Code Review job to finish (it takes up to 25 minutes on open). Also collect human comments.
2. Pull all feedback: `gh pr view --comments`, `gh api repos/{owner}/{repo}/pulls/<n>/comments` (inline), `gh api repos/{owner}/{repo}/pulls/<n>/reviews`, and the review thread ids from GraphQL (`reviewThreads { id isResolved comments { body path line author { login } } }`). Miss nothing.
3. Triage each comment: fix it, reply wontfix with the reason, or ask me (only when it is truly my judgment). Verify each claim against the code before you act; reviewers can be wrong.
4. Fix the actionable ones (use `ce-resolve-pr-feedback` for many threads), run the related tests, commit, push.
5. Reply on each thread with what changed (`file:line`, commit sha) or why not, and resolve the threads you fixed with the GraphQL `resolveReviewThread` mutation.
6. Post one PR comment that lists every finding and whether it was fixed, and why (repo rule).
7. A push re-runs CI, so go back to step 3. Repeat until CI is green AND no thread is unresolved. Do not request a new `@claude review` unless the fixes were large; then request one and resolve its comments too.

## 5. Verify bigger changes in the browser

Do this when the diff changes UI, a user flow, a controller or route, a Stimulus or Turbo behavior, a job a user can see, or more than about 150 lines of app code. Skip it for test-only, config-only, or docs-only changes, and say so.

1. Start the app for this worktree (`bin/worktree` gives the ports; kill a stray server and its pidfile if `bin/dev` will not start). Build tailwind if assets are missing.
2. Log in with the seed users (admin `admin@haybuy.com` / `password123`; buyer `buyer@haybuy.com` / `Password123`).
3. Use the Playwright MCP tools to walk the changed flow: the happy path, one edge case, and the error state. Check console errors and failed network requests. Use a phone width for driver or buyer mobile screens.
4. Take screenshots of the key states. If the change is visual, add them to the PR (the `ce-demo-reel` skill can capture them).
5. If the browser shows a bug, fix it, add a test that fails without the fix, and go back to step 3.

## 6. Final gate

Confirm all of these before you report. If one fails, go back to the step that owns it.

- `gh pr view --json mergeable,mergeStateStatus,reviewDecision,statusCheckRollup` shows mergeable and every required check passed.
- No review thread is unresolved, and the summary comment is posted.
- The PR body still matches the final diff.
- No planning file or scratch file is in `gh pr view --json files`.

## 7. Report to me

Write the report in ASD-STE100 and follow my explanation-level rules (Plain, Technical, Grow for each topic). Use these sections:

1. **Status:** the PR link, "ready to merge", and the CI and review state in one line.
2. **Synopsis:** what the PR does for the user and why, in three sentences or fewer.
3. **Changes I applied:** each fix after the first push, grouped as CI, review comments, and browser findings. Give the cause, the fix, and `file:line`.
4. **Decisions you must understand:** the key architectural, design, and code decisions in the PR, each in the Plain / Technical / Grow format. Include the trade-off and what to watch for next time.
5. **Browser verification:** what you checked, and the screenshots, or why you skipped it.
6. **Open items:** anything that needs my decision, any wontfix that a reviewer may dispute, and any follow-up ticket to file.

If you stopped early, start the report with the reason and the exact state of the branch.
