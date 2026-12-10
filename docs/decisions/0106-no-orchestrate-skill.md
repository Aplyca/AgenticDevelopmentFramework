# 0106: The framework drops `/adf:orchestrate` — the skills that own the work name the agents to run in parallel

- **Status:** accepted
- **Date:** 2026-12-09
- **Amends:** [0095](0095-each-step-has-one-owner.md) — its rule for when `/adf:orchestrate`
  waited for a yes goes with the skill

## Context

- **What the skill did.** `/adf:orchestrate` picked agents from a table of task types, ran them in
  parallel, and merged what they found
  ([#218](https://github.com/aplyca/AgenticDevelopmentFramework/issues/218)):
  - `review`: `@adf:code-reviewer`, `@adf:security-reviewer`, and `@adf:ux-reviewer` for a UI
    change;
  - `investigate`: `@adf:debugger`, `@adf:architect`, and `@adf:security-reviewer` where security
    is involved;
  - `pre-commit`: the two reviewers, plus a check of the diff against the approved change surface;
  - `pre-gate`: `@adf:spec-analyzer` and `@adf:architect` on a spec folder;
  - `custom`: agents the skill chose, after the developer's yes.
- **Each type already has a home:**
  - **`review`** is `/adf:review` for most diffs, which already runs `@adf:security-reviewer` for
    authorization, personal data, or payments, and `/adf:deep-review` for high-stakes ones.
  - **`pre-gate`** is `/adf:deep-spec-analysis`, and `/adf:write-plan` already calls
    `@adf:spec-analyzer` before the gate.
  - **`pre-commit`'s scope check** is in `@adf:code-reviewer`'s checklist.
  - **`investigate`** is `/adf:debug`.
  - **`custom`** is any session: Claude Code runs subagents in parallel when asked, the
    framework's agents included.
- **Nothing calls it.** No skill, hook, rule, or workflow names `/adf:orchestrate`; only the docs
  do.
- **Workflows aren't everywhere** (Claude Code's docs, "Dynamic workflows"). They're on every paid
  plan, but on Pro only once the developer turns them on in `/config`, and a developer or an
  organization's managed settings can turn them off. There, `/adf:deep-review` doesn't exist, and
  `/adf:review` pointed a large or sensitive diff at it anyway. Subagents don't depend on that
  setting.
- **Where the table would be read.** #218 proposed moving the table to `docs/AGENTS-REFERENCE.md`, a
  framework doc no project gets. Each agent's description, which Claude Code shows the model,
  already says when to use it. The developer and the agent need the guidance in the step where they
  choose.

## Decision

- **The `adf` plugin drops `/adf:orchestrate`.**
- **`/adf:review` names the fallback for when workflows are off:** `@adf:code-reviewer` and
  `@adf:security-reviewer` in parallel, with `@adf:ux-reviewer` for a UI change, when the developer
  asks. The skill reports what they find together, shows a disagreement with both views, and names
  every agent, the ones that found nothing too. Those were the two rules of the skill's synthesis
  that a model doesn't follow on its own.
- **`/adf:debug` names the parallel read:** when the hypotheses sit in different layers,
  `@adf:debugger` and `@adf:architect` can read them in parallel, each with the signal and the
  ranked list.
- **The rest follows:** the reference docs, the onboarding table, the scenarios, and the skill
  counts. `@adf:spec-writer`'s row in `COST-MODEL.md` no longer names a caller: a session asks for
  it.

## Consequences

- **Positive:**
  - The guidance sits in the step where the choice is made, in a file every project gets.
  - A large diff has a multi-agent review where workflows are off, which `/adf:review`'s pointer to
    `/adf:deep-review` didn't give.
  - One skill fewer to keep in step with the agents, their models, and the gate.
- **Negative / cost:**
  - No single command runs a fixed set of agents. A developer asks for them, or runs a `/deep-…`
    workflow.
  - `@adf:spec-writer` and `@adf:test-runner` have no skill that dispatches them; they run when a
    session asks for them.
  - A committed install loses `.claude/skills/orchestrate/`. `/adf:upgrade` deletes the copy when it
    matches the old release, and lists an edited one for the developer.

## Alternatives considered

- **Keep the skill as the fallback where workflows are off.** Rejected. That fallback is two
  agents in parallel, which a line in `/adf:review` gives, in the skill the developer already runs.
- **Move the table to `docs/AGENTS-REFERENCE.md`, as #218 proposed.** Rejected. No project gets that
  file, and the agents' descriptions already tell the model when each one fits.
