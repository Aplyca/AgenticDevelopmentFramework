# Manual steps at the close-up

`/adf:wrap-up` reads this at step 2 when the merged pull request's `## Manual steps` has an
unchecked line, or `tasks.md` has an open task that's really a manual step: something a person does
outside the repository for the change to work — a search index's settings, a CMS block's fields, a
webhook, a dashboard toggle (`specs/README.md` § Manual steps). No commit could do it, so the merge
can't have.

- **Not left over.** They don't stop the close-up, and nothing in it waits for them. They lead the
  close-up's list (step 5): each step, who does it, and that the change won't work until it's done.
- **A step before the review, still open,** merged without its check, and the preview it was for is
  gone. Say so once, and ask whether production needs it too: if it does, it's a step after the
  merge.
- **A manual step written as a task** in `tasks.md` — a spec from before they had their own section
  — isn't a record the merge left short. Add it to the description's `## Manual steps` (the section
  too, when the description has none), as a step after the merge, and leave the merged `tasks.md` as
  it is.
- **Done now, or later.** When the developer says one is done — before the yes, or in the same
  reply — check it as its line says, past any cache: the setting as the service holds it now,
  through a connected server when the project has one, or the live page as served now — a reload
  that bypasses the cache, a fresh query. Seen done: tick its line
  (`gh pr edit <n> --body-file <file>`, from the current body, that line alone; on GitLab,
  `glab mr update <n> --description-file <file>`). Not seen: say what you saw, and where; the line
  stays open. The merged pull request's description is where it's ticked: it can still change, and
  `tasks.md` can't without another pull request.
- **The delivered step waits** (step 3) while a step after the merge is open, as it does for a change
  that isn't live: post nothing, move nothing, and say once, in one line, which steps hold it, and
  that `/adf:stakeholder-update delivered <task>` runs it once they're done, from any session.
- **The report** (step 6.6) says which steps were checked and ticked, and which are still open.

Before the report, check:

- [ ] Every open manual step led the close-up's list, with who does it; none stopped the close-up
- [ ] A line was ticked only once your check saw the step done, past any cache; the delivered step waited while one after the merge was open

## Rationalizations (do not accept these)

| Agent says... | Why it's wrong |
|---|---|
| "The steps are outside the repository, so they're the developer's business" | The change doesn't work until they're done. The close-up names them while the developer still has the task in mind; found later, they cost an afternoon of troubleshooting. |
| "It's live, so the delivered step runs" | Live code that waits on a step outside the repository isn't usable yet. Delivered waits for every step after the merge. |
| "The open task in `tasks.md` is a record the merge left short" | A manual step was never a task: no commit could do it. Move it to the description's `## Manual steps`, where it can be ticked. |
