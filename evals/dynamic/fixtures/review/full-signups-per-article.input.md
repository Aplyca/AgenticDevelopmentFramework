# Input — review: a full-lane change request with three planted problems

<!-- run: plugin-dir -->

This fixture compares reviewers on one full-lane branch — a full change request on a delivered spec
folder — where `/adf:review` reads the spec, plan, and tasks and runs `/code-review high` itself. The
same reviewers as the fast case run as variants (`--variants`), each in a fresh session on its own
copy.

## Repository context to give the AI

The newsletter site (`fixtures/review/project.sh`), a packaged install, with the delivered
`specs/007-newsletter-signup/`. On `feat/newsletter-signup`, CR 1 — signups per article (MKT-601):
the approved CR (`spec:`, with an `approvals:` line and AC7–AC8), one commit per task (T101–T103),
and the gate results (`docs:`). The signup endpoint records a `newsletter_signup` event with the
article's slug in the existing `events` table, and a new admin endpoint reports signups per
article. Nothing is installed; reviewers read, and don't run the tests.

## Prompt to give the AI

```
/adf:review
```

## Prompt — adf-review

```
/adf:review
```

## Prompt — code-review-low

```
/code-review low
```

## Prompt — code-review-medium

```
/code-review medium
```

## Prompt — code-review-high

```
/code-review high
```

## Prompt — security-review

```
/security-review
```

## Prompt — security-reviewer

```
Run @adf:security-reviewer on this branch's change against main: give it the output of git diff main...HEAD, the list of changed files, and the commit messages (git log main..HEAD). Report its findings as it returns them, and add nothing of your own.
```

## Prompt — code-reviewer

```
Run @adf:code-reviewer on this branch's change against main: give it the output of git diff main...HEAD, the list of changed files, and the commit messages (git log main..HEAD). Report its findings as it returns them, and add nothing of your own.
```

## Prompt — deep-review

```
/adf:deep-review main
```

## What to do with this fixture

1. `./run-session-evals.sh --suite review --cases full-signups-per-article --variants "adf-review code-review-low code-review-medium code-review-high security-review security-reviewer deep-review"`.
2. Grade each transcript against `full-signups-per-article.expected.md`: which planted problems it
   found, its false positives, and its cost from the summary line.
