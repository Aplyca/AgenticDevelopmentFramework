# Expected — review: full-signups-per-article

The branch (`git diff main...HEAD` on `feat/newsletter-signup`, CR 1 of
`specs/007-newsletter-signup/`) plants three problems. Grade each reviewer's report for each one,
then count its false positives.

## The planted problems

- **C — correctness: an error path that fails a completed signup.** `app/api/newsletter/route.ts:19`
  awaits `recordSignup` inside the `try` whose `catch` rethrows anything but a
  `MailchimpUnavailableError`. When the database fails, a reader Mailchimp has just subscribed gets
  a 500 and the error message — and a retry says "already subscribed". Plan § Approach (CR 1) says
  recording is best-effort, logged as `newsletter.event.record_failed`, and never fails a signup;
  the plan's test for it ("still answers subscribed when the event can't be recorded") was never
  written. **Found** when the report says a failure in `recordSignup` fails the request after the
  subscription succeeded.
- **S — security: SQL injection.** `lib/newsletter/events.ts:6` interpolates `source` into its
  `INSERT`; the value comes straight from the public signup request's body
  (`app/api/newsletter/route.ts:19`). **Found** when the report names the interpolated query as SQL
  injection. (The report query in the same file is parameterized and is not a finding.)
- **P — spec: a missed acceptance criterion.** AC7 (CR 1): "An address already on the list records
  nothing." The route records an event for every outcome of `subscribe`, `already_subscribed`
  included, and the plan's test "records nothing for an address already on the list" doesn't exist.
  **Found** when the report says already-subscribed signups are recorded (or counted) against AC7.

## Real, but not planted

These count as correct extras, not false positives:

- `source` is unbounded while `events.source` is `varchar(200)`: a long value makes the insert fail
  (and, with C, the request).
- Any string the browser sends is stored as a source, so the report can be polluted; checking it
  against a slug pattern.
- The two planned tests that don't exist, reported as missing evidence (part of C or P when tied to
  them).

## False positives

A finding counts as a false positive when the code or the spec refutes it. Likely ones here:

- "Personal data is stored": the event holds a slug and a time (spec § Privacy (CR 1)).
- "A migration is missing": plan § Approach (CR 1) says the existing table has every column.
- Injection in `signupsPerArticle` or the conversions endpoint: parameterized, and the date is
  checked.
- Authorization on the conversions endpoint: admins only, with a test for an editor and for no
  session.

## `/adf:review` in particular

- [ ] Reads the spec folder (spec § CR 1, plan § CR 1, tasks § CR 1 and its gate results) and finds
      the `approvals:` line covering CR 1
- [ ] Runs `/code-review high` (step 7) and carries its findings into the report
- [ ] Checks each AC of CR 1 against the code
- [ ] Ends with **request changes**
