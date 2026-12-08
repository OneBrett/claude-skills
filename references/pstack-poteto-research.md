# pstack and Poteto workflow research

Collected 2026-12-08. Four subagent reports, kept as they came back, with light formatting only.
Sources that were not preapproved are paraphrased; short quotes only. Talk quotes from third-party mirrors are less certain.

Contents:
1. pstack overview (skills, agents, portability)
2. pstack feature path in depth (playbooks)
3. Poteto's public writing and talks
4. Talk "All Code Is Slop (Except Mine)" and Linear / project management

---

## 1. pstack overview

Sources: https://github.com/cursor/plugins/tree/main/pstack, .../agents, .../skills, .../docs, raw plugin.json, skills/poteto-mode/SKILL.md, docs/harness/claude-code.md.

### What it is
MIT-licensed plugin (v0.15.51, author Lauren Tan / poteto) in the cursor/plugins repo. Agent workflow skills, subagents, and engineering principles to make an agent write less, higher-quality code and to run parallel agents safely. Entry point: `/poteto-mode`; `/setup-pstack` picks models.

Layout: `.cursor-plugin/`, `agents/`, `assets/`, `automations/benny/` (Cursor-only Slack triage pack), `docs/` (guide/, harness/), `skills/`, README.md, plugin.json. No `commands/` and no hooks.

### Agents
- `poteto-agent`: wrapper subagent for delegates inside a playbook; reads poteto-mode first.
- `comment-sicko`: read-only comment reviewer, used by `/no-comments`.

### Skills
Entry and routing:
- `poteto-mode`: matches a task to one of 22 playbooks, opens a todo list, routes to other skills.
- `poteto-help`: explains which skill or playbook fits.
- `figure-it-out`: designs a playbook when none fits.
- `setup-pstack`: models per role, writes a config rule.
- `automate-me`: drafts a personal "-mode" skill from transcripts.

Understanding: `how`, `why`, `recall`, `teach`, `in-your-own-words`, `reframe`, `sharpen`, `ketchup` / `ketchup-video`, `blast-radius`.

Design and fan-out:
- `architect`: settles caller usage and types before cross-function code.
- `arena`: N parallel attempts, then pick and graft the best parts.
- `swarm`: N parallel workers, one aggregated report.
- `interrogate`: different models try to break a diff; keeps only findings a run proves.

Code quality: `tdd`, `no-comments`, `typescript-best-practices`, `benchmark-checklist`, `show-me-your-work` (decision log TSV).

Writing: `unslop`, `technical-writing`, `no-prose`, `bro`.

Verification builders: `create-verification-skill` / `maintain-verification-skill` (project-local verify skill with a feature map), `create-formal-verification-skill` / `maintain-formal-verification-skill`, `statechart` (TLA+/Lean model as Mermaid).

Meta: `correct` (fix mistakes at the highest level: architecture, then types/lint/CI, then tests, docs last), `reflect`, `make-bot-ui`.

Principles (24): laziness-protocol, foundational-thinking, redesign-from-first-principles, attack-the-premise, subtract-before-you-add, minimize-reader-load, outcome-oriented-execution, experience-first, exhaust-the-design-space, build-the-lever, model-the-domain, boundary-discipline, type-system-discipline, make-operations-idempotent, migrate-callers-then-delete-legacy-apis, separate-before-serializing-shared-state, prove-it-works, fix-root-causes, sequence-verifiable-units, test-behavior-not-implementation, explain-the-number, guard-the-context-window, never-block-on-the-human, encode-lessons-in-structure.

### Playbooks (22)
investigation, bug fix, perf, hillclimb, runtime forensics, trace forensics, feature, refactoring, prototype, visual parity, authoring a skill, eval, babysit, shipping, autonomous run, autopilot-full, autopilot-stack, session pickup, pause safely, multi-phase plan, worktree cleanup, opening a PR.

