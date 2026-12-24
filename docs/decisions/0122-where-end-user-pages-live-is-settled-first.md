# 0122: Where end-user pages live is settled when the module is added, and a guide is a page of the doc its readers already use

- **Status:** accepted
- **Date:** 2026-12-24
- **Amends:** [0048](0048-end-user-docs-in-the-doc-tool.md) — the end-user doc and the drafts location
  are asked for at the install, a team may keep its drafts in the end-user doc, and a new doc is
  created only when the developer names it

## Context

A field report from an adopting project on ClickUp (issue #232). An upgrade added the `end-user-docs`
module and filled in only the doc tool. The end-user doc and the drafts location stayed as
placeholders, though the team already had a Doc of editors' guides, one page per feature. The first
feature with a guide ran into three gaps:

- **The page was marked Not applicable while the settings were empty.** The guide went out as a
  comment on the task, and the page came later, as a change request.
- **The agent created a Doc for the drafts,** at a folder's root, away from the guides. The developer
  had the draft moved into the guides' Doc, as a `[Draft]` page.
- **The stray Doc couldn't be cleaned up from the session.** Archiving it through the ClickUp server
  returned success, but search still listed it, so the developer checked it by hand.

The skill did turn placeholders into questions, but only when it ran: in the middle of a feature,
with the spec already approved around them.

## Decision

- **`/adf:adopt` and `/adf:upgrade` ask where the pages live when they add the module.** They list the
  docs the team already has and ask for the end-user doc and the drafts location, each with a
  recommended answer. An upgrade asks in the round it already has for its approval, so it adds no
  stop. Left unanswered, each stays a `TODO(team)` with a follow-up in the pull request.
- **`/adf:end-user-docs settings` settles the same two,** for a project that has the module and never
  answered. The skill reads the same steps before a first draft when they're missing.
- **A guide is a page or subpage of the end-user doc,** and a draft is a page in the drafts location. A
  new doc is created only when the developer names it: its name, its place, and who can see it.
- **Drafts can live in the end-user doc,** as `[Draft]` pages where the final ones will go, when the
  team accepts that its readers see them. A private doc is still the recommendation when that doc is
  shared outside the team.
- **An empty setting is a question, never a reason for Not applicable.** `/adf:write-spec` asks it in
  its own round.

## Consequences

- **Positive:** the first draft lands beside the guides people already read, and the spec says whether a
  page is needed before anyone asks where it goes.
- **Negative / cost:**
  - **Two more questions at the install,** when the developer may not know the answer yet. The
    follow-up keeps them from being forgotten.
  - **Readers of a doc that holds its own drafts see features they can't use yet.** The `[Draft]` in
    the name says so, and the team chose it.
  - **A draft of a change to an existing page stays in the doc after it's published,** until the
    developer deletes it: the skill can't.

## Alternatives considered

- **Keep drafts out of the end-user doc always,** as 0048 decided. The field team moved its draft there
  anyway. When a guide's readers are the team that asked for the feature, one doc can serve them
  better than two.
- **Have `/adf:upgrade` list a `settings` follow-up and ask nothing.** The first feature could start
  before anyone runs it, which is how this happened.
- **Pick the doc from the tracker without asking.** Several docs can look like guides, and a page in the
  wrong one reaches the wrong readers.
