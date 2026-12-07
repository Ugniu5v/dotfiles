# pstack on OpenCode: verification and full command guide

Verified 2026-11-28 against OpenCode v2.4.2 and pstack 0.9.160.

## Installed state

| Item | Value |
|---|---|
| Plugin spec | `github:michael-denyer/pstack-claude#main` in `~/.config/opencode/opencode.json` |
| Loaded version | 0.9.160 (`plugins/pstack`, entrypoint in `~/.cache/opencode/npm/git-pstack-claude-*/1795887223458/`) |
| Upstream version | 0.9.160, so current |
| Skills | 68, registered as `pstack-<name>` |
| Slash commands | 68, one per skill, in `~/.config/opencode/commands/pstack/` |
| Bundled subagents | `pstack:poteto-agent`, `pstack:comment-sicko`, `pstack:thermo-nuclear-review-subagent`, `pstack:thermo-nuclear-code-quality-review-subagent` |
| Model sheet | `~/.config/opencode/pstack-models.md`, also in the `instructions` array |
| Routing hook | on (`session hook: on`) |

Verify any time:

```bash
opencode plugin check                     # version and currency
opencode debug agents | grep pstack       # registered skills/agents
grep pstack ~/.local/share/opencode/log/opencode.log | tail -2   # loaded entrypoint
opencode models                           # the IDs the sheet may use
```

## The routing hook, what it does and what was fixed

The plugin runs `ctx.session.hook("context")`. For a root session only (it skips
subagent sessions), it pushes the poteto-mode mandate into the system prompt of
each model step, so the model knows to route multi-file work through
`pstack-poteto-mode`. It does nothing unless the skills it just registered are
still installed, which prevents a dangling mandate after a partial uninstall.

The gate is the sheet. `hookEnabled()` reads
`${XDG_CONFIG_HOME:-~/.config}/opencode/pstack-models.md`; `session hook: off`
turns it off, anything else or a missing file leaves it on.

What was broken: no sheet existed. That had two effects:

1. The role models fell back to the skill defaults (`sonnet`, `opus`, `fable`),
   which are Claude Code aliases and are not valid OpenCode model IDs. Any
   subagent dispatch would fail on the model field.
2. `setup-pstack` never ran, so the sheet was not in `instructions` and no role
   choice reached the model.

Fixed by writing the sheet with real OpenCode IDs and appending it to
`instructions`. Hook stays on.

The mandate also tells the model to read `references/opencode-tools.md` from the
`pstack-poteto-mode` skill directory. That resolves because loading a skill
returns its base directory. If a run looks confused about tools, load
`pstack-poteto-mode` first instead of dispatching blind.

## Model routing