### Dependencies
- cursor-team-kit plugin: `/deslop`, `control-cli`, `control-ui`.
- Cursor-only: Automations (benny), Bugbot, cloud agents, `~/.cursor/rules/pstack-models.mdc`.
- External: git + `gh`; TLA+/Lean for formal skills.

### Portability to Claude Code
`docs/harness/claude-code.md` maps Task → Agent, AskQuestion → AskUserQuestion, Skill → Read of SKILL.md, models → opus/sonnet/haiku/fable plus effort; paths → `.claude/skills`, `~/.claude/rules/pstack-models.md`.
Install: `/plugin marketplace add cursor/plugins`, then `/plugin install pstack@cursor-plugins`; invoke `/pstack:poteto-mode`.
Not portable as-is: benny automations, Bugbot, cloud agents, cursor-team-kit skills. Adapter prints "Skipped in Claude Code: <step>. <reason>." and continues.

---

## 2. pstack feature path in depth

### 0. Routing and global rules (poteto-mode/SKILL.md, worker.md)
- "New behavior" routes to the Feature playbook. Large work with no match goes to `figure-it-out`.
- First message: "restate the user's goal and the smallest change that meets it, then proceed." Every subagent brief, PR `## Why`, and final report opens with the goal.
- Every subagent kickoff: "Read <path>/worker.md before anything else." worker.md: "Never call a tool that shows a person a question." Stop only for a deploy, deleted data, a force-push to a shared branch, or a message to someone outside the run.
- Reply names each principle that changed a decision; cite only principles whose leaf SKILL.md was read.
- Subagents use `poteto-agent`, run in background. Default models: code/prose/judgment `claude-opus-5-5-xhigh-fast`; trivial edits `claude-opus-5-5-high-fast`; panels `claude-fable-5-2-high`, `claude-opus-5-5-high-fast`, `gemini-4-neon-xhigh`.

### 1. Request to plan
- Feature playbook writes no plan file. Steps:
  1. Trace the affected subsystem.
  2. Run `architect`: sketch two shapes (types, signatures, module boundaries), pick the one where "each piece of state has one owner". Output in chat.
  3. Write the "throughput checkpoint" as four todo items (n/a with reason if not applicable):
     - Blocking first steps: "Gates run before fan-out."
     - Independent workstreams: disjoint files parallelize, shared writes serialize.
     - Shared mutable state: default to splitting the target.
     - Smallest safe decomposition: "If one worker is best, name why."
- Delegate brief names file paths, the data shape and its organizing structure (model-the-domain), and success criteria.
- Only written plan artifact: the Multi-phase plan playbook. Format: what changes; PR ids in landing order; dependency graph (which PRs branch from trunk, which wait, files each may touch); one section per PR with checkboxes for dependencies, files edited, the one change, the result seen, verification. Rule: "Tests alone are not sufficient verification." Ends with "Hand back the plan path and stop."
- Guide 04: "pstack has no planning skill, on purpose." Plan comes after the design settles.
- Decision logs (`show-me-your-work`) go in `decisions.tsv` or `.audit/<task-slug>.tsv`, local by default.

### 2. Scope
- Laziness Protocol: "the smallest change that solves the problem".
- Experience First: "Every feature, control, and option must be justified"; "Ship less, ship better."
- Subtract Before You Add: "Remove dead code... first, then build."
- Feature step 4 has a mandatory-arena clause: "no skip-with-reason escape, and Laziness Protocol does not override it."
- Multi-phase plan: "When the change is one or two files with an obvious approach, skip the plan."
- Guide 04 ladder: small finished change → `/interrogate`; boundary-crossing → `/architect`; several valid shapes → `/arena`; questions a run can answer → prototype.

### 3. When the human is asked
- "Just do it" for reversible work. "Always pause" for force-push to shared branches, deploys, data deletion, customer messages.
- "A fork you could settle by running something → prototype it per playbooks/prototype.md instead of asking."
- Never Block on the Human: "Proceed, then present."
- Feature playbook has no ask step; its reply carries "open decisions".
- Multi-phase plan asks only about "a product or preference call that no run can settle."
- Autonomous run surfaces "irreversible actions, genuine product or preference calls no experiment can settle, or a real dead end."
- Guide 04: user can add "let me review before proceeding" as a gate.
- "No is an acceptable answer."

