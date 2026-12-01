# The description's sections

`/adf:stakeholder-update` reads this at step 6 when `docs/TRACKER-INTEGRATION.md`
§ Stakeholder updates lists **Description sections**: the sections you keep in the task's
description, below the requester's text — such as *Done when*, *Not included*, *Links*. The
description holds what's agreed now; the comments tell what happened.

## When

- **Their first text** goes with the update that first settles what they hold:
  - **the fast and careful lanes:** the started update. It posts on its own; the sections' first
    text is a draft for the developer's yes, ending the turn's last message, and the work goes on
    meanwhile;
  - **the full lane:** the planned update. Their draft goes in `/adf:write-plan`'s gate message
    beside it, and approving the plan is the yes to both.
- **Kept current.** Once their first text was approved on the task, change a section on your own
  at each moment that changes what it holds, and say so in one line: the preview and the pull
  request under *Links* at review, a change request's new scope, the usage guide's link at
  delivered. Under **Updates post: on the developer's yes**, every change is a draft first.

## What goes in

Each section under its heading from the setting, short, in the followers' terms — the style rules
of the updates apply:

- **Done when** — the outcome, as statements anyone can check on the site: the triage's "done when",
  or the spec's acceptance criteria in their words.
- **Not included** — what's out, so nobody expects it.
- **Links** — the preview, the pull request (worded as the review update words it), the usage guide.
- **Another heading the project names** — what its name says, from what the triage and the spec
  agreed. One you can't fill from that stays out, and your report says why: never a guess.

When a section changes, the next update says what changed, not the whole section again.

## Writing them

1. **Read the description right before each edit,** whatever the time since the last read: the edit
   replaces the whole description, and a copy read earlier would erase what the requester changed
   since.
2. **The requester's text stays as it is,** character for character. Your sections go below it,
   each under its heading. A section the requester wrote under one of those headings is theirs:
   leave it, and say in your report what you'd have added.
3. **An edit that would lose something isn't yours to make.** When the description holds what the
   tools' edits drop — a mention, a pasted image, a link preview (**Editing posted text**) — show the
   sections' text, and the developer pastes it in the tracker. The same with no tool that can write.
4. **Write it through the project's tracker tool,** the description alone, in a call of its own.
5. **Read it back:** the requester's text unchanged, your sections as written. If anything of theirs
   came out different, open your report with it and the text as it was, so the developer restores it.

## Rationalizations (do not accept these)

| Agent says... | Why it's wrong |
|---|---|
| "I'll tidy the requester's text while I'm in there" | It's theirs. Only your sections change. |
| "I read the description an hour ago — I'll edit from that copy" | The edit replaces the whole text. Read it right before, or a change the requester made since is gone. |
| "I'll put the spec in the description so it's complete" | The description holds what the followers need: the outcome, what's out, the links. The spec stays in the repository. |
| "The section changed, so I'll repeat it in the update" | The update says what changed; the description holds the rest. |

## Red flags (stop and reassess)

- An edit that would change a word of the requester's text.
- A description edit from a copy read before this step.
- A section's first text written on a task with no approval of it.
