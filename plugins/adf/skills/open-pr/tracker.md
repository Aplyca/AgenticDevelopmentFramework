# The tracker task, once the pull request is ready

`/adf:open-pr` step 9, for work that came with a tracker task — a ClickUp task, a GitHub or GitLab
issue. A draft that stays one leaves the task where it is, with no review update.

- **The status:** move the task to the project's review status on your own — no yes needed, and no
  skill to load — as `docs/TRACKER-INTEGRATION.md` § Rules for agents says: the task's own status for
  the moment, through the project's tracker tool, read back, forward only; the status alone, in a
  call of its own. The task the developer handed this session is theirs to move, assigned to them or
  not. One line says so.
- **The review update** (`/adf:stakeholder-update review`): for the task's followers, what to try on
  the preview and what turned out different from the earlier updates — not the problem or the
  solution again — with the pull request link for reference, which relates the two, and the
  screenshots of a change people see. **Draft it now, and post it on the developer's word,** once
  they've reviewed the change on the preview: the requester tries only what the developer has
  reviewed. `/adf:stakeholder-update review` says when it goes out, and when none is written.
  Questions for the requester are a second message, a draft for the developer's yes; so is every
  message when § Stakeholder updates says *Updates post: on the developer's yes*.
- **Can't write** — no tracker tool, or only one built into the host app: the report opens with the
  status to set and the update's text to paste.

**In the report** (step 10): what you did on the task — the status — then the review update's draft
in full, with each screenshot's path beside its place, and its one question, last: "Once you've
reviewed it on the preview, post this on the task?" — with the screenshots they keep. With none
written, say why in a line. A tracker you couldn't write to leads the report instead.

Before the report, check:

- [ ] Once the pull request was ready, the task moved to the review status on its own, and the review update — the preview and what to test there, what turned out different, the pull request for reference, the screenshots of a change people see — was drafted and shown in the report, to post on the developer's word
- [ ] Nothing that asks the requester for something was posted without the developer's explicit yes on the exact text; with no tracker tool that can write, the report opened with the status to set and the text to paste

## Rationalizations (do not accept these)

| Agent says... | Why it's wrong |
|---|---|
| "My tests and the preview walk passed, so I'll post the review update now" | The requester would try a version the developer hasn't reviewed, and a fix they ask for makes it wrong. Draft it; it posts on their word. |
| "The pull request is still a draft, but the work is done — I'll move the task to review" | Review means a person can review it now. A draft moves nothing and posts nothing; the task moves once the pull request is ready. |
