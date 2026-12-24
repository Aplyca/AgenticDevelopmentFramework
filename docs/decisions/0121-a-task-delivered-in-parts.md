# 0121: A task delivered in parts lists them in each part's spec, tells its followers as each part goes live, and is delivered with the last one

- **Status:** accepted
- **Date:** 2026-12-24
- **Amends:** [0100](0100-stakeholder-updates-at-triage-and-the-gate.md) — the delivered moment has
  an update for one part of a task; [0048](0048-end-user-docs-in-the-doc-tool.md) — an end-user page
  is published once every part it describes is live

## Context

A field report from an adopting project on ClickUp (issue #233). One tracker task became two spec
folders and two pull requests: the first indexed new data and let editors link it, the second showed
it on the site.

- **The framework knew about split features, but only for their contract.** `related-specs` names a
  provider and its consumers (0050). Nothing said that two folders were parts of one task, in which
  order, or what each let people do.
- **The delivered step had two outcomes:** live, so post the delivered update and move the status; or
  not live, so do nothing. Neither fits a first part that's live while the second isn't.
- **Nobody told the editors.** They could use the first part as soon as its manual steps were done,
  and its review update had said they'd hear. The second part's session noticed the gap later.
- **The end-user page covered both parts,** so it had to wait for the second. The project wrote that
  rule into its own settings, since the skill had none.

## Decision

- **`parts:` in `spec.md`'s frontmatter lists every part of the task,** in the order they go live, the
  same list in each part's spec: the folder, or `to come`, and what people can do once it's live. A
  later part's spec copies the list and brings it up to date, and the newest part's list counts.
  `/adf:write-spec` fills it in, and `@adf:spec-analyzer` flags a spec whose `tracker:` link another
  folder shares while `parts:` leaves that folder out.
- **A part that goes live while another isn't gets its own update:** what they can do with it now, how,
  and what the next part brings. It posts on its own, as the delivered update does, and the task's
  status stays. It adds no gate.
- **The task is delivered once every part is live,** whichever goes last. Then the delivered update
  posts, and the status moves.
- **A part nobody can use on its own gets no update,** such as a migration or a service the next part
  calls. The report says so.
- **A part's update tells what an earlier one didn't:** an earlier part that went live after its
  close-up, with no update, is told in the next.
- **`/adf:end-user-docs` publishes a page once every part it describes is live.** Until then, the
  part's update says how to use it in a sentence or two.

## Consequences

- **Positive:** the people who asked can start using a part the day it works, and the task isn't
  closed with half of it still to come.
- **Negative / cost:**
  - **One more field to keep,** the same list in two or three specs. A merged spec's copy goes stale
    when a later part changes the plan, which is why the newest list counts.
  - **One more update on a task in parts,** for each part but the last.
  - **A task in parts with no spec folder has no list.** In the fast and careful lanes, the developer
    says that more is coming.

## Alternatives considered

- **Put the order in `related-specs`.** It's a contract between a provider and its consumers, which can
  belong to different tasks, and `@adf:spec-analyzer` reads it as one. An order of delivery there
  would send it looking for contracts that don't exist.
- **Find the parts by their shared `tracker:` link alone.** A part that has no spec yet would be
  invisible, so the first part to go live would still close the task.
- **Number the parts ("1 of 2").** Parts can go live out of order, and "the last" would then be wrong.
  Every part live is a check anyone can make.
- **A fifth moment, `part-delivered`.** The developer would have to know which one to ask for.
  `delivered` reads the list and picks the update.
- **Move the task to another status when a part goes live.** The statuses between review and delivered
  are the team's (0059).
