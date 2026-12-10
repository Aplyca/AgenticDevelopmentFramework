# The review update's template

`/adf:stakeholder-update` reads this at step 1 for the **in review** moment, and fills it in by
its style rules. It's the business side of the handoff: what changes for the people who use the
system, and what they can try. How it was built, tested, and should be reviewed is in the pull
request, for the developer.

## When it goes out

The requester tries only what the developer has reviewed: they're the last person to check it
before the followers do.

- **Draft it when `/adf:open-pr` marks the pull request ready,** and show it in that report with its
  screenshots, each file's path beside its place.
- **Post it on the developer's word,** once they've reviewed the change on the preview — "post it",
  or `/adf:stakeholder-update review <task>` from any session. Their word is the yes to the text
  they saw, with the screenshots they kept: they can drop any of them, or the update.
- **A fix they ask for first** goes on the branch (`/adf:open-pr refresh`), and the draft is
  written again for what the followers will try then. Nothing is posted for the version before it.
- **Nothing for the followers to try or see** — a change only the system notices, with nothing a
  person can use or check: write no review update, and say so in the report. The delivered update
  tells them.
- **Merged without the word:** the review update never goes out. The delivered update says what
  changes for them, since no earlier update did, and your report says in a line that the review
  update wasn't posted.

The task's move to the review status doesn't wait: it happens when the pull request turns ready, as
`SKILL.md` § Status moves says.

```markdown
Hi all,

<Topic> is ready to try. <What turned out different from the earlier updates — only when something
did.>

You can try it on the [preview](<the stable preview address, when there is one>):

1. <Where to go and what to do, in their terms> — <what they should see>.
   <The screenshot of what they should see, for a change they see.>
2. <…>

<What isn't in it yet, or what to ignore on the preview — only when it matters.>

<What happens next, in the project's status words — e.g. the team is reviewing it; once you're happy
with it, it goes live with the next release.>

For reference, the change is in this [pull request](<link>).

Thanks!
```

- **Add only what's new.** The earlier updates told the problem, the outcome, and the solution; the
  steps show what changed. A task with no earlier update on it says what changes for visitors or
  users in the first paragraph instead.
- **With no preview,** say where they'll see it once it's live, and leave the steps out.
- **Requesters can't open pull requests** (`docs/TRACKER-INTEGRATION.md` § Stakeholder updates):
  word the last line for the team — "For the team's reference: <link>".
- **A change people see** — a new control, layout, or flow — carries its screenshots, around three,
  each beside the step it shows (`screenshots.md`).
- **The preview can't show it yet** — it appears once the requester's team enters data, as a new
  filter does: say so, show it in the screenshots, which `screenshots.md` then takes locally, and
  say what to enter to see it on the preview.
- **Questions for the requester** aren't part of this update. They're a second message, a draft for
  the developer's yes:

  ```markdown
  Hi all,

  <N> questions on <topic>:

  1. **<Topic>:** <direct question, with the options and links>?

  Thanks!
  ```

## Rationalizations (do not accept these)

| Agent says... | Why it's wrong |
|---|---|
| "My tests and the preview walk passed, so I'll post it now" | Then the requester tries a version the developer hasn't reviewed, and a fix they ask for makes the update wrong. It waits for their word. |
| "The numbered steps describe it well enough; no screenshots" | A new control described in words is hard to picture and harder to approve. A change people see carries them; the developer drops what they don't want. |
| "There's nothing to try yet, but I'll post that it's in review" | A review update with nothing to try is noise for every follower. Write none; the delivered update tells them. |
| "I'll explain the problem and the fix again, so it stands alone" | The earlier updates told them; followers read the thread. Say what to try and what turned out different. |
| "I'll link the PR in every update so they can see the work" | Only the review update carries it, for reference. Elsewhere, link pages they can act on. |
| "I'll add how I tested it, so they trust the result" | That's technical communication, and it lives in the pull request. The ticket says what changes for them and what to try. |
