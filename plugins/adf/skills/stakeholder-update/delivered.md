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

## One part of the task

The spec's `parts:` lists more than one, or the developer says more is coming. Take the list from the
newest part's spec, and check each part as `SKILL.md` § Live says: its pull request merged, the
change live, its manual steps done. What the developer says wins over the list: a part they dropped
isn't waited for.

- **Every part is live:** the task is delivered. Post the update above — that all of it is live, and
  what this last part adds — and move the status.
- **Another part isn't:** post this one, on its own like the delivered update, and leave the task's
  status where it is; an issue stays open.

  ```markdown
  Hi all,

  The <first> part of <topic> is live: <what they can do with it now, with the live page>. <What
  turned out different from the earlier updates — only when something did.>

  <How to use it: the [usage guide](<link>), or a sentence or two.>

  Still to come: <what the next part brings, in their terms>.

  Thanks!
  ```

- **What they can do now** is the point: "your team can start linking topics to articles", not
  "the topics index is ready".
- **An end-user page that covers a part still to come** isn't published yet (`/adf:end-user-docs`):
  say how to use this part in a sentence or two, instead of a link.
- **An earlier part went live with no update** — its manual steps were done after its close-up: this
  update tells it too.
- **Nobody can use the part on its own** — a migration, a service the next part calls: post nothing,
  and say so in your report.

## Rationalizations (do not accept these)

| Agent says... | Why it's wrong |
|---|---|
| "It merged, so I'll post the delivered update and close the task" | Delivered means live. Until § Live says it is, post nothing and move nothing: acceptance testing and release are the developer's statuses. |
| "It's only one part, so I'll tell them when the whole task is live" | They can use it today, and the review update said they'd hear. In a field case, editors could already use the first part, and no update said so. |
| "This part is live, so the task is delivered" | They asked for the whole task. The status moves, and an issue closes, once every part is live. |
| "It's probably live by now" | State the status you verified, in the project's words. A wrong "live" costs more than a correct "in review". |
