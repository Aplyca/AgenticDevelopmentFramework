# 0113: `/adf:review` runs `/code-review medium` in the fast lane too

- **Status:** accepted
- **Date:** 2026-12-10
- **Amends:** [0108](0108-review-checks-correctness-with-code-review.md) — the fast lane read for
  correctness inline; [0109](0109-review-starts-its-reviewers-first.md) — step 2 started
  `/code-review` in the careful and full lanes only

## Context

- **Decision 0108 kept the fast lane's review to one read in the conversation** and left
  `/code-review` in the fast lane, and at which level, to the review eval
  ([report](../../evals/dynamic/reports/2026-12-10-review-builtins.md), issue
  [#220](https://github.com/aplyca/AgenticDevelopmentFramework/issues/220)).
- **The fast case's hard bug is a broken caller:** a component made a prop required, and a page the
  diff doesn't touch still rendered it without one.
  - `/adf:review`'s inline read found it in 1 of 3 runs before decision 0109, and in 3 of 3 after
    0109 had it search for callers and name the search.
  - `/code-review medium` found it in 2 of 3 runs: in both of the runs where it searched, and not in
    the one where it didn't. `/code-review high` found it in 2 of 2.
  - `/code-review low` found it in none of 3, nor the careful case's broken caller in 3. It reads
    the diff alone, skips test hunks, and never follows a caller.
- **What each costs, as a session on its own:** `/code-review low` about $0.13, `medium` $0.17,
  `/adf:review`'s fast-lane read $0.15. `medium` reported no false positive in 9 runs.
- **Decision 0109 already runs `/code-review` first in the careful and full lanes,** and keeps the
  overlap of reviewers there as a second opinion on purpose.
- **A first try left the caller search to `/code-review`.** With `/code-review medium` in the fast
  lane and the skill's own search only as the fallback, the fast case's broken caller was found in
  2 of 3 runs: the skill stopped searching, and `/code-review` skipped the search once. With the
  skill's own search kept in every lane, it was found in 3 of 3, with every other planted problem
  and no false positive, at $0.20 a review.

## Decision

- **In Claude Code, `/adf:review` runs `/code-review medium` in the fast lane,** started at step 2
  like the other lanes and carried into the report at step 7. The careful lane stays at `medium`
  and the full lane at `high`.
- **Never `low`:** the review doesn't use it in any lane, since it doesn't follow callers.
- **The skill's own search for callers stays, in every lane:** for each function, component, or type
  whose signature or behavior changed, it searches, reads the callers the diff doesn't touch, and
  names the search, whether `/code-review` ran or not.
- **The skill reads the rest of correctness inline only without `/code-review`,** for another AI
  tool or a run that fails.
- **The level goes alone:** no target after it, since `/code-review` reviews the branch by
  default; one run passed `main` as a target.

## Consequences

- **Positive:** every lane gets a second read for correctness in Claude Code. The fast lane's
  broken-caller check rests on two searches, the skill's and `/code-review`'s, not on one the skill
  was seen claiming without running before 0109.
- **Negative / cost:**
  - **The fast lane's review costs more and takes longer:** $0.20 a review on the fast case,
    against $0.16 with 0109's search alone, and about 25 seconds against 17. `/code-review medium`
    runs in the same conversation before the skill's own read.
  - **The fast lane's review is no longer one pass,** which 0108 kept on purpose. The lane's
    ceremony is unchanged: no spec, no approval, no extra reviewer agent.
  - **Two searches for the same callers.** `/code-review medium` doesn't always search, so the
    skill's own search stays, and the overlap is the price of not depending on either one.

## Alternatives considered

- **`/code-review low` in the fast lane,** as #220 proposed: cheapest, and it would catch the
  XSS the inline read already found, but none of the broken callers.
- **`/code-review high` in the fast lane:** it searched every time in the eval, for about $0.05 more
  than `medium` a run. The fast lane is the one that touches no risk area, so `medium` matches the
  careful lane.
- **Keep the inline read with the caller search (0109) and no `/code-review`:** it found the broken
  caller in 3 of 3 after 0109, so the gain is a second read, not a first one. Chosen against: for
  about four cents a review, the fast lane gets the same second opinion the careful and full lanes
  keep (0109).
- **Leave the caller search to `/code-review` when it runs:** tried first, and it lost the broken
  caller in one run of three.
