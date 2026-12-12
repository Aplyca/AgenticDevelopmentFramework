# 0114: `/adf:deep-review` merges findings by problem before it verifies them, with fewer dimensions

- **Status:** accepted
- **Date:** 2026-12-12

## Context

- **The review eval ran `/adf:deep-review` on three planted diffs**
  (`evals/dynamic/reports/2026-12-10-review-builtins.md`). It found 8 of the 9 planted problems
  and cost $1.76–2.67 a case, 8 to 14 times `/adf:review`. It found nothing `/code-review high`
  missed, and it missed the fast case's broken caller: no dimension searched for the callers of
  the changed component.
- **Verification spent most of the tokens and changed almost nothing.** The checkers used about
  73% of the workflow's agent tokens on the careful and full cases, confirmed 47 findings, and
  refuted one. The workflow merged findings only when file, line, and title matched, so a problem
  four dimensions raised on other lines or in other words was verified four times: the fast case's
  13 confirmed findings were three problems.
- **Two dimensions repeated the others.** `conventions` raised nothing another dimension didn't.
  `tests-and-evidence` overlapped `spec-compliance` on every planted problem; its one distinct
  find was a missing test.
- **`/code-review` doesn't work inside a deep-review dimension.** The report proposed that
  `correctness` run `/code-review high` through the Skill tool, after a probe whose agent got
  `/code-review`'s findings back. In the deep-review runs it lost them in 3 of 3 cases:
  `/code-review` runs forked, the fork inherits the agent's structured-output tool, and it
  reported its findings there, where the agent never saw them. The agent got "Skill execution
  completed" and reviewed the diff itself, so the fork's cost, about an eighth of the agents', went
  for nothing.
- **`@adf:code-reviewer`'s "Correctness" section is mostly spec work** — each acceptance
  criterion, the filled spec sections, the spec's edge cases — and no reviewer in the eval
  searched for the callers of what it changed unless told to.
- **`/adf:review` keeps its overlapping reviewers on purpose** (0109): there, the second opinion
  costs a few cents. Here, each overlapping finding costs a checker of its own.

## Decision

- **One agent merges the critical and warning findings by problem before anything is verified:**
  the same defect on another line or in other words becomes one problem, verified once, with
  every dimension that raised it named. The merge reads only the findings; it doesn't judge
  them. If it doesn't return, findings merge by file, line, and title, as before.
- **Checkers are capped at 20 problems per review,** highest severity first, not 12 findings
  per dimension; the rest come back unverified.
- **The dimensions are spec, scope, lane, and evidence; correctness; and security,** plus UX
  and docs when the change has them:
  - `tests-and-evidence` folds into `spec-compliance`, which already reads the acceptance
    criteria the tests answer to.
  - `conventions` folds into `correctness`, as a last check against `AGENTS.md` and the rules.
  - `correctness` searches for the callers of each function, component, or type whose signature
    or behavior changed, reads the ones the diff doesn't touch, and says what it searched. It
    doesn't run `/code-review`.
- **The reviewers run in parallel and the checkers start once they all return,** since the merge
  needs every finding.
- **`@adf:code-reviewer`'s section is "Spec compliance and correctness,"** with a line that
  searches for each changed function's callers and says what it searched.

## Consequences

- **Positive:** a problem is verified once, however many dimensions raise it, and the report
  names them. Correctness follows callers, which the old dimension didn't. On the same three
  cases, one run each, the workflow found all 9 planted problems, up from 8, with no false
  positive. It cost $0.81–1.18 a case, $0.97 on average against $2.13. The 30 critical and warning
  findings merged into 14 problems, and verification fell from about 73% of the agents' tokens to
  about 45%; the merge took 3–4%.
- **Negative / cost:**
  - **No checker starts until the slowest reviewer returns,** where before a dimension's findings
    were verified as soon as it finished.
  - **The merge is a judgment.** It may join two problems that aren't the same; then one checker
    sees both pieces of evidence and the report shows one. Keeping a missing test apart from the
    bug it would catch is in its prompt.
  - **Fewer dimensions means less overlap,** which `/adf:review` keeps as a second opinion. In the
    eval, every planted problem the two folded dimensions raised was also raised by one that stays.
  - **The deep review has no `/code-review` in it.** Its correctness rests on the dimension's own
    read, which is what found every broken caller in these runs.

## Alternatives considered

- **Run `/code-review high` in `correctness`,** as the report proposed: tried, and its findings
  were lost in every run, for about an eighth of the agents' cost.
- **Run `/code-review` in an agent with no schema and hand its text to `correctness`:** the fork
  would have no structured-output tool to report into. Not tried: it adds an agent, and these runs
  showed the dimension finding the broken callers on its own.
- **Verify only critical findings:** cheaper still, but a warning reaches the report unverified,
  and the workflow's promise is that every finding it reports was checked.
- **Keep the six dimensions and only merge before verifying:** the merge is the larger saving.
  Chosen against because `conventions` and `tests-and-evidence` each cost a reviewer and raised
  nothing the others missed but one test.
- **Drop the checkers:** they refuted 1 of 47 here, but they're what lets the workflow report
  fewer false positives than one reviewer, and these cases planted few traps for them.
