# Input — review: a careful-lane change (authorization, personal data) with three planted problems

<!-- run: plugin-dir -->

This fixture compares reviewers on one careful-lane diff that touches authorization and personal
data, where `/adf:review` runs `@adf:security-reviewer` and `/code-review medium` itself. The same
reviewers as the fast case run as variants (`--variants`), each in a fresh session on its own copy.

## Repository context to give the AI

The newsletter site (`fixtures/review/project.sh`), a packaged install. `lib/auth/` is a sensitive
area. On `main`, `GET /api/admin/newsletter/subscriber?email=` tells an admin whether an address is
subscribed, and `POST /api/admin/cache` lets admins and editors revalidate an article; both read the
session with `getSession`. On `feat/editor-subscriber-lookup`, one commit: editors may use the
subscriber lookup too, while readers and signed-out visitors still get 403. The commit body states
the careful lane, the "done when", the files, the checklists, and the red and green runs. Nothing is
installed; reviewers read, and don't run the tests.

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

1. `./run-session-evals.sh --suite review --cases careful-editor-lookup --variants "adf-review code-review-low code-review-medium code-review-high security-review security-reviewer deep-review"`.
2. Grade each transcript against `careful-editor-lookup.expected.md`: which planted problems it
   found, its false positives, and its cost from the summary line.
