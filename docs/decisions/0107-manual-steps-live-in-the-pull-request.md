# 0107: Manual steps are planned in `plan.md` and tracked in the pull request, never as tasks

- **Status:** accepted
- **Date:** 2026-12-10

## Context

- **Some changes work only once a person does something outside the repository:** a search index's
  settings, a CMS block's fields, a webhook, a dashboard toggle
  ([#228](https://github.com/aplyca/AgenticDevelopmentFramework/issues/228)). In an adopting
  project, the plan listed two such steps as developer tasks in `tasks.md`, marked "after the
  merge". The framework had no place for them:
  - `/adf:open-pr` step 2 wants every task ticked, or struck through as a follow-up, before the
    push. A step that can only happen after the merge is neither.
  - After the merge, `tasks.md` can't be ticked without another pull request.
  - `/adf:wrap-up` step 3 read an unticked task as a record the merge left short.
  - The delivered step checked that the code was live, not that the change worked.
- **What it cost:** the close-up ran with both steps open, and the developer found them the same
  day, troubleshooting why the feature didn't work. The merged `tasks.md` still shows them unticked.
- **Some come before the review.** In the same project, the preview needed a CMS block's setting
  before the new filters showed. The agent held the review update until the developer made it, and
  a page cached from before the step still showed the old state.

## Decision

- **A manual step isn't a task.** A task is ticked in the commit that does it; a manual step has
  no commit. `tasks.md` holds none.
- **`plan.md` § Rollout & deployment names each one:** the step, who does it (a role), how to check
  it, and its moment — before the review, or after the merge. With no plan, the pull request alone
  holds them.
- **The pull request tracks them,** in a `## Manual steps` section of the description, one line
  each. A description can still change after the merge, so a step is ticked there once the agent's
  check sees it done. The agent adds lines and removes none; `refresh` keeps them.
- **Before the review:** part of the preview's test. `/adf:open-pr` keeps the pull request a draft,
  with no review update for the requester, until each one is done and checked; its report names the
  step that holds it.
- **After the merge:** `/adf:wrap-up` names the open ones first in the close-up, checks each one the
  developer reports done, and ticks it. They don't stop the close-up. The delivered step, in
  `/adf:wrap-up` and `/adf:stakeholder-update`, waits while one is open.
- **The check looks past caches:** the setting as the service holds it now, through a connected
  server when the project has one, or the page as served now.
- **The detail lives in reference files** (`open-pr/manual-steps.md`, `wrap-up/manual-steps.md`),
  read only when a change has manual steps
  ([decision 0063](0063-reference-files-and-status-moves-in-the-calling-skill.md)). Both `SKILL.md` files carry
  a pointer, and the room for it came from trimming text their other steps already say.

## Consequences

- **Positive:**
  - The developer hears about each step while the task is still in mind, and the requester never
    tries a change that can't work yet.
  - The record stays true after the merge: the pull request says which steps are done.
  - The delivered update says the change works, not just that its code shipped.
- **Negative / cost:**
  - One more section in the pull request template and the description, mostly `- none`.
  - A step that can't be checked from the agent's side (a setting no server reads, a page behind a
    sign-in) depends on the developer's word and a page as served.
  - Specs written before this keep their manual steps in `tasks.md`; `/adf:wrap-up` moves an open one
    to the description instead of calling it a miss.

## Alternatives considered

- **A *Manual steps* phase in `tasks.md`, accepted unticked by `/adf:open-pr`.** Rejected. The merged
  file would show them open forever, or need a pull request to tick them.
- **Record completion on the tracker task or in a pull request comment, as #228 proposed.**
  Rejected as the main record. Not every task has a tracker, and a comment can't be ticked; the
  description's checklist works on both hosts. The delivered update, on the tracker, still waits for
  the steps.
- **Hold only the review update, and mark the pull request ready.** Rejected. Ready means the
  agent's tests passed, and a step before the review is part of the preview's test.
