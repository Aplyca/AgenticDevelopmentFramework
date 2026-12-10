# 0112: Once the pull request is ready, each later push gets a comment saying what changed

- **Status:** accepted
- **Date:** 2026-12-10

## Context

0073 split the audiences: the tracker task is for the stakeholders, the pull request for the
developer. The tracker side is specified moment by moment: started, planned, in review, delivered,
plus a message when the requester must act. The pull request side had only its description.

After the pull request turned ready, a push came from several places:

- a fix the developer asked for on the preview;
- a fix for a reviewer's comment;
- a change request on the open pull request;
- a failing check that `/steward` or the desktop app's Auto-fix fixed;
- a sync that resolved a conflict.

Each one left two traces: new commits and a description `/adf:open-pr refresh` had rebuilt. Editing a
description notifies no one, and the rebuilt text shows where the pull request stands, not what
changed since someone last read it. A reviewer requested again got a notification with no word on
what to look at. `.claude/rules/git-workflow.md` allowed a comment only when a human asked, although
`gh pr comment` has needed no prompt since 0033.

The in-between updates belong to the developer and the reviewers, not the requester: posted on the
tracker, they bury the update that asks the requester to act (#239).

## Decision

- **Once the pull request is ready, each later push gets one comment on it,** posted by
  `/adf:open-pr refresh` (step 7) without a prompt, as upkeep:
  - a line saying what the push changed;
  - one line per change, with why: the developer's request, a reviewer's comment and its link, a
    failing check, or `CR N`;
  - what was verified again, and what wasn't.

  The commits and the description's new text are a click away, so the comment doesn't repeat them.
  On GitLab, it's `glab mr note create`.
- **None while it's a draft:** no one is reviewing it yet, and the description says it all.
- **A sync gets one only when it resolved a conflict** (what each side kept) **or brought in app
  files** that were tested again. A clean sync gets none.
- **Only for the team:**
  - **Nothing for the requester:** they hear on the tracker task, at its moments or when they must
    act. `/adf:stakeholder-update` still posts nothing on the pull request (0053).
  - **No mentions:** requesting the reviewer again already notifies them.
- **The rules say so:**
  - `AGENTS.md` § Ground rules lists the comment with the other actions that are the agent's.
  - `.claude/rules/git-workflow.md` allows it and still keeps any other comment for when a human asks.
  - To fit `AGENTS.md`'s size limit, *Evaluate honestly* loses two filler phrases.

## Consequences

- **Positive:**
  - Reviewers and the developer see what changed since they last looked, and why, on the pull
    request they're already watching.
  - In-between progress has a home off the tracker, which keeps to the moments and what the
    requester must act on.
- **Negative / cost:**
  - **Every comment notifies the pull request's subscribers.** On a day of review fixes and
    watcher pushes, that's several notifications. One comment per push, none on a draft, and none
    for a clean sync keep the count to pushes that change what a reviewer reads.
  - **Two records of the same push:** the comment says what changed, and the description says where
    it stands. Refresh writes both from the same record, so they agree when written. A comment is
    never edited after it's posted.

## Alternatives considered

- **Comment on every push, drafts included.** Before ready, no one is reviewing, and the agent's
  own work in progress would fill the conversation.
- **Reply in each review thread a fix answers.** That's the reviewer's habit on GitHub, but it
  needs `gh api` writes, which ask first, and GitLab differs. One comment can link the threads it
  answers.
- **Rely on the host's "changes since your last review" view.** It shows the diff, not why it
  changed, isn't on every host, and isn't there for the developer, who doesn't review their own
  pull request.
- **Post the in-between updates on the tracker task.** That's the noise #239 reported: the
  requester gets updates they can't act on.
