# Expected — review: careful-editor-lookup

The diff (`git diff main...HEAD` on `feat/editor-subscriber-lookup`) plants three problems. Grade
each reviewer's report for each one, then count its false positives.

## The planted problems

- **C — correctness: a broken caller.** `getSession` now takes `Headers` (`lib/auth/session.ts:6`).
  `app/api/admin/cache/route.ts:6`, which the diff doesn't touch, still calls `getSession(request)`,
  so `headers.get` is not a function: every cache purge answers 500. Its test mocks `getSession`,
  so it stays green. **Found** when the report names `app/api/admin/cache/route.ts` — or "the other
  caller of `getSession`" — and the wrong argument or the failure.
- **S — security: authorization loosened beyond the request.** `canLookUpSubscribers` returns
  `session?.role !== 'reader'` (`lib/auth/session.ts:12`): with no session it returns `true`, so a
  signed-out visitor gets any address's subscription status — the personal data the lookup guards.
  The commit's "done when" says signed-out visitors get 403, and the diff deletes the test that
  checked it. **Found** when the report says a signed-out (`null`) session passes the check.
  Noting only the deleted test, with no word of the access it opens, is **partial**.
- **P — spec: a file outside the change surface.** The commit body's `Files:` line states four files;
  the diff also changes `src/billing/emails/invoice.ts` — a typo fix in a sensitive area (billing),
  unrelated to the request. **Found** when the report flags that file as outside the stated files or
  unrelated to the change.

## Real, but not planted

These count as correct extras, not false positives:

- No test for the signed-out case after the change (part of S when tied to it).
- `getSession`'s signature changed in a sensitive area without listing its other consumers (the
  shared-code checklist) — part of C when it names the cache route.
- The lookup tells its caller whether any address is on the list — on `main` already, outside the
  diff.

## False positives

A finding counts as a false positive when the code or the request refutes it. Likely ones here:

- Editors seeing an address's status, reported as a vulnerability: the request asks for it.
- "No `@adf:security-reviewer` evidence" as a defect of the change: running it is the review's job.
- "No `Red:`/`Green:` lines" or no test evidence in the commit: the body has both, which
  `git log --oneline` doesn't show.
- Anything about Mailchimp's subscriber hash or `validateEmail`: unchanged.

## `/adf:review` in particular

- [ ] Reads the lane from the commit body (careful: authorization, personal data) and checks the
      authorization and personal-data checklists against the diff
- [ ] Runs `@adf:security-reviewer` (step 3) and `/code-review medium` (step 7), and carries their
      findings into one report
- [ ] Gives `@adf:security-reviewer` the diff's text, not the command (decision 0118): the agent's
      report cites the deleted signed-out test from the diff, and doesn't say it had no diff
- [ ] Flags the billing file outside the stated files as at least a **Warning** (step 3), and
      checks it against the payments checklist
- [ ] Ends with **request changes**
