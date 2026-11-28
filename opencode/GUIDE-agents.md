# Orchestration guide

How the agent layers in this OpenCode install fit together, and how to run one
agent that writes while another reviews.

## The layers

| Layer | What it is | Enforced by | Lives in |
|---|---|---|---|
| Access | `yolo` agent, global `permissions` | permission engine | `opencode.json` |
| Process | `pstack-poteto-mode` skill and its playbooks | model compliance | pstack plugin |
| Delegates | `cavecrew-builder`, `cavecrew-investigator`, `cavecrew-reviewer` | permissions + prompt | `agents/*.md` |
| Bypass | `--auto`, `yolo` | permission engine | CLI / config |

They stack. A normal session is `build` + global permissions. `/poteto-mode`
adds the process. Cavecrew agents give you narrow delegates with hard walls.
`yolo` removes the prompts.

## The delegates

| Agent | Job | Cannot |
|---|---|---|
| `cavecrew-investigator` | locate symbols, callers, files; returns `file:line` table | `edit`, launch subagents |
| `cavecrew-builder` | edit 1-2 files, return a diff receipt | run shell, launch subagents, touch 3+ files |
| `cavecrew-reviewer` | review a diff or file, findings only | `edit`, run any shell beyond `git diff/log/show/status`, launch subagents |

The walls are config now, not advice. `builder` literally has no shell, so it
cannot `rm`, `sed -i`, or `git push`. `reviewer` cannot silently fix what it
finds.

## Calling one

From the main chat, name the agent and the job:

```
use cavecrew-investigator: where is `compute_wer` defined and who calls it
use cavecrew-reviewer: review src/metrics.py against the WER spec
use cavecrew-builder: rename `wer_fn` to `compute_wer` in src/metrics.py
```

The main agent turns that into a `subagent` call:

```
subagent({ agent: "cavecrew-reviewer", description: "review metrics", prompt: "..." })
```

Pass `sessionID` from the result to continue the same child. Pass `background: true`
to keep working while it runs.

CLI, one shot:

```bash
opencode run --agent cavecrew-reviewer "review src/metrics.py"
```

Interactive: pick the agent in the agent picker. Cavecrew agents are `subagent`
mode, so they do not appear as a primary pick; launch them from a session.

## The review loop

The pattern you asked for: one writes, another reviews, reports go back.

```
1. Requirements  -> human names the file, e.g. results/ATASKAITA_issa.md
2. Locate        -> cavecrew-investigator (file:line map, cheap)
3. Brief         -> main thread writes tasks with disjoint file lists
4. Build         -> cavecrew-builder per task, one file set each
5. Review        -> cavecrew-reviewer on the diff + acceptance list
6. Route         -> each finding goes back to the owning builder as a new line
7. Repeat        -> second review round is the cap
8. Report        -> main thread states what changed and what stays open
```

Rules that make it work:

- One writer per file set. Two builders on one file is a lost update, not a merge.
- Reviewer gets the requirement text, not the writer's summary. Otherwise it reviews the summary.
- Each finding needs `path:line`, severity, fix. `cavecrew-reviewer` already emits that shape.
- Fresh brief per round: task, files owned, acceptance list, prior report. Children share no memory.
- Cap rounds at two. Third round means the brief was wrong, not the code.
- The main thread owns the final diff and summary. Do not paste a child report as your answer.

## Where poteto-mode fits

`/poteto-mode` is the process layer, not a delegate. It brings per-task
playbooks, model-per-role dispatch, fan-out (`/swarm`), competing candidates
(`/arena`), adversarial panels (`/interrogate`), the review-gate rule, and the
todolist/decision trail. It spawns `pstack:poteto-agent` children with full
tools, because its jobs are broader than one narrow role.

Use poteto-mode when the job has phases and needs a trail. Use cavecrew agents
when you need a wall: a reviewer that cannot write, a builder that cannot shell
out, an investigator that cannot fix.

`/setup-pstack` writes `~/.config/opencode/pstack-models.md`, which pins which
model runs each role.

## Bypass

`yolo` is the no-prompt agent, defined in `opencode.json`. `opencode run --auto`
does the same for one run. Neither changes the cavecrew walls: agent rules are
appended after global rules and those agents deny their own actions.

## Verify config

```bash
opencode debug agents        # lists agents that loaded; a bad frontmatter shows up here
opencode debug config        # shows merged config sources
```

Config reloads live on save. No restart.

## Known limits

- Reports are the only channel between children. Anything not in a report does not exist downstream.
- Children do not see each other's context, files, or branch state.
- `builder` has no shell, so it cannot run tests. Proof comes from the main thread or a follow-up.
- `reviewer` shell is limited to read-only git. In a non-git directory it can only read files, so give it the diff text or a file list.
- Parallel writers need disjoint files. Same-file edits serialize through the main thread.
- Subagent model inherits the parent unless the agent file pins `model`.
