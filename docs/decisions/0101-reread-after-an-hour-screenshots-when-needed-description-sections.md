# 0101: The task is read again at checkpoints after an hour, screenshots go in when the followers need to see, and the description keeps the sections the project names

- **Status:** accepted; amended by [0110](0110-the-review-update-waits-for-the-developers-review.md) — a visible change's review update carries screenshots by default, taken locally when the preview can't show it
- **Date:** 2026-11-30
- **Amends:** [0053](0053-stakeholder-updates-at-three-moments.md) — a screenshot is no longer shown
  to the developer first and always handed over: the agent checks it, and it posts inline where the
  tracker's tool can carry it
- **Amends:** [0100](0100-stakeholder-updates-at-triage-and-the-gate.md) — the updates stay as they
  are; the description now holds what's agreed, and the updates tell what happened

## Context

Three gaps showed in how agents keep a tracker task:

- **The task changes while the work runs.** `/adf:triage` reads the task once, in full. A comment
  that adds context, or a description the requester edits, went unseen until the next update read
  the thread — and that read only fed the update's text, with no rule for a new fact. In the full
  lane, hours can pass between the triage and the approval gate, and the run after the gate goes on
  unattended.
- **Updates that post on their own carried no pictures.** A stakeholder asked to validate a new
  layout reads a sentence about it. Screenshots existed only in drafts, shown to the developer
  first; the review update, where a picture helps most, never had one.
- **What was agreed lived only in the comments.** A follower who opens the task reads the
  requester's description, then scrolls the thread to learn the outcome and what's out. Editing the
  description always asked first, so agents never did.

Reading the task at every step was rejected early: tasks rarely change within the hour after the
work starts, and each read costs a call and the thread's context.

## Decision

- **Read the task again at each checkpoint, once an hour has passed since the last read** — before
  the approval gate (`/adf:write-plan` step 7), before the pull request is marked ready
  (`/adf:open-pr` step 8), and before each stakeholder update; at once when the developer says it
  changed. The reply that reports a read gives its time (`date`); with no time to go by — after a
  compaction — the read is due. **Read again after**, in `docs/TRACKER-INTEGRATION.md`
  § Stakeholder updates, sets another interval.
  - **What's new:** the comments since the last read, and a description that no longer says what
    the spec or the triage recorded — trackers rarely keep a description's history.
  - **Before the gate,** new information goes into the spec, or becomes a question at the gate.
  - **After it** — and in the fast and careful lanes, once the work has started — information that
    changes what was agreed is the developer's call: the change grows (a change request), or it
    waits for a task of its own. The pull request stays a draft until they decide. An answer to an
    open question just closes it.
- **Screenshots go in only when the followers need to see a change to validate or understand it:**
  a new layout or flow to approve, a before and after of something visual, a choice between designs.
  Never for back-end work, for text a sentence can quote, or as proof that it works.
  - **Around three to an update.** More only when each extra one shows something the others don't,
    and the report says why each extra one is there.
  - **The agent checks each image** — no personal data, draft entry, or error — and the report names
    each file. The developer no longer sees them first: a check the agent can make doesn't need a
    stop.
  - **Inline when the tracker's tool can carry it** (**Images in comments**), in an update that
    posts on its own too. Where it can't, that update goes without them and the files are handed
    over; a draft keeps its placeholders for the developer to paste over.
- **The description keeps the sections the project names** (**Description sections** — e.g.
  *Done when*, *Not included*, *Links*), below the requester's text, which stays as it is. The
  description holds what's agreed now; the comments tell what happened.
  - **Their first text is approved:** with the planned update at the gate in the full lane; as a
    draft for the developer's yes, beside the started update, in the fast and careful lanes.
  - **Then they're the agent's to keep current,** said in one line: the preview and the pull request
    at review, a change request's scope, the usage guide's link at delivered.
  - **Every edit reads the description right before,** since the edit replaces the whole text; a
    section the requester wrote under one of those headings is theirs; a description that holds what
    the tools' edits drop goes to the developer to paste.
  - No setting, no sections: the description stays the requester's alone, as before.

## Consequences

- A short task — most fast and careful ones — never reads its task twice; a long one reads it where
  a new fact would still change the work.
- A follower validating a design sees it in the update, without asking for a call or a link.
- The task's description answers "what are we getting?" without the thread; the thread stays the
  history.
- An agent can now edit a description without a yes each time — limited to its own sections, after
  a first approval, and never from a stale copy.

## Alternatives considered

- **Read the task before every step.** Rejected: the cost of a call and the thread's context at
  every step, for changes that rarely come within the hour.
- **Only re-read when the tracker notifies.** Rejected: the agent receives no notifications; a
  checkpoint is the only time it looks.
- **Keep showing every screenshot to the developer first.** Rejected: it made the updates that post
  on their own picture-less, and the check it bought — personal data, drafts, errors — is one the
  agent makes.
- **A fixed cap on screenshots.** Rejected: a change that differs on mobile and desktop, in two
  states, needs four. Around three, with a reason for each extra one, keeps the default low without
  forbidding the one that's needed.
- **Edit the requester's text in place to add what's missing.** Rejected: it's theirs, and a
  rewrite loses what they wrote. Separate sections below it keep both.
- **Put what's agreed only in the updates.** Rejected: a follower has to read the whole thread to
  know the current scope.
