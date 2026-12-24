# 0116: A packaged session says when its plugins come from another release than its pin

- **Status:** accepted; amended by [0117](0117-each-release-is-its-own-marketplace.md) — each release is its own marketplace; the hook finds the project's by its name, lists only the checkouts under the same name, and names a copy from another release's marketplace
- **Date:** 2026-12-12

## Context

- **A packaged project pins its release** in `.claude/settings.json`
  (`extraKnownMarketplaces.aplyca.source.ref`, decisions 0016, 0041). Claude Code keeps one
  registration and one copy of a marketplace per machine, so every project on the machine shares
  them (decision 0090).
- **With Claude Code 2.1.332, a session that starts in a checkout with another pin moves that copy**
  (#212). On one machine, 13 settings files across 4 projects and their worktrees pinned 5
  releases. A session in a worktree of an old feature branch moved the copy to v2.12.0, and a
  v2.13.1 project then ran v2.12.0's skills under its own v2.13.1 instructions.
- **Nothing said so.** The session-start hook named the checkout, the branch, and the spec folder,
  not the release running. The agent followed the older skill without knowing a step had changed.
- **Each worktree keeps its branch's settings,** so every feature branch cut before an upgrade
  keeps the old pin until it's brought up to date, and a session there moves the copy back.

## Decision

- **The session-context hook compares the release running with the checkout's pin.** It reads the
  loaded plugin's version from its `plugin.json` and the pin from `.claude/settings.json`, and
  reports only a release pin (`vX.Y.Z`) that doesn't match. A branch or commit pin, a committed
  install, and a project without the setting get nothing.
- **The report says which release runs, which one the checkout pins, and why,** and asks the agent
  to tell the developer before its first step.
- **What it suggests depends on which side is older:**
  - **The pin is newer:** the commands that bring the machine to it, the ones an upgrade's report
    gives (decision 0090), with the project's source and the plugins it turns on filled in.
  - **The pin is older:** this checkout is likely a branch cut before an upgrade, so first bring
    the branch up to date, which moves its pin. The commands follow, with a note that every project
    on the machine then follows.
- **It names this repository's other checkouts that pin another release,** read from each
  worktree's `.claude/settings.json`. Those are the sessions that will move the copy again.

## Consequences

- **Positive:** a session running another release than its pin says so in its first lines, with
  the fix. The checkouts that keep moving the copy are named.
- **Negative / cost:**
  - **Only a plugin with this check can report.** A machine whose copy an older release moved
    stays silent until every pin on it has a release with the check. The mismatches it reports grow
    as old worktrees are brought up to date or removed.
  - **It reports the cause, not the fix.** Two projects on one machine with different pins still
    share one copy. Giving each release line its own registration, so they stop sharing, is a larger
    change to how a project names its marketplace, and is left for its own decision.
  - **It names only this repository's checkouts,** not the machine's other projects.

## Alternatives considered

- **One marketplace name per release line** (`aplyca-v2-13`), so projects with different pins
  don't share a copy: the fix for the cause, but it renames `enabledPlugins` keys in every project
  and needs a migration on every upgrade. Left for its own decision.
- **A check in the project's own files,** which a project commits with its pin, so it works
  whichever release runs: a packaged project's settings carry no hooks, since the plugin wires them
  (decision 0016), and an instruction in `AGENTS.md` costs every session to follow by hand.
- **Flag the old pins in `adf-worktree-ls`:** helps only projects with the parallel-agents module,
  and only when someone lists the worktrees. The session-start report reaches every packaged
  session.
