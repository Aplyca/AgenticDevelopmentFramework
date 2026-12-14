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
  - **A lead may summarize the diff instead of pasting it.** In one `adf-review` run on the careful
    case, with this decision's first wording ("pasted whole"), the lead passed a condensed diff of
    about 1,800 characters, with the deleted test marked as removed. The agent rated the deletion
    HIGH, and said it knew the removed lines only from a summary. Step 2 now asks for the output
    verbatim, every hunk, and says why. That run cost $0.36. It also skipped `/code-review`; one
    run can't say whether this change caused that (the 2026-12-14 report asks for three before
    changing step 2's order).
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
