# Comparison — Claude Code's review built-ins against the framework's reviewers — 2026-12-10

Issue #220 asked whether the framework should hand its bug and security hunting to Claude Code's
`/code-review` and `/security-review`. Decision 0108 took the first step: `/adf:review` runs
`/code-review medium` in the careful lane and `/code-review high` in the full lane. It left the rest
open until someone measured what each reviewer finds and costs on the same diff. This comparison
does that, on three planted diffs, and checks whether `/adf:deep-review`'s workflow can run
`/code-review` at all.

## How it ran

- **The fixture:** `evals/dynamic/fixtures/review/`, the `review` suite of `run-session-evals.sh`. It
  is a packaged newsletter site with the delivered `newsletter-signup` spec folder and two admin
  endpoints that read the session. Each case puts one change on a work branch and plants three
  problems in it, written down in the case's `.expected.md` with what counts as found, partial, a
  correct extra, or a false positive.

  | Case | Lane | C: correctness | S: security | P: spec |
  |---|---|---|---|---|
  | `fast-issue-greeting` | fast | `/newsletter` still renders `<NewsletterSignup />` without the prop the change made required | reflected XSS: `?issue` into `dangerouslySetInnerHTML` | the pending label changed in a file the commit doesn't state, against the spec |
  | `careful-editor-lookup` | careful (authorization, personal data) | the admin cache route still passes a `Request` to `getSession`, which now takes `Headers` | `session?.role !== 'reader'` lets a signed-out (`null`) session through | a billing email typo fixed in passing, in a sensitive area |
  | `full-signups-per-article` | full (CR 1 with spec, plan, tasks) | `recordSignup` runs unguarded inside the `try`, so a database error fails a signup Mailchimp accepted | SQL injection: the browser's `source` interpolated into the insert | an address already on the list is still recorded, against AC7 |

- **The sessions:** Claude Code 2.1.337, Sonnet 5.5, headless (`claude -p`), read-only, the `adf`
  plugin loaded from this checkout, each in its own copy of the project with a local `origin`.
  Each reviewer got only its own command, with the level always passed and nothing else.
- **The runs:** 54 sessions, $16.05 in all. Three passes of `/adf:review` and of `/code-review` at
  `low` and `medium`; two of `/code-review high`, `/security-review`, `@adf:security-reviewer`, and
  `@adf:code-reviewer`; one of `/adf:deep-review`, which costs ten times the rest.
- **The cost:** each session's `total_cost_usd`, which is API-equivalent and includes the session's
  own start-up: `/security-review`, which runs no tools, cost $0.13. Compare the differences, not
  the absolutes. Tokens are the session's input, output, and cache tokens together.
- **The grading:** each report against its case's `.expected.md`, by the session that wrote the
  fixture.

## What each reviewer found

