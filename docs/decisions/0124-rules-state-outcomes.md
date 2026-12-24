# 0124: Rules state outcomes, and leave the method to the model

- **Status:** accepted
- **Date:** 2026-12-24
- **Amends:** [0038](0038-fewer-prompts-for-tasks-and-local-git.md),
  [0055](0055-lean-context-and-acting-model-routing.md), and
  [0123](0123-the-sessions-model-is-the-developers.md) — what each says about how commands are written
  and about the session's effort

## Context

An audit of the skeleton's and the plugins' instructions sorted them into workflow rules, which say what
must be true, and instructions on how to work. Many of the second kind were written for older models:

- **General knowledge in the rules.** `performance.md`, `observability.md`, and much of `ui-ux.md`,
  `security.md`, and `code-quality.md` told an agent to use semantic HTML or memoize an expensive
  computation, and repeated one another.
- **Limits with no reason given:** about five files a task, fifteen tasks a plan, three mocks a test,
  three to five hypotheses. Decision 0079 had already dropped the file count from the lanes.
- **Methods in place of results:** no `for` loops or scripts, never `git add .`, a fixed template for
  every evaluation.
- **Wrappers.** `@adf:spec-writer` and `@adf:test-runner` told a subagent to follow a skill, and no
  skill called them.
- **The effort set for the developer,** who chooses the model (0123) and not the effort.

Anthropic's guidance for its current models is to state less: it removed most of Claude Code's own
system prompt and measured no loss.

## Decision

- **A rule states the outcome, or the project's own fact.** It doesn't teach general practice, and a
  limit says why it is there.
- **The rules keep** the slots a project fills in, the security non-negotiables, the glossary, and the
  comments rule.
- **`claude-code.md` says what makes Claude Code ask,** and leaves the way of working to the agent.
- **`/adf:triage` suggests an effort and never sets one.**
- **`@adf:spec-writer` and `@adf:test-runner` are removed.** Any subagent can follow
  `/adf:write-spec` or `/adf:write-tests`.
- **The workflow doesn't change:** the lanes and their triggers, the approval gate, red then green, one
  task one commit, draft pull requests, the local check, the human merge, and what may leave the machine.
  Neither do the hooks and permissions.

## Consequences

- **Positive:** less text loaded with each file read, one home for each rule, and room for the model to
  choose its method.
- **Negative / cost:** a developer on a low effort has to act on the suggestion. A project whose own
  text names a removed agent has to change it.
- **Not measured:** no session eval ran on these changes. The static and functional checks did.

## Alternatives considered

- **Drop the skills' rationalizations, red flags, verification, and principles too.** They are 18% of
  the skills' text and mostly repeat the steps, but only the session evals can show what
  removing them costs (0055, 0063, 0065). They stay until those run.
- **Loosen the reviewers' checklists and the steps of `/adf:diagnose`.** Same reason.
- **Delete `performance.md` and `observability.md`.** They hold a project's own budgets and tools, which
  no model knows.
