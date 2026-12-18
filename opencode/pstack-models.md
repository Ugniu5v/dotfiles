# pstack model configuration

Per-role model overrides for pstack skills. Each pstack SKILL.md names its
defaults in a Models section; the values here override those defaults. Delete a
line to fall back to the skill default. A value of `inherit-parent` or `auto`
runs that role on the parent session's model (the subagent call omits `model`);
an alias entry in a panel list still counts toward that panel's fan-out. A model
may carry a reasoning effort. On OpenCode it rides as a `#variant`, as in
`deepseek-v4.1-flash#max`; each entry of a panel list carries its own. On
runtimes with a separate effort field, the same value is written
`model @level`. `default effort` sets the level for a value without one;
`session` uses the runtime's platform mapping to start from the parent session's
effort. `session hook: off` stops the supported runtime's pstack routing hook
from injecting the poteto-mode mandate; any other value, or no line, leaves it
on. The pstack OpenCode plugin reads only this sheet.

Role values use OpenCode model IDs from `opencode models`, on the provider this
session is billed to. No Claude model is required anywhere.

feature, refactoring: opencode-go/deepseek-v4.1-flash#max
bug-fix: opencode-go/deepseek-v4.1-flash#max
perf-issue: opencode-go/deepseek-v4.1-flash#max
hillclimb: opencode-go/deepseek-v4.1-flash#max
judgment and prose: opencode-go/deepseek-v4.1-flash#max
strongest judgment: opencode-go/kimi-k3.1-pro#max
arena runners: opencode-go/deepseek-v4.1-flash#max, opencode-go/muse-spark-1.3-contributor#high, opencode-go/mimo-v2.6-flash
arena cross-judge pool: opencode-go/hy4-flash#high, opencode-go/muse-spark-1.3-contributor#high, opencode-go/deepseek-v4.1-flash#max
swarm workers: opencode-go/deepseek-v4.1-flash#high
interrogate reviewers: opencode-go/deepseek-v4.1-flash#max, opencode-go/hy4-flash#high, opencode-go/muse-spark-1.3-contributor#high
thermos reviewers: opencode-go/deepseek-v4.1-flash#max, opencode-go/hy4-flash#high
no-comments reviewer: opencode-go/deepseek-v4.1-flash#high
trail reviewer: opencode-go/kimi-k3.1-pro#max

default effort: session
session hook: on
