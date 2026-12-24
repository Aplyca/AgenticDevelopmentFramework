# Specifications

<!-- owner: [team or person] · last_updated: [YYYY-MM-DD] · scope: specs/ — spec-driven development records -->

This directory is the **record of intent**: why each change exists, what was decided and why,
and what was actually delivered — the things a diff can't tell you. It lives in git, so it is
discoverable with `ls`, greppable, reviewed in the same pull request as the code, and survives a
move to another Git host or tracker.

The tracker task (ClickUp, Jira, Linear, GitHub Issues…) stays the source of truth for **what the
requester needs**; the spec folder records **how we understood it and what we built**. Specs
_link_ their tracker task — they never copy it.

## Who does what

Five roles take part in a change. One person can hold two — a developer who also asked for the
change, a reviewer who is also the tech lead — and acts in each where the table says.

- **Requester** — asked for the change on the tracker task, and owns what's needed: the task is the
  source of truth for WHAT. Answers the open requirements, and tries the change once the review
  update reaches them.
- **Followers** — everyone watching the tracker task, the requester included: the stakeholder
  updates are for them. They're told, never asked, and no update names them.
- **Developer** — gives the agent the task and works with it in the session. Decides at every gate,
  reviews the change on the preview, and merges it. Answers for every step after the requirement,
  the agent's included.
- **Reviewers** — the people `CONTRIBUTING.md`'s **Reviewers** line names, requested when the pull
  request turns ready; never its author.
- **Agent** — the AI agent in the session, and the agents and workflows it starts. Does most of the
  work, decides nothing a gate holds, and answers for no step: agents implement and review; humans
  decide.

The product's end users aren't a role in the flow: they're who the usage guide and the end-user
docs are written for.

**R** does it, **A** decides and answers for it (one per step), **C** is asked before it's done,
**I** is told after.

| Step | Requester | Followers | Developer | Reviewers | Agent |
| --- | :-: | :-: | :-: | :-: | :-: |
| The requirement — what's needed, on the tracker task | A, R | I | C | | I |
| Triage — the deliverable and the lane; the started update | I | I | A | | R |
| A question on an open requirement | C | | A | | R |
| Spec, plan, and the approval gate; the planned update | I | I | A | | R |
| The usage guide, when the requester will use the result | C | | A | | R |
| Implement, test, the local check, `/review` | | | A | | R |
| Draft pull request, the preview walk, ready, reviewers requested | | | A | I | R |
| Review on the preview, and the fixes it asks for | | | A, R | | R |
| Pull request review, and the fixes it asks for | | | A | R | R |
| The review update — what to try | C | I | A | | R |
| Merge | | | A, R | C | |
| The delivered update, the status, and the close-up | I | I | A | | R |
| An answer, when the task asks for one | I | I | A | | R |
| Moving the task to quality control, acceptance testing, or release | | | A, R | | |

- **Another sign-off at the approval gate** — a tech lead's, legal's — is consulted by the developer
  and named in `approvals:` (§ Records name roles).
- **A change request** runs the table again from the top: a new need from the requester, then the
  gate when it has something to decide (§ Change requests).
- **The agent's R stops at a gate:** what waits for the developer's yes is in `AGENTS.md` § Ground
  rules and § Requirements & traceability. The rest of its work is the team's standing go-ahead
  (`AGENTS.md` § Delivery rules).

## Records name roles

A spec folder is read by everyone with access to the repository, for as long as the repository
lives — a different audience from the tracker's, and a longer time than anyone holds a role. So
`spec.md`, `plan.md`, and `tasks.md` date each decision and attribute it to a **role** — requester,
developer, tech lead, legal — never to a person's name: in `approvals:`, Clarifications, change
requests, and assumptions alike. Decisions are written in the folder's own words: no quotes or text
copied from the tracker, and no "the requester said…". The `tracker:` link is where people's words
live, and git history holds who committed what.

## Lanes — how much process a change gets

