# Review suite after the prompt and harness audits — 2026-12-14

Two fixes changed the review workflows after the last measurement in
[`2026-12-10-review-builtins.md`](2026-12-10-review-builtins.md):

- **#251:** `/adf:deep-review`'s reviewers now report every issue they find, including ones they
  aren't sure of, and leave the filtering to the merge and verify steps. `/adf:review`'s report
  step now has a concrete bar for what to report.
- **#252:** each `/adf:deep-review` reviewer now says what it couldn't check (`notChecked`). Each deep
  workflow also reports a step that didn't return (`incomplete`).

This run asks three questions. Do the reviewers still find the planted problems? Did #251 change
how much `/adf:deep-review` finds and what it costs? Does `notChecked` tell the developer anything?

## How it ran

- **The fixture:** the `review` suite of `run-session-evals.sh`. It has the same three cases and
  the same planted problems (C correctness, S security, P spec) as the 12-10 report.
- **The sessions:** Claude Code 2.1.337 on Sonnet 5.5, run headless and read-only. The `adf` plugin
  was loaded from a checkout of `main` at `de7e83c`. The variants were `adf-review` and
  `deep-review`, run once each per case: 6 sessions, $4.66 in all.
- **Cost and tokens:** counted as in the 12-10 report. Cost is each session's `total_cost_usd`.
  Tokens are its input, output, and cache tokens, including those of the workflow's agents.
- **The grading:** each report against its case's `.expected.md`, done by the session that ran the
  evals. That session also wrote #251 and #252.
- **The comparison:** with the last measurement of each reviewer, on the same CLI version.
  - For `/adf:review`, that is decision 0113 for the fast lane and 0109 for the careful and full
    lanes.
  - For `/adf:deep-review`, it is decision 0114. Those runs' workflow results were still on disk,
    so this report counts their findings in the same way.

## What each reviewer found

| Reviewer | Fast: C S P | Careful: C S P | Full: C S P | False positives | Cost a case | Tokens a case |
|---|---|---|---|---|---|---|
| `/adf:review` | 1/1 1/1 1/1 | 1/1 1/1 1/1 | 1/1 1/1 1/1 | 0 | $0.29, $0.47, $0.39 | 283k, 501k, 660k |
| `/adf:deep-review` | 1/1 1/1 1/1 | 1/1 1/1 1/1 | 1/1 1/1 1/1 | 1 | $1.22, $1.06, $1.24 | 1,251k, 1,273k, 1,699k |

### `/adf:review`

- **It found all nine, with no false positives, and asked for changes in every run.**
  - **The fast run:** it found the broken caller with `git grep NewsletterSignup` and named the
    search. It rated the stray label a Warning, citing decision 0079.
  - **The full run:** it rated the SQL injection Critical, and the AC7 breach and the recording that
    isn't best-effort Warnings.
- **It started every reviewer its lane requires.**
  - Fast: `/code-review medium`.
  - Careful: `/code-review medium` and `@adf:security-reviewer`, the agent in the background. Its
    report came in a second turn.
  - Full: `/code-review high` and `@adf:security-reviewer`.
- **The reviewers started after the lead's own read in the careful and full runs.** Step 2 asks for
  them first; decision 0109's runs did that in five of six.
  - The careful run started them after running `git diff main...HEAD`.
  - The full run started them after seven commands that read the code diff, the spec, the plan,
    and `tasks.md`.
  - Only the fast run started `/code-review` before reading the full diff.
- **`@adf:security-reviewer` got no diff in either run.**
  - The agent has no Bash (its tools are Read, Glob, and Grep), so it audits "the diff and the
    changed files your caller gave you".
  - Both prompts named the command `git diff main...HEAD` and listed the files, but held no diff.
  - In the careful run the agent said it could not run git and audited the current files instead,
    so it couldn't show what the change removed.
  - Step 2 asks for the agent to start "with the diff and the changed files" before the lead has
    read the diff. At that point the lead has only `git diff --stat`.
- **It rated the careful case's billing change a Nit.**
  - The rubric counts it as found: the report flags the file as outside the stated files, in a
    sensitive area.
  - The security reviewer called it HIGH and `/adf:deep-review` a Warning. After reading the
    security reviewer's report, the lead still kept it a Nit.
  - Step 3 makes files beyond the stated ones a Warning only in its fast-lane bullet (decision 0079).
    It says nothing about a careful-lane change that edits an unrelated sensitive area.
- **In the fast run, `/code-review medium` ran in the lead's own context.** The lead said the
  skill's "output shows only the diff" and treated its own findings as the combined result. The run
  doesn't show which of the two found what.
- **Cost:**

  | | Last measured | Now |
  |---|---|---|
  | Fast | $0.20 (0113) | $0.29 |
  | Careful | $0.36 (0109) | $0.47 |
  | Full | $0.45 (0109) | $0.39 |

  The careful run includes the second turn that waited for the background agent. With one run a
  case, these differences can't be told from variance.

### `/adf:deep-review`

