# 0108: `/adf:review` checks correctness, with Claude Code's `/code-review` in the careful and full lanes

- **Status:** accepted; amended by [0109](0109-review-starts-its-reviewers-first.md) (`/adf:review` starts its reviewers before its own read; `/code-review` doesn't verify its findings at `low`–`high`); amended by [0113](0113-code-review-in-the-fast-lane.md) (`/code-review medium` in the fast lane too)
- **Date:** 2026-12-10

## Context

- **`/adf:review` had no correctness step.** It checked the lane, the change surface, the spec or
  request, the constitution, conventions, security, UX, the evidence, and the docs. Nothing in it
  looked for logic errors, unhandled edge cases, or regressions in the callers of changed code.
  Only `@adf:code-reviewer`, which `/adf:review` doesn't run, and `/adf:deep-review`'s correctness
  dimension did.
- **Claude Code ships `/code-review`.** It reviews a diff or a branch for correctness bugs, at an
  effort level from `low` to `max`, and verifies its findings before it reports them. Unlike
  `/ship` and `/steward`, a skill can run it. Its description sets three traps for a caller:
  - without a level, it reuses the level the developer typed last;
  - `--max-findings` stays set for the developer after the run;
  - `max` and `ultra` are for when someone explicitly asks, and `ultra` is a billed cloud review
    only the developer starts.
- **Issue #220 proposed more:** hand all bug and security hunting to `/code-review` and
  `/security-review`, swap `@adf:security-reviewer` for the latter, and trim `/adf:deep-review`. It
  left the cost of each, and what each finds that the other misses, to be measured first.

## Decision

- **`/adf:review` gains step 7, Correctness:** logic errors, the edge cases the spec or request
  names, error paths, guards at boundaries, race conditions, and regressions in callers.
- **In the careful and full lanes, in Claude Code, `/code-review` does it:** `medium` in the careful
  lane, `high` in the full lane, with the branch as its target. Its findings join the report: a bug
  the change adds is Critical or Warning by its impact, one that was already there goes outside the
  diff, and a nit stays a nit.
- **The call always passes the level and nothing else:** no `--max-findings`, `--fix`, or
  `--comment`, and never `max` or `ultra`.
- **The fast lane, and any tool without `/code-review`, read for correctness inline,** following each
  changed function to its callers. The fast lane's review stays one pass in the conversation.
- **Everything else stays as it was:** `@adf:security-reviewer` for authorization, personal data,
  and payments; `/adf:deep-review`'s dimensions; the reviewer agents.

## Consequences

- **Positive:** every lane now checks correctness, and the two lanes that touch risk get a reviewer
  that verifies its findings, without the framework keeping that machinery itself.
- **Negative / cost:**
  - **The careful and full lanes pay for an extra review.** `/code-review` runs reviewers of its
    own; what `medium` and `high` cost on a typical diff isn't measured yet.
  - **The framework depends on a Claude Code built-in** whose flags and levels can change. The
    inline read is the fallback when it's missing or fails.
  - **Two reviews of the same diff can overlap:** a security bug `/code-review` reports and
    step 9 finds again is one finding in the report.

## Alternatives considered

- **Issue #220 as proposed:** `/code-review` in every lane (`low` in the fast lane), `/security-review`
  in place of `@adf:security-reviewer`, and `/adf:deep-review` without its correctness and security
  dimensions. Not yet: nobody has measured what each costs or what each misses on the same diff.
  `@adf:security-reviewer` carries checks a generic review won't make: access broadened only by a
  decision in the spec, and a new dependency named with its audit or listed as not checked. And a
  workflow script calls agents, not slash commands, so `/adf:deep-review` may not be able to run
  `/code-review` at all. A dynamic eval on the newsletter fixture, with a planted correctness bug,
  security bug, and spec violation, is to settle it.
- **Run `@adf:code-reviewer` from `/adf:review`:** it would add a correctness pass the framework
  maintains itself, in a fresh context, with no verification step.
- **`--fix`:** it would edit the working tree before the developer sees the report, and the fix
  belongs to the task's commit.
