# The started update's template

`/adf:stakeholder-update` reads this at step 1 for the **started** moment — right after
`/adf:triage`, with the task's move to in progress — and fills it in by its style rules. It posts on
its own, unless the project's **Updates post** setting says to ask. An answer-only task has no
started update: its answer is its one message.

```markdown
Hi all,

We're working on <topic>. <The problem, as we understand it, in their terms — one or two sentences.>

<What you'll get: the expected outcome — what visitors or users will be able to do or see.> <How
we'll do it, in one sentence of their terms — fast and careful lanes only.>

<Not included: what's out of this task — only when someone could expect it.>

<A finding worth knowing now, with a link — only when there is one: it exists already, it was
declined before, a risk.>

Thanks!
```

- **The full lane:** leave the solution out — it's designed in the spec and plan, and the planned
  update carries it once the plan is approved. One sentence says so: "We'll share the approach once
  the plan is agreed."
- **What we understood** comes from the triage: the request in the requester's terms, not the
  task's description repeated back. **The outcome** is the triage's "done when", in what people see.
- **Questions for the requester** aren't part of this update, so it doesn't wait for an answer.
  They're a second message, a draft for the developer's yes, as in `review.md`.

## Rationalizations (do not accept these)

| Agent says... | Why it's wrong |
|---|---|
| "I'll post 'we've started' so they know" | The status change says that. The started update says what we understood, what they'll get, and what's out. |
| "The full-lane approach is clear to me — I'll put it in" | Not before the gate. The plan can change it, and a solution walked back in front of the followers costs more than one that waits for the planned update. |
| "I'll greet the requester by name" | Every follower of the task reads it. Open with "Hi all"; a person who must answer a question is its assignee. |
| "I'll draft it and wait for a yes, to be safe" | It informs, so it posts on its own. Only the questions wait for the developer. |
