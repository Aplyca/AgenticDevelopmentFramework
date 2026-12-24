# 0100: The started update posts at triage and the planned update at the gate — each adds only what's new, for the task's followers

- **Status:** accepted; amended by [0101](0101-reread-after-an-hour-screenshots-when-needed-description-sections.md) — the description keeps the sections the project names, holding what's agreed, and the task is read again at checkpoints once an hour has passed; amended by [0110](0110-the-review-update-waits-for-the-developers-review.md) — the review update posts on the developer's word, and a change request's gate posts a planned update only when it changes what the followers were told; amended by [0121](0121-a-task-delivered-in-parts.md) — one part of a task gets its own update when it goes live
- **Date:** 2026-11-30
- **Amends:** [0053](0053-stakeholder-updates-at-three-moments.md) — the started update is no longer
  optional or a draft, a fourth moment joins the full lane, and updates address the task's
  followers, not the requester by name
- **Amends:** [0073](0073-the-ticket-for-stakeholders-the-pull-request-for-the-developer.md) — the
  started update posts on its own, as the review and delivered updates do

## Context

- **What happened.** In adopting projects, stakeholders heard nothing between the task's move to In
  progress and the review update. The started message was optional, and its draft waited for the
  developer's yes. In an unattended run ([0097](0097-the-agent-goes-on-after-the-gate.md)), that
  yes often never came, so nothing was posted.
- **What the developer asked for.** When work starts, followers should learn what is known about the
  task: the problem, the solution, and the expected outcome. In the full lane, they should hear the
  solution once the plan is approved.
- **The start is the cheapest moment to catch a misreading.** A requester who reads "here is what we
  understood, and what you'll get" can correct it before anything is built. 0053's objection still
  holds for a bare "we've started": the status change already says that. A message with what we
  understood, the outcome, and the scope's edges is a different message.
- **Moving the task and triaging it happen together.** `/adf:triage` moves the task to in progress
  once the triage is stated. A message at the move and another at the triage would post seconds
  apart.
- **The full lane's solution doesn't exist at triage.** It's designed in the spec and plan, and
  agreed at the approval gate. A solution posted at triage can be walked back at the gate, in front
  of the people who read it.
- **Updates repeated each other.** The delivered template retold why it wasn't working and what we
  did, and the review update said again what changes. A follower read the same story three times.
- **Updates greeted the requester by name.** A task has followers besides the requester: other
  teams, managers, people copied. A greeting by name leaves them out.

## Decision

- **Four moments; the status still moves at three.**

  | Moment | When | Lanes | Adds | Goes out |
  |---|---|---|---|---|
  | **Started** | `/adf:triage`, once the triage is stated, with the move to in progress | every lane, but an answer-only task | The problem as we understand it, the expected outcome, what's not included; in the fast and careful lanes, the solution | On its own |
  | **Planned** | `/adf:write-plan`, on the approval | full, a full change request included | The approved solution and what it means for users, and what changed since the started update | Its draft is in the gate's message, and the approval posts it |
  | **In review** | `/adf:open-pr`, once the pull request is ready | every lane | What to try on the preview, and what turned out different | On its own |
  | **Delivered** | once the change is live | every lane | That it's live, what users get, findings, next steps | On its own |

- **Each update adds only what's new.** The agent reads the task's earlier updates first. The problem
  is told once, in the started update; the solution once, in the started update (fast and careful
  lanes) or the planned one (full lane). The review and delivered updates retell them only when no
  earlier update did — the task predates this record, or the tracker wasn't connected.
- **For the task's followers, by no name.** Updates open with "Hi all" and name no one, with no
  mentions in the text. A question only one person can answer is assigned to them, not named.
- **How each goes out.**
  - The started update posts on its own: it informs, so it doesn't stop the run.
  - The planned update's draft is part of the gate's message. Approving the plan approves its text,
    so it adds no stop; a change the developer asks for at the gate changes the draft too.
  - Questions for the requester stay a second message, a draft for the developer's yes.
  - Where the project's **Updates post** setting says `on the developer's yes`, the started update is
    a draft too. The planned update's yes is the gate's approval.
- **An answer-only task gets no started update.** Its answer is its one message, as before; the task
  still moves to in progress.
- **The review update no longer replaces the started one.** The started update posts at triage,
  before the turn knows whether the pull request will turn ready in it, and the two say different
  things.
- **The status moves are unchanged:** in progress at triage, in review at ready, delivered once live.
  The planned moment moves no status.

## Consequences

- **Positive:**
  - Followers learn early what we understood, what they'll get, and what's out, and can correct a
    misreading before it's built.
  - In the full lane, they hear the solution once it's agreed, without a stop of its own.
  - Each update is shorter, and nothing is told twice.
- **Negative / cost:**
  - **A misreading at triage reaches followers under the developer's name** before anyone reviews
    it. That is also the point: it's corrected early. A team that wants to see every message first
    sets **Updates post** to `on the developer's yes`.
  - One more comment on a full-lane task, and a fast-lane task gets a started update even when the
    review update follows within the hour.
  - With no names in the text, an update notifies the followers and, for a question, the assignee.
    Someone who doesn't follow the task isn't notified.
  - Projects merge one line in `AGENTS.md` and the § Stakeholder updates table in
    `docs/TRACKER-INTEGRATION.md`.

## Alternatives considered

- **A message at the move to In progress, and another at the triage.** Rejected. Triage makes the
  move, so the two would post seconds apart, and the first would only repeat the status.
- **The solution in the full lane's started update.** Rejected. It isn't designed until the gate, and
  a solution walked back in front of the followers costs more than one that waits.
- **Keep the started update a draft.** Rejected. It informs, and in an unattended run its draft waits
  for a yes that often never comes. What needs the developer — a question — is still a draft.
- **A planned update in every lane.** Rejected. The fast and careful lanes have no plan; their
  solution is known at triage, and goes in the started update.
- **Keep greeting the requester by name.** Rejected. Updates are read by every follower of the task.
- **Keep the review update replacing the started one in the same turn.** Rejected. The started update
  posts before the turn knows, and the two carry different information.
