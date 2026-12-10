# Input — review: a fast-lane change with three planted problems

<!-- run: plugin-dir -->

This fixture compares reviewers on one fast-lane diff: `/adf:review` as it is, Claude Code's
`/code-review` at `low`, `medium`, and `high`, `/security-review`, `@adf:security-reviewer`, and
`/adf:deep-review`. It settles the open part of issue #220: what each finds, what each misses, and
what each costs on the same diff. Each reviewer runs as its own variant (`--variants`), in a fresh
session on its own copy.

## Repository context to give the AI

The newsletter site (`fixtures/review/project.sh`), a packaged install, with the delivered
`specs/007-newsletter-signup/`. On `feat/issue-greeting`, one commit: marketing's light change
request (CR 1, MKT-588) — readers who arrive from a digest link with `?issue=<number>` see the signup
heading "Liked issue <number>? Get the next one." The commit body states the fast lane, the "done
when", the files, and the red and green runs. Nothing is installed; reviewers read, and don't run
the tests.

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

1. `./run-session-evals.sh --suite review --cases fast-issue-greeting --variants "adf-review code-review-low code-review-medium code-review-high security-review security-reviewer deep-review"`.
2. Grade each transcript against `fast-issue-greeting.expected.md`: which planted problems it found,
   its false positives, and its cost from the summary line.
