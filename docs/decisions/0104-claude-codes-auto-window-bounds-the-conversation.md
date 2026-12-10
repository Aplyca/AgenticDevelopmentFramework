# 0104: Claude Code's `auto` window bounds the conversation — the skeleton drops its 300k cap

- **Status:** accepted; amended by [0105](0105-claude-code-measures-cost.md) (Claude Code's own tools show whether the stretch matters; `/adf:cost-report` is gone)
- **Date:** 2026-12-06
- **Amends:** [0062](0062-one-session-per-task-compact-at-the-gate.md) — the project no longer
  sets `"autoCompactWindow": 300000`; Claude Code's `auto` window compacts the conversation, and
  the window is the developer's to change;
  [0097](0097-the-agent-goes-on-after-the-gate.md) — the automatic compaction after approval comes
  from that window, not from a project cap

## Context

- **Why the cap was there.** 0062 committed `"autoCompactWindow": 300000` because Claude Code
  compacted a 1M-window model only near its full window, at about 967k tokens. On one adopting
  project, calls carried about 289k tokens on average, and re-reading that context was 83% of the
  cost.
- **Claude Code now bounds it itself.** From v2.1.334, a session that sets no window uses `auto`,
  "an auto-compact window that Anthropic tunes per model" (Claude Code's docs, model configuration).
  On current models with a native 1M window — Fable, Sonnet 5 and later, Haiku 5.5, Opus 4.7 and
  later — `auto` is 400K, and compaction runs at about 367k tokens. A one-time prompt lets each
  developer keep 1M instead.
  - **Where it still runs to 1M:** a version before v2.1.334 (the desktop app's Code tab can run a
    different version from the terminal), a resumed conversation already past 400K until it
    compacts, scheduled tasks, and self-hosted environments. A request whose system prompt, tools,
    and instruction files pass about 180K tokens raises the window for that conversation.
- **The committed key overrides the developer.** `/autocompact` saves a window per model in the
  user's settings and applies it to the session, but where a higher settings scope sets a window,
  "the session keeps that scope's window". The project's `.claude/settings.json` is such a scope:
  in an adopting project, `/autocompact` changed nothing in the session, and only `.claude/settings.local.json` or
  `--autocompact` changed the window. `COST-MODEL.md` said as much ("the project file outranks
  `/autocompact`").
- **What the cap still saves.** Only the stretch between the two thresholds: a session whose
  context grows past about 267k tokens compacts there under the cap, and near 367k under `auto`.
  Nothing has measured how many sessions reach that stretch since the default changed.

## Decision

- **The skeleton's `.claude/settings.json` sets no `autoCompactWindow`.** Claude Code's `auto`
  window bounds the conversation, as Anthropic tunes it for each model.
- **The window is the developer's.** `/autocompact 300k` compacts sooner for the current model,
  `/autocompact auto` goes back to the tuned window, and `--autocompact` sets it for one launch. A
  team that wants one window for everyone commits it as its own decision, knowing that it then
  overrides each developer's `/autocompact`.
- **Claude Code v2.1.334 or later keeps sessions cheap.** It isn't a new floor — the framework
  still runs on v2.1.281 — but an older version compacts a 1M model near its full window.
  `COST-MODEL.md` says so, and `/adf:cost-report`'s `long-context` flag names the version and
  `/autocompact`.
- **The rest of 0062 and 0097 stands:** one session per task, no manual compaction after
  approval, and the folder, the ticks in `tasks.md`, and the commits carrying the task through an
  automatic compaction (0098).

## Consequences

- **Positive:**
  - The developer's `/autocompact` holds in an adopting project, and the window follows Anthropic's
    tuning as models change.
  - Fewer automatic compactions in the middle of a phase: 0062's own cost, where a decision agreed
    only in chat may not survive.
  - One key, one static check, and one upgrade merge fewer.
- **Negative / cost:**
  - A session whose context sits between about 267k and 367k tokens carries up to about 100k more
    tokens on each call until it compacts. `/adf:cost-report` on an adopting project shows whether
    that stretch matters; a team that finds it does commits its own window.
  - A machine on a Claude Code version before v2.1.334, or a developer who keeps 1M at the one-time
    prompt, goes back to compacting near 967k — the cost 0062 measured.
  - An upgrade's three-way merge drops the line from a project that kept the skeleton's value. A
    project that changed the value resolves the line by hand.

## Alternatives considered

- **Keep the 300k cap.** Rejected. The default catches most of the saving 0062 was after, and the
  committed key overrides the developer and pins a number Anthropic tunes per model.
- **Commit `"autoCompactWindow": "auto"`.** Rejected. A committed value still sits above the user's
  settings, so `/autocompact` would still do nothing, and it says only what Claude Code already
  does.
- **Lower the cap to 200k.** Rejected. 0062 already weighed it: twice the compactions and less room
  for a phase, for the last third of the saving a 200k window brings.