Every change to the repository takes one of three lanes. The lane follows **risk and uncertainty,
not size**. What catches defects runs in every lane: a test that proves the change, the guardrail
hooks, CI, the agent's own check and review on the local environment before the pull request, its
test and review on the preview, and a person's review there before the merge — agents implement and
review; humans decide. What the
lane changes is how much gets written down and approved *before* the code exists.

| Lane | When | What happens |
| --- | --- | --- |
| **Fast** | The requester has already decided exactly what they want — or a bug with a clear cause, where the fix restores the intended behavior. In one layer, with no escalation trigger — however many files it touches | No spec folder, plan, or approval gate. Restate the request in one line with **"done when…"** and the files you expect to touch → search every use of what you change → write or update the test that asserts the new behavior and watch it fail (for a bug, the regression test) → edit until it passes → `/commit`. When it changes what a spec records as delivered, add a [light change request](#change-requests) in the same commit; a fix that restores documented behavior needs none |
| **Careful** | As fast, but the change touches a risk area (triggers below) | The fast lane plus that area's [checklist](#careful-lane-checklists), and the pull request names the risky part — the area, what the checklist found, what was walked locally — where the developer's test starts. The push and the draft need no yes. Still no spec folder: a light change request when it changes recorded behavior, a regression test for a bug |
| **Full** | Something to decide: a requirement that's unclear, conflicts with an agreed acceptance criterion, or leaves the design to us. Also a new feature, a new dependency, or work across layers | A spec folder and the [flow](#flow) below: spec → plan → tasks → approval gate → docs first → one red → green commit per task → review |

Answers (investigations, impact analyses, estimates) and changes to how the team works (PDRs in
`docs/process/`) take no lane.

### Escalation triggers

| Trigger | Lane, at least |
| --- | --- |
| A requirement that's unclear, conflicts with an agreed acceptance criterion, or leaves a design choice to us | Full |
| A new feature or module, a new dependency, or a change across layers | Full |
| A migration or schema change; authentication, authorization, or row-level security; personal data; payments; a public API or contract; code that other features use; infrastructure, CI, or deploy configuration | Careful |
| A path in the project's sensitive areas — `AGENTS.md` § Sensitive areas, mirrored in `CAREFUL_GLOBS` (`.claude/hooks/config.sh`) | Careful |

Triggers are checked at triage **and again while working**. When a trigger appears, a test outside
the area fails, or no test can prove a behavior change: move up a lane, keeping what's done, and
tell the developer. Into careful, carry on with its checklist; into full, stop: the spec and the
approval gate come before more code. When the diff grows past the files stated at triage, triage
again: a new trigger moves the lane; otherwise state the new files and carry on.

### Careful-lane checklists

- **Migration** — a new file, never an edit; compatible with the code that is running until the
  deploy; applied to a fresh database, with the affected tests run against it.
- **Authorization** — access is never loosened without the developer's explicit yes; a test for the
  denied case as well as the allowed one.
- **Personal data** — what's collected, stored, or exposed changes only as the request says; nothing
  new reaches logs, analytics, or the browser.
- **Payments** — the authorization and personal-data checklists both apply; amounts and who is
  charged change only as the request says, with a test for the failed or declined case.
- **Shared code** — list the code's other consumers and run their tests.
- **Public API or contract** — existing callers keep working (an additive change), or the developer
  agrees to the break.
- **Infrastructure, CI, or deploy** — the change can be reverted, and the developer knows when it
  takes effect.

For authorization, personal data, and payments, also run `@security-reviewer` on the changed files.

### The developer decides

The developer can set the lane in the task or at any point in it — "full lane on this", "be careful
here", "just a quick fix" — and the triage says where the lane came from: the triggers, the
sensitive areas, or the developer.

- **Raising the lane is always honored**, with no reason needed. Mid-task, the agent fills in only
  what the new lane adds — a short plan, more tests, a review — instead of starting over.
- **Lowering it is honored for size and judgment, not for risk.** A developer can take a small change
  out of the full lane. Where a risk trigger applies, that area's checklist stays unless the developer
  explicitly accepts the risk; the pull request then says so ("lane lowered by the developer:
  <reason>").
- **The constitution and the guardrail hooks hold in every lane.** No instruction lowers them.

More effort isn't only a higher lane: questions before any code, `/evaluate` to compare designs, a
higher effort level or a stronger model, and extra verification (`@security-reviewer`,
`/deep-review`). Each has a different cost — `docs/COST-MODEL.md` § Effort.

## Flow

The full lane:

```
triage → specify → (clarify) → plan → tasks → (analyze) → APPROVE → docs first → implement (TDD per task) → verify → local check → draft PR → ready
```

| Step | Artifact | What happens |
| --- | --- | --- |
| **Triage** | first message | Read the task in full; decide the deliverable (answer or change), the lane, and whether an environment is needed (`/triage`) |
| **Specify** | `spec.md` | WHAT and WHY from every relevant role — the multi-perspective model in `docs/SPEC-MODEL.md` (`/write-spec`) |
| **Clarify** | `spec.md` § Clarifications | Ambiguities become questions; answers are written back into the spec |
| **Plan** | `plan.md` | HOW: constitution check, architecture, **change surface**, data and contracts, test strategy, documentation plan, risks, assumptions (`/write-plan`) |
| **Tasks** | `tasks.md` | Dependency-ordered tasks sized to one commit each, each naming its test and ACs |
| **Analyze** | (report) | Read-only consistency check: every AC → task → test, no constitution conflict, change surface complete (`@spec-analyzer`, or `/deep-spec-analysis` for high-stakes work) |
| **Approve** | `spec.md` `status: approved` | **Stop.** The developer sees the scope, the change surface, and every assumption, and signs off. No implementation code before this. |
| **Docs first** | pre-implementable docs | Written from the spec and plan, committed before implementation (`/write-docs`; skips cleanly when there are none). A tracker task's usage guide — written in the spec — is posted on the task as a draft (`/stakeholder-update guide`). With the end-user-docs module, an end-user page is drafted in the doc tool (`/end-user-docs`) and published once the feature ships |
| **Implement** | one commit per task | Write the test, watch it fail, write the code, watch it pass, tick the task, and commit them together (`/implement`) |
| **Verify** | `tasks.md` § Gate results | Full gate run; `/implement` records the red-then-green evidence and what could not be run; `/review` checks it |
| **Local check** | the agent's walk and review | The agent runs the change on the local environment and walks the changed flow before any push (`AGENTS.md` § Delivery rules) — when it alters something a person can see or use — and runs `/review`, in every lane |
| **Deliver** | draft PR | Once the local check and review pass (with nothing to run, the gate and review): push and open a **draft** PR naming the spec folder and tracker task, test and review it on the preview, and mark it ready once that and CI pass — its description carrying the review instructions — then request the reviewers, move the tracker task to in review, and draft its review update (`/open-pr`). The developer reviews it on the preview, and the update posts on their word; the reviewers review it, and the developer merges it. Once it's live, the task gets its delivered update and status. |

The approval gate sits after the plan on purpose: approving a spec alone is cheap but checks
the wrong thing — the riskiest part of an agent's convincing analysis is usually **which files
and layers the change actually touches**, and that is only known once the plan exists. Before
the first commit, a wrong change surface is a sentence to correct; after it, a rewrite.

## Granularity

| Artifact | Granularity |
| --- | --- |
| Tracker task | The business requirement (one task may need several spec folders) |
| Spec folder | One feature — created by its first PR, amended by later change requests |
| Branch | `<type>/<slug>`, where `<slug>` matches the spec folder's slug; a change request after the merge gets a branch that adds the change: `<type>/<slug>-<change>` (before the merge, it rides the open branch) |
| Commit | One task from `tasks.md` (full lane); one change with its test (fast and careful lanes) |
| Pull request | One per branch; names its spec folder, links its tracker task, and carries everything the task changes in the repository, its record included. After the merge, only a change request, a fix, or a follow-up opens another |

**Shared foundation work** that several features depend on — a migration, a shared type, a
service — is its own spec folder and its own PR, landed first.

**Work the rest needs live in production first** — a feature to switch on, data to fill in, a service
the next part calls — is its own part and its own PR. Say what must be confirmed live before the next
part starts.

**A feature split across spec folders** — a provider and the consumers that use it, often built on
parallel branches — shares one written contract. Before the split, write the shared interface —
parameter names, accepted values, field IDs, endpoints — in both specs (§ Constraints & prior
decisions). The consumer names the provider's folder in `related-specs`, and the provider names
its consumers. A change to the contract on either side is recorded in the consumer's spec and pull
request; after each sync with the base branch, the consumer re-checks the contract against the
provider's spec. A contract that lives only in two sessions' conversations breaks silently.

**A task delivered in parts** — one tracker task, several spec folders, each going live on its own —
lists them in `parts:` of every part's spec: all the parts in order, that one included, each with
its folder (`to come` until it has one) and what people can do once it's live:

```yaml
parts:
  - "007-newsletter-signup · readers sign up from any article"
  - "to come · readers pick the topics they get"
```

A later part's spec copies the list and brings it up to date — its own folder, a part added or
dropped — and the newest part's list is the one that counts. Each part that goes live gets its own
update on the task; the task is delivered, and its status moves, once every part is live. `parts:`
is the order of delivery; `related-specs` is a contract two folders share. A feature can need both.

## Folder convention

```
specs/
├── README.md            # this file
├── _templates/          # copy to start a new spec folder
│   ├── spec.md
│   ├── plan.md
│   └── tasks.md
└── 007-newsletter-signup/
    ├── spec.md          # WHAT and WHY (multi-perspective)
    ├── plan.md          # HOW, change surface, test strategy
    ├── tasks.md         # commit-sized tasks + gate results
    └── contracts/       # optional: API schemas, event payloads
```

Start one with `cp -r specs/_templates specs/NNN-<slug>` — `NNN` is the next free number. The
number is **ordering, not identity**: the slug joins folder, branch, and PR, so a number collision
between two parallel branches is harmless (renumber on merge if you care).

## Status

Recorded in `spec.md` frontmatter:

| Status | Meaning |
| --- | --- |
| `draft` | Being written; may be incomplete |
| `in-review` | Required sections filled; requirements under review with the requester (optional step for client-facing work) — or a full change request waiting for its sign-off |
| `approved` | Scope, change surface, and assumptions signed off at the gate — implementation may start. Each sign-off is a dated line in `approvals:`, naming a role |
| `implemented` | Every task done — or struck through as a follow-up, with why — and the gate results recorded. Set by `/implement` in the branch and checked by `/open-pr` before each push, so it merges with the pull request and the folder reads as built; after the merge, it would need a pull request of its own. A full change request — after the merge, or on the open pull request — moves it back to `in-review` until its own sign-off, then `approved`, and `/implement` sets it to `implemented` again with the CR's gate results; a light one leaves it `implemented` |

Nothing mechanical enforces the gate — it is a rule an agent could skip and CI can't see. That
is why `/implement` refuses to write code for a spec whose status is not `approved`, and why
reviewers check the `approvals:` line.

## Change requests

Feedback on delivered work is not a new feature, and neither is feedback on work whose pull
request is still open ([before the merge](#before-the-merge)). Re-reading the task from scratch is
how scope gets silently dropped or redone. Find the delta first:

1. **Find the existing folder.** `git log -- specs/NNN-<slug>/` says when each part landed.
2. **Compare the request now against what the spec says was delivered.** Trackers rarely keep a
   revision history of a task's description — the spec is the snapshot of the requirement as
   built, and the comments since the spec's last update are usually where the change was argued.
3. **Record it in the same folder**, in one of two weights:
   - **Light** — a precise adjustment the requester has already decided, in the fast or careful
     lane. Append a short `CR N — <title> (date) · light` section to `spec.md` — the request's link,
     the Delivered → Change row, and any acceptance criterion it adds or changes, tagged `(CR N)` —
     and commit it **with the change it records**. No plan or tasks part and no approval gate: the
     pull request's review approves the diff, and its URL goes into `pull-requests:` as `· CR N`.
     The status stays `implemented`. Appended at the end of `spec.md`:

     ```markdown
     # CR 2 — Email field label (2026-10-08) · light

     - **Requested:** https://tracker.example.com/t/MKT-530 · by requester (marketing lead)

     | Aspect | Delivered (PR …) | Change |
     | --- | --- | --- |
     | Email field label | Fixed text "Email address" | Fixed text "Your email" |
     ```

     — and the line it changes in place gets `(CR 2)`.
   - **Full** — the request leaves something to decide. Append a `CR N` section (intent + a
     Delivered → Change table), add new ACs tagged `(CR N)`, and append a `# CR N — <title>` part to
     `plan.md` and `tasks.md` covering only the delta — tasks numbered from `T<N>00` (T100 for CR 1),
     so IDs never collide. Earlier parts stay as the record of what was built; an entry the CR
     supersedes is struck through, not deleted. Same gate, with a dated `approvals:` line naming a
     role and the CR (`2026-10-08 · tech lead · CR 2`).

   A light change request that turns out to need a decision becomes a full one. After the merge,
   either way: a new branch, a new pull request, the same folder.
4. **If the delta can't be recovered** — no folder, or a description rewritten without a trace —
   say so and ask. Never reconstruct the old requirement from the code and present it as fact.

**Hotfix backfill.** A hotfix ships first; if it changed behavior, the feature's folder catches up
in a follow-up pull request: a `CR N — hotfix: <title> (date)` section (what changed and why, the
Delivered → Change table), the acceptance criteria it changed, and the hotfix pull request in
`pull-requests:`. There's no approval gate for recording what already shipped — the backfill pull
request is reviewed like any change.

### Before the merge

Feedback that arrives while the pull request is still open — the requester's second look at the
preview, a reviewer's change of scope — is a change request too, with the same two weights. It rides
**the same branch and the same draft pull request**: no new branch, no second pull request, and no
separate "amendment" record.

- **Light** — precise and already decided: the `CR N — <title> (date) · light` section, committed
  with the change. No status cycle: the status stays where the branch had it.
- **Full** — something to decide:
  - the status goes `implemented` → `in-review` while the CR is written, → `approved` at its gate,
    with a dated `approvals:` line naming a role and the CR, and back to `implemented` once the CR's
    gate results are recorded;
  - `plan.md` and `tasks.md` get a `# CR N` part covering only the delta, its tasks numbered
    `T<N>00`; an earlier entry it supersedes — a planned file, a task, a test — is struck through,
    not deleted;
  - each task goes red then green as its own commit, and the CR gets its own gate-results block.

The pull request's line in `pull-requests:` adds the CR (`<url> · initial delivery, CR 1`), and
`/open-pr` keeps the pull request's description current with each push, so the reviewer sees the CR
there too. Once the pull request merges, the next change request needs a new branch, as above.

A **bug** in the branch's own work — it doesn't do what its spec already says — isn't a change
request, before the merge or after: fix it on the branch with a regression test. What an agent
finds on its own, rather than hears from the requester, is routed in [§ Found along the way](#found-along-the-way).

## Found along the way

An agent reads far more code than it changes, and what it notices there is worth having — a bug in
another feature, a missing test, a slow query, a stale doc, a better way to build what it's building,
related to the task or not. **Nothing found is dropped, and nothing found is fixed in passing.** The
agent says it in that turn's report — what, where (`file:line`), how it knows (seen failing, or read
and suspected), and the lane it would take — and routes it:

| Found | Where it goes |
| --- | --- |
| **A bug in this branch's own work** — it doesn't do what its spec, or its "done when", already says | The task itself: a regression test, red then green, on this branch. No change request |
| **An improvement to what this branch builds**, beyond what was agreed | The developer decides — never added on the agent's own (an invented requirement). Accepted before the merge: a change request on this branch ([§ Before the merge](#before-the-merge)). Not now: a follow-up — with the `github` or `gitlab` module, the question also offers an issue, filed at once. Declined: nothing, or a line in the spec's *Out of scope* when the developer wants it on record |
| **Anything else** — a bug or an improvement outside this task, however unrelated | Its own task, never this branch: a follow-up. With the `github` or `gitlab` module, `/wrap-up` files it as an issue in this repository — the queue for engineering work — not a new session; without one, the parallel-agents module's `/dispatch` offers it a new session at once. The developer can have any follow-up filed or started now |
| **A problem in the framework itself** — a skill, agent, hook, rule, or template that came with it misbehaves, contradicts itself, or misses a case | Not this project's task: the agent offers `/framework-feedback`, which reports it to the framework's repository with nothing that names the project, and posts only on the developer's yes. A change to the project's own copy of the file stays the developer's call, and the report says it was made |
| **Something that can't wait** — a security hole, data lost or exposed, production broken | The top of the report, now, whatever it relates to: it may be a hotfix (careful lane) that doesn't wait for this merge |

A finding the task can't be done without — a bug in shared code the change depends on — isn't a
follow-up: it joins the change surface (`plan.md` updated, re-confirmed if it reaches a risk), and
the pull request says so.

**Follow-ups** live in the pull request's `## Follow-ups` section, one line each:
`- [ ] <the task, in one line> — <why it matters> (found in <file:line>)`. On an open pull request the agent
adds the line at once — upkeep, with no prompt; before the draft opens, `/open-pr` writes the ones
the session found. The agent adds lines and removes none, and ticks only one the developer had
filed as an issue, adding its link (`→ #<n>`); the developer drops a follow-up by ticking or
deleting it. When the task ends — merged, or closed and dropped — `/wrap-up` offers each one left,
in the close-up's yes: with the `github` or `gitlab` module, filed as an issue; otherwise, or when
the developer wants it now, started in its own session. A task with no pull request (an answer)
lists its follow-ups in the answer, and `/wrap-up` offers them the same way.

**An issue for a follow-up** is filed only on the developer's yes, as them (`gh issue create`, or
`glab issue create`): the line's task is its title, and its body the why, the `file:line`, and the
pull request or answer it was found in. An open issue that already covers it is named instead.

## Manual steps

Some changes work only once a person does something outside the repository: a search index's
settings, a CMS block's fields, a webhook, a dashboard toggle. **A manual step has no commit, so it's
never a task** in `tasks.md`: a task is ticked in the commit that does it, and a step done after the
merge could only be ticked by another pull request.

- **The plan names each one** in `plan.md` § Rollout & deployment: the step, who does it (a role),
  how to check it's done, and its moment — **before the review**, when the preview needs it for the
  requester to try the change, or **after the merge**, when production does. A step both need is two
  steps. With no plan (the fast and careful lanes), the pull request alone holds them.
- **The pull request tracks them,** in its `## Manual steps` section, one line each:
  `- [ ] <before the review | after the merge> — <the step> — <role> — check: <how>`, or `- none`. Its
  description can still change after the merge, so a step is ticked there once the agent has checked
  it. The agent adds lines and removes none.
- **Before the review:** they're part of the preview's test. Until each one is done and checked,
  `/open-pr` keeps the pull request a draft, with no review update for the requester, and its report
  names the step that holds it.
- **After the merge:** `/wrap-up` names the open ones in the close-up and checks each one the
  developer reports done. The delivered step waits for them: the change isn't usable until they're
  done, however live its code is.
- **The check looks past caches:** the setting as the service holds it now — read through a
  connected server when there is one — or the page as served now, past any cache from before the step.

## Specs from older framework versions

Single-file specs (`specs/<name>.md`, one file with every section) remain valid records. Leave
them as they are; the next time one changes, move it to `specs/NNN-<slug>/spec.md` in the same
PR and add the `plan.md` and `tasks.md` for the change.
