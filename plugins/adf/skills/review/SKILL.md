---
name: review
description: Multi-perspective review of a change against its spec folder or request — lane fit, acceptance criteria, change surface, constitution, correctness, conventions, security, UX, tests, docs. Use before every push, in every lane — it reads in proportion to the lane — or when the developer asks; /adf:deep-review for high-stakes diffs.
argument-hint: "[spec folder, branch, or files to review]"
---

> **Step 0 — which copy.** This is the packaged copy ([decision 0016](https://github.com/aplyca/AgenticDevelopmentFramework/blob/main/docs/decisions/0016-packaged-install.md)). Unless this project's instructions say "This project uses the packaged install", stop here: open `.claude/skills/review/SKILL.md` and follow that file instead — it's the version this project upgraded to. If it doesn't exist, the project doesn't use this skill: say so and stop.

# Review

Review a change before it's delivered, in this conversation. Review against the spec folder and the
project's rules — not personal preference. For high-stakes or large diffs (auth, payments, personal
data, migrations, more than a few hundred lines), the user can run the `/adf:deep-review` workflow
instead: separate reviewers per dimension, each finding independently verified. Where workflows are
off — on Pro until turned on in `/config`, or where a setting turns them off — the nearest thing is
`@adf:code-reviewer` and `@adf:security-reviewer` in parallel, with `@adf:ux-reviewer` for a UI
change, when the user asks. None of them can run git: give each the text of `git diff <base>...HEAD`
and `git log --format='%h %s%n%b' <base>..HEAD` in its prompt, not the commands. Report what they
find together, a disagreement with both views, and name every agent, the ones that found nothing too.

## Steps

1. **Read the context, in proportion to the lane.** Full lane: the spec folder (`spec.md` every
   filled section, `plan.md` change surface and test strategy, `tasks.md` and its gate results),
   `docs/CONSTITUTION.md`, and — when the change touches them — `docs/ARCHITECTURE.md` and
   `docs/security/SECURITY.md`. Fast and careful lanes: the request, the triage's "done when" and
   file list — the commit bodies carry them (`/adf:commit`) once the triage is out of context — the
   light `CR N` entry on delivered work, and the docs for any risk area touched.

2. **See what changed, and start the reviewers the lane requires before you read the diff
   yourself.** `git log --format='%h %s%n%b' <base>..HEAD` and `git diff --stat <base>...HEAD` give
   the commits with their bodies, and the files; the lane comes from the triage, the commit bodies,
   or the pull request body. `--oneline` drops the bodies, and with them the `Lane`, `Done when`,
   `Files`, `Red`, and `Green` lines (`/adf:commit`) the later steps check. Then, before anything
   else:
   - **Authorization, personal data, or payments in the diff** (careful lane, or a careful trigger
     in the full lane): start `@adf:security-reviewer` itself, not a general agent asked to look at
     security, in the background where the tool allows (step 3). It can't run git, so its prompt
     holds the diff's text: run `git diff <base>...HEAD` and, in your next call, start the agent
     with that output pasted verbatim, every hunk, the changed files, and the request and its "done
     when" from step 1. A summary of the diff keeps only what you noticed, and a command or a file
     list alone leaves it auditing the current files, blind to what the change removed. The output
     is the agent's: review nothing in it until the agent has started.
     A diff too long to come back whole goes as the risk area's files
     (`git diff <base>...HEAD -- <files>`), with the rest named.
   - **Every lane, in Claude Code:** run `/code-review` at the lane's level (step 7). Its report is
     an input to this one: when it finishes, carry on from step 3.

   Only then read the full diff, `git diff <base>...HEAD` or the output you gave the agent, for the
   steps below. Having read it isn't a reason to skip one: one read misses what they catch. If one
   fails, or this tool has none, do its part yourself and say so under what you did not review.
   A required reviewer you didn't run means the verdict can't be **approve** or **approve with
   nits**.

3. **Check the lane** (from the triage or the pull request body) against the diff:
   - **Fast** — the diff touches no escalation trigger or sensitive area (`specs/README.md` § Lanes,
     `AGENTS.md` § Sensitive areas), a test proves the change, and delivered work has its light
     `CR N` entry.
   - **Careful** — the area's checklist (`specs/README.md` § Careful-lane checklists) shows in the
     diff and the tests, and the risky part is clear enough for the developer's test to start there.
     A risk or sensitive area the triage didn't name — a billing file in an authorization change —
     gets the checklist that fits it here too. For authorization, personal data, or payments,
     `@adf:security-reviewer`, started at step 2, reviews the diff and the changed files; carry its
     findings into this report. A lane lowered by the developer is stated in the pull request.
   - **Full** — a spec folder with an `approvals:` line covering this scope. A careful trigger in
     the diff gets that area's checklist and reviewer too, as in the careful lane.

   In the fast and careful lanes, files beyond the ones stated are a **Warning** until a commit body
   or the triage states them (decisions 0079, 0095), however small the edit — one in a sensitive
   area too. A trigger the lane doesn't cover is a **Critical** finding, stated or not: name the
   trigger and the lane it needs.

4. **Scope and traceability:**
   - Every changed file is inside the approved change surface — or the extension is recorded in
     `plan.md` and the pull request, with a re-confirmation in `approvals:` where it grew into risk
     (a new layer, a new dependency, an escalation trigger). Fast and careful lanes: inside the
     files the triage stated.
   - Commits map to tasks (one task, one commit); nothing unrelated is bundled in.
   - The spec folder and tracker task are linked; for a change request, the `CR N` section exists.

5. **Spec compliance:** each AC — and each requirement from every filled section (Security,
   Accessibility, Privacy, Performance, Analytics, Localization, Observability, Deployment) — is
   implemented. Nothing beyond the spec was built. Fast and careful lanes: the request's "done when"
   holds, and nothing beyond the request was built.

6. **Constitution gates:** walk every principle in `docs/CONSTITUTION.md` against the diff — e.g.
   authorization never loosened without justification, no edits to existing migrations, no silenced
   types or disabled linters, no unjustified dependency.

7. **Correctness:** logic errors, the edge cases the spec or request names, error paths, null and
   type guards at boundaries, race conditions, and regressions in the callers of changed shared code.
   - **In Claude Code:** Claude Code's `/code-review`, run at step 2 —
     `/code-review medium` in the fast and careful lanes, `/code-review high` in the full lane —
     which reviews this branch by default. Carry its findings into this report: a bug the change adds
     is **Critical** or **Warning** by its impact, one that was already there goes **outside the
     diff** (step 14), and a nit stays a **Nit**. Always pass the level: without one it reuses the
     level the developer typed last. Pass nothing after it: no target; never `--max-findings`, which
     stays set for the developer afterwards; `--fix` or `--comment`, since fixes follow this report
     and nothing goes on the pull request. Never the `max` and `ultra` levels, which only the
     developer asks for, and not `low`: it reads the diff alone and never follows a caller.
   - **Your own read, in every lane, with `/code-review` or without:** for each function,
     component, or type whose signature or behavior changed, search for its callers (`git grep`),
     read the ones the diff doesn't touch, and name the search in the report. `/code-review` doesn't
     always search; "callers checked" with no search behind it is a claim without evidence.
   - **No `/code-review`** — another AI tool, or it fails: read the diff for the rest of these
     yourself too.

8. **Code quality** (per `.claude/rules/`): types, naming, error handling, existing patterns, no
   premature abstraction or speculative code — and **the comments rule**: flag comments that restate
   the code, repeat signatures, narrate steps, label sections, or record history; keep only the ones
   that state an invisible *why*.

9. **Security:** user input reaching HTML, SQL, shell, headers, or paths; secrets in code or client
   bundles; validation at boundaries; error details hidden from clients.

10. **UX** (UI changes): matches the spec's stories, design, and committed docs; loading, empty, and
   error states; consistent language; accessible interaction (semantic HTML, keyboard, labels).

11. **Test evidence:** every AC and testable requirement has a test; `tasks.md` § Gate results shows
   red-then-green per task, the commands that ran, and what didn't run and why — in the fast and
   careful lanes, the commit body's `Red:` and `Green:` lines (`/adf:commit`), which show the test
   failing before the change and passing after it, read from the bodies step 2 printed. Claims
   without evidence are findings; a body you didn't read is not one without evidence.

12. **Doc accuracy:** committed docs match what was built; divergences were reconciled in `docs:`
    commits or called out in a task commit's body.

13. **Pull request description** (if one exists): it matches the diff — no phantom changes, no
    omissions, "not verified" items stated honestly, and a merge danger that fits the diff (a
    migration or a published contract is not "reversible").

14. **Report** findings by severity, each with `file:line` and a suggested fix:
    - **Critical** — must fix before delivery (security, spec violation, constitution breach, crash)
    - **Warning** — should fix (likely bug, convention violation, missing evidence)
    - **Nit** — minor (style, naming)
    End with: **approve**, **approve with nits**, or **request changes** — and what you did not review.
    Below the verdict, list apart what you found **outside the diff** — a bug or an improvement in code
    this change doesn't touch, each with `file:line`. It doesn't change the verdict: each becomes a
    follow-up (`specs/README.md` § Found along the way), or goes to the developer now when it can't wait.

## Rationalizations (do not accept these)

| Agent says... | Why it's wrong |
|---|---|
| "The code looks fine, no issues found" | A clean result still says what was checked: spec or request compliance, change surface, and what you did not review. |
| "It's a small change, a quick look is enough" | Small changes cause big bugs. An injection is one line. Review every changed line. |
| "It doesn't touch user input, so I'll skip security" | Data flows through layers; trace it. A component that renders data can be the injection point. |
| "I've read the diff; `/code-review` or `@adf:security-reviewer` would only repeat me" | One read misses things the others catch: a caller the diff doesn't touch, a `null` that passes a check. The lane requires them, so they start before your read (step 2), and one you skip means the verdict can't be approve. |
| "`@adf:security-reviewer` can read the files; naming `git diff <base>...HEAD` is enough" | It can't run git. Given a command and a file list, it audits the current files and can't see a check or a test the change deleted. Its prompt holds the diff's text (step 2). |
| "`/code-review` came back clean, so the review is done" | It looks for bugs. The lane, the spec or request, the change surface, the constitution, and the evidence are this review's own steps; its result is step 7, nothing more. |
| "The tests pass, so it's correct" | Tests verify behavior, not conventions, security, scope, or missing edge cases. Green is necessary, not sufficient. |
| "These extra files are harmless" | Files outside the approved change surface are a finding until the plan records them — and, where they grow the change into risk, until the developer re-confirms. |
| "The comments are helpful, leave them" | Comments that restate code drift from it. Keep only the invisible *why*. |

## Red flags (stop and reassess)

- Your own read is done and a reviewer the lane requires hasn't run — run it now, before the report (step 2).
- The change touches authentication, authorization, payments, or personal data and `@adf:security-reviewer` hasn't run — run it (step 2), and suggest `/adf:deep-review` to the developer for a large diff, or the parallel reviewers where workflows are off.
- A new dependency appeared that the plan didn't approve.
- Errors are caught and silenced.
- The diff is far larger than the plan's change surface suggested.
- Gate results claim tests ran, but there's no output or counts.

## Verification

- [ ] Every finding has `file:line`, severity, and a suggested fix
- [ ] The lane was checked against the diff — a trigger the lane doesn't cover is a Critical finding, and a file beyond the stated ones in the fast or careful lane a Warning, in a sensitive area too
- [ ] The reviewers the lane requires started before your own read of the diff; one that failed or that this tool lacks is named, and none was skipped
- [ ] Careful lane, or a careful trigger in the full lane: the area's checklist checked, and `@adf:security-reviewer` run, with the diff's text in its prompt, for authorization, personal data, or payments
- [ ] Change-surface compliance stated explicitly
- [ ] Each AC and each filled-section requirement checked against the code
- [ ] Constitution principles walked against the diff
- [ ] Correctness checked — with `/code-review` at the lane's level in Claude Code, otherwise by your own read — and its findings carried into the report; in every lane, your own search for each changed function's callers named in the report
- [ ] Security reviewed for every file that handles data or external input
- [ ] Test evidence checked (`tasks.md` § Gate results, or the commit bodies in the fast and careful lanes)
- [ ] Doc accuracy confirmed, and the pull request description compared with the diff (if one exists)

## Principles

- Review against the spec, the plan, and the constitution — not preference.
- Report every issue that could cause wrong behavior, a failing test, a security hole, or a misleading result, with a fix and how sure you are; style and naming go under Nit.
- Evidence over claims; scope over enthusiasm.
