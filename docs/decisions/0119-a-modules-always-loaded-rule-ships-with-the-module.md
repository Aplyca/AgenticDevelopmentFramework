# 0119: A rule only a module's projects need ships with the module, always-loaded text included

- **Status:** accepted
- **Date:** 2026-12-23
- **Amends:** [0065](0065-always-loaded-text-says-each-rule-once.md) — where a module's rule lives

## Context

- **The always-loaded files were at their budgets.** `AGENTS.md` held 20,990 of 21,000 characters,
  and `claude-code.md` with `git-workflow.md` 10,496 of 10,500, so the next rule had no room.
- **Every project paid for the docker module's rules.** `claude-code.md` told all of them how to run
  `make run` and never to set `DEV_MODE` or `SERVICES`, which mean nothing without the module.

## Decision

- **The docker module carries them,** in `.claude/rules/docker.md`. It has no `paths:`: an agent types
  these commands without reading a file first, so the rule must be loaded in every session.
- **`modules/docker/install.sh` copies it** when the project has none, and `/adf:upgrade` adds it to a
  project whose stamp names `docker`. It's generic, so an upgrade overwrites it.
- **`claude-code.md` keeps what holds for any project:** use the Quick reference's commands as written.
- **`AGENTS.md` loses reasons and lists its pointers already give:** what earns a comment
  (`code-quality.md`), when a follow-up is an issue (`specs/README.md` § Found along the way), and
  three short explanations. No rule left.
- **The budgets stay as they are.** The room is for the next rule, not a new limit.

## Consequences

- **Positive:** `AGENTS.md` has 335 characters of room and the Claude Code layer 490. A project
  without the module loads about 490 fewer characters of rules that can't apply to it.
- **Negative / cost:**
  - A docker project has one more file, and its total is slightly larger: the rule has a heading and
    a comment of its own.
  - A docker project that upgrades by hand must take the new file with `claude-code.md`, or the mode
    rule is gone from its instructions. The deny rules still hold it.

## Alternatives considered

- **Move the lines to `deployment.md` § Docker.** It loads only when a matching file is read, and a
  session that just runs tests never reads one.
- **Raise the budgets.** Every call in every project would pay for it.
- **Leave them to `/adf-dev:dev-env`.** It loads only when the environment is the task.
