# 0110: The review update waits for the developer's review, carries screenshots of a visible change, and a change request's gate posts a planned update only when it changes what was told

- **Status:** accepted
- **Date:** 2026-12-10
- **Amends:** [0047](0047-sessions-move-to-done.md) — posting the review update joins the gates;
  [0073](0073-the-ticket-for-stakeholders-the-pull-request-for-the-developer.md) and
  [0100](0100-stakeholder-updates-at-triage-and-the-gate.md) — the review update no longer posts on
  its own, and a change request's gate posts a planned update only when it changes what the
  followers were told; [0101](0101-reread-after-an-hour-screenshots-when-needed-description-sections.md)
  — a visible change's review update carries screenshots by default

## Context

Field reports from an adopting project on ClickUp (issues #239 and #240):

- **One task got six updates in about twelve hours,** with three more due. Every plan gate posted a
  planned update, a change request on the open pull request ran the gate again, and every ready pull
  request posted a review update. Six updates in a day bury the one that asks the followers to act.
- **The requester was asked to try versions the developer hadn't reviewed.** `/adf:open-pr` posted
  the review update when it marked the pull request ready, on the agent's own tests. Twice, the
  developer's review then turned into a change request, so the requester had been asked to try a
  version that was about to change.
- **Review updates for a visible change went out as text only.** `screenshots.md` left screenshots to
  the agent's judgment, so five numbered steps describing two new dropdowns passed for enough. On
  ClickUp, whose comment tool can't show an image inline, an update that posts on its own carries no
  placeholder: any screenshots would have gone to the developer's report, which the requester never
  sees.
- **The preview couldn't show the change at all.** The new filters appeared only once the
  requester's team entered data, and screenshots were taken read-only on the preview or the live
  site. The update was the only place the followers could have seen them.

## Decision

- **The review update is drafted when the pull request turns ready, and posts on the developer's
  word,** once they've reviewed the change on the preview: "post it", or
  `/adf:stakeholder-update review <task>` from any session. The requester tries only what the
  developer has reviewed.
  - **It's a gate,** added to 0047's list. It adds no stop to the agent's run, which still goes to a
    ready pull request: the yes comes with the review the developer already does on the preview.
  - **A fix the developer asks for first** goes on the branch, and the draft is written again for
    what the followers will try then.
  - **Nothing for the followers to try or see:** no review update; the delivered update tells them.
  - **Merged without the word:** no review update; the delivered update says what changes for them,
    and the report says the review update wasn't posted.
  - **The status still moves to review when the pull request turns ready.** "In review" is the
    team's own review; the statuses after it are already the developer's.
- **A visible change's review update carries screenshots by default:** around three, each beside the
  step it shows. The developer keeps or drops each one before it posts. On a tracker that can't show
  an image inline, the draft carries a `[Screenshot N: <what it shows>]` placeholder for each, as
  drafts already did. Other updates keep 0101's rule: only when words can't show the change.
- **When neither the preview nor the live site shows the change,** the screenshots are taken on the
  local environment with its test data: started again with the project's start task if it was
  stopped, stopped again after, and the update says the pictures show test data.
- **A change request's gate posts a planned update only when the change alters what the followers
  were told** — what they'll get, or what they were asked to try. The task's first full-lane gate
  still posts one: it's how the requester can catch a wrong solution before it's built (0100).

## Consequences

- **Positive:**
  - The requester is asked to try only a version the developer has reviewed.
  - In the field case, six updates become four: started, planned, one review update, delivered.
  - A visible change reaches the followers as pictures, on every tracker.
- **Negative / cost:**
  - **One more yes for the developer.** If they forget it, the review update doesn't go out. That
    costs one update, not a wrong one: the delivered update covers what it would have said. 0100
    removed a yes like this from the started update because unattended runs never got it; this one
    rides on a review the developer has to do anyway.
  - **On ClickUp, the followers' notification shows the placeholders** until the developer pastes the
    images over them, unless the developer posts the comment themselves.
  - **Restarting the local environment for screenshots** costs a few minutes when the preview can't
    show the change.

## Alternatives considered

- **Post the review update when a requested reviewer approves the pull request**, watched by
  `pr-state.sh` as it watches the merge. No new yes, but the developer can't approve their own pull
  request, a project with no reviewers has no approval, and approval often comes just before the
  merge, too late for the requester to try anything.
- **Leave screenshots to the developer to ask for.** The review update posted on its own before the
  developer saw it, so there was nothing to ask about; with the draft, a developer who must ask
  often won't. The agent has just walked the change and takes them in seconds; dropping one is
  easier than asking for it.
- **Drop the planned update unless the plan needs the requester (#239's proposal).** It would leave
  the full lane's solution unseen until the review update, after it's built. Only the repeated
  planned updates of change requests went.
- **Move the task's status with the review update.** The team's board would show the task in
  progress while the pull request waits for review.
