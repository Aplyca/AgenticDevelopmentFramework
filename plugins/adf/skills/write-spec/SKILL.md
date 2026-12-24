---
name: write-spec
description: Write a spec folder's spec.md with the multi-perspective spec model — or amend a delivered feature with a change request (CR) — clarifying ambiguities and enforcing the required sections. Use when starting a new feature or changing existing behavior; /adf:write-plan follows and holds the approval gate.
argument-hint: "[feature description, tracker link, or spec folder to amend] [optional: light | full]"
---

> **Step 0 — which copy.** This is the packaged copy ([decision 0016](https://github.com/aplyca/AgenticDevelopmentFramework/blob/main/docs/decisions/0016-packaged-install.md)). Unless this project's instructions say "This project uses the packaged install", stop here: open `.claude/skills/write-spec/SKILL.md` and follow that file instead — it's the version this project upgraded to. If it doesn't exist, the project doesn't use this skill: say so and stop.

> **The reference docs this file names are the plugin's copies,** in `${CLAUDE_PLUGIN_ROOT}/docs/` — outside this project, which keeps none in its own `docs/`. Read them at the full paths given.

# Write Spec

Write `specs/NNN-<slug>/spec.md` using the multi-perspective spec model (`${CLAUDE_PLUGIN_ROOT}/docs/SPEC-MODEL.md`): the
WHAT and WHY from every relevant role, in one document, with required sections enforced. The HOW
comes next, in `plan.md`, from `/adf:write-plan` — which also holds the approval gate.

## Steps

1. **Check existing specs.** Search `specs/` by tracker link, feature name, and keywords. If a folder
   already covers this feature and it was delivered, or its pull request is still open, this is a
   **change request** — go to step 8. A
   single-file spec from an older framework version (`specs/<name>.md`) is moved into a folder the
   first time it is amended.

2. **Get the requirements from their source.** The tracker task (read it in full; with a tracker MCP
   server connected, read it directly) or the requester's own words in the prompt. If neither states
   the requirements, **stop and ask** — never invent them. Establish:
   - Who is the user, what problem does this solve, what does success look like?
   - **`feature-type`** — `ui`, `api`, `infra`, `content`, or `mixed`.
   - **`personal-data`** — does it collect, store, or transmit personal data? Default to `yes` if unsure.

3. **Determine which sections apply:**

   | Always required | Conditionally required | Common optional (ask) |
   |---|---|---|
   | Business, Functional, Out of scope, Security, Testing, Documentation, Clarifications | Accessibility (if `ui` or `mixed`), Privacy (if `personal-data: yes`), Documentation › Usage guide (if the spec has a `tracker:` task), Documentation › End-user docs (with the `end-user-docs` module) | Design, Performance, SEO, Analytics, Localization, Constraints & prior decisions, Observability, Deployment |

   For optional sections, ask which apply. Don't fill speculative sections — an absent optional
   section is a feature.

4. **Clarify per section** before drafting. Ask the role-perspective questions that matter:
   - **Business** — who asked, what outcome, what success metric?
   - **Functional** — boundary conditions, error scenarios, permissions, interactions with existing features?
   - **Design** — mockups, variants and states, brand constraints?
   - **Accessibility** — anything beyond WCAG 2.1 AA, screen-reader or keyboard-only flows?
   - **Security** — auth, validation, rate limits, third-party trust, secrets, access changes?
   - **Privacy** — what data, lawful basis, storage, transmission, consent?
   - **Performance / SEO / Analytics / Localization** — targets that differ from project defaults?
   - **Constraints & prior decisions** — business rules, compliance, existing ADRs or PDRs to respect?
   - **Testing** — anything beyond "every AC has a test" (accessibility scans, visual regression, manual passes)?
   - **Documentation** — what is pre-implementable (admin guides, API contracts, copy defaults) vs post-implementable (runbooks, troubleshooting)? For a tracker task: will the requester use what it delivers — and so need a usage guide (Usage guide)? With the `end-user-docs` module in the stamp: does the feature change what end users see or do, and which page of the end-user doc covers it (End-user docs)? When `docs/END-USER-DOCS.md` doesn't name that doc yet, ask where the pages live in the same round (`/adf:end-user-docs settings`): an empty setting is a question, never a reason for Not applicable.
   - **Observability / Deployment** — logs, metrics, alerts; env vars, migrations, rollout, rollback?

   **Ask in rounds** (`AGENTS.md` § Working economically). A round holds every question that doesn't
   depend on another open answer — numbered, each with your recommended answer and why; the answers
   decide the next round. Look up what the code, the docs, or the tracker can tell you instead of
   asking. Stop when nothing is left silently assumed.

   ```
   1. When the address is already subscribed, show the usual success message or say so?
      → Recommended: the usual message — saying so reveals who is on the list (Privacy).
   2. Does the form appear only in the article footer, or also in the blog sidebar?
      → Recommended: the footer only; the sidebar goes to Out of scope for this iteration.
   ```

   **Use the project's words.** Name concepts with the terms in `docs/GLOSSARY.md`. When the request
   uses a word the glossary lists under *Avoid*, or one word for two concepts, say which term you'll
   use or ask which is meant; when a new domain term is settled, add it to the glossary in the same
   change.

   Record every question and answer in **Clarifications**, with the date and the role that answered
   (requester, tech lead, legal) — in your own words, never a name or a quote.

5. **Create the folder** on the work branch `<type>/<slug>` (create it from the base branch if you're
   on a protected one): `cp -r specs/_templates specs/NNN-<slug>` with the next free number and a
   short kebab-case slug — the branch, folder, and pull request share it.

6. **Draft `spec.md`.** For each section that applies:
   - **Concrete content** — numbered, testable ACs (`AC1`, `AC2`…) that keep their numbers for life.
   - **Standard applies** — `> Standard project [area] applies (see .claude/rules/[file].md). No additional requirements.`
   - **Not applicable** — `> Not applicable: [one-line reason]` for a conditional section that doesn't apply.
   - **Optional and irrelevant** — leave the heading out entirely.

   WHAT and WHY only: no file paths, components, or code. A constraint on HOW goes in *Constraints &
   prior decisions*, with its reason; the design itself goes in `plan.md`.

   **Roles, not names.** Every decision — a clarification, an approval, a change request — is dated
   and attributed to a role (requester, developer, tech lead, legal), never to a person's name. No
   quotes or text copied from the tracker, and no "the requester said…": state the decision in your
   own words. The `tracker:` link is where people's words live, and git history holds who committed
   what (`specs/README.md` § Records name roles).

   **A feature split across spec folders** (a provider and its consumers): before the split, write
   the shared interface — parameter names, accepted values, field IDs, endpoints — in *Constraints &
   prior decisions* of both specs; the consumer names the provider's folder in `related-specs`, and
   the provider names its consumers (`specs/README.md` § Granularity).

   **A tracker task delivered in parts** (several spec folders, each going live on its own): list
   every part in `parts:`, in order, with what people can do once it's live. Look for a spec that
   already has this `tracker:` link: its list is the one to copy and bring up to date. Without it, the
   first part to go live closes the task (`specs/README.md` § Granularity).

7. **Frontmatter:** `feature-type`, `personal-data`, `tracker:` (a **link** — never copy or quote the
   task's text or its comments into the spec; the tracker and the repository have different audiences
   and access),
   `owners:` per filled section, `references:`. `status: draft`.

8. **Change-request mode** — amending a delivered feature, or one whose pull request is still open
   (feedback before the merge). Two weights (`specs/README.md` § Change requests):
   - **Light** — a precise adjustment the requester already decided, in the fast or careful lane:
     append `# CR N — <title> (YYYY-MM-DD) · light` with the request's link, the Delivered → Change
     row, and any acceptance criterion it adds or changes, tagged `(CR N)`. No plan or tasks part,
     no gate, status stays `implemented`; the entry is committed **with the change it records**. If
     the adjustment turns out to need a decision, it becomes a full change request. A light one ends
     here: steps 9–11 are for a new spec or a full change request.
   - **Full** — the request leaves something to decide. The rest of this step:
   - **Find the delta.** Compare the request now against what the spec records as delivered, plus
     the tracker comments since the spec last changed (`git log -1 --format=%cs -- specs/NNN-<slug>/`).
     Trackers rarely keep a description's revision history; the spec is the snapshot of what was built.
   - **Append a `CR N` section** (template at the end of `spec.md`): where it was requested (the
     link) and by which role, the intent in your words, and a Delivered → Change table.
   - **Add new ACs** with new numbers tagged `(CR N)`; strike through the ones it retires — don't
     delete them. Update only the sections the change touches; add to Clarifications, don't replace.
   - Set `status: in-review`. After the merge: a fresh branch named after the feature and the change
     (`feat/newsletter-signup-topics`), a new pull request, the same folder. **Before the merge** —
     the pull request is still open: the same branch and the same draft; the status goes
     `implemented` → `in-review` now, `approved` at the CR's gate, and back to `implemented` with its
     gate results (`specs/README.md` § Before the merge). A light one changes no status, either way.
   - **If the delta can't be recovered** — no folder, or a description rewritten without a trace — say
     so and ask. Never reconstruct the old requirement from the code and present it as fact.

9. **Mandatory section enforcement** — before handing the spec to planning, every required section is
   filled (concrete content, "Standard applies", or "Not applicable" — empty doesn't count):
   - [ ] Business has a paragraph and at least one success criterion
   - [ ] Functional has at least one numbered acceptance criterion
   - [ ] Out of scope has at least one item, or says "nothing intentionally excluded for this iteration"
   - [ ] Security and Testing are filled
   - [ ] Documentation has **both** Pre-implementable and Post-implementable filled or Not applicable — Usage guide too, for a tracker task: its text, or Not applicable — and End-user docs when the stamp names `end-user-docs`
   - [ ] Clarifications exists (may be empty)
   - [ ] `feature-type: ui | mixed` → Accessibility filled; `personal-data: yes` → Privacy filled

   **If any is empty, refuse to hand off to planning.** Name the gaps and offer to walk through them.
   Also read the spec against `docs/CONSTITUTION.md`: flag any conflict, and don't proceed until it's
   resolved or an explicit exception is recorded in the spec.

   **The usage guide is written now, with the spec** — for a tracker task whose requester will use
   what it delivers: how they'll do it, step by step, in their terms and their language, as
   *Documentation › Usage guide*. It's the requester's docs-first: approved with the spec at the
   gate, then posted on the task as a draft (`/adf:stakeholder-update guide`), so they can say
   "that's not how we'd use it" before the build. Nothing they'll use — a fix that restores what
   worked, an internal change — is `Not applicable`, with the reason. With the `end-user-docs`
   module, the doc tool's page is the guide: say so here, and fill End-user docs.

10. **Requirements review (optional).** For client-facing work the requester may want to agree the
    ACs before planning: set `status: in-review` and offer to share them. Posting to the tracker is a
    write the requester sees — show the exact text and post only on the developer's yes.

11. **Hand off to `/adf:write-plan`.** Approval happens at its gate, once the change surface is known —
    not here. `status: approved` is recorded only there, after the developer's explicit sign-off.
    Don't commit the folder before the gate unless the developer asks to save a draft
    (`spec: draft <slug>` on the work branch, status still `draft`).

## Rationalizations (do not accept these)

| Agent says... | Why it's wrong |
|---|---|
| "The requirements are clear enough, I'll skip clarification" | Ambiguities always exist. Uncovered gaps leak into tests and code as bugs. |
| "There's no task or written requirement, so I'll infer what they want" | Stop and ask. Plausible invented requirements are the failure this workflow exists to prevent. |
| "I'll copy the tracker description in for completeness" | Link it. The spec lives in git with a different audience and access than the tracker. |
| "Quoting the requester's comment is the most faithful record" | A quote copies the tracker into a repository with another audience, and a name outlives the role. State the decision in your words, attribute it to the role, and link the tracker. |
| "The pull request is still open — I'll just edit the spec in place" | After the gate, a change is a change request, merged or not: a `CR N` section on the same branch, so the delta stays visible. |
| "This change request is basically new — I'll start a new folder" | Splitting a feature's record destroys the before/after the delta is computed from. Amend the folder. |
| "I'll reconstruct what was delivered by reading the code" | If the delta isn't recoverable from the spec and the thread, ask. A reconstruction presented as fact is an invented requirement. |
| "I'll combine these into one acceptance criterion" | Each AC must be independently testable — and keeps its own number for tasks and tests to reference. |
| "I'll add implementation details to help the developer" | WHAT, not HOW. Design goes in `plan.md`; only reasoned constraints belong in the spec. |
| "I'll skip Security, it's a simple form" | Every spec gets Security. "Standard applies" is a valid answer; absent isn't. |
| "I'll mark Accessibility Not applicable for this UI feature" | UI features always have accessibility requirements — at least "WCAG 2.1 AA applies". |
| "The end-user doc isn't set up, so I'll mark End-user docs Not applicable" | Not applicable means nothing end users see or do changes. The page is needed; where it goes is a question for the developer. |
| "I'll fill Performance and Deployment in case we need them" | Speculative filling is worse than an absent section. |
| "The spec looks complete, I'll approve it" | Approval is the developer's, at the gate after the plan — when the change surface is known. |

## Verification

- [ ] Requirements came from the tracker task or the requester — none invented
- [ ] Every acceptance criterion is numbered and testable by an automated test
- [ ] Clarifications record every ambiguity resolved, with date and role
- [ ] No personal name and no quoted or copied tracker text anywhere in the folder — decisions are attributed to roles
- [ ] Concepts use the glossary's terms; a newly settled domain term was added to `docs/GLOSSARY.md`
- [ ] Edge cases cover empty states, error states, and boundaries
- [ ] Out of scope excludes adjacent features explicitly
- [ ] All always-required sections are filled; conditional ones filled or Not applicable with a reason
- [ ] Frontmatter `feature-type`, `personal-data`, `tracker` (a link), and `owners` are set
- [ ] For a change request: `CR N` section with the Delivered → Change table; new ACs tagged `(CR N)`; before the merge, on the open branch and draft
- [ ] For a split feature: the shared contract is in both specs, and `related-specs` links them
- [ ] For a task delivered in parts: `parts:` lists every part in order, this one included, with what people can do once it's live
- [ ] No conflict with `docs/CONSTITUTION.md`, or the conflict is explicitly resolved
- [ ] Status is `draft` or `in-review` — `approved` is recorded only at `/adf:write-plan`'s gate, after the developer's explicit sign-off

## Principles

- WHAT and WHY here; HOW in `plan.md`.
- Requirements come from people, never from plausible assumptions.
- Link the tracker; don't copy or quote it. Decisions name roles, not people.
- Delivered features are amended, never re-specified from scratch.
- Empty optional sections are fine; empty required sections block planning.