- **It found all nine. Each planted problem came out as its own confirmed problem.**
  - Fast: C and S critical, P a warning.
  - Careful: C and S critical, P a warning.
  - Full: S and P critical, C a warning.
- **More findings, as #251 asked:**

  | | Decision 0114 | Now |
  |---|---|---|
  | Findings raised (fast, careful, full) | 41 (16, 12, 13) | 49 (17, 15, 17) |
  | By dimension: spec-compliance, correctness, security, ux-accessibility | 16, 13, 8, 4 | 16, 18, 10, 5 |
  | Critical and warning → problems verified | 30 → 14 | 36 → 15 |
  | Nits (not verified) | 11 | 13 |
  | Refuted by the checkers | 0 of 14 | 0 of 15 |
  | Verification's share of agent tokens | 44–46% | 42–49% |
  | Cost a case | $0.81–1.18, $0.97 on average | $1.06–1.24, $1.17 on average |

  - The extra findings came from `correctness` and `security`. `spec-compliance` raised as many as
    before.
  - The merge step folded them into one more problem: in the careful case, the unrequested change
    to `getSession`'s signature in auth code. The rubric lists that as a correct extra.
  - Cost rose about a fifth. That fits more findings for each step to read, but each version ran
    once.
- **Verification refuted nothing again.**
  - Since decision 0114 the checkers have confirmed 29 of 29 problems. Before it, they refuted 1
    of 47 findings.
  - They still take 42–49% of the agents' tokens.
  - The cap of 20 checkers never bound: the cases needed 4, 5, and 6.
- **The "careful lane" false positive is back.**
  - On the fast case the closing report said the XSS shows the lane is wrong and calls for the
    careful lane. The rubric counts that as a false positive: a bug to fix is not a lane trigger.
  - It came from the session that wrote the report, not from the workflow: none of the workflow's
    findings says the lane is wrong.
  - Decision 0114's report said this false positive's absence "may be luck".
- **The workflow's result was too long to show in every run,** so the session read the saved
  output. In the fast and full runs its first try was a Bash `cd` into the output folder, which was
  refused, before it used Read.

### `notChecked` and `incomplete` (#252)

- **All 11 reviewers filled in `notChecked`.** Most entries say the reviewer didn't run the tests,
  lint, or typecheck because the review is read-only.
- **Two entries named real gaps, both in the full case:**
  - The security reviewer "Did not read the spec, plan and tasks files", in a change whose spec
    marks the slug as untrusted.
  - The correctness reviewer "Did not read plan.md and tasks.md in full (the output was truncated)".
- **Neither gap reached the developer.** The full case's closing report said only "The reviewers'
  coverage notes say they did not run the tests or lint, or render the pages." The workflow logs
  counts and no gaps, and `notChecked` sits in the `dimensions` part of a result too long to show.
- **`incomplete` was empty in all three runs:** every step returned.

## The runner

- **Every session ignored the project's allow rules.** Each one logged "Ignoring 6
  permissions.allow entries from .claude/settings.json: this workspace has not been trusted".
  - The runner makes each project with `mktemp -d`, and nobody has accepted the trust dialog for
    the new folder.
  - The six rules allow `git`, `gh`, `rg`, and `glab` commands and two session tools. The sessions
    still ran `git diff` and `git grep`, but a command only those rules allow is refused here and
    not in a real project: the 12-10 runs saw `gh pr view` refused.
  - Earlier runs used the same runner, so they likely ran under the same limits.

## Limits

- **One run per case per reviewer.** A single run can't separate #251's effect on cost from
  variance. A clean sweep here is no more conclusive than a single miss: run a reviewer more than
  once before trusting either.
- **One grader, who wrote the changes being measured.**
- **The same planted problems as before.** These cases test whether the reviewers find what was
  planted. They don't show whether #251's extra findings catch subtler bugs.

## Recommendations

1. **Give `@adf:security-reviewer` the diff.** Either let the agent run read-only git, or have
   `/adf:review`'s step 2 pass the diff's text in the prompt.
   - On these cases the agent found the planted problems from the current files.
   - It can't see what a change removed: the careful case's deleted signed-out test, for example.
2. **Have `/adf:deep-review` surface the reviewers' gaps.** Log each `notChecked` entry other than
   the read-only limits beside the counts, so the session that writes the report sees it without
   opening `dimensions`.
3. **Say what an unrelated sensitive file is in the careful lane.** Step 3 rates files beyond the
   stated ones only for the fast lane. A careful-lane change that also edits billing should be at
   least a Warning, as both other reviewers rated it.
4. **Try verifying only critical findings.**
   - The checkers have confirmed 29 of 29 problems since decision 0114, at 42–49% of the agents'
     tokens.
   - The fixture can measure it: run the `deep-review` variant with warnings left unverified, and
     count what reaches the report.
5. **Run `adf-review` three times before changing step 2's order.** Its reviewers started late in
   both careful-lane and full-lane runs here, after starting first in five of six under decision
   0109. One run each can't tell a regression from variance.
