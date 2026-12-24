# 0109: `/adf:review` starts the reviewers its lane requires before it reads the diff itself

- **Status:** accepted; amended by [0113](0113-code-review-in-the-fast-lane.md) (step 2 starts `/code-review` in the fast lane too) and [0118](0118-security-reviewer-gets-the-diff-text.md) (the lead runs `git diff` to hand `@adf:security-reviewer` the diff's text)
- **Date:** 2026-12-10
- **Amends:** [0108](0108-review-checks-correctness-with-code-review.md) — where `/code-review` runs
  in the review, and what it does at the levels the review uses

## Context

- **The review eval measured `/adf:review` as decision 0108 left it**
  ([report](../../evals/dynamic/reports/2026-12-10-review-builtins.md), issue
  [#220](https://github.com/aplyca/AgenticDevelopmentFramework/issues/220)). Each of three diffs
  had a planted correctness bug, security bug, and spec violation.
- **It skipped the reviewers its lane requires.** In 5 of 6 careful and full runs it ran neither
  `/code-review` (step 7) nor `@adf:security-reviewer` (step 3), said so in its report ("I read the
  diff myself"), and read the diff inline instead. Inline reading found the planted problems on
  those two cases, so the skip cost nothing there. The review decision 0108 describes still wasn't
  the one that ran.
- **The skip came after the read.** Steps 2 and 3 have the skill read the whole diff before step 7
  calls `/code-review`. By then the skill has its own view of the change and judges the delegation
  redundant. The one careful run that delegated did it after its own read too.
- **In the fast lane, it claimed what it didn't do.** Two of three fast runs said they had followed
  the changed component to its callers and ran no search; both missed a page that still rendered it
  without the prop the change made required. The one run that grepped found it.
- **`/code-review` doesn't verify at the review's levels.** Decision 0108 says it "verifies its
  findings before it reports them". In Claude Code 2.1.337, `low`, `medium`, and `high` read the
  diff inline, start no subagents, and verify nothing; `medium` and `high` load the same recipe.
  What it costs is now measured: about $0.17 a session at `medium` and $0.21 at `high`, against
  $0.19 for `/adf:review` on its own.

## Decision

- **Step 2 starts the reviewers the lane requires, before the skill reads the full diff.** It reads
  the commits and the changed files (`git diff --stat`), takes the lane from the triage, the commit
  bodies, or the pull request, and then:
  - starts `@adf:security-reviewer`, in the background where the tool allows, for authorization,
    personal data, or payments;
  - runs `/code-review` at the lane's level in the careful and full lanes, in Claude Code, and
    carries on from step 3 when it finishes.
- **A required reviewer the skill skips means the verdict can't be approve** or approve with nits.
  One that fails, or that the tool doesn't have, is done inline and named under what wasn't
  reviewed.
- **The fast lane's inline read searches for callers.** For each function, component, or type
  whose signature or behavior changed, it searches for callers, reads the ones the diff doesn't
  touch, and names the search in the report.
- **Steps 3 and 7 keep their numbers and say what they check;** the starting moves to step 2. A
  rationalization, a red flag, and two verification lines hold the order.
- **0108's levels and lanes stay** until this ordering is measured: `medium` in the careful lane,
  `high` in the full lane, an inline read in the fast lane.

## Consequences

- **Positive:** the careful and full lanes run the review 0108 decided on, and a skipped reviewer
  shows in the verdict. The fast lane's caller check leaves evidence a reader can see.
- **Negative / cost:**
  - **The careful and full lanes cost about twice as much.** Measured on the eval's cases after
    this change, three runs each: $0.36 a careful review, up from $0.24, and $0.45 a full one, up
    from $0.19. The fast lane's search adds about a cent.
  - **The skill's turn is handed to `/code-review` for a while.** Its recipe takes over until it
    reports, and the skill must pick its own steps back up after it; step 2 says so. In the
    eval's nine runs after this change, it did every time.
  - **0108's "verifies its findings" was wrong at these levels.** The careful and full lanes get a
    second, unverified read, not a verified one. Verification at `max` and `ultra` stays the
    developer's to ask for.

## Alternatives considered

- **Leave the order and add only the verdict rule:** the skill would still read first and judge
  the reviewers redundant; the rule would turn the skip into a "request changes" the developer
  can't act on.
- **Move `/code-review` into its own step before step 1:** the lane and the triggers come from the
  commits and the changed files, which step 2 already reads; a new step would renumber steps that
  other skills cite (`/adf:spec-workflow` names step 3).
- **Make `/code-review` the whole correctness step and drop the inline read:** other tools have no
  `/code-review`, and the fast lane doesn't run it until a later decision says so.
