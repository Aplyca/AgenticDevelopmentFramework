# The planned update's template

`/adf:stakeholder-update` reads this at step 1 for the **planned** moment: a full-lane task at its
first `/adf:write-plan` approval gate, or a full change request whose change alters what the
followers were told — what they'll get, or what they were asked to try. Any other change request
posts no planned update: the review update says what turned out different. It fills it in by its
style rules from the spec and the plan. Its draft goes in the gate's message, and the developer's
approval of the plan is the yes to its exact text: it posts then, before the docs and the
implementation start. A change the developer asks for at the gate changes the draft too, and the
gate shows it again.

```markdown
Hi all,

The plan for <topic> is agreed. <The solution, in their terms: what we'll build or change, and how
people will use it — two or three sentences.>

<What changed since our last update — the outcome, or what's included — only when something did.>

<What happens next, in the project's status words — e.g. we'll share a preview to try once it's
ready.>

Thanks!
```

- **Add only what's new.** The started update told the problem and the expected outcome; don't tell
  them again. A task with no started update on it says the problem in one sentence first.
- **The solution in their terms:** pages, screens, and what people do or see — never the spec's
  technical design, tasks, tests, or file names. Those are the plan's, for the developer.
- **The scope the spec settled** goes in the second paragraph only where it differs from the started
  update — something added, something left out — so nobody expects what was ruled out.
- **Delivered in parts** (`parts:` in the spec): say so, and what each part brings, in order. A later
  part's gate says only what changed.
- **No dates,** unless the developer gives one.
- **Questions for the requester** aren't part of this update: they're a second message, a draft for
  the developer's yes, as in `review.md`.

## Rationalizations (do not accept these)

| Agent says... | Why it's wrong |
|---|---|
| "I'll post it once the plan is approved, then show it" | Its text is approved at the gate, with the plan, so the developer reads it before it goes out under their name. |
| "I'll list the tasks so they see the plan is thorough" | Tasks and tests are the plan's, for the developer. The followers need the solution and what it means for them. |
| "I'll restate the problem so the update stands alone" | The started update told it. Followers read the thread; each update adds what's new. |