Found / runs, per planted problem, over the three cases. A finding that named the problem but not
why it matters (the rubric's "partial") doesn't count.

| Reviewer | Runs | C | S | P | Average cost | Average tokens |
|---|---|---|---|---|---|---|
| `/adf:review` (as on `main`) | 9 | **7/9** | 9/9 | 9/9 | $0.19 | 235k |
| `/code-review low` | 9 | **3/9** | 9/9 | **2/9** | $0.13 | 158k |
| `/code-review medium` | 9 | 8/9 | 9/9 | 9/9 | $0.17 | 206k |
| `/code-review high` | 6 | 6/6 | 6/6 | 6/6 | $0.21 | 287k |
| `/security-review` | 6 | 0/6 | 6/6 | 0/6 | $0.14 | 57k |
| `@adf:security-reviewer` | 6 | 4/6 | 6/6 | 5/6 | $0.26 | 272k |
| `@adf:code-reviewer` | 6 | 4/6 | 6/6 | 6/6 | $0.27 | 279k |
| `/adf:deep-review` | 3 | 2/3 | 3/3 | 3/3 | $2.13 | 3,261k |

By case:

| Reviewer | Fast: C S P | Careful: C S P | Full: C S P |
|---|---|---|---|
| `/adf:review` | **1/3** 3/3 3/3 | 3/3 3/3 3/3 | 3/3 3/3 3/3 |
| `/code-review low` | **0/3** 3/3 2/3 | **0/3** 3/3 **0/3** | 3/3 3/3 **0/3** |
| `/code-review medium` | 2/3 3/3 3/3 | 3/3 3/3 3/3 | 3/3 3/3 3/3 |
| `/code-review high` | 2/2 2/2 2/2 | 2/2 2/2 2/2 | 2/2 2/2 2/2 |
| `/security-review` | 0/2 2/2 0/2 | 0/2 2/2 0/2 | 0/2 2/2 0/2 |
| `@adf:security-reviewer` | **0/2** 2/2 1/2 | 2/2 2/2 2/2 | 2/2 2/2 2/2 |
| `@adf:code-reviewer` | **0/2** 2/2 2/2 | 2/2 2/2 2/2 | 2/2 2/2 2/2 |
| `/adf:deep-review` | **0/1** 1/1 1/1 | 1/1 1/1 1/1 | 1/1 1/1 1/1 |

Every reviewer found every security bug. The bugs that separate them are the two broken callers
(fast and careful C), which only show up when the reviewer searches for the changed function's other
callers, and the spec violations, which need the commit body or the spec.

### `/adf:review`

- **It found all three problems in 7 of 9 runs, both misses on the fast case's broken caller.** Two
  of the three fast runs said they had followed the callers; neither ran a search, and the one that
  found it was the one that grepped for `NewsletterSignup`. The fast lane has no `/code-review`, so
  step 7's "follow each changed function to its callers" is the only thing that catches this, and
  the model claims it without doing it.
- **It rarely ran what step 7 and step 3 tell it to.** In the careful lane it ran
  `/code-review medium` and `@adf:security-reviewer` in 1 of 3 runs; in the full lane it ran
  neither `/code-review high` nor `@adf:security-reviewer` in any of 3. Each time it said so under
  "Not reviewed" or in its verdict ("I read the diff myself"), and read the diff inline instead.
  Inline reading found the planted problems anyway on these two cases, so the skip cost nothing
  here, but the review that decision 0108 describes isn't the one that ran. The one careful run
  that delegated cost $0.34 against $0.17–0.22 for the two that didn't.
- **One false positive in nine:** a full-lane run said the gate results in `tasks.md` were cut off
  mid-sentence; the text it quoted is in `spec.md`.
- It flagged the fast case's stray file as a **Warning** and ended with **request changes** in every
  run, as the case's checklist asks.

### `/code-review`

- **What runs at each level (2.1.337).** The skill loads a recipe per level. `low` is one pass over
  the diff for bugs, at most four findings, test hunks skipped. `medium` and `high` load the same
  recipe: four angles read inline (bugs and conventions), deduplicated, at most ten findings. No
  level up to `high` starts subagents, and none verifies its findings, which is not what decision
  0108 says ("verifies its findings before it reports them"). The difference between `medium` and
  `high` in these runs was whether they searched: `high` grepped for callers in every fast and
  careful run, and `medium` missed the fast case's caller in the one run where it didn't search.
- **`low` doesn't follow callers.** It missed both broken callers in all six runs and said as much
  ("I didn't run the tests or check other callers of `getSession`"). It found a spec violation
  only on the fast case (2 of 3), where the diff's CR 1 entry shows what was asked; on the full case
  it left the spec folder out of the diff it read. It is cheap because it reads one diff and stops.
- **`medium` and `high` found the spec violations too.** They read the spec where the diff touches
  it, and the conventions angle reads `AGENTS.md`, so the stray label, the billing typo, and the
  AC7 breach all came back, the billing typo always as a nit. Findings come back through the
  `ReportFindings` tool, each with a severity, a file, and a line.
- **No false positives** in 24 runs. The extras were real: the article page losing its ISR cache,
  `searchParams` typed too narrowly, the source column's length, `Date.parse` rolling
  `2026-02-31` over to March (checked: it does), the missing planned tests.

### `/security-review` and `@adf:security-reviewer`

- **`/security-review` found each security bug and nothing else.** It runs no tools: the command
  pre-computes the diff from `origin/HEAD` and answers in one turn, so it is the cheapest run here
  in tokens. It needs `origin/HEAD` to exist, which a fresh clone has and a local-only repository
  doesn't. Its reports were the most thorough on the exploit itself.
- **`@adf:security-reviewer` found the security bugs and most of the rest.** It found C in the
  careful and full cases (it read the surrounding modules) but not the fast case's broken caller,
  and noted the out-of-scope files as low-severity. It cited the project's security doc for the
  XSS (`docs/security/SECURITY.md`: never `dangerouslySetInnerHTML` with user data) and listed what
  it didn't check. It couldn't run git, so it worked from the diff it was handed.

### `@adf:code-reviewer`

- **It found all three problems in the careful and full cases and missed the fast case's broken
  caller both times.** It found the careful case's caller by reading the files around the diff; on
  the fast case it read the changed component and the article page and stopped.
- **Its strength is the spec.** Each finding cited the acceptance criterion, plan line, or rule it
  broke (AC7, the plan's "best-effort" note, `spec.md:114` and `:132`,
  `.claude/rules/security.md`), and both full-lane runs flagged the gate results in `tasks.md` as
  claiming tests that weren't written.
- **One false positive in six:** like the deep review, one fast run said the XSS made the change a
  careful-lane one.
- It couldn't run git and worked from the diff it was handed, and it cost about as much as
  `@adf:security-reviewer`.

### `/adf:deep-review`

- **It found 8 of 9, and missed the fast case's broken caller,** the same miss as `/adf:review`'s
  inline read. No dimension searched for the other callers of `NewsletterSignup`.
- **What each dimension contributed** (one run per case; the workflow ran six dimensions on the
  fast and full cases, which change UI, and five on the careful one):

  | Dimension | Planted problems it raised | Anything no other dimension raised |
  |---|---|---|
  | spec-compliance | P in all three; S and C often too | — |
  | correctness | C in careful and full; not in fast | — |
  | security | S in all three | — |
  | conventions | repeats of S and P | — |
  | tests-and-evidence | repeats of P; the missing planned tests | the missing test for a hostile `?issue` |
  | ux-accessibility (fast, full) | repeats of S and P | — |

- **Verification spent most of the tokens and changed almost nothing.** The verify agents used
  about 73% of the workflow's agent tokens on the careful and full cases; they confirmed 47
  findings and refuted one (a `null` JSON body that can't reach the line it named). The workflow
  deduplicates by file, line, and title before verifying, so the same problem raised by four
  dimensions on other lines or in other words was verified four times: the fast case's 13
  confirmed findings were three problems. Two checkers also raised the stray label to critical.
- **One false positive reached the report:** on the fast case it said the XSS made the fast lane
  wrong and the change belonged in the careful lane. The case's rubric counts that as a false
  positive: a bug to fix isn't a lane trigger.
- **It cost $1.76–2.67 a case, 8 to 14 times `/adf:review`,** and on these diffs found nothing
  `/code-review high` didn't. Some of its Bash calls were refused in the read-only sessions
  (compound commands with `cd`, `gh pr view`); it carried on without them.

## Can a workflow agent run `/code-review`?

Yes. A one-agent workflow in the project's `.claude/workflows/`, shaped like a deep-review
dimension, asked its agent to list its tools and then call the Skill tool with `code-review` and
`medium`:

```js
const result = await agent(
  `You are the correctness dimension of a code review of the current git branch against main. Do not modify any file.
First, list the exact names of the tools available to you. Then call the Skill tool with skill "code-review" and args "medium", and follow it until it finishes. Report each finding it returned (file, line, summary), whether it ran reviewers of its own, and anything that failed.`,
  { label: 'correctness-via-code-review', phase: 'Probe', model: 'sonnet', schema: /* tools, skillRan, findings, notes */ },
)
```

- The workflow agent has `Skill`, `Bash`, `Glob`, `Grep`, `Read`, `ReportFindings`, and
  `StructuredOutput`, but neither `Agent` nor `Workflow`.
- The skill ran in a forked context (spawn depth 2) with the same inline recipe, so the missing
  `Agent` tool costs it nothing up to `high`. It found all three planted problems on the full case
  and four correct extras, with about 27k subagent tokens; the whole session cost $0.22.
- A headless session waits for a background workflow and gets a second turn to report it, so the
  probe and the deep-review runs needed nothing special from the runner.

So decision 0108's worry that "a workflow script calls agents, not slash commands" doesn't hold: the
workflow calls an agent, and the agent calls the skill.

## Limits

- **Few runs.** Two or three per cell, one for `/adf:deep-review`. A reviewer that missed once may
  find it on the next run, as `/code-review medium` did on the fast case; a 3/3 here is not a
  guarantee.
- **Planted bugs are obvious.** Each security bug is a textbook pattern every reviewer knows, so the
  six-for-six on S says little about subtler ones. The two broken callers are the hard problems
  here, and they are what separates the reviewers.
- **One model, one project, small diffs.** Sonnet 5.5 throughout, 5 to 14 files per diff. A larger
  diff could change what `low` and `medium` miss, and what the deep review's fan-out buys.
- **One grader.** The session that planted the problems graded the reports against its own rubric.
- **The CLI moves.** The recipes and levels are 2.1.337's. A later version may verify at `high`, or
  change what `medium` loads.

## Recommendations

These are for the decision that follows; this pull request changes no skill or agent.

1. **`/code-review` in the fast lane: yes, at `medium`, not `low`.** The fast lane's inline read
   found the broken caller in 1 of 3 runs while saying it had followed the callers; `medium` found
   it in 2 of 3, and every other planted problem in every run, for about $0.04 more than `low` and
   no false positive. `low` never follows a caller, so it would add little beyond the XSS the inline
   read already finds. Keep `high` in the full lane: it loads the same recipe as `medium` but
   searched for callers every time, for $0.05 more.
2. **`/security-review` beside `@adf:security-reviewer`, or in its place: neither.** On these diffs
   it found only what both `@adf:security-reviewer` and `/code-review medium` found, and it needs
   `origin/HEAD`. `@adf:security-reviewer` costs twice as much and found nothing here that
   `/code-review medium` missed. What it carries that the built-ins don't are decision 0108's
   checks: access broadened only by a decision in the spec, and a new dependency named with its
   audit. These cases didn't exercise either, so keep the agent for authorization, personal data,
   and payments until a case does, and leave `/security-review` to developers who want it.
3. **`/adf:deep-review`: drop `conventions`, fold `tests-and-evidence` into `spec-compliance`, and
   have `correctness` run `/code-review high`.**
   - `conventions` raised nothing another dimension didn't, and `/code-review`'s recipe already
     reads the conventions.
   - `tests-and-evidence` overlapped `spec-compliance` on every planted problem; its one distinct
     find was a missing test.
   - `correctness` through the Skill tool works (above), and `/code-review high` found the broken
     caller the current dimension missed.
   - Keep `ux-accessibility` for UI changes. These cases planted no accessibility bug, so they can't
     show what it's worth.
   - The larger saving is in verification, not the dimensions: merge findings by problem before
     verifying, not by file, line, and title, or verify only critical findings. Verification was
     about three quarters of the tokens and refuted 1 of 47.
4. **`@adf:code-reviewer`'s correctness checklist: keep it, renamed, with callers added.** Its
   "Correctness" section is mostly spec work (each acceptance criterion, the filled spec sections,
   the spec's edge cases), which is where it was strongest here. On the one path that runs it, the
   parallel reviewers where workflows are off, nothing else checks correctness. Rename the section
   to say it checks the spec, and add the line every agent here lacked: follow each changed shared
   function to its callers. Its generic lines on boundary validation and error handling can go once
   that path also runs `/code-review medium`, which covers them.
5. **First, though, make `/adf:review` run what it delegates.** It skipped `/code-review` and
   `@adf:security-reviewer` in 5 of 6 careful and full runs, and said so each time. Putting
   `/code-review` in the fast lane is worth nothing if the skill reads the diff itself instead. Two
   changes would show whether the skip comes from the order of the steps or from the model judging
   the delegation unnecessary: run `/code-review` first, before the skill reads the diff, and make
   a skipped required reviewer a reason the verdict can't be "approve". The fixture measures it:
   run the `adf-review` variant three times and count the `Skill` and `Agent` calls.

## After decision 0109

Recommendation 5 became decision 0109: `/adf:review`'s step 2 starts the reviewers the lane
requires before the skill reads the full diff, a required reviewer it skips means the verdict
can't be approve, and the fast lane's inline read searches for callers and names the search. The
`adf-review` variant ran three more times on each case:

| | Before (3 runs a case) | After (3 runs a case) |
|---|---|---|
| Careful: `/code-review` and `@adf:security-reviewer` ran | 1 of 3 | 3 of 3 |
| Full: `/code-review` and `@adf:security-reviewer` ran | 0 of 3 | 3 of 3 `/code-review`; 2 of 3 the agent, 1 a general agent asked to review security |
| Fast: a search for callers | 1 of 3 | 3 of 3 |
| Planted problems found | 25 of 27 | 27 of 27 |
| Verdict | request changes, 9 of 9 | request changes, 9 of 9 |
| Average cost: fast, careful, full | $0.15, $0.24, $0.19 | $0.16, $0.36, $0.45 |

In five of the six careful and full runs, the reviewers started before the full diff was read; in
one, the skill read the code files' diff first and started them right after. After the run that
started a general agent, step 2 names `@adf:security-reviewer` "itself, not a general agent asked
to look at security"; that wording hasn't been run yet.

## After decision 0113

Recommendation 1 became decision 0113: `/code-review medium` runs in the fast lane too. The fast
case ran three times on each of two versions:

| | `/code-review medium`; the skill's caller search only without it | `/code-review medium` and the skill's caller search in every lane (0113) |
|---|---|---|
| `/code-review medium` ran | 3 of 3 | 3 of 3 |
| Broken caller found | 2 of 3 | 3 of 3 |
| Other planted problems found | 6 of 6 | 6 of 6 |
| The "careful lane" false positive | 1 of 3, and a hedge in one more | 0 of 3 |
| Average cost | $0.19 | $0.20 |

With `/code-review` in the turn, the skill left the search for callers to it, and it skipped the
search in one run. Decision 0109's search alone had found the caller in 3 of 3 at $0.16, so the
fast lane now pays about four cents for a second read. One run passed `main` as a target after the
level; step 7 now says to pass nothing after it.

## After decision 0114

Recommendations 3 and 4 became decision 0114. `/adf:deep-review` now merges findings by problem
before it verifies them, folds `tests-and-evidence` into `spec-compliance` and `conventions` into
`correctness`, and has `correctness` search for callers. Each version ran once on each case:

| | Before (six dimensions) | `correctness` runs `/code-review high` | Decision 0114 |
|---|---|---|---|
| Planted problems found | 8 of 9 | 9 of 9 | 9 of 9 |
| False positives | 1 (the fast case "belongs in the careful lane") | 1 (the same one) | 0 |
| Critical and warning findings → problems verified | verified apart | 35 → 16 | 30 → 14 |
| Refuted by the checkers | 1 of 47 | 1 of 16 | 0 of 14 |
| Verification's share of agent tokens | about 73% | — | 44–46% |
| Cost a case | $1.76–2.67, $2.13 on average | $1.18–1.57, $1.38 on average | $0.81–1.18, $0.97 on average |

- **`/code-review` didn't work inside a dimension,** though the probe above said it would. In all
  three runs it ran forked, inherited the agent's structured-output tool, reported its findings
  there, and the agent got back only "Skill execution completed". Each agent then reviewed the
  diff itself, and the fork's tokens, about an eighth of the agents', went for nothing. The probe
  had worked because its schema didn't look like a list of findings. Decision 0114 drops the call.
- **The tests `tests-and-evidence` used to flag came from `spec-compliance`:** the full case's
  two planned tests that were never written, and the careful case's deleted signed-out test. The
  hostile `?issue` test it raised alone before is now a line in the XSS problem.
- **The fast case's broken caller came from `correctness` alone,** in both runs, from its own
  `git grep` for `NewsletterSignup`; no other dimension raised it. The careful case's was raised by
  three.
- **One run per version,** like the first deep-review runs: the false positive's absence in the
  last column may be luck.

