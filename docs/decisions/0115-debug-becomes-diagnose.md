# 0115: `/adf:debug` becomes `/adf:diagnose`; no committed skill takes a Claude Code name

- **Status:** accepted
- **Date:** 2026-12-12

## Context

- **A committed install names its skills bare** (decision 0028): `/adf:review` is `/review` and
  `/adf:debug` was `/debug`. Claude Code has a hidden `/review`, another name for `/code-review`,
  and a bundled `/debug` skill that turns on debug logging and reads Claude Code's own log (#221).
- **In Claude Code 2.1.337 the project's skill wins.** In a headless session — the mode the desktop
  app drives — with project skills named `review` and `debug`, `/review` and `/debug` both ran the
  project's. Without them, `/review` ran `/code-review` and `/debug` read the debug log. The
  interactive terminal wasn't tested.
- **So the framework's skills work, and two of Claude Code's are lost in a committed install:**
  - **`/debug`:** Claude Code's skill can't be reached at all there.
  - **`/review`:** only the hidden name is lost. `/code-review` is still there, and the framework's
    review runs `/code-review` itself (decisions 0108, 0113).
- **The files every project commits name skills bare in both installs** (`AGENTS.md`,
  `.claude/rules/claude-code.md`), and a packaged project reads `/triage` as `/adf:triage`
  (`docs/SETUP.md` § Packaged install). A name that differs between the two installs would break
  that rule.

## Decision

- **The skill is renamed `diagnose` in both forms:** `/adf:diagnose` in a packaged project,
  `/diagnose` in a committed one. The `@adf:debugger` agent keeps its name.
- **`review` keeps its name.** What it shadows is a hidden alias, and the command behind it stays
  reachable.
- **A static check fails when a committed skill or workflow takes the name of a Claude Code command
  or bundled skill,** with `review` kept on purpose. The list is Claude Code 2.1.337's; a release
  that adds a name adds it to the list.
- **A skill name followed by a file extension isn't a skill** in the conversion between the two
  forms: `<this skill's base directory>/diagnose.md` stays a file name.

## Consequences

- **Positive:** a committed install keeps Claude Code's `/debug`, and a new framework skill can't
  take a Claude Code name without the static checks saying so.
- **Negative / cost:**
  - **Everyone retypes one command:** `/adf:debug` and `/debug` no longer exist after the upgrade.
  - **A project's own files that name `/debug` or `/adf:debug`** — its rules, `DEV-SETUP.md`, its
    notes — need the new name by hand; the upgrade updates only the framework's files.
  - **The list of Claude Code names is kept by hand,** so a name a later release adds goes unchecked
    until someone adds it.

## Alternatives considered

- **Rename only in the committed form,** as #221 proposed: it would break the rule that a packaged
  project reads a bare name with the `adf:` prefix.
- **Rename both skills:** frees `/review` too, but every packaged user retypes the framework's most
  used skill, for a hidden alias whose command stays reachable.
- **Keep both names and document them:** leaves Claude Code's `/debug` unreachable in every
  committed install.
