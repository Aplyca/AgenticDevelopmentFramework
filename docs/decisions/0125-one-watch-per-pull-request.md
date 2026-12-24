# 0125: One background watch per pull request, and no hook, notices the merge

- **Status:** accepted
- **Date:** 2026-12-24
- **Supersedes:** [0087](0087-a-merge-wakes-an-idle-session.md)
- **Amends:** [0047](0047-sessions-move-to-done.md) and [0074](0074-github-and-gitlab-alike.md) — how
  the merge is noticed

## Context

The `pr-state.sh` hook noticed a merge from three events: each session start, each prompt, and each end
of a reply, where it left a watcher running for up to eight hours (0047, 0087).

- **It ran in every turn of every session,** with or without a pull request to watch. The developer
  doesn't want an action behind each prompt and reply.
- **It could still be late.** A prompt asked at most every five minutes, so a merge just after a check
  went unseen.
- **Its idle wake was never tested in a live session,** and Claude Code's docs don't say that an
  `asyncRewake` hook wakes a fully idle one.

Claude Code brings a session back when a background command it started ends. `/adf:open-pr` already
relies on that to wait for CI (0070).

## Decision

- **`/adf:open-pr` starts one background command when it marks a pull request ready for review**
  (`merge-watch.md`). It asks the host every two minutes and ends when the pull request merges or
  closes. A draft can't merge, so it has none.
- **Its end informs the session, and no more:** the pull request merged, or closed. The agent decides
  what's next (0124). `/adf:wrap-up` still describes when it applies, and still asks before it removes
  anything.
- **The hook goes,** with its settings `PR_STATE` and `PR_WATCH_HOURS`. No hook asks the host about a
  pull request.

## Consequences

- **Positive:** nothing runs unless a pull request is ready and waiting, and a merge is noticed within two
  minutes. Tried on this change's own pull request on 2026-12-24: the watch woke the idle session about 35
  seconds after the merge.
- **Negative / cost:**
  - **It rests on the agent following the step,** where the hook didn't.
  - **A pull request a person marks ready has none,** in a project whose rules leave that to them,
    until the session next works on it.
  - **It ends with the session.** One closed and resumed after the merge isn't told: the developer says
    "merged", as before 0047.
  - **Outside auto mode, Claude Code may ask before it runs the command,** once a pull request: no allow
    rule matches a loop.

## Alternatives considered

- **Keep the hook, and ask on every prompt while a pull request is open.** It closes the five-minute
  gap and adds more calls behind each prompt.
- **Keep only the hook's check at session start.** It covers a resumed session, but still runs in every
  one. It can come back if merges are missed there.
- **A script with its own allow rule.** It avoids the prompt outside auto mode, at the price of one more
  file and rule. Worth it if the prompt bothers people.