| Role | Model |
|---|---|
| `feature, refactoring` | `opencode-go/deepseek-v4.1-flash#max` |
| `bug-fix` | `opencode-go/deepseek-v4.1-flash#max` |
| `perf-issue` | `opencode-go/deepseek-v4.1-flash#max` |
| `hillclimb` | `opencode-go/deepseek-v4.1-flash#max` |
| `judgment and prose` | `opencode-go/deepseek-v4.1-flash#max` |
| `strongest judgment` | `opencode-go/kimi-k3.1-pro#max` |
| `arena runners` | `opencode-go/deepseek-v4.1-flash#max, opencode-go/muse-spark-1.3-contributor#high, opencode-go/mimo-v2.6-flash` |
| `arena cross-judge pool` | `opencode-go/hy4-flash#high, opencode-go/muse-spark-1.3-contributor#high, opencode-go/deepseek-v4.1-flash#max` |
| `swarm workers` | `opencode-go/deepseek-v4.1-flash#high` |
| `interrogate reviewers` | `opencode-go/deepseek-v4.1-flash#max, opencode-go/hy4-flash#high, opencode-go/muse-spark-1.3-contributor#high` |
| `thermos reviewers` | `opencode-go/deepseek-v4.1-flash#max, opencode-go/hy4-flash#high` |
| `no-comments reviewer` | `opencode-go/deepseek-v4.1-flash#high` |
| `default effort` | `session` (inherits the parent's level) |

Change a role by editing that file, or re-run `/setup-pstack`. A value of
`inherit-parent` runs the role on the session model, useful when you switch
providers often. OpenCode takes the effort as a `#variant` on the model ID. `#max` was verified
live with a one-shot run on 2026-11-28.

## OpenCode mechanics that matter

- Skills are `pstack-<name>`. Load one with the `skill` tool or by asking.
- Slash commands live in `commands/pstack/<name>.md` and expand to "load skill X".
  They work in the TUI; `opencode run "/name"` sends text and does not run them.
- Subagent IDs keep their Claude names, `pstack:poteto-agent`. They are denied
  the `skill` tool on OpenCode, so every brief must carry the absolute path to
  `poteto-mode/SKILL.md`. The skill does that itself.
- Read-only isolation does not exist as a flag. Use an agent with a `deny edit`
  permission, such as `cavecrew-reviewer`.
- `subagent` accepts `agent`, `model`, `background`, and `sessionID` to continue
  a child. Model IDs follow the table above.

## Every command

Each row is a slash command and the skill it loads. Commands take free-text
arguments after the name, for example `/architect the WER pipeline`.

### Start here / meta process

| Command | What it does |
|---|---|
| `/poteto-mode` | poteto's agent style for concise, detailed responses, deliberate subagents, unslopped prose, simple code, and verified work. |
| `/poteto-help` | Guides users through pstack setup, /poteto-mode, and picking the skill, playbook, or principle for a task. Type /poteto-help with a question. |
| `/setup-pstack` | Configure which models pstack uses per role. Detects available models and writes the current runtime's override sheet. |
| `/sharpen` | Make a task deeper, not bigger, then rewrite the prompt. Use for /sharpen. |
| `/figure-it-out` | Design an auditable playbook when no narrower one fits: a large migration, an ambitious multi-part change, or work a human reviews after stepping... |
| `/show-me-your-work` | Keep a reviewable decision trail for long-running or unattended work: a TSV log with one row per decision (what, why, evidence, result). |
| `/recall` | Reconstruct your recent working context from your own chat history, live state, and the shared record (user reports, prior fixes, incidents), then... |
| `/ketchup` | Catch the user up on what changed in this chat since their last message, in plain words and small visuals. |
| `/ketchup-video` | Catch the user up like /ketchup, with a short subtitled video of slides for what happened and the waiting calls as text under it. |
| `/bro` | Restate the last message in plain human language, with no jargon. Use for /bro or when asked to say it plainly. |
| `/in-your-own-words` | Restate in your own words what you think the user's goals are and what problem they're trying to solve. Use for /in-your-own-words. |
| `/reframe` | Teach the expert words for what the operator is building, borrow words from neighboring fields that solved the same problem, then rewrite their... |
| `/teach` | Explain a body of work plainly so a person actually understands it. Runs the `how` and `why` skills and weaves what they find into one clear... |
| `/automate-me` | Use for "automate me", "create/update/refresh my -mode skill", "turn/capture my preferences or working style into a skill", or wanting agents to... |
| `/reflect` | Mine the active transcript for durable learnings and route each to a concrete edit on an existing skill. Use when the user says reflect. |

### Understand code

| Command | What it does |
|---|---|
| `/how` | Use for "how does X work", code walkthroughs before changing something, and placement / ownership / layering questions ("where should this live"... |
| `/why` | Use for 'why does X work this way', 'why we picked Y', design rationale, regressions, postmortems, or data-backed thresholds. |
| `/blast-radius` | Find what a change could break somewhere else before it ships, beyond the diff, and prove the one fact it's safe because of by running real code... |
| `/correct` | Find the mistakes agents keep repeating in this repo and make each one impossible. |

### Design and implement

| Command | What it does |
|---|---|
| `/architect` | Sketch types, signatures, and module structure before code, then stay in the loop while implementation fills in. |
| `/arena` | Spawn N parallel candidates at the same task, pick a base, graft the strongest parts of the losers into it. |
| `/swarm` | Fan out N parallel workers, drain them, and return one report. Use for /swarm, 'swarm this', or parallel coverage, races, gauntlets, and exploration. |
| `/tdd` | Use only when the user explicitly asks for TDD, a failing test, or a regression test, OR when the bug has an obvious cheap local test target. |
| `/deslop` | Remove AI-generated code slop and clean up code style |
| `/typescript-best-practices` | TypeScript best practices. Use when reading or editing any .ts or .tsx file. |

### Review and verify

| Command | What it does |
|---|---|
| `/interrogate` | Use for "interrogate", "adversarial review", "multi-model review", "challenge this", "stress test this code", "find blind spots", or "tear this... |
| `/thermos` | Launch both thermo-nuclear review subagents in parallel, then synthesize their findings. |
| `/thermo-nuclear-review` | Comprehensive security and correctness audit of a branch's changes. Use for thermo nuclear, thermonuclear, or deep review requests, or branch/PR diff... |
| `/thermo-nuclear-code-quality-review` | Run an extremely strict maintainability review for abstraction quality, giant files, and spaghetti-condition growth. |
| `/no-comments` | Spawn the comment-sicko subagent, fix accepted findings, and offer encodings for claimed constraints. |
| `/benchmark-checklist` | Vet a perf measurement (limiter, tuning, limits, errors, repeatability, relevance, and whether the work happened) before you report or act on it. |
| `/create-verification-skill` | Generate a project-local verification skill that drives your app the way a user does — any language, framework, or platform. |
| `/maintain-verification-skill` | Periodic pass that keeps a project's verification skill and feature map honest: parallel source readers per feature, one live session driving every... |
| `/create-formal-verification-skill` | Generate a project-local skill that formally verifies the code where a bug costs the most and tests reach the least, in any language, with whichever... |
| `/maintain-formal-verification-skill` | Bring a project's formal verification back in line with the code after the code changes: find the commits that touched verified code, update the... |
| `/statechart` | Check a TLA+ model of a system that moves between states, such as a product flow, a protocol, or a service, and draw it as a Mermaid statechart. |

### Write and speak

| Command | What it does |
|---|---|
| `/unslop` | Cut AI tells from any writing. |
| `/technical-writing` | Layered technical-writing standard: Diátaxis structure, Google developer style sentences, STE instruction rules, Global English syntax. |

### Git, PR and release

| Command | What it does |
|---|---|
| `/babysit` | Watch an open PR — fix failing CI, handle the straightforward review comments, and drive it to a mergeable state. |
| `/fix-ci` | Find failing PR checks, inspect logs or external check links, and apply focused fixes |
| `/fix-merge-conflicts` | Resolve merge conflicts non-interactively, validate build and tests, and finalize conflict resolution |
| `/get-pr-comments` | Fetch and summarize review comments from the active pull request |
| `/make-pr-easy-to-review` | Prepare PRs for review by cleaning noisy history, improving PR descriptions, and adding reviewer guidance without changing code behavior. |
| `/what-did-i-get-done` | Summarize authored commits over a user-specified time period into a concise update |

### Principles (load on demand)

| Command | What it does |
|---|---|
| `/principle-attack-the-premise` | Apply when two or more fixes that share one premise have failed the same gate. Write the premise down and test it directly before you write another... |
| `/principle-boundary-discipline` | Apply when wiring validation, error handling, or framework adapters. Concentrate guards at system boundaries (CLI, config, network, external APIs); |
| `/principle-build-the-lever` | Apply to any non-trivial work, not just bulk work: edits, migrations, analyses, checks. |
| `/principle-encode-lessons-in-structure` | Apply when you catch yourself writing the same instruction a second time, or notice a recurring correction. |
| `/principle-exhaust-the-design-space` | Apply when facing a novel UI interaction or architectural decision with no precedent in the codebase. |
| `/principle-experience-first` | Apply when product, UX, or feature-scope tradeoffs come up. Choose user delight over implementation convenience; |
| `/principle-explain-the-number` | Apply before you measure, and before you trust, report, or act on a number you measured: a speedup, a regression, a throughput, a latency, or an eval... |
| `/principle-fix-root-causes` | Apply when debugging. Trace each symptom back to the first place the system went wrong and fix it there. |
| `/principle-foundational-thinking` | Apply before writing logic: choosing core types and data structures, sequencing scaffold-vs-feature work, asking what concurrent actors share. |
| `/principle-guard-the-context-window` | Apply when context is filling up: large outputs, long files, repeated reads, fan-out planning. |
| `/principle-laziness-protocol` | Apply when refactoring, evaluating diff size, or tempted to add abstractions, layers, or signal threading. |
| `/principle-make-operations-idempotent` | Apply when designing commands, lifecycle steps, or processing loops that run amid crashes, restarts, and retries. |
| `/principle-migrate-callers-then-delete-legacy-apis` | Apply when introducing a new internal API while old callers still exist. Migrate callers and delete the old API in the same wave instead of... |
| `/principle-minimize-reader-load` | Apply when reviewing or shaping code that's hard to trace. Count layers between question and answer, and hidden state in the reader's head; |
| `/principle-model-the-domain` | Apply when writing stateful logic, or when code branches a lot or repeats a shape assumption across files. |
| `/principle-never-block-on-the-human` | Apply when tempted to ask 'should I do X?' on reversible work. |
| `/principle-outcome-oriented-execution` | Apply during planned rewrites and migrations with explicit phase boundaries. Converge on the target architecture; |
| `/principle-prove-it-works` | Apply after completing a task, before declaring done. Verify against the real artifact (run the feature, read the actual value, inspect the diff)... |
| `/principle-redesign-from-first-principles` | Apply when integrating a new requirement into an existing design. |
| `/principle-separate-before-serializing-shared-state` | Apply when concurrent actors might write to the same file, branch, key, or state object. |
| `/principle-sequence-verifiable-units` | Apply to multi-step work (sweeps, migrations, runs of similar edits) and to how you stack commits and PRs. |
| `/principle-subtract-before-you-add` | Apply when sequencing an addition, refactor, or rewrite. Remove dead code, redundant validators, and stub references first, then build on the simpler... |
| `/principle-test-behavior-not-implementation` | Apply when you write, change, or keep a test. Assert what the code's users can observe, so that the test fails when that behavior breaks and keeps... |
| `/principle-type-system-discipline` | Apply when designing types, reviewing a function signature, or writing code in any statically-typed language. |

## Recipes

### Bug with an unknown cause
`/poteto-mode fix <symptom>` then let it pick. It reproduces, uses `/how` and
`/why` on the path, delegates the fix, reruns the failing case. Add `/blast-radius`
when the change touches shared code.

### Feature or change that crosses files
`/architect <goal>` first. It fixes types and module boundaries before code. Then
`/poteto-mode implement <plan>`. For parallel independent pieces use `/swarm`.

### Pick between competing designs
`/arena <task>`. It runs candidates on different models, picks a base, grafts the
best parts. Cheaper than running them by hand in separate sessions.

### Review before merge
`/thermos` for bug/security plus maintainability in one pass. `/interrogate` for an
adversarial panel. `/no-comments` when the diff is noisy with commentary. Add
`/blast-radius` for anything that touches a boundary.

### PR housekeeping
`/get-pr-comments`, `/fix-ci`, `/fix-merge-conflicts`, `/make-pr-easy-to-review`,
then `/babysit` to drive it green. `/what-did-i-get-done <period>` for the summary.

### Large or unattended work
`/figure-it-out` builds an auditable playbook. `/show-me-your-work` keeps the
decision trail. `/statechart` when the risk is a state machine and tests cannot
reach it. `/create-formal-verification-skill` when a proof beats a test.

### Understand an unfamiliar area
Use `/how <topic>` for runtime flow and `/why <topic>` for rationale. `/teach` weaves both into one explanation. `/recall` rebuilds your
own recent context.

### Keep agents from repeating a mistake
`/correct`. It turns the repeated mistake into an architecture rule, a type, a
lint with the fix in the message, or a test, in that order, and proves the check
catches a real past case.

### Session wrap-up
`/ketchup` for a catch-up with the open decisions, `/ketchup-video` for the short
video version, `/bro` to restate one message plainly, `/in-your-own-words` to
check the agent understood the goal.

## Using it to the fullest

1. **Project playbooks.** Add `.agents/playbooks/<name>.md` with `extends` and
   `when` frontmatter to make pstack follow your repository's process. Home
   folder plays apply in every repo: `~/.agents/playbooks/`.
2. **Principles as a checklist.** The 24 `/principle-*` skills are leaves the
   playbooks cite. Load the one that matches the moment instead of re-reading
   the whole skill.
3. **Model split.** Keep `judgment and prose` and `bug-fix` on the strong model,
   `swarm workers` and `feature` on the cheaper one. That is the main cost lever.
4. **Hook off when it fights you.** `session hook: off` in the sheet stops the
   mandate injection without uninstalling anything.
5. **Update monthly.** `opencode plugin check`, then
   `opencode plugin update github:michael-denyer/pstack-claude#main`, then
   `opencode service restart`. Config reloads live, plugins need the restart.
6. **Do not duplicate it.** If a task is covered by a command above, use the
   command. Hand-written orchestrator agents lose the playbooks and the review
   gate.

## Update and maintenance

```bash
opencode plugin check
opencode plugin update github:michael-denyer/pstack-claude#main
opencode service restart
cat ~/.cache/opencode/npm/git-pstack-claude-*/1795887223458/node_modules/pstack/VERSION
```

Old cache directories stay behind after updates and are harmless. Remove them
only after a new version has been confirmed loaded in the log.