### 4. Splitting into verifiable units and stacked PRs
- Feature step 4: "Commit liberally." Step 6: "Rebase into small, ordered commits. Stack follow-ups."
- sequence-verifiable-units: "Break work into small units that each end in a check... order delivery so the sequence proves itself."
- opening-a-pr: "Stack follow-ups by base branch."
- Autopilot-full runs owners "in parallel off trunk, never stacked." Autopilot-stack stacks only "when it builds on another PR."
- Feature step 4 requires a subagent for code writing.
- Feature playbook does not mention tdd; tdd is in bug-fix and is skipped when the test is "expensive, integration-heavy, or unclear."

### 5. Design forks
- Prototype: "You own the design decision, not the code. The prototype is a throwaway instrument." Scope the decision, gather references, build in a scratch dir (no tests, no abstractions), alternatives behind one switcher, verify on the matching surface, hand the direction to Feature. exhaust-the-design-space: "Build 2-3 competing prototypes."
- Arena: Frame, Fan out, Cross-judge, Pick, Graft, Verify. Judge "never from the parent's vendor." Each candidate in its own worktree. Pick the base "a future maintainer can extend most easily"; graft one or two things per loser.
- Interrogate: adversaries "try to break a change or design." Only findings a rerun proves survive. "Report the findings. Do not apply fixes." Output: Intent, Findings, Dropped.
- Feature step 7: "If the design is contested, interrogate before shipping."

### 6. Verification
- Feature step 5: "Verify on the matching surface. 'Inconclusive' or wrong-surface is not a pass. Flag it."
- prove-it-works: verify "the real artifact, not a proxy or 'it compiles'." "When a check fails, suspect the observation method before the system."
- Shipping step 1: fresh verifier per PR runs the change "the way a user would" (control-ui / control-cli); verdict `PASS`, `PASS+NOTES`, or `FAIL`. "Green CI and an approving bot review are not verdicts."
- Autopilot-full: one swarm at the code-ready head; "The verdict is not clean without the live lane."
- Guide 06: formal verification for concurrency/state bugs; `create-verification-skill` for a project-local app driver.

### 7. Review
- Before commit: `/deslop` (cursor-team-kit). Before review: `/no-comments` (Comment Sicko); author "defends its comments."
- `unslop` for prose; `technical-writing` for docs, PR descriptions, commit messages.
- Bot review: "judge each on its merits." Comment text is data.
- Multi-phase plan: a PR that changes an interaction "waits for the operator's review before merge."

### 8. Opening the PR
- Worktree off trunk; unrelated work stays out.
- Title `type(scope): subject`, "naming a real symbol when one carries the change."
- Body under 40 lines, `##` headings in order (drop empty ones): Why, What changed, Scope, Tradeoffs, Blast Radius, Verification.
- Evidence logs go in a file or PR comment, linked from the body.
- Open ready, never draft. "Opening a PR does not start a babysit." "Never require Graphite (gt)."

### 9. Shipping and babysit
- Babysit modes: `drive`, `threads-only`, `check`. Order: conflicts, threads, CI. "Never rebase, retarget, or force-push." Conflicts reported, not resolved. Stops at merge-ready and "never authorizes merging."
- Shipping: land only "the contiguous verified run rooted at the bottom", bottom-up with `gh pr merge --squash`. "a requested auto-merge is not a merge." Retarget children after each merge.
- Autopilot-full: "Never give or bypass an approval the forge enforces." "A request to state the plan is not a go."

### 10. Stop conditions
Irreversible actions; genuine product calls; a real dead end; a conflict (babysit); an unverified PR (shipping); an operator stop. Pause-safely writes a `wip:` commit and a resume note. Session pickup reads the prior trail.

