# Manual steps

`/adf:open-pr` reads this at step 2 when `plan.md` § Rollout & deployment lists manual steps, or the
change needs one: something a person does outside the repository for it to work — a search index's
settings, a CMS block's fields, a webhook, a dashboard toggle (`specs/README.md` § Manual steps).

A manual step has no commit, so it's never a task, and step 2's record doesn't wait for it. Its
moment is **before the review**, when the preview needs it for the requester to try the change, or
**after the merge**, when production does.

- **The description (step 4):** its `## Manual steps` section, one line each:
  `- [ ] <before the review | after the merge> — <the step> — <role> — check: <how>`. From the plan,
  or, with no plan, from what the change needs. A step you find later is added at once. The section
  is outside the `adf:` markers: you add lines and tick them, never remove one.
- **Who does it:** the role the plan names. A step that writes to a shared service is theirs, even
  when a connected server could make it: you make it only on the developer's yes, naming the write
  and where.
- **Before the review (step 7):** part of the preview's test. When its line is still open, check
  whether it's done (below): the developer may have done it while you implemented. Done: tick the
  line and walk the flow that needed it. Not done: the pull request stays a draft (step 8), with no
  tracker update (step 9), and the report (step 10) names the step, who does it, and that you'll
  check it, walk the flow, and mark it ready once they say it's done.
- **After the merge:** nothing to do now but the line. The report says, in one line, that
  `/adf:wrap-up` checks them after the merge, and that the delivered step waits for them.
- **The check looks past caches.** Read the setting as the service holds it now — through a
  connected server when the project has one — or the page as served now: a reload that bypasses the
  cache, the CMS's own revalidation, a fresh query. A page cached before the step still shows the
  old state; after a bypass, the old state means the step isn't done, or isn't the right one: say
  what you saw, and where.

Before the report, check:

- [ ] Every manual step is a line under `## Manual steps` with its moment, who, and its check — none is a task in `tasks.md`
- [ ] A line is ticked only once your check saw the step done, past any cache; an open step before the review keeps the pull request a draft, and the report names it

## Rationalizations (do not accept these)

| Agent says... | Why it's wrong |
|---|---|
| "It's in the plan, so it's a task in `tasks.md`" | A task is ticked in the commit that does it. A manual step has none, and after the merge the branch can't change. The pull request's line can. |
| "The developer said it's done, so I'll tick it" | Tick it once your check sees it, past any cache. A step made on the wrong environment, or hidden by a cache, looks done from the chat. |
| "The page still shows the old state, so the step didn't work" | A page cached before the step shows the old state either way. Bypass the cache first, then judge. |
| "The code is ready, so I'll mark it ready and let the requester wait for the step" | The requester tries it once the review update posts. A step before the review is part of the preview's test: until it's done, the change doesn't work there. |
