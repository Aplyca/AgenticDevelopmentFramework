# Refresh — keep your pull request's description current

`/adf:open-pr refresh`, once a later push to your own open pull request — a draft, or one you marked
ready — changes what its description says:
a fix or a change request the developer asked for, a sync with the base branch, new gate results.
Editing your own pull request's description is upkeep: it takes no prompt.

**A fix the developer or a reviewer asks for** — or one for a failing check or a review comment
that `/steward` or the desktop app's Auto-fix woke you for — goes on the same branch: the full gate
and the record (`/adf:open-pr` step 2) before the push — a watcher's own steps leave them out;
start the environment again and walk it locally when a person sees the change; push, refresh the
description (the steps below), test and review the preview again, and stop the environment once
the checks pass; a pull request already ready stays ready, and the reviewer who asked is requested
again (step 7).

1. **Check the pull request:** `gh pr view <n> --json state,isDraft,body`. Merged or closed: stop and
   say so — never edit it or push to its branch. Ready or draft, it's still yours to keep current:
   the markers say which sections are.
2. **Check the record** the push left in the spec folder: a fix's task ticked; a change request's
   tasks and gate results; `status: implemented` again once a full change request's gate results are
   in. Commit and push what's missing before the description: the merge takes the record as the
   branch has it. A full change request still under way keeps its status, and the description says
   the pull request waits for it.
3. **Fetch the current body** into a file and work from that copy, never from what you wrote last:
   people edit descriptions.
4. **Rebuild only the sections you own,** the text between each `<!-- adf:<section> -->` and its
   `<!-- /adf:<section> -->`: *What changed and why*, *How to review and test* (*How to verify*, on a
   pull request opened before the rename — its marker is the same), and *Verified / not verified*.
   - **From the record, not from memory:** `tasks.md` § Gate results and the spec's change requests —
     what this pull request now delivers, with what the latest `CR N` changed. In the fast and
     careful lanes, the light `CR N` and the gate you just ran.
   - **Everything outside the markers stays byte for byte:** the traceability lines, checked boxes,
     a reviewer's notes, screenshots. *Follow-ups* only gains a line for something new you found, or
     a tick and link for one the developer had filed as an issue; *Manual steps*, a line for a step
     the change now needs, or a tick for one you checked. Never remove one.
   - **A body without the markers** — opened before the template had them, or rewritten by hand — is
     all the people's: show the sections you'd replace, and apply only on the developer's yes.
5. **Show the description's diff** before you apply it, old against new:
   `git diff --no-index <old> <new>`. Sum it up in your report, so the developer sees what changed.
6. **Apply it** without waiting: `gh pr edit <n> --body-file <new>`. The title changes only when the
   scope did. When the change is one a person sees, recheck the preview (`/adf:open-pr` step 7).
7. **Still a draft?** Once the push's CI and the preview recheck pass, check `/adf:open-pr` step 8's
   conditions again and mark it ready when they hold, then request the reviewers. One already ready
   stays ready: when the fix answers someone's review, request that reviewer again —
   `gh pr edit <n> --add-reviewer <name>`. Either way,
   once it's ready, stop the local environment you started again for the fix — a stop, as step 8 says: nothing removed.

## Rationalizations (do not accept these)

| Agent says... | Why it's wrong |
|---|---|
| "I pushed the fix; the description can stay as it was" | Then it describes code that's gone, and the reviewer reads it first. After a push that changes what it says, refresh it. |
| "I'll rewrite the whole description from what I know now" | People edit descriptions: a reviewer's note, a ticked box, a screenshot. Rebuild only the sections between the markers, from the current body. |
