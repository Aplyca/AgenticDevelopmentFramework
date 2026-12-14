# 0118: `/adf:review` hands `@adf:security-reviewer` the diff's text

- **Status:** accepted
- **Date:** 2026-12-14
- **Amends:** [0109](0109-review-starts-its-reviewers-first.md) — the lead runs `git diff` before it
  starts `@adf:security-reviewer`, to hand the agent its output

## Context

- **The agent never got the diff** ([report](../../evals/dynamic/reports/2026-12-14-review-after-audits.md),
  recommendation 1). `@adf:security-reviewer` has Read, Glob, and Grep, with Bash disallowed, and
  audits "the diff and the changed files your caller gave you". In both careful and full runs of
  `/adf:review`, the lead's prompt named the command `git diff main...HEAD` and listed the files,
  with no diff in it.
- **Without the diff it audits the current files.** In the careful run the agent said it couldn't
  run git and read the files as they are now. The planted problems still showed there, but what the
  change removed didn't: that case deletes the test for signed-out visitors.
- **Step 2 asked for something the lead didn't have.** It starts the agent "with the diff and the
  changed files" before the lead reads the full diff, as decision 0109 requires; at that point the
  lead has only `git diff --stat`.

## Decision

- **Step 2 hands the agent the diff's text.** For authorization, personal data, or payments, the
  lead runs `git diff <base>...HEAD` and, in its next call, starts the agent with that output pasted
  verbatim, every hunk, the changed files, and the request and its "done when". The output is the agent's: the
  lead reviews nothing in it until the agent has started. A diff too long to come back whole goes as
  the risk area's files, with the rest named.
- **The agent stays read-only.** It reads the removed lines as closely as the added ones, and when it
  gets a command or a file list instead of the diff, it says so at the top of its report and lists
  what the current files can't show under **Not checked**.
- **The parallel reviewers where workflows are off** — `@adf:code-reviewer`, `@adf:security-reviewer`,
  and `@adf:ux-reviewer` — each get the text of the diff and the commit list in their prompts, for
  the same reason.
- **A rationalization and a verification line hold it:** naming the command isn't handing over the
  diff.

## Consequences

- **Positive:** the agent sees what a change deletes — a check, a policy, a test — as well as what it
  adds. Passing text in a prompt works in every AI tool that runs the agent, with no new permission.
- **Negative / cost:**
  - **The lead holds the diff's text before the agent starts.** Decision 0109's order now holds for
    the lead's review, not for the text: the agent starts in the call right after `git diff`, before
    any step reads it. Decision 0109's skip came from a lead that had reviewed the diff and judged
    the reviewers redundant; here the diff's first use is the agent's prompt.
  - **The lead writes the diff out again** as the agent's prompt, in output tokens. A diff of a few
    hundred lines adds a few thousand.
  - **A lead may condense the diff instead of pasting it.** Measured with the review suite's
    `adf-review` variant on the careful case, Sonnet 5.5, Claude Code 2.1.337, four runs:
    - **In every run the agent got diff text and cited the deleted signed-out test**, as HIGH or
      within its CRITICAL finding. All four found the three planted problems and asked for changes.
    - **No lead pasted the output exactly.** With this decision's first wording ("pasted whole"),
      one run passed a condensed diff of about 1,800 characters; step 2 now says "verbatim, every
      hunk" and why. Of the three runs after that, two passed every changed line, without the hunk
      ranges and some context, and one condensed the test files. Its agent listed them under
      **Not checked**, as the agent's text asks.
    - **Each lead started the agent in the call right after `git diff`,** before any step read
      the output. The first run skipped `/code-review`; the three after it ran it.
    - **Cost:** $0.34–0.36 a run, against $0.36 under decision 0109 and $0.47 in the 2026-12-14
      run. The agent's prompt was 1,700–3,300 characters, a diff of 4,400.
  - **A long diff reaches the agent in part.** A Bash result is cut short past a limit, so the lead
    passes the risk area's files; the rest of a diff that size belongs to `/adf:deep-review`, which
    the skill already suggests.

## Alternatives considered

- **Let the agent run read-only git.** A subagent's `tools` takes tool names; a `disallowedTools`
  entry with a specifier, such as `Bash(git push *)`, removes the whole tool. The documented way to
  allow some commands and block others is a `PreToolUse` hook in the agent's frontmatter, and Claude
  Code ignores `hooks` in a plugin's agents and skips them in a folder not yet trusted. A packaged
  install would give the security reviewer every Bash command, and other AI tools reading a
  committed copy wouldn't honor the hook either.
- **Write the diff to a file and pass its path.** The lead would never see the text, keeping 0109
  exact. But a redirect is a write: it asks for permission in default mode, is refused in a
  read-only session, and leaves a file to clean up.
- **Start a general agent with git in its place.** Step 2 names the agent itself because a general
  agent asked to look at security doesn't follow its checklist (decision 0109).
