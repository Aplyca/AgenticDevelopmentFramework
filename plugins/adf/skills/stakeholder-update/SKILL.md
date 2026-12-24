---
name: stakeholder-update
description: Write the stakeholders' update on a tracker task (a ClickUp task, a GitHub or GitLab issue) in their terms, at four moments — started, planned (full lane), in review, and delivered once the change is live. Use when /adf:triage, /adf:write-plan's approval gate, /adf:open-pr, or /adf:wrap-up reaches its moment, when a merged change goes live, or when asked to update or reply to the client, stakeholder, or requester on a task. `guide` posts or updates the task's usage guide.
argument-hint: "[status] [started | planned | review | delivered] | guide [tracker task link or ID] [pull request number]"
---

> **Step 0 — which copy.** This is the packaged copy ([decision 0016](https://github.com/aplyca/AgenticDevelopmentFramework/blob/main/docs/decisions/0016-packaged-install.md)). Unless this project's instructions say "This project uses the packaged install", stop here: open `.claude/skills/stakeholder-update/SKILL.md` and follow that file instead — it's the version this project upgraded to. If it doesn't exist, the project doesn't use this skill: say so and stop.

> **The reference docs this file names are the plugin's copies,** in `${CLAUDE_PLUGIN_ROOT}/docs/` — outside this project, which keeps none in its own `docs/`. Read them at the full paths given.

# Stakeholder Update

Write the messages that keep the client informed on their tracker task — a ClickUp task, a GitHub
issue, a GitLab issue. "Client" means whoever asked for the work — a customer, a product owner,
another team.

**The ticket is for business communication with stakeholders; the pull request is for technical
communication with the developer** ([decision 0073](https://github.com/aplyca/AgenticDevelopmentFramework/blob/main/docs/decisions/0073-the-ticket-for-stakeholders-the-pull-request-for-the-developer.md)).
The update says what changes for the people who use the system, in their terms, and never goes on
the pull request; the review instructions, the tests, and the diff stay there (`/adf:open-pr`).

**The started and delivered updates post on their own,** once their moment is reached: they inform,
every claim verified, and your report shows the text you posted. **The review update posts on the
developer's word,** after their review. **The planned update is approved with the plan,** its draft
in the approval gate's message. **A message that needs something from the requester** — a question,
an action, a decision, an assignment — **is a draft in chat,** posted only on the developer's yes to
the exact text. When `docs/TRACKER-INTEGRATION.md` § Stakeholder updates says **Updates post: on the
developer's yes**, every message is a draft first.

**The task's status is not a message.** It moves with the work (§ Status moves), so the board shows
where the task is.

## Moments

Tracker-originated work — light changes included — updates its task at these moments
([decision 0100](https://github.com/aplyca/AgenticDevelopmentFramework/blob/main/docs/decisions/0100-stakeholder-updates-at-triage-and-the-gate.md)):

| Moment | When | Message |
|---|---|---|
| **Started** | Right after `/adf:triage`, with the move to in progress | The problem as we understand it, the expected outcome, what's not included, and a finding when there is one. The solution too, in the fast and careful lanes; in the full lane, it waits for the plan |
| **Planned** | Full lane: the first `/adf:write-plan` gate; a change request's only when it changes what they were told | The approved solution and what it means for users, and what changed since the started update |
| **In review** | Drafted at ready (`/adf:open-pr`); posted on the developer's word | What to try on the preview, screenshots of a visible change, what turned out different, and the pull request, for reference |
| **Delivered** | Once the change is merged **and live** (§ Live), or the answer is given | That it's live, what users get now, findings, next steps. The usage guide is brought up to date with it |

**Each update adds only what's new.** The problem is told once, in the started update; the solution
once, in the started (fast and careful lanes) or the planned update (full lane). A later update
retells either only when no earlier one on the task did.

**Between review and delivered, the task is the developer's.** Quality control, acceptance testing,
and release are statuses they set: never move the task to one, or back from one.

An answer-only task has no started or review update, though it moves to in progress: its delivered
update is the answer, in the client's terms — an analysis, an estimate, a recommendation. It's a
draft, posted on the developer's yes.

## Live

Delivered means the requester can use it, not that it merged. `docs/TRACKER-INTEGRATION.md`
§ Stakeholder updates › **Live when** says which: on the merge, on a release, or when the developer
says. No line: ask once. Verify it before the delivered update or the status — the live site shows
the change, or the release's deploy finished — and that no line under the pull request's
`## Manual steps` is open: until a person does those, the change doesn't work.

Merged but not live: post nothing and move nothing. Say once, in one line, that the delivered step
waits for the release, and that `/adf:stakeholder-update delivered <task>` runs it then, from any
session.

**One part of a task** (`parts:` in the spec) live while another isn't: post that part's update
(`delivered.md` § One part of the task), and leave the status. The task is delivered once every part
is live.

## Status moves

The status follows the work, on its own, by `docs/TRACKER-INTEGRATION.md` § Rules for agents. The
skill that reaches the moment makes the move in a step of its own, without loading this skill:
`/adf:triage` to the in-progress status once the triage is stated, `/adf:open-pr` to the review
status once the pull request is ready, `/adf:wrap-up` to the delivered status once the change is
live or an answer is delivered. `/adf:stakeholder-update status <moment>` makes a move too, when
asked or when one didn't happen at its moment — the delivered one after a release, with the
delivered update. For a move made here, read `<this skill's base directory>/status.md`.

## Project settings

Read these before writing:

- **Status words** — `CONTRIBUTING.md` § Status words for requesters (mapped to the branching model).
- **Links and the tracker's conventions** — `docs/TRACKER-INTEGRATION.md` § Stakeholder updates:
  whether updates post on their own, when a merged change is live, the links (live site, previews,
  CMS entries), the status for each moment and how to list them, and what the tracker does with pull
  request links, usage guides, images, mentions, task links, and edits.
- **The tracker tool** — the project's server in `.mcp.json`, or `gh` or `glab` when the tracker is
  GitHub or GitLab issues: `docs/TRACKER-INTEGRATION.md` § Issues as the tracker has each command.

## Steps

**With the argument `status`,** make only the move for the named moment, by `status.md` (§ Status
moves) — no draft, no message — and stop.

**With the argument `guide`,** read `<this skill's base directory>/guide.md`, follow it, and stop.

1. **Gather context.** Read the tracker task — again once an hour has passed since the last read
   (`docs/TRACKER-INTEGRATION.md` § Rules for agents) — description and every comment: who asked,
   what was agreed, and the updates already posted — the pull request, and the spec folder if there
   is one. Include all the work done for the task: content entered in the CMS, settings changed, and
   data fixed, as well as code. If you're unsure what non-code work was done,
   ask the developer. Name the moment — the argument, or where the work is — and read its template
   with these reads: `<this skill's base directory>/started.md`, `planned.md`, `review.md`, or
   `delivered.md`.

2. **Verify every claim.** Check each statement and finding against the live site, the preview, the
   CMS, or the pull request before including it. A finding you couldn't verify is left out or
   flagged to the developer — never stated to the client. State the status as it actually is, in the
   project's status words (§ Project settings) — "live" only as § Live verifies it. Don't give dates
   unless the developer provides one.

3. **Write the update** for its moment, following the style rules and the moment's template (step 1),
   in the language the client uses on the task.

4. **Take the screenshots** — for the review update of a change people see, and elsewhere only
   when words can't show a change; around three. Read
   `<this skill's base directory>/screenshots.md` first and follow it.

5. **Decide how it goes out.**
   - **A started or delivered update that only informs** posts on its own (step 6). If it also has
     questions for the requester, post the update now and make the questions a second message — a
     draft — so the update doesn't wait for an answer.
   - **The review update** is a draft, posted on the developer's word (`review.md`).
   - **The planned update** is a draft in `/adf:write-plan`'s gate message: the approval is the yes
     to its exact text, and it posts then. A change asked for at the gate changes the draft too.
   - **A draft, for the developer's yes:** an answer-only task's answer; a message that asks a
     question or needs an action or a decision, with its assignee; and every message when
     § Stakeholder updates says **Updates post: on the developer's yes**. Show the full draft in
     chat, as the last text of your turn — text written before a tool call can reach the developer
     only as a summary — with the screenshots' files, each path next to its placeholder.
     Always ask before posting a draft, even when the developer asked for the update, with the one
     question it needs: "Post this on the task and assign it to Dana?" The work goes on meanwhile;
     if the developer posts it themselves, nothing more is posted.

6. **Post it** — on its own, or on an explicit yes to the exact text and the assignee, as step 5
   says. A change to either is a new draft to approve.
   - **Through the project's tracker tool, as the developer** (`docs/TRACKER-INTEGRATION.md`
     § Rules for agents) — its server, or `gh` or `glab` for issues; never a tracker connector built
     into the host app. Before the session's first post, ask the tool who is signed in, and
     say which account will post.
   - **Can't post** — no tracker tool, or only a built-in connector: open your report with that, the
     text ready to paste and the status to set.
   - **Assign** a comment only when it asks a question or needs an action or a decision — to the one
     person who must answer, never one that posts on its own.
   - **Mentions, links to other tasks or comments, and images** depend on the tracker: when the
     comment has one, read `<this skill's base directory>/posting.md` before posting — the tracker's
     mention syntax, and the links and images the developer pastes when the tools can't carry them.
   - **Read it back** after posting: fetch the comment and confirm the author, the text, and the
     assignee came out as written — mentions, links, formatting. A correction edits that comment, so
     the client reads one version — through the tools only when the comment holds nothing an edit
     would lose (a mention, a pasted image, a link preview — § Stakeholder updates). Otherwise show
     the corrected text, and the developer edits the comment in the tracker.
   - **Show what you posted:** the text, in your report, with the comment's link — "Posted on the
     task:" — so the developer reads what went out under their name.
   - **Status:** already moved at its moment (§ Status moves). If it wasn't — the tracker wasn't
     connected then, or the release came after the wrap-up — move it now, by `status.md`. At
     delivered, when `/adf:wrap-up` called this, leave the move to it: it makes it after this post.
   - **At delivered,** bring the usage guide up to date when the task has one (`guide.md`).
   - **Description sections** — when § Stakeholder updates lists some, keep them with the update:
     read `<this skill's base directory>/description.md` first.

## Style rules

- **Write for the task's followers, not for developers:** business terms, the outcome first. Open
  with "Hi all", and name no one — no mentions in the text. A question only one person can answer is
  assigned to them (step 6).
- **Follow the moment's template, and add only what's new** (§ Moments).
- **Make it easy to read — a message, not a report.** Short paragraphs for why, what, and status,
  with no section headings. Bullets only for findings; a numbered list for direct questions.
- **Leave out technical detail.** No code, file or component names, queries, branches, or tool
  names. Explain causes and fixes in terms of pages and what visitors or users see. How it was
  tested and how to review it are the pull request's.
- **Add relevant links inline:**
  - the affected live pages
  - the preview — an example of the fix working, and in the review update, where to test — at the
    stable preview address when `docs/TRACKER-INTEGRATION.md` § Stakeholder updates names one: a
    deploy's own URL changes with the next push
  - in the review update only, the pull request, for reference — worded for the team when
    § Stakeholder updates says requesters can't open it
  - reference pages
  - the exact CMS entries the client would edit
  - in the delivered update, the usage guide — or the published end-user page, with the
    `end-user-docs` module, once `/adf:end-user-docs` has published it; never its draft, which end
    users can't open

  Don't link commits, branches, CI, or other internal tools in the client text.
- **Include only findings that matter to the client and are verified** — content gaps, content
  shared between pages or sites, branding or SEO issues, known limitations — saying whether we're
  handling each one.
- **Keep it short.** Leave out anything obvious, such as asking the client to check the links.
- **Run the prose pass** on every message before it's shown or posted: `${CLAUDE_PLUGIN_ROOT}/docs/PROSE-PATTERNS.md`.

## Rationalizations (do not accept these)

| Agent says... | Why it's wrong |
|---|---|
| "It has one question, so I'll post it all and assign it" | A question or an assignment is the developer's call. Post the outcome; the question is a second message, a draft. |
| "I'll also put it on the pull request, so the team has it" | The pull request is for the developer: review instructions and tests. A second copy of the client's text drifts from the one they read. |
| "The developer isn't assigned to the task, so I'll leave it alone" | The task they handed this session is theirs to move and update. Only another task asks first. |
| "The tracker isn't connected — I'll mention it at the end" | Then the ticket stays empty and nobody notices. Open the report with what to set and the text to paste. |
| "It posted without an error, so it's right" | Read it back. Mentions, links, and formatting can come out different. |
| "The tracker connector in the app is already signed in, so I'll post through it" | It may be signed in to someone else's account. Post through the project's tracker tool, once you've said which account posts. |

## Red flags (stop and reassess)

- A claim in the update that you haven't verified yourself.
- Code, branch, file, or tool names — or how it was tested — in the client-facing text.
- A question to the client that the spec or the tracker thread already answers.
- You're about to post, on your own, a message that asks the requester something or assigns it to them.
- You're about to change an assignee, priority, due date, or time entry without the developer's explicit yes.
- You're about to post the delivered update, or move the task to delivered, for a change that merged but isn't live, or while another part of the task isn't.
- You're about to move the task to, or back from, a quality-control, acceptance, or release status.
- You're about to post the update anywhere but the tracker task — the pull request included.
- You're about to post through a tool other than the project's, or before saying which account posts.

## Verification

- [ ] The task, its comments, the pull request(s), and the spec folder were all read
- [ ] Every claim was verified against the site, the preview, the CMS, or the pull request
- [ ] Status uses the project's status words and gives no unconfirmed dates
- [ ] The moment was named; the status moved to the one § Stakeholder updates maps to it, from the task's valid statuses, forward only, and said in one line — to delivered only once the change was verified live
- [ ] The update followed its moment's template, named no one, and added only what no earlier update on the task said; a review update gives the preview, what to test there, and the pull request for reference; a delivered update says it's live, and the usage guide matches what shipped
- [ ] The prose pass ran on the text before it was shown or posted
- [ ] No technical detail or internal links in the client text — the pull request only in the review update; nothing was posted on the pull request
- [ ] A started or delivered update that only informs was posted on its own, and the report shows its text and link; the review update, on the developer's word; the planned update, on the gate's approval of its text; a message that asks the requester for something, an answer, or any message under *Updates post: on the developer's yes* was a draft, posted only on a yes to its exact text and assignee
- [ ] Screenshots: in the review update of a visible change, elsewhere only when needed — around three, read-only, checked, inline or with placeholders
- [ ] With § Description sections, they were read right before the edit, kept below the requester's text, and read back
- [ ] Nothing else changed on the tracker — assignee, priority, due date, time entries, another task — without explicit approval
- [ ] A comment was posted through the project's tracker tool, as the account the developer was told, and read back: author, text, and assignee as written
- [ ] With no tool that can write, the report opened with the status to set and the text to paste

## Principles

- The ticket is for the people who asked, in their terms and their language; the pull request is for the developer.
- Keep the followers informed as the work moves, each update adding only what's new.
- Verified claims only; state the real status. Delivered means live.
- Outcomes post on their own, and the developer reads what went out; the requester tries only what the developer reviewed; anything that asks the requester for something is the developer's to send.
