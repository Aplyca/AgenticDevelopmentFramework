# The delivered update's template

`/adf:stakeholder-update` reads this at step 1 for the **delivered** moment — the change is live
(`SKILL.md` § Live), or the answer is given — and fills it in by its style rules.

```markdown
Hi all,

<Topic> is live. <What visitors or users get now, with the live page.> <What turned out different
from the earlier updates — only when something did.>

<How to use it: the [usage guide](<link>) — only when the task has one.>

We noticed a few things along the way:

- **<Finding>** <one sentence, with a link — and whether we're handling it>.

Thanks!
```

- **Add only what's new.** The earlier updates told why it wasn't working or what was needed, and
  what we'd do. A task with no earlier update on it — it started before these updates, or the
  tracker wasn't connected — says both first, in one or two sentences, with links.
- **No review update went out** — the developer merged without posting it: say what changes for
  them in a sentence or two, as the review update would have.
- **An answer-only task:** the update is the answer, in the client's terms; drop "is live" and what
  doesn't apply. It's a draft, posted on the developer's yes.
- **Asked for before it's live:** say what's live and what's pending, in the project's status words,
  and leave the task's status where it is.
- **Questions for the requester** aren't part of this update: it posts on its own. They're a second
  message, a draft for the developer's yes, as in `review.md`.

## Rationalizations (do not accept these)

| Agent says... | Why it's wrong |
|---|---|
| "It merged, so I'll post the delivered update and close the task" | Delivered means live. Until § Live says it is, post nothing and move nothing: acceptance testing and release are the developer's statuses. |
| "It's probably live by now" | State the status you verified, in the project's words. A wrong "live" costs more than a correct "in review". |
