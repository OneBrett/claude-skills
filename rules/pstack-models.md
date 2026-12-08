# pstack model configuration. One line per role. Delete a line to fall back to the skill default.
# `inherit-parent` or `auto` as a value: the role runs on the parent chat model. Alias entries in a panel list still count toward its fan-out.
# Hand-tuned for cost: Sonnet for delegates, two-seat panels. /pstack:setup-pstack overwrites this file.
# defaults: 3
# budget: small (medium)
feature, refactoring: sonnet medium
bug-fix: sonnet medium
perf-issue: opus medium
hillclimb: sonnet medium
judgment and prose: sonnet medium
arena runners: sonnet medium, opus medium
arena cross-judge pool: opus medium
swarm workers: haiku low
interrogate reviewers: sonnet medium, opus medium