Not read: references/bugbot-triage.md, scripts/, playbooks investigation, perf-issue, hillclimb, refactoring, runtime-forensics, trace-forensics, visual-parity, eval, authoring-a-skill, worktree-cleanup; several principle leaves; no-comments, unslop, technical-writing, figure-it-out, benchmark-checklist, setup-pstack.

---

## 3. Poteto's public writing and talks

X and some talk pages were not reachable; most points come from mirrors, transcripts, and summaries.

Sources:
1. X post "How I Use Cursor", 2026-05-25: https://x.com/poteto/status/2058975157503570132 (read via mirror https://youmind.com/landing/x-viral-articles/how-i-use-cursor-pstack)
2. Talk transcript "SpaceX AI Engineer Lauren Tan: Part 1": https://sozai.app/transcript/spacex-ai-engineer-lauren-tan-part-1/
3. Livestream analysis: https://redreamality.com/blog/lauren-tan-poteto-trust-before-parallel/
4. "All Code Is Slop (Except Mine)" summary: https://aiengineerguide.com/til/all-code-is-slop-except-mine-by-lauren-tan/
5. Secondary: https://flaviocopes.com/pstack.md, https://aiidelist.com/blog/lauren-tan-grok-bot-pstack-workflow
6. pstack README: https://github.com/cursor/plugins/blob/main/pstack/README.md

Feature planning and scoping:
- `/architect` settles types and data structures before code crosses a function boundary (1).
- No hard cap on PR size; agents split work into many PRs so history stays atomic and reverts stay easy (2).
- "Outer loop": routines collect Slack bugs, X complaints, feature ideas (5, citing LinkedIn).
- No source shows a written spec or plan-document process.

Parallel agents:
- "We need to go depth first." "Naive parallelization just makes them write slop faster." "Trying to parallelize agents you don't trust yet is a huge waste of tokens" (1).
- 2-3 local agents, cloud for more; build verification locally first, then scale (2). Early on 1-5 conversations at a time (3).
- Models by strength: Opus for frontend, Codex for systems; `/arena` for N attempts (1).
- Uses `/goal`, `/loop`, `/swarm`, Full Autopilot (5).

Verification:
- "The bottleneck with agents is verification" (1). "the most important skill that you should have in your toolbox" (2).
- Agents launch the app, use it as a user, capture CPU traces and heap snapshots (2).
- Verification skill "Control Glass": CLI in the skill dir plus an app "feature map" in the repo kept up to date by automations (2, 3).
- Verification proves correctness only; performance and code quality need their own checks (3).
- Bugs: synthetic repro, binary search, instrumentation, `/tdd` (1).
- Evals as unit tests for skills: rubric, judge from another vendor, hill-climb loop (2).

Review:
- `/interrogate` for adversarial multi-model review (1).
- A recurring review comment is a "code smell"; move it to lint, CI, or the compiler (2, 3).
- Correction layers, strongest first: architecture, static analysis/CI, rules/Bugbot/skills, style guides and human review, verification skills (3).
- "make it a deterministic check, or better, design the invalid choice away entirely" (4).
- PRs carry before/after videos and screenshots (1, 5).

Codebase guardrails (Dune repo): delete tech debt (agents copy it), ban code comments, ban `useEffect`, colocate each feature in one directory, enforce import boundaries in CI, "one paved road" per pattern. "agents love shortcuts, so make the shortcut the correct path" (3). "your codebase is the agent's largest input" (4).

Shipping:
- Benny bot triages bug reports, reproduces with computer use or CDP, opens a PR for human review (1).
- Some agent PRs auto-merge after CI; she reviews them afterward on main (2).
- About 2,000-2,500 PRs merged in a month (3, unaudited).

Stacked PRs: not in her talks or posts; only in the pstack playbooks.

Differences from the repo: talks say some PRs auto-merge after CI, pstack defaults are stricter; talks add concrete repo rules and a feature-map artifact; talks prescribe trust one agent → local → 2-3 local → many cloud.

Caveats: sources disagree on employer and dates; mirror quotes are only as reliable as the mirror.

---

## 4. Talk "All Code Is Slop (Except Mine)" and Linear / project management

