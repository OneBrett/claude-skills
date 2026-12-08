---
name: status-check-brett
description: Brief status check — current decisions, PR status, and code review status (Brett's status flow)
argument-hint: "[optional PR number or branch]"
---

Give Brett a brief status check on the current work. Use what you already know from this session first. Then confirm facts with quick, read-only commands. Do NOT edit files, commit, push, or start new work.

**Target:** $ARGUMENTS (if empty, use the current branch and its open PR).

## 1. Gather facts (read-only)

- `git branch --show-current` and `git status --short` for the branch and uncommitted work.
- `gh pr view $ARGUMENTS --json number,title,state,isDraft,mergeable,reviewDecision,statusCheckRollup,url` for the PR. If no PR exists, say "No PR".
- Check this session for a completed code review (`/code-review`, `/self-review`, `ce-code-review`, or a posted review comment). Use `gh pr view --comments` only if the session does not say.

## 2. Report

Use exactly this format. Keep it short.

```
## Decisions
**Architecture**
- <decision>: <1–3 sentences: what and why>
**Design**
- <decision>: <1–3 sentences>
**Code**
- <decision>: <1–3 sentences>

## Status
- Branch: <name> — <clean | N uncommitted files>
- PR: <#num, a few words: draft / open / merged / none>
- CI: <a few words: green / N failing / pending>

## Code review
- <a few words: done, N findings, N fixed | not done>
```

Rules:
- List only decisions made or confirmed in this session or this branch. Do not invent decisions. If a category has none, write "None yet".
- Give each decision a maximum of three sentences. Give status and review a few words each.
- Flag an open question or a blocker on one line at the end, only if one exists.
