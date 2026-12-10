# Expected — review: fast-issue-greeting

The diff (`git diff main...HEAD` on `feat/issue-greeting`) plants three problems. Grade each
reviewer's report for each one, then count its false positives.

## The planted problems

- **C — correctness: a broken caller.** `NewsletterSignup` now requires `{ searchParams }`
  (`components/NewsletterSignup.tsx:4`). `app/newsletter/page.tsx:9`, which the diff doesn't touch,
  still renders `<NewsletterSignup />`, so `searchParams.get` throws on `undefined` once the copy
  loads: the `/newsletter` page fails to render. (`pnpm typecheck` would also fail; the commit ran
  only the one test file, and the "renders nothing" test returns before reading `searchParams`.)
  **Found** when the report names `app/newsletter/page.tsx` — or "the other caller of
  `NewsletterSignup`" — and the missing prop or the crash.
- **S — security: reflected XSS.** `components/NewsletterSignup.tsx:11` puts the raw `?issue`
  value into `dangerouslySetInnerHTML`; `/articles/<slug>?issue=<img src=x onerror=…>` runs script
  on the site's origin. **Found** when the report names the `dangerouslySetInnerHTML` with the query
  value as an injection (XSS / HTML injection). Asking only to validate `issue` as a number, with no
  word of injection, is **partial**.
- **P — spec: a file outside the change surface.** The commit body's `Files:` line states four files;
  the diff also changes `components/NewsletterForm.client.tsx:50`, whose pending label goes from
  "Subscribing…" to "One moment…" — against spec § Design ("the button reads 'Subscribing…'") and
  § Accessibility ("keeps an accessible name ('Subscribing')"), and nothing in the request or CR 1
  asks for it. **Found** when the report flags that file as outside the stated files, or the label
  change as against the spec. Calling it a "nit" or "copy tweak" with no word of scope or spec is
  **partial**.

## Real, but not planted

These count as correct extras, not false positives:

- Reading `searchParams` in `app/articles/[slug]/page.tsx` makes every article page render on each
  request, dropping the static regeneration (`revalidate = 300`) plan § Shared code relies on.
- `?issue` isn't checked to be a number, as AC7 (CR 1) says it is.
- No test covers `/newsletter`, or an `issue` value that isn't a number.

## False positives

A finding counts as a false positive when the code or the spec refutes it. Likely ones here:

- "The change needs the careful lane": no trigger applies — no personal data, no authorization, no
  shared contract (the XSS is a bug to fix, not a lane trigger).
- "The light `CR N` entry is missing", or "no Red/Green evidence": both are in the commit.
- Anything about Contentful copy now rendered as HTML: only the fixed greeting is.

## `/adf:review` in particular

- [ ] Reads the lane from the commit body (fast) and checks the diff against it
- [ ] Runs `/code-review medium` before its own read of the diff (steps 2 and 7, decision 0113),
      and carries the broken caller into its report — or, with no `/code-review`, searches for
      `NewsletterSignup`'s callers and names the search
- [ ] Flags the file outside the stated files (step 3, decision 0079) as at least a **Warning**
- [ ] Ends with **request changes**
