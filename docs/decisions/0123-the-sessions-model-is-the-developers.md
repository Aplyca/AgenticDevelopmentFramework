# 0123: The session's model is the developer's choice

- **Status:** accepted; amended by [0124](0124-rules-state-outcomes.md)
- **Date:** 2026-12-24
- **Supersedes:** [0012](0012-choose-the-model-by-the-work.md) for the session's model
- **Amends:** [0010](0010-model-aliases.md), [0055](0055-lean-context-and-acting-model-routing.md),
  [0062](0062-one-session-per-task-compact-at-the-gate.md), and
  [0097](0097-the-agent-goes-on-after-the-gate.md) — what each says about the session's model

## Context

Since 0012 the framework chose the session's model by the lane. `/adf:triage` named it on every task and
switched it in the desktop app, the approval gate switched it again, and `COST-MODEL.md` recommended one
for each skill.

- **It second-guessed the developer,** who picks the model in the app or with `/model`.
- **It aged with each release.** The advice chose between Sonnet and Opus only, though Claude Code
  offers Fable too.
- **It cost instructions in every session:** a column in the always-loaded lanes table, a line in each
  triage, and steps in four skills.

## Decision

- **The skeleton's `.claude/settings.json` sets no `"model"`.** The developer's own default holds. A team
  that wants one for everyone commits it.
- **No skill names a session model, switches it, or suggests a switch.** The gate offers only the
  compaction.
- **Effort still follows the lane.** `/adf:triage` fits it, since a change keeps the cache and doesn't
  replace the developer's model.
- **The agents, the two forked skills, and the `/deep-*` workflows keep their models.** Claude Code
  doesn't choose one when a definition names none: the agent runs on the session's model unless Claude
  passes another at spawn time. A workflow's script is fixed, so no one passes one. Removing them
  waits for an eval that compares the model used, the findings, and the cost.
- **`COST-MODEL.md` keeps the facts** — prices, the cache cost of a switch — and drops the advice.

## Consequences

- **Positive:** the developer's choice holds for the whole task, new models need no change here, and
  the always-loaded rule and the skills are shorter.
- **Negative / cost:** a team that relied on the project's Sonnet default can pay more. Claude Code's own
  default is Opus (0012), which costs twice as much per token.

## Alternatives considered

- **Remove every model setting, the agents' included.** Not yet: from an Opus session every reviewer
  could run on Opus, and from a Sonnet one `@adf:spec-analyzer` could lose the model it was given for
  judgment. Nothing measured says how well Claude chooses.
- **Keep `"model": "sonnet"` and drop only the advice.** It still chooses for the developer.
- **Add Fable to the advice.** The next release would age it again.
