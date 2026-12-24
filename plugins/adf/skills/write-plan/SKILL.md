---
name: write-plan
description: Turn a spec into plan.md (constitution check, architecture, change surface, test strategy, documentation plan, assumptions) and tasks.md (commit-sized TDD tasks), then stop at the approval gate. Use after /adf:write-spec and before any implementation code, for new features and change requests alike.
argument-hint: "[spec folder, e.g. specs/007-newsletter-signup]"
---

> **Step 0 — which copy.** This is the packaged copy ([decision 0016](https://github.com/aplyca/AgenticDevelopmentFramework/blob/main/docs/decisions/0016-packaged-install.md)). Unless this project's instructions say "This project uses the packaged install", stop here: open `.claude/skills/write-plan/SKILL.md` and follow that file instead — it's the version this project upgraded to. If it doesn't exist, the project doesn't use this skill: say so and stop.

# Write Plan — and stop at the approval gate

Produce the HOW for an approved-for-planning spec: `plan.md` and `tasks.md` in the same spec
folder. Then stop and get the developer's sign-off on the **change surface** — the files and layers
the change will touch — before a single line of implementation code is written.

Why the gate is here: an agent's analysis is most dangerous when it is convincing. The part most
often wrong or incomplete is which files and layers the change really touches. Before the first
commit, correcting that is a sentence; after it, a rewrite. Approving the spec alone would be
cheaper but checks the wrong thing — the change surface isn't known until the plan exists.

## Prerequisites

- `spec.md` exists with every required section filled (`/adf:write-spec` enforces this).
- For a change request: the spec has its `CR N` section with the Delivered → Change table.
- Open questions that block design are answered (they live in spec § Clarifications).

## Phase 1: Plan (`plan.md`)

1. **Read the spec in full** — every filled section, not only Functional. For a change request, read
   the `CR N` section and the delta table first, then what was delivered (`git log -- <folder>`).

2. **Read the context:** `docs/CONSTITUTION.md`; `AGENTS.md` and any nested `AGENTS.md` for the
   areas involved; the relevant `.claude/rules/`; ADRs and PDRs the spec references; the
   `docs/reference/` page for each subsystem you'll touch.

3. **Read the code that will change.** This is where the change surface comes from — not from the
   spec. Search for callers, shared components, configuration, migrations, and existing tests. For
   anything shared, list its other consumers: that is the blast radius the reviewer needs.

4. **Write `plan.md`** from `specs/_templates/plan.md`:
   - **Constitution check** — read every principle against the plan; record conflicts and their resolution.
   - **Approach** — the design, plus the alternatives you rejected (one line each). Justify any new dependency here or don't add it.
   - **Architecture & integrations** — domain concepts and which layer owns each; what must not leak across layers; a diagram only when prose can't carry it.
   - **Change surface** — every file to create or modify, by layer, with why; plus what is deliberately **not** touched.
   - **Data model & contracts** — new migrations (never edits to existing ones), API or contract changes, environment variables (declared in the env template), CMS model changes. A contract shared with another spec folder (`related-specs`) is named here: a consumer re-checks it against the provider's spec after each sync with the base branch, and a change to it is recorded in the consumer's spec and pull request.
   - **Test strategy** — every acceptance criterion, edge case, and testable requirement from Security, Accessibility, Performance, Privacy, Analytics, and Localization mapped to a named test, at the cheapest layer that proves it and tested once (`.claude/rules/testing.md` § Strategy): a check repeats across variants — screens, locales, roles — only where each runs code of its own. When that layer doesn't exist in the project — logic a unit test would prove, testable only end to end — keep the test where it can run, and list the missing layer as a risk; adding it is the developer's call.
   - **Documentation plan** — from spec § Documentation: pre-implementable docs become Phase 1 tasks; post-implementable ones Phase 5. A diff a teammate could merge without new docs has none. An end-user page (End-user docs) is a Phase 1 task too — its draft in the doc tool — and is published after the feature ships, outside `tasks.md`. So is the spec's usage guide: posting its draft on the tracker task is a Phase 1 task, reconciling its text a Phase 5 one, and its final version goes up at delivered, outside `tasks.md`.
   - **Rollout, risks, assumptions, open questions.** Rollout names each manual step — what a person does outside the repository for the change to work: its moment (before the review, or after the merge), who, and how to check it — never a task (`specs/README.md` § Manual steps). Every assumption you are relying on is written down — an unstated assumption is how an invented requirement gets in. Ask the open questions in rounds, each with your recommended answer (`AGENTS.md` § Working economically); name modules and concepts with the terms in `docs/GLOSSARY.md`.
   - **Roles, not names.** A decision or confirmation in `plan.md` and `tasks.md` — an assumption someone confirmed, a correction at the gate — is dated and attributed to a role (developer, tech lead, requester, legal), never to a person's name, and written in your own words: no quotes or text copied from the tracker (`specs/README.md` § Records name roles).

## Phase 2: Tasks (`tasks.md`)

5. **Break the plan into commit-sized tasks** in dependency order, using `specs/_templates/tasks.md`:
   - Phase 0 — the approval itself (T000).
   - Phase 1 — docs first (one task per pre-implementable doc, per end-user page draft, and for posting the usage guide's draft). Omit when there are none.
   - Phase 2 — foundation: migrations, shared types, configuration.
   - Phase 3 — stories: each task names its test (`test: <path> · "<name>"`) and the ACs it serves.
   - Phase 4 — acceptance tests encoding the ACs end to end. Written after the stories, they pass on
     their first run, so each is proven able to fail before its `test:` commit. When the plan asks
     for contract-first acceptance tests, move them ahead of Phase 3; they'll be committed red.
   - Phase 5 — reconcile docs, post-implementable docs, record gate results.
   Mark independent tasks `[P]`. **Sizing:** one task is one red → green cycle and one commit. A task
   that touches more than ~5 files or needs several test files is probably two tasks.

   **For a change request** — after the merge, or on the open pull request — don't edit the earlier
   parts: append a `# CR N — <title>` part to `plan.md` and to `tasks.md`, with the templates'
   headings, covering only the delta. Number its tasks from `T<N>00` (T100 for CR 1); its gate
   results go under that part. An earlier entry the CR supersedes — a planned file, a task not yet
   done, a test — is struck through, not deleted. Tests the CR changes or retires are named in its
   test strategy, each with the task that touches it.

6. **Fill the verification checklist** with the project's real commands from `AGENTS.md` § Quick reference — one test by name, a feature suite, and the full gate: what runs while iterating is the task's tests — or their file, when it runs in seconds — never a slow file or a suite of them.

## Phase 3: Analyze (read-only)

7. **Check the folder for consistency** before showing it to anyone:
   - every AC → at least one task → a named test; every task → an AC, or a stated reason (foundation, docs);
   - every testable requirement in the filled non-functional sections → a test;
   - every pre-implementable doc, end-user page, and usage guide → a Phase 1 task;
   - every file named in a task appears in the change surface;
   - no conflict with the constitution, and no contradiction between spec and plan;
   - assumptions listed; open questions empty;
   - for a tracker task, nothing on it that the spec misses — read it again once an hour has passed
     since the last read (`docs/TRACKER-INTEGRATION.md` § Rules for agents): new information goes
     into the spec, or becomes a question at the gate.

8. **Get an independent check for non-trivial work.** Run `@adf:spec-analyzer` on the folder — an
   isolated, read-only agent that tries to find what the plan missed. For high-stakes changes (auth,
   payments, personal data, migrations, many layers), the user can run the `/adf:deep-spec-analysis`
   workflow instead. Fix every gap it confirms; note any you disagree with, and why.

## Phase 4: Approval gate — stop here

9. **Present the gate** to the developer, in this order:
   - **Scope** — the ACs in, and what is explicitly out.
   - **Change surface** — the table, the shared code and its other consumers, what is not touched.
   - **Assumptions and risks** — every one, plainly.
   - **Verification** — the test strategy in a few lines, a test layer the project lacks, and what will be checked manually.
   - **Docs** — what will be written before code.
   - **Stakeholder update** — for a tracker task, the planned update's draft
     (`/adf:stakeholder-update planned`): the approved solution in the followers' terms — and, when
     the project keeps **Description sections**, their text for the task's description. Say that
     approving the plan posts them on the task. A change request's gate drafts one only when the
     change alters what the followers were told — what they'll get, or what they were asked to try;
     otherwise say in a line that none posts.
   - **What follows** — on approval you run on, with no stop but for a decision, through the docs
     and the implementation to a pull request ready for review. When the session is on Opus and
     dozens of calls will follow, offer the optional cost step, taken before approving: *"To run the rest cheaper, first `/compact Keep the lane, the spec folder
     specs/<NNN>-<slug>/ awaiting approval at the gate, its decisions and open questions, and the
     next steps: /adf:write-docs, then /adf:implement`, and pick Sonnet (`/model sonnet`, or the
     model menu in the desktop app); then approve."* When the compaction can't pay back — a task or
     two, or a planning conversation that's still short — name only the model.
   - End with: *"No implementation code until you approve. Reply with changes, or approve."*

10. **Wait.** Fold every change the developer asks for into the files — and into the planned update's
    draft when it changes what it says — and show the result again.

11. **On approval:**
    - set `status: approved` in `spec.md`, and add an `approvals:` line — `YYYY-MM-DD · <role> · initial scope` (or `· CR N`), naming the approver's role (developer, tech lead), never their name;
    - tick T000;
    - commit the folder: `spec: approve <slug> scope and plan` (or `spec: approve <slug> CR N`). Don't push.
      A CR on an open pull request is committed on that same branch;
    - post the planned update on the tracker task, when the gate showed one: the exact text the
      developer approved at the gate (`/adf:stakeholder-update planned`, step 6) — the approval was
      its yes — and write the description's sections it approved with it.

12. **Go on — in this session, in this turn:** `/adf:write-docs specs/<NNN>-<slug>/` when Phase 1
    has tasks — and `/adf:end-user-docs` for an end-user page, `/adf:stakeholder-update guide` for
    the spec's usage guide — then `/adf:implement`, which runs on through `/adf:open-pr` to a pull
    request ready for review. Don't wait for a command, a compaction, or a model switch: the approval
    was the developer's one stop, and the committed folder carries the detail.
    - **The model.** These phases fit `sonnet`: an approved plan with named tests is a clear spec
      with a way to check the result. When the session is on Opus, dozens of calls follow, and the
      developer didn't choose Opus for the whole task: in the desktop app, set Sonnet yourself
      (`set_session_model` on `self`) and say so in a line. Where the app refuses, and in a terminal
      or another tool, keep the current model, say so in one line, and go on — never stop for it. A
      switch re-reads the conversation once, uncached, so skip it with a task or two left.
    - **The conversation.** No manual compaction: Claude Code compacts it on its own when it grows,
      and the folder, the ticks in `tasks.md`, and the commits carry the task through. A developer
      who wanted the cheaper run took the gate's optional step before approving (step 9).
    - **Never start another session for these phases** — not a new one, not a child — unless the
      developer asks: two sessions on one branch split the task, and the waiting one wakes, at its
      own model's price, each time the other finishes a turn.

## After approval

The plan is a living record. When implementation contradicts it, `/adf:implement` corrects `plan.md` in
the same branch. If the change surface grows into risk — a new layer, a new dependency, an escalation
trigger — stop and re-confirm with the developer before continuing. Other growth, such as a file
outside the table, is recorded in `plan.md` and the pull request, and work goes on.

## Rationalizations (do not accept these)

| Agent says... | Why it's wrong |
|---|---|
| "The spec is clear enough — I'll go straight to code" | The spec says WHAT. The change surface — the thing most often wrong — only exists once the plan does. |
| "I'll list the files I expect to change" | Expected isn't verified. The change surface comes from reading the code, callers and shared components included. |
| "My analysis is thorough, a second check is redundant" | A convincing analysis is exactly the one worth checking. Run `@adf:spec-analyzer` for anything non-trivial. |
| "One task, 'implement the feature', is simpler" | Tasks are commits and red → green cycles. A task you can't name a single test for is too big. |
| "I'll keep the assumptions in mind" | An assumption that isn't written down can't be checked at the gate — it becomes an invented requirement. |
| "The developer approved the spec earlier, so the plan is approved too" | The gate approves scope **and** change surface together. Spec-level agreement isn't sign-off on the files. |
| "This change request is small — I'll reuse the old plan" | Add the CR's own plan and tasks to the folder; the delta is what gets approved. |
| "Approved — I'll stop so the developer can compact and switch the model" | The approval was the one stop. Switch the model yourself where the client allows it, otherwise keep it; Claude Code compacts the conversation on its own. Go on to the next phase. |

## Red flags (stop and reassess)

- The change surface touches shared code with consumers the spec never mentions, or changes a contract a consumer spec in `related-specs` relies on.
- An AC has no test you can name, or a test has no AC — the spec or the plan is ambiguous.
- More than ~15 tasks, or several unrelated layers — the spec may be more than one PR; consider splitting, with each part of the task listed in `parts:` (`specs/README.md` § Granularity).
- A new dependency, service, or migration appears that the spec didn't ask for.
- You catch yourself writing implementation code "to check the plan works" — that's a spike; say so.

## Verification

- [ ] `plan.md` has every section filled, including the change surface and assumptions
- [ ] The change surface was built by reading the code, and lists shared code's other consumers
- [ ] Every AC and testable requirement maps to a named test; every task names its test and ACs
- [ ] Every pre-implementable doc has a Phase 1 task
- [ ] The constitution check is done, and conflicts are resolved or recorded
- [ ] `@adf:spec-analyzer` (or `/adf:deep-spec-analysis`) ran for non-trivial work, and its confirmed gaps are fixed
- [ ] The gate was presented — scope, change surface, assumptions — and the developer explicitly approved
- [ ] `status: approved` and an `approvals:` line naming a role are set; the folder is committed with `spec:`, not pushed
- [ ] For a tracker task, the gate showed the planned update's draft — a change request's only when the change alters what the followers were told — and the approval posted that exact text
- [ ] The next phase started in the same turn — no stop for a compaction or a model switch
- [ ] No personal name and no quoted tracker text in `plan.md` or `tasks.md`; a shared contract is named, with the consumer's re-check after each base sync

## Principles

- The gate checks the change surface, because that is what convincing analyses get wrong.
- Change surface comes from the code, not from the spec.
- Every task is a commit with a test that will go red first.
- Write every assumption down; unstated assumptions become invented requirements.
- No implementation code before an explicit approval.
