# The review update's template

`/adf:stakeholder-update` reads this at step 1 for the **in review** moment, and fills it in by
its style rules. It's the business side of the handoff: what changes for the people who use the
system, and what they can try. How it was built, tested, and should be reviewed is in the pull
request, for the developer.

```markdown
Hi all,

<Topic> is ready to try. <What turned out different from the earlier updates — only when something
did.>

You can try it on the [preview](<the stable preview address, when there is one>):

1. <Where to go and what to do, in their terms> — <what they should see>.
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
- **Questions for the requester** aren't part of this update: it posts on its own. They're a second
  message, a draft for the developer's yes:

  ```markdown
  Hi all,

  <N> questions on <topic>:

  1. **<Topic>:** <direct question, with the options and links>?

  Thanks!
  ```

## Rationalizations (do not accept these)

| Agent says... | Why it's wrong |
|---|---|
| "I'll explain the problem and the fix again, so it stands alone" | The earlier updates told them; followers read the thread. Say what to try and what turned out different. |
| "I'll link the PR in every update so they can see the work" | Only the review update carries it, for reference. Elsewhere, link pages they can act on. |
| "I'll add how I tested it, so they trust the result" | That's technical communication, and it lives in the pull request. The ticket says what changes for them and what to try. |