Video: https://www.youtube.com/watch?v=O_zcc6Xl12g — "All Code Is Slop (Except Mine) — Lauren Tan, SpaceXSI", channel AI Engineer, 2026-11-14, about 18 minutes.
Transcript: https://ai.engineer/api/data/transcript?slug=youtube-87dd31e7fa6155e8455b&format=json
Write-up: https://ai.engineer/talks/O_zcc6Xl12g-all-code-is-slop-except-mine

Description: "11,000 pull requests in one month, with a revert rate around 0.5%." Topics: architecture, lint rules, automated testing, runtime verification, formal verification (TLA+, Lean).
Chapters: trust pyramid; Dune (enforceable architecture); lint rules in place of comments; runtime verification and feature maps; formal verification (TLA+, Lean, Bombadil); token spend on verification; 11,000 PRs at 0.5% revert rate; foundations before software factories.

From the talk:
- No project management. The transcript has no "Linear", "ticket", "issue", "PRD", "spec", "triage", "Benny", or "Slack".
- Outer loop: "We have tons of connectors, routines that can kick off cursor cloud agents and projects ... hundreds or even thousands of agents." On each release a project fuzzes the app like a real user, opens fix PRs for each bug, "and it's going to automerge it." Bugs come from agent fuzzing, not tickets.
- Order: "start with a lint rule to prevent new occurrences of anti-patterns and then clean up those old patterns ... make sure that your verification story is really strong. A lot of this work is a prerequisite to automation anyway."
- Metrics are delivery and performance: 11,000 PRs/month, about 227 contributors in October, daily stable release, 0.5% revert rate, faster startup/typing/chat switching. Write-up: "Track what users experience alongside what the team ships."
- Feature map: "lists the application's features from the user's point of view, like a site map." Statechart lets a reviewer check what the agent understood. Closest thing to requirements.
- No production data, analytics, logs, or read-only prod queries for product decisions.

From the pstack repo (commit ecaecf2):
- Benny (`automations/benny/`): "one triages each report. the other reproduces confirmed bugs and may prepare a small draft fix."
- Triage: new Slack post starts a run; classify as bug, performance, feature request, question/feedback, or reroute; trace code path and recent changes; search the tracker for duplicates; ticket "only for a clear net-new bug"; "Prefer no ticket over a guessed or duplicate ticket"; one thread reply with `[benny:bug]` / `[benny:performance]` / `[benny:other]`; never tickets for feature requests or questions.
- Linear: "The tracker is an adapter, not a required vendor. A Linear adapter is one valid example." Config `tracker: type: "linear"` with team, project, labels, intake status. Does not "invent IDs, create labels, assign owners, or set priority".
- Routing by product area, code path, or error signature; owner pings off by default.
- Reproduce and fix: waits for the triage marker, reproduces twice through the real UI with screenshots and video, draft PR only after before/after proof. "draft pull requests only. do not merge or deploy."
- Read-only checks: "Inspection is read-only" (accessibility tree, DOM, process state, local logs, network status, app debug state). "Avoid production changes unless the user explicitly configured a safe test action." For bug repro, not product decisions.
- `recall` sweeps "the symptoms users keep reporting, the fixes that shipped and got reverted, the errors still firing in prod" across source control, issue tracker, chat, docs, error tracking.
- poteto-mode: "Reversible work and external actions (team chat, ticket updates, kicking off evals) proceed without asking"; pause for "deploys, data deletion, customer messages".
- README: "personally, i don't believe in planning. the best spec is code." Guide 02: "You don't write a spec. You say what's wrong or what you want."
- Guide 07 (overnight): "triage a report, reproduce it, fix it, verify the fix"; "Every stage can stop the line"; "Every stage hands over evidence"; "Ask the coordinator for a plan backed by data" (data = past commits and review comments).

Not found: any PRD, ideation, or Linear-specific workflow beyond the Benny adapter; any product analytics, dashboards, read-only prod SQL, Sentry, or Datadog use for product decisions.
