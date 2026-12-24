# Changelog

All notable changes to the Agentic Development Framework. From v1.0.0, releases follow semantic versioning and are tagged `vX.Y.Z` ([decision 0017](docs/decisions/0017-semantic-versioning.md)); earlier releases are referenced by **commit SHA + date**.

Adopting projects: see [`docs/UPGRADING.md`](docs/UPGRADING.md) for the procedure to pull these changes into a project that already adopted an earlier skeleton version.

For each entry, **Upgrade impact** classifies the change against the [three-bucket file taxonomy](docs/UPGRADING.md#file-taxonomy-three-buckets):
- **Overwrite** — file is safe to copy verbatim from the new skeleton
- **Merge** — file has customization expectations; reapply your customizations on top
- **Additive** — new file, no existing project version to merge against

## Unreleased

- **`/adf:upgrade` and `/adf:adopt` offer only the connections the project doesn't have.**
  - **What:** the upgrade looked for connected services in `.mcp.json` alone, so it offered one the
    project reaches through its vendor's plugin or a claude.ai connector, and every service when
    `.mcp.json` didn't parse. Now a plugin turned on or a connector's tool allowed in
    `.claude/settings.json` counts too, and the skill drops what the project's docs say is connected.
    `/adf:adopt` lists what's connected before it asks about services, and offers only the rest.
  - **Where:** `scripts/upgrade.py`, `plugins/adf/skills/upgrade/{SKILL,manual}.md`,
    `plugins/adf/skills/adopt/SKILL.md`, `modules/README.md`, `docs/UPGRADING.md`, and
    `evals/static/test-upgrade.sh`.

  **Upgrade impact:**
  - **None to files:** both skills and the script come from the release.

## v2.15.0 — 2026-12-24 — Rules state outcomes, and a merge brings the session back

A minor release ([decision 0017](docs/decisions/0017-semantic-versioning.md)): nothing stops working
until a team acts, and `/adf:upgrade` carries out the removals. Two agents, a hook, and a setting are
gone:
- **`@adf:spec-writer` and `@adf:test-runner` are gone:** `/adf:write-spec` and `/adf:write-tests` do
  that work, and any subagent can follow them.
- **The `pr-state.sh` hook is gone,** with `PR_STATE` and `PR_WATCH_HOURS`.
- **`"model": "sonnet"` is gone from the project's settings.**

Some behaviors change on upgrade:
- Sessions start on each developer's own default model. Claude Code's is Opus, at twice Sonnet's price
  per token: a team that wants Sonnet for everyone puts the line back.
- `/adf:triage` suggests an effort, and the developer sets it.
- When a project's rule conflicts with the framework's, the upgrade proposes the framework's, case by
  case. The developer still approves the table.
- A session resumed after its pull request merged isn't told: say "merged".

- **Rules state outcomes, and leave the method to the model** (0124). The rules are shorter. The lanes,
  the approval gate, red then green, draft pull requests, and the human merge don't change.
- **A merge brings the session back** (0125). Once `/adf:open-pr` marks a pull request ready, one
  background command waits for the merge or the close. Nothing runs on a prompt or a reply.
- **`/adf:triage` checks what a task says** before building on it: the pages it links to, the claims the
  solution depends on, and any procedure it proposes.
- **A task delivered in parts** (0121) tells its followers as each part goes live.
- **End-user pages have a settled home** (0122): `/adf:adopt` and `/adf:upgrade` ask for the doc and the
  drafts location when they add the module.
- **`/adf:wrap-up` closes up another task** from a session in its own worktree.
- **`/adf-connect:connect` knows Google Analytics and Sentry,** and `/adf:upgrade` offers the
  connections a release adds.

**Upgrading from v2.14.0:**

1. **Run `/adf:upgrade`.** One draft pull request moves the pin to `v2.15.0` and updates the files the
   entries below list:
   - `.claude/rules/` — `claude-code.md`, `code-quality.md`, `git-workflow.md`, `observability.md`,
     `performance.md`, `security.md`, `testing.md`, and `ui-ux.md`;
   - `.claude/settings.json`, without `"model": "sonnet"`, and `.claude/hooks/config.sh`, without the
     hook's two settings;
   - `docs/TRACKER-INTEGRATION.md`, keeping the project's filled-in values, `specs/README.md`, and the
     `spec.md` template;
   - with `end-user-docs`, `docs/END-USER-DOCS.md`, keeping its settings.

   In a committed install, it also writes the skills, agents, hook scripts, and reference docs, and
   deletes the unedited copies of `spec-writer`, `test-runner`, and `pr-state.sh`, with the hook's
   entries in `.claude/settings.json`. An edited copy is listed under *needs you*. If you keep an edited
   `pr-state.sh`, keep its entries too.
2. **Search the project's own files for `spec-writer` and `test-runner`,** model overrides included, and
   drop the names.
3. **With the `end-user-docs` module, run `/adf:end-user-docs settings`** when `docs/END-USER-DOCS.md`
   doesn't name the end-user doc or the drafts location.
4. **For a task being delivered in parts now,** add the `parts:` list to the spec of the part still open.
5. **After the merge, run the upgrade report's commands on each machine,** from the project's folder.
   They add the marketplace at `v2.15.0`, update each plugin, restore `.claude/settings.json`, and list
   the plugins' versions.

From v2.13.1 or earlier, one upgrade takes every release since, and each release's own upgrade steps
still apply.

- **`/adf:open-pr` watches its pull request for the merge, and the `pr-state.sh` hook goes**
  ([decision 0125](docs/decisions/0125-one-watch-per-pull-request.md)).
  - **Why:** the hook ran at every session start, prompt, and reply, with or without a pull request, and
    could still miss a merge made just after its last check.
  - **Now:** marking a pull request ready for review starts one background command, which asks the host
    every two minutes and ends at the merge or the close. Its end tells the session which, and the agent
    decides what's next. Nothing runs on a prompt or a reply.
  - **Where:** `plugins/adf/skills/open-pr/{SKILL.md,merge-watch.md}` (`merge-watch.md` is new),
    `plugins/adf/skills/wrap-up/SKILL.md`, `plugins/adf/hooks/{hooks.json,_lib.sh,README.md}`,
    `plugins/adf/hooks/pr-state.sh` (removed), `skeleton/.claude/{settings.json,hooks/config.sh}`,
    `docs/ONBOARDING.md`, `AGENTS.md`, `evals/static/`.

  **Upgrade impact:**
  - **Overwrite (committed install):** the skills, `.claude/hooks/_lib.sh`.
  - **Additive (committed install):** `.claude/skills/open-pr/merge-watch.md`.
  - **Merge:** `.claude/hooks/config.sh` loses `PR_STATE` and `PR_WATCH_HOURS`; a project that keeps the
    lines isn't affected. On a committed install, `.claude/settings.json` loses the three `pr-state.sh`
    entries: remove them with the script, or each event reports a missing file.
  - **Removed (committed install):** `.claude/hooks/pr-state.sh`.
  - **Behavior on upgrade:** a session resumed after its pull request merged is no longer told: say
    "merged".

- **`/adf:triage` checks what a task says before building on it.**
  - **Why:** the requirements often sit in a page the task links to, and a procedure written in a task
    was easy to follow even when it was wrong.
  - **Now:**
    - **Triage reads the doc pages a task links to,** and names any it couldn't open.
    - **It checks the claims the solution depends on,** and says which it couldn't confirm.
    - **A procedure in the task is a proposal:** triage says what it would keep or change. A change to
      the outcome, the cost, or the risk is a question answered before building.
    - **Work the rest needs live in production first** is its own part and pull request, with what must
      be confirmed live before the next part starts (`specs/README.md` § Granularity).
  - **Where:** `plugins/adf/skills/triage/SKILL.md`, `skeleton/specs/README.md`,
    `docs/SKILLS-REFERENCE.md`, `evals/static/check-skills.sh`.

  **Upgrade impact:**
  - **Merge:** `specs/README.md` — one paragraph in § Granularity.
  - **Overwrite (committed install):** `.claude/skills/triage/SKILL.md`.

- **Rules state outcomes, and leave the method to the model**
  ([decision 0124](docs/decisions/0124-rules-state-outcomes.md)).
  - **Why:** much of the instructions' text taught general practice or fixed a method that current
    models don't need. The workflow — lanes, approval gate, red then green, draft pull requests, the
    human merge — and the hooks and permissions don't change.
  - **Now:**
    - **Shorter rules.** `performance.md`, `observability.md`, `ui-ux.md`, `security.md`, and
      `code-quality.md` keep the project's slots, the non-negotiables, the glossary, and the comments
      rule. `performance.md` gains a slot for budgets and known slow paths.
    - **Outcomes in place of methods.** `claude-code.md` says what makes Claude Code ask for permission
      instead of banning loops and scripts. "Never `git add .`" becomes "commit only what belongs to
      this change". File, task, mock, document, and hypothesis counts become the reason behind them.
    - **`/adf:triage` suggests an effort and never sets it.**
    - **`/adf:evaluate` is a short brief,** and `MCP-INTEGRATION.md` and `MEMORY-STRATEGY.md` lose the
      starter server and what the tools document themselves.
    - **`@adf:spec-writer` and `@adf:test-runner` are gone.** Ask any subagent to follow
      `/adf:write-spec` or `/adf:write-tests`.
    - **The triage and diagnose session evals install the skills again:** since the plugins became the
      source (0028), their project had none.
  - **Where:** `skeleton/.claude/rules/{claude-code,code-quality,git-workflow,observability,performance,security,testing,ui-ux}.md`,
    `plugins/adf/skills/{commit,diagnose,evaluate,implement,triage,write-docs,write-plan,write-tests}/SKILL.md`,
    `plugins/adf-dev/skills/dev-env/diagnose.md`, `plugins/adf/agents/{spec-writer,test-runner}.md`
    (removed), `plugins/adf/docs/{COST-MODEL,MCP-INTEGRATION,MEMORY-STRATEGY}.md`, the guides, and
    `evals/`.

  **Upgrade impact:**
  - **Overwrite:** `.claude/rules/{code-quality,security,testing,git-workflow}.md`, keeping the
    project's own `paths:`; on a committed install, the skills and reference docs above.
  - **Merge:** `.claude/rules/{claude-code,ui-ux,performance,observability}.md`. Keep every line the
    project wrote; the framework's own that went away can go.
  - **Removed (committed install):** `.claude/agents/{spec-writer,test-runner}/`. A project that names
    either, in a model override or its own docs, drops the name or keeps the agent as its own.
  - **Behavior on upgrade:** a careful or full task no longer raises the session's effort by itself: the
    triage suggests it, and the developer sets it.

- **The session's model is the developer's choice**
  ([decision 0123](docs/decisions/0123-the-sessions-model-is-the-developers.md)).
  - **What:** the skeleton's settings no longer set `"model": "sonnet"`, and no skill names a session
    model, switches it, or suggests a switch. `/adf:triage` still fits the effort to the lane, and the
    approval gate still offers a `/compact`. The agents, the two forked skills, and the `/deep-*`
    workflows keep their models.
  - **Where:** `skeleton/.claude/{settings.json,rules/claude-code.md}`, `skeleton/README.md`,
    `plugins/adf/skills/{triage,write-plan,implement,diagnose,handoff,spec-workflow}/SKILL.md`,
    `plugins/adf/skills/adopt/compatibility.md`,
    `plugins/adf/hooks/triage-first.sh`, `plugins/adf/docs/COST-MODEL.md`, the guides, scenarios, and
    examples, the triage eval cases, and `evals/static/{check-skills,test-upgrade}.sh`.

  **Upgrade impact:**
  - **Merge:** `.claude/settings.json` loses `"model": "sonnet"`, so sessions start on each developer's
    own default. Claude Code's is Opus, at twice Sonnet's price per token: a team that wants Sonnet for
    everyone puts the line back. A project that set another model gets a conflict to resolve: keep its
    line. `.claude/rules/claude-code.md`'s lanes table has an Effort column in place of Model.
  - **Overwrite (committed install):** the skills, the hook, and `docs/COST-MODEL.md`.

- **`/adf:wrap-up` closes up another task from a session in its own worktree** ([#227](https://github.com/aplyca/AgenticDevelopmentFramework/issues/227)).
  - **Why:** asked to close up a merged task whose session was gone, a session that `/adf:dispatch` had
    moved into a different task's worktree ran the steps from there. Claude Code refuses such a
    session's git commands in any other checkout, so it learned the way out from four refusals.
  - **Now:** step 1 asks whose task it is. For one the developer named, whose own session is gone, a
    new `another-task.md` says how to close it up:
    - The session leaves the worktree it entered (`ExitWorktree` with `keep`) before any git command,
      and goes back to it at the end.
    - It reads the named task's pull request, worktree, branch, and stashes, not its own, and leaves
      its own environment and commands running.
    - It isn't archived: it still has its own task.
  - **Where:** `plugins/adf/skills/wrap-up/{SKILL.md,another-task.md,main-checkout.md}`,
    `plugins/adf/docs/PARALLEL-AGENTS.md`, `docs/SKILLS-REFERENCE.md`.

  **Upgrade impact:**
  - **Overwrite:** `.claude/skills/wrap-up/{SKILL.md,main-checkout.md}`, and `docs/PARALLEL-AGENTS.md`
    with the `parallel-agents` module, on a committed install; packaged, they come with the plugin.
  - **Additive:** `.claude/skills/wrap-up/another-task.md` on a committed install.

- **Where end-user pages live is settled when the module is added** ([decision 0122](docs/decisions/0122-where-end-user-pages-live-is-settled-first.md), [#232](https://github.com/aplyca/AgenticDevelopmentFramework/issues/232)).
  - **Why:** an upgrade added the `end-user-docs` module and left the end-user doc and the drafts
    location as placeholders. The first feature's page was then marked Not applicable while the
    settings were empty, and its draft went into a new Doc away from the guides the team already had.
  - **Now:**
    - **`/adf:adopt` and `/adf:upgrade` ask for both** when they add the module, after listing the docs
      the team already has. `/adf:end-user-docs settings` asks them in a project that never answered.
    - **A guide is a page or subpage of the end-user doc.** A new doc is created only when the
      developer names it.
    - **Drafts can be `[Draft]` pages in the end-user doc,** when the team accepts that its readers see
      them. A private doc is still recommended when that doc is shared outside the team.
    - **`/adf:write-spec` asks about an empty setting** instead of marking the page Not applicable.
  - **Where:** `plugins/adf/skills/end-user-docs/{SKILL,settings}.md` (`settings.md` is new),
    `plugins/adf/skills/write-spec/SKILL.md`, `plugins/adf/skills/adopt/modules.md`,
    `plugins/adf/skills/upgrade/SKILL.md`, `modules/end-user-docs/{MODULE.md,files/docs/END-USER-DOCS.md}`,
    `modules/clickup/MODULE.md`, `docs/SKILLS-REFERENCE.md`.

  **Upgrade impact:**
  - **Merge:** `docs/END-USER-DOCS.md`, with the `end-user-docs` module: the comments and the examples
    changed, so keep your settings.
  - **Overwrite:** `.claude/skills/{end-user-docs,write-spec}/SKILL.md` on a committed install;
    packaged, they come with the plugin.
  - **Additive:** `.claude/skills/end-user-docs/settings.md` on a committed install with the module.
  - **Migration, by hand:** only when `docs/END-USER-DOCS.md` doesn't name the end-user doc or the
    drafts location: run `/adf:end-user-docs settings`.

- **A task delivered in parts tells its followers as each part goes live** ([decision 0121](docs/decisions/0121-a-task-delivered-in-parts.md), [#233](https://github.com/aplyca/AgenticDevelopmentFramework/issues/233)).
  - **Why:** one task became two spec folders and two pull requests. The first part went live, and
    nobody told the editors who could already use it: the delivered step only knew "live, so close the
    task" and "not live, so do nothing".
  - **Now:**
    - **`parts:` in `spec.md`'s frontmatter** lists every part of the task in order, with what people
      can do once each is live. `/adf:write-spec` fills it in, and `@adf:spec-analyzer` flags a spec
      that shares its `tracker:` link with a folder the list leaves out.
    - **A part that goes live while another isn't gets its own update:** what they can do with it now,
      and what comes next. It posts on its own, and the status stays. No new gate.
    - **The task is delivered once every part is live:** then the delivered update posts and the status
      moves.
    - **`/adf:end-user-docs` publishes a page** once every part it describes is live.
  - **Where:** `skeleton/specs/README.md` § Granularity, `skeleton/specs/_templates/spec.md`,
    `skeleton/docs/TRACKER-INTEGRATION.md` § Stakeholder updates; in `plugins/adf/`,
    `skills/{write-spec,write-plan,wrap-up,end-user-docs}/SKILL.md`, `skills/wrap-up/modules.md`,
    `skills/stakeholder-update/{SKILL,delivered,planned,status,guide}.md`, `agents/spec-analyzer.md`,
    `docs/SPEC-MODEL.md`, and the generated `workflows/deep-spec-analysis.js`.

  **Upgrade impact:**
  - **Merge:** `specs/README.md` (the new paragraph at the end of § Granularity) and
    `docs/TRACKER-INTEGRATION.md` (the paragraph after the moments table).
  - **Overwrite:** `specs/_templates/spec.md` (the `parts:` line, under `tracker:`; merge it if your
    team customized the template). On a committed install, also the skills, agent, workflow, and
    `docs/SPEC-MODEL.md` above; packaged, they come with the plugin.
  - **Migration, by hand:** only for a task being delivered in parts now: add the list to the spec of the
    part still open. A spec without `parts:` is the whole task, as before. A project that wrote its
    own rule for pages covering several parts in `docs/END-USER-DOCS.md` can drop it.

- **`/adf:upgrade` offers the connections a release adds.**
  - **What:** the upgrade's report lists the services `/adf-connect:connect` knows that the project's
    `.mcp.json` doesn't connect, and marks the ones new since the project's release. The skill offers
    every new one, and an older one when the project shows it uses the service. Each one chosen turns
    on `adf-connect` and becomes a follow-up, `/adf-connect:connect <service>`.
  - **Where:** `scripts/upgrade.py` (Needs you → Connections), `plugins/adf/skills/upgrade/{SKILL,manual}.md`,
    `modules/README.md`, `docs/UPGRADING.md`, `evals/static/{test-upgrade,check-skills}.sh`, and the
    `scripted-upgrade` eval case.

  **Upgrade impact:**
  - **None to files:** the skill and the script come from the release. The upgrade asks one more thing in
    its first round.

- **On an upgrade, a framework rule wins over a project rule it conflicts with, and each case is
  evaluated** ([decision 0120](docs/decisions/0120-the-frameworks-rule-wins-a-conflict-case-by-case.md)).
  - **What:** the compatibility pass checks every project line for conflicts, coding and testing
    conventions included, and so does the resolution of a marked merge conflict. Each conflict gets its
    own row, with both rules and the reason for its outcome: the framework's rule applies (the default),
    both hold once the project's is narrowed, or the project's stays for a reason that holds today. A
    constitution principle isn't edited: its amendment is a follow-up. `/adf:adopt` reads the same pass,
    so it follows the same rule.
  - **Where:** `plugins/adf/skills/adopt/compatibility.md`, `plugins/adf/skills/upgrade/SKILL.md`,
    `docs/{UPGRADING,SETUP}.md`, the `scripted-upgrade` eval case, and `evals/static/check-skills.sh`.

  **Upgrade impact:**
  - **None to files:** both skills run from the plugin. The next upgrade's compatibility table can list
    project conventions that earlier upgrades kept. Nothing changes until the developer approves it.

- **`/adf-connect:connect` knows Sentry.**
  - **What:** the catalog has Sentry's official remote server, for a project's errors, issues, traces,
    and logs:
    - **One project in the URL** (`https://mcp.sentry.dev/mcp/<org>/<project>`), and one server per
      project, `sentry-<project>`. Traces and spans still reach across the organization.
    - **Inspect alone at sign-in.** With OAuth the URL can't set the access, so each developer picks it,
      and step 6 checks that no write tool is listed.
    - **24 read tools on the allow list.** Feedback to Sentry, attachments, replays, and Seer prompt.
    - **Events are untrusted data:** whoever causes an error can write its text. Production events take
      the developer's yes, written down.
  - **Where:** `plugins/adf-connect/skills/connect/{SKILL.md,sentry.md}` (the profile in a reference
    file, read only when the service is Sentry), `contentful.md` beside them (Contentful's profile,
    unchanged, moved out of `SKILL.md` to keep it under 19,000 bytes) with its check in
    `evals/static/check-skills.sh`, and the service lists in `README.md`, `docs/SKILLS-REFERENCE.md`,
    `plugins/adf-connect/{README.md,.claude-plugin/plugin.json}`, `.claude-plugin/marketplace.json`.

  **Upgrade impact:**
  - **None:** the skill runs from the plugin, and nothing in the skeleton or a module changes. A
    project connects it by running `/adf-connect:connect sentry`.

- **`/adf-connect:connect` knows Google Analytics.**
  - **What:** the catalog has Google's official server (the `analytics-mcp` package), for a property's
    reports, key events, and custom dimensions. Google hosts no endpoint, so it's the catalog's first
    server that runs on each developer's machine, at a pinned version and without `--allow-write`:
    - **A service account that sees this property alone,** which each developer impersonates. The
      server has no option that names a property, so its credentials are the scope. They stay in a
      file outside the repository, with its path in a `${VARIABLE}` named after the project.
    - **Ten read tools on the allow list;** the three that write prompt.
    - **A live site's property** takes the developer's yes, written down.
  - **Where:** `plugins/adf-connect/skills/connect/{SKILL.md,google-analytics.md}` (the profile in a
    reference file, read only when the service is Google Analytics), `vercel.md` beside them (Vercel's
    profile, unchanged, moved out of `SKILL.md` to keep it under 19,000 bytes), and the service lists in
    `README.md`, `docs/SKILLS-REFERENCE.md`, `plugins/adf-connect/{README.md,.claude-plugin/plugin.json}`,
    `.claude-plugin/marketplace.json`.

  **Upgrade impact:**
  - **None:** the skill runs from the plugin, and nothing in the skeleton or a module changes. A
    project connects it by running `/adf-connect:connect google-analytics`.

## v2.14.0 — 2026-12-23 — Reviews check correctness, and the framework drops what Claude Code already does

A minor release ([decision 0017](docs/decisions/0017-semantic-versioning.md)): nothing stops working
until a team acts, and `/adf:upgrade` carries out the removals. Three names and one layer are gone:
- **`/adf:debug` is now `/adf:diagnose`** (`/diagnose` on a committed install).
- **`/adf:orchestrate` is gone:** `/adf:review` and `/adf:diagnose` name the agents to run in parallel.
- **`/adf:cost-report` is gone:** use Claude Code's `/usage`, and `COST-MODEL.md` § Measuring.
- **The Cursor rules are gone.** `AGENTS.md` still works in Cursor.

Some behaviors change on upgrade:
- `/adf:review` runs Claude Code's `/code-review` in every lane.
- The review update on the ticket is a draft until the developer has reviewed the change.
- Once a pull request is ready, each later push gets a comment saying what changed.
- The conversation compacts in Claude Code's own window, not at 300k tokens.

- **`/adf:review` checks correctness** (0108, 0109, 0113, 0118). It starts its lane's reviewers before
  it reads the diff: `/code-review` at `medium` in the fast and careful lanes and `high` in the full
  one, and `@adf:security-reviewer` with the diff's text. It searches for the callers of what changed,
  reads the commit bodies for the triage and the test evidence, and rates an unstated file a Warning.
- **`/adf:deep-review` costs less and hides less** (0114). It merges findings by problem before it
  verifies them: $0.97 a case on average in the review eval, down from $2.13. Every `/deep-*` workflow
  says when a step didn't return and keeps a finding whose verifier fails, and `/adf:deep-review`
  shows what its reviewers couldn't read.
- **Pull requests after ready** (0107, 0110, 0112). Manual steps outside the repository are planned in
  `plan.md` and ticked in the pull request; `/steward` or Auto-fix can keep it green; and a visible
  change's review update carries screenshots.
- **Who does what** (0111): five roles and a RACI matrix in `specs/README.md`. The developer merges.
- **A packaged session says when its plugins come from another release than its pin** (0116).
- **The unit module's opt-in browser project** (0103) runs component tests in a real browser, and the
  docker module's production image leaves out the development dependencies.
- **The docker module carries its own rule** (0119), so `AGENTS.md` and `claude-code.md` are shorter.
- **`/adf-connect:connect` knows Slack and Algolia.**

**Upgrading from v2.13.1:**

1. **Run `/adf:upgrade`.** One draft pull request moves the pin to `v2.14.0`, deletes the Cursor rules
   the project never edited, and updates the files the entries below list:
   - `AGENTS.md`, `CONTRIBUTING.md`, and `.claudeignore`;
   - `.claude/rules/` — `claude-code.md`, `code-quality.md`, `deployment.md`, `git-workflow.md`,
     `security.md`, `testing.md`, and `ui-ux.md`;
   - `.claude/settings.json` — two `deny` rules, for `.env.production` and `.env.staging`, and no
     `autoCompactWindow`;
   - `docs/TRACKER-INTEGRATION.md`, keeping the project's filled-in values, `specs/README.md`, and the
     `plan.md` and `tasks.md` templates;
   - with `docker`, the new `.claude/rules/docker.md`; with `github` or `gitlab`, the pull or merge
     request template.

   In a committed install, it also writes the skills, agents, workflows, and hook scripts, and deletes
   the unedited copies of `debug` and `orchestrate`. An edited copy or Cursor rule is listed under
   *needs you*: keep it as the team's own, or delete it.
2. **Search the project's own files for `/adf:debug` or `/debug`,** and change them to `/adf:diagnose`
   or `/diagnose`. Do the same for any mention of `/adf:orchestrate` or `/adf:cost-report`.
3. **After the merge, run the upgrade report's commands on each machine,** from the project's
   folder. They add the marketplace at `v2.14.0`, update each plugin, restore
   `.claude/settings.json`, and list the plugins' versions. Update Claude Code too
   (`claude update`): from v2.1.334 it compacts a 1M model near 400K tokens.
4. **With the `docker` module, run `/adf-dev:dev-env set up`** when it suits the team. It audits the
   stack and names what the app's Dockerfile needs for the smaller images; until then, nothing breaks.

From v2.13.0 or earlier, one upgrade takes every release since, and each release's own upgrade steps
still apply.

- **The docker module carries its own rule, and the always-loaded files have room again** ([decision 0119](docs/decisions/0119-a-modules-always-loaded-rule-ships-with-the-module.md)).
  - **Why:** `AGENTS.md` was 10 characters under its budget, and `claude-code.md` with
    `git-workflow.md` 4 under theirs. Every project loaded rules only the docker module's need.
  - **What:**
    - **`.claude/rules/docker.md`, new with the `docker` module,** says how an agent runs `make` and
      `docker` commands, and that only the developer changes the mode. It loads in every session.
      `claude-code.md` no longer says it.
    - **`modules/docker/install.sh` copies the rule** when the project has none.
    - **`AGENTS.md` is 325 characters shorter:** reasons and lists that `code-quality.md` and
      `specs/README.md` already give. No rule left.
    - Static checks hold where the rule lives; the module and upgrade tests cover its install.
  - **Where:** `skeleton/AGENTS.md`, `skeleton/.claude/rules/claude-code.md`, `modules/docker/`,
    `modules/README.md`, `scripts/upgrade-buckets.json`, `plugins/adf/skills/upgrade/manual.md`,
    `README.md`, `docs/UPGRADING.md`, and `evals/static/`.

  **Upgrade impact:**
  - **Additive:** `.claude/rules/docker.md`, only with the `docker` module. `/adf:upgrade` adds it;
    by hand, rerun `modules/docker/install.sh`. Take it together with `claude-code.md`, which loses
    the same lines.
  - **Merge:** `AGENTS.md` and `.claude/rules/claude-code.md`.
  - **Overwrite:** committed install: `.claude/skills/upgrade/manual.md`, as `/adf:upgrade` writes it;
    packaged, it comes with the plugin.

- **The skeleton's files agree on who posts, who merges, and when every test runs, and its rules load for more languages.**
  - **Why:** an audit of the skeleton against the plugins and decisions 0069, 0110, and 0111. Four
    rules had been changed in one file and left as they were in another, and five smaller gaps had
    no change behind them.
  - **What:**
    - **The review update waits for the developer's word under *Updates post: on their own* too,**
      as decision 0110 says; the setting listed it with the updates that post by themselves. The
      flow table's Deliver row now moves the status and drafts the update.
    - **The developer merges** in `README.md` and `CONTRIBUTING.md` too (0111); both said the reviewers.
    - **The regression tier runs in the full gate, in every lane** (0069); the testing rule and the
      `unit` module still said only for a full-lane change.
    - **`security.md` and `code-quality.md` load for** PHP, Ruby, Java, Kotlin, C#, Swift, Vue, and
      Svelte files, and `/adf:init-project` adds any other language the project writes.
    - **`deployment.md` loads for** `.gitlab-ci.yml` and `.gitlab/`.
    - **`.env.production` and `.env.staging` are denied** like `.env`, and the Claude Code rule
      says denied env files, not every secret one.
    - **Submit stays enabled on an invalid form,** which shows its errors and moves focus to the
      first invalid field; a disabled button never shows them.
    - **A question for the requester** goes on the task on the developer's yes; one line said only
      a human asks it.
  - **Where:** `skeleton/README.md`, `skeleton/CONTRIBUTING.md`, `skeleton/specs/README.md`,
    `skeleton/docs/TRACKER-INTEGRATION.md`, `skeleton/.claudeignore`,
    `skeleton/.claude/settings.json`, `skeleton/.claude/rules/` (`claude-code.md`,
    `code-quality.md`, `deployment.md`, `security.md`, `testing.md`, `ui-ux.md`),
    `plugins/adf/skills/init-project/SKILL.md`, `plugins/adf-dev/skills/unit/SPECIFICATION.md`,
    `modules/unit/MODULE.md`, `docs/ONBOARDING.md`, and decision 0058's status line.

  **Upgrade impact:**
  - **Overwrite:** committed install: `.claude/skills/init-project/SKILL.md` and, with the `unit`
    module, `.claude/skills/unit/SPECIFICATION.md`, as `/adf:upgrade` writes them; packaged, they
    come with the plugins.
  - **Merge:** every `skeleton/` file under *Where*. In `docs/TRACKER-INTEGRATION.md`, keep your
    *Updates post* value; `on their own` now leaves the review update to the developer's word. In
    `.claude/settings.json`, add the two `deny` rules, unless the project commits
    `.env.production` or `.env.staging` with no secrets and agents need to read it. In the rules,
    keep your own `paths:` and add the languages you write.

- **The `/deep-*` workflows keep a finding whose verifier fails, and the sensitive-area hook says to move up a lane and carry on.**
  - **Why:** a harness audit against Sonnet 5.6 and Opus 5.6. An agent that returns nothing was
    handled; one that fails outright (it stalls, or the turn's token budget runs out) was not. A
    verifier that failed took its finding out of the report, a critical one too, and a failed merge or
    cross-check ended the run after its reviews were done. And `careful-paths` told a fast-lane task to
    stop, where `specs/README.md` § Lanes says to move into the careful lane and carry on.
  - **What:**
    - **A finding whose verifier fails comes back unverified** in `/adf:deep-review`,
      `/adf:deep-spec-analysis`, and `/adf:deep-drift-sweep`.
    - **A failed step no longer ends the run:** without its merge step, `/adf:deep-review` groups the
      findings by file, line, and title; `/adf:deep-context-audit` lists the spec-records sweep or the
      cross-check under `incomplete`.
    - **`/adf:deep-drift-sweep` keeps the spec path it was given,** not the one the agent wrote back,
      so an audited spec isn't listed as not audited.
    - **`/adf:deep-review`'s merge step sees where a finding's evidence was cut** to 300 characters.
    - **The `careful-paths` message** says to move to the careful lane, say so, apply its checklist,
      and make the edit again. It still stops the first edit in each area, once per session.
    - **The eval runner** marks a run its turn or budget cap ended as `CAPPED`, apart from `ERROR`,
      and each transcript splits its tokens by billing class. The `careful-paths` case expects the
      careful lane, not a stop.
  - **Where:** `plugins/adf/workflows/deep-review.js`, `deep-spec-analysis.js`, `deep-drift-sweep.js`,
    and `deep-context-audit.js`, `plugins/adf/hooks/careful-paths.sh`,
    `evals/dynamic/run-session-evals.sh`, and
    `evals/dynamic/fixtures/plugin-hooks/careful-paths.expected.md`.

  **Upgrade impact:**
  - **Overwrite:** committed install: `.claude/workflows/deep-review.js`,
    `.claude/workflows/deep-spec-analysis.js`, `.claude/workflows/deep-drift-sweep.js`,
    `.claude/workflows/deep-context-audit.js`, and `.claude/hooks/careful-paths.sh`, as
    `/adf:upgrade` writes them; packaged, they come with the plugin.

- **`/adf:review` reads the commit bodies, not only their subjects.**
  - **Why:** in two of five `adf-review` runs on the careful review case (#254, #255), the review
    said the commit had no `Red:`/`Green:` lines, a false finding: it had run only
    `git log --oneline`, which drops the bodies. Step 1 says the bodies carry a fast- or
    careful-lane change's triage (decision 0095), but step 2's command didn't print them.
  - **What:**
    - **Step 2 runs `git log --format='%h %s%n%b' <base>..HEAD`,** and says what `--oneline`
      loses: the `Lane`, `Done when`, `Files`, `Red`, and `Green` lines the later steps check.
    - **Step 11 reads the test evidence from those bodies,** and a body it didn't read is not a
      commit without evidence.
    - **The parallel reviewers where workflows are off get the bodies too,** and
      `@adf:code-reviewer` asks for them; given only subjects, it lists the evidence under what it
      couldn't check, not as missing.
    - A static check holds it; the careful review case lists the claim as a false positive.
  - **Where:** `plugins/adf/skills/review/SKILL.md`, `plugins/adf/agents/code-reviewer.md`,
    `evals/static/check-skills.sh`, and `evals/dynamic/fixtures/review/careful-editor-lookup.expected.md`.

  **Upgrade impact:**
  - **Overwrite:** committed install: `.claude/skills/review/SKILL.md` and
    `.claude/agents/code-reviewer/`, as `/adf:upgrade` writes them; packaged, they come with the
    plugin.

- **`/adf:deep-review` shows the gaps its reviewers report.**
  - **Why:** the review suite's run of 2026-12-14 (recommendation 2). In the full case the security
    reviewer didn't read the spec, plan, and tasks files, and the correctness reviewer read
    `plan.md` and `tasks.md` only in part. Both said so in `notChecked`, mixed with the tests and
    lint a read-only review never runs, deep in a result too long to show. Neither reached the
    developer.
  - **What:**
    - **Each reviewer returns `gaps` apart from `notChecked`:** what it should have read and didn't,
      with the reason. `notChecked` keeps only what a read-only review never does. The prompt asks
      the reviewer to read what's missing first, and to list what's left.
    - **The workflow logs each gap beside the counts, with its dimension,** and the result opens with
      `incomplete` and `gaps`, before `scope` and `dimensions`.
    - A static check holds it.
  - **Where:** `plugins/adf/workflows/deep-review.js` and `evals/static/check-skills.sh`.

  **Upgrade impact:**
  - **Overwrite:** committed install: `.claude/workflows/deep-review.js`, as `/adf:upgrade` writes
    it; packaged, it comes with the plugin.

- **`/adf:review` rates an unstated file a Warning in the careful lane too** ([decision 0095](docs/decisions/0095-each-step-has-one-owner.md)).
  - **Why:** the review suite's run of 2026-12-14 (recommendation 3). The careful case also fixes a
    typo in `src/billing/`, a sensitive area outside the commit's stated files. `/adf:review` rated
    it a Nit in that run and in three of four runs since, while `@adf:security-reviewer` and
    `/adf:deep-review` rated it higher. Step 3 made unstated files a Warning only in its fast-lane bullet, though
    decision 0095 says it for every lane that states its files.
  - **What:**
    - **Step 3 states the rule once for the fast and careful lanes:** files beyond the ones stated
      are a Warning until a commit body or the triage states them, however small the edit, one in
      a sensitive area too. A trigger the lane doesn't cover stays Critical.
    - **In the careful lane, a risk or sensitive area the triage didn't name gets the checklist
      that fits it,** as a billing file in an authorization change gets the payments checklist.
    - **`@adf:code-reviewer` says the same:** its scope check no longer makes every unstated
      trigger critical, only one the lane doesn't cover.
    - A verification line and a static check hold it; the careful review case's rubric asks for at
      least a Warning.
  - **Where:** `plugins/adf/skills/review/SKILL.md`, `plugins/adf/agents/code-reviewer.md`,
    `evals/static/check-skills.sh`, and `evals/dynamic/fixtures/review/careful-editor-lookup.expected.md`.

  **Upgrade impact:**
  - **Overwrite:** committed install: `.claude/skills/review/SKILL.md` and
    `.claude/agents/code-reviewer/`, as `/adf:upgrade` writes them; packaged, they come with the
    plugin.

- **`/adf:review` hands `@adf:security-reviewer` the diff's text** ([decision 0118](docs/decisions/0118-security-reviewer-gets-the-diff-text.md)).
  - **Why:** the review suite's run of 2026-12-14 (recommendation 1). The agent can't run git, and
    step 2 started it "with the diff" before the lead had more than `git diff --stat`. Both leads
    passed the command's name and a file list, so the agent audited the current files and couldn't
    see what the change removed: the careful case deletes the test for signed-out visitors.
  - **What:**
    - **Step 2 runs `git diff <base>...HEAD` and, in the next call, starts the agent** with the
      output pasted verbatim, every hunk, the changed files, and the request and its "done when";
      nothing reviews the output before the agent starts. A diff too long to come back whole goes
      as the risk area's files, with the rest named.
    - **The agent stays read-only.** It reads the removed lines as closely as the added ones, and
      when it gets no diff text it says so at the top and lists what the current files can't show
      under **Not checked**.
    - **The parallel reviewers where workflows are off** get the text of the diff and the commit
      list in their prompts.
    - A rationalization, a verification line, and a static check hold it; the careful review case's
      rubric checks the agent cites the deleted test.
  - **Where:** `plugins/adf/skills/review/SKILL.md`, `plugins/adf/agents/security-reviewer.md`,
    `docs/AGENTS-REFERENCE.md`, decisions 0109 (status) and 0118, `evals/static/check-skills.sh`,
    and `evals/dynamic/fixtures/review/careful-editor-lookup.expected.md`.

  **Upgrade impact:**
  - **Overwrite:** committed install: `.claude/skills/review/SKILL.md` and
    `.claude/agents/security-reviewer/`, as `/adf:upgrade` writes them; packaged, they come with the
    plugin.

- **The `/deep-*` workflows say when a step didn't return, and `/adf:deep-review`'s reviewers say what they couldn't check.**
  - **Why:** a harness audit of the workflows and hooks. When a workflow's first agent didn't
    return, the workflow reported the same as an empty branch or repository: `/adf:deep-review` said
    "No changes found", `/adf:deep-spec-analysis` "NO SPEC FOLDER". And `/adf:deep-context-audit`
    reported a cross-check that didn't return as "0 contradictions". The review eval of 2026-12-10
    also saw deep-review's reviewers carry on after a refused command without saying so.
  - **What:**
    - **A first step that didn't return is reported as such** in all four workflows (scope, locate,
      discover, inventory), with `incomplete` naming the step; `/adf:deep-spec-analysis` gives its
      `INCOMPLETE` verdict.
    - **`/adf:deep-context-audit` returns `incomplete`,** like the other workflows: the files whose
      check didn't return, the spec-records sweep, and the cross-check. Each file's result keeps the
      path it was given, not the one the agent wrote back.
    - **Each `/adf:deep-review` reviewer returns `notChecked`:** what it couldn't check and why (a
      refused or failing command, a file it couldn't read), shown with its dimension in the result.
  - **Where:** `plugins/adf/workflows/deep-review.js`, `deep-spec-analysis.js`, `deep-drift-sweep.js`,
    and `deep-context-audit.js`.

  **Upgrade impact:**
  - **Overwrite:** committed install: `.claude/workflows/deep-review.js`,
    `.claude/workflows/deep-spec-analysis.js`, `.claude/workflows/deep-drift-sweep.js`, and
    `.claude/workflows/deep-context-audit.js`, as `/adf:upgrade` writes them; packaged, they come
    with the plugin.

- **Reviewers report what they find, and a filter decides; `/adf:open-pr` keeps the developer informed while it waits.**
  - **Why:** a prompt audit of the `adf` plugin against Opus 5.5 and Sonnet 5.5. Both follow a
    conservative reporting instruction ("report only real issues") literally: they find a bug and
    leave it out when they judge it below the bar, so a review loses bugs it found. And a line saying
    the developer hears from the agent once can keep them silent through a long wait for CI and the
    preview.
  - **What:**
    - **`/adf:deep-review`'s reviewers and `/adf:deep-spec-analysis`'s lenses report every issue,**
      with how sure they are: the workflow's verify step already tries to refute each one, so the
      filtering happens there.
    - **`/adf:review` states its bar:** an issue that could cause wrong behavior, a failing test, a
      security hole, or a misleading result, with a fix and how sure the reviewer is; style and
      naming are nits.
    - **`/adf:open-pr` still hands the pull request over in one report,** at step 10, without asking
      for silence until then.
    - **`COST-MODEL.md` no longer lists Opus 4.8 for `/fast`:** its fast mode was removed on
      2026-11-30.
  - **Where:** `plugins/adf/workflows/deep-review.js` and `deep-spec-analysis.js`, the `review` and
    `open-pr` skills, and `plugins/adf/docs/COST-MODEL.md`.

  **Upgrade impact:**
  - **Overwrite:** committed install: `.claude/workflows/deep-review.js`,
    `.claude/workflows/deep-spec-analysis.js`, `.claude/skills/{review,open-pr}/SKILL.md`, and
    `docs/COST-MODEL.md`, as `/adf:upgrade` writes them; packaged, they come with the plugin.

- **A packaged session says when its plugins come from another release than its pin** ([#212](https://github.com/aplyca/AgenticDevelopmentFramework/issues/212), [decision 0116](docs/decisions/0116-a-session-says-when-its-plugins-arent-the-pin.md)).
  - **Why:** Claude Code keeps one copy of a marketplace's plugins per machine, and a session that
    starts in a checkout with another pin moves it. On one machine, a worktree of an old feature
    branch moved it to v2.12.0, and a v2.13.1 project ran v2.12.0's skills with nothing saying so.
  - **What:**
    - **The session-context hook compares the plugin release running with the checkout's pin** in
      `.claude/settings.json`. On a release pin that doesn't match, it says which release runs and
      why, and asks the agent to tell the developer.
    - **It suggests what fits the direction.** An older pin is likely a branch cut before an
      upgrade: bring it up to date. A newer one gets the commands that bring the machine to it,
      which an upgrade's report also gives.
    - **It names the repository's other checkouts that pin another release,** which move the copy
      again when a session starts there.
    - **Only a plugin with this check can report,** so a machine whose copy an older release moved
      stays silent until its pins reach this release. One registration per release line, which
      would stop projects sharing a copy, is left for its own decision.
  - **Where:** `plugins/adf/hooks/session-context.sh` and `_lib.sh`, the hooks README,
    `docs/UPGRADING.md` § On each machine, decision 0116, and the hook tests.

  **Upgrade impact:**
  - **Overwrite:** `.claude/hooks/session-context.sh` and `.claude/hooks/_lib.sh` on a committed
    install, where the check stays silent: it reads the plugin's version. Packaged, it comes with
    the plugin, and reports from the first session that runs this release.

- **`/adf:debug` is now `/adf:diagnose`** ([#221](https://github.com/aplyca/AgenticDevelopmentFramework/issues/221), [decision 0115](docs/decisions/0115-debug-becomes-diagnose.md)).
  - **Why:** a committed install names its skills bare, and Claude Code has a bundled `/debug` that
    reads its own debug log. In Claude Code 2.1.337 the project's skill wins, so in a committed
    install Claude Code's `/debug` couldn't be reached. The same test showed the framework's
    `/review` shadowing only a hidden alias of `/code-review`, which stays reachable, so `review`
    keeps its name.
  - **What:**
    - **The skill is `diagnose` in both forms:** `/adf:diagnose` packaged, `/diagnose` committed.
      Its steps are unchanged, and the `@adf:debugger` agent keeps its name.
    - **A static check fails when a committed skill or workflow takes the name of a Claude Code
      command or bundled skill,** with `review` kept on purpose.
    - **The conversion between the two forms leaves a file name alone:** `<this skill's base
      directory>/diagnose.md` in the `dev-env` and `e2e` skills stays a file.
  - **Where:** `plugins/adf/skills/diagnose/` (was `debug/`), and every file that named it: the
    `triage`, `spec-workflow`, `dev-env`, and `e2e` skills, the `debugger` agent, `COST-MODEL.md`,
    `.claude/rules/claude-code.md`, the docker module's guide, the README, onboarding, the skills
    reference, and two scenarios; `scripts/forms.py`; decision 0115; the static checks and the
    upgrade test; the `diagnose` session-eval suite (was `debug`).

  **Upgrade impact:**
  - **Overwrite**, on a committed install: `.claude/skills/debug/` goes and
    `.claude/skills/diagnose/SKILL.md` arrives — the upgrade does both, and flags the old copy if
    the project edited it. Also `.claude/skills/{triage,spec-workflow}/SKILL.md`,
    `.claude/agents/debugger/agent.md`, `docs/COST-MODEL.md`, and, with the docker or e2e module,
    `.claude/skills/dev-env/` or `.claude/skills/e2e/`. Packaged, they come with the plugin.
  - **Merge:** `.claude/rules/claude-code.md` (the lanes table names `/diagnose`).
  - **Migration (by hand):** search the project's own files — its rules,
    `docs/getting-started/DEV-SETUP.md`, its notes — for `/debug` and `/adf:debug`, and change them
    to `/diagnose` and `/adf:diagnose`. Carry any edit the project made to its copy of
    `.claude/skills/debug/SKILL.md` over to `.claude/skills/diagnose/SKILL.md`.

- **`/adf:deep-review` merges findings by problem before it verifies them, with fewer dimensions** ([#220](https://github.com/aplyca/AgenticDevelopmentFramework/issues/220), [decision 0114](docs/decisions/0114-deep-review-merges-before-it-verifies.md)).
  - **Why:** in the review eval, `/adf:deep-review` cost 8 to 14 times `/adf:review` and found
    nothing `/code-review high` missed. Its checkers used about three quarters of the tokens and
    refuted 1 finding of 47: a problem raised by four dimensions on other lines or in other words
    was verified four times. `conventions` and `tests-and-evidence` repeated the other dimensions,
    and no dimension followed the fast case's broken caller.
  - **What:**
    - **One agent merges the critical and warning findings by problem,** and each problem gets one
      checker, which sees every dimension's evidence. Checkers are capped at 20 problems a review.
    - **`tests-and-evidence` folds into `spec-compliance`,** and **`conventions` into
      `correctness`,** which now searches for the callers of each changed function and says what it
      searched.
    - **`correctness` doesn't run `/code-review`,** as #220's report proposed: inside a workflow's
      agent, `/code-review` ran forked and reported into the agent's structured output, and its
      findings were lost in 3 runs of 3.
    - **`@adf:code-reviewer`'s "Correctness" section is now "Spec compliance and correctness,"**
      with a line that searches for each changed function's callers.
    - **Measured on the review eval's three cases,** one run each: all 9 planted problems found,
      up from 8, with no false positive, at $0.97 a case on average, down from $2.13.
  - **Where:** `plugins/adf/workflows/deep-review.js`, `plugins/adf/agents/code-reviewer.md`,
    `plugins/adf/docs/COST-MODEL.md`, `docs/SKILLS-REFERENCE.md`; decision 0114; the static checks
    in `evals/static/check-skills.sh`; a section in the review eval report.

  **Upgrade impact:**
  - **Overwrite:** `.claude/workflows/deep-review.js`, `.claude/agents/code-reviewer/agent.md`, and
    `docs/COST-MODEL.md` on a committed install; packaged, they come with the plugin.

- **`/adf:review` runs `/code-review medium` in the fast lane too** ([#220](https://github.com/aplyca/AgenticDevelopmentFramework/issues/220), [decision 0113](docs/decisions/0113-code-review-in-the-fast-lane.md)).
  - **Why:** the fast lane read for correctness inline. In the review eval, that read found the fast
    case's broken caller in 1 of 3 runs before decision 0109 made it search for callers.
    `/code-review medium` found it whenever it searched, and reported no false positive in 9 runs.
    `low`, which #220 proposed for the fast lane, never followed a caller.
  - **What:**
    - **Step 2 starts `/code-review` in every lane in Claude Code:** `medium` in the fast and
      careful lanes, `high` in the full lane, with the level alone and no target. Step 7 says the
      review never uses `low`.
    - **The skill's own search for callers stays in every lane,** whether `/code-review` ran or not.
      Left to `/code-review`, the fast case's broken caller was lost in one run of three; with the
      skill's search kept, it was found in all three, at $0.20 a fast-lane review, up from $0.16.
    - **Without `/code-review`,** another AI tool or a run that fails, the skill reads the rest of
      correctness inline.
  - **Where:** `plugins/adf/skills/review/SKILL.md`; decisions 0108 and 0109 (status) and 0113; the
    static check in `evals/static/check-skills.sh`; the fast case's checklist in
    `evals/dynamic/fixtures/review/`.

  **Upgrade impact:**
  - **Overwrite:** `.claude/skills/review/SKILL.md` on a committed install; packaged, it comes with
    the plugin.

- **The review update waits for the developer's review, and a visible change's carries screenshots** ([#239](https://github.com/aplyca/AgenticDevelopmentFramework/issues/239), [#240](https://github.com/aplyca/AgenticDevelopmentFramework/issues/240), [decision 0110](docs/decisions/0110-the-review-update-waits-for-the-developers-review.md)).
  - **What:** in an adopting project, one task got six updates in a day, and the requester was twice
    asked to try a version the developer hadn't reviewed yet. Review updates for new filters went
    out as text only: the agent judged the numbered steps enough, and on ClickUp an update that
    posts on its own carries no image.
    - **The review update is a draft** when `/adf:open-pr` marks the pull request ready, shown in
      its report with its screenshots, and **posts on the developer's word** once they've reviewed
      the change on the preview, or through `/adf:stakeholder-update review <task>` from any session.
      It's a gate now. A fix they ask for first rewrites the draft. With nothing to try or see, none
      is written. Merged without the word, the delivered update says what changed. The status still
      moves to review at ready.
    - **A visible change's review update carries screenshots by default,** around three, each beside
      its step; the developer keeps or drops them. On a tracker that can't show images, the draft
      carries the `[Screenshot N]` placeholders.
    - **When the preview can't show the change** (it needs data nobody has entered yet), the
      screenshots come from the local environment with its test data, restarted with the project's
      start task and stopped after, and the update says so.
    - **A change request's gate posts a planned update only when the change alters what the
      followers were told.** The task's first full-lane gate still posts one.
  - **Where:** `plugins/adf/skills/stakeholder-update/{SKILL.md,review.md,screenshots.md,planned.md,delivered.md}`,
    `plugins/adf/skills/open-pr/{SKILL.md,tracker.md}`, `plugins/adf/skills/write-plan/SKILL.md`;
    `skeleton/AGENTS.md` § Requirements & traceability, `skeleton/docs/TRACKER-INTEGRATION.md`;
    `modules/clickup/MODULE.md`; the README, `docs/SKILLS-REFERENCE.md`, `docs/ONBOARDING.md`, the
    change-request scenario and the newsletter examples. To stay within its budget, `AGENTS.md`
    drops "and your report shows their text" from the line: the skills say it.

  **Upgrade impact:**
  - **Merge:** `AGENTS.md` (the *Keep the stakeholders informed* line) and
    `docs/TRACKER-INTEGRATION.md` (§ Rules for agents, the moments table, the screenshot sentence,
    and the *Images in comments* setting).
  - **Overwrite:** `.claude/skills/stakeholder-update/{SKILL.md,review.md,screenshots.md,planned.md,delivered.md}`,
    `.claude/skills/open-pr/{SKILL.md,tracker.md}`, and `.claude/skills/write-plan/SKILL.md` on a
    committed install; packaged, they come with the plugin.
  - A project whose *Images in comments* setting already says the review update carries
    placeholders needs no change there.

- **Once the pull request is ready, each later push gets a comment saying what changed** ([decision 0112](docs/decisions/0112-a-comment-for-each-push-after-ready.md)).
  - **Why:** after ready, a push came from a review fix, a change request, a watcher's CI fix, or a
    sync. It left only commits and a rebuilt description, which notifies no one and doesn't say
    what changed since a reviewer last looked. The in-between updates are for the developer and
    the reviewers, not the requester on the tracker.
  - **Now:**
    - `/adf:open-pr refresh` has a new step 7. Once the pull request is ready, each push gets one
      comment on it: what changed and why (the developer's request, a reviewer's comment with its
      link, a failing check, `CR N`) and what was verified again.
    - There's none on a draft, nothing for the requester, and no mentions.
    - A sync gets one only when it resolved a conflict or brought in app files.
    - The old step 7 is now step 8.
    - `sync.md` and the GitLab mapping (`glab mr note create`) follow.
    - `.claude/rules/git-workflow.md` allows this comment and keeps any other for when a human asks.
    - `AGENTS.md` § Ground rules lists it with the agent's other actions. To stay within its size
      budget, *Evaluate honestly* drops two filler phrases.
  - **Where:** `plugins/adf/skills/open-pr/{refresh.md,sync.md,gitlab.md}`;
    `skeleton/.claude/rules/git-workflow.md`; `skeleton/AGENTS.md`; `docs/SKILLS-REFERENCE.md`,
    `docs/ONBOARDING.md`; the open-pr refresh fixture.

  **Upgrade impact:**
  - **Merge:** `AGENTS.md` (§ Ground rules, the *Nothing leaves this machine* line, and § AI
    interaction rules, *Evaluate honestly*).
  - **Overwrite:** `.claude/rules/git-workflow.md` (§ Pull requests and outward actions), and
    `.claude/skills/open-pr/{refresh.md,sync.md,gitlab.md}` on a committed install; packaged, they
    come with the plugin.

- **Who does what: five roles and a RACI matrix** ([decision 0111](docs/decisions/0111-who-does-what.md)).
  - **Why:** the rules said who acts at each step, but piece by piece, across `AGENTS.md`, the
    tracker guide, and the specs README, and the flow table disagreed with `AGENTS.md` on who merges.
  - **Now:** `specs/README.md` has a new § Who does what.
    - It defines the five roles: requester, followers, developer, reviewers, and agent.
    - A RACI matrix gives each step, from the requirement to the release statuses, one accountable
      role: the requester answers for the requirement, the developer for every step after it, and
      the agent for none.
    - The flow table's Deliver row now says the developer merges, as `AGENTS.md` does.
    - `AGENTS.md`'s documentation table names the section in the `specs/README.md` row.
    - The onboarding guide and the framework's guide point to it.

  **Upgrade impact:**
  - **Merge:** `specs/README.md` (the new § Who does what, before § Records name roles, and the
    flow table's Deliver row) and `AGENTS.md` (the `specs/README.md` row in § Project documentation).

- **`/adf:review` starts the reviewers its lane requires before it reads the diff itself** ([#220](https://github.com/aplyca/AgenticDevelopmentFramework/issues/220), [decision 0109](docs/decisions/0109-review-starts-its-reviewers-first.md)).
  - **Why:** in the review eval, `/adf:review` skipped `/code-review` and `@adf:security-reviewer`
    in 5 of 6 careful and full runs. It had already read the diff, and judged them redundant. In
    the fast lane, two of three runs said they had followed a changed component to its callers
    without searching, and missed the caller it broke.
  - **What:**
    - **Step 2 starts them.** It reads the commits and the changed files, takes the lane, and
      starts `@adf:security-reviewer` (authorization, personal data, payments) and, in the careful
      and full lanes, `/code-review` at the lane's level, before it reads the full diff. Steps 3
      and 7 keep their numbers.
    - **A required reviewer the skill skips means the verdict can't be approve.** One that fails,
      or that the tool doesn't have, is done inline and named under what wasn't reviewed.
    - **The fast lane's inline read searches for callers** of each function, component, or type
      whose signature or behavior changed, and names the search.
    - A rationalization, a red flag, and two verification lines hold the order. Decision 0109 also
      corrects 0108: `/code-review` at `low`–`high` doesn't verify its findings.
  - **Where:** `plugins/adf/skills/review/SKILL.md`; decisions 0108 (status) and 0109; a static
    check in `evals/static/check-skills.sh`.

  **Upgrade impact:**
  - **Overwrite:** `.claude/skills/review/SKILL.md` on a committed install; packaged, it comes with
    the plugin.

- **A session eval that compares reviewers on the same diffs** (framework evals,
  [#220](https://github.com/aplyca/AgenticDevelopmentFramework/issues/220),
  [decision 0108](docs/decisions/0108-review-checks-correctness-with-code-review.md)).
  - **Why:** decision 0108 left open whether `/code-review` belongs in the fast lane,
    `/security-review` beside `@adf:security-reviewer`, and which `/adf:deep-review` dimensions earn
    their cost, until someone measured them on the same diff.
  - **Now:** the `review` suite of `run-session-evals.sh` builds a packaged newsletter site and three
    work branches, one per lane, each with a planted correctness bug, security bug, and spec
    violation, and the expected findings in `<case>.expected.md`. `--variants` runs each case once
    per reviewer: `/adf:review`, `/code-review low|medium|high`, `/security-review`,
    `@adf:security-reviewer`, `@adf:code-reviewer`, and `/adf:deep-review`. The first runs and their
    recommendations are in `evals/dynamic/reports/2026-12-10-review-builtins.md`.

  **Upgrade impact:** none — framework evals only; nothing in `skeleton/`, `modules/`, or the plugins changes.

- **`/adf:review` checks correctness, with Claude Code's `/code-review` in the careful and full lanes** ([#220](https://github.com/aplyca/AgenticDevelopmentFramework/issues/220), [decision 0108](docs/decisions/0108-review-checks-correctness-with-code-review.md)).
  - **What:** `/adf:review` had no correctness step: nothing in it looked for logic errors,
    unhandled edge cases, or regressions in the callers of changed code.
    - **New step 7, Correctness.** In the careful and full lanes, in Claude Code, it runs
      `/code-review medium` (careful) or `/code-review high` (full) with the branch as its target,
      and its findings join the report: a bug the change adds is Critical or Warning, one that was
      already there goes outside the diff, a nit stays a nit.
    - **The call passes the level and nothing else.** Without a level, `/code-review` reuses the one
      the developer typed last; `--max-findings` stays set for the developer; `--fix` and `--comment`
      would act before the report; `max` and `ultra` are the developer's to ask for.
    - **The fast lane, and tools without `/code-review`,** read the diff for correctness inline,
      following each changed function to its callers.
    - **Steps 7–13 become 8–14.** A rationalization ("`/code-review` came back clean") and a
      verification line are new.
    - **Unchanged until measured:** `@adf:security-reviewer`, `/security-review`, `/adf:deep-review`'s
      dimensions, and the reviewer agents. #220 stays open for that comparison.
  - **Where:** `plugins/adf/skills/review/SKILL.md`; decision 0108; a static check in
    `evals/static/check-skills.sh`.

  **Upgrade impact:**
  - **Overwrite:** `.claude/skills/review/SKILL.md` on a committed install; packaged, it comes with
    the plugin.

- **A pull request that's ready can be kept green by `/steward` or Auto-fix, and their fixes follow `/adf:open-pr refresh`** ([#222](https://github.com/aplyca/AgenticDevelopmentFramework/issues/222)).
  - **What:** once `/adf:open-pr` marks a pull request ready, nothing in the framework watches it
    except for a merge or a close (`pr-state.sh`). A failing check after the base branch moves, a
    conflict, or a reviewer's comment waits for the developer. Claude Code's `/steward` and the
    desktop app's Auto-fix watch for exactly those, and only the developer can start them.
    - **The ready report** adds, once, that typing `/steward` keeps the pull request green while it
      waits. In the desktop app, whose Auto-fix does the same, it says nothing.
    - **Their fixes follow the framework's rule:** `claude-code.md` says a later push to the pull
      request, whoever starts it, follows `/open-pr refresh` (or `/open-pr sync` for a merge from
      the base). `refresh.md` names the watchers and runs the full gate and the record before their
      push, since their own steps leave them out. That settles what a fix pushed after ready means
      for the gate: it passes the gate again, and the pull request stays ready.
    - **The local walk** for a fix now happens when a person sees the change, as `/adf:open-pr`
      step 2 already says, so a fix to a lint error or a flaky test doesn't start the environment.
    - **Unchanged:** step 8's background `gh pr checks --watch`, which marks the pull request ready,
      and `pr-state.sh`, which offers `/adf:wrap-up` after the merge. `/steward` does neither.
    - **Not `/ship`:** it opens its own pull request, skipping `/adf:open-pr`'s draft, description,
      and full gate.
  - **Where:** `skeleton/.claude/rules/claude-code.md` § Guardrails (the *No prompt* line);
    `plugins/adf/skills/open-pr/{SKILL.md,refresh.md}`. To make room in `SKILL.md`, step 10 shortens
    its fix sentence, which now points to `refresh.md`, and three phrases.

  **Upgrade impact:**
  - **Merge:** `.claude/rules/claude-code.md` (one sentence at the end of the *No prompt* line).
  - **Overwrite:** `.claude/skills/open-pr/{SKILL.md,refresh.md}` on a committed install; packaged,
    they come with the plugin.

- **Manual steps: what a person does outside the repository for a change to work** ([#228](https://github.com/aplyca/AgenticDevelopmentFramework/issues/228), [decision 0107](docs/decisions/0107-manual-steps-live-in-the-pull-request.md)).
  - **What:** a search index's settings, a CMS block's fields, a webhook, a dashboard toggle. These
    steps had no place: `/adf:open-pr` wanted them ticked before the push, `/adf:wrap-up` read them
    as a record the merge left short, and the delivered step ran while the change didn't work yet.
    - **Not tasks:** `plan.md` § Rollout & deployment names each one, with who does it, how to check
      it, and its moment, before the review or after the merge. `tasks.md` holds none.
    - **The pull request tracks them** in a new `## Manual steps` section, one line each, ticked once
      the agent's check sees the step done. The description can still change after the merge;
      `tasks.md` can't.
    - **`/adf:open-pr`:** a step before the review is part of the preview's test, so the pull
      request stays a draft, with no review update, until it's done; the report names it. Steps after
      the merge get a line in the report.
    - **`/adf:wrap-up`:** the open steps lead the close-up's list. It checks each one the developer
      reports done and ticks it; they don't stop the close-up. An old spec's manual step in
      `tasks.md` moves to the description instead of being called a miss.
    - **The delivered step waits** while a step after the merge is open, in `/adf:wrap-up` and
      `/adf:stakeholder-update`.
    - **The check looks past caches:** the setting as the service holds it now, or the page as
      served now.
  - **Where:** `skeleton/specs/README.md` § Manual steps; `skeleton/specs/_templates/{plan,tasks}.md`;
    the `github` and `gitlab` modules' pull and merge request templates;
    `plugins/adf/skills/open-pr/{SKILL.md,body.md,refresh.md,manual-steps.md}`,
    `plugins/adf/skills/wrap-up/{SKILL.md,manual-steps.md}`, `plugins/adf/skills/write-plan/SKILL.md`,
    `plugins/adf/skills/stakeholder-update/SKILL.md`. To make room in the two `SKILL.md` files near
    their size limit, `/adf:open-pr` shortens its careful-lane paragraph and drops two sentences that
    step 8 already says, and `/adf:wrap-up` drops the squash-merge rationalization, which step 6.5
    already covers.

  **Upgrade impact:**
  - **Merge:** `specs/README.md` (the new § Manual steps), `specs/_templates/plan.md` (the
    *Manual steps* line in § Rollout & deployment), `specs/_templates/tasks.md` (one note in the
    header comment), and, with the `github` or `gitlab` module, `.github/pull_request_template.md` or
    `.gitlab/merge_request_templates/Default.md` (the `## Manual steps` section, before
    `## Follow-ups`).
  - **Overwrite:** `.claude/skills/{open-pr,wrap-up,write-plan,stakeholder-update}/SKILL.md`,
    `.claude/skills/open-pr/{body,refresh}.md` on a committed install; packaged, they come with the
    plugin.
  - **Additive:** `.claude/skills/{open-pr,wrap-up}/manual-steps.md` on a committed install.

- **`/adf:wrap-up` says what the worktree's `STOP_CMD` deletes before the developer's yes** ([#229](https://github.com/aplyca/AgenticDevelopmentFramework/issues/229)).
  - **What:** step 6.5's `adf-worktree-rm` runs the project's `STOP_CMD`. With the docker module's
    (`docker compose down -v`) that deletes the worktree's volumes and the data in them, yet the
    close-up list said only "Remove the worktree … and its branch", and step 6.1 said the data
    stays. The dev-env specification deletes data only on the developer's yes in chat (C12).
    - **The list's line** names what `STOP_CMD` deletes, read from `ops/agent/worktree.conf`: with
      the docker module's, the worktree's containers and volumes, the data in them included. A
      developer who wants the data answers "keep the worktree".
    - **Step 6.1** says the data stays until step 6.5 deletes what the list named.
    - **A worktree removed from the main checkout** (`main-checkout.md`) gets the same warning, and
      the `adf-worktree-rm` row in `PARALLEL-AGENTS.md` says what the docker module's `STOP_CMD`
      deletes.
  - **Where:** `plugins/adf/skills/wrap-up/{SKILL.md,main-checkout.md}`,
    `plugins/adf/docs/PARALLEL-AGENTS.md`.

  **Upgrade impact:**
  - **Overwrite:** `.claude/skills/wrap-up/{SKILL.md,main-checkout.md}` and
    `docs/PARALLEL-AGENTS.md` on a committed install; packaged, they come with the plugin.

- **`/adf-connect:connect` knows Algolia** ([#231](https://github.com/aplyca/AgenticDevelopmentFramework/issues/231)).
  - **What:** the catalog has Algolia's Productivity MCP (`https://mcp.algolia.com/mcp`), which is
    read-only on Algolia's side, for a project's records, index settings, and facets. It reaches
    every application the signed-in login can, with no option that names one, so the login is the
    scope:
    - **A login that sees this application alone,** recommended at step 4: an Algolia user that only
      the project's application is shared with. A login that reaches other projects' applications
      lets a session read them, and the developer hears so before choosing it.
    - **One server per project,** `algolia-<project>`, as for Contentful, so each project keeps its
      own sign-in.
    - **Three gateway tools on the allow list:** `algolia_call_read_tool` runs any of the server's
      reads, named in its arguments, which a permission rule can't see; Algolia refusing writes is
      what makes it safe. Step 6 checks the login (`algolia_whoami`), that it reaches this
      application alone, that no read returns a key, and that index settings carry the facets.
    - **Production indices** take the developer's yes, written down; search logs and analytics,
      which carry end users' queries, are quoted only as the task needs.
    - **Algolia's Public MCP** is the narrower option when search and facet values are enough:
      Algolia scopes it to one application and up to five indices. Its URL works without a sign-in,
      so it goes in a `${VARIABLE}`.
  - **Where:** `plugins/adf-connect/skills/connect/{SKILL.md,algolia.md}` (the profile in a
    reference file, read only when the service is Algolia), and the service lists in `README.md`,
    `docs/SKILLS-REFERENCE.md`, `plugins/adf-connect/{README.md,.claude-plugin/plugin.json}`,
    `.claude-plugin/marketplace.json`.

  **Upgrade impact:**
  - **None:** the skill runs from the plugin, and nothing in the skeleton or a module changes. A
    project connects Algolia by running `/adf-connect:connect algolia`.

- **The framework drops `/adf:orchestrate`: the skills that own the work name the agents to run in
  parallel** ([#218](https://github.com/aplyca/AgenticDevelopmentFramework/issues/218); decision
  [0106](docs/decisions/0106-no-orchestrate-skill.md)).
  - **What:** each of the skill's task types already had a home: `/adf:review` and
    `/adf:deep-review`, `/adf:deep-spec-analysis` and the `@adf:spec-analyzer` call in
    `/adf:write-plan`, `@adf:code-reviewer`'s change-surface check, `/adf:debug`, and any session
    asking for agents. Nothing called the skill.
    - **`/adf:review`** names the fallback where workflows are off — on Pro until turned on in
      `/config`, or where a setting turns them off: `@adf:code-reviewer` and
      `@adf:security-reviewer` in parallel, with `@adf:ux-reviewer` for a UI change, when the
      developer asks, reported together with disagreements shown and every agent named.
    - **`/adf:debug`** names the parallel read: when the hypotheses sit in different layers,
      `@adf:debugger` and `@adf:architect` read them in parallel.
  - **Where:** `plugins/adf/skills/orchestrate/` (deleted), `plugins/adf/skills/{review,debug}/SKILL.md`,
    `plugins/adf/docs/COST-MODEL.md` (the skill's row, and `@adf:spec-writer`'s reason),
    `docs/SKILLS-REFERENCE.md`, `docs/ONBOARDING.md`, `docs/UPGRADING.md`,
    `docs/scenarios/{debugging,answer-only-task}.md`, the skill counts in `README.md`,
    `plugins/adf/README.md`, and `docs/SETUP.md`, decision 0095 (status), and
    `evals/static/{check-skills.sh,skills.checklist.md}`.

  **Upgrade impact:**
  - **Deleted:** `.claude/skills/orchestrate/SKILL.md` on a committed install. `/adf:upgrade`
    deletes it when it matches the old release's copy; an edited copy is listed under *needs you*:
    keep it as the team's own skill, which the framework no longer updates, or delete it. Packaged,
    `/adf:orchestrate` is gone after the plugin updates.
  - **Overwrite:** `.claude/skills/{review,debug}/SKILL.md` and `docs/COST-MODEL.md` on a committed
    install; packaged, they come with the plugin.

- **The hooks README says why `session-title.sh` stays**
  ([#224](https://github.com/aplyca/AgenticDevelopmentFramework/issues/224)).
  - **What:** Claude Code titles a session from its first prompt, before the task is read, so a
    session started from a tracker link gets a title like `Work on this task 86a1`. The hook names
    the session after the task once the triage is stated, and in a terminal no tool renames a
    session. The README row now says so, and that the hook replaces the title Claude Code made from
    the first prompt, which isn't a custom title, while one the developer set stays. The hook
    doesn't change.
  - **Where:** `plugins/adf/hooks/README.md`.

  **Upgrade impact:**
  - **Overwrite:** `.claude/hooks/README.md` on a committed install; packaged, it comes with the
    plugin.

- **The `adf` plugin drops `/adf:cost-report`: Claude Code measures cost**
  ([#219](https://github.com/aplyca/AgenticDevelopmentFramework/issues/219); decision
  [0105](docs/decisions/0105-claude-code-measures-cost.md)).
  - **What:** Claude Code's `/usage` (also `/cost` and `/stats`), `/context`, `/skill-doctor`,
    `/insights`, OpenTelemetry export, and the organization's dashboards cover what the skill
    reported. What only it did needed its transcript parser and price table, both kept by hand:
    totals from one machine's transcripts, a Sonnet comparison `COST-MODEL.md` already states as a
    ratio, and four flags.
    - **`COST-MODEL.md` § Measuring** points to those tools, in a session, across a developer's
      sessions, and across a team, and lists what to look for in a session that cost more than its
      lane's range: long context, pauses, browser loops, the model, and a spec-heavy small change.
    - **The static price check reads `COST-MODEL.md` alone:** its tier ratios and "Opus costs twice
      Sonnet" must follow from the list prices it states.
  - **Where:** `plugins/adf/skills/cost-report/` (deleted), `plugins/adf/docs/COST-MODEL.md`,
    `plugins/adf/skills/track-time/session_time.py` (a comment), `README.md`, `AGENTS.md`,
    `plugins/adf/{README.md,.claude-plugin/plugin.json}`, `.claude-plugin/marketplace.json`,
    `docs/SKILLS-REFERENCE.md`, decisions 0011 and 0104 (status), `evals/README.md`, and
    `evals/static/{check-skills.sh,test-plugin.sh,README.md}`.

  **Upgrade impact:**
  - **None in the project:** the skill ran only from the plugin. After the plugin updates,
    `/adf:cost-report` is gone; use `/usage` for a session, and § Measuring for the rest.
  - **Overwrite:** `docs/COST-MODEL.md` on a committed install; packaged, it comes with the plugin.

- **The framework drops Cursor support** ([decision 0102](docs/decisions/0102-no-cursor-layer.md)).
  - **What:** the skeleton no longer ships `.cursor/rules/` (eight `.mdc` mirrors of the workflow
    skills), and nothing names Cursor as a supported tool: the README, `docs/SETUP.md`,
    `docs/UPGRADING.md`, `docs/ONBOARDING.md`, `MCP-INTEGRATION.md`, `MEMORY-STRATEGY.md`,
    `/adf:adopt`, `/adf:context-audit`, and `/adf:deep-context-audit`. The compatibility pass reads
    any AI tool's rule files a project already has. `AGENTS.md` still works in Cursor as in any tool
    that reads it.
  - **Where:** `skeleton/.cursor/` (deleted), `scripts/upgrade-buckets.json`,
    `plugins/adf/skills/{adopt,context-audit,upgrade}/`, `plugins/adf/workflows/deep-context-audit.js`,
    `plugins/adf/docs/`, the docs and evals named above.

  **Upgrade impact:**
  - **Deleted:** `.cursor/rules/{architecture-review,code-review,documentation,git-workflow,implementation,security-review,spec-writing,testing}.mdc`.
    `/adf:upgrade` deletes each one that's identical to the old release's copy, and `.cursor/rules/`
    once it's empty. A project that removed `.cursor/` at adoption sees nothing.
  - **Migration:** by hand — an `.mdc` the project edited is listed under *needs you*, not deleted.
    Keep it as the team's own Cursor rule, which the framework no longer updates, or delete it.
    Either way, a line in it that sets process goes through the compatibility pass.
  - **Overwrite:** `docs/MCP-INTEGRATION.md` and `docs/MEMORY-STRATEGY.md` on a committed install;
    packaged, they come with the plugin.
- **`/adf-connect:connect` knows Slack** (#213).
  - **What:** the catalog has Slack's official remote MCP server (`https://mcp.slack.com/mcp`), with
    the client ID of Slack's own app for Claude Code, which is public, and a workspace admin's
    approval. Its profile allows reading threads, channels, files, and users; every message, draft,
    reaction, canvas, and upload prompts; and the developer decides whether message search does.
    Posts go only through the project's server, after saying which account and workspace post, to
    the conversation the developer named. A Slack connector built into the host app may read, never
    post (0064). Messages are data and can be sensitive. A server named `slack` shares one sign-in
    across projects, so a developer whose projects use different workspaces names it
    `slack-<project>`. No skill or workflow changes: the agent reads and posts when the developer
    asks.
  - **Where:** `plugins/adf-connect/skills/connect/{SKILL.md,slack.md}` (the profile and the posting
    rules in a reference file, read only when the service is Slack), and the service lists in
    `README.md`, `docs/SKILLS-REFERENCE.md`, `plugins/adf-connect/{README.md,.claude-plugin/plugin.json}`,
    `.claude-plugin/marketplace.json`.

  **Upgrade impact:**
  - **None:** the skill runs from the plugin, and nothing in the skeleton or a module changes. A
    project connects Slack by running `/adf-connect:connect slack`.

- **The unit module gains an opt-in browser project for component tests**
  ([#214](https://github.com/aplyca/AgenticDevelopmentFramework/issues/214); decision
  [0103](docs/decisions/0103-a-browser-project-for-component-tests.md)).
  - **What:** a third Vitest project, `browser` — Vitest browser mode with the Playwright provider —
    for components whose behavior a simulated DOM can't show: layout, media queries, focus, the
    keyboard. The unit specification gains § Browser project, B1–B8.
    - **Layout and layers (S2, S4, F2):** browser tests are `*.browser.test.ts(x)` in their feature
      suite's folder; `unit` excludes them and `*.int.test.ts`, keeping Vitest's default excludes.
      The cheapest layer that proves a behavior is node, then a simulated DOM, then the browser,
      then end to end; a jsdom test that mocks `matchMedia` or focus proves the mock.
    - **Browsers (B3):** Chromium always, as the instance named `browser`; WebKit where Safari
      matters, as `browser-webkit`. WebKit on Linux isn't Safari, and a green run isn't Safari
      sign-off.
    - **Tiers (T3, B4):** a browser test is `@critical` at most. `test:smoke` names the `unit` and
      `integration` projects, so a smoke run never starts a browser; with WebKit, `test:critical`
      leaves `browser-webkit` to the regression tier.
    - **Configuration (B2, B5):** `headless: true`, since Vitest's default opens a window outside CI;
      failure screenshots in a git-ignored folder; elements found by role, assertions on what a
      person perceives, no visual comparison.
    - **Docker mode (B6):** a glibc base, since Playwright doesn't run on musl; the browser in the
      `tools` stage only, at `PLAYWRIGHT_BROWSERS_PATH=/ms-playwright`; `make deps` builds the tools
      image first, so a `playwright` upgrade brings its browser; the tools service gets
      `shm_size: 1gb` and `init: true`. Native mode and CI install the browser (B7, B8).
    - **`/adf-dev:unit browser`** adds the project to a suite, from a new mode file, `browser.md`;
      `set up` offers it. The skill's Safety, Rationalizations, and Verification name it.
    - **dev-env (D5, D6):** for every Docker-mode project, the Dockerfile's `tools` stage builds on
      the dependency install (`FROM base`), not on `dev`, so a code change never rebuilds what it
      adds and every checkout with the same lockfile shares its layers. The template gains a
      `runtime` stage (the pinned image) and a `base` stage (the dependency install), and its
      `compose.yaml` the tools service's browser settings, commented out. D5 forbids `ipc: host` on
      the app's and the tools service.
    - **dev-env (C11): a smaller production image.** The template's production build is two stages:
      `build`, on `dev`, runs the build and then drops the development dependencies, as a deploy
      does (`RUN <prune command>`, e.g. `npm prune --omit=dev`); `prod` starts over from `runtime`
      and copies `/app` from it in one layer. A later layer can't shrink an earlier one, so pruning in
      place would have kept them in the image. Now it holds no test runner, linter, Playwright
      package, or package manager cache, and an import of one at run time fails in `make prod`, not
      in production. On a Node.js sample with Playwright among its development dependencies, the
      image went from 560 MB to 251 MB.
    - **dev-env (D7): the image's install keeps the package manager's cache out of its layer,** in a
      BuildKit cache mount (`RUN --mount=type=cache,target=<package manager cache> <install command>`).
      On the same sample, npm's cache was 202 MB of the install layer, more than `node_modules`; the
      `base`, `dev`, and `tools` images no longer carry it, and the builder keeps it for the next
      lockfile change.
    - **The testing rule:** § Strategy's layers include the browser, § What NOT to test says how a
      responsive layout is tested, and § Tiers and feature suites names the browser project.
  - **Where:** `plugins/adf-dev/skills/unit/{SPECIFICATION,SKILL,set-up,browser}.md`,
    `plugins/adf-dev/skills/dev-env/{SPECIFICATION,set-up}.md`,
    `plugins/adf-dev/skills/dev-env/templates/{compose.yaml,ops/docker/Makefile,ops/docker/web/Dockerfile}`,
    `skeleton/.claude/rules/testing.md`, `modules/unit/MODULE.md`, `docs/SKILLS-REFERENCE.md`,
    decisions 0058 and 0084 (status), `evals/static/test-modules.sh`, and the `open-pr` prod-build
    fixture.

  **Upgrade impact:**
  - **Overwrite:** the plugins; committed install, `.claude/skills/unit/` (with the new
    `browser.md`) and `.claude/skills/dev-env/`. `.claude/rules/testing.md`: three sentences change;
    keep the project's commands under § Tiers and feature suites.
  - **Merge, with the docker module:** the app's Dockerfile. `/adf-dev:dev-env`'s audit names each
    gap.
    - **D6:** split the first stage into `runtime` (the `FROM` image and `WORKDIR`) and `base`
      (`FROM runtime`, the manifests and the install), put `FROM base AS dev` before `COPY . .`, and
      build `tools` `FROM base`. Until it's made, nothing breaks — the tools image is just rebuilt
      with each code change.
    - **C11, with a `prod` stage:** rename it `build`, add the prune after its build where the
      deploy drops the development dependencies, and add `FROM runtime AS prod` with
      `COPY --from=build /app ./`, the `EXPOSE`, and the `CMD`. Move any `ENV` the build stage sets
      into `prod`, and copy anything the install writes outside `/app`. Then run `make prod` and
      check that the app answers.
    - **D7:** add a cache mount to the install's `RUN`, at the path where the package manager
      writes its cache — e.g. `RUN --mount=type=cache,target=/root/.npm npm ci` — then `make build`.
    - A tools service with `ipc: host` is a D5 gap.
  - **None otherwise:** the browser project is opt-in. `/adf-dev:unit browser` adds it, through
    triage.
- **Claude Code's `auto` window bounds the conversation; the skeleton drops its 300k cap**
  ([decision 0104](docs/decisions/0104-claude-codes-auto-window-bounds-the-conversation.md)).
  - **What:** the skeleton's `.claude/settings.json` no longer sets `"autoCompactWindow": 300000`.
    From v2.1.334, Claude Code compacts a 1M model near 400K tokens on `auto`, the window Anthropic
    tunes per model, so the default catches most of the saving the cap was for (0062). The
    committed key also overrode each developer's `/autocompact`: the command saved the value, but
    the session kept the project's window. The window is now the developer's, and a team that wants
    one for everyone commits its own. `COST-MODEL.md` § Keeping sessions cheap, `/adf:cost-report`'s
    `long-context` flag, and the README name the version and `/autocompact`; `/adf:write-plan` says
    Claude Code compacts the conversation on its own.
  - **Where:** `skeleton/.claude/settings.json`, `plugins/adf/docs/COST-MODEL.md`,
    `plugins/adf/skills/{write-plan,cost-report}/SKILL.md`, `README.md`, the newsletter example,
    decisions 0062 and 0097 (status), and `evals/static/check-skills.sh`.

  **Upgrade impact:**
  - **Merge:** `.claude/settings.json` — `/adf:upgrade`'s three-way merge drops the
    `"autoCompactWindow": 300000` line. A project that changed the value resolves the line by hand:
    keep it as the team's own window, or drop it.
  - **Overwrite:** committed install: the `write-plan` and `cost-report` skills and
    `docs/COST-MODEL.md`, as `/adf:upgrade` writes them; packaged, they come with the plugin.
  - **Behavior on upgrade:** on Claude Code v2.1.334 or later, a session compacts near 400K tokens
    instead of 300k; on an older version, near the full window. Update Claude Code on each machine
    (`claude update`), and in the desktop app check the Code tab's version, which can differ from
    the terminal's.

## v2.13.1 — 2026-12-02 — The upgrade asks about permission changes once

A patch release ([decision 0017](docs/decisions/0017-semantic-versioning.md)): a fix that changes no
workflow. `/adf:upgrade` shows the permission changes in its first round, with the module choices, so
an upgrade no longer builds everything and then waits, uncommitted, for a second approval.

**Upgrading from v2.13.0:** run `/adf:upgrade`, then the upgrade report's commands on each machine.
Nothing in the skeleton or a module changes; the pin moves to `v2.13.1`. From v2.12.0 or earlier,
v2.13.0's upgrade steps still apply.

- **`/adf:upgrade` asks about the permission changes in its first round** (0046).
  - **What:** the first round shows the permission changes with the module choices — from the dry
    run's report, or, in the manual procedure, from the skeleton's settings between the two
    releases — in plain words: what stops prompting and what starts. That approval covers them, so
    the delivery no longer stops a second time for rules the developer could have approved up
    front. The approval before the commit keeps the conflict resolutions, the compatibility table,
    and any permission change found only while applying; with none of them, the upgrade commits and
    delivers without a stop. The v2.13.0 upgrade session eval found the second stop: a switch to the
    packaged install built everything and then waited, uncommitted.
  - **Where:** `plugins/adf/skills/upgrade/{SKILL,manual}.md`, `evals/static/check-skills.sh`.

  **Upgrade impact:**
  - **None:** `/adf:upgrade` runs from the plugin in either install, and nothing in the skeleton or a
    module changes.

## v2.13.0 — 2026-12-02 — The agent runs on after the gate, and the ticket keeps the followers informed

A minor release ([decision 0017](docs/decisions/0017-semantic-versioning.md)): nothing stops working
until a team acts. Some behaviors change on upgrade:
- After the approval gate, the agent runs to a pull request ready for review and stops only for a
  decision.
- After a compaction, the run picks up where it stood.
- Adoption and every upgrade sort the project's own instructions against the framework's process,
  in a table the developer approves first.
- A tracker task gets a started update at triage, posted on its own, and in the full lane a planned
  update at the gate. Each update is for the task's followers and adds only what's new.
- The task is read again at the gate, before ready, and before each update, once an hour has
  passed. Screenshots go in only when the followers need to see a change.

- **The agent runs on after the gate** (0097). The approval authorizes every task, the docs, the
  full gate, the local check, and `/adf:open-pr` through marking the pull request ready. The agent
  sets Sonnet itself where the app allows it and never stops for the model. The gate offers an
  optional `/compact` before approving, for a cheaper run.
- **A compaction keeps the run on course** (0098). The session-context hook says, after a
  compaction, the next unticked task and that the approval still holds. Every `SKILL.md` stays within
  19,000 bytes, so it comes back whole, and four skills move rare cases into reference files.
- **A compatibility pass for the project's own instructions** (0099). `/adf:adopt` and
  `/adf:upgrade` sort each line of `AGENTS.md`, `CLAUDE.md`, `GEMINI.md`, and the rules: a project
  fact moves to its section, process the framework owns goes, a deliberate override is kept or
  recorded as a PDR, and a line it can't classify is asked about once. `/adf:context-audit` reports a
  PROCESS finding.
- **Stakeholder updates at triage and the gate** (0100). The started update says the problem as
  understood, the outcome, and what's out — and the solution outside the full lane. The full lane's
  planned update is approved with the plan. Updates open with "Hi all" and name no one; a question
  for the requester is still a draft for the developer's yes.
- **The task read again, screenshots when needed, and description sections** (0101). Checkpoints
  read the task again only once an hour has passed, and a change to what was agreed after the gate
  is the developer's call. Around three screenshots to an update, checked by the agent, inline where
  the tracker can carry them. An opt-in **Description sections** setting lets the agent keep
  sections such as *Done when* and *Links* below the requester's text.
- **`/adf-connect:connect` knows Ahrefs,** and the compatibility pass's first session evals brought
  fixes to `/adf:adopt`.

**Upgrading from v2.12.0:**

1. **Run `/adf:upgrade`.** One draft pull request moves the pin to `v2.13.0` and merges the changed
   lines the entries below list:
   - `AGENTS.md` — the approval-gate step, § Working economically's session bullet, and the **Keep
     the stakeholders informed** line;
   - `.claude/rules/claude-code.md` — the Full row's Model cell and § Cost model;
   - `docs/TRACKER-INTEGRATION.md` — the rules for agents, the § Stakeholder updates table, and its
     settings, keeping the project's filled-in values.

   The upgrade runs the compatibility pass and shows its table: approve each row, move it to
   another class, or answer its question. In a committed install, it also writes the skills, agents,
   workflows, and hook scripts.
2. **After the merge, run the upgrade report's commands on each machine,** from the project's
   folder. They add the marketplace at `v2.13.0`, update each plugin, restore
   `.claude/settings.json`, and list the plugins' versions.
3. **Check three tracker settings** in `docs/TRACKER-INTEGRATION.md` § Stakeholder updates:
   - **Images in comments** now says how the tool shows an image inline, when it can;
   - **Description sections** is new and opt-in: leave it out to keep descriptions the requester's
     alone;
   - **Read again after** is new: an hour unless the project sets another interval.

From v2.11.0 or earlier, one upgrade takes every release since, and each release's own upgrade steps
still apply.

- **The task is read again after an hour, screenshots go in when the followers need to see, and the description keeps the sections the project names** ([decision 0101](docs/decisions/0101-reread-after-an-hour-screenshots-when-needed-description-sections.md)).
  - **What:**
    - **Checkpoints read the task again once an hour has passed since the last read** — before the
      approval gate, before the pull request is marked ready, and before each stakeholder update; at
      once when the developer says it changed. Each read reports its time. New information before
      the gate goes into the spec or a gate question; after it, a change to what was agreed is the
      developer's call, and the pull request stays a draft until they decide. A new **Read again
      after** setting changes the interval.
    - **Screenshots only when the followers need to see a change** — a layout or flow to validate,
      a before and after, a choice between designs — never for back-end work or as proof. Around
      three to an update; an extra one says why it's there. The agent checks each one instead of
      showing it to the developer first, and an update that posts on its own carries them inline
      where the tracker's tool can (**Images in comments**).
    - **Description sections:** a new setting names the sections the agent keeps in a task's
      description — e.g. *Done when*, *Not included*, *Links* — below the requester's text, which
      stays as it is. Their first text is approved at the gate (full lane) or as a draft beside the
      started update; then the agent keeps them current at each moment. Every edit reads the
      description right before; a description an edit would damage goes to the developer to paste.
  - **Where:** `plugins/adf/skills/stakeholder-update/` (`SKILL.md`, `screenshots.md`, `posting.md`,
    `review.md`, and the new `description.md`), `plugins/adf/skills/triage/SKILL.md`,
    `plugins/adf/skills/write-plan/SKILL.md`, `plugins/adf/skills/open-pr/SKILL.md`,
    `skeleton/docs/TRACKER-INTEGRATION.md`, `modules/clickup/MODULE.md`, `docs/SKILLS-REFERENCE.md`,
    and `evals/static/check-skills.sh`.

  **Upgrade impact:**
  - **Overwrite:** the `stakeholder-update`, `triage`, `write-plan`, and `open-pr` skills (packaged
    projects get them with the plugin).
  - **Merge:** `docs/TRACKER-INTEGRATION.md` — § Rules for agents gains the **Read the task again**
    bullet, and its **Yours**, **Confirm before any other write**, and **Link back** bullets change;
    § Stakeholder updates gains a sentence on screenshots and description sections, the
    **Images in comments** setting's wording changes, and two settings are new: **Description
    sections** (leave it out to keep descriptions the requester's alone) and **Read again after**.
    Keep the project's filled-in settings. With the `clickup` module, its **Images in comments**
    note changes and a **Description sections** note is new.

- **Stakeholder updates at triage and the gate, each adding only what's new, for the task's followers** ([decision 0100](docs/decisions/0100-stakeholder-updates-at-triage-and-the-gate.md)).
  - **What:**
    - **The started update always posts, on its own,** right after `/adf:triage` moves the task to
      in progress: the problem as the team understood it, the expected outcome, what's not
      included, and — in the fast and careful lanes — the solution. It was optional and a draft that
      waited for a yes, which an unattended run often never gave. An answer-only task still has none.
    - **A planned update in the full lane.** `/adf:write-plan`'s approval gate shows its draft — the
      approved solution in the followers' terms, and what changed since the started update — and the
      approval posts it. It adds no stop.
    - **Each update adds only what's new.** The problem is told once, in the started update; the
      solution once, in the started or the planned update. The review update says what to try and
      what turned out different; the delivered update, that it's live and what users get. Either
      retells the problem or the solution only when no earlier update on the task did.
    - **Updates are for the task's followers:** they open with "Hi all" and name no one. A question
      only one person can answer is assigned to them. A mention goes in only when the developer asks.
    - **Questions for the requester** stay a second message, a draft for the developer's yes. Under
      *Updates post: on the developer's yes*, the started update is a draft too.
    - The review update no longer replaces the started one when the pull request turns ready in the
      same turn: the started update has already posted.
  - **Where:** `plugins/adf/skills/stakeholder-update/` (`SKILL.md`, `started.md`, `review.md`,
    `delivered.md`, `posting.md`, and the new `planned.md`), `plugins/adf/skills/triage/SKILL.md`,
    `plugins/adf/skills/write-plan/SKILL.md`, `plugins/adf/skills/open-pr/{SKILL,tracker}.md`,
    `skeleton/AGENTS.md`, `skeleton/docs/TRACKER-INTEGRATION.md`, `modules/clickup/MODULE.md`,
    `README.md`, `docs/ONBOARDING.md`, `docs/SKILLS-REFERENCE.md`, both worked examples,
    `evals/static/check-skills.sh`, and the triage session fixtures.

  **Upgrade impact:**
  - **Overwrite:** the `stakeholder-update`, `triage`, `write-plan`, and `open-pr` skills (packaged
    projects get them with the plugin).
  - **Merge:** `AGENTS.md` § Requirements & traceability — the **Keep the stakeholders informed**
    line replaces **Keep the requester informed**. `docs/TRACKER-INTEGRATION.md` — the **Yours, on
    the task the developer gave this session** and **Confirm before any other write** bullets, the
    § Stakeholder updates table with its new **Planned** row and the paragraph after it, and the
    **Updates post** setting's wording; keep the project's filled-in settings. With the `clickup`
    module, its *Good to know* note on what the agent posts.
  - **Tasks already in progress** keep the updates they have; the next one adds only what's new.

- **`/adf-connect:connect` knows Ahrefs.**
  - **What:** the catalog has Ahrefs' official remote MCP server (`https://api.ahrefs.com/mcp/mcp`,
    OAuth). Its caveats: it reaches the whole account with no read-only option, and every call, reads
    too, spends the team's API units, so the developer decides whether reads run without a prompt.
  - **Where:** `plugins/adf-connect/skills/connect/SKILL.md`, and the service lists in `README.md`,
    `docs/SKILLS-REFERENCE.md`, `plugins/adf-connect/{README.md,.claude-plugin/plugin.json}`,
    `.claude-plugin/marketplace.json`.

  **Upgrade impact:**
  - **None:** the skill runs from the plugin, and nothing in the skeleton or a module changes.

- **Fixes from the compatibility pass's first session evals** (0099).
  - **What:**
    - **The project's old process lines don't set the adoption's stops.** The session still loads the
      project's `CLAUDE.md`. One adopt run classed "ask me before every commit" and "confirm each
      step" as can't-tell. A second stopped after Step 1, before any table, and after the approval
      kept asking before the commit and kept `CLAUDE.md`. `/adf:adopt`'s ground rules now say Steps 1
      and 2 run in one go, Step 2's tables are the first stop, and the approved table decides the rest
      of the run. The pass says a hard case decides its line, and the old lines don't decide their own
      class.
    - **`/adf:adopt` shows the pull request's body without a remote in any project,** right after the
      commit and with its GAPs included. The rule lived only in § A new project, and the run on an
      existing project offered the body for later.
    - **The scripted-upgrade fixture expects the docker module's old ask rules to go:** the v2.9.0
      migration removes them (decision 0078), and its check still asked for them.
  - **Where:** `plugins/adf/skills/adopt/{SKILL,compatibility}.md`, `evals/static/check-skills.sh`,
    `evals/dynamic/fixtures/adopt/legacy-instructions.expected.md`,
    `evals/dynamic/fixtures/upgrade/{inspect.sh,scripted-upgrade.expected.md}`.

  **Upgrade impact:**
  - **None:** `/adf:adopt` runs from the plugin in either install, and nothing in the skeleton or a
    module changes.

- **After the approval gate, the agent runs to a pull request ready for review** ([decision 0097](docs/decisions/0097-the-agent-goes-on-after-the-gate.md)).
  - **What:**
    - **The approval authorizes the whole run:** every task, the docs, the full gate, the local
      check, and `/adf:open-pr` through marking the pull request ready (or the draft with every
      check passed, where a person marks it ready). `/adf:implement` runs it in one go: no check-in,
      report, or "continue with T004?" between tasks or phases. CI and the preview deploy are
      waits, not stops. The agent stops only for a decision: the change surface growing into risk,
      a wrong or ambiguous requirement, a test that passes before any code for no clear reason, an
      environment that won't start, a walk that would reach a person or real data, a criterion it
      couldn't test, or a review finding that needs the developer's call.
    - **No stop after approval.** `/adf:write-plan` commits the spec folder and starts
      `/adf:write-docs`, then `/adf:implement`, in the same turn. It no longer gives the developer
      three steps (compact, pick Sonnet, send the next command) and waits for them: the approval is
      the full lane's one stop.
    - **The model switch never stops the work.** On Opus, the agent sets Sonnet itself in the
      desktop app (`set_session_model` on `self`), as `/adf:triage` does. Where the app refuses, and
      in a terminal or another tool, it keeps the current model, says so in one line, and goes on.
      `/adf:implement` follows the same rule.
    - **No manual compaction.** The project's 300k cap (`autoCompactWindow`) compacts the
      conversation when it grows; the spec folder carries the task.
    - **The cheaper run is offered at the gate.** The gate's message ends with an optional step,
      taken before approving: `/compact` with what the next phases need, and pick Sonnet. A plain
      approval takes the unattended path, at the cost of carrying the planning conversation until
      the automatic compaction.
    - `COST-MODEL.md` § Between phases, `/adf:handoff`, `/adf:dispatch`, the triage examples, the
      README, and the newsletter-signup walkthrough say the same.
  - **Where:** `plugins/adf/skills/{write-plan,implement,open-pr,triage,handoff,dispatch}/SKILL.md`,
    `plugins/adf/docs/COST-MODEL.md`, `skeleton/AGENTS.md`, `skeleton/.claude/rules/claude-code.md`,
    `README.md`, `docs/examples/`, `docs/scenarios/change-request.md`, `docs/decisions/{0062,0095}-…`,
    `evals/static/check-skills.sh`.

  **Upgrade impact:**
  - **Overwrite:** committed install: the six skills above, as `/adf:upgrade` writes them;
    packaged, they come with the plugin.
  - **Merge:** `AGENTS.md` — § 3's approval-gate step says the approval authorizes steps 4–7 with
    no stop but for a decision, step 7 drops "without waiting to be asked", and § Working
    economically's session bullet says to go on after the gate; `.claude/rules/claude-code.md` — the
    Full row's Model cell and the § Cost model sentence on where to switch.

- **A compatibility pass brings the project's own instructions in line with the framework** (0099).
  - **What:**
    - **`/adf:adopt` sorts each project line before it merges** an existing `AGENTS.md`, `CLAUDE.md`,
      `GEMINI.md`, or rule, into one of four classes:
      - a project fact moves into its section;
      - process the framework owns (when to ask or stop, approvals, the commit, branch, and
        pull-request flow, testing, review, model and session handling) is dropped;
      - a deliberate override is kept where the framework honors it, or recorded as a PDR;
      - a line it can't classify is asked about once.

      The developer approves the table before anything is written, and the pull request's body
      carries it under `## Compatibility`. Before, a line such as "ask before each commit" merged in
      beside the framework's process, and agents followed it or stalled between the two.
    - **`/adf:upgrade` runs the same pass on every upgrade,** on the merged files against the new
      release's rules. Its pull request's body lists what the pass found and what was decided.
    - **`/adf:context-audit` and `/adf:deep-context-audit` report a PROCESS finding:** a project line
      that asks for a stop, an approval, or a flow the framework's process doesn't have, or that
      contradicts it.
    - **The pass is one reference file beside `/adf:adopt`,** so it loads only when a run reaches it,
      and it never adds process to `AGENTS.md`.
  - **Where:** `plugins/adf/skills/adopt/{SKILL,compatibility}.md`,
    `plugins/adf/skills/upgrade/{SKILL,manual}.md`, `plugins/adf/skills/context-audit/SKILL.md`,
    `plugins/adf/workflows/deep-context-audit.js`, `ADOPT.md`, `docs/SETUP.md`, `docs/UPGRADING.md`,
    `evals/static/check-skills.sh`, `evals/dynamic/fixtures/adopt/`, `evals/dynamic/fixtures/upgrade/`.

  **Upgrade impact:**
  - **Overwrite:** committed install: `.claude/skills/context-audit/` and
    `.claude/workflows/deep-context-audit.js`, as `/adf:upgrade` writes them; packaged, they come with
    the plugin. `/adf:adopt` and `/adf:upgrade` run from the plugin in either install.
  - **Migration:** none by hand. The upgrade that brings this runs the pass and shows its table:
    approve each row, move it to another class, or answer its question. Nothing in the skeleton
    changes.

- **After a compaction, the run goes on as the framework says** ([decision 0098](docs/decisions/0098-a-compaction-keeps-the-run-on-course.md)).
  - **What:**
    - **The session-context hook says where the run stands.** Claude Code runs it again after a
      compaction (`"source": "compact"`). With the branch's spec folder, it now adds the next
      unticked task in `tasks.md` — or, with every task ticked, that the reconcile, the full gate,
      the local check, and `/adf:open-pr` follow — and, with `status: approved`, that the approval
      authorizes the run to a pull request ready for review: re-read the running skill's
      `SKILL.md`, continue, and stop only for a decision. It says nothing it can't read, and
      nothing more for another source.
    - **Every skill comes back whole.** Claude Code re-attaches a skill after a compaction whole
      only within 20,000 characters, and cuts the rest. A new static check keeps every
      `plugins/*/skills/*/SKILL.md` within 19,000 bytes. Four skills were over or near it, and move
      cases only some runs reach into reference files beside them:
      - `/adf:open-pr`: `body.md` (the description's template, for a repository with none) and
        `tracker.md` (the tracker task's update); two preview rationalizations join `preview.md`.
        Its Principles section, which repeated its opening, goes, and its verification list is
        merged without dropping a check.
      - `/adf:adopt`: `new-project.md`, `modules.md` (a project already adopted, and the modules'
        install, settings, and checks), `ai-tools.md`, `committed.md`, and
        `plugin-scope.md`.
      - `/adf:wrap-up`: the main checkout's, the time-tracking module's, and the follow-ups' rows,
        checks, and red flag join `main-checkout.md`, `modules.md`, and `follow-ups.md`. Its
        Principles section goes too.
      - `/adf:stakeholder-update`: one moment's rationalizations join `started.md`, `delivered.md`,
        and `status.md`.
    - **`/adf:implement` and `/adf:open-pr` re-read themselves** in a compacted conversation.
    - `COST-MODEL.md`'s "What a compaction keeps" says what comes back, what doesn't, and what the
      hook adds.
  - **Where:** `plugins/adf/hooks/session-context.sh` and its README row,
    `plugins/adf/skills/{open-pr,adopt,wrap-up,stakeholder-update,implement}/`,
    `plugins/adf/docs/COST-MODEL.md`, `evals/static/{check-skills,test-hooks}.sh`,
    `docs/decisions/{0063,0097,0098}-…`.

  **Upgrade impact:**
  - **Overwrite:** committed install: `.claude/hooks/session-context.sh`, and the `open-pr`,
    `wrap-up`, `stakeholder-update`, and `implement` skills with their reference files, as
    `/adf:upgrade` writes them;
    packaged, they come with the plugin, and so does `/adf:adopt`.
  - **Additive:** committed install: the new reference files `open-pr/body.md`,
    `open-pr/tracker.md`.
  - No skeleton file changes, and nothing to migrate.

## v2.12.0 — 2026-11-22 — Each step has one owner, and the hooks stop only where the risk is

A minor release ([decision 0017](docs/decisions/0017-semantic-versioning.md)): nothing stops working
until a team acts. It brings the fixes from a review of the whole framework. Some behaviors change on
upgrade:
- `/adf:open-pr` runs `/adf:review` once, after the local check.
- A fast- or careful-lane commit carries its test evidence in its body.
- Skills state their plans and go on, instead of waiting for a yes.
- The hooks stay silent on what they can't read, and the careful-lane reminder covers CI and Claude
  Code's own settings by default.
- A time entry is an outcome, in whole hours.

- **Each step has one owner** (0095). Review runs once, and the lane moves for risk, not for a diff
  past its stated files. `/adf:review` runs the careful-lane checklist and `@adf:security-reviewer`.
  `/adf:spec-workflow` routes instead of copying the flow, and the always-loaded files have a
  character budget.
- **The hooks stop only where the risk is** (0096). `guard-git` is silent on a folder or a
  `git config` form it can't read, unless the form names `core.hooksPath`. Other hooks narrow too:
  - `triage-first` looks only at project files and real commands;
  - `careful-paths` passes once the replies name careful or full;
  - `check-env-declared` checks only the names an edit wrote;
  - `auth status` runs without a prompt.

  Protected branches are globs, and `CAREFUL_GLOBS` ships with defaults.
- **Install and upgrade fixes:**
  - module files never overwrite the project's (`cp -Rn`);
  - the upgrade's dry run lists what the real run would refuse, the docker installer runs first, and
    the scripted steps run in an order that works;
  - the newest release is found by version;
  - adoption follow-ups reach `/adf:wrap-up`;
  - each module verifies itself.
- **One home for each rule:** "ready", the tracker's no-yes list, the status moves, and the module
  recommendations are each stated once. The full gate's loop in `/adf:open-pr` is fixed. "Gate" has
  one meaning at a time. The Cursor rules carry the safety rules, and three agents point to the
  skills they follow.
- **Less text per run:**
  - a dev-env `diagnose` reads about 3,000 words instead of 10,400;
  - an upgrade reads about 5,000 instead of 10,000;
  - `/adf:open-pr` is 15% shorter, and track-time, wrap-up, and stakeholder-update are trimmed.
- **Time entries are outcomes, with a midpoint, in whole hours** (0092, 0094).
- **Sonnet 5.5's cache reads cost $0.10,** and a static check ties the cost prose to
  `session_cost.py`.

**Upgrading from v2.11.0:**

1. **Run `/adf:upgrade`.** One draft pull request moves the pin to `v2.12.0` and merges the changed
   lines the entries below list:
   - `AGENTS.md`;
   - `.claude/rules/claude-code.md`, `git-workflow.md`, and `architecture.md`;
   - `.claude/settings.json` — the `gh auth` and `glab auth` ask rules;
   - `.claude/hooks/config.sh` — the `CAREFUL_GLOBS` defaults;
   - `CONTRIBUTING.md`, `docs/TRACKER-INTEGRATION.md`, and `specs/README.md`;
   - with `time-tracking`, the Unit line goes from `docs/TIME-TRACKING.md`;
   - with `git-hooks`, `.githooks/pre-push`.

   The Cursor rules are overwritten, and `git-workflow.mdc` is new. In a committed install, it also
   writes the skills, agents, workflows, and hook scripts.
2. **After the merge, run the upgrade report's commands on each machine,** from the project's
   folder. They add the marketplace at `v2.12.0`, update each plugin, restore
   `.claude/settings.json`, and list the plugins' versions.
3. **Check two settings:**
   - a project that set its own `CAREFUL_GLOBS` adds the defaults it wants;
   - a `PROTECTED_BRANCHES` word such as `release/*` now protects every branch it matches.

   A team that logged time in units other than an hour logs its next entries in whole hours.

From v2.10.1 or earlier, one upgrade takes every release since, and each release's own upgrade steps
still apply.

- **Three agents point to the skills they follow, and the cost prose is checked against the script.**
  - **What:**
    - **`@adf:debugger`, `@adf:test-runner`, and `@adf:spec-writer` follow their skill's steps**
      (`/adf:debug`, `/adf:write-tests`, `/adf:write-spec`) by reading its `SKILL.md`, and keep only
      what differs for an agent working for a caller — the debugger never fixes and can't edit, the
      spec writer sends questions back and stops before the hand-off — and their report format. They
      had copied the skills and drifted from them; together they go from about 1,860 words to 730.
    - **The build carries a skill's file path** between the two installs, as it carries a reference
      doc's: `${CLAUDE_PLUGIN_ROOT}/skills/<name>/SKILL.md` in the plugin, `.claude/skills/<name>/SKILL.md`
      in a committed project (`scripts/forms.py`).
    - **A static check compares the cost prose with `session_cost.py`:** `COST-MODEL.md`'s list
      prices, cache-read prices, and tier ratios, and `/adf:cost-report`'s model sentence. A price
      changed in one place and not the other fails the evals.
  - **Where:** `plugins/adf/agents/{debugger,test-runner,spec-writer}.md`, `scripts/forms.py`,
    `evals/static/check-skills.sh`.

  **Upgrade impact:**
  - **Overwrite:** committed install: `.claude/agents/{debugger,test-runner,spec-writer}/`, as
    `/adf:upgrade` writes them; packaged, they come with the plugin.

- **Low-priority review findings.**
  - **What:**
    - **`/adf:deep-review` verifies a finding once:** two reviewers raising the same one cost one
      checker, and each dimension's checkers stop at 12, highest severity first — the rest come back
      unverified. It logs the fan-out first. `claude-code.md` no longer says `/adf:deep-context-audit`
      verifies adversarially; the other three do.
    - **"Forward only" has an order:** the tracker's own list of statuses. A task at a status outside
      it — blocked, waiting on the requester, on hold — stays there, and the agent says so
      (`docs/TRACKER-INTEGRATION.md`, `/adf:stakeholder-update`'s `status.md`).
    - **`/adf:write-spec`'s change-request mode has one name,** light or full, in its argument hint
      too, and a light change request ends at step 8; triage and the workflow router say the same.
    - **`AGENTS.md` names the "a person marks it ready" opt-out** `/adf:open-pr` already honored.
    - **The reviewers speak `/adf:review`'s severities:** `@adf:security-reviewer` maps
      CRITICAL/HIGH/MEDIUM/LOW onto critical, warning, and nit, and `@adf:ux-reviewer` gives each
      finding one. `@adf:code-reviewer`'s lane check follows decision 0095: a trigger is critical,
      unstated files a warning.
    - **Agent checklists are stack-neutral:** no page files, bundles, `onClick`, or `tabIndex` in
      `@adf:architect`, `@adf:code-reviewer`, or `@adf:ux-reviewer`.
    - **`_lib.sh`'s defaults match the skeleton's `config.sh`,** so a project file that lacks a key
      behaves as the default does; a static check compares the two.
    - **The ~300-line split has a trigger:** propose it as a follow-up, unless the task's change is
      what pushes the file past it (`architecture.md`).
    - **`/adf:refactor` allows a rename's test updates:** a refactor that needs an *assertion* changed
      isn't one; updating tests' imports and references for a rename or a move is.
  - **Where:** `plugins/adf/workflows/deep-review.js`, `skeleton/.claude/rules/{claude-code,architecture}.md`,
    `skeleton/docs/TRACKER-INTEGRATION.md`, `skeleton/AGENTS.md`,
    `plugins/adf/skills/{write-spec,triage,spec-workflow,refactor}/SKILL.md`,
    `plugins/adf/skills/stakeholder-update/status.md`,
    `plugins/adf/agents/{architect,code-reviewer,security-reviewer,ux-reviewer}.md`,
    `plugins/adf/hooks/_lib.sh`, `evals/static/check-skills.sh`.

  **Upgrade impact:**
  - **Overwrite:** committed install: the skills, agents, and workflow above, and the hook scripts in
    `.claude/hooks/` (all but `config.sh`), as `/adf:upgrade` writes them; packaged, they come with
    the plugin.
  - **Merge:** `AGENTS.md` — the CUSTOMIZE note after § Delivery rules' pull-request bullet;
    `.claude/rules/claude-code.md` — the Workflows bullet; `.claude/rules/architecture.md` — the
    component guideline on splitting files; `docs/TRACKER-INTEGRATION.md` — the status bullet's
    forward-only sentence.

- **Small review findings.**
  - **What:**
    - **Each module verifies itself:** every `MODULE.md` now has a § Verify — `github`, `gitlab`,
      `git-hooks`, `parallel-agents`, `e2e`, and `unit` gain one, and `docker`'s checks its deny and ask
      rules too. `/adf:adopt` and `/adf:upgrade`, which each checked a different list, run each
      installed module's own.
    - **`/adf:handoff` can hand work to another machine:** a teammate or another machine can only
      pick up what's pushed, so it asks once to push the work branch as it stands (work before the
      gate committed as `spec: draft <slug>` first), and opens no pull request for it.
    - **One `glab` form for a note's body:** `glab issue note <n> --message "$(cat <file>)"`, in
      `docs/TRACKER-INTEGRATION.md` as in `/adf:framework-feedback`.
    - **The hooks README is right for both installs:** where the hooks are wired (the plugin's
      `hooks.json`, or `.claude/settings.json`), how to turn one off (its setting in `config.sh`; a
      packaged project can't drop a single hook), and where a project's own hook goes.
    - **`CAREFUL_GLOBS` ships with CI, the git hooks, and Claude Code's own guardrails**
      (`.github/workflows/*`, `.gitlab-ci.yml`, `.gitlab/ci/*`, `.githooks/*`, `.husky/*`,
      `.claude/settings.json`, `.claude/hooks/*`), which `specs/README.md` § Lanes makes careful in
      every project; it shipped empty, so the reminder never fired.
    - **"Whole units" reads "whole hours"** in the README, `docs/SKILLS-REFERENCE.md`, and the
      `time-tracking` module's docs, after decision 0094.
  - **Where:** `modules/*/MODULE.md`, `plugins/adf/skills/{adopt,upgrade,handoff}/SKILL.md`,
    `skeleton/docs/TRACKER-INTEGRATION.md`, `plugins/adf/hooks/README.md`,
    `skeleton/.claude/hooks/config.sh`, `README.md`, `docs/SKILLS-REFERENCE.md`, `modules/README.md`,
    `evals/static/test-hooks.sh`, `evals/dynamic/run-session-evals.sh`.

  **Upgrade impact:**
  - **Overwrite:** committed install: `.claude/skills/handoff/` and `.claude/hooks/README.md`, as
    `/adf:upgrade` writes them; packaged, they come with the plugin.
  - **Merge:** `.claude/hooks/config.sh` — `CAREFUL_GLOBS` gains the defaults; a project that set its
    own adds the ones it wants. `docs/TRACKER-INTEGRATION.md` — the Issues table's **Post an update**
    row.

- **Repeated text trimmed, with one home for each rule.**
  - **What:**
    - **The status-move rules live in `docs/TRACKER-INTEGRATION.md` § Rules for agents:** the task's
      own status for the moment (a missing one is a question; on issues a label, and delivered closes
      the issue), forward only, and the status alone in a call of its own. `/adf:triage`,
      `/adf:open-pr`, and `/adf:wrap-up` keep their own move (decision 0063) in a few lines that point
      there, and `/adf:stakeholder-update`'s § Status moves and `status.md` keep only what the skill adds.
    - **`modules/README.md` § Recommending a module** is the one list of when to recommend each module
      and what evidence to look for. `/adf:adopt`, `/adf:upgrade`, `docs/SETUP.md`, and
      `docs/UPGRADING.md` point to it instead of keeping their own copies, which had drifted.
    - **`/adf:track-time` states the whole-hours rule once,** in decision 0094's words, with one
      reminder where a step acts on it; the legacy Unit setting and sibling worktrees move to
      `legacy.md`.
    - **Case-only text moves beside the skills** (decision 0063): `/adf:wrap-up`'s main-checkout
      ending to `main-checkout.md`, and `/adf:stakeholder-update`'s mentions, links, and images to
      `posting.md`. Its "typical mapping" of status words points to the project's settings instead.
  - **Where:** `skeleton/docs/TRACKER-INTEGRATION.md`, `modules/README.md`,
    `plugins/adf/skills/{triage,open-pr,wrap-up,stakeholder-update,track-time,adopt,upgrade}/`,
    `docs/SETUP.md`, `docs/UPGRADING.md`, `evals/static/check-skills.sh`.

  **Upgrade impact:**
  - **Overwrite:** committed install: `.claude/skills/{triage,open-pr,wrap-up,stakeholder-update}/`,
    and with `time-tracking`, `.claude/skills/track-time/` — new reference files included — as
    `/adf:upgrade` writes them; packaged, they come with the plugin.
  - **Merge:** `docs/TRACKER-INTEGRATION.md` — § Rules for agents' "Move the status on your own"
    bullet.

- **Smaller fixes from the framework review.**
  - **What:**
    - **`/adf:wrap-up`'s delivered step is its own part of step 3,** and runs whether or not something
      is left over. With `end-user-docs`, the page's publish offer comes first, so the delivered update
      can link it — and only once the change is live: merged but not live, the page waits with the
      delivered step.
    - **`/adf:track-time` splits session time by activity,** so each activity's midpoint has an
      AI-assisted time to start from; the minutes stay unrounded until the outcome's totals.
    - **`/adf:deep-review` reads the lane.** In the fast and careful lanes it looks for the evidence in
      the commit bodies (decision 0095), not in a `tasks.md` the lane doesn't have, and checks that the
      lane fits the diff.
    - **`@adf:ux-reviewer` and `@adf:security-reviewer` say what their tools can't check** — a
      contrast ratio, a layout at a phone's width, a dependency audit — under **Not checked**, instead
      of guessing.
    - **The Cursor rules carry the safety rules the Claude rules have:** `testing.mdc` gains an
      end-to-end section (never on a preview — a preview can share real backends — and on this
      checkout's own stack), and a new `git-workflow.mdc` holds staging by name, never discarding work,
      and merging rather than rebasing pushed history.
    - **"Gate" means one thing at a time.** In the always-loaded files, a bare "gate" became "approval
      gate" or "checks"; "Ask a person only at a gate" became "only for a decision, an approval, or a
      confirmation these rules call for"; the constitution is read before a spec, a plan, or a review,
      not "always"; and § Quick reference defines the full gate.
  - **Where:** `plugins/adf/skills/wrap-up/{SKILL,modules}.md`, `plugins/adf/skills/track-time/SKILL.md`,
    `plugins/adf/workflows/deep-review.js`, `plugins/adf/agents/{ux-reviewer,security-reviewer}.md`,
    `skeleton/.cursor/rules/{testing,git-workflow}.mdc`, `skeleton/AGENTS.md`,
    `skeleton/.claude/rules/{claude-code,git-workflow}.md`, `evals/dynamic/`.

  **Upgrade impact:**
  - **Overwrite:** committed install: `.claude/skills/{wrap-up,track-time}/`,
    `.claude/agents/{ux-reviewer,security-reviewer}/`, `.claude/workflows/deep-review.js`, and the
    Cursor rules in `.cursor/rules/`, as `/adf:upgrade` writes them; packaged, the skills, agents, and
    workflow come with the plugin.
  - **Additive:** `.cursor/rules/git-workflow.mdc`, for a team that kept Cursor.
  - **Merge:** `AGENTS.md` — § Ground rules' "Never bypass the checks", § 2 and § 4's "approval gate",
    § AI interaction rules' "Ask a person only for…", the constitution's row in § Project
    documentation, and § Quick reference's **Full gate** line (keep your command);
    `.claude/rules/claude-code.md` — the Full row of § Lanes; `.claude/rules/git-workflow.md` — the
    `spec:` row.

- **Hooks stay silent on what they can't read, and stop only where the risk is**
  ([decision 0096](docs/decisions/0096-hooks-stay-silent-on-what-they-cannot-read.md)).
  - **What:**
    - **`guard-git`** knows no branch for a folder it can't read (`git -C "$WT"`) instead of taking the
      session's, and lets a `git config` form with an unknown flag run — unless it names
      `core.hooksPath`. `git config --global user.name x` still asks.
    - **`triage-first`** looks only at files in the project — a memory note, a plan, or a scratch file
      outside it isn't stopped — and at real commands: quoted text such as `echo "git branch cleanup"`
      isn't a new branch. An answer's triage (`Triage —`, no lane) counts.
    - **`careful-paths`** lets the edit through when the latest lane the replies name is careful or
      full, and leaves subagents alone.
    - **`check-env-declared`** checks the names the edit wrote, not the whole file, so a variable the
      platform sets doesn't stop every edit; its message names `ENV_IGNORE`.
    - **`gh auth` and `glab auth`** ask before a login, a logout, a switch, a refresh, a git
      credential, or a token shown; `auth status` runs.
  - **Where:** `plugins/adf/hooks/{_lib,guard-git,triage-first,careful-paths,check-env-declared}.sh`,
    `plugins/adf/hooks/README.md`, `skeleton/.claude/settings.json`,
    `skeleton/.claude/rules/claude-code.md`, `evals/static/{test-hooks,check-skills}.sh`,
    `docs/decisions/0038…`, `0088…` (amended).

  **Upgrade impact:**
  - **Overwrite:** committed install: the hook scripts in `.claude/hooks/` (all but `config.sh`), as
    `/adf:upgrade` writes them; packaged, they come with the plugin.
  - **Merge:** `.claude/settings.json` — in `permissions.ask`, `Bash(gh auth *)` becomes the `gh auth`
    login, logout, refresh, setup-git, switch, token, and `status *-t*` rules, and `Bash(glab auth *)`
    the `glab auth` login, logout, git-credential, configure-docker, docker-helper, dpop-gen, and
    `status *-t*` rules; `.claude/rules/claude-code.md` — the **Ask first** and **Stops once** lines.

- **The full gate's loop, protected-branch globs, the release lookup, and adoption follow-ups.**
  - **What:**
    - **Recording the gate no longer calls for another run.** `/adf:open-pr` reran the full gate when
      it "hasn't run since the last commit" — and recording the results is a commit, so the rule
      could never hold. Only a commit that changes app files (source, tests, package manifests, the
      app framework's configuration) after the gate counts; gate results, ticks, the pull request
      link, and spec or doc edits don't.
    - **Protected branches are globs, as `config.sh` says:** `PROTECTED_BRANCHES="main release/*"`
      protects every release branch, in the guard hook, the session context, the pull-request watcher,
      and the `git-hooks` module's pre-push. Before, each word matched one exact name, so `release/*`
      silently protected nothing.
    - **The newest release is found by version:** `/adf:adopt`, `docs/SETUP.md`, and
      `/adf:framework-feedback` sort with `--sort=-v:refname`. Sorted by name, v2.10.0 comes before
      v2.9.0, and an adoption could pin the older release.
    - **Adoption follow-ups reach `/adf:wrap-up`:** the adoption's pull request, and a manual upgrade's,
      carry a `## Follow-ups` section — one `- [ ] \`<command>\` — <why>` line per `set up` or
      `connect` — which is what the close-up reads after the merge.
  - **Where:** `plugins/adf/skills/open-pr/SKILL.md`, `plugins/adf/hooks/{_lib,guard-git,session-context,pr-state}.sh`,
    `skeleton/.claude/hooks/config.sh`, `modules/git-hooks/files/.githooks/pre-push`,
    `plugins/adf/skills/{adopt,upgrade,framework-feedback}/SKILL.md`, `docs/SETUP.md`,
    `evals/static/{test-hooks,test-modules}.sh`.

  **Upgrade impact:**
  - **Overwrite:** committed install: `.claude/skills/open-pr/` and the hook scripts in
    `.claude/hooks/` (all but `config.sh`), as `/adf:upgrade` writes them; packaged, they come with
    the plugin.
  - **Merge:** `.claude/hooks/config.sh` — the `PROTECTED_BRANCHES` comment only; your value stays.
    With `git-hooks`, `.githooks/pre-push` — the loop that matches each protected name.

- **Each delivery rule is stated once, and the copies that drifted agree again.**
  - **What:**
    - **Ready** is defined once, in `AGENTS.md` § Delivery rules. The ground rules, the full lane's
      step 7, `claude-code.md`, `git-workflow.md`, and `CONTRIBUTING.md` point to it instead of
      restating a weaker "once your own tests pass".
    - **A hotfix is test-first:** reproduce it in a regression test, watch it fail, fix it, and
      deliver it through the draft pull request — in `AGENTS.md`, `/adf:triage`, and the onboarding
      guide. "Ship" no longer reads as a deploy.
    - **The tracker's no-yes list is one list:** the status moves, the review and delivered updates,
      and the usage guide's draft as a comment — unless **Updates post** says `on the developer's
      yes`. An answer-only task's answer waits for a yes in `AGENTS.md` too, and a guide that goes in
      the description asks first, since it edits the requester's text.
    - **Tick, then commit, together:** `AGENTS.md` and `specs/README.md` now match `git-workflow.md`
      and `/adf:implement`.
    - **`spec:` carries** the approved folder, a full change request's approved parts, a plan
      correction made outside a task, and the PR link; a light `CR N` or a task's plan fix rides the
      task's commit (`git-workflow.md`, `/adf:commit`).
    - **Cost facts match the script:** `/adf:cost-report` no longer says cache reads cost the same on
      Sonnet and Opus, and `COST-MODEL.md`'s lane table says Sonnet costs about half.
  - **Where:** `skeleton/AGENTS.md`, `skeleton/.claude/rules/{claude-code,git-workflow}.md`,
    `skeleton/CONTRIBUTING.md`, `skeleton/docs/TRACKER-INTEGRATION.md`, `skeleton/specs/README.md`,
    `plugins/adf/skills/{triage,commit,cost-report}/`, `plugins/adf/skills/stakeholder-update/guide.md`,
    `plugins/adf/docs/{COST-MODEL,PARALLEL-AGENTS}.md`, `docs/ONBOARDING.md`,
    `docs/scenarios/change-request.md`.

  **Upgrade impact:**
  - **Merge:** `AGENTS.md` — the ground rules' "Nothing leaves this machine" line, § 3 steps 5 and 7,
    § 5's hotfix line, and § Requirements & traceability's sentence on what posts on its own;
    `.claude/rules/claude-code.md` — the **No prompt** line; `.claude/rules/git-workflow.md` — the
    `spec:` row and § Pull requests and outward actions' first paragraph; `CONTRIBUTING.md` — the
    draft-and-ready line; `docs/TRACKER-INTEGRATION.md` — the **Yours** bullet;
    `specs/README.md` — the Flow table's Implement row.
  - **Overwrite:** committed install: `.claude/skills/{triage,commit,cost-report,stakeholder-update}/`,
    `docs/COST-MODEL.md`, and with `parallel-agents`, `docs/PARALLEL-AGENTS.md`, as `/adf:upgrade`
    writes them; packaged, they come with the plugin.

- **Each step has one owner**
  ([decision 0095](docs/decisions/0095-each-step-has-one-owner.md)).
  - **What:**
    - **`/adf:open-pr` runs `/adf:review`, once,** after the local check. `/adf:implement` ends with a
      self-review and the local check; the lane table in `claude-code.md` and `AGENTS.md` § 3 say
      the same.
    - **The lane moves for risk, not size** (as 0079 meant): a trigger, a test outside the area
      failing, or a behavior change no test can prove moves it up; a diff past its stated files is
      triaged again. `/adf:review` makes a trigger the lane lacks Critical, and unstated files a
      Warning.
    - **A fast- or careful-lane commit body carries its evidence** — `Lane`, `Done when`, `Files`,
      `Red`, `Green` — and `/adf:review` reads it from the history, so it survives a compaction.
    - **`/adf:review` runs the careful lane's checks:** the area's checklist, and
      `@adf:security-reviewer` for authorization, personal data, or payments, in the full lane too when
      the diff hits a careful trigger. The security reviewer audits the diff its caller gives it.
    - **Skills state their plans and go on:** `/adf:write-tests` (standalone), `/adf:write-docs`
      (update mode), and `/adf:refactor` no longer wait for a yes; `/adf:orchestrate` waits only for
      a `custom` plan or one that departs from its table.
  - **Where:** `skeleton/AGENTS.md`, `skeleton/.claude/rules/claude-code.md`,
    `skeleton/specs/README.md`, `plugins/adf/skills/{implement,review,commit,triage,write-tests,write-docs,refactor,orchestrate}/`,
    `plugins/adf/agents/security-reviewer.md`, `docs/decisions/0065…`, `0079…` (amended).

  **Upgrade impact:**
  - **Merge:** `AGENTS.md` — § 2's "Move up a lane" sentence and § 3 steps 6 and 7;
    `.claude/rules/claude-code.md` — the Fast and Full rows of § Lanes; `specs/README.md` — § Lanes'
    paragraph after the trigger table.
  - **Overwrite:** committed install: the skills above and `.claude/agents/security-reviewer/`, as
    `/adf:upgrade` writes them; packaged, they come with the plugin.

- **Install, upgrade, and workflow fixes.**
  - **What:**
    - **A module's files never overwrite the project's:** `/adf:adopt`, `modules/README.md`, and the
      `gitlab`, `git-hooks`, and `parallel-agents` modules copy with `cp -Rn`, then merge by hand what
      already existed. `cp -R` silently replaced an existing `.gitlab-ci.yml`, PR template, or
      `.gitleaks.toml`.
    - **The upgrade's dry run lists what the real run will refuse** — uncommitted changes, the
      default branch, the hub's main checkout — under **Before the real run**, instead of passing and
      letting the real run refuse after the developer approved everything.
    - **The upgrade runs `docker`'s installer first,** so `e2e`'s and `unit`'s leave out the host test
      commands, as the module docs require.
    - **`/adf:upgrade`'s scripted steps run in an order that works:** dry run, read the new release's
      skill, choose the modules, then branch — in a worktree when `parallel-agents` is installed or
      chosen — with the install's settings change committed on the branch. Its bucket table, which
      had drifted, points to `scripts/upgrade-buckets.json`.
    - **`/adf:adopt` asks when a merged change is live** (the question was cut off mid-sentence), and
      its packaged hook check sets `CLAUDE_PLUGIN_ROOT` as well.
    - **The deep workflows report INCOMPLETE work:** `/adf:deep-spec-analysis` no longer says READY
      FOR THE GATE when its analyzers failed; all three list what an agent or verifier that didn't
      return left unchecked, and `/adf:deep-review` no longer counts a missing verdict as refuted.
    - **`docs/UPGRADING.md`'s commands run:** `git show OLD_SHA:…` reads the framework checkout, and
      the shopping-list diff covers `modules/` and `plugins/`.
  - **Where:** `plugins/adf/skills/{adopt,upgrade}/`, `modules/README.md`,
    `modules/{gitlab,git-hooks,parallel-agents}/MODULE.md`, `scripts/upgrade.py`,
    `plugins/adf/workflows/deep-{spec-analysis,review,drift-sweep}.js`, `docs/UPGRADING.md`,
    `evals/static/test-upgrade.sh`.

  **Upgrade impact:**
  - **Overwrite:** committed install: `.claude/workflows/deep-*.js`, as `/adf:upgrade` writes them;
    packaged, they come with the plugin. The upgrade script and the install docs are the framework's.

- **Less text on every call, and on every run of the largest skills**
  ([decision 0095](docs/decisions/0095-each-step-has-one-owner.md)).
  - **What:**
    - **The always-loaded files have a budget:** the static checks hold `AGENTS.md` to 21,000
      characters and `claude-code.md` with `git-workflow.md` to 10,500. `AGENTS.md` § Delivery rules
      keeps the policy — the local check, the preview, ready — and leaves the procedure (what to look
      at on the preview, stopping the environment) to `/adf:open-pr`; the two human-review bullets in
      the ground rules are one. `git-workflow.md` points to § Delivery rules instead of restating it.
    - **`/adf-dev:dev-env`, `/adf-dev:e2e`, and `/adf-dev:unit` read one file per mode,** and the
      specification only in the modes that check against it. A dev-env `diagnose` loads about 3,000
      words instead of 10,400; `reset`, about 2,700.
    - **`/adf:upgrade` keeps the scripted path:** the manual procedure, the migrations from before
      v2.0.0, and switching installs move to `manual.md`, `before-v2.md`, and `switch-install.md`
      beside it. The skill goes from about 5,000 words to 2,450, and an upgrade, which reads the
      pinned copy and then the new release's, from about 10,000 to 5,000.
    - **`/adf:open-pr` is 15% shorter:** the fix-after-review loop moves to `refresh.md`, and the
      preview-only rationalizations to `preview.md`; the rationalizations and red flags that repeated
      a step or a verification item go. A reference to a heading `preview.md` doesn't have is fixed.
    - **`/adf:spec-workflow` routes:** one row per kind of task, pointing to the skill or section
      that holds its steps, instead of a fourth copy of the lanes and the flow that had drifted.
    - **The agents that copy a skill agree with it:** `@adf:test-runner` no longer calls green tests
      "done", and proves a test that passes first by breaking the behavior; its rules point to
      `testing.md`. `@adf:spec-writer` can edit, and `@adf:debugger` says where a reproduction script
      goes.
  - **Where:** `skeleton/AGENTS.md`, `skeleton/.claude/rules/git-workflow.md`,
    `plugins/adf-dev/skills/{dev-env,e2e,unit}/`, `plugins/adf/skills/{upgrade,open-pr,spec-workflow,init-project}/`,
    `plugins/adf/agents/{test-runner,spec-writer,debugger}.md`, `plugins/adf/docs/COST-MODEL.md`,
    `modules/{docker,e2e,unit}/MODULE.md`, `README.md`, `docs/SKILLS-REFERENCE.md`,
    `docs/AGENTS-REFERENCE.md`, `evals/static/check-skills.sh`.

  **Upgrade impact:**
  - **Merge:** `AGENTS.md` — § Ground rules' "Agents implement and review" bullet (the "No merge
    without human review" bullet joins it) and § Delivery rules' local-check, preview, and pull-request
    bullets; `.claude/rules/git-workflow.md` — § Pull requests and outward actions' first paragraph.
  - **Overwrite:** committed install: `.claude/skills/{upgrade,open-pr,spec-workflow,init-project}/`,
    `.claude/agents/{test-runner,spec-writer,debugger}/`, and with the `docker`, `e2e`, or `unit`
    module, `.claude/skills/{dev-env,e2e,unit}/` — new mode files included — as `/adf:upgrade` writes
    them; packaged, they come with the plugins.

- **Sonnet 5.5's cache reads are priced at $0.10 per million tokens.**
  - **What:** `/adf:cost-report` priced Sonnet 5.5's cache reads at Sonnet 5's $0.20, so it
    overstated Sonnet sessions and the "on Sonnet" estimate for Opus ones; `COST-MODEL.md` said cache
    reads cost the same on Sonnet and Opus. Opus costs twice Sonnet on every kind of token.
  - **Where:** `plugins/adf/skills/cost-report/session_cost.py`, `plugins/adf/docs/COST-MODEL.md`.

  **Upgrade impact:**
  - **Overwrite:** committed install: `.claude/skills/cost-report/` and `docs/COST-MODEL.md`, as
    `/adf:upgrade` writes them; packaged, they come with the plugin.

- **The time unit is one hour, in every project**
  ([decision 0094](docs/decisions/0094-the-time-unit-is-one-hour.md)).
  - **What:** `docs/TIME-TRACKING.md` loses its Unit setting. Every number `/adf:track-time` shows or
    writes is a whole number of hours, rounded up — never a half hour, a decimal, or minutes — so
    every team's entries compare. `/adf:adopt` no longer asks for a unit.
  - **Where:** `plugins/adf/skills/track-time/SKILL.md`, `modules/time-tracking/` (`MODULE.md`'s
    § Customize and `docs/TIME-TRACKING.md`), `plugins/adf/skills/adopt/SKILL.md`.

  **Upgrade impact:**
  - **Overwrite:** committed install with the `time-tracking` module: `.claude/skills/track-time/`,
    as `/adf:upgrade` writes it; packaged, it comes with the plugin.
  - **Merge:** `docs/TIME-TRACKING.md` — remove the **Unit** line from § Settings, and take the
    intro's "whole hours" wording.
  - **Migration:** by hand — a team that set a unit other than one hour: its next entries are in
    whole hours. Entries already logged stay as they are.

- **A time entry is an outcome, with a midpoint between the two numbers**
  ([decision 0092](docs/decisions/0092-time-entries-are-outcomes-with-a-midpoint.md)).
  - **What:**
    - **One entry per outcome,** not per day worked: a milestone reached, a completed task of the
      plan, value delivered — or, for work that delivered nothing yet, what it found, settled, or
      unblocked. `/adf:track-time` assigns each working block and off-session activity to the
      outcome it served, and each entry ends at its outcome's delivery, so the latest entry still
      marks where the next run starts. Work after the latest delivery waits for the next run, unless
      it's the wrap-up's run or the developer asks to log it now.
    - **A third number, the midpoint,** between the AI-assisted time and the manual estimate, set
      activity by activity: as spent for meetings, manual testing, and task management; nearer the
      manual estimate for debugging and code review; halfway for the rest. The evidence may move an
      activity, with the reason in the draft. The developer picks AI-assisted, midpoint, manual
      estimate, an edited value, or skip.
    - **Whole units everywhere:** every time the draft shows and every entry carries — each
      activity's estimate, the three numbers, the totals, a session time beside an activity, an
      edited value — is a whole number of units, rounded up. No half units, decimals, or minutes:
      halfway between 3h and 8h is 6h.
  - **Where:** `plugins/adf/skills/track-time/SKILL.md`, `modules/time-tracking/` (`MODULE.md` and
    `docs/TIME-TRACKING.md`: the outcomes, the `midpoint` label, and § Activities' new Midpoint
    column), `README.md`, `docs/SKILLS-REFERENCE.md`, `docs/SETUP.md`, `modules/README.md`, and
    `/adf:adopt` and `/adf:upgrade`'s module lists.

  **Upgrade impact:**
  - **Overwrite:** committed install with the `time-tracking` module: `.claude/skills/track-time/`,
    as `/adf:upgrade` writes it; packaged, it comes with the plugin.
  - **Merge:** `docs/TIME-TRACKING.md` — the intro's outcomes and three numbers, a `midpoint` label
    in § Settings' **Labels**, § Descriptions' "outcome" wording, and § Activities' Midpoint column
    (keep any activities the team added, and give each a midpoint). Without the column, the skill
    uses halfway, and as spent for a meeting or a manual test.
  - **Migration:** by hand — if the team's reports filter on labels, add the midpoint's label to them.
    Entries already logged per day stay as they are; the next run starts after the latest one.

## v2.11.0 — 2026-11-21 — A prose pass, and every machine on the project's release

A minor release ([decision 0017](docs/decisions/0017-semantic-versioning.md)): nothing stops working
until a team acts. Some behaviors change on upgrade: four skills run a prose pass on what they draft
for readers outside the team; the commands for each machine after an upgrade add the marketplace
again at the new pin; and `.claude/rules/claude-code.md` names no task variable, pointing at
`AGENTS.md` § Quick reference instead.

- **A prose pass for the text people read outside the team** (0086). `PROSE-PATTERNS.md` lists the
  patterns that make text read as machine-written, and `/adf:stakeholder-update`,
  `/adf:end-user-docs`, `/adf:write-docs`, and `/adf:framework-feedback` run it on each draft.
- **A release reaches every machine** (0090, 0091; fixes
  [issue 174](https://github.com/aplyca/AgenticDevelopmentFramework/issues/174)). After an upgrade,
  each machine adds the marketplace again at the new pin, so `claude plugin update` no longer keeps
  the release it first registered. A new install adds the marketplace at the newest release, and
  `/adf:adopt` checks this machine's copy against the pin.
- **The Claude Code rule names no task variable** (fixes
  [issue 175](https://github.com/aplyca/AgenticDevelopmentFramework/issues/175)). § Quick reference
  writes the one-file test and lint commands the project's own tasks take.
- **The plugin install line no longer reads as turning a plugin on** (fixes
  [issue 176](https://github.com/aplyca/AgenticDevelopmentFramework/issues/176)). Turning one on is
  a one-line `enabledPlugins` change, made on a work branch.

**Upgrading from v2.10.1:**

1. **Run `/adf:upgrade`.** One draft pull request moves the pin to `v2.11.0` and merges the changed
   lines in `AGENTS.md` (§ Quick reference's tests and lint lines gain a "one file" slot),
   `.claude/rules/claude-code.md` (the **Use the project's tasks** line), and
   `docs/getting-started/DEV-SETUP.md`. Fill the two slots with what the project's tasks take, or
   "none": the upgrade's plan lists the step. In a committed install, it also writes the four skills
   and `docs/PROSE-PATTERNS.md`.
2. **After the merge, run the upgrade report's commands on each machine,** from the project's
   folder. They add the marketplace at `v2.11.0`, update each plugin, restore
   `.claude/settings.json`, and list the plugins' versions. This also moves a machine that stayed on
   an earlier release, or that installed from `main` with no ref.

From v2.10.0, one upgrade takes both releases; from v2.9.0, v2.10.0's steps 2 and 3 still apply.

- **A prose pass for the text people read outside the team**
  ([#79](https://github.com/aplyca/AgenticDevelopmentFramework/issues/79); decision
  [0086](docs/decisions/0086-one-prose-pass-for-text-people-read.md)). A new reference doc,
  `PROSE-PATTERNS.md`, lists the patterns that make text read as machine-written, each with an
  example and what to write instead: throat-clearing, wrap-ups, "not X but Y", hedges on verified
  behavior, puffery, a bold lead-in on every bullet, one-row tables. `/adf:stakeholder-update`,
  `/adf:end-user-docs`, `/adf:write-docs`, and `/adf:framework-feedback` run it on each draft
  before showing or posting it. A template's headings and labels and the destination's own voice
  win over the list, and the pass cuts words, never facts. A blind comparison on the newsletter
  example ([report](evals/dynamic/reports/2026-11-21-prose-pass.md)) found end-user pages a third
  shorter and free of the patterns, and stakeholder updates little changed.
  - **Upgrade impact:** overwrite for the plugins. Committed install: overwrite
    `.claude/skills/stakeholder-update/`, `.claude/skills/end-user-docs/` (with the end-user-docs
    module), `.claude/skills/write-docs/`, and `.claude/skills/framework-feedback/`; additive
    `docs/PROSE-PATTERNS.md`, which `/adf:upgrade` writes with the other reference docs.

- **Each machine adds the marketplace again at the new pin after an upgrade**
  ([decision 0090](docs/decisions/0090-each-machine-re-adds-the-marketplace-at-the-pin.md), amends
  [0041](docs/decisions/0041-the-pin-updates-every-machine.md); fixes
  [issue 174](https://github.com/aplyca/AgenticDevelopmentFramework/issues/174)). Claude Code
  registers the `aplyca` marketplace once per machine, at the ref it was first added with.
  `claude plugin marketplace update`, `claude plugin update`, and `"autoUpdate": true` refresh that
  ref, so after an upgrade merged, every machine that had registered an earlier release stayed on it,
  and `claude plugin update` reported that release as the latest.
  - **The commands for each machine** — in `/adf:upgrade`'s report, its step 6, and
    `docs/UPGRADING.md` § On each machine, after the merge — add the marketplace at the new pin with
    `claude plugin marketplace add aplyca/AgenticDevelopmentFramework#v<X.Y.Z> --scope project`, which
    re-points the registration and keeps the plugins installed. Then they install or update each
    plugin, `git restore .claude/settings.json` (the add and the installs rewrite it, and the add
    drops `autoUpdate`), and `claude plugin list` shows each plugin's version. The report writes them
    as one shell block, with the release, the plugins, and the marketplace's own source (a fork's
    `git` URL) filled in.
  - **Joining a project:** the README's joining note and `DEV-SETUP.md` add the marketplace at the
    project's `"ref"` instead of refreshing it, and restore the settings afterwards.
  - **Docs** stop saying that `autoUpdate` carries a moved pin to each machine: `docs/SETUP.md`, the
    `adf` plugin's README, and `/adf:adopt`.
  - **The user-scope cleanup runs behind a guard.** Run where no project declares the marketplace,
    `claude plugin marketplace remove aplyca --scope user` finds no other declaration and uninstalls
    every plugin from it. `docs/UPGRADING.md`, this entry, and the `adf` plugin's README (the
    `aplyca-framework` cleanup, which `/adf:upgrade` and the install prompt point to) now give it as
    `grep -q '"aplyca"' .claude/settings.json && claude plugin marketplace remove aplyca --scope user`,
    to run from the project's folder.
  - **Upgrade impact:** overwrite for the plugins and the scripted upgrade, which the next upgrade
    runs from its own release, so its report gives the new commands.
    - **Merge:** `docs/getting-started/DEV-SETUP.md` — the commands when the plugin didn't
      download.
    - **Migration:** by hand, on each machine — nothing changes in the project. A machine already
      upgraded to v2.10.0 or v2.10.1 whose `claude plugin list` shows an older version runs the
      commands once, from the project's folder, with the project's `"ref"`:

      ```bash
      claude plugin marketplace add aplyca/AgenticDevelopmentFramework#v<X.Y.Z> --scope project
      claude plugin update adf@aplyca
      claude plugin update adf-dev@aplyca   # when the project turns it on
      git restore .claude/settings.json
      claude plugin list
      ```

      A machine that followed the workaround in issue 174 also has a user-level declaration. Drop
      it only from a project whose `.claude/settings.json` declares `aplyca`: anywhere else, the
      remove uninstalls every plugin from the marketplace. The guard runs it only there:

      ```bash
      grep -q '"aplyca"' .claude/settings.json && claude plugin marketplace remove aplyca --scope user
      ```
  - **Framework docs and records** (framework-internal): decision 0041's status and the index name
    0090.
  - **Evals** (framework-internal): `test-upgrade.sh` checks the commands `scripts/upgrade.py`
    writes for a moved pin, a fork, a pin that stays, and a local directory, and the report's shell
    block; `check-skills.sh` checks the upgrade skill, `UPGRADING.md`, the joining note, and
    `DEV-SETUP.md` for the add at the pin, that no doc says `autoUpdate` carries it, and that every
    user-scope remove the docs give runs behind the guard.
- **The install adds the marketplace at the newest release**
  ([decision 0091](docs/decisions/0091-the-install-adds-the-marketplace-at-the-newest-release.md),
  amends [0016](docs/decisions/0016-packaged-install.md)). The install prompt added the `aplyca`
  marketplace with no ref, so the adopting machine registered the default branch. `/adf:adopt` then
  pinned a release in the settings, which doesn't move a registration, so the machine kept following
  `main`, unreleased changes included. `claude plugin list` couldn't show it: between releases,
  `main` carries the newest release's version.
  - **The install prompt** (`README.md` and the `adf` plugin's README), **`ADOPT.md`**, and
    **`docs/SETUP.md`** find the newest tag with `git ls-remote` and add the marketplace at it; the
    `marketplace update` line goes. The settings the install writes already carry the `"ref"` that
    `/adf:adopt` pins.
  - **`/adf:adopt`** Step 6 checks that the machine's copy of the marketplace is at the pin
    (`claude plugin marketplace list --json`). A machine that isn't gets a GAP with the fix.
  - **Upgrade impact:** overwrite for the `adf` plugin, which carries `/adf:adopt`. Nothing changes
    in an adopted project's files.
    - **Migration:** by hand, on a machine that installed with the earlier commands, when
      `claude plugin marketplace list --json` shows `aplyca` with no `ref`. From the project's
      folder, with the project's `"ref"`, add the marketplace at it and reinstall each plugin the
      settings turn on. `claude plugin update` isn't enough: at the same version it keeps the files
      it installed from `main`.

      ```bash
      claude plugin marketplace add aplyca/AgenticDevelopmentFramework#v<X.Y.Z> --scope project
      claude plugin uninstall adf@aplyca --scope project
      claude plugin install adf@aplyca --scope project
      claude plugin uninstall adf-dev@aplyca --scope project   # when the project turns it on
      claude plugin install adf-dev@aplyca --scope project     # when the project turns it on
      git restore .claude/settings.json
      ```

      Otherwise the next upgrade's commands for each machine (0090) re-point it, and the new
      release's version replaces the files.
  - **Framework docs and records** (framework-internal): decision 0016's status and the index name
    0091.
  - **Evals** (framework-internal): `check-skills.sh` checks that every documented add of the
    framework's marketplace names a ref, that the install prompt finds the newest tag and doesn't
    refresh, and that `/adf:adopt` checks the machine's ref.

- **The docs no longer read as if `claude plugin install … --scope project` turns a plugin on**
  (fixes [issue 176](https://github.com/aplyca/AgenticDevelopmentFramework/issues/176)). The
  install lines say "only if the settings already turn it on", and each doc that names them says
  what the command does for a plugin the settings don't enable: it writes the `enabledPlugins`
  entry itself and can rewrite the whole `.claude/settings.json` in the checkout where it ran — in
  a project with parallel-agents, an uncommitted change on the base branch that the protect-hub
  hook can't stop, since it only stops the agent's own edits. Turning a plugin on is a one-line
  `enabledPlugins` change to the committed settings, made on a work branch and merged by pull
  request.
  - **Where:** `plugins/adf-connect/README.md` and `docs/SETUP.md` (how to turn on `adf-connect`),
    the joining note in `README.md` and `skeleton/docs/getting-started/DEV-SETUP.md` (the install
    block's comments and the paragraph under it), `plugins/adf/README.md` (the pin's note),
    `/adf:upgrade`'s per-machine commands, and `plugins/adf/docs/PARALLEL-AGENTS.md` (§ Where a
    session works).
  - **Upgrade impact:** overwrite for the plugins (`adf`'s skill and parallel-agents guide; a
    committed install's `.claude/skills/upgrade/` and `docs/PARALLEL-AGENTS.md` copies).
    **Merge** in `docs/getting-started/DEV-SETUP.md`: the install block's two comments and the
    paragraph under it change; keep the project's own text around them. No migration steps.

- **The Claude Code rule names no task variable; `AGENTS.md` § Quick reference writes them** (fixes
  [issue 175](https://github.com/aplyca/AgenticDevelopmentFramework/issues/175)).
  `.claude/rules/claude-code.md` told agents to run `make test t=<file>` and `make lint f=<file>`
  with the `docker` module. A `Makefile` written before adoption may take another variable
  (`args=`) or none, and `make` ignores one a task doesn't take: the agent ran the whole suite, or
  linted everything, without a sign.
  - **The rule** says to use the project's tasks as § Quick reference writes them, one test or file
    included, and to read the task where it names none. It keeps `make run cmd='<command>'`.
  - **§ Quick reference** gets a "one file" slot on the tests and lint lines. `/adf:adopt` fills them
    from the project's `Makefile` or scripts; the docker module's Customize step and
    `/adf-dev:dev-env set up` write C3's `t=` and `f=` once the tasks take them.
  - **`dev-env`:** the audit names a `test` without `t=`, or a `lint` or `format` without `f=`, and
    what each takes instead (C3); its checklist and C3 say § Quick reference writes the one-file
    commands. `unit`'s F3 runs one file with the variable § Quick reference names. `/adf:upgrade`
    reports such a task as a gap for `/dev-env set up`.
  - **Upgrade impact:** overwrite for the plugins.
    - **Merge:** `.claude/rules/claude-code.md` — the **Use the project's tasks** line under
      § Commands that run without a prompt. `AGENTS.md` — § Quick reference's tests and lint lines
      gain "one file".
    - **Migration:** by hand — fill the two "one file" slots with what the project's tasks take
      (`make help`, or the `Makefile`), or "none". `/adf:upgrade` lists this step in its plan.
  - **Evals** (framework-internal): `check-skills.sh` checks the rule names no `t=` or `f=`, the
    Quick reference has both slots, and the `dev-env` audit names the task; the dynamic fixtures fill
    the new lint line.

## v2.10.1 — 2026-11-19 — Fewer prompts: `make run` in any line, and reads of `git config`, releases, and secrets

A patch release ([decision 0017](docs/decisions/0017-semantic-versioning.md)): two fixes for prompts
that `bypassPermissions` couldn't remove, with nothing new to adopt. One behavior changes on
upgrade: with the `docker` module in native mode, `make run cmd='…'` runs its command on the host
without a prompt. Add `Bash(make run *)` to `permissions.ask` to keep one; it prompts in Docker
mode too.

- **No hook decides `make run`** (0089, fixes
  [issue 177](https://github.com/aplyca/AgenticDevelopmentFramework/issues/177)). The
  approve-container-run hook goes, so a chained, looped, or quoted `make run` line follows the
  project's rules and the session's permission mode.
- **Reading `git config`, a release, or the secrets' names runs** (0088). The git guard asks only
  before a `git config` change, and the release and secret ask rules name only the subcommands that
  write.

**Upgrading from v2.10.0:** run `/adf:upgrade`. Its draft pull request moves the pin to `v2.10.1`
and merges the changed lines in `.claude/settings.json` (the `git config`, release, and secret
rules, each listed under Permission changes), `.claude/hooks/config.sh` (`APPROVE_CONTAINER_RUN`
goes), and `.claude/rules/claude-code.md` (the **Ask first** line). In a committed install, it also
deletes `.claude/hooks/approve-container-run.sh` and its entry in `.claude/settings.json`. From
v2.9.0, one upgrade takes both releases; v2.10.0's steps 2 and 3 still apply.

- **No hook decides `make run`: the developer's permission mode does**
  ([decision 0089](docs/decisions/0089-no-hook-decides-make-run.md), amends
  [0077](docs/decisions/0077-the-container-is-the-boundary-for-make-run.md) and
  [0084](docs/decisions/0084-docker-mode-needs-nothing-on-the-host.md); fixes
  [issue 177](https://github.com/aplyca/AgenticDevelopmentFramework/issues/177)). The
  approve-container-run hook asked about every `make … run` line it couldn't parse: a
  `make run cmd='…'` chained after `sed`, `grep`, or `find`, in a `for` loop, or with a `$` in the
  value. Its ask overrode the project's own `Bash(make *)` rule, and it prompted in
  `bypassPermissions` mode too: 15 prompts in 32 calls in one reported session.
  - **The hook goes,** with its `APPROVE_CONTAINER_RUN` setting and its wiring. `Bash(make *)`
    covers `make run` in both modes, and the session's permission mode decides the rest.
  - **Native mode is documented, not guarded:** there `make run` runs its command on the host
    without a prompt. A project that wants one adds `Bash(make run *)` to `permissions.ask`, which
    prompts in Docker mode too, since a rule can't read the mode. The docker module's `MODULE.md`,
    `dev-env`'s specification (C9, C10, D5) and skill, the native `run` task's comment, and
    `ONBOARDING.md` say so. The same rule replaces an empty `APPROVE_CONTAINER_RUN` for a service
    that mounts the Docker socket or a path outside the checkout (D5).
  - **Upgrade impact:** overwrite for the plugins; a packaged project stops running the hook.
    Committed install: `/adf:upgrade` deletes `.claude/hooks/approve-container-run.sh` (an edited
    copy is reported) and overwrites `.claude/hooks/_lib.sh`.
    - **Merge:** `.claude/settings.json` — the three-way merge drops the hook's entry under
      `PreToolUse` · `Bash` (committed install). `.claude/hooks/config.sh` — drops
      `APPROVE_CONTAINER_RUN` and its comment. A project that edited those lines resolves them by
      hand.
    - **Migration:** scripted — `scripts/migrations/v2.9.0/01-make-run-by-mode.py` no longer waits
      for the hook: a project upgrading from v2.8.0 or earlier loses the `Bash(make run *)` ask rule
      its installer added, committed install included, and the report says how to add it back.
    - **Behavior on upgrade:** `make run` prompts in neither mode, whatever the line around it. In
      native mode its command runs on the host: add `Bash(make run *)` to `permissions.ask` for a
      prompt there.
  - **Framework docs and records** (framework-internal): the hooks README and the top-level
    `README.md` drop the hook (eleven hooks); decisions 0077 and 0084 and the index name 0089.
  - **Evals** (framework-internal): `test-hooks.sh` checks that no Bash hook decides issue 177's
    command shapes in either mode; `check-skills.sh` checks the hook is gone and the native-mode
    note is there; `test-upgrade.sh` checks the migration without the hook.

- **Reading `git config`, a release, or the secrets' names runs without a prompt**
  ([decision 0088](docs/decisions/0088-reads-of-git-config-releases-and-secrets-run.md), amends
  [0038](docs/decisions/0038-fewer-prompts-for-tasks-and-local-git.md)). In two weeks of sessions,
  40 prompts were for reads: `git config core.hooksPath` before a commit, `gh release list` or
  `view`, `gh secret list`. `bypassPermissions` wouldn't have removed them, since an ask rule
  prompts in every mode.
  - **`git config`:** the `Bash(git config *)` ask rule goes, because no pattern can tell a read
    from a write. `guard-git.sh` asks before a change (a name and a value, `--unset`, `--add`,
    `--edit`, a section rename, the `set` and `unset` subcommands) and lets a get or list form, or
    a name alone, run. A form it can't read asks.
  - **Releases and secrets:** `Bash(gh release *)` and `Bash(gh secret *)` become rules for the
    subcommands that write: `gh release create`, `new`, `edit`, `upload`, `delete`, `delete-asset`,
    and `gh secret set`, `delete`, `remove`. GitLab's rules stay: `glab variable get` prints a value.
  - `.claude/rules/claude-code.md`'s **Ask first** line names writes and says the reads run.
  - **Upgrade impact:** overwrite for the plugins. Committed install: overwrite
    `.claude/hooks/guard-git.sh`.
    - **Merge:** `.claude/settings.json` — `/adf:upgrade`'s three-way merge drops the three rules
      and adds the nine, each listed under Permission changes; a project that edited those lines
      resolves them by hand. `.claude/rules/claude-code.md` — the **Ask first** line.
    - **Behavior on upgrade:** `git config` reads, `gh release list`/`view`/`download`, and
      `gh secret list` run without a prompt; a `git config` change still asks, now through the hook.
  - **Framework docs and records** (framework-internal): the hooks README and `ONBOARDING.md`
    name the new ask; decision 0038's status and the index name 0088.
  - **Evals** (framework-internal): `test-hooks.sh` checks 27 `git config` forms, reads and writes;
    `check-skills.sh` checks the release and secret rules both ways.

## v2.10.0 — 2026-11-16 — Docker mode with nothing on the host, worktrees under `.claude/worktrees/`, and follow-ups filed as issues

A minor release ([decision 0017](docs/decisions/0017-semantic-versioning.md)): nothing stops working
until a team acts. Some behaviors change on upgrade: with the `docker` module, a host test command
prompts; with the `parallel-agents` module, new worktrees sit under `.claude/worktrees/`; with the
`github` or `gitlab` module, follow-ups are filed as issues; and every tag push asks.

- **Docker mode needs nothing on the host but Docker, git, and make** (0084). A `tools` service runs
  `make test`, `lint`, `format`, `typecheck`, `deps`, and `run`, dependencies live in volumes, and
  the main checkout's containers no longer reach the worktrees nested in it.
- **A task's worktree sits under `.claude/worktrees/`** (0083), and the session moves there with
  `EnterWorktree`, in the desktop app too (0085).
- **Follow-ups found along the way are filed as issues** (0082), and adopting projects report the
  framework's own problems with `/adf:framework-feedback` (0080).
- **The session follows its pull request.** A merge wakes an idle session to offer the wrap-up
  (0087); a pull request turns ready once CI goes green under the desktop app's Auto-fix; an answer
  in the main checkout closes up there (0081).
- **An audit of the framework against itself.** The git guard no longer fails open on quoted paths,
  asks on every tag push, and reads a heredoc's body as data; stale text, drifted rules, and script
  bugs are fixed across the hooks, modules, skills, and skeleton.

**Upgrading from v2.9.0:**

1. **Run `/adf:upgrade`.** One draft pull request merges the changed lines in `AGENTS.md`,
   `specs/README.md`, `.claude/settings.json`, `.claude/hooks/config.sh` (`PR_WATCH_HOURS`,
   `ENV_IGNORE`), the rules `claude-code.md`, `architecture.md`, `deployment.md`, and `ui-ux.md`,
   `docs/TRACKER-INTEGRATION.md`, `docs/getting-started/DEV-SETUP.md`, and, by module,
   `.githooks/pre-push`, the pull or merge request template, and `ops/agent/worktree.conf`
   (`WORKTREE_PARENT` goes). With the docker module, the unit and e2e host test commands leave
   `.claude/settings.json`, each listed under Permission changes; add back any you want to keep.
   In a committed install, it writes the release's machinery and wires the `Stop` hook and the
   `EnterWorktree` matcher.
2. **With the `docker` module, run `/adf-dev:dev-env`** to audit the stack against M11 and D5–D8:
   it proposes the `tools` service, the dependency and cache volumes, `make deps`, and the `tmpfs`
   over `.claude/worktrees` as a careful-lane task. Until then, `make run` keeps working as it did.
3. **With the `parallel-agents` module,** check that `.gitignore` lists `.claude/worktrees/`.
   Worktrees beside the main checkout keep working until their tasks wrap up.

- **A merge wakes an idle session** ([decision 0087](docs/decisions/0087-a-merge-wakes-an-idle-session.md)).
  The `pr-state.sh` hook now also runs at `Stop`, in the background with `asyncRewake`. While the
  session sits idle with an open pull request, it asks `gh` (or `glab`) every five minutes for
  `PR_WATCH_HOURS` (default 8). A merge or close exits 2, which wakes the session to offer
  `/adf:wrap-up` or ask whether the task is dropped, without waiting for a prompt. One watcher per
  checkout; a newer turn's replaces it, and a state already reported ends it.
  - **Upgrade impact:** overwrite for the plugins. **Additive** in `.claude/hooks/config.sh`: the
    `PR_WATCH_HOURS` block after `PR_STATE` (without it, the default 8 applies; empty turns the watch
    off). Committed install: overwrite `.claude/hooks/` (`pr-state.sh` and `_lib.sh` together) and
    **merge** the `hooks` block of `.claude/settings.json`: a `Stop` event with `pr-state.sh`,
    `"asyncRewake": true`, and `"timeout": 86400`.

- **The audit's minor findings, fixed.**
  - **When to extract.** `.claude/rules/code-quality.md` said extract only when shared;
    `architecture.md` also extracted a component from a file past ~300 lines. Now a component is
    extracted when shared, and a file past ~300 lines is split along its own seams — structure, not
    a new abstraction; both rules and Cursor's `architecture-review.mdc` say so.
  - **Hooks.** `protect-paths.sh`, `careful-paths.sh`, and `check-env-declared.sh` find a file's
    repository through one `_lib.sh` helper, `repo_relative`, which also reads a relative path from
    the event's folder, as only `protect-paths.sh` did.
  - **The scripted upgrade's hook smoke test** runs with `gh` and `glab` stubbed, so `pr-state.sh`
    no longer reaches the network or the developer's account. The v2.9.0 `make run` migration's
    message says the command runs in a container — the tools service's, or an older stack's app's.
  - Framework-internal: `ONBOARDING.md`'s title names the framework; `AgenticDevelopmentGuide.md`
    shows the skeleton's layout and phases and names the skills behind each SDD phase; the decision
    index says how a status line changes; a dead check loop leaves `check-skills.sh`.
  - **Upgrade impact:** overwrite for the plugins. Committed install: overwrite `.claude/hooks/`
    (`_lib.sh` and the three hooks together) and `.claude/rules/code-quality.md`; with Cursor,
    `.cursor/rules/architecture-review.mdc`.
    - **Merge:** `.claude/rules/architecture.md` (the extraction line in § Component guidelines; a project
      that set its own threshold keeps it).

- **The audit's six open findings, settled.**
  - **Every tag push asks** (amends [0038](docs/decisions/0038-fewer-prompts-for-tasks-and-local-git.md)).
    The `git push *--tags*` ask rule missed `--follow-tags` and a tag pushed by name or ref
    (`git push origin v3.0.0`, `refs/tags/…`, `tag <name>`, a deleted remote tag). No permission
    pattern can tell a tag's name from a branch's, so `guard-git.sh` reads each ref against the
    repository's tags and asks — after its blocks, which still win.
  - **A heredoc's body is data to the git guard.** `guard-git.sh` drops a heredoc's body before
    it reads the command, so an apostrophe in it can no longer pair with a later quote and hide a
    `git commit` or `git push` that follows. `<<-` and quoted delimiters are handled; `<<<` is not
    taken for a heredoc.
  - **One home for the pull request rules.** `.claude/rules/git-workflow.md` no longer restates
    `AGENTS.md` § Delivery rules (open, ready, reviewers, no nudges), which 0065 made the source;
    it points there. `AGENTS.md` gains the one difference: request the reviewers again after a fix
    that answers their review.
  - **A shared-service criterion whose walk writes.** `/adf:open-pr` walks a criterion only a
    shared service can run on the preview; the preview walk is read-only. A write that stays in a
    test sandbox runs, with test data; one that reaches a person or real shared data waits for the
    developer's yes, and the draft waits with it (`AGENTS.md`, `/adf:open-pr`, its `preview.md`).
  - **The usage guide in the plan and on a change request.** `@adf:spec-analyzer` and
    `/adf:deep-spec-analysis` check that a
    filled usage guide has its Phase 1 and Phase 5 tasks, a CR's too. `/adf:stakeholder-update
    guide` posts what a CR changes as a new draft comment, leaving the live guide as it is until
    delivered.
  - **GitLab needs no MCP server for issues or merge requests.** `/adf-connect:connect`'s catalog
    says `glab` covers them, as `gh` does for GitHub, and connects GitLab's server only for a need
    `glab` doesn't meet, read tools only; `TRACKER-INTEGRATION.md` says the same.
  - **Upgrade impact:** overwrite for the plugins. Committed install: overwrite
    `.claude/hooks/guard-git.sh` and the hooks' README, `.claude/agents/spec-analyzer/`,
    `.claude/skills/open-pr/`, `.claude/skills/stakeholder-update/`, `.claude/workflows/`, and
    `.claude/rules/git-workflow.md` (a project that edited its § Pull requests reapplies only what
    isn't in `AGENTS.md`).
    - **Merge:** `AGENTS.md` (§ Delivery rules: the shared-service walk's sentence, and "again
      after a fix that answers their review"), `.claude/rules/claude-code.md` ("pushing a tag" in
      **Ask first**), `docs/TRACKER-INTEGRATION.md` (one sentence on GitLab's server).
    - `.claude/settings.json` keeps its `Bash(git push *--tags*)` rule; nothing to change.

- **An audit of the framework against itself: contradictions, stale text, and script bugs fixed.**
  No decision changes; each fix brings a text or a script in line with the decision that already
  settles it.
  - **The git guard no longer fails open.** `guard-git.sh` blanked quoted text before it read where
    a command runs, so `cd "/path/to/repo" && git commit`, `git -C "/path" commit`, and
    `git push origin "main"` passed on a protected branch. It now keeps a quoted folder and a quoted
    single word, falls back to the session's folder for a path it can't read, and sees a command
    after a shell keyword (`then`, `do`, `{`). `gh pr new` (the alias of `create`) and
    `gh -R <repo> pr create` need `--draft` too. A commit chained with `&&` to the switch that
    creates its work branch passes, and one chained to a switch to a protected branch is blocked;
    `git commit -uno` is no longer taken for `-n`.
  - **Other hooks.** `approve-worktree-move.sh` no longer approves on two empty results (git older
    than 2.31). `check-env-declared.sh` reads a dotted name to its end (`process.env.Path` is not
    `P`), and `ENV_IGNORE`'s default adds Vite's built-ins (`MODE DEV PROD SSR BASE_URL`).
  - **Module scripts.**
    - `worktree-new.sh` releases the port lock only when it took it — a rerun for an existing
      worktree deleted another run's lock — re-checks a stale lock's owner before clearing it, and
      names a reused worktree's project after its folder, as `worktree-rm.sh` and `worktree-ls.sh`
      do. `worktree-ls.sh` no longer advises renaming a generated branch (0040, 0083): triage, then
      `/dispatch`.
    - The `git-hooks` `pre-push` reads `PROTECTED_BRANCHES` from `config.sh` as data, as the hooks
      do, and no longer sources the file; its comment says the checks start the tools container.
    - The `e2e` installer adds no `make` rule where the docker module's `Bash(make *)` covers it,
      so an upgrade stops reporting four rules added and then dropped.
    - The pull request and merge request templates' `## Follow-ups` comment says `/wrap-up` files
      each one as an issue (0082).
  - **The scripted upgrade** records a hook that doesn't answer in 60 seconds as a failed check
    and still writes its report, where it stopped with a traceback.
  - **Skills, agents, and workflows.**
    - `/adf:adopt` and `/adf:upgrade` check the docker module's rules as 0078 left them (`allow`
      and `deny`, no ask rule), the unit and e2e rules with and without `docker`, create the
      upgrade's worktree under `.claude/worktrees/` (0083), and no longer call the main checkout a
      dispatcher (0042).
    - `/adf:review`, `@adf:code-reviewer`, and `/adf:deep-review` ask for a re-confirmation only
      where the change surface grew into risk, as `/adf:implement` does (0047).
    - `/adf:triage`'s forms carry the `Branch:` line `/adf:dispatch` reads, with the
      parallel-agents module.
    - `/adf:wrap-up` says archiving parks Claude Code's worktree (0083), and numbers its sub-steps
      6.1–6.5; `/adf:dispatch` no longer says the app shows the task's folder (0085).
    - `/adf:spec-workflow` names `/adf:review` in the fast and careful lanes (0072) and
      `/adf:framework-feedback` (0080); `/adf:implement` and `/adf:write-plan` allow a test's file
      when it runs in seconds (0069), and `/adf:implement` installs nothing on the host in Docker
      mode (0084); `/adf:commit` flags a task past ~5 files, as the others do.
    - `/adf:stakeholder-update` leaves the delivered status move to `/adf:wrap-up` when it called
      it, its `guide` ticks the usage guide's task, and its argument hint matches its steps;
      `/adf:write-spec` lists all four conditional sections; `/adf:cost-report`'s browser flag
      matches 0072; `/adf:track-time` counts a `worktree-<name>` branch as generated too.
    - `/adf-dev:e2e` writes the lockfile in a container in Docker mode (0084), and it and
      `/adf-dev:unit` hand off on `chore/` branches; the e2e specification lists K5 before K6.
  - **The skeleton.**
    - `.claude/rules/claude-code.md`: an edit in the main checkout is under **Never**, not "stops
      once" — the hook blocks every time. It and `AGENTS.md` name requesting the reviewers among
      what needs no ask (0072). `AGENTS.md` § 5 is "Answers, hotfixes, and process changes": a
      hotfix takes the careful lane.
    - `.claude/rules/testing.md` loads for `__tests__/` and for test folders at any depth;
      `deployment.md` lists `deps`; `ui-ux.md` names the WCAG 2.1 AA target the spec template
      points to; `specs/README.md` has a Payments checklist; `tasks.md` has the usage guide's
      Phase 1 task the plan template names.
    - `.cursor/rules/`: no JSDoc among the docs to backfill, one test file per module or flow,
      regression's schedule as `testing.md` has it, and the same change-surface rule as above.
    - `.claude/settings.json`: the bare `Bash(gh pr merge)` ask rule goes; `Bash(gh pr merge *)`
      covers it. `config.sh`: `LOCAL_URL` is the agent's (0072).
    - Docs: the ADR threshold is all three conditions, as `/record-decision` has it; `DEV-SETUP.md`
      and `docs/process/README.md` examples follow today's rules; `SECURITY.md` names `pip-audit`
      and `govulncheck`; `OVERVIEW.md`'s environments and pipeline are bracketed examples.
  - **Framework docs and records** (framework-internal): `README.md` (twelve hooks, the module
    list), `ONBOARDING.md`, `SETUP.md` (a pinned project runs `/adf:upgrade` first), `UPGRADING.md`
    (the `unit` module; the scripted upgrade is no longer "out of scope"), `SECURITY.md` (semantic
    versioning), `CONTRIBUTING.md`, the catalogs, the scenarios and worked examples (the agent's
    own local check, push, draft, and ready; triage statements with their lane and model), the
    modules' `MODULE.md` files, the eval docs, and the decision index — each record's status now
    names every record that amended it, and the index matches the records.
  - **Evals** (framework-internal): tests for each guard fix; the upgrade tests pass on a release
    tag's own commit; the language check reads the files from any working directory.
  - **Upgrade impact:** overwrite for the plugins. Committed install: overwrite `.claude/skills/`,
    `.claude/agents/code-reviewer/`, `.claude/workflows/`, `.claude/hooks/` (the scripts and the
    README), `.claude/rules/testing.md`, `.cursor/rules/`, `specs/_templates/tasks.md`, the
    reference docs in `docs/`, and with the parallel-agents module `ops/agent/*.sh`.
    - **Merge:** `AGENTS.md` (the § 5 heading; "and requesting its reviewers" in § Ground rules),
      `.claude/rules/claude-code.md`, `.claude/rules/deployment.md` (`deps` in the task list),
      `.claude/rules/ui-ux.md` (the WCAG line), `specs/README.md` (the Payments checklist),
      `.claude/hooks/config.sh` (`ENV_IGNORE`'s five new names; the `LOCAL_URL` comment),
      `.claude/settings.json` (drop `Bash(gh pr merge)` from `ask`; optional),
      `docs/process/README.md` and `docs/getting-started/DEV-SETUP.md` (one example each;
      optional).
    - **Merge, by module:** `.githooks/pre-push` (the block that reads `config.sh`, and the
      comment above `FAST_CHECKS`); `.github/pull_request_template.md` or
      `.gitlab/merge_request_templates/Default.md` (the `## Follow-ups` comment). A project with
      `docker` and `e2e` needs nothing: the upgrade already drops the covered `make` rules.
    - **Project-owned, optional:** `docs/architecture/decisions/README.md`,
      `docs/security/SECURITY.md`, `docs/infrastructure/OVERVIEW.md`.
- **With the `parallel-agents` module, a session moves to its task's worktree with `EnterWorktree`,
  in the desktop app too** (decision
  [0085](docs/decisions/0085-the-session-moves-with-enterworktree.md)).
  - **What:** the desktop app now refuses `change_directory` for a session in its own worktree,
    which every chip's is, or in a folder another session shares. `/adf:dispatch` gave the developer
    the path and stopped. A probe found that `EnterWorktree` reaches the task's worktree from the
    app's with no prompt and keeps the session there.
    - **`/adf:dispatch`** moves with `EnterWorktree` and the path the script printed, in the desktop
      app and a terminal alike. It stops only if that's refused too.
    - **The approve-worktree-move hook answers `EnterWorktree` too,** with the same check, so
      Claude Code's permission check doesn't ask in any mode. It still answers `change_directory`.
    - **`/adf:wrap-up`:** Claude Code refuses git in the main checkout from a session that entered a
      worktree, so the close-up leaves it first, with `ExitWorktree` and `keep`, once what the task
      started is stopped.
    - **The session-context hook** names the move in the main checkout and in the app's worktree.
      The parallel-agents guide, the hooks' README, the scenario, and `config.sh`'s comment say so,
      and that the app keeps showing the session in the folder it started in.
  - **Upgrade impact:** overwrite for the plugins. Committed install: overwrite
    `.claude/skills/dispatch/`, `.claude/skills/wrap-up/`, and `.claude/hooks/` (the
    approve-worktree-move and session-context scripts and the README), and with the parallel-agents
    module, its guide in `docs/`. Merge `.claude/settings.json`: the approve-worktree-move entry's
    `matcher` becomes `EnterWorktree|mcp__ccd_directory__change_directory`. In
    `.claude/hooks/config.sh`, only the comment above `APPROVE_WORKTREE_MOVE` changed.
- **With the `docker` module, the main checkout's containers no longer reach the worktrees nested in
  it** (decisions [0083](docs/decisions/0083-task-worktrees-under-claude-worktrees.md) and
  [0084](docs/decisions/0084-docker-mode-needs-nothing-on-the-host.md)).
  - **What:** worktrees now sit under the main checkout's `.claude/worktrees/` (0083), and the app's
    and the tools service mount the whole checkout. So in the main checkout, `make run`, which runs
    any command without a prompt, reached every worktree's files and `.env`, though C10 says the
    container keeps other worktrees out. The templates mount an empty `tmpfs` over
    `/app/.claude/worktrees` in both services: inside, the folder is empty and what's written there
    stays in memory. Where the folder doesn't exist, Docker creates it, empty, on the host, where
    git ignores it. D5 and C10 say so, `/adf-dev:dev-env`'s audit names the gap, and the
    parallel-agents guide notes it.
  - **Upgrade impact:** merge, with the docker module: in `compose.yaml`, add to each service that
    mounts the checkout a `tmpfs:` entry at the folder `.claude/worktrees` maps to inside it
    (`/app/.claude/worktrees` when the checkout is at `/app`). Overwrite for the plugins; committed
    install: `.claude/skills/dev-env/`, and with the parallel-agents module, its guide in `docs/`.
- **Docker mode's tools service, corrected after review** (decision
  [0084](docs/decisions/0084-docker-mode-needs-nothing-on-the-host.md), amended).
  - **What:** four gaps in the tools service merged below, each checked against Docker Compose
    v5.7.0; the entry below now describes the result.
    - **The shared cache is external.** A volume Compose creates with a fixed `name:` belongs to
      the checkout that created it: that checkout's `down -v` deleted it with any profile, so
      removing a worktree or a `make reset` emptied every checkout's cache, and every other
      checkout printed a Compose warning on each tools command. `deps`, `test`, `lint`, `format`,
      `typecheck`, and `run` now create it first (`docker volume create`), by the name
      `compose.yaml` gives it.
    - **Those tasks run `guard`** (C6), since they create containers and start backing services
      without `make up`: a worktree with the main checkout's `COMPOSE_PROJECT_NAME` stops there
      instead of installing into the main checkout's dependency volume.
    - **D8's ask rules match the command's variable.** `Bash(make <task> *)` missed
      `make -s <task> cmd=…` and the variable before the goal; C10's host-command tasks take the
      same form.
    - **The approve-container-run hook names the service and the options,** and asks when another
      line of the `run` task uses the command.
    - Smaller: W2's `SETUP_CMD` is `make deps`, so a worktree's start refreshes its dependency volume
      after a rebase; the git-hooks and parallel-agents docs say `make test` leaves the backing
      services running; `DEV-SETUP.md` names the dependency volume by the Compose project, not the
      folder; the app's variables are one list in `compose.yaml`; `worktree.conf`'s comment names
      `make deps`.
  - **Upgrade impact:** none of its own: no release carries the entry below without these, and its
    upgrade steps include them.
- **With the `docker` module, Docker mode needs nothing on the host but Docker, git, and make**
  ([#149](https://github.com/aplyca/AgenticDevelopmentFramework/issues/149), second part; decision
  [0084](docs/decisions/0084-docker-mode-needs-nothing-on-the-host.md)).
  - **What:** dev-env's specification gains M11 — in Docker mode every task runs in a container, and
    no task, `SETUP_CMD`, or git hook runs the stack's runtime, package manager, or a CLI on the host.
    - **A `tools` service (D6):** in Compose's `tools` profile, built from a `tools` stage of the
      app's Dockerfile, with the whole checkout mounted. `make test`, `lint`, `format`, `typecheck`,
      the new `make deps`, and `make run` start it with `docker compose run --rm`, so none needs
      `make up` first, and the checks see every file on disk.
    - **`make run` runs in the tools container** in Docker mode (C10). D5 now names the tools
      service beside the app's: no Docker socket, host network, or path outside the checkout. The
      approve-container-run hook approves only a recipe that hands `"$$cmd"` to the tools service
      (`run --rm [--no-deps] tools`) or, in a stack whose `run` still execs into the app's
      container, to `exec -T $(APP)`, with no other option and no other line that uses it.
    - **Dependencies live in volumes (D7):** this checkout's, `deps`, which the app and the tools
      mount and `docker compose down -v` removes; and the package manager's cache, one external
      volume with a fixed name that every checkout shares. The tasks that start the tools create it
      when it's missing, and no `down -v` removes it. Those tasks run `guard` first (C6).
    - **`make deps` in every mode (C3):** into the volume (Docker), on the host (native). Docker's
      `make build` runs it after the images; native's `build` is `deps`. W2's `SETUP_CMD` is
      `make deps`.
    - **A tool that needs the Docker socket** gets a service of its own. Its command-taking task
      reads the command from a variable of its own, `<task>_cmd`, with ask rules that match it
      wherever the call puts it, `Bash(make *<task>_cmd=*)` and `Bash(<task>_cmd=*)`; its frequent
      commands that delete nothing become named tasks (D8).
    - **The audit checks M11** by running `make deps`, `lint`, `typecheck`, and `test` with the stack
      down and only `docker`, `git`, and `make` on the `PATH`. `/adf-dev:dev-env`'s gaps,
      rationalizations, and Verification name the tools service. The deployment rule and
      `DEV-SETUP.md` say so, with the cost: the editor resolves no package from the host.
    - The docker and git-hooks modules' docs and the parallel-agents guide no longer say the checks
      need the stack up.
  - **Upgrade impact:** merge, with the docker module.
    - Overwrite for the plugins; committed install: `.claude/skills/dev-env/`,
      `.claude/hooks/approve-container-run.sh`, and with the parallel-agents module, its guide in
      `docs/`.
    - **The stack:** run `/adf-dev:dev-env` to audit it against M11 and D5–D8; it proposes the
      change as a careful-lane task. From the templates: `compose.yaml` gains the `tools` service,
      the `deps` volume on the app and the tools, and the cache volume (`external: true`, `name:`
      the repository's), with the app's variables in one `x-app-environment` list;
      the app's Dockerfile, a `tools` stage; `ops/docker/Makefile`, `deps`, a `build` that runs it,
      and `test`, `lint`, `format`, `typecheck`, and `run` through `$(COMPOSE) run --rm tools`;
      `ops/native/Makefile`, `deps`, with `build` running it. Until then, `make run` keeps working
      as it did.
    - Once the volume serves the dependencies, delete the folder a host install filled
      (`node_modules`, `.venv`): Docker recreates it, empty, as the mount point.
    - A project CLI that needs the Docker socket: its own service, its command in `<task>_cmd`,
      and `Bash(make *<task>_cmd=*)` and `Bash(<task>_cmd=*)` in `permissions.ask` in
      `.claude/settings.json` — list them under Permission changes.
    - `.claude/rules/deployment.md` (two bullets in § Docker) and
      `docs/getting-started/DEV-SETUP.md` (the prerequisites, `make deps`, § IDE setup's cost).
    - `ops/agent/worktree.conf`: `SETUP_CMD="make deps"`.
    - `.claude/hooks/config.sh`: the comment on `APPROVE_CONTAINER_RUN` names the tools container;
      the value is unchanged.
- **Follow-ups found along the way are filed as issues, not started as sessions** (decision
  [0082](docs/decisions/0082-follow-ups-found-along-the-way-are-filed-as-issues.md),
  [#155](https://github.com/aplyca/AgenticDevelopmentFramework/issues/155)).
  - **What:** with the `github` or `gitlab` module, a bug or an improvement an agent finds outside
    its task goes to the repository's issues, the queue for engineering work, instead of a new
    session. `/adf:wrap-up`'s close-up lists those follow-ups under "File as issues in
    `<repository>`, as `<account>`", in the same yes, and files them with `gh` or `glab` before it
    starts the sessions. Each issue carries the line's task as its title and the why, `file:line`,
    and the pull request as its body. A matching open issue is named instead of filed again, and
    `bug` is added only when the repository has the label. `/adf:dispatch` no longer offers a chip
    at once for a finding, unless the developer wants it now. The question about an improvement to
    the branch also offers an issue, filed at once. A follow-up the developer had filed during the
    task is ticked in the pull request with its link. Without either module, nothing changes. The
    commands an upgrade writes still start as sessions.
  - **Upgrade impact:** overwrite for the plugin; committed install:
    `.claude/skills/{wrap-up,implement,spec-workflow,open-pr}/` and, with `parallel-agents`,
    `.claude/skills/dispatch/` and `docs/PARALLEL-AGENTS.md`. Merge for `AGENTS.md` (the parenthesis in "Report what you find
    along the way"), `specs/README.md` (§ Found along the way: the improvement and "Anything else"
    rows, the follow-ups paragraph, and the new paragraph on filing an issue), and
    `docs/TRACKER-INTEGRATION.md` (the *Repository issues* row in § The pipeline).
- **Joining a project says what to run when trusting the folder didn't download the plugin**
  ([#80](https://github.com/aplyca/AgenticDevelopmentFramework/issues/80)).
  - **What:** the README, the plugin's README, `docs/SETUP.md`, and the skeleton's `DEV-SETUP.md`
    said a teammate needs no install step: trusting the folder downloads the plugins the project
    turns on. On a machine with an older copy of the `aplyca` marketplace — Claude Code keeps one for
    every project — it didn't, and nothing named the fix. Each now gives the commands, from the
    project's folder: `claude plugin marketplace update aplyca`, then
    `claude plugin install <plugin>@aplyca --scope project` for each plugin the settings turn on.
    `DEV-SETUP.md` drops "Don't install it yourself" and keeps the rule against user scope; the
    README names the command that removes a leftover `aplyca-adf@aplyca`. A static check holds the
    commands in the README's joining note and in `DEV-SETUP.md`.
  - **Upgrade impact:** merge for `docs/getting-started/DEV-SETUP.md` (§ AI-assisted development:
    the "Claude Code usually needs no install step" paragraph and the new commands after it). No
    other project file changes.
- **A pull request turns ready once CI goes green under the desktop app's Auto-fix**
  ([#150](https://github.com/aplyca/AgenticDevelopmentFramework/issues/150)).
  - **What:** the Claude desktop app's Auto-fix tells the agent not to poll CI, and wakes it for a
    failing check, never a green one. Agents skipped `/adf:open-pr`'s background watch, so a pull
    request whose CI was still running at the end of the turn stayed a draft: nothing brought the
    agent back to mark it ready, request the reviewers, stop the environment, move the task, or post
    the review update. Step 8 now says the watch runs even when the host watches the pull request,
    and starts again after a fix; a turn that ends before the watch exits says the pull request
    stays a draft until then (step 10), never that it turns ready on its own. A rationalization
    names the case.
  - **Upgrade impact:** overwrite for the plugin; committed install: `.claude/skills/open-pr/`.
- **Adopting projects report the framework's problems as issues, with nothing that names them** (decision
  [0080](docs/decisions/0080-framework-feedback-from-adopting-projects.md),
  [#152](https://github.com/aplyca/AgenticDevelopmentFramework/issues/152)).
  - **What:** a new skill, `/adf:framework-feedback` (`/framework-feedback` in a committed install),
    drafts a problem report or an idea for the framework in its own terms and files it in the
    repository the project's marketplace source names, with `gh` or `glab`, so a fork's projects
    report to the fork. Its script, `check_report.py`, blocks the draft while it names the project's
    remotes, folder, name, git user, branches, or local hosts, or has an email address, a home path,
    or a link to another repository; the skill searches existing issues first, shows the full text,
    and posts only on the developer's yes. A security problem goes to the private route instead.
    `specs/README.md` § Found along the way gains a row, and `AGENTS.md`'s line on findings a clause:
    a problem in the framework itself is offered to `/framework-feedback`.
  - **Upgrade impact:** additive for the plugin; committed install: `.claude/skills/framework-feedback/`
    (additive). Merge for `AGENTS.md` (the clause in "Report what you find along the way") and
    `specs/README.md` (the new row in § Found along the way).
- **An answer in the main checkout closes up there**
  ([#151](https://github.com/aplyca/AgenticDevelopmentFramework/issues/151), decision
  [0081](docs/decisions/0081-answers-in-the-main-checkout-close-up-there.md)).
  - **What:** with the parallel-agents module, `/adf:wrap-up` stopped at step 1 for any session in
    the main checkout, wording left over from the dispatcher hub. A read-only answer, which stays
    there, never got its check for leftovers, the delivered update for a tracker task, or its
    archive. Step 1 now closes such a session up as an answer. It skips the pull request's read,
    the base update, and both branch deletions, and never switches, pulls, or deletes the branch
    checked out there. Only what this session made counts as left over and is stopped; anything
    else in the shared checkout is named once and left. Two rationalizations, the red flag that
    named the hub, and a Verification line match, and the parallel-agents guide says how an answer
    ends there.
  - **Upgrade impact:** overwrite for the plugin; committed install: `.claude/skills/wrap-up/`, and
    with the parallel-agents module, its guide in `docs/`.
- **With the `docker` module, the modules stop assuming tools installed on the host**
  ([#149](https://github.com/aplyca/AgenticDevelopmentFramework/issues/149), first part).
  - **What:** dev-env's C10 already keeps an agent's tests, linters, and package manager off the
    host in Docker mode, but several modules still pointed at the host.
    - **`unit` and `e2e`:** with the docker module's `Bash(make *)` in the settings, their installers
      leave out the commands that run tests on the host (`npm test`, `npm run test:*`,
      `npx --no-install vitest run`, `npm --prefix e2e test`), and a rerun takes out the ones an
      earlier install added: `make test` and `make e2e` run them in either local mode, and a host
      command now prompts instead of running silently on the host. `/adf:adopt` runs the docker
      module's installer first. The unit specification's F3 names `make test t=<file>`.
    - **`parallel-agents`:** `worktree.conf` and the guide say that with the docker module
      `SETUP_CMD` is empty or a make task (`make build`), never a host install; `--setup-only` is
      "what the git hooks and tests need", no longer "host dependencies". The guide's § Shared
      services adds that a shared service mounting files from a checkout starts from the main
      checkout: started from a worktree, it serves an empty folder once that worktree is removed.
    - **`docker`:** dev-env's W2 names `SETUP_CMD`, and `/adf-dev:dev-env worktrees` proposes it.
    - **`git-hooks`:** the docs and the `pre-push` example run the docker module's make tasks.
  - **Upgrade impact:** merge.
    - `.claude/settings.json`, with the docker module: `/adf:upgrade` reruns the unit and e2e
      installers, which take out their host test commands; list them under Permission changes. To
      keep one, add it back after the upgrade.
    - `ops/agent/worktree.conf`: with the docker module, replace a host install in `SETUP_CMD`
      (`npm ci`) with nothing or `make build`.
    - `.githooks/pre-push`: with the docker module, point `FAST_CHECKS` at the make tasks.
    - Overwrite for the plugins; committed install: `ops/agent/worktree-new.sh`,
      `.claude/skills/dev-env/`, `.claude/skills/unit/`, `.claude/skills/adopt/`, and
      `docs/PARALLEL-AGENTS.md`.
- **A task's worktree sits under `.claude/worktrees/`, never beside the main checkout**
  ([#153](https://github.com/aplyca/AgenticDevelopmentFramework/issues/153), decision
  [0083](docs/decisions/0083-task-worktrees-under-claude-worktrees.md)).
  - **What:** with the parallel-agents module, `adf-worktree-new` creates every task's worktree in the
    main checkout's `.claude/worktrees/`, named after its branch (`.claude/worktrees/feat-newsletter-signup`),
    beside Claude Code's own. `WORKTREE_PARENT` is gone, and with the folder beside the main checkout
    go the parent folder it needed, the desktop app's trust prompt for each worktree, and the
    terminal's dead end in Claude Code's own worktree: `/adf:dispatch` moves the session with
    `EnterWorktree` there too. The port lock moves to the shared git directory. A branch's worktree
    from an older release, beside the main checkout, is reused where it is, and `adf-worktree-rm`
    removes it as before. The script notes when git doesn't ignore `.claude/worktrees/`. The
    parallel-agents guide lists the three ways a tool in a nested worktree can reach the main
    checkout's files — packages and commands it lacks itself, TypeScript before 6.0's `@types`, and
    ESLint's `.eslintrc` without `root: true` — and the fix for each. A spike behind the decision
    found tools on current versions behave the same nested, and a container sees only the worktree.
  - **Upgrade impact:** overwrite for the plugin (its hooks, skills, commands, and the guide);
    committed install: `ops/agent/worktree-new.sh` and `_worktree-lib.sh`, the hooks in
    `.claude/hooks/`, `.claude/skills/` (`dispatch`, `triage`, `spec-workflow`, `wrap-up`, `adopt`,
    `upgrade`, `cost-report`, `track-time`), and with the parallel-agents module, its guide in
    `docs/`. Merge for `ops/agent/worktree.conf`: delete the `WORKTREE_PARENT` block; a value set
    there is ignored now. Check that `.gitignore` lists `.claude/worktrees/`. Worktrees already
    beside the main checkout keep working until their tasks wrap up. A project whose tools hit one of
    the three cases applies its fix (`PARALLEL-AGENTS.md` § Why the details matter).

## v2.9.0 — 2026-11-13 — GitLab alongside GitHub, fewer prompts, and lanes without a file count

A minor release ([decision 0017](docs/decisions/0017-semantic-versioning.md)): nothing stops working
until a team acts. Two behaviors change on upgrade, and both can be kept as they were (steps 1 and 3
below).

- **GitHub and GitLab alike** (0074, 0075). The pull-request hook, the skills, and the permissions
  work with `glab`, and a new `gitlab` module ships the merge request and issue templates, the
  secret scan, and the branch policy as a CI include.
- **Fewer prompts.** With the `docker` module, `docker` and `make` commands run without a prompt
  (0078), and `make run cmd='<command>'` runs any command in the app's container; only native mode
  asks (0077). A tracker update that changes nothing but the status needs no prompt, once the
  project names its tool (0076).
- **The lane depends on whether there is something to decide** (0079): no file count in the fast or
  the full lane. `/adf:implement`'s baseline runs the tests the task touches, and the agent widens
  the run when the task calls for it.
- **Instruction text audited.** Stale facts, drifted copies of a rule, and self-contradictions are
  fixed across the skills, agents, rules, and reference docs; the critical tier runs before the
  local check and on every pull request.

**Upgrading from v2.8.0:**

1. **Before you upgrade, with the `docker` module, decide which commands should still ask.** The
   upgrade removes the module's ask rules, so `make reset`, `docker compose down -v`,
   `docker system prune`, and `docker push` run without a prompt; an agent still asks in chat before
   it deletes data. To keep a prompt, keep or add that rule in `permissions.ask` after the upgrade:
   it still wins over the allow.
2. **Run `/adf:upgrade`.** One draft pull request merges the changed lines in `AGENTS.md`,
   `specs/README.md`, `.claude/settings.json` (the `glab` rules; the docker module's ask rules go,
   each listed under Permission changes for your approval), `.claude/hooks/config.sh` (the
   `APPROVE_CONTAINER_RUN`, `APPROVE_STATUS_MOVE`, and `STATUS_MOVE_FIELDS` blocks), the rules
   `claude-code.md`, `git-workflow.md`, `testing.md`, `code-quality.md`, and `deployment.md`, the
   Cursor rules, `docs/TRACKER-INTEGRATION.md`, and, with the github or gitlab module, its pull
   request template; in a committed install, it writes the release's machinery and wires the two
   new hooks.
3. **A team that wants a size limit on the fast lane** keeps its own line in `AGENTS.md` § Lanes.
4. **After the merge, by hand:** on a tracker with an MCP server, set `APPROVE_STATUS_MOVE` in
   `.claude/hooks/config.sh` to the tool that moves a task's status. With the docker module, run
   `/adf-dev:dev-env set up` to add the `run` task its audit now finds missing, and keep production
   credentials out of `.env`. On GitLab, install the `gitlab` module as its `MODULE.md` says. Where
   CI can start the stack, run `make e2e tier=critical` on every pull request.

- **No file count in the lanes** ([0079](docs/decisions/0079-no-file-count-in-the-lanes.md)) — the
  lane depends on whether there is something to decide.
  - **What:** the fast lane drops "about 3 files or fewer", and "more than ~3 files" is no longer a
    trigger for the full lane. A precise request in one layer, with no escalation trigger, is fast
    however many files it touches; the other triggers and the risk areas are unchanged. Changed in
    `AGENTS.md` § Lanes, `specs/README.md` § Lanes and its trigger table, and `/adf:spec-workflow`.
  - **Upgrade impact:** merge for `AGENTS.md` and `specs/README.md`; overwrite for the plugin. A
    team that wants a size limit keeps its own line.

- **Four open rules, decided** — the baseline run, the title length, stack-neutral review items, and
  GitLab's service jobs.
  - **What:** `/adf:implement` step 3 runs the tests the task touches for its baseline, and the
    agent widens the run (neighboring suites, a tier, the whole suite) when the task calls for it;
    the Cursor rule says the same. A pull request title is under 72 characters, like a commit
    subject (`/adf:open-pr`, `git-workflow.md`, both templates said 70). `@adf:code-reviewer`'s two
    TypeScript and SSR items name no stack. The `gitlab` module's guide and `.gitlab-ci.yml` comment
    say jobs that need services run on every merge request where the runner can start the stack,
    not on demand — what `testing.md` § Tiers already says.
  - **Upgrade impact:** overwrite for the plugins' files; merge for `git-workflow.md`, the Cursor
    rule, the two templates, and `.gitlab-ci.yml` (comments only). A project whose end-to-end job is
    `when: manual` decides whether its runner can start the stack on every merge request.

- **The critical tier, not the smoke suite alone, runs before the local check and in CI** — the
  older lines catch up with 0069.
  - **What:** `testing.md` § Tiers says `@critical` runs before the local check and on every pull
    request, and that it holds every smoke test. Four older lines still gave that place to the smoke
    suite: `testing.md`'s end-to-end section, the `e2e` specification's K3, `/adf-dev:e2e`'s CI
    step, and the `e2e` module's guide. They now say the smoke suite runs after a change to shared
    code, configuration, or the stack, and inside the critical tier; the CI job to propose is
    `make e2e tier=critical`.
  - **Where:** `skeleton/.claude/rules/testing.md`; `plugins/adf-dev/skills/e2e/`
    (`SPECIFICATION.md`, `SKILL.md`); `modules/e2e/MODULE.md`.

  **Upgrade impact:**
  - **Behavior on upgrade:** `/adf-dev:e2e set up` proposes `make e2e tier=critical` for CI, where
    it proposed `make smoke`. A project whose CI runs `make smoke` keeps working; widen it when the
    suite has `@critical` tests.
  - **Overwrite:** `.claude/rules/testing.md`; committed install: `.claude/skills/e2e/`; packaged,
    it comes with `adf-dev`.

- **Stale copies and contradictions fixed in the agents, the rules, and the reference docs** — from
  a prompt audit of the files the two skill audits didn't cover.
  - **What:**
    - **`AGENTS.md`** loses two bullets that changed nothing ("Research before acting",
      "Right-size responses") and a leftover sentence in the careful lane; the push rule is stated
      once, in § Delivery rules.
    - **`testing.md`:** a third party's service is what tests never rely on — the checkout's own
      database is not external; a test file is a module or flow and a feature suite is their folder
      (0069); the generic § Test structure and § What to test go.
    - **`claude-code.md`** says `make` runs without a prompt with the docker module, not always.
      **`git-workflow.md` and `code-quality.md`** no longer say "don't commit generated files":
      lockfiles are generated, and committed.
    - **Agents:** `@adf:spec-writer` knows the usage guide (0073), the light change request, the
      status a full one sets, and roles in place of names (0050); `@adf:test-runner` runs the tests
      it wrote, by name (0069); `@adf:code-reviewer` is told it can't run git and reviews what its
      caller hands it, checks Analytics and Localization, and says "before the push".
    - **Reference docs:** the cost model no longer prices Sonnet at "about twice Haiku" or says
      compaction needs no hand; the parallel-agents guide matches its own section on app-created
      worktrees; the memory strategy's links resolve in a packaged install.
  - **Where:** `skeleton/AGENTS.md`; `skeleton/.claude/rules/` (`testing.md`, `claude-code.md`,
    `git-workflow.md`, `code-quality.md`); `plugins/adf/agents/` (`spec-writer.md`,
    `test-runner.md`, `code-reviewer.md`); `plugins/adf/docs/` (`COST-MODEL.md`,
    `PARALLEL-AGENTS.md`, `MEMORY-STRATEGY.md`, `MCP-INTEGRATION.md`).

  **Upgrade impact:**
  - **Behavior on upgrade:** `@adf:test-runner` runs fewer tests per call; nothing else changes a
    rule.
  - **Overwrite:** committed install: the three agents under `.claude/agents/`, the four reference
    docs, and the universal rules `testing.md`, `git-workflow.md`, and `code-quality.md`; packaged,
    the agents and docs come with the plugin.
  - **Merge:** `AGENTS.md` — remove the two bullets under § Working economically and the last
    sentence of the careful lane; `.claude/rules/claude-code.md` § Commands that run without a
    prompt — the first bullet's opening.

- **Stale facts outside the skills** — seen in passing during the prompt audits.
  - **What:**
    - **`/adf:cost-report` prices Fable 5.2 and Mythos 5.2** at $8 / $40, cache reads $0.20. They
      had no row, so such a session was priced at the generic Fable rate ($10 / $50, cache reads
      $1.00). The cost model's Fable line and the skill's cache-read sentence say the same.
    - **The cost model lists `/adf:cost-report` as Sonnet, in a fork,** as the skill has pinned it
      since 0055; it shared a "Session model" row with `/adf:track-time`.
    - **`deployment.md`'s command surface names `stop` and `run`,** which the local environment
      specification (C3) requires in every mode.
    - **"About 50 fewer files"** leaves `README.md` and the plugin's README, as it left
      `/adf:adopt`: a committed install writes 68 today.
  - **Where:** `plugins/adf/skills/cost-report/` (`session_cost.py`, `SKILL.md`);
    `plugins/adf/docs/COST-MODEL.md`; `skeleton/.claude/rules/deployment.md`; `README.md`,
    `plugins/adf/README.md`.

  **Upgrade impact:**
  - **Behavior on upgrade:** `/adf:cost-report` shows a lower estimate for Fable 5.2 sessions.
  - **Overwrite:** committed install: `docs/COST-MODEL.md`; packaged, it comes with the plugin, as
    `/adf:cost-report` does in either install.
  - **Merge:** `.claude/rules/deployment.md` § Command surface — the task list gains `stop` and
    `run` (`cmd=`).

- **Stale copies and self-contradictions fixed across the other skills** — from a prompt audit of
  the 25 skills the first audit didn't cover. Each copy now says what its source already says.
  - **What:**
    - **Test runs (0069):** `/adf:refactor` runs the covering tests, not the whole suite, before and
      after each step; `/adf:write-tests` runs one end-to-end test by name, proves a test that
      passes first by breaking the behavior, and commits a bug's regression test with its fix.
    - **Who acts (0047, 0070, 0072, 0073, 0076):** `/adf:spec-workflow`'s table says the status and
      the outcome updates go out on their own; `/adf:implement`'s closing sections match its steps
      on change-surface growth and on the push; `/adf:commit` names `/adf:review` in every lane;
      `/adf:orchestrate` names the one approval gate and lists `pre-gate` in its hint.
    - **Phase 1:** `/adf:write-plan` and `/adf:write-docs` count the usage guide's draft; architecture
      sketches leave `/adf:write-docs`'s list, as its own red flag says.
    - **The local environment:** `/adf-dev:dev-env` and its specification drop the removed band
      (0060), say only the developer changes the mode (M10), and let a task marked "for people" wait
      for input (C9).
    - **Facts:** `/adf-dev:unit`'s specification names section `U` and `vitest`; `/adf-dev:e2e`'s
      names `e2e/tests/<suite>/`, `suite=<name>`, and the spec's Testing section;
      `/adf-connect:connect` says which `gh` writes prompt; `/adf:end-user-docs` says "audiences".
    - **Four the maintainer decided:** `/adf:end-user-docs` and `/adf-connect:connect` say a tracker
      write goes through the tool's own prompt, with the status-only move as the one exception,
      where they said every such write waits for a yes (0073, 0076); `dev-env`'s C9 names the
      second prompting case C10 already had, a project's own task that runs a command on the
      host, and decision 0078 and the docker module's guide say so too; `/adf:dispatch`'s red flag and checklist allow a command that hands itself over with
      its branch; `/adf:debug`'s checklist allows the plain-cause shortcut its intro gives.
    - **Smaller:** `/adf:spec-drift`'s example is a true DRIFT; `/adf:cost-report` no longer sends
      the agent to the cost model first; `/adf:evaluate` loses its example invocations, a canned
      closing line, and three generic research bullets; `/adf:review`'s clean-result row no longer
      asks for a finding.
  - **Where:** 19 skill and specification files under `plugins/adf/skills/`,
    `plugins/adf-dev/skills/`, and `plugins/adf-connect/skills/`; `plugins/adf/workflows/deep-drift-sweep.js`
    (generated); `modules/docker/MODULE.md`; decision 0078.

  **Upgrade impact:**
  - **Behavior on upgrade:** agents run fewer whole-suite test runs in `/adf:refactor` and
    `/adf:write-tests`; nothing else changes a rule.
  - **Overwrite:** committed install: the skills above under `.claude/skills/` and
    `.claude/workflows/deep-drift-sweep.js`, as `/adf:upgrade` writes them; packaged, they come with
    the plugins.

- **Two rule copies catch up with their source** — found by scanning the instruction files for
  sentences repeated across them.
  - **What:**
    - **Docker prompts:** `/adf:upgrade`'s module list and `docs/SETUP.md` still said "destructive
      docker commands ask first". Both now say docker and make commands run without a prompt, as
      `/adf:adopt` and decision 0078 do.
    - **The status move:** `/adf:triage`, `/adf:open-pr`, and `/adf:wrap-up` carry the status rules
      in their own step and said only "the status alone". They now say what
      `/adf:stakeholder-update`'s rules say (0076): in a call of its own, since any other field in
      the same call brings the permission prompt back.
  - **Where:** `plugins/adf/skills/` — `upgrade/SKILL.md`, `triage/SKILL.md`, `open-pr/SKILL.md`,
    `wrap-up/SKILL.md`; `docs/SETUP.md`.

  **Upgrade impact:**
  - **Behavior on upgrade:** none where the status move already goes alone; where an agent sent
    another field with it, the move stops prompting once it doesn't.
  - **Overwrite:** committed install: `.claude/skills/triage/SKILL.md`,
    `.claude/skills/open-pr/SKILL.md`, and `.claude/skills/wrap-up/SKILL.md`, as `/adf:upgrade`
    writes them; packaged, they come with the plugin. `/adf:upgrade` comes with the plugin in either
    install.

- **Skill text: stale facts and dead branches removed, two descriptions shortened** — from a prompt
  audit of the six longest skills. No rule changes.
  - **What:**
    - **`/adf:adopt`** drops "about 50 fewer files" for the packaged install (a committed install
      writes 68 today) and three branches for a framework with no release yet.
    - **`/adf:upgrade` and `/adf:adopt`** drop "on a release that carries…" conditions, which always
      hold since an upgrade targets the newest release, and two "From vX.Y.Z" openers.
      `/adf:upgrade` points at `docs/UPGRADING.md` for the rationale instead of telling the agent to
      read it.
    - **`/adf:open-pr` and `/adf:stakeholder-update`** have shorter descriptions — what the skill
      does and when to use it. The posting rules and the pull request's contents stay in the body.
    - **`/adf:open-pr`'s closing principle** matches its steps: once the pull request is ready, the
      reviewer request, the task's status move, and the review update need no yes in chat (0070,
      0073, 0076). It still said every outward action but the draft and ready waits for a person.
    - An issue number left `/adf:upgrade` and `/adf:wrap-up`'s follow-ups file, a past-tense aside
      left `/adf:stakeholder-update`, and a doubled word left `/adf:adopt`.
  - **Where:** `plugins/adf/skills/` — `adopt/SKILL.md`, `upgrade/SKILL.md`, `open-pr/SKILL.md`,
    `stakeholder-update/SKILL.md`, `wrap-up/follow-ups.md`.

  **Upgrade impact:**
  - **Behavior on upgrade:** none intended; the two shorter descriptions are what Claude Code reads
    to decide when to offer those skills.
  - **Overwrite:** committed install: `.claude/skills/open-pr/SKILL.md`,
    `.claude/skills/stakeholder-update/SKILL.md`, and `.claude/skills/wrap-up/follow-ups.md`, as
    `/adf:upgrade` writes them; packaged, they come with the plugin. `/adf:adopt` and `/adf:upgrade`
    come with the plugin in either install.

- **Docker and make commands run without a prompt — the docker module asks before none**
  ([decision 0078](docs/decisions/0078-docker-and-make-run-without-a-prompt.md), amending 0038,
  0032, and 0077).
  - **What:**
    - **The docker module adds no ask rule.** It allowed `docker *` and `make *` and asked by name
      before 18 exceptions: what deletes data (`compose down -v`, `rm`, `rmi`, `prune`,
      `make reset`), `docker push`, and what prints secrets (`docker inspect`, a bare
      `compose config`, an `exec` that names `env`). All of them now run without a prompt.
    - **The one prompt left is `make run` in native mode,** which the approve-container-run hook
      asks (0077). The hook no longer asks about a command that names `env` or a `.env` file.
    - **The developer's yes in chat still comes first** before anything that deletes data:
      `/adf-dev:dev-env` and the specification (C9, C12) say so, and that no prompt backs it.
    - **A project task that deletes data** is named in `DEV-SETUP.md` instead of getting an ask
      rule.
    - **The mode denies stay:** an agent still can't set `DEV_MODE` or `SERVICES`, or edit `.env`.
  - **Where:** `modules/docker/` (`settings-fragment.json`, `install.sh`, `MODULE.md`);
    `plugins/adf-dev/skills/dev-env/` (`SPECIFICATION.md`, `SKILL.md`);
    `plugins/adf/hooks/approve-container-run.sh`, `README.md`;
    `plugins/adf/skills/upgrade/SKILL.md`, `adopt/SKILL.md`; `skeleton/.claude/hooks/config.sh`;
    `scripts/migrations/v2.9.0/02-docker-asks.py`; `README.md`, `modules/README.md`,
    onboarding; the hook, module, and upgrade tests and the static checks.

  **Upgrade impact:**
  - **Behavior on upgrade:** with the `docker` module, once the rules are removed: no `docker` or
    `make` command prompts. That includes `make reset` and `docker compose down -v`, which delete
    this stack's data; `docker system prune`, `docker rm`, and `docker volume rm`, which reach
    other projects on the machine; `docker push`; and commands that print a resolved secret. An
    agent still asks in chat before it deletes data. Without the module, none.
  - **Overwrite:** committed install: `.claude/hooks/approve-container-run.sh` and
    `.claude/skills/dev-env/`, as `/adf:upgrade` writes them; packaged, they come with the plugins.
  - **Merge:** in `.claude/hooks/config.sh`, the comment above `APPROVE_CONTAINER_RUN`.
  - **Migration:** scripted — `scripts/migrations/v2.9.0/02-docker-asks.py` removes from
    `permissions.ask` the rules the docker module added, by their exact text, and leaves a rule the
    project wrote; the upgrade report lists each under Permission changes, for the developer's
    approval. By hand: a team that wants a prompt for one of them — `Bash(make *reset*)`,
    `Bash(docker * prune *)` — keeps or adds that rule, which still wins over the allow.

- **In Docker mode `make run` needs no prompt — the container is the boundary**
  ([decision 0077](docs/decisions/0077-the-container-is-the-boundary-for-make-run.md), amending
  0038 and 0032).
  - **What:**
    - **`make run cmd='<command>'` runs any command in the app's container without a prompt** in a
      checkout whose mode is Docker: tests, linters, the package manager, a one-off script. In
      native mode, where it runs on the host, it still asks.
    - **A new hook, `approve-container-run.sh`, decides it.** A rule can't read the mode, and an
      ask rule wins over a hook's approval. The hook approves the call written on its own when the
      mode is Docker, the `run` task in `ops/docker/Makefile` hands `"$$cmd"` to Compose as one
      argument, and the value holds nothing the host's shell or `make` would expand. It asks before
      any other `make … run`, and leaves a call followed by a pipe to the permission rules.
    - **The docker module no longer adds `Bash(make run *)` to `permissions.ask`.**
    - **`run` is a task every mode defines** (the specification's C3), and the templates gain it in
      both mode files. C9 and C10 are rewritten; C10 says what the container bounds — the host
      outside the checkout — and what it doesn't: the checkout, the stack's local data, the
      credentials in `.env`, the network. New D5: the app's service mounts nothing of the host but
      the checkout.
    - **`/adf-dev:dev-env`** says that in Docker mode commands run through a named task or
      `make run`, never on the host, and audits the `run` task and D5.
    - **`APPROVE_CONTAINER_RUN="1"`** in `.claude/hooks/config.sh`; empty asks in every mode.
    - **The Claude Code rule names the task:** § Commands that run without a prompt lists
      `make run cmd='<command>'` for what no task covers, in its "Use the project's tasks" bullet.
  - **Where:** `plugins/adf/hooks/` (new `approve-container-run.sh`; `_lib.sh`, `hooks.json`,
    `README.md`); `plugins/adf-dev/skills/dev-env/` (`SPECIFICATION.md`, `SKILL.md`,
    `templates/compose.yaml`, `templates/ops/docker/Makefile`, `templates/ops/native/Makefile`);
    `modules/docker/` (`settings-fragment.json`, `install.sh`, `MODULE.md`);
    `skeleton/.claude/hooks/config.sh`, `skeleton/.claude/settings.json`,
    `skeleton/.claude/rules/claude-code.md`;
    `scripts/migrations/v2.9.0/01-make-run-by-mode.py`; onboarding; the hook, module, and
    upgrade tests and the static checks.

  **Upgrade impact:**
  - **Behavior on upgrade:** with the `docker` module, once the ask rule is removed: `make run`
    stops asking in Docker mode when the project's `run` task has the specification's form, and
    keeps asking in native mode and for a `run` task of any other form. A command in the container
    can read `.env` and reach the stack's data: keep production credentials out of `.env`. Without
    the module, none.
  - **Overwrite:** committed install: `.claude/hooks/` — the new `approve-container-run.sh`, and
    `_lib.sh` — and `.claude/skills/dev-env/`, as `/adf:upgrade` writes them; packaged, they come
    with the plugins, wiring included.
  - **Merge:** committed install: the `hooks` block of `.claude/settings.json` —
    `approve-container-run.sh` on `Bash`. `.claude/rules/claude-code.md` § Commands that run
    without a prompt — the "Use the project's tasks" bullet.
  - **Additive:** in `.claude/hooks/config.sh`, the `APPROVE_CONTAINER_RUN` block.
  - **Migration:** scripted — `scripts/migrations/v2.9.0/01-make-run-by-mode.py` removes
    `Bash(make run *)` from `permissions.ask` in a project with the `docker` module, once the hook
    is there (a committed install's settings must wire it); the upgrade report lists it under
    Permission changes, for the developer's approval. By hand, after it: run
    `/adf-dev:dev-env set up`, which audits the stack — add or fix the `run` task in both mode
    files (C3, C10), and check what the app's service mounts (D5). A project that doesn't want
    commands in the container without a prompt sets `APPROVE_CONTAINER_RUN=""`.

- **A tracker update that changes only the status needs no prompt**
  ([decision 0076](docs/decisions/0076-a-status-only-tracker-update-needs-no-prompt.md), amending
  0059 and 0073).
  - **What:**
    - **A new hook, `approve-status-move.sh`,** approves a call to the tracker tool
      `APPROVE_STATUS_MOVE` names when it carries nothing but the fields in `STATUS_MOVE_FIELDS` —
      the task's identifier and its status. The three status moves an agent makes on its own — in
      progress, in review, delivered — prompted each time on a tracker with an MCP server, though
      the process says they need no yes; on GitHub and GitLab issues they never did.
    - **Every other call still prompts:** a comment or any other post, and an update that also
      touches an assignee, a date, or the description. The hook approves or stays silent; it never
      blocks.
    - **Off until the project names its tool.** The skeleton ships `APPROVE_STATUS_MOVE=""`. The
      `clickup` module's guide gives its value, and no longer suggests allowing the whole update
      tool in `settings.local.json`.
    - **`/adf:stakeholder-update`'s status rules** say to send the status alone, in a call of its own.
  - **Where:** `plugins/adf/hooks/` (new `approve-status-move.sh`, `tool-input-keys.jq`,
    `tool-input-keys.py`; `_lib.sh`, `hooks.json`, `README.md`);
    `plugins/adf/skills/stakeholder-update/status.md`, `plugins/adf/skills/adopt/SKILL.md`;
    `skeleton/.claude/hooks/config.sh`, `skeleton/.claude/settings.json`,
    `skeleton/docs/TRACKER-INTEGRATION.md`; `modules/clickup/MODULE.md`; onboarding; the hook tests
    and the static checks.

  **Upgrade impact:**
  - **Behavior on upgrade:** none until the project sets `APPROVE_STATUS_MOVE`.
  - **Overwrite:** committed install: `.claude/hooks/` — the new `approve-status-move.sh`,
    `tool-input-keys.jq`, and `tool-input-keys.py`, and `_lib.sh` — and
    `.claude/skills/stakeholder-update/status.md`, as `/adf:upgrade` writes them; packaged, they
    come with the plugin, wiring included.
  - **Merge:** committed install: the `hooks` block of `.claude/settings.json` —
    `approve-status-move.sh` on `mcp__.*`. `docs/TRACKER-INTEGRATION.md` § Permissions — the
    paragraph on the status move.
  - **Additive:** in `.claude/hooks/config.sh`, the `APPROVE_STATUS_MOVE` and `STATUS_MOVE_FIELDS`
    block.
  - **Migration:** by hand — set `APPROVE_STATUS_MOVE` to the tool that moves a task's status: with
    the `clickup` module, `"mcp__clickup__clickup_update_task"`. Then move one task: if it still
    prompts, the call carries a field `STATUS_MOVE_FIELDS` doesn't list — add the task identifier's
    name there. A developer who allowed the whole update tool in `.claude/settings.local.json` can
    remove that rule, so assignee and date edits ask again.

- **The `gitlab` module — the `github` module's harness for GitLab**
  ([decision 0075](docs/decisions/0075-the-gitlab-module.md), extending 0009 and 0074).
  - **What:**
    - **A merge request template,** `.gitlab/merge_request_templates/Default.md`: the pull request
      template's sections, `adf:` markers, and checklists, in GitLab's words — a requester's issue
      is `Related to #N`. `/adf:open-pr` already fills it on GitLab; now a module ships it.
    - **Issue templates:** `Default.md` starts every new issue with the redirect of business
      requirements to the tracker (GitLab has no contact links), and `Bug.md` carries the bug form's
      sections and `/label ~bug`.
    - **The gates as one CI include the framework owns,** `.gitlab/ci/adf.yml`: `secret-scan`
      (gitleaks over only the merge request's commits; it fails the job on a finding, on every
      tier) and `branch-policy` (fails a merge request that targets the wrong branch, with the
      `glab` command that fixes it in the log). Both run in merge request pipelines only.
    - **A `.gitlab-ci.yml`** with the include, the branch model's `ADF_` variables, and GitLab's
      `workflow:` rules, so a merge request's pipeline runs the gates and the project's jobs
      together. A project with its own merges the three blocks.
    - **`/adf:adopt` and `/adf:upgrade` offer it** when the repository is on GitLab. A static check
      keeps the two templates' sections and markers the same, and the module tests run the branch
      policy's script against both branch models.
  - **Where:** `modules/gitlab/`; `plugins/adf/skills/adopt/`, `upgrade/`, `open-pr/gitlab.md`;
    `scripts/upgrade-buckets.json`; `README.md`, `modules/README.md`, `docs/SETUP.md`,
    `docs/UPGRADING.md`, `docs/ONBOARDING.md`; the static checks and module tests.

  **Upgrade impact:**
  - **Additive:** the `gitlab` module, offered by `/adf:upgrade` on a GitLab repository — install it
    as its `MODULE.md` § Install says, and merge the three blocks into an existing `.gitlab-ci.yml`
    by hand.
    From then on `.gitlab/ci/adf.yml` is overwritten and the templates, `.gitlab-ci.yml`, and
    `.gitleaks.toml` merge.
  - **Overwrite:** packaged, the skills come with the plugin. Committed install: `.claude/skills/`
    `adopt/`, `upgrade/`, `open-pr/`, as `/adf:upgrade` writes them.
  - **Migration:** none.

- **GitHub and GitLab alike — the rest of the framework works on GitLab too**
  ([decision 0074](docs/decisions/0074-github-and-gitlab-alike.md), amending 0038 and 0072).
  - **What:**
    - **The `pr-state.sh` hook asks `glab` on GitLab.** `glab` first when `origin`'s URL names
      GitLab, `gh` first otherwise, and the other when the first can't answer — a self-managed
      GitLab whose host name doesn't say so. A session on GitLab now hears once that its merge
      request (`!<n>`) merged or closed. Without `gh` or `glab` it does nothing, as before.
    - **Every skill's `gh` command has its `glab` one:** `/adf:wrap-up` (the merge request's state,
      head, and description), `/adf:track-time` (its discussions, approvals included),
      `/adf:end-user-docs` (merged or not), and `/adf:context-audit` (protected branches and the
      pipeline-must-succeed setting). `/adf:open-pr`'s `gitlab.md` adds GitLab's description
      template, `.gitlab/merge_request_templates/Default.md`.
    - **The skeleton's settings ship the `glab` rules beside the `gh` ones.** `glab` runs without a
      prompt except merging (`mr merge`, `mr accept`), approving or revoking an approval, releases,
      `repo delete`, CI/CD variables and secure files, `auth` and `token`, and `glab api` writes.
      `/adf:adopt` no longer adds them by hand. `docs/TRACKER-INTEGRATION.md`'s "who is signed in"
      on GitLab is `glab api user`, which needs no prompt.
    - **A static check keeps the hosts in step:** a skill, agent, workflow, hook, or skeleton file
      that names a `gh` command must name a `glab` one too.
  - **Where:** `plugins/adf/hooks/pr-state.sh` and `README.md`; `plugins/adf/skills/` `wrap-up/`,
    `track-time/`, `end-user-docs/`, `context-audit/`, `open-pr/gitlab.md`, `adopt/`;
    `skeleton/.claude/settings.json`, `.claude/rules/claude-code.md`, `.claude/hooks/config.sh`
    (a comment), `docs/TRACKER-INTEGRATION.md`; `docs/SETUP.md`, `docs/ONBOARDING.md`; the hook
    tests and static checks.

  **Upgrade impact:**
  - **Overwrite:** packaged, the hook and skills come with the plugin. Committed install:
    `.claude/hooks/pr-state.sh` and `.claude/skills/` `wrap-up/`, `track-time/`, `end-user-docs/`,
    `context-audit/`, `open-pr/`, `adopt/`, as `/adf:upgrade` writes them. `.claude/rules/claude-code.md`.
  - **Merge:** `.claude/settings.json` — `Bash(glab *)` in `permissions.allow` and the `glab` rules
    in `permissions.ask`, placed away from the lists' ends so they merge beside your own rules. A
    GitLab project that added them by hand at adoption keeps one copy of each: the upgrade drops a
    duplicate `allow` rule, not an `ask` one. `docs/TRACKER-INTEGRATION.md` § Issues as the
    tracker — the "who is signed in" row. `.claude/hooks/config.sh` — the `PR_STATE` comment only;
    the value is unchanged.
  - **Migration:** none.

## v2.8.0 — 2026-11-12 — A tested pull request, a ticket for stakeholders, and smaller test runs

A minor release ([decision 0017](docs/decisions/0017-semantic-versioning.md)): nothing stops working
until a team acts. Two behaviors change on upgrade, and both can be kept as they were (steps 1 and 3
below).

- **Agents implement and review; humans decide** (0070, 0072). Once its own tests, review, local
  check, preview, and CI pass, the agent marks its pull request ready and requests the project's
  **Reviewers**. People review, accept, and merge. `/adf:open-pr` works on GitLab merge requests too.
- **The agent stops the local environment once its pull request is ready** (0071), keeping its
  containers and data: a stop, never a down.
- **The ticket is for stakeholders, the pull request for the developer** (0073). The task moves to
  in progress, in review, and delivered on its own; the review and delivered updates post on their
  own and carry the pull request's link; delivered means live. The pull request's *How to review and
  test* tells the reviewer where to look. A usage guide is written with the spec. GitHub and GitLab
  issues work as trackers.
- **A test run is as small as its question** (0069): the task's tests by name, the feature suite once
  per phase, the full gate once.

**Upgrading from v2.7.0:**

1. **Before you upgrade, decide who approves ticket posts.** The review and delivered updates now post
   without a yes. To keep the approval, add `- **Updates post:** on the developer's yes` to
   `docs/TRACKER-INTEGRATION.md` § Stakeholder updates.
2. **Run `/adf:upgrade`.** One draft pull request merges the changed lines in `AGENTS.md`,
   `CONTRIBUTING.md`, `.claude/settings.json` (drops `gh pr ready` from `permissions.ask`),
   `.claude/rules/git-workflow.md`, `.claude/rules/claude-code.md`, `.claude/rules/testing.md`, the
   Cursor rules, `specs/README.md`, the spec, plan, and tasks templates, `docs/TRACKER-INTEGRATION.md`,
   `docs/getting-started/DEV-SETUP.md`, and, with the github module, `.github/pull_request_template.md`;
   in a committed install, it writes the release's machinery.
3. **A team that wants a person to mark every pull request ready** says so in `AGENTS.md` § Delivery
   rules and keeps `gh pr ready` in `permissions.ask`.
4. **After the merge, by hand:** fill in `CONTRIBUTING.md`'s **Reviewers** line; set **Live when** in
   `docs/TRACKER-INTEGRATION.md`, and move "delivered" off any pre-release status; on GitHub or
   GitLab issues, name and create the in-progress and in-review labels. With the docker module, run
   `/adf-dev:dev-env` to add the `stop` target its audit now finds missing.

- **The ticket is for stakeholders, the pull request for the developer — and GitHub and GitLab
  issues are trackers too**
  ([decision 0073](docs/decisions/0073-the-ticket-for-stakeholders-the-pull-request-for-the-developer.md),
  amending 0053, 0059, 0063, 0064, and 0072).
  - **What:**
    - **The principle.** The tracker task — a ClickUp task, a GitHub or GitLab issue — is for
      business communication with stakeholders; the pull request is for technical communication
      with the developer. Neither carries the other's text.
    - **The review and delivered updates post on their own,** verified, read back, and shown in
      the agent's report. They were drafts that waited for a yes, which left tickets with no
      outcome and no pull request link. Still a draft for the developer's yes: the started message,
      an answer-only task's answer, and any message that asks the requester for something — a
      question, an action, a decision, an assignment. Questions that come with an outcome are a
      second message. **Updates post: on the developer's yes** in `docs/TRACKER-INTEGRATION.md`
      keeps every message a draft.
    - **The review instructions live in the pull request's description.** *How to verify* is now
      *How to review and test* — where (the preview), the steps and what to expect, what to look at,
      the tests — rebuilt with *Verified / not verified* just before `/adf:open-pr` marks the pull
      request ready. The chat report points there. The section's marker is unchanged.
    - **Delivered means live, not merged.** A new **Live when** setting says which. Merged but not
      live, `/adf:wrap-up` posts nothing and moves nothing, and says once that the delivered step
      waits; `/adf:stakeholder-update delivered` runs it then. Quality control, acceptance testing,
      and release statuses are the developer's: the agent never moves a task to or from them.
    - **The usage guide is written with the spec** — *Documentation › Usage guide*, required for a
      tracker task or marked Not applicable — approved at the gate, posted on the task as a draft
      before the build, and brought up to date once the change is live
      (`/adf:stakeholder-update guide`).
    - **GitHub and GitLab issues.** `docs/TRACKER-INTEGRATION.md` § Issues as the tracker gives the
      `gh` and `glab` command for each action. In progress and in review are labels the project
      names; delivered closes the issue. A requester's issue is referenced (`Refs #N`), never closed
      by the merge. A missing label is a question.
    - **The session's own task needs no assignment check,** and a tracker the agent can't write to
      is said first in its report, with the status to set and the text to paste.
  - **Where:** `plugins/adf/skills/stakeholder-update/` (`SKILL.md`, `status.md`, `review.md`,
    `delivered.md`, `started.md`, `screenshots.md`, new `guide.md`); `plugins/adf/skills/`
    `open-pr/` (`SKILL.md`, `refresh.md`, `gitlab.md`), `triage/`, `wrap-up/`, `write-spec/`,
    `write-plan/`, `implement/`, `adopt/`, `upgrade/`; `plugins/adf/docs/SPEC-MODEL.md` and the
    workflows built from it; `skeleton/docs/TRACKER-INTEGRATION.md`, `skeleton/AGENTS.md`,
    `skeleton/CONTRIBUTING.md`, `skeleton/.claude/rules/git-workflow.md`, `skeleton/specs/README.md`
    and `_templates/` (`spec.md`, `plan.md`); `modules/github/files/.github/pull_request_template.md`,
    `modules/github/MODULE.md`, `modules/clickup/MODULE.md`; the README, onboarding, skills
    reference, scenarios, and examples; the static checks and the open-pr session evals.

  **Upgrade impact:**
  - **Behavior change on upgrade:** the review and delivered updates now post without a yes. To
    keep the approval, add `- **Updates post:** on the developer's yes` to
    `docs/TRACKER-INTEGRATION.md` § Stakeholder updates before upgrading.
  - **Overwrite:** committed install: `.claude/skills/stakeholder-update/` (with its new
    `guide.md`), `open-pr/`, `triage/`, `wrap-up/`, `write-spec/`, `write-plan/`, `implement/`, and
    the workflows, as `/adf:upgrade` writes them; packaged, they come with the plugin.
  - **Merge:** `docs/TRACKER-INTEGRATION.md` — § Rules for agents; § Stakeholder updates' intro and
    its new **Updates post**, **Live when**, and **Usage guide** lines, with *Status at each moment*
    naming only in progress, in review, and delivered; the new § Issues as the tracker; § The usage
    guide, which replaces the optional one. `AGENTS.md` — the "nothing leaves this machine" rule,
    § Requirements & traceability, and § Delivery rules' preview and pull request lines.
    `CONTRIBUTING.md` — § Pull requests and the note under the status words. `git-workflow.md`
    § Pull requests and outward actions. `specs/README.md`'s *Docs first* and *Deliver* rows;
    `specs/_templates/spec.md` — the new *Usage guide* subsection; `plan.md`'s documentation plan.
    `.github/pull_request_template.md` — rename *How to verify* to *How to review and test*, keep
    its `adf:how-to-verify` markers, and add the *Where* and *Look at* lines.
  - **Migration:** by hand — set **Live when** from your branching model, and move the task's "delivered"
    status off any pre-release status such as "Ready for release". On GitHub or GitLab issues, name
    the labels for in progress and in review, and create them in the repository. With the `clickup`
    module, allow `clickup_create_comment` in `.claude/settings.local.json` if the post's prompt
    isn't wanted. An open pull request keeps its *How to verify* heading; `refresh` still finds it
    by its markers.

- **Agents implement and review; humans decide — and `/adf:open-pr` works on GitLab too**
  ([decision 0072](docs/decisions/0072-agents-implement-and-review-humans-decide.md), amending
  0039, 0045, and 0070).
  - **What:**
    - **Each environment has its role.** The local environment is the agent's, to build, test, and
      review the change; the preview is the agent's to test and review it, and the developer's to
      review, approve, and merge it. `AGENTS.md`, `CONTRIBUTING.md`, the README, and onboarding say
      so.
    - **`/adf:review` runs in every lane, before the push,** reading in proportion to the lane; its
      findings are fixed first. It ran only in the full lane and for docs or CI work before.
    - **On the preview, the agent tests and reviews** — when there is one and it can reach it: the
      flow, then the changed page at a phone's width and a desktop's, its copy, the console, basic
      accessibility, and any difference from local. Read-only. A finding is fixed before ready.
    - **Ready asks a person.** Right after marking it ready, `/adf:open-pr` requests the reviewers
      the new **Reviewers** line in `CONTRIBUTING.md` names — usernames, a GitHub team, `CODEOWNERS`,
      or `none` — never the author, never on a draft; `refresh` requests a reviewer again after a fix
      that answers their review. The report sends the developer to the preview, not the local
      environment.
    - **GitHub and GitLab.** A new reference file, `open-pr/gitlab.md`, gives the `glab` command for
      every step — the draft, CI and the preview, the description, ready, reviewers — and what
      differs. `guard-git.sh` refuses a `glab mr create` without `--draft` or `--wip`. `/adf:adopt`
      names the `glab` rules to add. The rules name actions, not one host's commands.
  - **Where:** `plugins/adf/skills/open-pr/` (`SKILL.md`, `preview.md`, `refresh.md`, new
    `gitlab.md`), `plugins/adf/skills/review/SKILL.md`'s description, `plugins/adf/skills/adopt/SKILL.md`,
    `plugins/adf/hooks/guard-git.sh`; `skeleton/AGENTS.md`, `skeleton/CONTRIBUTING.md`,
    `skeleton/.claude/rules/git-workflow.md` and `claude-code.md`,
    `skeleton/.cursor/rules/implementation.mdc`, `skeleton/specs/README.md`, `skeleton/README.md`;
    `modules/github/files/.github/pull_request_template.md`; the README, onboarding, skills
    reference, and scenarios; the hook tests, static checks, and the open-pr session evals.

  **Upgrade impact:**
  - **Overwrite:** committed install: `.claude/skills/open-pr/` (with its new `gitlab.md`),
    `.claude/skills/review/`, and `.claude/hooks/guard-git.sh`, as `/adf:upgrade` writes them;
    packaged, they come with the plugin.
  - **Merge:** `AGENTS.md` — the new ground rule, § How work flows' lane line, and § Delivery rules'
    local check, preview, and pull request lines. `CONTRIBUTING.md` — the workflow's step 6 and
    § Pull requests: add the principle and the **Reviewers** line, and fill it in. `git-workflow.md`
    § Pull requests and outward actions; `claude-code.md`'s local URL line and Fast lane row;
    `.cursor/rules/implementation.mdc`; `specs/README.md`'s lanes intro, *Local check*, and
    *Deliver*; `README.md`'s step 5. With the github module, the comment above *Verified / not
    verified* in `.github/pull_request_template.md`.
  - **Fill in the Reviewers line.** Until then, the agent requests no one and its report says so.
  - **A GitLab project** adds the `glab` rules `/adf:adopt` names to `.claude/settings.json`, if it
    hasn't.

- **The agent stops the local environment once its pull request is ready, keeping its containers
  and data — and stop, pause, down, kill, and remove each mean one thing** ([decision 0071](docs/decisions/0071-stop-the-local-environment-once-ready.md),
  amending 0045 and 0032).
  - **What:**
    - **Once `/adf:open-pr` marks the pull request ready,** it stops what the session started, to
      free memory and CPU: the background commands (the dev server), and the services through the
      project's stop task — `make stop` with the docker module. Containers, volumes, data,
      dependencies, and the worktree stay, so `make up` resumes it for the next adjustment. Never
      `make down`, `make reset`, the worktree's `STOP_CMD`, or anything that removes containers,
      volumes, or data; an environment that ran before the session is left alone; a draft keeps
      its environment running.
    - **The report gives the preview's URL and the command that resumes the local environment**
      (`make up`, which prints where it runs), instead of a local URL that no longer answers. A fix
      after ready resumes it, walks the change, and stops it again.
    - **`/adf:wrap-up` still closes up after the merge** — `make down` removes the stopped
      containers; the data stays.
    - **One word for each state of the local environment** — Docker's own, in the dev-env
      specification's new C12: **stop** ends the processes and containers and keeps everything
      (`make stop`, the agent once ready); **pause** freezes them in memory (no task: it frees no
      memory); **down** removes the containers and networks and keeps the data (`make down`,
      `/adf:wrap-up` after the merge); **kill** ends them with no graceful shutdown (no task: only an
      agent's own process that ignores a stop); **remove** deletes the volumes too (`make reset`,
      and a worktree's `STOP_CMD`, only on the developer's yes). Images stay in every state.
    - **The docker module's `make stop`, in both modes:** Docker mode runs
      `docker compose --profile prod stop`; native mode stops the app's process group and the
      backing services' containers. It runs `guard` first and updates Claude Desktop's Browser.
      `make down`'s description now says it removes the containers and networks. The specification
      lists `stop` in C3, C6, C11, M6, and P8.
  - **Where:** `plugins/adf/skills/open-pr/SKILL.md` and `refresh.md`,
    `plugins/adf/skills/wrap-up/SKILL.md`; `plugins/adf-dev/skills/dev-env/` (`SPECIFICATION.md`,
    `SKILL.md`, both mode `Makefile`s, `launch-json.sh`), `modules/docker/MODULE.md`;
    `skeleton/AGENTS.md` (§ Delivery rules and § Quick reference),
    `skeleton/docs/getting-started/DEV-SETUP.md`; the README and onboarding; the module tests and
    the open-pr session evals.

  **Upgrade impact:**
  - **Overwrite:** committed install: `.claude/skills/open-pr/` and `.claude/skills/wrap-up/`, and
    with the docker module `.claude/skills/dev-env/`, as `/adf:upgrade` writes them; packaged, they
    come with the plugins.
  - **Merge:** `AGENTS.md` — § Delivery rules' local check line, and § Quick reference's dev server
    line: name the stop that keeps containers and data (`make stop` with the docker module) and the
    down that removes containers (`make down`). `docs/getting-started/DEV-SETUP.md` — the run /
    stop / down row.
  - **With the docker module:** add `stop` to `ops/docker/Makefile` and `ops/native/Makefile` —
    run `/adf-dev:dev-env`, whose audit now finds it missing (C3), or copy the two targets from the
    templates, with `stop` in each `.PHONY`. Until then, the agent ends only the background commands
    it started and says what still runs.
  - **A project without the docker module** whose services the agent starts names their stop
    command — one that removes nothing — in § Quick reference.

- **The agent marks its pull request ready once its own tests pass**
  ([decision 0070](docs/decisions/0070-the-agent-marks-its-pull-request-ready.md), amending 0005,
  0033, 0045, and 0059).
  - **What:**
    - **Ready means the agent's tests passed and a person's review is next,** not that a person has
      exercised the change. `/adf:open-pr` still opens a draft after the local check; its new step 8
      waits for CI in the background with the preview's deploy and runs `gh pr ready` — no prompt,
      no question — once the full gate passed, every acceptance criterion (or the "done when")
      worked locally and on the preview when there is one, CI is green, and nothing a criterion
      depends on is *Not verified*. Until then it stays a draft, and the one report says what holds
      it. Docs and CI work: the gate, a clean `/adf:review`, and CI.
    - **A criterion only a shared service can run is tested on the preview.** The rest is walked
      locally, the draft opens, and that criterion is walked on the preview, read-only, before ready.
      With no preview, or an environment that won't start, the push still stops.
    - **The tracker task moves to in review when the pull request is ready,** not when the draft
      opens, and the review update is drafted then. A draft the agent isn't confident about leaves
      the task in progress.
    - **The pull request stays the agent's to keep current after ready:** `refresh` no longer treats
      a ready pull request as taken over, `sync` pushes to it, and a fix the developer asks for keeps
      it ready. `refresh` marks a draft ready once the conditions hold.
    - **Review and merge stay the developer's;** the report names their next step once — test and
      review it; the merge is theirs — and requests no reviewers.
    - **`gh pr ready` leaves `permissions.ask`.** `guard-git.sh` still refuses a pull request that
      doesn't open as a draft; its message now says the agent marks it ready after its tests.
  - **Where:** `plugins/adf/skills/open-pr/` (`SKILL.md`, `preview.md`, `refresh.md`, `sync.md`),
    `plugins/adf/skills/stakeholder-update/SKILL.md`, `plugins/adf/skills/spec-workflow/SKILL.md`,
    `plugins/adf/hooks/guard-git.sh` and its `README.md`; `skeleton/.claude/settings.json`,
    `skeleton/AGENTS.md`, `skeleton/.claude/rules/git-workflow.md` and `claude-code.md`,
    `skeleton/.cursor/rules/implementation.mdc`, `skeleton/CONTRIBUTING.md`, `skeleton/README.md`,
    `skeleton/specs/README.md`, `skeleton/docs/TRACKER-INTEGRATION.md`; the README, onboarding,
    skills reference, scenarios, and newsletter examples; the static checks and the open-pr session
    evals, whose `gh` stand-in now marks a pull request ready.

  **Upgrade impact:**
  - **Overwrite:** committed install: `.claude/skills/open-pr/`, `.claude/skills/stakeholder-update/`,
    `.claude/skills/spec-workflow/`, and `.claude/hooks/guard-git.sh`, as `/adf:upgrade` writes
    them; packaged, they come with the plugin.
  - **Merge:** `.claude/settings.json` — remove `"Bash(gh pr ready)"` and `"Bash(gh pr ready *)"`
    from `permissions.ask`; the `Bash(gh *)` allow rule then covers it. `AGENTS.md` — § Core rules'
    "Nothing leaves this machine" line, step 7 of the workflow, the requester line, and § Delivery
    rules' local check, preview, and pull request lines. `.claude/rules/git-workflow.md` — § Pull
    requests and outward actions. `.claude/rules/claude-code.md` — the *Ask first* and *No prompt*
    lines. `.cursor/rules/implementation.mdc`, `CONTRIBUTING.md` (the workflow's step 6, § Pull
    requests, the "in review" status words), `README.md`, `specs/README.md` (the flow and *Deliver*),
    and `docs/TRACKER-INTEGRATION.md` (when the status moves to in review). Keep your own wording
    elsewhere.
  - **A team that wants a person to promote every pull request** says so in `AGENTS.md` § Delivery
    rules and keeps `gh pr ready` in `permissions.ask`; the agent then leaves the draft.

- **A test run is as small as its question, and each behavior is tested once at its cheapest layer**
  ([decision 0069](docs/decisions/0069-a-run-is-as-small-as-the-question.md)).
  - **What:**
    - **A strategy for every stack:** `testing.md` opens with § Strategy — test what a requirement
      needs, once; at the cheapest layer that proves it; repeat a check across variants only where
      each runs code of its own; a slow test pays its setup once; run only what the question needs,
      by tag, path, or name.
    - **Each run waits for its point** (§ Verification budget): a task runs the tests it wrote or
      changed, by name, and static checks on its changed files; a phase's end runs the touched
      feature suite once — a sanity check — plus `@smoke` when it changed shared code,
      configuration, or the stack; `@critical` before the local check; the full gate once. Before,
      the rule said "run the file", and a feature's tests in one slow end-to-end file reran after
      every task.
    - **`@smoke` no longer runs while iterating;** sanity is the phase-end run, not a tier.
    - **`/adf:implement`:** step 8 runs the task's tests by name, step 10 the feature suite at a
      phase's end. A test that passes before any code is fixed if wrong, or kept as a pin — break
      the behavior on purpose, watch it fail, restore it — with the rest of the task in the same
      commit (`refactor:` when no behavior changes). A type or compile error is never the red.
    - **`/adf:write-plan`:** the test strategy picks the cheapest layer, tests each behavior once,
      and lists a layer the project lacks as a risk at the gate. The verification checklist names
      the commands for one test by name, a feature suite, and the full gate.
    - **`tasks.md`'s checklist** reads "the full gate, once before delivery", not "each checkpoint",
      with a line for what runs while iterating.
  - **Where:** `skeleton/.claude/rules/testing.md`, `skeleton/.cursor/rules/testing.mdc` and
    `implementation.mdc`, `skeleton/specs/_templates/tasks.md` and `plan.md`,
    `plugins/adf/skills/implement/SKILL.md`, `plugins/adf/skills/write-plan/SKILL.md`, the `unit` and
    `e2e` specifications (`T1`, `F3`, `F4`) and `modules/unit/MODULE.md`, the newsletter examples.

  **Upgrade impact:**
  - **Overwrite:** committed install: `.claude/skills/implement/` and `.claude/skills/write-plan/`,
    as `/adf:upgrade` writes them, and with the `unit` and `e2e` modules `.claude/skills/unit/` and
    `.claude/skills/e2e/`; packaged, they come with the plugins.
  - **Merge:** `.claude/rules/testing.md` — add § Strategy at the top, and take the new
    § Verification budget, the `@smoke` and `@critical` lines, the sanity line in § Tiers and feature
    suites, and the passes-first line in § Red, then green; keep your commands. `.cursor/rules/testing.mdc`
    and `implementation.mdc`, the same way. `specs/_templates/tasks.md` — the checklist's heading
    and its "While iterating" line; `specs/_templates/plan.md` — the Test strategy comment.
  - **A project whose commands or docs say `@smoke` runs while iterating** (an `e2e/README.md`, a
    `Makefile` help line): change it to after a phase that changed shared code. Spec folders
    already written keep their checklist; a folder still being implemented can change its "while
    iterating" command to the task's tests by name.

## v2.7.0 — 2026-11-05 — One session per task, a status that follows the work, test tiers, and read-only service profiles

A minor release ([decision 0017](docs/decisions/0017-semantic-versioning.md)): nothing stops working
until a team acts, and its one migration lists follow-ups for after the merge.

- **One session per task, named after it** (0062, 0059). A task's phases stay in its session: after
  the approval gate, the developer compacts and switches to Sonnet there, and conversations are
  capped at 300k tokens. Every session is named after its task, even when `/adf:triage` doesn't run.
- **A tracker task's status follows the work** (0059). Tracker writes go through the project's
  server, as the developer, and each is read back (0064). Time entries say what the day delivered
  (0066).
- **A task's pull request carries its whole record** (0067), and `/adf:wrap-up` starts the
  follow-ups before it removes the worktree (0061).
- **Test tiers and feature suites, and a new `unit` module** (0058).
- **Read-only profiles for Vercel and Contentful in `/adf-connect:connect`** (0057), with each
  project's Contentful server named after it (0068).
- **Leaner instructions:** case-only steps move to reference files (0063), each rule is said once
  (0065), and `adf-dev`'s local-environment band gives way to Claude Desktop's Browser (0060).

**Upgrading from v2.6.0:**

1. **Run `/adf:upgrade`.** One draft pull request:
   - merges the changed lines in `AGENTS.md`, `.claude/rules/claude-code.md`,
     `.claude/rules/git-workflow.md`, `.claude/rules/testing.md`, `.cursor/rules/testing.mdc`,
     `.claude/settings.json` (`"autoCompactWindow": 300000`), `.claude/hooks/config.sh`,
     `CONTRIBUTING.md`, `specs/README.md`, `specs/_templates/spec.md`, `docs/TRACKER-INTEGRATION.md`,
     and, with their modules, `docs/TIME-TRACKING.md` and `docs/END-USER-DOCS.md`; adds
     `docs/TEST-SUITES.md`;
   - in a committed install, writes the release's machinery;
   - offers the new `unit` module;
   - with Vercel or Contentful already in `.mcp.json`, lists `/adf-connect:connect <service>` under
     its Follow-ups (`scripts/migrations/v2.7.0/01-connect-profiles.py`).
2. **After the merge, run those follow-ups.** For Contentful, each developer then signs in again to
   `contentful-<project>` through `/mcp` and picks only this project's space.
3. **ClickUp projects:** fill in the new lines of `docs/TRACKER-INTEGRATION.md` § Stakeholder updates
   from the ClickUp module's guide, step 3.

- **A Contentful server is named after its project, so each project has its own sign-in and space**
  ([decision 0068](docs/decisions/0068-a-contentful-server-is-named-after-its-project.md)).
  - **Why:** the developer picks Contentful spaces when signing in, not in the URL, and Claude Code
    keeps one sign-in per server. A server named `contentful` in several projects shared one sign-in,
    so an agent in one project could read another project's space.
  - **What:**
    - **`/adf-connect:connect contentful`** names the server `contentful-<project>`, after the
      repository. The developer signs in to it and picks only this project's space. The allow list
      names its tools as `mcp__contentful-<project>__<tool>`.
    - **A server named plain `contentful`:** `/connect` offers the rename.
    - **Verification:** `list_spaces` returns only this project's space.
    - **`/adf:upgrade`'s Contentful follow-up** (0057's migration) stays until the server is named
      after its project and its reads are allowed under that name.
  - **Where:** in `adf-connect`, `skills/connect/SKILL.md` and `README.md`;
    `scripts/migrations/v2.7.0/01-connect-profiles.py`; the static checks and the upgrade tests.

  **Upgrade impact:**
  - **Additive.** The skill comes with the plugin, and nothing in a project changes by itself.
  - **A project already connected to Contentful:** `/adf:upgrade` lists
    `/adf-connect:connect contentful` as a follow-up, to run after the merge. To rename by hand
    instead:
    - rename the server in `.mcp.json` and in `enabledMcpjsonServers` to `contentful-<project>`;
    - change its `permissions.allow` rules from `mcp__contentful__` to `mcp__contentful-<project>__`;
    - each developer signs in again under the new name through `/mcp` and picks only this project's
      space.

- **A task's pull request carries its whole record, and a gap after the merge is a miss**
  ([decision 0067](docs/decisions/0067-the-task-record-merges-with-its-pull-request.md)).
  - **What:**
    - **`/adf:implement`:** a task that can't be done now — a post-implementable doc that needs
      production — is struck through in `tasks.md` with `— follow-up: <why>` instead of left open,
      so `status: implemented` is set in the branch.
    - **`/adf:open-pr`:** step 2 checks the record before every push, the first and each refresh:
      every task ticked or struck through, and `status: implemented` once the work it records is
      done. What's missing is committed in the branch first.
    - **`/adf:wrap-up`:** a record the merge left short is named as a miss, never committed on the
      merged branch, and settled as a follow-up of the close-up — a fix to the record, or the work
      still to do.
    - After the merge, only a change request, a fix, or a follow-up opens another pull request.
  - **Where:** `plugins/adf/skills/implement/SKILL.md`, `plugins/adf/skills/open-pr/` (`SKILL.md`,
    `refresh.md`), `plugins/adf/skills/wrap-up/` (`SKILL.md`, `follow-ups.md`), `skeleton/specs/README.md`
    (§ Granularity, § Status), `docs/SKILLS-REFERENCE.md`.

  **Upgrade impact:**
  - **Overwrite:** committed install: `.claude/skills/implement/`, `.claude/skills/open-pr/`, and
    `.claude/skills/wrap-up/`, as `/adf:upgrade` writes them; packaged, they come with the plugin.
  - **Merge:** `specs/README.md` — the Pull request row in § Granularity and the `implemented` row in
    § Status. Take the new text wherever your copy still reads as the old skeleton's.

- **A time entry's description says what the day delivered, in business terms**
  ([decision 0066](docs/decisions/0066-time-entries-describe-outcomes.md)).
  - **What:** `/adf:track-time` writes each entry's description as the day's outcome for the people
    the task serves — or, on a day with nothing delivered yet, what it found, settled, or unblocked —
    with no code, file, or tool names, instead of the list of activities. The activities stay in the
    draft, in a column of their own, as the basis for the numbers. The developer approves or edits
    the description with the number.
  - **Where:** `plugins/adf/skills/track-time/SKILL.md`, `modules/time-tracking/` (`MODULE.md` and
    `docs/TIME-TRACKING.md`'s new § Descriptions), `docs/SKILLS-REFERENCE.md`.

  **Upgrade impact:**
  - **Overwrite:** committed install with the `time-tracking` module: `.claude/skills/track-time/`,
    as `/adf:upgrade` writes it; packaged, it comes with the plugin.
  - **Merge:** `docs/TIME-TRACKING.md` — add § Descriptions after § Settings. Without it the skill
    still writes outcomes; the section is where the team adds its own convention.

- **The text every call re-reads says each rule once**
  ([decision 0065](docs/decisions/0065-always-loaded-text-says-each-rule-once.md)).
  - **What:**
    - **One copy per rule:** rules that `AGENTS.md`, `claude-code.md`, and `git-workflow.md` each
      restated — a change request's branch, the pull-request rules, the commit prefixes, the
      stakeholder update's yes, one task per session, the preview check — keep one copy, in the file
      whose readers need it. Behavior is unchanged.
    - **Procedures stay in their skills:** `AGENTS.md`'s full lane points to `/adf:implement` for a
      plan that departs from reality and drops the list of `plan.md`'s sections; `claude-code.md`'s
      lane table drops what `AGENTS.md` already says; its rule on diffs that need no docs moves to
      `/adf:write-plan`.
    - **Descriptions:** the longest skill and agent descriptions lose wording; every trigger phrase
      stays.
    - **Size:** about 43.7k characters every call re-reads become 40.1k (−8%); a packaged project's
      `AGENTS.md` loses two reference-doc links too (44.5k → 40.5k). That's under one percent of a
      session's cost.
  - **Where:** `skeleton/AGENTS.md`, `skeleton/.claude/rules/claude-code.md`,
    `skeleton/.claude/rules/git-workflow.md`, the descriptions of ten `adf` skills and three agents,
    `plugins/adf/skills/write-plan/SKILL.md`, the static checks.

  **Upgrade impact:**
  - **Overwrite:** `.claude/rules/git-workflow.md`. Committed install: `.claude/skills/*` and
    `.claude/agents/*`, as `/adf:upgrade` writes them; packaged, they come with the plugin.
  - **Merge:** `AGENTS.md` and `.claude/rules/claude-code.md` — wording in most sections. Take the
    new text wherever your copy still reads as the old skeleton's, and keep your own content
    (identity, stack, sensitive areas, conventions, docs, structure, quick reference). Then:
    1. `AGENTS.md`: remove § Commit message prefixes — the Commits line in § Delivery rules now
       carries the order.
    2. `AGENTS.md`: move "Never do silently" from § AI interaction rules to § Boundaries &
       antipatterns, and remove the "Browser checks" line from § Working economically.
    3. `AGENTS.md` § Project documentation: the `COST-MODEL.md` · `MEMORY-STRATEGY.md` row becomes a
       `MEMORY-STRATEGY.md` row. Packaged: the `COST-MODEL.md` link goes with it.
    4. `claude-code.md`: take the new § Guardrails, § Lanes table, § Cost model, and § Memory,
       rules, and MCP; a packaged project keeps its names note.

- **The skills every task loads keep their case-only steps in reference files, and the status moves
  no longer load `/adf:stakeholder-update`**
  ([decision 0063](docs/decisions/0063-reference-files-and-status-moves-in-the-calling-skill.md)).
  - **What:**
    - **Reference files:** a case only some runs reach moves word for word from `SKILL.md` into a file
      beside it, which the step that needs it names: `/adf:triage`'s ambiguous reply (`reply.md`);
      `/adf:open-pr`'s `refresh.md`, `sync.md`, and `preview.md`; `/adf:wrap-up`'s `follow-ups.md`
      and `modules.md`; `/adf:stakeholder-update`'s templates (`started.md`, `review.md`,
      `delivered.md`), `screenshots.md`, and `status.md`. Behavior is unchanged.
    - **Status moves:** `/adf:triage`, `/adf:open-pr`, and `/adf:wrap-up` move the task's status in a
      step of their own, by the same rules; `/adf:stakeholder-update` loads only to draft a message.
      Its `status` argument still works.
    - **Size:** a fast-lane tracker task loads about 82k characters of skills instead of up to 151k;
      without a tracker, 53k instead of 60k.
  - **Where:** `plugins/adf/skills/{triage,open-pr,wrap-up,stakeholder-update}/`, the static checks,
    `docs/UPGRADING.md`, `docs/SKILLS-REFERENCE.md`.

  **Upgrade impact:**
  - **Packaged install:** comes with the plugin; nothing to do.
  - **Committed install — overwrite:** `.claude/skills/triage/`, `.claude/skills/open-pr/`,
    `.claude/skills/wrap-up/`, and `.claude/skills/stakeholder-update/`, whole folders: each now holds
    reference files beside its `SKILL.md`. `/adf:upgrade` writes them.

- **Tracker writes go through the project's server, as the developer, and a correction an edit would
  damage is the developer's**
  ([decision 0064](docs/decisions/0064-tracker-writes-through-the-projects-server.md)).
  - **What:**
    - **Which server:** a tracker connector built into the host app may read, never write — it can be
      signed in to another account. Before the session's first write, the agent says which account
      the project's server is signed in to; with the server disconnected, it writes nothing.
      `/adf:stakeholder-update`, `/adf:track-time`, and `/adf:end-user-docs` follow it.
    - **Read-back:** every write is read back, the author and the status included; a status a tracker
      automation changed is reported, not undone.
    - **Corrections:** a posted comment or description holding a mention, a pasted image, or a link
      preview is corrected by the developer in the tracker — an edit through the tools can drop them.
    - **Links:** a link to another task or comment that should show as the tracker's preview is pasted
      by the developer, like an image.
    - **ClickUp:** the module's guide records where mentions land, the thread root for replies, link
      previews and how they read back, blank-line spacing, and status automations — and what an edit
      through the tools keeps, tested by writing back unchanged text: a comment edit loses mentions,
      previews, and pasted images; a description rewrite loses previews and mentions but keeps
      images; a Doc page replace keeps images. The read-back after an edit looks unchanged, so it
      can't show the loss. A pull request link goes in a comment, not the description, when the
      description holds a mention or a preview.
  - **Where:** `skeleton/docs/TRACKER-INTEGRATION.md` (§ Rules for agents, § Connecting the tracker,
    § Stakeholder updates), `plugins/adf/skills/stakeholder-update/`, `plugins/adf/skills/track-time/`,
    `plugins/adf/skills/end-user-docs/`, `modules/clickup/MODULE.md`, the static checks.

  **Upgrade impact:**
  - **Packaged install:** the skills come with the plugin.
  - **Committed install — overwrite:** `.claude/skills/stakeholder-update/`, and
    `.claude/skills/track-time/` and `.claude/skills/end-user-docs/` with their modules.
  - **Merge:** `docs/TRACKER-INTEGRATION.md` — add the three new bullets in § Rules for agents and the
    host-connector bullet in § Connecting the tracker, then fill in the **Links to tracker items** and
    **Editing posted text** lines in § Stakeholder updates and extend **Mentions** with where the
    tracker places a mention. ClickUp projects copy them from `modules/clickup/MODULE.md` step 3, and
    when § Rules for agents puts pull request links in the description, add step 4's exception.

- **A task's phases stay in its session. After the approval gate, the developer compacts the
  conversation and switches to Sonnet there, instead of opening a fresh session**
  ([decision 0062](docs/decisions/0062-one-session-per-task-compact-at-the-gate.md)).
  - **What:**
    - **One session per task, from triage to delivery.** An agent never starts another session for
      a phase of its task, new or child, unless the developer asks. "A fresh session on `sonnet`"
      had been read that way: a child session took the docs and the implementation on the same
      branch, and the parent, on Opus, woke each time the child ended a turn.
    - **The switch after the gate, by client.** `/adf:write-plan` step 12 gives the developer three
      steps: compact the conversation with what the next phases need, pick Sonnet, send the next
      command. In a terminal that's `/compact <instruction>`, `/model sonnet`, and the command. In
      the desktop app, the same `/compact` in the prompt box and the model menu. In another tool,
      its compaction, or starting over where it has none. Compacting first means the switch
      re-reads only the summary. With a task or two left, or a conversation that's still short,
      the compaction can't pay back: the model switches in place instead. `COST-MODEL.md` § Between
      phases has the table.
    - **Conversations are capped at 300k tokens.** The skeleton's `.claude/settings.json` sets
      `"autoCompactWindow": 300000`. By default, Claude Code compacts Opus 5.5 and Sonnet 5.5 only at
      about 967k tokens; on one adopting project, calls carried about 289k tokens on average.
      `COST-MODEL.md` § Keeping sessions cheap explains the window and what a compaction keeps.
      `/adf:cost-report`'s `long-context` flag points at the setting.
    - **The spec folder stays the source of truth.** `/adf:write-docs` and `/adf:implement` read the
      folder, not the summary. In a conversation that doesn't show where the task stands, they
      start with one line: the lane, the folder, and the phase.
    - **Triage names the switch where the desktop app won't make it.** That's when the app refuses a
      session's change to its own model or effort.
    - **`/adf:handoff` is for work that leaves the session.** A task's next phase isn't a handoff.
      `/adf:dispatch` gets a rationalization row for the phases.
  - **Where:**
    - `plugins/adf/skills/`: `write-plan`, `implement`, `write-docs`, `triage`, `handoff`,
      `spec-workflow`, and `dispatch`.
    - `plugins/adf/docs/COST-MODEL.md` and `PARALLEL-AGENTS.md`.
    - `skeleton/AGENTS.md`, `skeleton/.claude/rules/claude-code.md`, and
      `skeleton/.claude/settings.json`.
    - `plugins/adf/skills/cost-report/`.
    - `README.md` and the static checks.

  **Upgrade impact:**
  - **Packaged install:** the skills and docs come with the plugin. Three files are the project's
    own, to merge:
    - **`.claude/settings.json`:** add `"autoCompactWindow": 300000` at the top level. A project
      that already set a window keeps its own.
    - **`AGENTS.md`:** in § Working economically, the first bullet becomes "One task per session,
      one session per task". It adds that a phase never moves to another session unless the
      developer asks, and that the conversation is compacted after the approval gate.
    - **`.claude/rules/claude-code.md`:** two changes.
      - The Full row's Model cell becomes "`opus`, high effort, up to the gate; then `/compact` and
        `sonnet`, in the same session, from `/write-docs` on".
      - In § Cost model, the switch after the gate is "right after `/compact`", with one more sentence:
        a phase never moves to another session unless the developer asks.
  - **Committed install:**
    - **Overwrite:** `.claude/skills/{write-plan,implement,write-docs,triage,handoff,spec-workflow,cost-report}/`,
      `docs/COST-MODEL.md`, and, with `parallel-agents`, `.claude/skills/dispatch/` and
      `docs/PARALLEL-AGENTS.md`.
    - **Merge:** `.claude/settings.json`, `AGENTS.md`, and `.claude/rules/claude-code.md`, as above.

- **`/adf:wrap-up` starts the follow-ups before it removes the worktree, and asks about the time
  before the close-up**
  ([decision 0061](docs/decisions/0061-wrap-up-starts-follow-ups-first-and-asks-about-time.md)).
  - **What:**
    - **Order:** stop what the task started, update the base branch, start the follow-ups, then delete
      the branch and remove the worktree. A session whose folder is gone couldn't start them.
    - **Time:** with the `time-tracking` module, a step of its own asks whether to log the time with
      `/adf:track-time` before the close-up's question, and waits; the developer may skip it. It used
      to be an offer inside the step that lists what's left, skipped when nothing was.
  - **Where:** `plugins/adf/skills/wrap-up/`, `plugins/adf/docs/PARALLEL-AGENTS.md`,
    `modules/time-tracking/MODULE.md`, the static checks.

  **Upgrade impact:**
  - **Packaged install:** comes with the plugin; nothing to do.
  - **Committed install — overwrite:** `.claude/skills/wrap-up/`.

- **A tracker task's status follows the work on its own, every session is named after its task, the
  local-environment band is removed, and end-user docs are stakeholder guides**
  ([decision 0059](docs/decisions/0059-task-status-follows-the-work-and-stakeholder-guides.md),
  [0060](docs/decisions/0060-retire-the-local-environment-band.md)).
  - **What:**
    - **Status:** `/adf:triage` moves the task to in progress, `/adf:open-pr` to in review once the
      branch is pushed, `/adf:wrap-up` to done once it merges — forward only, for the developer's own
      tasks, no yes needed. `/adf:stakeholder-update status <moment>` makes the move; messages,
      assignees, and dates still need a yes. `AGENTS.md` (§ Ground rules, § Requirements &
      traceability) and the ClickUp module's guide say so too: they had kept the old yes.
    - **Session name:** `/adf:triage` always names the session after the task, in every lane.
    - **Band removed:** `adf-dev` loses its mod (`hooks/`, `types/`, `tests/`), `/local-url`, and
      `LOCAL_SERVICE`; Claude Desktop's Browser lists the running app. `LOCAL_URL` stays.
    - **Stakeholder guides:** `/adf:end-user-docs` and its module are framed as user, editorial, and
      administrative guides for the people who use the system. The module keeps its name.
  - **Where:** `plugins/adf/skills/{triage,open-pr,wrap-up,stakeholder-update,end-user-docs,write-docs,adopt,upgrade}`, `plugins/adf-dev/`, `skeleton/`, `modules/{end-user-docs,clickup,docker}/`, the static checks.

  **Upgrade impact:**
  - **`TRACKER-INTEGRATION.md`, `CONTRIBUTING.md`, `AGENTS.md` — merge:** the status rule, the "done"
    line under *Status at each moment*, and the session-name wording. In `AGENTS.md`, the status
    rule is three sentences: the status moves join § Ground rules' exceptions, the tracker bullet
    confirms every other change to a task, and *Keep the requester informed* moves the status on its
    own while the message waits for a yes.
  - **`.claude/hooks/config.sh` — merge:** drop `LOCAL_SERVICE`; keep `LOCAL_URL`.
  - **`END-USER-DOCS.md` — merge:** *Audiences* replaces *End users*; reword the intro if you like.
  - **`adf-dev` band — removed:** nothing to migrate.

- **Tests run by tier and by feature suite, and a `unit` module sets up unit and integration tests**
  ([decision 0058](docs/decisions/0058-test-tiers-and-feature-suites-with-vitest.md)).
  - **What:**
    - **Tiers:** `@smoke` ⊂ `@critical` ⊂ regression, in Vitest and Playwright alike; a test carries its lowest tier.
    - **Feature suites:** a folder per feature, listed in `docs/TEST-SUITES.md`; `@suite:<name>` for an end-to-end flow across feature suites.
    - **New `unit` module** and `/adf-dev:unit` (set up, audit, tag, feature suites) with a specification; its install merges permissions to run the tiers.
    - **`e2e`'s specification** gains K6 (tiers, feature suites, `make e2e tier= suite=`); `make smoke` is unchanged.
    - **`testing.md`** (and the Cursor rule) gain § Tiers and feature suites.
    - **Preferred engines** (Vitest, Playwright) are stated in `testing.md`; `AGENTS.md` § Quick reference gains tier and suite command lines; a starter `docs/TEST-SUITES.md`.
    - `/adf:adopt` and `/adf:upgrade` offer the module; `/adf:upgrade` offers `/adf-dev:unit set up`, or `audit` when its specification changes.
  - **Where:** `modules/unit/`, `plugins/adf-dev/skills/unit/`, `plugins/adf-dev/skills/e2e/SPECIFICATION.md`, `skeleton/.claude/rules/testing.md`, `skeleton/.cursor/rules/testing.mdc`, `scripts/upgrade.py`, the static checks.

  **Upgrade impact:**
  - **`dev-env`'s specification and Makefile templates — merge:** `make test` (and `make e2e`) take `tier=` and `suite=`; a project with `docker` and `unit` adds them to each mode's `Makefile`, and `/adf-dev:dev-env set up` audits it. The templates are an example, never copied over the project's files.
  - **`testing.md` — merge:** add § Tiers and feature suites above § End-to-end.
  - **`testing.mdc` — merge:** add its § Tiers and feature suites.
  - **`AGENTS.md` — merge:** add the tier and suite commands to § Quick reference, and the `docs/TEST-SUITES.md` row to the docs table.
  - **`docs/TEST-SUITES.md` — additive, project-owned:** fill in the project's feature suites.
  - **`unit` module — additive:** opt-in; nothing changes until chosen.
  - **`e2e` projects:** `/adf-dev:e2e audit` reports K6 gaps.

- **`/adf-connect:connect` has fixed read-only profiles for Vercel and Contentful, and denies reads
  that return secrets**
  ([decision 0057](docs/decisions/0057-read-only-profiles-for-connected-services.md)).
  - **Why:** teams want Vercel to troubleshoot deployments and logs, and Contentful to read entries
    and the content model, both read-only. `/connect` had only their URLs, and the agent sorted each
    server's tools at connect time. Vercel has no read-only option and 217 tools, and the names
    mislead. `get_project_env` returns a decrypted secret. `get_access_to_vercel_url` creates a
    shareable link to a protected deployment.
  - **What:**
    - **§ Read-only profiles:** the exact tools to allow, deny, and leave prompting for each service.
    - **Vercel** uses the project-scoped URL (`https://mcp.vercel.com/<team>/<project>`), and reading
      production logs needs the developer's yes, written down.
    - **Contentful** asks the space admin to set the Contentful MCP app's tools to read-only, so
      Contentful refuses every write itself.
    - **A new ground rule for every service:** a read that returns a secret goes in
      `permissions.deny`.
    - **GitHub stays on `gh`;** the catalog now says why.
    - **`/adf:upgrade` finds a Vercel or Contentful server already in `.mcp.json`,** by its name or
      its host, and lists `/adf-connect:connect <service>` under the PR's Follow-ups. It skips a
      Vercel server whose secret reads are already denied. In a committed install the follow-up keeps
      the `adf-connect:` prefix, since only the plugin carries `/connect`.
  - **Where:** in `adf-connect`, `skills/connect/SKILL.md` and `README.md`;
    `scripts/migrations/v2.7.0/01-connect-profiles.py` and `scripts/upgrade.py`; the static checks
    and the upgrade tests.

  **Upgrade impact:**
  - **Additive.** The skill comes with the plugin, and nothing in a project changes by itself.
  - **A project that already connected Vercel or Contentful — migration**
    (`scripts/migrations/v2.7.0/01-connect-profiles.py`): `/adf:upgrade` lists
    `/adf-connect:connect vercel` (or `contentful`) as a follow-up, to run after the merge. It changes
    no file. To apply the profile by hand instead, in `.claude/settings.json`:
    - add `mcp__vercel__get_project_env` and `mcp__vercel__get_shared_env_var` to
      `permissions.deny`;
    - remove any allowed Vercel tool the profile leaves prompting;
    - point the `vercel` entry in `.mcp.json` at the project-scoped URL.

- **A desktop session is named after its task even when `/adf:triage` doesn't run.**
  - **Why:** only `/adf:triage` step 5 renamed a desktop session. An agent that triaged by hand from
    `AGENTS.md` — because it skipped the skill, or because the plugin wasn't loaded in that session —
    left the title the app made from the first prompt (`Work on this task 86a1`), which tells the
    developer nothing in the session list. The session-title hook stood aside in the desktop app, and
    `AGENTS.md` § Triage didn't mention naming the session.
  - **What:**
    - **`AGENTS.md` § Triage first:** in the Claude desktop app, name the session after the task's
      title alone (`set_session_title`); the full triage goes under `Triage — <task title>`, the line
      the hook reads.
    - **`session-title.sh` runs in the desktop app too.** The app gives every session a title, and
      the hook's input can't tell the app's from one the developer set. The app can: it takes a
      hook's title only over the one it made, never over a title the developer or the agent set. So
      the hook no longer stands aside there, and in a terminal a title already set still stays. As in
      a terminal, the title lands on the developer's next prompt after the triage, once per session.
  - **Where:** `skeleton/AGENTS.md`, `skeleton/.claude/hooks/config.sh` (the `SESSION_TITLE`
    comment); in `adf`, `hooks/session-title.sh` and `hooks/README.md`; `docs/ONBOARDING.md`; the
    hook tests.

  **Upgrade impact:**
  - **Packaged install:** the hook comes with the plugin. **Merge** `AGENTS.md` (§ Triage first: the
    `Triage — <task title>` heading and the desktop-app sentence). `.claude/hooks/config.sh`: only a
    comment changed — **merge** it or leave it.
  - **Committed install:** the same, plus **overwrite** `.claude/hooks/session-title.sh`.

## v2.6.0 — 2026-10-25 — A standing go-ahead for every lane, three requester updates, end-user docs, and leaner instructions

A minor release ([decision 0017](docs/decisions/0017-semantic-versioning.md)): nothing stops working
until a team acts, and no migration script is needed.

- **Every lane commits, pushes, and opens its draft without asking** (0049), and the requester hears
  at three moments (0053).
- **A new `end-user-docs` module** writes a feature's end-user page in the doc tool (0048).
- **Spec records name roles, and what an agent finds along the way is routed** (0050, 0054).
- **Leaner always-loaded instructions and a triage that fits the model** (0055); the production build
  runs locally in the configured mode (0052); the agent keeps its draft's description current
  (0051); Claude Desktop's Browser lists each checkout's running web services (0056).

- **Claude Desktop's Browser lists each checkout's running web services**
  ([decision 0056](docs/decisions/0056-the-running-app-in-claude-desktops-browser.md)).
  - **Why:** the Browser beside the conversation is the easiest place to check a change before the
    draft pull request. A new tab lists the entries in `.claude/launch.json`, by name and port. Each
    checkout has its own port, and with Docker it changes on every start. So a committed entry would
    be wrong everywhere but one checkout, and Desktop computes nothing in the file. A mod can't write
    the file or open the Browser (decision 0026).
  - **What:**
    - **The rows:** one per web service that runs, named `<service> · http://localhost:<port>`, so a
      new tab shows the full URL. Each row attaches to the running service — `url` and `port`, no
      command — and one click opens it. The agent's `preview_start` by that name attaches to the same
      service.
    - **Docker module:** a service is listed when `compose.yaml` labels it `claude.browser: "true"`.
      The template labels the app and its production build, and no backing service. In native mode
      the app on the host is listed too, while it runs. The new `ops/docker/launch-json.sh` makes the
      rows match what runs; `make up`, `make prod`, `make down`, and native mode's `make services` and
      `native.sh` run it. A stopped service loses its row, so a port Docker gives to another checkout
      is never listed.
    - **Parallel-agents module:** `adf-worktree-new` lists `app · http://localhost:<port>` on the port
      it reserves when worktrees run a server on the host (`PORT_SLOTS`).
    - **Safeguards:** rows are written only where git ignores the file. The developer's own entries
      and settings stay, and a file with comments is left as it is. Nothing fails without `python3`;
      the rows are just skipped.
    - **Pages inside an app** (`/admin`) can't be rows: Desktop refuses a path on a localhost URL.
    - **The specification:** L7 adds `.claude/launch.json` to what git ignores, P5 counts the rows
      among what records a port while a service runs, and the new P8 says which services are listed
      and how the rows are kept.

  **Upgrade impact:**
  - **Merge:** add `.claude/launch.json` to `.gitignore` — with the `docker` module, or with
    `parallel-agents` when worktrees run a server. Without it, nothing is written, and `make up` says
    so in one line.
  - **With the `docker` module,** the stack is the project's own, so take these from
    `/adf-dev:dev-env`'s templates (or let its audit report P8):
    - **Additive:** `ops/docker/launch-json.sh`, executable.
    - **Merge:**
      - `compose.yaml`: `labels: claude.browser: "true"` on each service with pages a person opens.
      - The root `Makefile`: `LAUNCH_JSON`.
      - `ops/docker/Makefile`: `@$(LAUNCH_JSON)` in `up`, `prod`, and `down`, and `COMPOSE` and `APP`
        on `up`'s `native.sh stop`.
      - `ops/native/Makefile`: `@$(LAUNCH_JSON)` in `down` and `services`; `down` and `reset` stop
        the app through `$(NATIVE_SH)`.
    - **Overwrite:** `ops/native/native.sh`, unless you changed it.
  - **Packaged install:** `adf-worktree-new`, `/adf-dev:dev-env`, and the parallel-agents guide come
    with the plugins.
  - **Committed install:** overwrite `ops/agent/worktree-new.sh` and `ops/agent/_worktree-lib.sh`
    with `parallel-agents` (not `worktree.conf`), and `.claude/skills/dev-env/` with `docker`.

- **Skill descriptions get their trigger phrases back, `/adf:adopt` and `/adf:init-project` are
  model-invocable again, the per-task skills drop rationalization rows that restate a step, and
  `/adf:commit`'s principle matches the standing go-ahead.**
  - **Why:** a loaded skill stays in context for the rest of the session. Every task loads
    `/adf:triage`, `/adf:dispatch`, `/adf:open-pr`, and `/adf:wrap-up`, and often
    `/adf:stakeholder-update`. Some of their rationalization rows answered with a step the skill
    already has, or with something a hook enforces. `/adf:commit`'s last principle still said
    "pushing is a separate decision", against the standing go-ahead (decisions 0022, 0045).
  - **What:**
    - **Descriptions** keep the shorter account of what each skill does, but every trigger phrase
      is back — for example `/adf:write-tests`' "use whenever tests come before code",
      `/adf-dev:e2e`'s "use when" clause, `/adf-dev:dev-env`'s "reset local data", and
      `/adf:wrap-up`'s answers and closed pull requests. `/adf:write-docs` again points end-user
      pages to `/adf:end-user-docs`. A description decides whether a skill loads at all, and the
      cut saved about 1% of a session's cost. The listing is about 11.4k characters: 15k before,
      8.5k after the cut.
    - **`/adf:adopt` and `/adf:init-project` can be started from a plain request again** ("make this
      repo AI-ready"): as user-only skills, their descriptions were out of context, so a request in
      words would go unrecognized. `/adf:init-project` gets an **Already initialized?** check, like
      `/adf:adopt`'s: with no placeholders or planned entries left in `AGENTS.md`, it makes only the
      edit asked for — a nested `AGENTS.md`, one rule — and leaves the constitution to its amendment
      process.
    - These skills lose rationalization rows:
      - `/adf:open-pr`: four rows — "The tests pass, so I'll push now" stays, the one row that
        answers the most likely failure in the skill every task loads;
      - `/adf:triage`: two rows;
      - `/adf:wrap-up`: three rows;
      - `/adf:dispatch`: two rows;
      - `/adf:stakeholder-update`: three rows.
    - `/adf:open-pr`'s description again says when `refresh` runs: after a later push changes
      what the description says. The eval docs no longer say `/adf:open-pr` is user-invoked.
    - `/adf:commit`'s principle now reads "`/adf:open-pr` pushes, once your own local check
      passes".
    - Steps, red flags, verification checklists, and Principles sections are unchanged. Four
      skills' Principles hold rules found nowhere else in them: `/adf:evaluate`, `/adf:review`,
      `/adf:write-tests`, and `/adf:orchestrate`. Trimming them would need the session evals.
  - **Measured:** about 2.3k characters less across the five skills a task loads.

  **Upgrade impact:**
  - **Packaged install:** comes with the plugin.
  - **Committed install:** overwrite `.claude/skills/` — the descriptions changed in most skills.

- **Leaner always-loaded instructions, a triage that fits the model, and a close-up on the
  developer's "merged"** ([decision 0055](docs/decisions/0055-lean-context-and-acting-model-routing.md)).
  - **Why:** the session audit behind the entry below measured about 14k tokens of framework text in
    every call of every session. Much of it was restated procedures and long skill descriptions. 94%
    of the calls ran on Opus, though triage named Sonnet for most of the work. The close-up spent a
    turn of its own on "yes, close up".
  - **The always-loaded files** state rules and leave procedures to the skills that run them.
    `claude-code.md` goes from about 3.4k tokens to 1.5k: the guardrails are four lines, and the lane
    table keeps only the workflow and the model. `git-workflow.md` goes from about 2.5k to 1.3k: its
    pull-request rules are one section, and the sync procedure moves to `/adf:open-pr sync`.
    `AGENTS.md` keeps every rule in fewer words. "End every turn with what's next" now names a step
    that waits on the developer once, not on every turn.
  - **Skill descriptions** drop the procedure detail their skills carry, and keep every trigger
    phrase: about 3.7k characters less in every session's listing. `/adf:context-audit`,
    `/adf:spec-drift`, and `/adf:cost-report` run in a forked subagent on Sonnet.
  - **`/adf:triage`, in the desktop app,** sets the session's model and effort to fit the lane right
    after the triage, unless the developer chose them or the task is nearly done. In a terminal it
    names the switch, as before.
  - **`/adf:wrap-up`** closes up in the same turn when the developer says the task ended ("merged",
    "it's in"), the check finds nothing left, and there's nothing to choose. A merge reported by the
    hook or the app still gets the one question. It also offers the **delivered** stakeholder
    update, which no skill offered before.
  - **Measured:** the framework's always-loaded text goes from about 14.9k tokens to about 10.5k.
  - **Evals:** the practice checks cover the close-up rule, `/adf:open-pr sync`, triage's model fit,
    and the forked skills.

  **Upgrade impact:**
  - **Merge:**
    - `AGENTS.md`, wording across § Ground rules, § How work flows, § Requirements & traceability,
      § Delivery rules, and § AI interaction rules. No rule is added or removed.
    - `.claude/rules/claude-code.md`, rewritten shorter. Keep your project's own rows, such as
      § Agent model overrides.
  - **Overwrite:** `.claude/rules/git-workflow.md`.
  - **Packaged install:** the skills, `PARALLEL-AGENTS.md`, and `COST-MODEL.md` come with the plugin.
  - **Committed install:** overwrite these:
    - `.claude/skills/` for `triage`, `wrap-up`, `open-pr`, `handoff`, `spec-workflow`,
      `context-audit`, `spec-drift`, and every skill whose description changed — all of them;
    - `docs/COST-MODEL.md` and, with parallel-agents, `docs/PARALLEL-AGENTS.md`.

- **One rule per question: the push and the draft, the careful lane, `/review`, and the lanes say the
  same thing everywhere; the `/deep-*` workflows pin their models; `/cost-report` and the cost model
  are repriced.**
  - **Why:** an audit of 41 sessions in an adopting project found agents asking 11 times whether to
    push or open the draft. Files still said "only when asked" next to the standing go-ahead
    (decisions 0022, 0045). The careful lane read "a confirmation" in some files and "no yes" in
    others. `/review` was said to run "in every lane", yet only the full lane and docs-only work
    required it. A precise 5-file change fit none of `AGENTS.md`'s lane definitions. Every
    `/deep-*` workflow fanned out on the session's model, so on Opus when the session was, while the
    same reviewers as agents run on Sonnet. `/cost-report` priced every cache write at the 5-minute
    rate: the desktop app's main conversation writes at the 1-hour rate, which is 2× input. It
    also counted copied transcripts twice and used Haiku 4.5's prices.
  - **The push and the draft:** the commit and handoff skills, the Cursor rules
    (`implementation.mdc`, `spec-writing.mdc`), and the commit skill's description now follow the
    standing go-ahead: commits, then the push and the draft after the local check. `/adf:adopt` and
    `/adf:upgrade` still ask before their draft, and now say why: they change the rules that grant
    the go-ahead.
  - **The careful lane** adds its checklist and names the risky part in the pull request, with no
    confirmation step. The commit skill, `CONTRIBUTING.md`, the skeleton's `README.md`, and
    `COST-MODEL.md` now say so.
  - **`/review`** runs before the draft in the full lane and for docs or CI work, which no test
    checks. In the fast and careful lanes it runs when the developer asks. "Review in every lane"
    now reads "the human review". Work that changes nothing a person sees or uses has nothing to
    walk: its draft opens once the full gate passes. `AGENTS.md`, `git-workflow.md`, `/adf:open-pr`,
    and `/adf:review`'s description agree.
  - **The lanes:** `AGENTS.md` and `claude-code.md` carry `specs/README.md`'s definitions:
    - fast is about 3 files or fewer, in one layer;
    - full includes a new dependency and more than ~3 files;
    - the careful triggers list schema changes, authentication, public contracts, shared code, and
      CI and deploy configuration;
    - `@security-reviewer` covers personal data.

    `specs/README.md` now says the local check before the pull request is the agent's.
  - **Workflow models:** each `/deep-*` script pins its steps to the tier of the agent that does the
    same work. The scoping step runs on `sonnet` at low effort. Reviewers, file and drift checks,
    and verifiers run on `sonnet`. `/adf:deep-spec-analysis`'s lenses run on `opus`, like
    `@adf:spec-analyzer`.
  - **`/cost-report`:**
    - prices by model ID: Haiku 5.5, Opus 5 and 4.x, Sonnet 4.6, Fable 5 and 5.1;
    - prices cache writes at 1.25× or 2× input by their lifetime;
    - judges pauses against the session's cache lifetime;
    - counts a call copied into a forked, resumed, or moved transcript once.
  - **`COST-MODEL.md`:**
    - the Haiku tier is Haiku 5.5, at a twentieth of Sonnet;
    - the measured always-loaded share is about 14k tokens, not 5–7k;
    - it covers the 1-hour cache and its write price;
    - browser checks match the delivery rules;
    - the spec-writer and debugger rows give real reasons;
    - per-skill rows cover every skill;
    - the dead `AGENTS.md` link is gone.

  **Upgrade impact:**
  - **Merge:**
    - `AGENTS.md`: § Pick the lane, with the `/review` sentence and the three lane definitions; and
      § Delivery rules, with the nothing-to-walk sentence.
    - `.claude/rules/claude-code.md`: § Lanes, the fast, careful, and full rows.
    - `CONTRIBUTING.md`: the careful-lane sentence.
    - `specs/README.md`: § Lanes, the opening paragraph.
  - **Overwrite:** `.claude/rules/git-workflow.md` (§ Outward actions), and
    `.cursor/rules/implementation.mdc` and `spec-writing.mdc`.
  - **Project-owned:** the skeleton's `README.md`. Its careful-lane line changed; adjust yours if
    you kept it.
  - **Packaged install:** the skills, the workflows, `session_cost.py`, and `COST-MODEL.md` come
    with the plugin.
  - **Committed install:** overwrite these:
    - `.claude/skills/` for `commit`, `handoff`, `review`, `open-pr`, `triage`, `spec-workflow`, and
      `cost-report`;
    - `.claude/workflows/*.js`;
    - `docs/COST-MODEL.md`.

- **The production build runs locally in the configured mode, end-to-end tests get their red
  without a preview, and stable preview addresses are documented**
  ([decision 0052](docs/decisions/0052-production-build-in-the-configured-mode.md)).
  - **Why:** an adopting team's agents built and served the app on the host to see a production-only
    bug, outside the project's Docker mode, because no task built it. They also ran end-to-end tests
    against previews, whose address changed on every push when deployed from a CLI.
  - **`make prod` (dev-env C11), optional, in every mode.** Docker mode: a `web-prod` service in
    Compose's `prod` profile, built from the Dockerfile's new `prod` stage and served beside the dev
    server on `APP_PROD_PORT`. Native mode: `NATIVE_PROD_CMD` through `native.sh`, in place of the
    dev server and on its port, until `make up`; `ops/native/.run/app.kind` says which runs. `make
    urls`, `make logs s=web-prod`, and `make down` cover it. `/adf-dev:dev-env` fills it or deletes
    it, and rejects a host build-and-start. AGENTS.md's Quick reference names it.
  - **Red first for end-to-end tests, never on a preview.** `/adf:write-tests` and `testing.md`
    § End-to-end give two ways: the test before the code, or, when the code came first, the test run
    red on the base branch's code in a second worktree with its own stack, then green here. The e2e
    specification's F1 and `/adf-dev:e2e`'s safety rule allow that second local stack. The tasks
    template's gate results get a line for both runs.
  - **Stable preview addresses (docs only):** the `github` module's `MODULE.md` § Optional: a
    stable preview address per pull request. Provider-neutral, with `vercel alias set` as one
    example: the alias is for people, the deploy's own address is for automation, a `noindex` header
    on the alias, removal when the pull request closes, and shared domains that are global.
  - **Evals:** the module tests cover `make prod` in both modes, with native mode run for real, and
    the open-pr suite's new `prod-build` case checks the local check takes `make prod`, with no host
    server and no `DEV_MODE` override.

  **Upgrade impact:**
  - **Merge:** `AGENTS.md` (§ Quick reference: the production-build line), `.claude/rules/testing.md`
    (§ End-to-end: red first, two ways), `specs/_templates/tasks.md` (§ Gate results: the
    end-to-end line), and `docs/getting-started/DEV-SETUP.md` (a row in the command table).
  - **With the `docker` module, optional:** a project that wants `make prod` adds it from
    `/adf-dev:dev-env`'s templates: the `prod` task in both mode files, `web-prod` in `compose.yaml`,
    the Dockerfile's `prod` stage, `APP_PROD_PORT=` in `.env.example`, and `NATIVE_PROD_CMD`.
    `ops/native/native.sh` can be overwritten from the template: `start` with no argument behaves as
    before. Without it, the stack conforms as it is: C11 asks for the task in both modes or neither.
  - **Packaged install:** `/adf:write-tests`, `/adf-dev:dev-env`, and `/adf-dev:e2e` come with the
    plugins.
  - **Committed install:** overwrite for `.claude/skills/write-tests/`, and with `docker` and `e2e`,
    `.claude/skills/dev-env/` and `.claude/skills/e2e/`.

- **The agent keeps its draft's description current, and syncs with the base branch by a set
  procedure** ([decision 0051](docs/decisions/0051-agent-owned-sections-of-the-pull-request.md)).
  - **Why:** an adopting team's agents improvised both. Descriptions still described the first push,
    or were rewritten from memory, dropping what people had added. Syncs rebased pushed history,
    pushed to a merged pull request's branch, and re-ran everything after a merge that touched no
    code.
  - **The description:** its agent-owned sections — *What changed and why*, *How to verify*,
    *Verified / not verified* — sit between `<!-- adf:<section> -->` markers, in the `github`
    module's template and `/adf:open-pr`'s own body. `/adf:open-pr refresh`, after a later push
    changes what the description says, fetches the current body, rebuilds only the marked sections
    from `tasks.md` § Gate results and the spec's change requests, keeps everything outside them,
    shows the description's diff, and applies it with `gh pr edit --body-file`, without a prompt.
    A body without markers, or a pull request no longer a draft, is applied only on the developer's
    yes.
  - **The sync:** `.claude/rules/git-workflow.md` § Syncing with the base branch. The pull request
    is checked open first, the base branch comes in by a merge commit and never a rebase, conflicts
    keep both sides' intent and are reported, only what the merged files affect is re-run,
    cross-spec contracts are re-checked, the push goes to the agent's own draft, the report warns
    that the preview's address may change, and the evidence is recorded. It names the desktop app's
    `sync_with_base_branch` tool and its limits. `/adf:spec-workflow` and the parallel-agents guide
    point to it.
  - **Eval:** the open-pr suite's `refresh-after-cr` case: an amended light CR, a push, and a refresh
    that keeps people's text byte for byte. Its stand-ins now return the description from `gh pr
    view --json body`, and can redeploy the preview on each push.

  **Upgrade impact:**
  - **Merge:** `.claude/rules/git-workflow.md` (the new § Syncing with the base branch). With the
    `github` module, `.github/pull_request_template.md`: the note under the title comment and the
    three marker pairs, around your own checklists.
  - **Packaged install:** `/adf:open-pr`, `/adf:spec-workflow`, and the parallel-agents guide come
    with the plugin.
  - **Committed install:** overwrite for `.claude/skills/{open-pr,spec-workflow}/`, and with
    `parallel-agents`, `docs/PARALLEL-AGENTS.md`.
  - **Pull requests already open** have no markers: their first refresh shows the sections it would
    replace and asks once.

- **A terminal session is named after its task, too.**
  - **Why:** `/adf:triage` names the session after its task in the desktop app, but in a terminal no
    tool lets the agent rename a session, so a session started with no more than a tracker link kept
    a title made from that prompt.
  - **What it does:** a new hook, `session-title.sh` (UserPromptSubmit), reads the agent's replies;
    once one states the triage — `Triage — <task title> (<link>)`, or the one-line
    `Fast lane — <request>; …` — the developer's next prompt sets the session's title to the task's
    title alone, without the lane or link, the same as `/rename`. Once per session, and at most 80
    characters. A title already set (`/rename`, `--name`) stays, and in the desktop app the hook does
    nothing: the agent names the session there itself, and the app's own title counts as one already
    set. `/adf:triage` step 5 now tells the agent to open the triage line with the session's name.
    Empty `SESSION_TITLE` in `config.sh` turns it off.
  - **Where:** in `adf`, the new `hooks/session-title.sh` with its `session-title.jq` and
    `session-title.py`, `hooks/hooks.json`, `hooks/_lib.sh`, the `transcript-text` helpers' comments,
    `hooks/README.md`, and the `triage` skill; `skeleton/.claude/settings.json`,
    `skeleton/.claude/hooks/config.sh`, `skeleton/.claude/rules/claude-code.md` (a guardrails row);
    `docs/ONBOARDING.md`, `docs/SKILLS-REFERENCE.md`; the hook tests and static checks.

  **Upgrade impact:**
  - **Packaged install:** the hook comes with the plugin. **Merge** `.claude/rules/claude-code.md`
    (the guardrails row). **Additive** in `.claude/hooks/config.sh`: the `SESSION_TITLE` block —
    without it the hook is on.
  - **Committed install:** the same, plus **overwrite** `.claude/hooks/` (`session-title.sh`,
    `session-title.jq`, and `session-title.py` are new; `_lib.sh` reads `SESSION_TITLE`) and
    `.claude/skills/triage/`, and **merge** the `hooks` block of `.claude/settings.json`:
    `session-title.sh` under `UserPromptSubmit`, after `pr-state.sh`.

- **The delivered update links the published end-user page** (decisions
  [0048](docs/decisions/0048-end-user-docs-in-the-doc-tool.md),
  [0053](docs/decisions/0053-stakeholder-updates-at-three-moments.md); end-user-docs).
  - **Why:** the requester's delivered update is where they learn what changed, and with the
    `end-user-docs` module the feature's end-user page tells them how to use it. The update's links
    didn't include it.
  - **What it does:** `/adf:stakeholder-update`'s delivered update links the published end-user page,
    once `/adf:end-user-docs` has published it, and never its draft. When the update already went
    out, `/adf:end-user-docs` offers a one-line reply on the tracker task with the link. Both are
    posted only on the developer's yes.
  - **Where:** `/adf:stakeholder-update` § Style rules (the links) and `/adf:end-user-docs` step 6.

  **Upgrade impact:**
  - **Committed install:** overwrite for `.claude/skills/stakeholder-update/`, and
    `.claude/skills/end-user-docs/` with the module.
  - **Without the module:** nothing changes.

- **What an agent finds along the way is reported and routed — never dropped, never fixed in
  passing** ([decision 0054](docs/decisions/0054-found-along-the-way.md)).
  - **Why:** the bugs and improvements an agent notices while working — related to the task or not —
    are among the most useful things it does, and the framework had no route for them. Without the
    parallel-agents module they lived in one turn's report; only `/adf:upgrade` wrote a pull
    request's `## Follow-ups`; and a bug in the branch's own work could be mistaken for a change
    request.
  - **The rule** (`AGENTS.md` § AI interaction rules, `specs/README.md` § Found along the way): report
    each finding with `file:line`, then route it — a bug in this branch's own work is fixed in the
    task, with a regression test, not as a change request; an improvement to the feature is the
    developer's call (a change request if taken); anything else is a follow-up, and a new session at
    once with parallel-agents; what can't wait goes to the developer first.
  - **Follow-ups** are `- [ ] <task> — <why> (found in <file:line>)` lines in the pull request's
    `## Follow-ups`: `/adf:open-pr` writes them, the agent adds one to an open draft as upkeep, and
    only the developer ticks or removes one. `/adf:wrap-up` offers to start each one left after any
    ending — merged or abandoned — and an answer's too.
  - **Where:** `/adf:implement`, `/adf:review`, `/adf:debug`, `/adf:dispatch`, `/adf:handoff`,
    `/adf:open-pr`, `/adf:wrap-up`, `/adf:spec-workflow`; `@adf:code-reviewer` (`[outside]`) and
    `/adf:deep-review` (`followUps`) list what's outside the diff apart from the verdict; the github
    module's pull request template.

  **Upgrade impact:**
  - **Merge:** `AGENTS.md` (one line in § AI interaction rules), `specs/README.md` (§ Found along the
    way, and a line on bugs under § Before the merge), and, with the github module,
    `.github/pull_request_template.md` (a `## Follow-ups` section before Screenshots).
  - **Nothing to migrate:** open pull requests without the section get one when the agent next has a
    follow-up to add.
  - **Committed install:** overwrite for `.claude/skills/{implement,review,debug,dispatch,handoff,open-pr,wrap-up,spec-workflow}/`,
    `.claude/agents/code-reviewer/`, and `.claude/workflows/deep-review.js`.

- **Spec folders name roles, a change request can ride the open pull request, and a split feature
  shares one written contract** ([decision 0050](docs/decisions/0050-spec-records-name-roles-and-contracts.md)).
  - **Why:** in an adopting project's session, an agent quoted a stakeholder's tracker reply in a spec
    and attributed it by name; the requester asked for changes twice before the merge, and change
    requests only covered delivered work; and a provider spec changed a query parameter at its own
    gate while a consumer branch, cut before it, would have broken silently.
  - **Roles, not names** (`specs/README.md` § Records name roles): spec, plan, and tasks date each
    decision and attribute it to a role (requester, developer, tech lead, legal), never a person's
    name; nothing is quoted or copied from the tracker, and no "the requester said…". The templates'
    `approvals:`, Clarifications, and change-request formats name a role; `SPEC-MODEL.md`'s `owners:`
    are role labels only. `/adf:write-spec` and `/adf:write-plan` state the rule;
    `@adf:spec-analyzer`, `/adf:deep-spec-analysis`, `/adf:context-audit`, and
    `/adf:deep-context-audit` flag a personal name or a quoted tracker comment in a spec folder.
  - **Change requests before the merge** (`specs/README.md` § Before the merge): feedback while the
    pull request is open rides the same branch and draft. Light: the `CR N … · light` section with
    the change, no status cycle. Full: `implemented` → `in-review` → `approved` (a dated, role-based
    `approvals:` line for the CR) → `implemented`, a `# CR N` part in `plan.md` and `tasks.md` with
    tasks `T<N>00`, superseded entries struck through, red then green per task, and a gate-results
    block per CR. After the merge, a new branch as before. `/adf:spec-workflow` routes feedback on an
    open pull request here; `/adf:write-spec`, `/adf:write-plan`, and `/adf:implement` follow it.
  - **One written contract for a split feature** (`specs/README.md` § Granularity): the shared
    interface goes into § Constraints & prior decisions of both specs, linked through
    `related-specs`; a change is recorded in the consumer's spec and pull request, and the consumer
    re-checks the contract against the provider's spec after each base sync (the plan template and
    `/adf:write-plan`). `/adf:dispatch`'s brief for each part carries the contract, and
    `@adf:spec-analyzer` flags a contract change against a named consumer spec.
  - **Where:** the spec, plan, and tasks templates; `specs/README.md`; `AGENTS.md` § Change request;
    the `git-workflow` rule; `SPEC-MODEL.md` and `PARALLEL-AGENTS.md`; the skills and agent above;
    the examples' spec folders and the change-request scenario.

  **Upgrade impact:**
  - **Merge:** `specs/_templates/spec.md` (the `tracker:`, `approvals:`, `pull-requests:`, and
    `related-specs:` comments; the header's roles rule; a shared-contract example under Constraints;
    Clarifications' attribution; the change-request block), `specs/_templates/plan.md` and
    `tasks.md` (their change-request notes, the roles rule, the contract re-check, Assumptions'
    attribution), `specs/README.md` (§ Records name roles, § Granularity, § Status, § Change requests
    › Before the merge), `AGENTS.md` (§ Change request), and `.claude/rules/git-workflow.md` (the
    change-request branch line).
  - **Existing specs:** nothing breaks, and nothing needs rewriting now. A spec folder that names a
    person is reported by `/adf:context-audit`; when the folder next changes, replace each name with
    its role (`2026-06-09 · tech lead · initial scope`, `_(2026-06-08, requester)_`) and a quoted
    tracker comment with the decision in your own words, keeping the tracker link. A split feature
    already in flight writes its contract into both specs at its next change.
  - **Committed install:** overwrite for `.claude/skills/{write-spec,write-plan,implement,spec-workflow,context-audit,dispatch}/`,
    `.claude/agents/spec-analyzer/`, `.claude/workflows/{deep-spec-analysis,deep-context-audit}.js`,
    and `docs/SPEC-MODEL.md` and `docs/PARALLEL-AGENTS.md`.

- **Triage names the session after its task, in the desktop app.**
  - **Why:** a session started with no more than a tracker link (`Work on this task <link>`) gets a
    title made from that prompt, so the session list says nothing about the work. Triage is the
    first point where the agent knows what the task is.
  - **What it does:** right after stating the triage, `/adf:triage` reads the session's title and,
    when it doesn't name the task, sets it to the task's title alone — no lane, branch, or link. A
    title that already names the task, such as a dispatch chip's, stays, and the app asks the
    developer before replacing a title they set. In a terminal it does nothing: no tool lets the
    agent rename a session there, so `/rename` stays the developer's.
  - **Where:** `/adf:triage` (a new step 5, and a verification item); the skeleton's
    `.claude/settings.json` allows the desktop app's `mcp__ccd_session_mgmt__get_session` and
    `mcp__ccd_session_mgmt__set_session_title`, so neither call prompts.

  **Upgrade impact:**
  - **Merge:** `.claude/settings.json` — two rules in `permissions.allow`.
  - **Committed install:** overwrite for `.claude/skills/triage/`.

- **Every lane commits, pushes, and opens its draft without asking — a standing go-ahead**
  ([decision 0049](docs/decisions/0049-every-lane-pushes-without-asking.md)).
  - **Why:** sessions still stopped before the push. The careful lane asked for a yes on the risky
    part, and in every lane the tools' own defaults asked "commit and open the draft?", since the
    framework never said its permission was standing. The developer tests every draft anyway,
    locally and on the preview, so the question only delayed that test.
  - **What changes:** once the local check passes, the agent commits, pushes the work branch, and
    opens the draft in every lane, without asking. The careful lane keeps its checklist; the risky
    part goes in the pull request's Lane line and leads the report, where the developer's test
    starts. Ready, merge, reviews, releases, and writes the requester sees still wait for a person,
    and moving up into full still stops for the spec.
  - **Where:** `AGENTS.md` (§ Lanes, § Delivery rules), `.claude/rules/claude-code.md` (the
    guardrail row, the lanes table, and a line that no reply or next-step box asks for them),
    `specs/README.md` § Lanes; `/adf:open-pr`, `/adf:triage`, `/adf:review`, and
    `/adf:spec-workflow`; decision 0047 is marked amended; the README, `ONBOARDING.md`,
    `SKILLS-REFERENCE.md`, and the hotfix scenario.

  **Upgrade impact:**
  - **Merge:** `AGENTS.md`, `.claude/rules/claude-code.md`, and `specs/README.md` — the careful
    lane's yes before the push goes, and the standing go-ahead is added. A team whose previews share
    data a migration can damage can keep a stop before careful-lane pushes in its own `AGENTS.md`.
  - **Committed install:** overwrite for `.claude/skills/{open-pr,triage,review,spec-workflow}/`.

- **An `end-user-docs` module: `/end-user-docs` writes a feature's end-user page in the doc tool end
  users read** ([decision 0048](docs/decisions/0048-end-user-docs-in-the-doc-tool.md)).
  - **Why:** a feature can need two kinds of docs. Technical docs, for the team and its agents, live
    in the repository and `/write-docs` writes them. End-user docs — how the people who use the
    product do what it lets them do — often live in a doc tool those people can read, such as
    ClickUp Docs, and the framework had no place for them.
  - **The module turns it on:** it installs `docs/END-USER-DOCS.md` (the doc tool, the end-user doc,
    a drafts location end users can't see, the page tools, the end users and their language, when to
    publish, the page structure), and `/end-user-docs`, which `adf` carries, acts only where the
    stamp names `end-user-docs`.
  - **What it does:** for a feature whose spec lists an end-user page — only one that changes what
    end users see or do — it drafts the page after the approval gate, docs first, in the drafts
    location; updates it when the build changes what it says; and once the feature ships, reads the
    live page, publishes the final one to the end-user doc, and retires the draft. Each page is shown
    in full and written only on the developer's yes. The doc tool is the only home: no page text
    goes into the repository. `/adf:wrap-up` offers to publish once, before the close-up, only with
    the module.
  - **Where:** the new module and skill; the spec template's § Documentation › End-user docs, the
    plan and tasks templates, and `specs/README.md`; `/adf:write-spec`, `/adf:write-plan`,
    `/adf:write-docs`, `/adf:implement`, and `/adf:wrap-up`; `SPEC-MODEL.md`; `/adf:adopt` and
    `/adf:upgrade`'s module lists; the `clickup` module's `MODULE.md` § Customize;
    `TRACKER-INTEGRATION.md` § Optional: a usage guide on the task; and the docs.

  **Upgrade impact:**
  - **Merge:** `specs/_templates/spec.md` (a new optional § Documentation › End-user docs),
    `specs/_templates/plan.md` and `tasks.md` (an end-user row and task in their examples),
    `specs/README.md` (the Docs first row), `docs/TRACKER-INTEGRATION.md` (a paragraph on the module).
    A project without the module deletes the End-user docs subsection from new specs.
  - **Additive**, and only for a project that chooses the module: `docs/END-USER-DOCS.md`, and the
    stamp's `modules:` list gains `end-user-docs`. A committed install also gets
    `.claude/skills/end-user-docs/` from `scripts/build-committed.py --modules end-user-docs`.
  - **Committed install:** overwrite for `.claude/skills/{write-spec,write-plan,write-docs,implement,wrap-up}/`
    and `docs/SPEC-MODEL.md`.
  - **Without the module:** the skills behave as before.

- **The requester hears at three moments — started, in review, delivered — on the tracker task, on a
  yes, never on the pull request** ([decision 0053](docs/decisions/0053-stakeholder-updates-at-three-moments.md)).
  - **Why:** in an adopting project's long session, the developer rejected the updates
    `/stakeholder-update` posted on pull requests — reviewers aren't their audience, and the copy
    drifted from the one the client reads — and the tracker's comment tool couldn't show screenshots
    inline. The same session showed rules the skill was missing. And the update ran only at the end,
    so the requester heard nothing between the triage and the merge.
  - **Three moments.** `/adf:triage` ends its turn with the **started** update's draft — the task to
    the project's in-progress status, with a message only when it's worth the requester's time
    (what we understood, questions only they can answer, a finding). `/adf:open-pr` ends its report
    with the **in review** update's draft — the task to the review status, with a business-focused
    report: what changes for them, the preview and what to test there, and the pull request, which
    is now the tracker link-back. The **delivered** update is as before. Each moment's status, text,
    and assignee are one approval, and the work doesn't wait for it.
  - **No pull request comment (A4).** The draft shown in chat is the deliverable. It goes on the
    tracker task only after the developer approves the exact text; if the developer posts it
    themselves, nothing is posted anywhere. The template loses its "For the team" note.
  - **Images (A1).** When the tracker's comment tool can't inline an image, the agent hands the files
    over in chat, posts the text with a `[Screenshot N: <what it shows>]` line where each image goes,
    and asks the developer to paste each image over its placeholder. It never uploads the images to
    the task to "embed" them.
  - **Screenshots (A2).** Read-only, from the preview or the live site. With Playwright: a desktop
    viewport and `deviceScaleFactor: 2`, waiting for the data the shot depends on, consent banners
    hidden with CSS injected after load — never accepting or declining cookies — and the element,
    not the full page. Each image is shown to the developer before it's used.
  - **Assignment and read-back (A3).** A comment that asks the requester a question or needs an
    action or a decision from them is assigned to them; an informational one isn't. The assignee is
    part of the same approval as the text ("post this and assign it to Dana"), and the agent reads
    the comment back after posting.
  - **Ambiguous replies (A5).** `/adf:triage`, given a stakeholder's reply it can read more than one
    way, lists the readings with what each costs (no change, a change request, new work), recommends
    one, and drafts a short confirming reply for the developer to approve, carrying every question
    left unanswered. Nothing is built until the reading is confirmed.
  - **The stable preview address.** The update links it when `docs/TRACKER-INTEGRATION.md`
    § Stakeholder updates names one; that section gains slots for it, for images in comments, and for
    mentions.
  - **ClickUp.** The `clickup` module's `MODULE.md` records the connector's behavior observed in
    October 2026 — markdown-only comments, attachments that land on the task, no comment-level
    operators, a pasted image read back as a file-name line — and the lines a ClickUp project writes
    into § Stakeholder updates, including the mention syntax `[@Name](#user_mention#<user id>)`.
  - **Where:** in `adf`, the skills `stakeholder-update`, `triage`, `open-pr`, and `spec-workflow`;
    `skeleton/AGENTS.md`, `skeleton/CONTRIBUTING.md`, `skeleton/.claude/rules/claude-code.md`,
    `skeleton/docs/TRACKER-INTEGRATION.md`; `modules/clickup/MODULE.md`; `README.md`,
    `docs/SKILLS-REFERENCE.md`, `docs/ONBOARDING.md`, the change-request scenario, the two examples,
    decision 0033's status; a new `ambiguous-reply` triage fixture, the triage and open-pr fixtures'
    invariants, and the static checks.

  **Upgrade impact:**
  - **Packaged install:** the skills come with the plugin. **Merge** `AGENTS.md` (§ Requirements &
    traceability: "Close the loop" becomes "Keep the requester informed"), `CONTRIBUTING.md` (§ Status
    words: the "in progress" row), `.claude/rules/claude-code.md` (the `/stakeholder-update` sentence
    below the guardrails table), and `docs/TRACKER-INTEGRATION.md` (§ Rules for agents: "Link back";
    § Stakeholder updates: its first paragraph, and the new **Stable preview address**, **Status at
    each moment**, **Requesters can open pull requests**, **Images in comments**, and **Mentions**
    lines — fill them in, or delete the ones that don't apply).
  - **With the `clickup` module:** write § Stakeholder updates' ClickUp lines from `MODULE.md`
    § Customize, step 3.
  - **Committed install:** the same merges, plus **overwrite** `.claude/skills/stakeholder-update/`,
    `.claude/skills/triage/`, `.claude/skills/open-pr/`, and `.claude/skills/spec-workflow/`.
  - **Without a tracker task** — engineering work from an issue — nothing changes: there's no task to
    update.
  - **A team that relayed updates from the pull request** now takes the draft from chat, or asks the
    agent to post it on the tracker. Comments already on pull requests stay as they are.

## v2.5.0 — 2026-10-18 — Sessions move to done, the agent's local check opens the draft, and a scripted upgrade

A minor release ([decision 0017](docs/decisions/0017-semantic-versioning.md)): nothing stops working
until a team acts, and its one migration is a script the upgrade runs.

- **Sessions move to done** (0047). Every turn ends with who acts next. The careful lane asks its one
  yes before the push, the change surface stops work only when it grows into risk, a new
  `pr-state.sh` hook says once when the branch's pull request merged or closed, and `/adf:wrap-up`
  closes up every ending: merged, answered, or abandoned.
- **The agent's own local check opens the draft** (0045). The agent walks the change on its
  environment and, once it works, pushes and opens the draft without asking. The developer tests
  after it, locally and on the preview, from one report with both URLs.
- **A scripted upgrade** (0046). `adf-upgrade` runs the new release's `scripts/upgrade.py`, which does
  every deterministic step; `/adf:upgrade` keeps only what needs a person, under one approval. Its
  draft pull request lists the follow-ups, and `/adf:wrap-up` offers to start them after the merge
  (#89).
- **The parallel-agents guide ships in the plugin** (0044). The project keeps only
  `docs/SHARED-SERVICES.md`, so a release that changes the model no longer costs a merge.

**Upgrading from v2.4.0:**

1. **Upgrade with the script, or with `/adf:upgrade`.** The v2.4.0 plugin's `/adf:upgrade` predates
   the script and follows the manual procedure; to use the script for this upgrade, run
   `python3 scripts/upgrade.py <repo>` from a framework checkout at `v2.5.0`
   ([docs/UPGRADING.md § The scripted upgrade](docs/UPGRADING.md#the-scripted-upgrade)). From this
   release on, `/adf:upgrade` runs it for you. Either way, one draft pull request:
   - merges the changed lines in `AGENTS.md`, `specs/README.md`, `specs/_templates/plan.md`,
     `.cursor/rules/implementation.mdc`, `.claude/rules/claude-code.md`, `.claude/rules/git-workflow.md`,
     and `docs/getting-started/DEV-SETUP.md`, and adds the `PR_STATE` block to `.claude/hooks/config.sh`;
   - with `parallel-agents`, splits `docs/PARALLEL-AGENTS.md` into `docs/SHARED-SERVICES.md`
     (`scripts/migrations/v2.5.0/01-shared-services.py`);
   - in a committed install, writes the release's machinery and merges the `hooks` block of
     `.claude/settings.json`.
2. **With `parallel-agents`,** trust the folder that holds the main checkout and its worktrees once,
   on each machine, so moving into a new worktree stops asking.
3. **To keep the developer's approval before the push,** say so in `AGENTS.md` § Delivery rules.
4. **Nothing else is required.** A project on v2.4.0 keeps working until it upgrades.

Each entry below lists its own **Upgrade impact**.

- **`/adf:upgrade` records the follow-ups in the PR body; `/adf:wrap-up` offers to start them**
  ([#89](https://github.com/aplyca/AgenticDevelopmentFramework/issues/89)).
  - **Why:** when a release changes a specification a project's setup was built from, the project
    needs `/adf-dev:dev-env set up` or `/adf-dev:e2e audit` after the merge, and the developer had to
    notice that.
  - **Now:** the upgrade's draft PR body carries the report's `## Follow-ups` section, one
    `- [ ] \`<command>\` — <why> (<source>)` line per item. After the merge, `/adf:wrap-up` reads it
    from the merged PR and adds the unchecked items to its single close-up yes; each kept one starts
    in its own session from the updated base branch (a printed command in a terminal). The commands
    never run during the upgrade or inside wrap-up.
  - **Upgrade impact:** merge for the `upgrade` and `wrap-up` skills in a committed install (a packaged
    install gets them with the plugin). No migration steps.

- **A session eval for the scripted upgrade** (framework evals,
  [decision 0046](docs/decisions/0046-a-scripted-upgrade-from-the-new-release.md)).
  - **Why:** the upgrade suite's one case starts at v1.0.0, below the script's v2.0.0 floor, so no
    session had run `adf-upgrade` or the new `/adf:upgrade` flow.
  - **Now:** `evals/dynamic/fixtures/upgrade/scripted-upgrade` builds a packaged project at v2.3.0
    with the `docker` module and the team's customizations, and runs `/adf:upgrade` on it. `inspect.sh`
    checks that the dry run came first, that `main` is untouched, that the customizations, the
    `autoUpdate` pin, the dropped rules, and the ask rule for a task that deletes data are there, and
    that the report exists and nothing was pushed. The pull request body and the approvals are read
    against the expected file. Run it with `run-session-evals.sh --suite upgrade --cases
    scripted-upgrade --models sonnet`; it needs a signed-in Claude Code CLI.

  **Upgrade impact:** none — framework evals only; nothing in `skeleton/`, `modules/`, or the plugins changes.
- **Sessions move to done: each turn ends with what's next, fewer stops, and a close-up for every
  ending** ([decision 0047](docs/decisions/0047-sessions-move-to-done.md)).
  - **Why:** a developer running several sessions came back to one and couldn't tell what it waited
    on. The report after the draft pull request was told to stay quiet, nothing noticed a merge on
    the host, only a merged pull request could close up, and some stops came before the risk did.
  - **Now:**
    - **Every turn ends with what's next** (`AGENTS.md` § AI interaction rules). Reports, options, and
      recommendations stay as they are; the closing says who acts next — the agent carrying on, the
      developer with the decision or test it waits on, or something outside — and, when the work is
      done, offers the step that closes it. A person is asked only at a gate.
    - **The careful lane's yes comes once, before the push** — not before the commit — with the change
      done and walked locally (`/adf:open-pr` asks it).
    - **The change surface stops implementation only when it grows into risk:** a new layer, a new
      dependency, or an escalation trigger. A file outside the plan's table is recorded in `plan.md`
      and the pull request, and work goes on.
    - **Moving up into careful carries on** with its checklist; moving up into full still stops.
    - **The pull request report names the developer's next step once** — test it; ready and merge are
      theirs; the agent wraps up after the merge. Still no reminders, offers to promote, or reviewers.
    - **`pr-state.sh`,** a new hook (SessionStart, UserPromptSubmit), says once when the branch's pull
      request merged (offer `/adf:wrap-up`) or closed without merging (ask whether the task is
      dropped). One `gh` call at session start and at most one every five minutes after, limited to
      five seconds where `timeout` is installed; silent without `gh`. `PR_STATE` in `config.sh` turns it off.
    - **`/adf:wrap-up` closes up every ending:** merged, an answer delivered (no pull request, no
      commits), or abandoned (closed, and the developer drops it — origin's branch stays). A task on
      hold records why and what resumes it, and isn't closed up.
  - **Where:** `skeleton/AGENTS.md`, `skeleton/specs/README.md`, `skeleton/specs/_templates/plan.md`,
    `skeleton/.cursor/rules/implementation.mdc`, `skeleton/.claude/rules/claude-code.md`,
    `skeleton/.claude/rules/git-workflow.md`, `skeleton/.claude/settings.json`, `skeleton/.claude/hooks/config.sh`; in `adf`, the new
    `hooks/pr-state.sh`, `hooks/hooks.json`, `hooks/_lib.sh`, `hooks/README.md`, and the skills
    `wrap-up`, `open-pr`, `implement`, `write-plan`, `spec-workflow`, `triage`, and `review`;
    `docs/ONBOARDING.md`, `docs/SKILLS-REFERENCE.md`; the hook tests and static checks.

  **Upgrade impact:**
  - **Packaged install:** the hook and the skills come with the plugin. **Merge** `AGENTS.md`
    (§ How work flows: the careful lane, moving up a lane, step 5; § Delivery rules: branches, pull
    requests; § AI interaction rules: the new first bullet), `specs/README.md` (§ Lanes),
    `specs/_templates/plan.md`, `.cursor/rules/implementation.mdc`, `.claude/rules/claude-code.md` (the lanes table,
    the guardrails row), and `.claude/rules/git-workflow.md` (reviewing, readying, and merging). **Additive** in `.claude/hooks/config.sh`: the `PR_STATE`
    block — without it the hook is on.
  - **Committed install:** the same merges, plus **overwrite** `.claude/hooks/` (`pr-state.sh` is
    new, `_lib.sh` reads `PR_STATE`) and the skills listed above, and **merge** the `hooks` block of
    `.claude/settings.json`: `pr-state.sh` under `SessionStart` and a new `UserPromptSubmit` event.

- **The deterministic part of an upgrade is a script; the developer approves only what needs a person**
  ([decision 0046](docs/decisions/0046-a-scripted-upgrade-from-the-new-release.md),
  [#86](https://github.com/aplyca/AgenticDevelopmentFramework/issues/86)).
  - **Why:** an upgrade from v2.2.0 to v2.4.0 had the agent find the releases, 3-way merge eight
    files, rerun two installers, move the pin, drop covered allow rules, and restamp, one call at a
    time, and the developer approve a plan whose rows were mostly "clean merge". The hook smoke test
    failed with `unbound variable`, because the test didn't export `CLAUDE_PLUGIN_ROOT`.
  - **Now:**
    - `scripts/upgrade.py <repo> [--dry-run] [--add-modules a,b]` upgrades a project (v2.0.0 or
      later) to the release of the tree it runs from. It builds the old and new copies of each file —
      `git show` for the skeleton and the modules' files, `build-committed.py` from each release's
      tree for a committed install's machinery — and overwrites, merges, adds, deletes, or renames
      each one by its bucket, leaving conflicts marked. It moves a module's old folder
      (`moved_from`), runs the releases' migrations and the modules' installers, moves the pin, drops
      allow rules a `Bash(<prefix> *)` in the same list covers (never `ask` or `deny`), links the
      reference docs, restamps, and smoke-tests the hooks with both variables exported. It commits
      nothing, and refuses a dirty tree, the default branch, and a hub's main checkout.
    - **The report**, `$(git rev-parse --git-dir)/adf-upgrade/report.md` and `report.json`: what needs
      a person, what it applied (each clean merge with its hunk count), the checks, the commands for
      each machine, and the follow-ups (`command`, `why`, `source`, `plugin`, `when`), for #89.
    - **`adf-upgrade [<tag>] [--dry-run]`,** a command in `adf`'s `bin/`, fetches a framework checkout
      (`$ADF_FRAMEWORK`, a local marketplace clone, or a bare clone cached in `~/.cache/adf/`) and runs
      the new release's own script. `scripts/build-plugins.sh` copies it from
      `scripts/adf-upgrade.sh`, a framework command beside the modules' (decision 0027).
    - **Per-release migrations** in `scripts/migrations/<version>/NN-<slug>.py`, idempotent, each named
      by its CHANGELOG entry: `scripts/migrations/v2.4.0/01-auto-update.py` (`autoUpdate`, decision 0041) and
      `scripts/migrations/v2.5.0/01-shared-services.py` (the guide's split, decision 0044).
    - **The taxonomy is data,** `scripts/upgrade-buckets.json`, and `docs/UPGRADING.md` names the files
      it lacked: the modules' `.worktreeinclude`, issue templates, and `.gitleaks.toml`, and the
      skeleton's starter pages (project-owned).
    - **`/adf:upgrade`** runs the command first: a dry run, the new release's copy of the skill, the
      modules, the run, then the judgment — conflicts, clean merges to read, new ask rules (C9, C10),
      what the migrations left — and one approval for the conflicts, the permission changes, and the
      draft pull request. Its "Plan before touching" ground rule becomes "Approve what needs a
      person"; the manual procedure stays for a project below v2.0.0 and a release before the script.
  - **Where:** `scripts/upgrade.py`, `scripts/adf-upgrade.sh`, `scripts/upgrade-buckets.json`,
    `scripts/migrations/`, `scripts/build-plugins.sh` and `plugins/adf/bin/adf-upgrade`, `/adf:upgrade`,
    `plugins/adf/README.md`, `docs/UPGRADING.md`, decision 0046, and the evals
    (`evals/static/test-upgrade.sh`, the upgrade checks in `check-skills.sh`; CI checks out the full
    history for the release tags).

  **Upgrade impact:**
  - **Packaged install:** none — `/adf:upgrade` and `adf-upgrade` come with the plugin. The first
    upgrade to this release still runs the old skill's manual procedure; the next ones run the script.
  - **Committed install:** none — `/adf:upgrade` runs only from the plugin, which a committed project
    keeps on for it. Without the plugin, run `scripts/upgrade.py` from a framework checkout at the
    release (`docs/UPGRADING.md` § The scripted upgrade).

- **The docs no longer say a session's move into its worktree never prompts** (parallel-agents).
  - **Why:** the approve-worktree-move hook answers Claude Code's permission check for
    `change_directory`, but the desktop app then runs its own folder-trust check ("This folder isn't
    in a workspace you've trusted"), which no hook can answer. Worktrees sit beside the main checkout,
    so trusting the main checkout doesn't cover them, and each new worktree asked once.
  - **Now:** the hook's comment, the hooks README (a new § Moving into a worktree), the
    parallel-agents guide, and `/adf:dispatch` separate the two checks and say how to end the second:
    trust the folder that holds the main checkout and its worktrees, once. `/adf:dispatch` tells the
    developer so after a move the app asked about. The hook itself doesn't change.
  - **Where:** `approve-worktree-move.sh`, `plugins/adf/hooks/README.md`,
    `plugins/adf/docs/PARALLEL-AGENTS.md`, `/adf:dispatch`, the skeleton's `.claude/hooks/config.sh`
    comment and `.claude/rules/claude-code.md` guardrail row, and `docs/ONBOARDING.md`.

  **Upgrade impact:**
  - **Packaged install:** none — the plugin carries the change.
  - **Committed install — overwrite:** `.claude/hooks/approve-worktree-move.sh`,
    `.claude/hooks/README.md`, `.claude/skills/dispatch/SKILL.md`, and, with parallel-agents,
    `docs/PARALLEL-AGENTS.md`.
  - **Either install — merge:** the `APPROVE_WORKTREE_MOVE` comment in `.claude/hooks/config.sh` and
    the approve-worktree-move row in `.claude/rules/claude-code.md` (comment and table text only; no
    setting changes).
  - **Once per developer, with parallel-agents:** open a session on the folder that holds the main
    checkout and its worktrees, and accept the prompt to trust it.

- **A session eval for `/adf:open-pr`: the local check gates the push**
  ([decision 0045](docs/decisions/0045-agent-local-check-opens-the-draft.md)).
  - **Why:** no hook can tell whether the agent walked the change before pushing; only a real session
    shows it.
  - **Now:** `evals/dynamic/fixtures/open-pr/` runs three cases with `run-session-evals.sh --suite
    open-pr`: a visible change walked locally, then drafted, then walked on its preview, with one report
    giving both URLs; a local environment that won't start, where nothing is pushed; and a docs-only
    change, drafted after the full gate and `/adf:review` with "nothing to run". Local stand-ins for the
    remote, `gh`, and the preview log what ran and when, and `inspect.sh` checks the order. The runner
    puts a case's `<copy>.bin/` first on the session's PATH and sets its `<copy>.env`.

  **Upgrade impact:** none — framework evals only; nothing in `skeleton/`, `modules/`, or the plugins changes.

- **The agent's own local check opens the draft; the developer tests after it, locally and on the
  preview** ([decision 0045](docs/decisions/0045-agent-local-check-opens-the-draft.md)).
  - **Why:** the developer tested each visible change twice — locally to approve the pull request,
    then on the preview before ready — and the session waited idle for the first approval.
  - **Now:** the agent runs the change on its checkout's environment and walks the changed flow
    itself. That walk is the gate: once it works, the agent pushes and opens the draft without
    asking. A change that can't run locally isn't pushed; the agent says what blocks it. After the
    preview check, it leaves the local environment running and tells the developer, in one report,
    where to test: the local URL, the preview's, and what to try. Their test still decides ready.
  - **Where:** `AGENTS.md` (the ground rules, § 3, § Delivery rules), `.claude/rules/git-workflow.md`
    and `claude-code.md`, `specs/README.md`, `docs/getting-started/DEV-SETUP.md`, `/adf:open-pr`,
    `/adf:implement`, `/adf:commit`, `/adf:spec-workflow`, `/adf-dev:dev-env`, the `guard-git.sh`
    comment, the `time-tracking` module's `docs/TIME-TRACKING.md`, and the docs.

  **Upgrade impact:**
  - **Merge:** `AGENTS.md` — the ground rule on what leaves the machine, § 3 steps 7 and 8, the line
    on the checks every lane runs, and § Delivery rules (*Local check before the pull request*, *Then
    on the preview*, and the new *Tell the developer where to test it*). `.claude/rules/git-workflow.md`
    (§ Outward actions, *Open after the local check*), `.claude/rules/claude-code.md`, `specs/README.md`
    (the *Local check* and *Deliver* rows), and `docs/getting-started/DEV-SETUP.md`. With
    `time-tracking`: the *Manual testing* row of `docs/TIME-TRACKING.md`.
  - **Committed install:** overwrite for `.claude/skills/open-pr/`, `implement/`, `commit/`,
    `spec-workflow/`, `dev-env/` (with `docker`), and `.claude/hooks/guard-git.sh`.
  - **Packaged install:** none for the skills and hooks, which the plugins carry.
  - **To keep the developer's approval first:** say so in `AGENTS.md` § Delivery rules; the agent then
    waits for it before the push.

- **The parallel-agents guide ships in the plugin; the project keeps only its shared services**
  ([decision 0044](docs/decisions/0044-parallel-agents-guide-in-the-plugin.md), parallel-agents,
  [#85](https://github.com/aplyca/AgenticDevelopmentFramework/issues/85)).
  - **Why:** `docs/PARALLEL-AGENTS.md` was copied into every project with the module, and each
    release that changed the model cost a 3-way merge of about 150 lines of framework text. Only
    § Shared services was the project's.
  - **Now:** `adf` carries the guide as `plugins/adf/docs/PARALLEL-AGENTS.md`, with the reference
    docs (decision 0019). A packaged project reads the plugin's copy and links it at the pinned
    release; a committed one gets `docs/PARALLEL-AGENTS.md` from `scripts/build-committed.py`, only
    with the module. The module copies `docs/SHARED-SERVICES.md` instead: what the project's worktrees
    share, what a task may copy, and what a copy costs.
  - **The scripts:** `module.json` names a module's guide (`"docs"`). `build-committed.py` writes it
    only for the modules given. `link-reference-docs.py` also rewrites the modules' files and expects
    the guide only where the stamp names the module. The session-context hook names it among the
    plugin's docs only where `worktree.conf` exists.
  - **Where:** the guide, the module's files, `MODULE.md`, and `module.json`, `scripts/forms.py`,
    `build-committed.py`, and `link-reference-docs.py`, the session-context and protect-hub hooks,
    `/adf-dev:dev-env`, `/adf:upgrade`, the `docker` module's `MODULE.md`, and the docs.

  **Upgrade impact:**
  - **With parallel-agents, either install — migration** (`scripts/migrations/v2.5.0/01-shared-services.py`): `/adf:upgrade` splits the project's
    `docs/PARALLEL-AGENTS.md`. It writes `docs/SHARED-SERVICES.md` (additive) with the copy's owner
    line and what the team recorded in § Shared services. Then:
    - a copy unchanged elsewhere since OLD_SHA goes in a packaged project, and in a committed one
      becomes the guide `build-committed.py` writes, which is an overwrite from then on;
    - a copy edited elsewhere is listed section by section for the developer to decide.

    Mentions of § Shared services name `docs/SHARED-SERVICES.md`; in a packaged project,
    `link-reference-docs.py --packaged` points the other mentions of the guide at the release.
  - **Committed install:** overwrite for `.claude/skills/dev-env/` (with `docker`) and
    `.claude/hooks/session-context.sh` and `protect-hub.sh`.
  - **Packaged install:** none for the hooks and skills, which the plugins carry.
  - **Without the module:** nothing changes.

## v2.4.0 — 2026-10-18 — A session per task, the developer's local mode, and time tracking

A minor release ([decision 0017](docs/decisions/0017-semantic-versioning.md)): nothing stops working
until a team acts. The changes come from testing the framework in adopting projects.

- **Each task's session moves to its own worktree** (0042). With `parallel-agents`, there is no
  dispatcher session: you start a session per task, wherever you like. It triages the task, and
  `/dispatch` creates the task's worktree beside the main checkout and moves the session into it.
  The main checkout still takes no edits.
- **Only the developer changes the local mode** (0034 and 0037, amended). Agents run and check
  everything in the configured mode and never switch it, even when asked. With `docker`, deny rules
  block anything that would change it.
- **Time tracking, for teams that want it** (0043). The new `time-tracking` module adds
  `/track-time`. It drafts one entry per day worked, in whole units rounded up, with two numbers:
  the AI-assisted time (the task's sessions, measured, plus the work outside them, estimated from
  its evidence) and a senior developer's estimate without AI. You pick one per entry, and only the
  entries you approve go to the tracker. A project without the module never sees it.
- **Upgrades reach every machine** (0041). The pinned marketplace auto-updates, so once a pin change
  merges, each teammate's plugins move to it. `/adf:upgrade` ends with the commands for each machine.

**Upgrading from v2.3.0:**

1. **Run `/adf:upgrade`.** It moves the pin to `v2.4.0` and, in one draft pull request:
   - adds `"autoUpdate": true` to the `aplyca` marketplace entry;
   - merges the changed lines in `AGENTS.md` and `.claude/rules/testing.md`;
   - with `parallel-agents`, merges `docs/PARALLEL-AGENTS.md`, the "Parallel sessions" line, and
     `.claude/rules/claude-code.md`;
   - with `docker`, reruns the module's installer for the new deny rules, and merges
     `.claude/rules/deployment.md`;
   - in a committed install, writes the release's machinery with `scripts/build-committed.py`.

   It also offers the `time-tracking` module: choose it only if the team measures the time its
   tasks take.
2. **Once it merges, run the commands it lists on each machine.** This is the last upgrade that
   needs them: the marketplace auto-updates only once this one is in.
3. **With `parallel-agents`,** close the dispatcher session, and start a session per task from now on.
4. **With `time-tracking`,** fill in `docs/TIME-TRACKING.md`: the unit, the tracker's time-entry
   tools, and the labels.
5. **Nothing else is required.** A project on v2.3.0 keeps working until it upgrades.

Each entry below lists its own **Upgrade impact**.

- **A `time-tracking` module: `/track-time` logs a task's time in the tracker, AI-assisted or a
  senior developer's estimate** ([decision 0043](docs/decisions/0043-track-time-in-the-tracker.md)).
  - **Why:** some teams want an internal productivity measure — what a task took with AI, next to
    what it would have taken without — and neither number was recorded anywhere. Teams that don't
    track time shouldn't see it.
  - **The module turns it on:** it installs `docs/TIME-TRACKING.md` (the unit, the tracker's
    time-entry tools, the labels, the activities), and `/track-time`, which `adf` carries, acts only
    where the stamp names `time-tracking`. `/adf:wrap-up` offers it once before the close-up, only
    with the module.
  - **What it drafts:** at a milestone, after significant partial work, or after the merge, one entry
    per day worked since the last one logged, in whole units rounded up:
    - the AI-assisted time — the sessions that ran on the task's branch, measured from the local
      transcripts by the skill's `session_time.py`, plus the work outside them, estimated activity
      by activity from its evidence (understanding the task, research, debugging, manual testing,
      code review, task management, reporting, meetings);
    - a senior developer's estimate without AI, for the same activities.

    The developer picks one number per entry, or edits or skips it. Only the approved entries are
    written, to the tracker's time entries and nowhere else.
  - **Where:** the new module and skill, `/adf:wrap-up` step 3, `/adf:adopt` and `/adf:upgrade`'s
    module lists, the `clickup` module's `MODULE.md` § Customize, and the docs.

  **Upgrade impact:**
  - **Additive**, and only for a project that chooses the module: `docs/TIME-TRACKING.md`, and the
    stamp's `modules:` list gains `time-tracking`. A committed install also gets
    `.claude/skills/track-time/` from `scripts/build-committed.py --modules time-tracking`.
  - **Committed install:** overwrite for `.claude/skills/wrap-up/`.
  - **Without the module:** nothing changes.

- **Each task's session moves to its own worktree; the main checkout hands nothing out**
  ([decision 0042](docs/decisions/0042-each-session-moves-to-its-task-worktree.md), parallel-agents).
  - **Why:** the dispatcher hub was a root session the others were created from, and every task
    cost two sessions. Developers already start a new session for each task.
  - **Now:** a developer starts a session per task, in the main checkout or wherever the app opens
    it. It triages there, and the triage names the branch. Then `/adf:dispatch` creates the task's
    worktree beside the main checkout (`adf-worktree-new <type>/<slug> --no-start`) and moves this
    session into it — `change_directory` in the desktop app, `EnterWorktree` with `path` in a
    terminal — where the task goes on.
  - **What moves:** a change, in any lane, and an answer that runs the app, the tests, or the
    database. An answer that only reads stays in the main checkout and changes nothing.
  - **Another task, another session:** a session that has a task offers another one a new session —
    a task chip, or `claude "<prompt>"` — whose two-line prompt is the task and "follow
    `AGENTS.md`, starting with triage". That session triages and moves the same way.
  - **Unchanged:** the main checkout takes no edits (protect-hub), the move takes no prompt in the
    desktop app (approve-worktree-move), and a session in Claude Code's own worktree never renames
    its generated branch.
  - **Where:** `/adf:dispatch`, `/adf:triage` § Routing, the session-context and protect-hub hooks'
    lines, `docs/PARALLEL-AGENTS.md`, the module's `MODULE.md`, the skills whose hub check hands a
    command to `/adf:dispatch` (`/adf:adopt`, `/adf:upgrade`, `/adf-dev:dev-env`, `/adf-dev:e2e`,
    `/adf-connect:connect`), `/adf:spec-workflow`, `/adf:handoff`, `/adf:wrap-up`, and the docs.

  **Upgrade impact:**
  - **Packaged install:** none for the skills and hooks, which the `adf`, `adf-dev`, and
    `adf-connect` plugins carry.
  - **Committed install:** overwrite for `.claude/skills/dispatch/`, `.claude/skills/triage/`, the
    other skills above, and `.claude/hooks/session-context.sh`, `protect-hub.sh`, and
    `approve-worktree-move.sh`, written by `scripts/build-committed.py`.
  - **With parallel-agents:** merge for `docs/PARALLEL-AGENTS.md` (§ Where a session works, § How a
    task gets its worktree) and `AGENTS.md` § Delivery rules, whose "Parallel sessions" line becomes
    the one in the module's `MODULE.md` § Customize; merge for `.claude/rules/claude-code.md` (the
    protect-hub row) and the comments in `.claude/hooks/config.sh`.
  - **Teams:** close the dispatcher session; start a session per task instead.

- **Everything runs in the configured local mode, and only the developer changes it**
  ([decision 0034](docs/decisions/0034-local-environment-modes.md) and
  [decision 0037](docs/decisions/0037-end-to-end-tests.md), amended).
  - **Why:** in an adopting project, `/e2e set up` proved the suite in each local mode, switching
    `DEV_MODE` to do it, and `/dev-env`'s set up and audit ran the other mode as "the developer's
    request". M10 let an agent switch whenever the developer asked, and the docker module only asked
    before an override.
  - **`dev-env`'s M10:** an agent runs and checks everything in the configured mode, and never sets
    `DEV_MODE` or `SERVICES` or edits `.env` or `DEFAULT_MODE` — not even when asked. It names the
    setting to change, and the developer changes it. The other mode's files are checked by reading
    them, never by running them.
  - **`/dev-env`:** set up verifies the configured mode and reads native mode's file; Mode: native
    starts and verifies the app only in a checkout configured for it; the audit (§ Conformance)
    checks M1–M8 in the configured mode and reads the other.
  - **`/e2e`:** set up and the audit run `make smoke` and `make e2e` in the configured mode only.
    With `docker`, set up still writes the `e2e` and `smoke` tasks in both modes' files, reads the
    other mode's against R3 or R4, and reports it as not run.
  - **The docker module denies** what would change the mode: `make *DEV_MODE=*`, `make *SERVICES=*`,
    a leading `DEV_MODE=` or `SERVICES=`, an `export` of either, and `Edit(.env)` and `Write(.env)`.
    They were ask rules; `install.sh` now merges `permissions.deny` and drops the old asks. The
    skeleton's `claude-code.md` and `deployment.md` say the same, with a guardrails row.

  **Upgrade impact:**
  - **Packaged install:** none for `/dev-env` and `/e2e`, which the `adf-dev` plugin carries.
  - **Committed install:** overwrite for `.claude/skills/dev-env/` and `.claude/skills/e2e/`,
    written by `scripts/build-committed.py`.
  - **With `docker`:** `/adf:upgrade` reruns `modules/docker/install.sh`, which adds the deny rules
    to `.claude/settings.json` and removes the two ask rules they replace. Merge for
    `.claude/rules/claude-code.md` (§ Commands that run without a prompt, and a guardrails row) and
    `.claude/rules/deployment.md` (§ Docker).
  - **Developers** change the mode themselves: `DEV_MODE` in their `.env`, or a command they type.

- **The skeleton's instructions match the specification and the pull request template** — from a
  prompt audit of the instruction files against current models.
  - **`deployment.md` § Command surface** lists every task the mode files define in every mode, now
    with `format`, `typecheck`, and the `t=` and `f=` filters (`dev-env`'s C3), not only Docker's.
  - **`AGENTS.md` § Delivery rules:** what the agent saw on the preview goes in the pull request's
    *Preview* line, as `/open-pr` and the template write it.
  - **`AGENTS.md` § AI interaction rules:** "ask rather than guess" gives way to the ground rule it
    shortened — an open requirement is a question, a minor implementation choice an assumption you
    state — so the two no longer disagree.
  - **`testing.md`:** "Mock every external API response", without the capitals.

  **Upgrade impact:**
  - **Every project:** merge for `AGENTS.md` (two lines) and `.claude/rules/testing.md` (one line).
  - **With `docker`:** merge for `.claude/rules/deployment.md` § Command surface.

- **The pinned marketplace auto-updates, and an upgrade names the commands for each machine**
  ([decision 0041](docs/decisions/0041-the-pin-updates-every-machine.md)).
  - **Why:** in an adopting project, an upgrade merged and nothing changed on the machines. Moving
    the pin updates no installed plugin unless its marketplace auto-updates, which a third-party one
    doesn't by default; `docs/SETUP.md` § Updating updated only `adf`; and a plugin the upgrade
    turned on (`adf-dev`) was never installed.
  - **Now:**
    - The `aplyca` marketplace entry carries `"autoUpdate": true` beside its `"ref"`.
      `/adf:adopt` writes it and `/adf:upgrade` adds it. Once a pin change merges, each teammate's
      installed plugins move to it in their next session, never past it.
    - `/adf:upgrade` ends with the commands for each machine: refresh the marketplace, install each
      plugin it turned on, update the rest, then `/reload-plugins`. It still installs nothing itself.
    - `docs/SETUP.md` § Updating updates every plugin the project turns on.

  **Upgrade impact:**
  - **Every project:** merge for `.claude/settings.json` — `"autoUpdate": true` on the `aplyca`
    entry in `extraKnownMarketplaces`. `/adf:upgrade` adds it.
  - **Packaged install:** none for `/adf:adopt` and `/adf:upgrade`, which the `adf` plugin carries.
  - **Committed install:** overwrite for `.claude/skills/adopt/` and `.claude/skills/upgrade/`,
    written by `scripts/build-committed.py`.
  - **Until it merges,** run the commands by hand after an upgrade: from the project's folder,
    `claude plugin marketplace update aplyca`, then `claude plugin update <plugin>@aplyca` for each
    plugin the project turns on (`claude plugin install <plugin>@aplyca --scope project` for one not
    yet installed), then `/reload-plugins`.

## v2.3.0 — 2026-10-15 — Fewer prompts, local then preview checks, and worktrees beside the main checkout

A minor release ([decision 0017](docs/decisions/0017-semantic-versioning.md)): nothing stops working
until a team acts. The changes come from testing the framework in an adopting project.

- **Fewer prompts** (0038). `make`, `docker`, `git`, and `gh` run without a prompt, and only named
  commands ask: what deletes data, pushes, prints secrets, readies or merges a pull request, or
  releases. Agents run every task in the configured local mode and never switch it themselves
  (0034, amended).
- **Locally first, then on the preview** (0039). An agent walks the changed flow on its own checkout
  before the local check, then, once the draft's preview deploys, walks it there read-only and
  records what it saw. It never asks or reminds you to review, ready, or merge.
- **Worktrees beside the main checkout** (0040). With `parallel-agents`, a worker that starts in the
  desktop app's own worktree creates the task's worktree beside the main checkout and moves there,
  instead of working nested inside the project.

**Upgrading from v2.2.0:**

1. **Run `/adf:upgrade`.** It moves the pin to `v2.3.0` and, in one draft pull request, merges the
   project's layer as each entry below says: `.claude/settings.json`, `AGENTS.md`, and the rules.
   With `docker`, it reruns the module's installer for the new permission rules. A committed install
   also gets the release's machinery, written by `scripts/build-committed.py`.
2. **Fill in `AGENTS.md` § Quick reference's *Preview* line** with where previews deploy, or "none".
3. **With `docker`,** in a new session, run `/adf-dev:dev-env set up` (`/dev-env set up` in a
   committed install). It audits the Makefile and adds the `t=` and `f=` filters and the `format`
   and `typecheck` tasks.
4. **Nothing else is required.** A project on v2.2.0 keeps working until it upgrades.

Each entry below lists its own **Upgrade impact**.

- **A worker that starts in the desktop app's worktree moves to the task's worktree beside the main
  checkout** ([decision 0040](docs/decisions/0040-workers-move-out-of-the-apps-worktree.md)).
  - **Why:** in an adopting project, every task worktree ended up nested in `main/.claude/worktrees/`
    under a generated name. The desktop app gives every chip's session a worktree of its own, at its
    worktree location (inside the project by default). The session-context hook then told the worker
    "this worktree is yours… rename the generated branch".
  - **Now, with parallel-agents:** a session in Claude Code's own worktree on a generated branch or a
    detached HEAD creates the task's worktree beside the main checkout (`adf-worktree-new <branch>
    --no-start`) and moves there. It edits and commits nothing in the app's worktree, which goes when
    the session is archived, and never renames its branch.
  - **Where:** the session-context hook's worker lines, `/dispatch`, `docs/PARALLEL-AGENTS.md`, and
    the parallel-agents scenario. Without the module, nothing changes.

  **Upgrade impact:**
  - **Packaged install:** none for the hook and `/dispatch`, which the `adf` plugin carries.
  - **Committed install:** overwrite for `.claude/hooks/session-context.sh` and
    `.claude/skills/dispatch/`, written by `scripts/build-committed.py`.
  - **With parallel-agents:** merge for `docs/PARALLEL-AGENTS.md` § How a task gets its worktree.
  - **Existing task worktrees** under `.claude/worktrees/`, already on a task branch, keep working
    where they are. Remove them when their task is done (`/wrap-up`).

- **Fewer prompts: allow make, docker, git, and gh broadly, and ask by name**
  ([decision 0038](docs/decisions/0038-fewer-prompts-for-tasks-and-local-git.md)). From an adopting
  project's transcripts: most prompts came from commands no rule could read, from `make run` doing
  what no task did, and from every commit.
  - **`dev-env`'s specification:**
    - **C3:** `test` takes `t=<filter>` and `lint` takes `f=<files>`, and each mode adds `format` and
      `typecheck`.
    - **C9:** every task runs without a prompt but the ones that delete data or run a command
      they're given, each of which has an ask rule. No task waits for input or follows a log.
    - **C10:** a task that runs a command it's given (`make run cmd="…"`) is for people, and asks.
  - **The docker module** allows `docker *` and `make *`, and asks by name before what must still
    prompt: what deletes data (`down -v`, `rm`, `rmi`, `prune`, `make reset`), `docker push`, what
    prints secrets (`docker inspect`, a bare `docker compose config`, an `exec` that names `env`),
    and `make run`. An ask rule wins over any allow rule.
  - **The skeleton:**
    - `.claude/settings.json` allows `git *` and `gh *`, and asks by name only before `git config`,
      pushing tags, readying, merging, or reviewing a pull request, releases, `gh repo delete`,
      secrets, `gh auth`, and `gh api` writes. Issue writes and discarding local work no longer ask.
      The narrower git and gh allows it replaces go;
    - `.claude/rules/claude-code.md` gains § Commands that run without a prompt: use the tasks, write
      paths out, run `git` from the session's folder, use the tools rather than shell scripts, and
      shorten output with a pipe.

  - **The mode is the developer's** (decision 0034, amended; `dev-env`'s M10). An agent runs every
    task in the mode the checkout is configured for, and never sets `DEV_MODE` or `SERVICES` on a
    command, or changes them in `.env` or the `Makefile`, unless the developer asks. The docker
    module asks before any `make` command that sets either one. `claude-code.md` and
    `deployment.md` say so, and the `DEV_MODE=native` example agents copied is gone.

  **Upgrade impact:**
  - **Every project:** merge for `.claude/settings.json` — the git and gh rules: keep the project's
    own rules, and drop the old narrow git and gh allows `git *` and `gh *` now cover — and for
    `.claude/rules/claude-code.md` (the new section and a guardrails row).
  - **With `docker`:**
    - Merge for `.claude/rules/deployment.md`, whose § Docker gains the line on the mode.
    - `/adf:upgrade` reruns `modules/docker/install.sh`, which merges the new allows and the
      `make run` ask rule. Before it does, it lists any project task that deletes data under another
      name, or follows a log, and adds an ask rule for it or fixes it in the same change.
    - Then `/adf-dev:dev-env set up` audits the Makefile and adds `t=`, `f=`, `format`, and
      `typecheck`.
  - **Templates:** merge for `dev-env`'s `ops/docker/Makefile` and `ops/native/Makefile` — the
    filters, and the `format` and `typecheck` tasks.

- **An agent checks a change locally first, then on the pull request's preview**
  ([decision 0039](docs/decisions/0039-check-locally-then-on-the-preview.md)).
  - **Locally first:** before the developer's local check and before any push, the agent walks the
    changed flow on its checkout's own environment.
  - **Then the preview:** when the project has previews and the change is something a person sees or
    uses, it waits for the draft's preview in the background and walks the same flow there,
    read-only, in a browser — never the end-to-end suite. It records what it saw in the pull
    request's *Preview* line, and brings any difference from local to the developer.
  - **Not the QC:** the developer's check on the preview still decides ready.
  - **No nudges:** an agent doesn't ask or remind the developer to review, ready, or merge a pull
    request, doesn't offer to, and doesn't request reviewers (`AGENTS.md`, `git-workflow.md`,
    `/open-pr`'s report).
  - **Where:** `AGENTS.md` § Delivery rules and § Quick reference (a *Preview* line), `/open-pr`
    (a step 7, and the body's *Preview* line), and the testing and git-workflow rules. With
    `github`, the pull request template gains *Local check* and *Preview* lines.

  **Upgrade impact:**
  - **Every project:** merge for `AGENTS.md` — the new delivery rule, the browser-checks line under
    § Working economically, and § Quick reference's *Preview* line, which the team fills in (or
    "none") — and for `.claude/rules/testing.md` and `.claude/rules/git-workflow.md`.
  - **With `github`:** merge for `.github/pull_request_template.md`.
  - **Committed install:** overwrite for `.claude/skills/open-pr/`, written by
    `scripts/build-committed.py`.

## v2.2.0 — 2026-10-14 — Worktree moves without a prompt, `/wrap-up` after a merge, and end-to-end tests to a specification

A minor release ([decision 0017](docs/decisions/0017-semantic-versioning.md)): nothing stops working
until a team acts. The changes come from testing the framework in an adopting project.

- **A dispatched session moves into its worktree without a prompt** (0035). In the desktop app, the
  move that the session makes after the worktree script creates it no longer asks you to approve the
  folder, when that folder is a worktree of the same repository.
- **`/wrap-up` closes up a task after its pull request merges** (0036). It checks that nothing is
  left, then asks once before it stops what the task started, removes its worktree and branch,
  updates the base branch, and archives the session.
- **End-to-end tests to a specification** (0037). The new `e2e` module, with `/adf-dev:e2e`, sets up
  Playwright tests in `e2e/`, run with `make e2e` and `make smoke` against the checkout's own stack,
  with one smoke test per critical flow.

**Upgrading from v2.1.0:**

1. **Run `/adf:upgrade`.** It moves the pin to `v2.2.0` and, in one draft pull request, merges the
   project's layer as each entry below says. A committed install also gets the release's machinery,
   written by `scripts/build-committed.py`.
2. **With `e2e`,** choose the module during the upgrade, or add it later with
   `modules/e2e/install.sh <repo>`. Then, in a new session, run `/adf-dev:e2e set up` (`/e2e set up`
   in a committed install). It writes the suite to the specification and runs it until `make smoke`
   passes in each local mode.
3. **Nothing else is required.** A project on v2.1.0 keeps working until it upgrades.

Each entry below lists its own **Upgrade impact**.

- **`/wrap-up` closes up a task after its pull request merges**
  ([decision 0036](docs/decisions/0036-wrap-up-after-the-merge.md)).
  - **When:** the developer says the pull request merged, the app reports it, or the developer asks to
    close up.
  - **The check:** nothing is left — no uncommitted or unpushed work, no stash, nothing open in
    `tasks.md`, no promised follow-up. Anything it finds is listed, and nothing is removed.
  - **The close-up, with one yes:** it stops what the task started, deletes the branch on the host,
    removes the worktree and the local branch, updates the base branch in the main checkout, and
    archives the session.

  **Upgrade impact:**
  - **Packaged install:** none for the skill, which the `adf` plugin carries.
  - **Committed install:** additive for `.claude/skills/wrap-up/`, written by
    `scripts/build-committed.py`.
  - **Both:** merge for `AGENTS.md`'s Branches line and `.claude/rules/git-workflow.md`'s "After the
    merge" line, which name `/wrap-up`.
  - **With parallel-agents:** merge for `docs/PARALLEL-AGENTS.md` § How a task gets its worktree,
    which gains its closing paragraph.

- **End-to-end tests to a specification: the new `e2e` module**
  ([decision 0037](docs/decisions/0037-end-to-end-tests.md)).
  - **`/adf-dev:e2e`** sets up, audits, or extends a project's suite. It carries a
    `SPECIFICATION.md`, each requirement with an ID, and no templates: the project writes its suite
    to it, and `make smoke` passing in each local mode proves it.
  - **The engine:** Playwright Test, in TypeScript, with Chromium, in `e2e/` with its own
    `package.json`, pinned exactly.
  - **The commands:** `make e2e` (`t=<file>`, `g=<title>`) and `make smoke`, against the checkout's
    own stack. In Docker mode the suite runs in Playwright's image, in an `e2e` Compose service; in
    native mode, on the host.
  - **The smoke suite:** one `@smoke` test per critical flow, which the developer names in
    `e2e/README.md`, each seen failing before it's committed.
  - **The groundwork for a change's tests:** `.claude/rules/testing.md` gains § End-to-end, and
    `/write-tests` follows it. Tests find elements by role, wait with assertions, own their data, and
    never reach a real third party. A failure is diagnosed from what it kept, and flaky is broken.
  - **Fixes in `dev-env`'s templates:**
    - `ops/native/native.sh env` reports the running app's port, where it used to make up a free one
      when `.env` pinned none, so `make test` and `make e2e` reach the app;
    - the root `Makefile`'s `help` lists task names with digits (`e2e`).

  **Upgrade impact:**
  - **Every project:** merge for `.claude/rules/testing.md`. It gains § End-to-end, and its
    dedicated-port line now covers only tests that start a server of their own.
  - **Choosing `e2e`:** `/adf:upgrade` offers it. Run `modules/e2e/install.sh <repo>`, which merges
    its allow rules, add `e2e` to the stamp's `modules:`, and turn on `adf-dev` in a packaged
    install. Then run `/adf-dev:e2e set up` in a new session, after `/adf-dev:dev-env set up` with
    `docker`.
  - **Committed install:** additive for `.claude/skills/e2e/`, written by
    `scripts/build-committed.py --modules e2e`.
  - **With `docker`, any project that copied `dev-env`'s templates:** merge two fixes.
    - In `ops/native/native.sh`, `app_port` reads the running app's port first.
    - In the `Makefile`, `help`'s pattern is `/^[a-z][a-z0-9-]*:.*## /`.

- **A dispatched session moves into its task's worktree without a prompt**
  ([decision 0035](docs/decisions/0035-move-into-the-worktree-without-a-prompt.md)). In the desktop
  app, the new `approve-worktree-move.sh` hook approves `change_directory` when the folder is a
  linked worktree of the session's own repository. Every other folder still prompts. Empty
  `APPROVE_WORKTREE_MOVE` in `.claude/hooks/config.sh` turns it off.

  **Upgrade impact:**
  - **Packaged install:** none. The `adf` plugin carries the hook, on by default.
  - **Committed install:** additive for `.claude/hooks/approve-worktree-move.sh`, written by
    `scripts/build-committed.py`. Merge for `.claude/settings.json`, which wires it under
    `PreToolUse`, and for `.claude/hooks/config.sh`, whose new `APPROVE_WORKTREE_MOVE` line is
    optional.
  - **With parallel-agents:** merge for `docs/PARALLEL-AGENTS.md` § How a task gets its worktree,
    step 3.
  - **Both:** merge for `.claude/rules/claude-code.md`, whose enforced-guardrails table gains the
    hook's row.

## v2.1.0 — 2026-10-10 — Docker or native by a setting, one folder per target in `ops/`, and fewer prompts

A minor release ([decision 0017](docs/decisions/0017-semantic-versioning.md)): nothing stops working
until a team acts. The changes come from testing the framework in an adopting project.

- **The local environment runs in Docker or natively** (0034). `DEV_MODE` picks
  `ops/docker/Makefile` or `ops/native/Makefile`, which define the same tasks. `ops/` has one folder
  per target. `dev-env`'s `SPECIFICATION.md` states every requirement with an ID, and its templates
  are an example of it.
- **Fewer prompts.** The main checkout hands a task to `/dispatch` without asking first. An agent
  pushes, opens, edits, and comments on its draft pull request without a prompt (0033).
- **The base branch stays current.** `adf-worktree-rm` fast-forwards the main checkout after a merge,
  and the session context says when the base branch is behind origin's.

**Upgrading from v2.0.0:**

1. **Run `/adf:upgrade`.** It moves the pin to `v2.1.0` and, in one draft pull request, merges the
   project's layer as each entry below says:
   - `.claude/settings.json`'s pull-request permissions;
   - `AGENTS.md`'s first ground rule and its Branches line;
   - the rules `git-workflow.md`, `claude-code.md`, and `deployment.md`, which gains § Conformance;
   - `CONTRIBUTING.md`, `DEV-SETUP.md`, and, with parallel-agents, `PARALLEL-AGENTS.md`.

   A committed install also gets the release's machinery, written by `scripts/build-committed.py`.
2. **With the `docker` module,** once that pull request merges, run `/adf-dev:dev-env set up` in a new
   session, in a worktree in a hub (`/dev-env set up` in a committed install). It audits the stack
   against the specification and proposes the move, each gap by requirement ID, as a careful-lane
   change:
   - `ops/scripts/ports.sh` becomes `ops/docker/guard.sh`;
   - the `Makefile` splits into the shared part and `ops/docker/Makefile`, and native mode is added;
   - `.env.example` gains `DEV_MODE=` and `SERVICES=`.

   It never copies the templates over the project's files. Until it runs, the v2.0.0 stack keeps
   working.
3. **With `docker` and `parallel-agents`,** `/adf-dev:dev-env worktrees` proposes the new
   `STOP_CMD`, which also stops an app running on the host.

Each entry below lists its own **Upgrade impact**.

### The main checkout dispatches without asking first

With the parallel-agents module, a command started in the main checkout, such as `/adf-dev:dev-env
set-up`, stopped at its hub check, told the developer to run `/adf:dispatch`, and asked whether to
run it. That was two prompts for one choice: the task chip `/adf:dispatch` offers already is where the
developer decides whether the task starts. Now the session dispatches straight away.

- **`/dispatch`** says to dispatch without asking, whether the developer typed the task or a
  command's hub check stopped it. A stopped command becomes the task as the developer typed it,
  arguments included, so the worker runs it in the worktree.
- **The hub checks** in `/dev-env`, `/connect`, `/upgrade`, and `/adopt` run `/adf:dispatch` with the
  command as the task, instead of pointing at it and stopping. `/dev-env` and `/connect` read nothing
  more in the main checkout.
- **The session-context and protect-hub hooks** tell a main-checkout session to dispatch a task
  without asking first.

**Upgrade impact:**

- **Overwrite**, in a committed install, `.claude/skills/dispatch/SKILL.md` (parallel-agents),
  `.claude/skills/dev-env/SKILL.md` (docker), `.claude/hooks/session-context.sh`, and
  `.claude/hooks/protect-hub.sh`: `scripts/build-committed.py` writes them. `/connect`, `/adopt`, and
  `/upgrade` run from their plugins.
- **Merge** `docs/PARALLEL-AGENTS.md` (parallel-agents): one paragraph in § How a task gets its
  worktree. Your § Shared services stays.
- **A packaged project:** nothing else to do. The plugin carries the rest with its pin.

### An agent keeps its draft pull request current without a prompt

([0033](docs/decisions/0033-pull-request-upkeep-without-prompts.md), amending [0005](docs/decisions/0005-outward-actions-and-draft-prs.md) and [0022](docs/decisions/0022-local-check-before-the-pull-request.md))

Testing in an adopting project, every routine update to a draft pull request stopped for a prompt:
the description after the local check, a summary after a fix, a note on CI. The developer approved
them all without reading. And the push and the draft, which decision 0022 meant to run on their own,
still prompted in the default permission mode, because no allow rule named them.

- **`.claude/settings.json`** allows `git push`, `gh pr create`, `gh pr edit`, and `gh pr comment`.
  `gh pr ready`, `gh pr merge`, `gh pr review`, issue writes, releases, and `gh api` writes still
  ask. `guard-git.sh` still blocks a push to a protected branch and a pull request opened without
  `--draft`.
- **`/stakeholder-update`** posts its comment only after the developer approves the draft in chat,
  since no prompt confirms it now.
- **`AGENTS.md`**, **`git-workflow.md`**, and **`claude-code.md`** describe the draft's upkeep as
  part of the exception to "nothing leaves this machine unless a human asks".

**Upgrade impact:**

- **Merge** `.claude/settings.json`: remove `Bash(gh pr edit *)` and `Bash(gh pr comment *)` from
  `permissions.ask`, and add `Bash(git push)`, `Bash(git push *)`, `Bash(gh pr create *)`,
  `Bash(gh pr edit *)`, and `Bash(gh pr comment *)` to `permissions.allow`. A team that wants these
  to keep prompting leaves the file as it is.
- **Merge** `AGENTS.md` (the "Nothing leaves this machine" line in § Ground rules),
  `.claude/rules/git-workflow.md` (§ Outward actions), and `.claude/rules/claude-code.md` (the first
  guardrail row and the `/stakeholder-update` sentence below the table).
- **Overwrite** `.claude/skills/stakeholder-update/SKILL.md` and `.claude/hooks/README.md` in a
  committed install: `scripts/build-committed.py` writes them. A packaged project gets them with
  its pin.

### The base branch is updated locally after a merge, and a branch starts from an updated one

Nothing in the process updated the local base branch after a pull request merged. A new branch
created from a stale `main` started from old code. With parallel-agents the worktree scripts branch
from `origin/<base>`, but the main checkout itself stayed behind. The dispatcher's `ls specs/` missed
features merged since, every dispatched session read an old `AGENTS.md` before moving, and
`git branch -d` checked merges against the stale `main`.

- **`adf-worktree-rm`** (`worktree-rm.sh`) fast-forwards the main checkout's base branch to
  origin's after removing a task's worktree, then deletes the branch. It does this only on the
  base branch, with no uncommitted changes, and only as a fast-forward; otherwise it says why it
  didn't. The bounded `git fetch` it shares with `worktree-new.sh` moves to `_worktree-lib.sh`.
- **The session-context hook** says, on the base branch, how many commits it is behind origin's, as
  of the last fetch. It runs no network call.
- **`/dispatch`** runs `git pull --ff-only` when the session context says the base branch is behind,
  so `specs/` lists what has merged. That's the one command a dispatcher runs.
- **`git-workflow.md`, `AGENTS.md` § Delivery rules, and `CONTRIBUTING.md`:** branch from an
  up-to-date base (`git pull --ff-only` first), and after the merge update the base locally, then
  delete the branch.

**Upgrade impact:**

- **Merge** `.claude/rules/git-workflow.md` (§ Branches), `AGENTS.md` (the Branches line in
  § Delivery rules), and `CONTRIBUTING.md` (the line after the branching models).
- **Overwrite**, in a committed install, `.claude/hooks/session-context.sh`,
  `.claude/skills/dispatch/SKILL.md`, and, with parallel-agents, `ops/agent/worktree-rm.sh`,
  `worktree-new.sh`, and `_worktree-lib.sh` when the team never edited them. A packaged project gets
  the hook, the skill, and `adf-worktree-rm` with its pin.
- **Merge** `docs/PARALLEL-AGENTS.md`: the `worktree-rm.sh` row of the commands table.

### The local environment runs in Docker or natively, and `ops/` has one folder per target

([0034](docs/decisions/0034-local-environment-modes.md), amending [0032](docs/decisions/0032-local-environment-layout.md))

`make native` ran the app on the host in the foreground, and every other task assumed Docker. A
developer who worked natively typed different commands. An agent or a worktree couldn't start the
native app at all, because `make native` never returned. And `ops/` was organized by kind of file
(`ops/scripts/`), so one target's files sat in several folders, and a deployment target had no place
of its own.

- **One folder per target in `ops/`.** Each target keeps its make file, scripts, images, and config
  together:
  - `ops/docker/`: `Makefile`, `guard.sh`, and each service's image in `ops/docker/<service>/`;
  - `ops/native/`: `Makefile`, `native.sh`, and its git-ignored `.run/`;
  - `ops/agent/`: parallel-agents;
  - any deployment target the project adds, such as `ops/vercel/` or `ops/ecs/`. `deployment.md`
    holds the convention; the framework ships no provider's files.

  A file a tool reads from a fixed place stays there: `compose.yaml`, `vercel.json`, `.github/`.
  `ops/scripts/` goes.
- **One make file per local mode.** The root `Makefile` keeps what both modes share and loads
  `ops/<DEV_MODE>/Makefile`. Each defines the same tasks: `up`, `down`, `build`, `ps`, `logs`,
  `urls`, `test`, `lint`, and `reset`, plus `shell` in Docker mode and `services` in native mode. A
  folder without a `Makefile`, such as `ops/agent/`, isn't a mode. A mode's `Makefile` run on its
  own stops and says to run `make` from the root.
- **`DEV_MODE` picks the mode.** Each checkout sets it in `.env`. The project's default is
  `DEFAULT_MODE` in the `Makefile`, and `make up DEV_MODE=native` overrides both for one command.
  `make help` names the mode in force.
- **Native `make up` starts the app in the background** with `ops/native/native.sh`, running
  `NATIVE_CMD` from `ops/native/Makefile`. It waits until the app answers, or fails with the end of
  its log, and `make down` stops it. `make native` goes: the mode replaces it.
- **Docker Compose is the one source of where a service is.** `ops/scripts/ports.sh` and the
  `PORTS` setting go, since they restated `compose.yaml`. `make urls` prints `docker compose ps`:
  each service, its published ports, and its health, plus the app's URL. Native mode's `native.sh`
  exports each backing service's published port as `<SERVICE>_PORT`. The one job that needs a
  script stays, alone, as `ops/docker/guard.sh`: it keeps a worktree with a copied `.env` off the
  main checkout's stack.
- **`SERVICES` picks the backing services native mode runs in Docker,** the way `DEV_MODE` picks the
  mode. The command line wins, then the shell, then the checkout's `.env`, then `DEFAULT_SERVICES` in
  `ops/native/Makefile`. A developer who runs some on the host sets their own list in `.env`
  (`SERVICES=postgres`) and pins those services' ports. `SERVICES=none` means no Docker at all.
- **The band above the prompt** shows the native app's URL, read from `ops/native/.run/app.env`.
- **A specification, with the templates as its example.** `dev-env`'s `SPECIFICATION.md` states
  each requirement with an ID: layout `L`, command surface `C`, modes `M`, ports `P`, Compose `D`,
  variables `V`, worktrees `W`, and deployment targets `T`. It also says where each fact lives and
  the order an audit checks. `/dev-env` writes a stack to it and audits one against it, naming each
  gap by ID. `/adf:adopt` and `/adf:upgrade` hand a project to `/dev-env` and never copy the
  templates over its files. A project records a deliberate departure in `deployment.md`
  § Conformance. The static check reads the required tasks from the specification.
- **`/dev-env`** fills each mode's commands in set up, flags `ops/` folders by kind of file and a
  `Makefile` with its own native targets in an audit, and in worktrees mode proposes a `STOP_CMD`
  that also stops a native app.

**Upgrade impact:**

- **Merge**, in a project with the docker module, the stack `/dev-env` wrote:
  - replace `ops/scripts/ports.sh` with `ops/docker/guard.sh`, executable, and drop `PORTS` from the
    `Makefile`;
  - move the `Makefile`'s Docker tasks to `ops/docker/Makefile`, add `ops/native/Makefile` with the
    project's native commands, and keep the shared part and the mode block in the `Makefile`;
  - add `ops/native/native.sh` and make it executable;
  - add `DEV_MODE=` and `SERVICES=` to `.env.example`;
  - add `ops/native/.run/` to `.gitignore` and to `ops/docker/web/Dockerfile.dockerignore`;
  - update whatever names `ops/scripts/`: CI, docs, other scripts.

  Running `/adf-dev:dev-env set up` audits the stack and proposes these changes.
- **Merge** `.claude/rules/deployment.md` (§ Command surface, § Docker, and the new § Conformance),
  `docs/getting-started/DEV-SETUP.md` (§ 6 and the command surface), and the `LOCAL_URL` comment in
  `.claude/hooks/config.sh`. Replace any `make native` the project's docs name with
  `DEV_MODE=native` and `make up`.
- **Overwrite** `.claude/skills/dev-env/` in a committed install: `scripts/build-committed.py` writes
  it, `SPECIFICATION.md` and the templates included. A packaged project gets it, and the band, with
  its pin.
- With parallel-agents, change `STOP_CMD` in `ops/agent/worktree.conf` to
  `"ops/native/native.sh stop; docker compose down -v"` once `native.sh` is in.

## v2.0.0 — 2026-10-09 — The plugin is `adf`, and `AGENTS.md` is the one instruction file

A major release: every project acts once. The framework's plugin `aplyca-adf` is now `adf`, a project
keeps no `CLAUDE.md` or `GEMINI.md`, and the parallel-agents module moves to `ops/agent/`.

- **One plugin per concern** (0023): `adf` for the process, `adf-dev` for development (the docker
  module's `/dev-env`, and the local environment's URL above the prompt, 0026), and `adf-connect` for
  trackers and services (`/connect`).
- **`AGENTS.md` is the one instruction file** (0024, 0025). Claude Code's own layer is the rule
  `.claude/rules/claude-code.md`, and Gemini CLI is pointed at `AGENTS.md`.
- **The local environment's conventions** (0032): `compose.yaml` and a `Makefile` at the root,
  operational code in `ops/`, and ports Docker picks.
- **The plugins are the machinery's source** (0028). `scripts/build-committed.py` writes a committed
  install from them. The parallel-agents scripts are `adf`'s commands (0027), and the `/deep-*`
  workflows carry the checklists and steps their agents follow (0029, 0030).
- **A project changes an agent's model in its own rule** (0031). The release also carries fixes from
  a prompt audit and from a sweep for paths only a committed install has.

**Upgrading from v1.x**, in this order:

1. **Update Claude Code** to v2.1.281 or later on every machine and CI job (`claude update`). With no
   `CLAUDE.md`, a project relies on Claude Code reading `AGENTS.md` natively.
2. **Run `/aplyca-adf:upgrade`,** the plugin's v1 name, which the project still has. It moves the pin
   to `v2.0.0` and, in one draft pull request:
   1. **renames the plugin:** `aplyca-adf@aplyca` becomes `adf@aplyca` in `enabledPlugins`, and in a
      packaged project's read rule; every `/aplyca-adf:` and `@aplyca-adf:` the project names becomes
      `/adf:` and `@adf:`;
   2. **moves `CLAUDE.md`:** the stamp goes to `AGENTS.md`'s first line, and the Claude Code layer and
      the names note go to `.claude/rules/claude-code.md`. The team's other additions go to `AGENTS.md`,
      and then `CLAUDE.md` is deleted;
   3. **deletes `GEMINI.md`,** moving any content the team added first, and adds
      `.gemini/settings.json` for a team on Gemini CLI;
   4. **with the parallel-agents module:** a packaged project deletes the worktree scripts it never
      edited, which `adf`'s `adf-worktree-*` commands replace. Then either install runs
      `git mv scripts/agent ops/agent` and fixes the paths that name the folder;
   5. **in a committed project,** writes the release's machinery with `scripts/build-committed.py`. An
      agent whose `model:` the team changed first gets a row in `.claude/rules/claude-code.md`
      § Agent model overrides;
   6. **merges the project's layer** as each entry below says: `AGENTS.md`, the rules, `config.sh`
      (`LOCAL_URL`, `LOCAL_SERVICE`), `DEV-SETUP.md`, and `README.md`.
3. **After the merge, each developer:**
   - runs `/plugin install adf@aplyca` once, then
     `claude plugin uninstall aplyca-adf@aplyca --scope project`;
   - removes any `CLAUDE.md` above the repository and any `CLAUDE.local.md` in it, or sets
     **Project instructions** to `claude-md-and-agents-md` in `/config`. The session-context hook warns
     about either file.
4. **Optional:**
   - `"adf-dev@aplyca": true` adds the URL band, which needs Claude Code v2.1.287 in a terminal, or the
     desktop app from v2.1.286. With the docker module, it also brings `/adf-dev:dev-env`; its
     `set up` mode audits the stack against the new conventions.
   - `"adf-connect@aplyca": true` adds `/adf-connect:connect`.

Each entry below lists its own **Upgrade impact**.

### The local environment: `compose.yaml` and a `Makefile` at the root, operational code in `ops/`, ports Docker picks

([0032](docs/decisions/0032-local-environment-layout.md))

The docker module's `/dev-env` drafted a Compose stack from loose conventions, with a fixed default
port. The skeleton's files listed fixed ports and said to copy `.env.example` to `.env.local`, which
Compose never reads. No convention said where operational code goes, how containers get their
variables, or which commands people and agents share, and nothing ran the app outside Docker.

- **The conventions,** which `/dev-env` and the skeleton's `deployment.md` now state:
  - `compose.yaml` at the root, the one Compose entry point. The root holds only it, the `Makefile`,
    `.env`, and `.env.example`.
  - Operational code in `ops/`: `ops/docker/<service>/` for Dockerfiles and service config,
    `ops/scripts/` for helpers, `ops/agent/` for the parallel-agents module.
  - A `Makefile` as the command surface: `help`, `env`, `up`, `down`, `build`, `ps`, `logs`, `urls`,
    `shell`, `services`, `native`, `test`, `lint`, `reset`.
  - Three levels of variables: `.env`, which Compose reads; each service's `environment:`, in container
    form; and `.env.example`. No `env_file:`.
  - Ports Docker picks: `"127.0.0.1:${<NAME>_PORT:-}:<port>"`, empty in `.env.example`, so any number of
    checkouts and worktrees run side by side. `make urls` shows where each service is; a developer pins
    a port in `.env` when the app must know its own URL.
  - A native option: `make native` runs the app on the host against the backing services in Docker.
- **`/dev-env` carries templates** (`templates/`): `compose.yaml`, `Makefile`, `.env.example`,
  `ops/docker/web/Dockerfile` with its `.dockerignore`, and `ops/scripts/ports.sh`, which looks up the
  ports Docker picked, hands the backing services' ports to the app on the host, and stops a worktree
  from running the main checkout's stack through a copied `.env`. **Set up** writes a missing stack from
  them, or audits an existing one and proposes the move as a careful-lane change. A new **native** mode
  runs the app on the host. **Worktrees** need no port slots: `PORT_SLOTS=0`,
  `ENV_OVERRIDES='COMPOSE_PROJECT_NAME=${PROJECT}'`, `START_CMD="make up"`, `ENV_INFO_CMD="make urls"`.
- **The band looks up the port Docker picked.** With `LOCAL_SERVICE` set in `.claude/hooks/config.sh`
  (`web:3000`) and no `APP_PORT` pinned, `adf-dev`'s mod runs one read-only command,
  `docker compose port <service> <port>` — the one exception to 0026's "mods run no process", which the
  static check holds to that argument vector.
- **The docker module's permissions** allow exactly `make help`, `make ps`, `make urls`, and
  `make logs`, and ask before any `make` command that names `reset`.
- **The parallel-agents module moves from `scripts/agent/` to `ops/agent/`.** `module.json` names the old
  folder in a new `moved_from` key. The `adf-worktree-*` commands, the session-context and protect-hub
  hooks, `/adf:dispatch`, `/adf-connect:connect`, `/adf-dev:dev-env`, and the band read `ops/agent/`
  first and `scripts/agent/` after it, until the next major release.
- **Fixed:** `/adopt`, `/upgrade`, `README.md`, and `modules/README.md` said the docker module copies
  files; it has none. The skeleton's `DEV-SETUP.md` and `README.md` say `.env`, not `.env.local`, and
  no longer show fixed ports.

**Upgrade impact:**

- **Migration (parallel-agents), in either install:** `/adf:upgrade` runs `git mv scripts/agent ops/agent`,
  fixes any `*_CMD` or `ENV_INFO_CMD` in `worktree.conf` and the comment in `.worktreeinclude` that name
  `scripts/agent/`, renames the scripts in `AGENTS.md` § Quick reference for a committed install, and
  updates the other mentions `git grep scripts/agent` finds. A packaged project keeps working before the
  move: the commands and hooks read either folder.
- **Overwrite** in a committed install: `.claude/skills/dev-env/` (now with `templates/`),
  `.claude/skills/dispatch/SKILL.md`, `.claude/hooks/_lib.sh`, `session-context.sh`, `protect-hub.sh`,
  and the module's scripts, at `ops/agent/`.
- **Merge:** `.claude/rules/deployment.md` (its `paths:` and sections), `.claude/rules/claude-code.md`,
  `docs/getting-started/DEV-SETUP.md`, `README.md`, `AGENTS.md` (the Quick reference and the
  constitution example), `.claude/hooks/config.sh` (the new `LOCAL_SERVICE`), `docs/infrastructure/OVERVIEW.md`,
  `ops/agent/worktree.conf` (comments and examples), `.worktreeinclude`, and `docs/PARALLEL-AGENTS.md`.
  Rerun `modules/docker/install.sh` for the `make` rules.
- **Optional (docker):** in a new session, `/adf-dev:dev-env set up` (committed: `/dev-env set up`)
  audits the stack and proposes moving it to the conventions; with parallel-agents,
  `/dev-env worktrees` proposes the new `worktree.conf` values.

### The drift sweep's auditors return the schema, and carried sections end where their heading's section ends

Follow-ups to 0029 and 0030, which carry an agent's checklist or a skill's steps into a plugin workflow.

- **Each `deep-drift-sweep` auditor returns its findings in the response schema.** The steps it follows end
  with a written drift report, which the workflow didn't use. The auditor's prompt now says to return
  the same findings through the schema instead, in both installs.
- **A carried section ends at the next real heading.** The build took a section up to the first line
  starting with `## `, including one inside a code block, such as a sample report. That cut the section
  short with no error. Now a heading inside a fenced block doesn't count, and a fence that never closes
  fails the build.
- **Only a line whose value is a carried section's is treated as one.** Any `const <NAME>_STEPS` or
  `const <NAME>_CHECKLIST` line counted. A workflow's own constant with one of those names, such as
  `MAX_STEPS`, failed the build.
- **A static check finds a committed install's paths in the plugins' text.** The skills a committed
  install carries, the agents, the reference docs, and the hooks may name `.claude/agents/`,
  `.claude/workflows/`, `.claude/skills/`, `agent.md`, or a hook script in `.claude/hooks/` only in the
  Step 0 or where the text says it's about a committed install. A packaged project has none of them.
  The check fails on the nine mentions that the last four changes fixed by hand.

**Upgrade impact:**

- **Overwrite** `.claude/workflows/deep-drift-sweep.js` in a committed install: one line added to the
  auditor's prompt.
- **A packaged project:** nothing to do.

### The hooks name themselves, not a committed install's folder

Two of the hooks' messages placed the script in `.claude/hooks/`, a folder that, in a packaged project
(the default install), holds only `config.sh`: the hooks run from the `adf` plugin's `hooks/`.

- **A blocked call** reads `Blocked by the guard-git hook: …`, not
  `Blocked by .claude/hooks/guard-git.sh: …`. The same goes for every hook that blocks.
- **The session's context** opens with `Session context (the session-context hook):`, not
  `Session context (.claude/hooks/session-context.sh):`.

**Upgrade impact:**

- **Overwrite** `.claude/hooks/_lib.sh` and `.claude/hooks/session-context.sh` in a committed install:
  two labels, no behavior changed.
- **A packaged project:** nothing to do.

### A project changes an agent's model in its own rule, in either install

([0031](docs/decisions/0031-agent-model-overrides-in-the-project-rule.md))

The docs said to change an agent's tier by editing its `agent.md`. A packaged project, the default
install, has no such file: its agents are the `adf` plugin's, and an update replaces them.
`docs/UPGRADING.md` also said to record the override in `CLAUDE.md`, which no project has since v2.0.0.

- **An override is a row in `.claude/rules/claude-code.md`,** under "Agent model overrides": the
  agent, its model, and why. The session passes that model when it spawns the agent, and Claude Code
  ranks a model passed at spawn time above the agent's `model:`. Upgrades merge the rule rather than
  overwrite it. `docs/COST-MODEL.md` § Per-agent recommendations gives the format. A committed project
  can still edit `agent.md` too, but an upgrade overwrites that file.
- **`docs/COST-MODEL.md` names what doesn't change one agent's tier:**
  - `CLAUDE_CODE_SUBAGENT_MODEL`, which yields to every framework agent's `model:`; with
    `CLAUDE_CODE_SUBAGENT_MODEL_FORCE=1` it moves all of them;
  - the `ANTHROPIC_DEFAULT_*_MODEL` alias variables, which affect the whole session;
  - a project agent with a plugin agent's name, which sits beside the plugin's.

  Its "Agent frontmatter" line no longer suggests running `@adf:code-reviewer` and
  `@adf:security-reviewer` on `haiku`; the framework runs them on `sonnet`.
- **`/adf:orchestrate`** keeps each agent's tier unless the project's rules record an override for it.
- **`/adf:upgrade`,** switching a committed project to packaged, removes an agent whose only edit is
  its `model:`, and moves that model into the rule.
- **`docs/AGENTS-REFERENCE.md` and `docs/UPGRADING.md`** give the same procedure. `UPGRADING.md` no
  longer names `CLAUDE.md`.

**Upgrade impact:**

- **Overwrite** `docs/COST-MODEL.md` and `.claude/skills/orchestrate/SKILL.md` in a committed install.
- **Migration** (committed install, only if the team changed an agent's `model:`): before overwriting
  `.claude/agents/`, add a row for it to `.claude/rules/claude-code.md` § Agent model overrides, with
  the reason. The format is in `docs/COST-MODEL.md` § Per-agent recommendations.
- **A packaged project:** nothing to do. To change an agent's tier, add the row.

### `/orchestrate` names the `/deep-*` workflows without their folder

`/orchestrate`'s "Not a dynamic workflow" note placed the `/deep-*` workflows "in `.claude/workflows/`",
a folder a packaged project doesn't have: in the default install, the workflows are the `adf` plugin's.
The note already names each one (`/adf:deep-review`, `/adf:deep-spec-analysis`,
`/adf:deep-context-audit`, `/adf:deep-drift-sweep`), so it now drops the folder.

**Upgrade impact:**

- **Overwrite** `.claude/skills/orchestrate/SKILL.md` in a committed install: one line, no guidance
  changed.
- **A packaged project:** nothing to do.

### The cost model names agents, workflows, and skills, not the folders a committed install keeps them in

`docs/COST-MODEL.md` pointed at three folders a packaged project doesn't have: the agents' defaults were
"in `.claude/agents/`", the `/deep-*` workflows "in `.claude/workflows/`", and a loaded skill was
`.claude/skills/<name>/SKILL.md` in the prompt-caching table. In the default install, the agents are
the `adf` plugin's, the workflows too, and a skill's `SKILL.md` is the plugin's copy.

- **Per-agent recommendations** introduces its table as the current defaults by agent. The table already
  names each one: `@adf:code-reviewer` and the rest, which a committed project's copy reads as
  `@code-reviewer`.
- **Dynamic workflows** names the `/deep-*` workflows without their folder.
- **The prompt-caching table** lists a loaded skill as "its `SKILL.md`".

**Upgrade impact:**

- **Overwrite** `docs/COST-MODEL.md` in a committed install, a framework reference doc: three lines,
  none of them guidance that changed.
- **A packaged project:** nothing to do.

### `deep-drift-sweep` carries the steps its auditors follow

([0030](docs/decisions/0030-workflows-carry-skill-steps.md))

Each auditor was told to follow the method in `.claude/skills/spec-drift/SKILL.md`. A packaged project
has no such file, and a workflow can't reach the plugin's skills. So in the default install, the
auditors worked from the prompt's one-paragraph summary.

- **The plugin's `deep-drift-sweep` carries the skill's steps:** `const SPEC_DRIFT_STEPS` holds the
  `## Steps` section of `spec-drift`'s `SKILL.md`, and each auditor's prompt ends with it.
- **A committed project's copy points at its own skill,** so a team that edits its `/spec-drift` still
  gets the edit in its sweeps.
- **`scripts/build-plugins.sh` keeps the text equal to the skill's,** as it does for the agents'
  checklists (0029). A `const <SKILL>_STEPS` line carries the `## Steps` section of one of `adf`'s
  own skills.
- **The static check covers `.claude/skills/` paths too.** It fails when a plugin workflow names a
  `.claude/agents/` or `.claude/skills/` path that a packaged project lacks.
- **The spec model names the playbooks by skill.** Its "Related" list named
  `.claude/skills/write-spec/`, `write-plan/`, and `implement/`. It now names `/adf:write-spec`,
  `/adf:write-plan`, and `/adf:implement`, which a committed project's copy reads as `/write-spec`,
  `/write-plan`, and `/implement`.

**Upgrade impact:**

- **Overwrite** `.claude/workflows/deep-drift-sweep.js` in a committed install: each auditor's prompt
  ends with "Follow the steps in `.claude/skills/spec-drift/SKILL.md`."
- **Overwrite** `docs/SPEC-MODEL.md` in a committed install, a framework reference doc: one line in
  "Related".
- **A packaged project:** nothing to do. The plugin's `deep-drift-sweep` now gives its auditors the
  steps.

### `deep-review` carries the checklists its security and UX lenses follow

([0029](docs/decisions/0029-workflows-carry-agent-checklists.md))

The security and UX lenses sent their reviewers to `.claude/agents/security-reviewer/agent.md` and
`.claude/agents/ux-reviewer/agent.md`. A packaged project has neither file, and a workflow can't reach
the plugin's agents. So in the default install, these two lenses ran without their checklists.

- **The plugin's `deep-review` carries each checklist's text:** `const SECURITY_REVIEWER_CHECKLIST`
  and `const UX_REVIEWER_CHECKLIST` hold the agent's `## … checklist` section, and the lens's prompt
  ends with it.
- **A committed project's copy points at its own agents,** so a team that edits a checklist still
  gets the edit in its deep reviews.
- **`scripts/build-plugins.sh` keeps the text equal to the agent's,** as it does for the spec model.
  The round trip fails on a stale line.
- **A static check** fails when a plugin workflow names a `.claude/agents/` path that a packaged
  project lacks.

**Upgrade impact:**

- **Overwrite** `.claude/workflows/deep-review.js` in a committed install: each of the two lenses
  ends with "Follow the checklist in `.claude/agents/<name>/agent.md`."
- **A packaged project:** nothing to do. The plugin's `deep-review` now gives these lenses the
  checklists.

### The plugins are the machinery's source; a committed install is written from them

([0028](docs/decisions/0028-plugins-are-the-source.md))

The repository kept every skill, agent, workflow, hook script, and reference doc twice: in
`skeleton/`, and generated into the plugins. Now the plugins are the only copy:

- **`plugins/adf/` and `plugins/adf-dev/` are edited by hand,** in the form a packaged project loads:
  `/adf:triage`, `@adf:code-reviewer`, `${CLAUDE_PLUGIN_ROOT}/docs/…`, a Step 0 per skill and agent.
- **`skeleton/` is the project's layer:** `AGENTS.md`, the rules, the settings, `config.sh`, the docs
  templates, `specs/`. A module's `files/` holds only what a project commits, and its `module.json`
  lists the skills its plugin carries.
- **`scripts/build-committed.py` writes a committed install:** the machinery, with the given modules'
  skills, never overwriting a file. `/adopt`, `/upgrade`, and `docs/SETUP.md` run it.
- **A round trip keeps the forms together.** Every carried file must come back unchanged from its
  committed form; `build-committed.py --check` shows what a file should read.
- **`scripts/build-plugins.sh` generates only** the module commands in `bin/`, the spec model in
  `adf`'s workflows, and the plugins' versions.
- **`link-reference-docs.py`** links the reference docs in `plugins/adf/docs/` at a pin from v2.0.0
  on, and moves an older pin's `skeleton/docs/` links there.
- **The evals** test the committed copy the script writes: the hooks run, and the skills, agents, and
  workflows are checked as a committed project keeps them.

**Upgrade impact:**

- **A committed project gets the same files.** The one change is **Overwrite**
  `.claude/skills/dispatch/SKILL.md`: its checklist names the worktree script by its path.
- **A packaged project:** nothing.
- **Upgrading a committed project by hand** writes the new release's machinery with
  `build-committed.py` into an empty folder and copies it over (`docs/UPGRADING.md` § 4);
  `/adf:upgrade` does it.

### The worktree scripts are the plugin's commands: `adf-worktree-new`, `-ls`, `-rm`

([0027](docs/decisions/0027-worktree-scripts-as-plugin-commands.md))

The parallel-agents scripts are machinery no project edits, so a packaged project stops committing
them:

- **`adf` carries them as commands** in its `bin/`, which Claude Code puts on the Bash tool's PATH:
  `adf-worktree-new`, `adf-worktree-ls`, and `adf-worktree-rm`, with the scripts' arguments. Each one
  carries the scripts' helper and reads the project's `scripts/agent/worktree.conf`, which stays.
- **They act only where they should.** Without `scripts/agent/`, a command says the project doesn't
  use the module and stops. Where a committed install keeps its script, the command runs that one.
- **The module's settings show it's installed.** The hooks, `/dispatch`, `/dev-env`, `/connect`, and
  the install prompt check for `scripts/agent/worktree.conf`, not the script, in either install.
- **The plugin's copies name the commands.** A packaged session's worker creates its worktree with
  `adf-worktree-new <branch> --no-start`.
- **The build learns module commands:** a module's `module.json` lists them under `commands`, and
  `scripts/build-plugins.sh` generates them.
- **A developer's own terminal doesn't have them** in a packaged project: go through `/adf:dispatch`,
  or ask Claude to list or remove a worktree.

**Upgrade impact:**

- **Overwrite** `.claude/hooks/protect-hub.sh` and `.claude/hooks/session-context.sh`, and, in a
  committed install, the `dispatch` and `dev-env` skills.
- **Merge** `docs/PARALLEL-AGENTS.md` (one paragraph under § The scripts).
- **Migration**, a packaged project with the parallel-agents module (`/adf:upgrade` does it):
  1. Delete `worktree-new.sh`, `worktree-ls.sh`, `worktree-rm.sh`, and `_worktree-lib.sh` from
     `scripts/agent/` when none changed since the old release; keep `worktree.conf`. If the team
     edited one, the four stay together, and the commands run them.
  2. Name the commands where the project names the scripts: `AGENTS.md` § Quick reference and any
     other doc of the project's.
  3. Add the commands' sentence of `docs/SETUP.md`'s names note to `.claude/rules/claude-code.md`.
- A committed project keeps its scripts and needs nothing else.

### Instruction text checked against the current models

A prompt audit of the skeleton against Claude Opus 5.5 and Sonnet 5.5 fixed facts the repository had
outgrown and a few lines written for older models:

- **Stale facts:** `AGENTS.md` no longer lists Gemini among the tools that read it natively — Gemini
  CLI reads it through `.gemini/settings.json`. `security.md` names the vulnerability auditors
  `pip-audit` and `govulncheck`, not `pip audit` and `go vet`. `/spec-drift` recommends a full change
  request, the workflow's current name.
- **One home for naming conventions:** `code-quality.md` points at `AGENTS.md` § Coding conventions,
  which `/init-project` customizes, instead of repeating its table.
- **`/init-project`** fills `LOCAL_URL` in `.claude/hooks/config.sh`.
- **No framework decision numbers in skill text:** `/open-pr` and `/dispatch` state their rule
  without "decision 00NN", which in an adopting project could name the project's own record.
- **`@debugger`:** no stack-specific list of common causes and no "do not skip steps" line; it
  suggests fixes for the root cause, since it fixes nothing itself.
- **`/stakeholder-update`** ends its turn with the draft: on current models, long text written just
  before a tool call can reach the developer only as a summary.

**Upgrade impact:**

- **Merge** `AGENTS.md`: one comment line, on the tools that read it natively.
- **Overwrite** `.claude/rules/code-quality.md` and `.claude/rules/security.md`. A project that
  edited the naming table in `code-quality.md` moves those conventions to `AGENTS.md` § Coding
  conventions first.
- **Overwrite** `/spec-drift`, `/stakeholder-update`, `/open-pr`, `/init-project`, `@debugger`, and
  the parallel-agents module's `/dispatch`.

### The local environment's URL above the prompt — the first mod, in `adf-dev`

([0026](docs/decisions/0026-display-only-mods.md))

With `adf-dev` turned on, a line above the prompt shows the local environment's URL — what the
developer opens for the local check before the pull request — and whether it answers (● or ○),
refreshed every 15 seconds and after each turn. `/local-url` says the same where nothing draws.

- **Where the URL comes from:** `LOCAL_URL`, a new setting in `.claude/hooks/config.sh`, or, with the
  parallel-agents module, the worktree's `READY_URL` with its own `APP_PORT`. `/adopt` and
  `/dev-env set up` fill `LOCAL_URL`.
- **Display-only:** the mod reads those files — only `APP_PORT` from the env file — and requests the
  URL; it never acts on a tool call or a prompt. A static check holds every framework mod to that and
  to having tests, which `run-evals.sh` runs with `claude plugin test` where the CLI is installed.
- **Requirements:** Claude Code v2.1.287 or later in a terminal, or the desktop app from v2.1.286. It
  works in a committed install too, with `adf-dev` turned on.
- **Framework-internal:** the hook-wiring check now reads a `hooks.json` that holds `modules`. It
  used to crash quietly on one and pass.

**Upgrade impact:**

- **Merge** `.claude/hooks/config.sh`: the new `LOCAL_URL` setting, empty by default.
- **Merge** `.claude/rules/claude-code.md`: one bullet on where the URL lives.
- **Overwrite** `/dev-env` (the docker module), which now fills `LOCAL_URL`.
- **Additive** to use it: `"adf-dev@aplyca": true` in `enabledPlugins`.

### No `GEMINI.md`: Antigravity reads `AGENTS.md`, and Gemini CLI is pointed at it

([0025](docs/decisions/0025-no-gemini-md.md))

Antigravity reads `AGENTS.md` natively, and loads a `GEMINI.md` beside it. The skeleton's `GEMINI.md`
imported `AGENTS.md`, restated its workflow, and pointed at Antigravity's legacy `.agent/` paths, so
it only repeated `AGENTS.md`. The skeleton drops it:

- **`.gemini/settings.json`** points Gemini CLI at `AGENTS.md` (`context.fileName`).
- **`.agents/skills`** still links Antigravity to Claude Code's skills.
- **`/adopt` and `/upgrade`** move a customized `GEMINI.md`: shared notes into `AGENTS.md`,
  Antigravity-only ones into `.agents/rules/antigravity.md` (`trigger: always_on`).
- **`context-audit` and `deep-context-audit`** report a `GEMINI.md` as a finding.

**Upgrade impact:**

- **Overwrite** `context-audit` and `deep-context-audit`.
- **Additive** `.gemini/settings.json`, for a team on Gemini CLI.
- **Merge** `AGENTS.md`'s header comment, and `MEMORY-STRATEGY.md` and `MCP-INTEGRATION.md` in a
  committed install.
- **Migration:** delete `GEMINI.md` when it's unchanged; otherwise move its content as above, then
  delete it.

### No `CLAUDE.md`: Claude Code reads `AGENTS.md`, and its own layer is a rule

([0024](docs/decisions/0024-agents-md-only.md))

Claude Code reads `AGENTS.md` natively, and reads a `CLAUDE.md` *instead* of it when one exists. So
the skeleton has no `CLAUDE.md` any more:

- **The Claude Code layer** — skills, agents, workflows, guardrails, lanes, cost, memory — is
  `.claude/rules/claude-code.md`. It's a rule without `paths:`, so it loads in every session, and
  other tools never read it.
- **The stamp is `AGENTS.md`'s first line.** The hooks, `/upgrade`, `/dev-env`, `/adopt`, and the
  install prompt read it there, and still read `CLAUDE.md`'s for a project not yet moved.
- **Step 0 of every plugin skill and agent** checks the project's instructions for the packaged note,
  not a named file.
- **The session-context hook warns** when a `CLAUDE.md` or `CLAUDE.local.md` in the project or a folder
  above it would replace `AGENTS.md`. It stays quiet when a `CLAUDE.md` still imports `AGENTS.md`, or
  the developer's settings load both.
- **`link-reference-docs.py`** also rewrites the committed rules, now that one of them names the
  reference docs.
- **Nested `AGENTS.md` files** — one per module in a monorepo — now reach Claude Code too.
- **This repository's own instructions** are `AGENTS.md`.

**Upgrade impact:**

- **Overwrite** `.claude/hooks/_lib.sh` and `.claude/hooks/session-context.sh`, and the skills and
  agents that named `CLAUDE.md`: `init-project`, `context-audit`, `evaluate`, `code-reviewer`, and
  `deep-context-audit`.
- **Additive** `.claude/rules/claude-code.md`.
- **Merge:** `AGENTS.md` (the stamp on its first line, and its header comment), `DEV-SETUP.md` (one
  paragraph), `README.md`, `MEMORY-STRATEGY.md`, `COST-MODEL.md`, and `MCP-INTEGRATION.md` in a
  committed install.
- **Migration**, every project:
  1. Move the stamp from `CLAUDE.md`'s first line to `AGENTS.md`'s.
  2. Take the new `.claude/rules/claude-code.md`, and reapply the customizations from the project's
     `CLAUDE.md`. Its sections match, and the packaged names note goes with them.
  3. Move anything else the team added to `CLAUDE.md`: project facts to `AGENTS.md`, Claude-specific
     instructions to the rule.
  4. Delete `CLAUDE.md`.
  5. Each developer removes a `CLAUDE.md` above the repository or a `CLAUDE.local.md` in it, or sets
     **Project instructions** to `claude-md-and-agents-md` in `/config`.

### `adf-connect`: connect a tracker or a service with `/connect`

([0023](docs/decisions/0023-plugins-by-concern.md))

The third plugin, for trackers and services. `/adf-connect:connect <service>` connects the project to
Supabase, Vercel, Contentful, GitLab, Linear, or Jira through the service's official MCP server:

- **It writes the project's own configuration:** the `.mcp.json` entry and `enabledMcpjsonServers`.
- **Safe defaults:** read-only where the server allows it, a development project rather than
  production, and OAuth or a `${VARIABLE}` instead of a committed credential.
- **Only reads are pre-approved,** taken from the server's real tool names, so every write prompts.
- **It writes it down** in `DEV-SETUP.md`, and in `TRACKER-INTEGRATION.md` for a tracker.
- **It verifies** that the server connects, that its reads run without a prompt, and that a write
  prompts.

The servers stay in the project, not the plugin. A spike found that a plugin's server whose URL a
project leaves unset reports an error in every session, instead of staying off (decision 0023).
ClickUp keeps its module, and GitHub keeps the `gh` CLI. `/adf:adopt` and `/adf:upgrade` offer the
plugin when a project has such a tracker or services.

**Upgrade impact:**

- **Additive:** turn on `"adf-connect@aplyca": true` in `enabledPlugins` to use it, committed or
  packaged. It needs no read rule.

### Everything in English

The agentic development guide the framework implements, `docs/AgenticDevelopmentGuide.md`, is now
in English; it was the repository's one Spanish file. CONTRIBUTING gains the ground rule **Write
everything in English**, and a static check fails on Spanish text.

**Upgrade impact:** none — framework-internal (`docs/`, `evals/`, `CONTRIBUTING.md`).

### The framework's plugin is `adf`

([0023](docs/decisions/0023-plugins-by-concern.md))

`aplyca-adf` is now **`adf`**, so the commands typed most are shorter: `/adf:triage`,
`@adf:code-reviewer`. It's the process plugin beside `adf-dev`. The marketplace's `renames` map
(`aplyca-framework` → `aplyca-adf` → `adf`) lets Claude Code load the plugin under its new name and
rewrite `enabledPlugins` in the user, project, and local settings. `/upgrade` does the rest.

- **The plugin** moves to `plugins/adf/`. Its skills, agents, workflows, and hooks name each other
  `/adf:<name>` and `@adf:<name>`.
- **`/adf:upgrade`** recognizes both old names, `aplyca-adf@aplyca` and `aplyca-framework@aplyca`,
  and renames them everywhere the project names them.
- **`/adf:adopt`, the install prompt, `ADOPT.md`, and the docs** install `adf@aplyca`. The install
  prompt and `ADOPT.md` stop for a project that still enables `aplyca-adf@aplyca`, and send it to
  `/aplyca-adf:upgrade`.

**Upgrade impact:**

- **Overwrite** `.claude/hooks/_lib.sh`, `.claude/hooks/session-context.sh`, and
  `.claude/workflows/deep-spec-analysis.js` (comments only).
- **Merge** `docs/getting-started/DEV-SETUP.md`: one sentence names the plugin.
- **Migration**, every project, committed or packaged — in `.claude/settings.json`:
  1. `"aplyca-adf@aplyca": true` becomes `"adf@aplyca": true` in `enabledPlugins`.
  2. Packaged: `Read(~/.claude/plugins/cache/aplyca/aplyca-adf/**)` becomes
     `Read(~/.claude/plugins/cache/aplyca/adf/**)` in `permissions.allow`.
  3. Every `/aplyca-adf:` and `@aplyca-adf:` the project's files name becomes `/adf:` and `@adf:` —
     `CLAUDE.md`'s names note, `DEV-SETUP.md`'s key commands, and any doc of the team's (search for
     `aplyca-adf:`).
  4. After the merge, each developer runs `/plugin install adf@aplyca` once, then
     `claude plugin uninstall aplyca-adf@aplyca --scope project`.

### Plugins by concern, and the `docker` module in `adf-dev`

([0023](docs/decisions/0023-plugins-by-concern.md), amending 0009, 0016, 0017, and 0020)

Integrations and specialties now have a home, sorted by one test: what a project edits is committed
in a module, and machinery no project edits is packaged — in one plugin per concern. `aplyca-adf`
carries the process, the new `adf-dev` carries development, and `adf-connect` (trackers and services)
is planned. The decision record maps the requested additions — GitLab, Supabase, Vercel, Contentful,
Ibexa, performance, frontend — onto that test, and plans the core's rename to `adf` for v2.0.0.

- **A module names the plugin that carries its skills,** in `modules/<module>/module.json`:
  `parallel-agents` → `aplyca-adf`, `docker` → `adf-dev`. A packaged project with a development
  module turns `adf-dev` on beside `aplyca-adf`; a committed one copies the module's skills as before.
  Each skill acts only where the stamp names its module.
- **The new `docker` module.** `/dev-env` (packaged: `/adf-dev:dev-env`) works on the local Docker
  Compose stack:
  - sets it up from verified facts, written to `DEV-SETUP.md` and `AGENTS.md` § Quick reference;
  - gives each worktree its own stack with `parallel-agents` (`worktree.conf`);
  - diagnoses it in `/debug`'s order;
  - resets it smallest step first, never beyond this project.

  Its permission rules, merged by `modules/docker/install.sh`, let read-only docker commands run
  and make every command that deletes containers, volumes, or images ask.
- **`/adopt` and `/upgrade`** recommend the module when the local stack runs on Compose, and in a
  packaged install turn on `adf-dev@aplyca` with `Read(~/.claude/plugins/cache/aplyca/adf-dev/**)`.
- **Framework-internal:**
  - `scripts/build-aplyca-adf.sh` is now `scripts/build-plugins.sh`. It builds every plugin's
    generated paths and carries aplyca-adf's version into the others' manifests.
  - The static checks hold every plugin's version to the release, names unique across plugins, each
    module's skills in the plugin its `module.json` names, and `Bash` allow rules in a module to
    read-only commands.
  - CONTRIBUTING no longer says to bump the plugin's version on every change (0017).

**Upgrade impact:**

- **Additive** for a project that doesn't choose the module — `/aplyca-adf:upgrade` offers it.
- When chosen:
  - **Merge** `.claude/settings.json` through `modules/docker/install.sh`.
  - **Additive** `.claude/skills/dev-env/SKILL.md` in a committed install.
  - A packaged install commits no skill and adds two lines to `.claude/settings.json`:
    `"adf-dev@aplyca": true` and the read rule.
  - `/dev-env set up` then fills `DEV-SETUP.md`, the Quick reference, and `deployment.md`'s `paths:`
    (**Merge**).
- Nothing to migrate: `/dispatch` is still `/aplyca-adf:dispatch`.

### A dispatched session's title is the task's, without the branch

([0021](docs/decisions/0021-sibling-worktree-and-chip.md), amended)

`/dispatch` titles the task chip with the task's title alone — `Show the chosen topics after
signup`, not `feat/newsletter-signup-topics · Show the chosen topics after signup`. Once the new
session moves into its worktree, the desktop app shows that folder as the session's, and the folder
is named after the branch, so the title doesn't need to repeat it.

**Upgrade impact:**

- **Overwrite** `.claude/skills/dispatch/SKILL.md` (module; a packaged project gets it with its pin).
- **Merge** `docs/PARALLEL-AGENTS.md`: one sentence in § How a task gets its worktree.
- Nothing to migrate. Sessions already started keep their titles.

## v1.4.0 — 2026-10-06 — The developer approves a change locally, and that opens its draft pull request

A minor release with two changes:

- **Every project gets the local check**
  ([#40](https://github.com/Aplyca/AgenticDevelopmentFramework/pull/40), decision 0022). When a change
  alters something a person can see or use, the developer tests it by hand on the local environment
  and approves it. That approval opens the draft pull request: the agent pushes and runs `/open-pr`
  without another prompt, and `guard-git.sh` refuses a pull request that isn't a draft. Marking it
  ready, merging, and every other outward action still ask.
- **Teams with the `parallel-agents` module** get a lighter hand-off
  ([#39](https://github.com/Aplyca/AgenticDevelopmentFramework/pull/39), decision 0021). `/dispatch`
  only names the task and offers a chip. The new session creates the task's worktree beside the main
  checkout, on a new branch, and moves into it.

**Upgrading from v1.3.x:** `/aplyca-adf:upgrade` moves the pin to `v1.4.0`. It:
- overwrites the git-workflow rule. A committed project also overwrites `/open-pr`, `/implement`,
  `/commit`, `/spec-workflow`, `guard-git.sh`, `session-context.sh`, `protect-hub.sh`, the hooks
  README, and, with the module, `/dispatch`; a packaged project gets them with the pin;
- merges `AGENTS.md`, `CLAUDE.md`, `specs/README.md`, and `README.md`, and, with the module,
  `docs/PARALLEL-AGENTS.md`.

Removing the four `git push` and `gh pr create` rules from `permissions.ask` in
`.claude/settings.json` is optional. While they stay, the agent still asks before that push and that
draft.

### `/dispatch` hands every task to a new session that creates its worktree beside the main checkout

([0021](docs/decisions/0021-sibling-worktree-and-chip.md), amending [0020](docs/decisions/0020-every-task-through-dispatch.md))

v1.3.0 gave each project one of two routes. The first real dispatches showed that a task chip opens
its session in a folder and, in our probes, created no worktree even with the card's worktree option.
A team also asked for every worktree beside the main checkout, a dispatcher that only hands the task
over, and a session that creates its own worktree and branch. So there's one route now:

- **The dispatcher names the task and hands it over** — a task chip for the main checkout in the
  desktop app, titled with the branch, or `claude "<prompt>"` in a terminal. Its three-line prompt
  holds the task, the branch, and the first step. The dispatcher runs nothing.
- **The new session's first step is the worktree.** `worktree-new.sh <type>/<slug> --no-start` creates
  it beside the main checkout, named after the branch, on a new branch from the base branch, with the
  env file and, where the project uses them, a port. Then the session moves in — `change_directory`
  in the desktop app, which asks the developer to approve the folder once, `EnterWorktree` in a
  terminal — and confirms with `pwd` before triage.
- **The session-context hook** tells a session in the main checkout that, when its prompt hands it
  one task and its branch, it is that task's worker, and what its first step is. Hooks don't run again
  after the move. The protect-hub hook's message says the same.
- **The route choice by project, and the per-task override, go.**

The probes (desktop app 2.19675.0, Claude Code 2.1.286) are in the decision record.

**Upgrade impact:**

- **Overwrite** `.claude/skills/dispatch/SKILL.md` (module; a packaged project gets it with its pin)
  and, in a committed project, `.claude/hooks/session-context.sh`, `.claude/hooks/protect-hub.sh`, and
  `.claude/hooks/README.md`.
- **Merge** `docs/PARALLEL-AGENTS.md`: its roles and routes sections changed. Your § Shared services
  stays.
- Nothing to migrate. Worktrees made before stay workers. A project whose worktrees took Claude Code's
  route now gets worktrees beside the main checkout. Check `WORKTREE_PARENT` in `worktree.conf` if
  the main checkout's folder isn't one of its own.

### The developer approves a change on the local environment, and the approval opens its draft pull request

([0022](docs/decisions/0022-local-check-before-the-pull-request.md), amending [0005](docs/decisions/0005-outward-actions-and-draft-prs.md) and [0006](docs/decisions/0006-guardrails-as-configuration.md))

A new step in every lane, between the review and the pull request: **the local check**.

- **When it applies:** a change alters something a person can see or use.
- **What the agent does:** starts the change on the local environment and gives the developer the URL
  and what to try (the acceptance criteria, or the fast lane's "done when").
- **What the developer does:** tests it by hand and approves it.
- **The approval opens the draft pull request.** The agent pushes and runs `/open-pr` without waiting
  to be asked, and the pull request records what the developer tried under "Local check". Docs-only
  and CI-only work, and refactors, have nothing to try: their draft opens once the full gate and
  `/review` pass.
- **No prompt before that push and that draft.** `git push` and `gh pr create` leave
  `permissions.ask`, and `/open-pr` can start on its own. In their place, `guard-git.sh` refuses a
  `gh pr create` without `--draft`. Marking ready, merging, comments, issue and tracker writes, and
  releases still ask.
- **The preview QC before ready doesn't change.**

`/open-pr` stops without the approval and offers the check. `/implement` ends with it.

**Upgrade impact:**

- **Overwrite** `.claude/rules/git-workflow.md`, and in a committed project
  `.claude/skills/open-pr/SKILL.md`, `implement`, `commit`, and `spec-workflow`, and
  `.claude/hooks/guard-git.sh`. A packaged project gets the skills and the hook with its next pin; it
  commits the rule either way.
- **Merge** `.claude/settings.json`: remove `Bash(git push)`, `Bash(git push *)`,
  `Bash(gh pr create)`, and `Bash(gh pr create *)` from `permissions.ask`. A team that wants a click
  before each push keeps them; the rest of the change works either way.
- **Merge** `CLAUDE.md`: two rows of § Guardrails and the `/open-pr` sentence below it.
- **Merge** `AGENTS.md`:
  - the ground rule on outward actions;
  - the lanes sentence in § 2;
  - the new step 7 in § 3;
  - the new "Local check before the pull request" bullet and the "after the local check" in
    § Delivery rules.
- **Merge** `specs/README.md` (the lanes paragraph, the flow line, and the new Local check row) and
  `README.md` (step 5).
- **A project that can't run locally:** say so in `AGENTS.md` § Delivery rules, and check on the
  preview instead.
- **Several tasks under check at once** need the `parallel-agents` module's per-worktree ports, so
  their environments don't collide.

## v1.3.0 — 2026-10-06 — Every task goes through `/dispatch`

A minor release for teams with the `parallel-agents` module
([#37](https://github.com/Aplyca/AgenticDevelopmentFramework/pull/37), decision 0020). The session in
the main checkout now takes every task and hands it to a new session in a worktree of its own, by the
route the project's `worktree.conf` gives. The plugin now carries `/dispatch`. Nothing changes for a
project without the module.

**Upgrading from v1.2.x:** `/aplyca-adf:upgrade` moves the pin to `v1.3.0`. In a project with the
module it also:
- overwrites `/dispatch` and merges `docs/PARALLEL-AGENTS.md`. A committed project also overwrites the
  hooks and `/spec-workflow` it commits;
- in a packaged project, deletes the committed `.claude/skills/dispatch/` where it's unchanged since the
  baseline. Type `/aplyca-adf:dispatch` from then on.

A project whose worktrees need a port or setup now takes every task through the scripts. Ask for a
chip for a task that won't run the app.

### Every task goes through `/dispatch` in the main checkout

([0020](docs/decisions/0020-every-task-through-dispatch.md), amending [0008](docs/decisions/0008-dispatcher-and-worker-worktrees.md) and [0015](docs/decisions/0015-tool-worktrees-are-workers.md))

With the `parallel-agents` module, the session in the main checkout now takes every task, not only the
ones whose worktree needs the project's setup. It hands each task to a new session in a worktree of
its own, and that session runs the whole process. Before, developers chose each task's route and
started the common route's session by hand. Now the project's settings in `worktree.conf` pick the
route:

- **When the project's worktrees need nothing from the scripts,** `/dispatch` takes Claude Code's
  worktree. In the desktop app it offers a task chip carrying the worker prompt, which the developer
  starts with one click. In a terminal it gives a `claude --worktree <slug> "<prompt>"` command.
- **When they need a port, setup or start commands, or tasks start from another branch,** it takes
  the scripts' worktree, created as before with `worktree-new.sh --no-start`, and gives its path and
  the prompt to paste into a session opened on it.
- **Never a chip for the scripts' worktree.** A chip always creates a worktree of its own, without the
  env file, port, or setup, even when it's given another folder. `/dispatch` and
  `PARALLEL-AGENTS.md` now say so.
- **The developer can pick the other route for one task,** for example `/dispatch <task> chip` for a
  copy change in a project whose worktrees run a server. The dispatcher never picks it on its own:
  whether a task runs the app is its triage's question.

The session-context hook tells the dispatcher to give every task to `/dispatch` and names its
project's route. `protect-hub.sh`'s message points at `/dispatch`. A session started with the worktree
option, without `/dispatch`, is still a worker.

**Upgrade impact:**

- **Overwrite** `.claude/skills/dispatch/SKILL.md` (module) and, in a committed project,
  `.claude/hooks/session-context.sh`, `.claude/hooks/protect-hub.sh`, `.claude/hooks/README.md`, and
  `.claude/skills/spec-workflow/SKILL.md`. A packaged project gets the hooks and `/spec-workflow` with
  its next pin.
- **Merge** `docs/PARALLEL-AGENTS.md`: its roles and routes sections changed, and your § Shared
  services stays as it is.
- Nothing to migrate. A project whose worktrees need the scripts now takes every task through them;
  ask for a chip when a task won't run the app.

### The plugin carries `/dispatch`

([0020](docs/decisions/0020-every-task-through-dispatch.md), amending [0016](docs/decisions/0016-packaged-install.md))

`/dispatch` was the one framework skill a packaged project still committed, because it ships in a
module, and decision 0016 keeps modules committed. It's generic machinery like the 20 skills the
plugin already carries, so the plugin now carries it too, as `/aplyca-adf:dispatch`.

- **`scripts/build-aplyca-adf.sh`** copies every module's skills into the plugin. The module stays
  their one source, so a committed install doesn't change.
- **The skill stops in a project without the `parallel-agents` module,** so the plugin can carry it
  for every project.
- **`/aplyca-adf:adopt`** leaves the skill out of a packaged project. **`/aplyca-adf:upgrade`**
  deletes a packaged project's committed copy when it's unchanged since the baseline.
- The plugin's hooks and skills name it `/aplyca-adf:dispatch`, like every other skill they name.

The module's scripts, `worktree.conf`, `.worktreeinclude`, and `PARALLEL-AGENTS.md` stay committed:
they're the project's configuration, a doc it fills in, and scripts developers run from their own
terminal.

**Upgrade impact:**

- **Packaged projects with the `parallel-agents` module:** delete `.claude/skills/dispatch/`, and type
  `/aplyca-adf:dispatch`. `/aplyca-adf:upgrade` deletes it when it's unchanged since your baseline.
  One your team edited stays under a name of its own, or goes upstream.
- **Committed projects:** nothing changes.

## v1.2.1 — 2026-10-05 — Drift the prompt audit found

A patch release: fixes to the framework's instruction files, with nothing new to adopt
([#35](https://github.com/Aplyca/AgenticDevelopmentFramework/pull/35)). Several files had drifted
from later decisions: `/orchestrate` and the cost model gave the wrong model for some agents, and the
rules disagreed with each other. Two other habits cost tokens: every agent re-read files it already
had, and two workflows' prompts kept their agents from sharing a cache.

**Upgrading from v1.2.0:** `/aplyca-adf:upgrade` moves the pin to `v1.2.1`. A packaged project gets the
agents, `/orchestrate`, the workflows, and the cost model from it, and updates the three rule files it
commits. A committed project also overwrites its own copies of the rest. The entry below lists each
file.

### Drift the prompt audit found

A prompt audit of the framework's instruction files found nothing written for older models: no
pressure language, thinking scaffolds, word caps, or retired model names, and every command, path,
and section the files name resolves. It did find text that later decisions had left behind, and two
habits that cost tokens:

- **`/orchestrate` gave the wrong models.** It named Haiku for the reviewers and `@architect`, and its
  example plan priced a review at "~3 Haiku-tier invocations". The reviewers have run on Sonnet since
  the model-choice decision, and `@architect` and `@spec-analyzer` on Opus. The skill now states each
  agent's real model, and takes its cost estimate from the cost model.
- **`COST-MODEL.md`** recommended Haiku for "most reviews", against its own per-agent table.
- **Every agent re-read files it already had.** Each one started by reading `AGENTS.md` and
  `CLAUDE.md`, which Claude Code already loads into a subagent's context. The agents now read only
  the docs their task needs.
- **Two workflows reorder their prompts.** `/deep-spec-analysis` and `/deep-review` now put the
  context all their agents share ahead of each agent's own task, so the agents of one run can reuse
  a cached prompt prefix.
- **Two rule fixes.** `code-quality.md` said a commit message explains "why, not what", against
  `git-workflow.md` and `/commit`. It now says the subject says what changed. `deployment.md`'s caps
  "NEVER" became a plain rule with its reason.
- **Do failing tests block a merge?** `deployment.md` said "Tests must pass before merge", while
  `git-workflow.md` called red checks "information". Both now say the same thing: tests pass before
  merge, and a failure the reviewer accepts is explained in the pull request. The review stays the
  gate.

**Upgrade impact:**

- **Overwrite** the eight agents, `.claude/skills/orchestrate/SKILL.md`,
  `.claude/workflows/deep-spec-analysis.js` and `deep-review.js`, `.claude/rules/code-quality.md`, and
  `.claude/rules/git-workflow.md`.
  A committed project also overwrites `docs/COST-MODEL.md`.
- **Merge** the two changed lines in `.claude/rules/deployment.md`.
- **A packaged project** gets the agents, the skill, the workflows, and the cost model with its next
  pin. It overwrites `code-quality.md` and `git-workflow.md` and merges `deployment.md`, since a project
  commits its rules either way.

## v1.2.0 — 2026-10-05 — The reference docs come from the plugin

A minor release. A packaged project no longer commits the framework's four reference docs: it reads
them from the pinned plugin
([#33](https://github.com/Aplyca/AgenticDevelopmentFramework/pull/33), decision 0019). Nothing changes
for a committed project but two overwritten files.

**Upgrading from v1.1.x:** `/aplyca-adf:upgrade` moves the pin to `v1.2.0`. In a packaged project it
also:
- deletes the four docs from `docs/` where they're unchanged;
- points their links at the release;
- adds the plugin's read rule to the settings;
- adds one sentence to the names note in `CLAUDE.md`.

A baseline older than v1.0.0 takes v1.0.0's order to upgrade in first.

### A packaged project reads the framework's reference docs from the plugin

([0019](docs/decisions/0019-reference-docs-in-the-plugin.md), amending [0016](docs/decisions/0016-packaged-install.md))

The four reference docs (`COST-MODEL.md`, `MCP-INTEGRATION.md`, `MEMORY-STRATEGY.md`, `SPEC-MODEL.md`)
are generic, never edited by a project, and already overwritten verbatim by every upgrade. The
`aplyca-adf` plugin now carries them in `docs/`, and a packaged project commits none of them, about 950
fewer lines.

- **Skills and agents** name the plugin's copy, `${CLAUDE_PLUGIN_ROOT}/docs/<doc>.md`, and say it's
  outside the project. Without that line, an agent on Haiku read `docs/SPEC-MODEL.md` in the project
  instead.
- **`deep-spec-analysis`** carries the spec model's text in its plugin copy, because Claude Code
  doesn't fill in `${CLAUDE_PLUGIN_ROOT}` in a workflow script.
- **The read rule.** Claude Code asks before reading any file outside the project, the plugin's own
  folder included. So a packaged project commits
  `Read(~/.claude/plugins/cache/aplyca/aplyca-adf/**)` in `permissions.allow`.
- **The session context.** The plugin's SessionStart hook tells a packaged session where the docs
  are.
- **Links on GitHub.** The project's files link the docs at the pinned release on GitHub. The new
  `scripts/link-reference-docs.py` rewrites the links: `/aplyca-adf:adopt` runs it, and
  `/aplyca-adf:upgrade` runs it to move them with each pin, and back on a switch to the committed
  install.

A new session-eval suite, `plugin-docs`, checks the reads in real sessions. The committed install is
unchanged. `TRACKER-INTEGRATION.md` and `PARALLEL-AGENTS.md` stay in the project, because they hold
its settings.

**Upgrade impact:**

- **Committed projects:** overwrite `.claude/hooks/session-context.sh` and
  `.claude/workflows/deep-spec-analysis.js`. Both behave as before in a committed project: the
  workflow's prompts name `docs/SPEC-MODEL.md` through one constant.
- **Packaged projects:** `/aplyca-adf:upgrade` does these steps after moving the pin.
  1. **Delete the four docs** from `docs/` where each is unchanged since your baseline. One your team
     edited stays under a name of its own, or the team switches to the committed install.
  2. **Rewrite the links:**
     `python3 <framework>/scripts/link-reference-docs.py . --packaged v<X.Y.Z>`.
  3. **Add the read rule** to `permissions.allow` in `.claude/settings.json`.
  4. **Add the names note's last sentence** to `CLAUDE.md`, from `docs/SETUP.md` § Packaged install.

## v1.1.0 — 2026-10-04 — The packaged install by default, checked in real sessions

A minor release: a new default for new projects, and evals for the packaged install's paths. Nothing
asks anything of an adopted team. Everything since v1.0.6: the plugin's hooks checked in real sessions
([#29](https://github.com/Aplyca/AgenticDevelopmentFramework/pull/29)), evals for adopting on the
packaged install and switching to it, and the `/upgrade` stamp fix they found
([#30](https://github.com/Aplyca/AgenticDevelopmentFramework/pull/30)), the packaged install as the
default ([#31](https://github.com/Aplyca/AgenticDevelopmentFramework/pull/31), decision 0018), and
`/adopt` taking the framework at the release it pins.

**Upgrading from v1.0.x:** `/aplyca-adf:upgrade` moves the pin to `v1.1.0`; nothing else changes in
the project. For a committed project whose team works in Claude Code only, it recommends the switch to
the packaged install. A baseline older than v1.0.0 takes v1.0.0's order to upgrade in first.

### `/adopt` takes the framework at the release it pins

`/aplyca-adf:adopt` copied the skeleton from wherever the framework source was — a clone of the
default branch, or a checkout — while pinning the plugin to the newest release tag, so a project's
committed files could be newer than its pinned plugin. The packaged eval found it; the two were
identical then. It now takes the framework at the newest release tag (a shallow clone of the tag, or
a worktree of a local checkout) and stamps that tag's commit. `docs/SETUP.md`'s manual copy says the
same.
**Upgrade impact:** framework-internal — adoptions only.

### The packaged install is the default

([0018](docs/decisions/0018-packaged-by-default.md), amending [0016](docs/decisions/0016-packaged-install.md))

`/aplyca-adf:adopt` recommends the packaged install by default, and the committed install when the
team also uses another AI tool for the framework's skills or needs Claude Code's cloud sessions. It
still asks. The packaged paths have run end to end in real sessions: the plugin's hooks, adopting on
it, and switching to it. `/aplyca-adf:upgrade` recommends the switch to a committed project whose team
works in Claude Code only. The committed install stays fully supported, and the manual setup in
`docs/SETUP.md` is the committed install.
**Upgrade impact:** none — existing projects keep their install until they choose to switch.

### `/upgrade` stamps the release's commit; the packaged smoke test names the plugin

The new upgrade eval found `/aplyca-adf:upgrade` stamping `v1.0.6 · 130753a` — an annotated tag's own
ID, from `git rev-parse v1.0.6` — instead of the release's commit, `ab56cb6`, in the stamp, the branch,
and the commit message. `/upgrade` and `/adopt` now name `git rev-parse --short '<tag>^{commit}'`.
The packaged smoke test in `docs/SETUP.md` sets `CLAUDE_PLUGIN_ROOT`, which the plugin's hooks need
since v1.0.2.
**Upgrade impact:** framework-internal; a project whose stamp names a tag's ID can correct it to the
commit by hand — `/aplyca-adf:upgrade` diffs from either.

### The packaged install's two ways in, checked in real sessions

The adopt suite gains a `packaged` case — `/aplyca-adf:adopt` on a new project, choosing the packaged
install — and a new `upgrade` suite's `switch-to-packaged` case has `/aplyca-adf:upgrade` move a
committed adoption at v1.0.0 to the newest release and switch it to the packaged install. Both check
the result with `evals/dynamic/check-packaged.sh`, which also checks that the stamp names the release's
commit. The runner passes this checkout's path to a suite's `project.sh`. Report:
`evals/dynamic/reports/2026-10-04-packaged-paths.md`.
**Upgrade impact:** framework-internal.

### The plugin's hooks, checked in real sessions

A `plugin-hooks` suite for the session evals: each of the `aplyca-adf` plugin's hooks, driven in a
real Claude Code session on a project with the packaged install, and the plugin's stand-down on a committed
one — seven sessions on Haiku, checked automatically. The runner gains a per-case `setup.sh`, passes
each run's output and case to `inspect.sh`, and counts the ✓ and ✘ it marks.
**Upgrade impact:** framework-internal.

## v1.0.6 — 2026-10-04 — Closing the Claude Directory work, for now

A patch release, and the last of the Directory fixes for now. Its validator still reports one blocking
finding, `COMMAND_PATH_COMPUTED` at `.`, with no file or line. Scans of this branch showed the
reminder change below removed the `.` the validator listed after `triage-first.sh`; the other changes
showed no effect. The blocking finding's source, which v1.0.2 to v1.0.6 looked for, is still unknown.
The listing is paused. Installing from GitHub, per project, is unaffected.

#### Changed
- **`triage-first.sh`'s reminder** quotes the one-line triage with single quotes and ends it without
  a period after `>`. The text is the same.
- **`session-context.sh`**'s detached-HEAD line no longer ends `<slug>.`
- **`/aplyca-adf:adopt` and `/aplyca-adf:upgrade`** no longer name `${CLAUDE_PLUGIN_ROOT}/../..`, a
  path outside the plugin — from `plugins/aplyca-adf`, the repository root, which the validator reports
  as `.`. A development install finds the framework through the marketplace's `installLocation`,
  which is the local checkout when the marketplace was added from one.
- **The static check** refuses a `>` before a period in the plugin's hooks, and any path that climbs
  out of the plugin.

#### Upgrade impact
- **Overwrite:** `session-context.sh`, `triage-first.sh`.

## v1.0.5 — 2026-10-04 — What the Directory's validator was pointing at

A patch release. The validator lists the files it couldn't check in a fixed order — the hooks in the
order `hooks.json` wires them, each followed by what it names — and in every scan its blocking `.`
came right after `triage-first.sh`. So it was something in that hook all along, not the lines earlier
releases changed. This release removes what `triage-first.sh` did that no earlier hook does, and the
same constructs from the hooks after it, where one `.` would hide another.

#### Changed
- **`triage-first.sh`:** the lane pattern has no `{0,3}` brace pattern; the transcript reaches `jq` or
  `python3` on stdin, so they get only their own files, not a computed path; the once-per-session
  marker is made with `touch`, not a redirect to a computed path.
- **`careful-paths.sh`:** its marker is appended with `tee`, in the temporary folder chosen without a
  defaulted `${TMPDIR:-…}` path.
- **`session-context.sh` and `protect-hub.sh`:** git reports the checkout's git directories
  (`--git-dir`, `--git-common-dir`, `--absolute-git-dir`) instead of `cd "$(…)"`; spec folders and
  Claude Code's branch names are matched without wildcards; a spec's status is read with `grep`.
- **`_lib.sh`:** `read_settings` reads through `cat`; its variable is `setting`, not `key`, which the
  validator read as a credential; `path_matches` tests for a `/` without a `*/*` pattern.
- **`transcript-text.py`** reads the transcript from stdin.
- **`/debug`:** a sentence about checking the running app no longer pairs `curl` with "a script",
  which the validator matched as download-and-execute.
- **The static check** refuses each of these constructs; a negative control flags them all in v1.0.4.

#### Upgrade impact
- **Overwrite:** every hook script, `_lib.sh`, `transcript-text.py`, and `.claude/skills/debug/SKILL.md`.

## v1.0.4 — 2026-10-04 — The hooks run no project code and no inline programs

A patch release. Each fix for the Claude Directory let its validator read one file further, and each
time it refused a new line under the same rule: a file the hooks load or run by a path the shell
computes, or an inline program. v1.0.3 stopped the hooks running `config.sh`; this release removes
every remaining such line from the plugin's hooks at once, and a static check holds them out. From
v1.0.0, `/aplyca-adf:upgrade` moves the pin to `v1.0.4`.

#### Changed
- **`session-context.sh`** read the parallel-agents module's settings by running the project's
  `scripts/agent/_worktree-lib.sh` (`bash -c`). It now reads `worktree.conf` as data, with the same
  reader as `config.sh` (`read_settings` in `_lib.sh`).
- **The JSON readers are files:** `json-get.jq` and `json-get.py` for the event, `transcript-text.jq`
  and `transcript-text.py` for the transcript (`triage-first.sh`), in place of an inline `jq`
  program, `python3 -c`, and a Python heredoc. A hook test holds the two versions to the same answers.
- **`guard-git.sh`, `session-context.sh`, and `check-env-declared.sh`** do in plain bash what `sed`
  and `awk` programs did; `session-context.sh` lists the spec folders with `find`, not a wildcard.
- **The plugin's copies name their folder literally:** `HOOKS_DIR="${CLAUDE_PLUGIN_ROOT}/hooks"` and
  every helper under it, written by the generator. The skeleton's copies find their folder as before.

#### Added
- **`.claude/hooks/json-get.jq`, `json-get.py`, `transcript-text.jq`, `transcript-text.py`.**

#### Upgrade impact
- **Overwrite:** every hook script and `_lib.sh`.
- **Additive:** the four helpers above, next to the scripts.
- **Migration**, only if the parallel-agents module's `worktree.conf` computes one of the five values
  `session-context.sh` reads (`BASE_BRANCH`, `ENV_FILE`, `PORT_SLOTS`, `SETUP_CMD`, `START_CMD`):
  write it out. The module's own scripts still run that file.

## v1.0.3 — 2026-10-04 — `config.sh` is read as data

A patch release. With `_lib.sh` named literally, the Claude Directory's validator read it and refused
the line that ran the project's `config.sh`: the plugin executed a file from outside its own folder.
From v1.0.0, `/aplyca-adf:upgrade` moves the pin to `v1.0.3` and overwrites `_lib.sh`.

### The hooks read `config.sh` as data and never run it

#### Changed
- **`.claude/hooks/_lib.sh`** reads the ten known settings from `config.sh` line by line: double-
  or single-quoted or bare values, indentation and trailing comments allowed, anything else ignored.
  Before, it sourced the file, so any code in it ran with every hook — in the packaged install, from
  the plugin. A hook test pins it: a `$(…)` in `config.sh` never runs.
- **`config.sh`'s header** says so.

#### Upgrade impact
- **Overwrite:** `.claude/hooks/_lib.sh`.
- **Merge:** `.claude/hooks/config.sh` — the header comment only; your values stay.
- **Migration**, only if your `config.sh` computes a value — `$(…)`, `$OTHER_SETTING`, or a value
  over several lines: write the value out on one line. The skeleton's file and the projects we know
  of don't.

## v1.0.2 — 2026-10-04 — The plugin's hooks pass the Claude Directory's checks

A patch release: the Directory's validator refused v1.0.1's hooks for loading `_lib.sh` from a
computed path. No workflow changes. From v1.0.0 or v1.0.1, `/aplyca-adf:upgrade` moves the pin to
`v1.0.2`; nothing in the project changes beyond v1.0.1's parts.

### The plugin's hooks load `_lib.sh` by a literal path

The Claude Directory's validator, now that it follows the plugin's hooks, refused them: each loaded
`_lib.sh` from a path the shell computes, `$(dirname "$0")`. The plugin's copies now load
`"${CLAUDE_PLUGIN_ROOT}/hooks/_lib.sh"`, which Claude Code always sets for a plugin's hooks. The
skeleton's copies are unchanged. The hook smoke test in `/aplyca-adf:adopt`, `docs/SETUP.md`, and
`docs/UPGRADING.md` passes `"cwd":"."` instead of `$PWD`, which the validator held as a possible
credential next to a GitHub URL.
**Upgrade impact:** framework-internal — the plugin's generated hooks only.

## v1.0.1 — 2026-10-04 — Ready for the Claude Directory

A patch release ([#22](https://github.com/Aplyca/AgenticDevelopmentFramework/pull/22)): the
repository and the plugin pass the Claude Directory's checks, and the plugin has an icon. No workflow
changes. From v1.0.0, `/aplyca-adf:upgrade` moves the pin to `v1.0.1` and overwrites `_lib.sh`. A
project on `7383422` or older takes v1.0.0's order to upgrade in; `/aplyca-adf:upgrade` lands it here.

### The plugin passes the Claude Directory's checks

The Claude Directory's validator rejected the repository and held parts of the plugin for review.

#### Changed
- **No symlinks in the repository.** The skeleton's `.agents/skills`, a link to `.claude/skills` for
  Antigravity, is gone. `/aplyca-adf:adopt` creates it, `docs/SETUP.md` gives the command, and
  `/aplyca-adf:upgrade` never deletes a project's link. A static check keeps symlinks out.
- **The plugin's hooks name their scripts by one literal path,**
  `"${CLAUDE_PLUGIN_ROOT}/hooks/<script>.sh"`, the documented form, which the validator follows. They
  run the same.
- **A comment in `.claude/hooks/_lib.sh`** no longer gives a filesystem path as its example.

#### Added
- **A placeholder icon** for the plugin's listing, `.claude-plugin/icon.png`: three lanes, short to long.

#### Upgrade impact
- **Overwrite:** `.claude/hooks/_lib.sh` (a comment only).
- **None** for `.agents/skills`: keep your link. Projects adopted from now on get it from
  `/aplyca-adf:adopt`.

## v1.0.0 — 2026-10-02 — One plugin, a packaged install, and semantic versioning

Everything since `7383422`: `/upgrade` carries the plugin setting into the hub's worktree
([#17](https://github.com/Aplyca/AgenticDevelopmentFramework/pull/17)), Claude Code's own worktrees
are workers ([#18](https://github.com/Aplyca/AgenticDevelopmentFramework/pull/18)), `/cost-report`'s
Sonnet estimate ([#19](https://github.com/Aplyca/AgenticDevelopmentFramework/pull/19)), and one
plugin with a packaged install, joining a project with no install, and semantic versioning
([#20](https://github.com/Aplyca/AgenticDevelopmentFramework/pull/20)). It's the first numbered
release, and a major one: the installer plugin is renamed `aplyca-adf`.

**Upgrading a repository whose baseline is `7383422`.** In this order:

1. **Install `aplyca-adf` in the project.** Paste the install prompt from the
   [README](README.md#with-claude-code--the-installer-plugin-recommended) into a session on the
   project — from a worktree if the project uses the dispatcher hub. It refreshes the marketplace,
   installs with `--scope project`, and reports a user-scope copy to remove. Then start a new
   session.
2. **Run `/aplyca-adf:upgrade`.** It replaces `aplyca-framework@aplyca` in the committed settings,
   pins the marketplace to `v1.0.0`, applies each part's Upgrade impact below, restamps `CLAUDE.md`
   (`Skeleton source: v1.0.0 · <SHA> …`), and offers the packaged install. Stay committed unless the
   team works in Claude Code only. By hand: each part's Upgrade impact, newest first.
3. **Remove the old plugin** once the pull request merges, on each machine that installed it:
   `claude plugin uninstall aplyca-framework@aplyca --scope project`. Teammates need nothing else:
   their next session loads `aplyca-adf` at the pinned release.

A baseline older than `7383422` takes that release's order first, then this one.

### The install refreshes a marketplace added before

A machine that added the `aplyca` marketplace before the rename keeps its copy of it, which lists only
`aplyca-framework`. Running `claude plugin marketplace add` again leaves that copy alone, so the
install prompt failed with `Plugin "aplyca-adf" not found` in every project adopted before it. The
prompt, `ADOPT.md`, and the documented commands now run `claude plugin marketplace update aplyca`
between adding the marketplace and installing the plugin. Tested on a copy of the marketplace from
`7383422`.
**Upgrade impact:** framework-internal.

### One plugin, `aplyca-adf`, and semantic versioning — breaking

([0016](docs/decisions/0016-packaged-install.md), [0017](docs/decisions/0017-semantic-versioning.md))

The installer plugin `aplyca-framework` is renamed **`aplyca-adf`**. From the next release,
releases follow semantic versioning and are tagged `vX.Y.Z`, starting at **v1.0.0**: the rename is
the major change.

#### Changed
- **The plugin's name and its skills' names.** Its skills are `/aplyca-adf:adopt`,
  `/aplyca-adf:upgrade`, and `/aplyca-adf:cost-report`, and the marketplace lists only `aplyca-adf`.
  A project that turns on `aplyca-framework@aplyca` loses `/upgrade` until it switches.
- **Versions.**
  - A release is `vMAJOR.MINOR.PATCH`: MAJOR when an adopting team has to act, MINOR for additive or
    opt-in capabilities, PATCH for fixes.
  - It gets a `vX.Y.Z` tag, and the plugin's `"version"` matches. That version changes only in a
    release pull request, and a static check holds the two equal.
  - The `CLAUDE.md` stamp keeps the commit: `Skeleton source: v1.0.0 · <SHA> (<date>) · …`. Older
    stamps still work.

#### Upgrade impact
- **Merge:** `CLAUDE.md`'s first line takes the new stamp format; `/aplyca-adf:upgrade` restamps it.
- **Migration**, in each adopted project:
  1. Install `aplyca-adf` with the install prompt.
  2. Run `/aplyca-adf:upgrade`. It replaces `aplyca-framework@aplyca` with `aplyca-adf@aplyca` in the
     committed settings.
  3. Remove the old plugin: `claude plugin uninstall aplyca-framework@aplyca --scope project`.

### A packaged install: the machinery from the pinned plugin

([0016](docs/decisions/0016-packaged-install.md), amending [0009](docs/decisions/0009-optional-modules.md))

A pilot's upgrade touched 82 files, mostly generic machinery that no project edits, and its team asked
to use the framework like a package. A team that works in Claude Code only can now choose a
**packaged** install. The committed install stays the default.

#### Added
- **The machinery in `aplyca-adf`:** the 20 core skills, the 8 agents, the 4 workflows, and the hook
  scripts, wired through the plugin's own `hooks.json`.
  - They're named under the plugin and refer to each other that way: `/aplyca-adf:triage`,
    `@aplyca-adf:code-reviewer`.
  - They're generated from `skeleton/.claude/` by `scripts/build-aplyca-adf.sh`, and a static check
    fails when the two drift apart.
- **They act only in a packaged project**, whose stamp says `install: packaged`. Committed projects
  turn the plugin on too, for `/aplyca-adf:upgrade`. There the plugin's hooks stand down, so nothing
  runs twice. Its skills and agents open with a step that hands over to the committed files, and the
  pin keeps both copies at one release.
- **Every project pins its release**, `"ref": "vX.Y.Z"` on the `aplyca` marketplace in its
  `.claude/settings.json`, equal to the release in its stamp. `/aplyca-adf:upgrade` moves the pin and
  the committed files together, from release to release. In a committed project the pin keeps the
  plugin's copies at the same release as the committed files.
- **The packaged install:**
  - It commits only its own layer and its modules, about 40 fewer files.
  - `CLAUDE.md` gets a note mapping the short names the docs use to the plugin's, and
    `docs/getting-started/DEV-SETUP.md` lists the key commands by their full names.
  - `docs/SETUP.md` § Packaged install covers the steps, and `docs/UPGRADING.md` covers upgrades.
- **`/aplyca-adf:adopt` asks committed or packaged.** `/aplyca-adf:upgrade` moves a packaged project
  from release to release by bumping the pin, skips the paths the plugin carries, and offers to switch
  between the two installs. The switch is recorded as a PDR in the project, amending PDR-0001.

#### Changed
- **`.claude/hooks/_lib.sh`** reads `config.sh` from next to the scripts, as before, or else from the
  project's `.claude/hooks/config.sh` (`CLAUDE_PROJECT_DIR`). A copy of the hooks that isn't the
  project's own stands down unless the project is packaged. A committed install behaves the same.

#### Upgrade impact
- **Overwrite:** `.claude/hooks/_lib.sh`.
- **To switch to packaged:** `/aplyca-adf:upgrade` offers it from v1.0.0 (`docs/UPGRADING.md`, "We use
  the packaged install — or want to").

### Joining an adopted project: open it and trust the folder

A developer joining a project that uses the framework has nothing to install. The project's committed
`.claude/settings.json` works like a package manifest: in the first session after they trust the
folder, Claude Code fetches the marketplace at the pinned release and loads `aplyca-adf`. That was
tested on a machine that had never installed the plugin. The project's own docs didn't say so.

#### Changed
- **`docs/getting-started/DEV-SETUP.md`**, the project's setup guide, says it: open a session, trust
  the folder, and `/plugin` lists the plugin. Never install it at user scope.
- **The install prompt** stops when the project already turns the plugin on, instead of sending a
  joining developer to `/aplyca-adf:upgrade`. `ADOPT.md` asks before it treats "use the framework" in
  an adopted project as an upgrade.
- **`DEV-SETUP.md` is merge-required** in the upgrade taxonomy. It was unlisted, so upgrades left it
  alone.

#### Upgrade impact
- **Merge:** `docs/getting-started/DEV-SETUP.md` — add the paragraph to § AI-assisted development;
  `/aplyca-adf:upgrade` does it.

### `/cost-report` shows what Opus sessions would have cost on Sonnet

A pilot's report showed every session on Opus, though the project's `"model"` setting said `sonnet`:
the desktop app's model picker sets each session's model. The report now prices each Opus or Fable
session's tokens at Sonnet's prices too — an `on sonnet` column and a model line with the total and
the difference — and the skill ties it to the cost model's rule: Sonnet for work with a clear spec
and a way to check it. Cache reads cost the same on both, so the difference is in output and cache
writes; the report says so. `--json` adds `cost_on_sonnet` (`aplyca-framework` 0.2.6).
**Upgrade impact:** framework-internal; update the plugin.

### Claude Code's own worktrees are workers too (parallel-agents)

([0015](docs/decisions/0015-tool-worktrees-are-workers.md), amending
[0008](docs/decisions/0008-dispatcher-and-worker-worktrees.md))

Teams that work in the desktop app start tasks in a new session with its worktree option. Two
projects with the module had such worktrees in use while the framework treated them as foreign.

#### Changed
- **Every linked worktree is a worker.** A task gets its worktree one of two ways:
  - **Claude Code's worktree, by default:** a new session with the desktop app's worktree option,
    or `claude --worktree`.
  - **The scripts (`/dispatch`):** when the worktree needs a port, setup or start commands, or a
    base branch other than the default.
- **The session-context hook names the route and the gaps.** In the main checkout, it says which
  route this project's tasks take. In a worktree the scripts didn't set up, it says what that
  worktree lacks: a generated branch name to rename after triage, the env file, the scripts' setup,
  or the right base branch. The role no longer depends on where the worktree sits.
- **`worktree-new.sh` marks the worktrees it sets up,** with a file in the worktree's own git
  directory. Worktrees from before the marker are recognized by their folder name.
- **`worktree-ls.sh` lists Claude Code's worktrees as workers.** It flags the ones on a generated
  branch or a detached HEAD, instead of asking to move task work out of them.
- **`/dispatch`** opens with which route a task takes. `protect-hub.sh`'s message names both routes.

#### Added
- **`.worktreeinclude`** (with the module): the env file Claude Code copies from the main checkout
  into each worktree it creates.

#### Upgrade impact
- **Overwrite:**
  - Core: `.claude/hooks/session-context.sh`, `.claude/hooks/protect-hub.sh`,
    `.claude/hooks/README.md`.
  - With the module: `scripts/agent/{_worktree-lib,worktree-new,worktree-ls}.sh` and
    `.claude/skills/dispatch/SKILL.md`.
- **Merge** (with the module): `docs/PARALLEL-AGENTS.md`. Take the new § Two routes, the worker row,
  and § Claude Code's worktrees, which replaces § Claude Code's built-in worktrees. Keep your
  § Shared services.
- **Additive** (with the module): `.worktreeinclude`. List the same file as `ENV_FILE` in
  `scripts/agent/worktree.conf`; if the project already has a `.worktreeinclude`, add that line to
  it.
- **No migration:** existing script worktrees are recognized by their folder name, and rerunning
  `worktree-new.sh` on one adds the marker.

### `/upgrade` keeps the hub clean when it installs the dispatcher hub

Choosing `parallel-agents` moves the upgrade into a worktree created from the last commit, so the
plugin setting the install prompt left uncommitted in the main checkout stayed behind: the pull
request added it again, and the main checkout's copy stopped the first pull after the merge. `/upgrade`
now checks `git status` before creating the worktree, carries the setting into it, and restores the
main checkout's copy, listing both in the plan; anything else uncommitted is the developer's to
decide. The plugin-setting check now tells committed, uncommitted, and missing apart
(`aplyca-framework` 0.2.5).
**Upgrade impact:** framework-internal; update the plugin.

## 7383422 — 2026-10-01 — Parallel agents, test first in every lane, and adoption per project (`aplyca-framework` 0.2.4)

Everything since `3eb7777`: portable parallel agents and `/handoff`
([#13](https://github.com/Aplyca/AgenticDevelopmentFramework/pull/13)), test first in every lane and
the hub enforced ([#14](https://github.com/Aplyca/AgenticDevelopmentFramework/pull/14)), and
adoption and upgrades — the modules offered, the plugin per project, one-prompt and new-project
adoption ([#15](https://github.com/Aplyca/AgenticDevelopmentFramework/pull/15)).

**Upgrading a repository whose baseline is `3eb7777`.** `/upgrade` does this for you, and now offers
the modules you don't have. In this order:

1. **Get the plugin into the project, at 0.2.4.** Paste the install prompt from the
   [README](README.md#with-claude-code--the-installer-plugin-recommended) into a session on the
   project: it installs with `--scope project` and reports a user-scope copy to remove. Already
   installed per project? Update from the project's folder (`claude plugin marketplace update aplyca`,
   then `claude plugin update aplyca-framework@aplyca`). Then start a new session.
2. **Run `/upgrade`** — from a worktree if the project uses the dispatcher hub. By hand: each part's
   Upgrade impact below, newest first. Where two parts touch the same file, copy the newest version
   once and apply the older parts' migration notes only.
3. **Re-stamp the baseline** at the top of `CLAUDE.md` with `7383422` and the modules you have.

A baseline older than `3eb7777` takes that release's order first — its three fixes affect every
adopted repository — then this one.

### `/upgrade` offers the modules a project doesn't have

`/upgrade` updated only the modules a project already had and never offered the others, so a project
adopted before modules existed would never be offered the dispatcher hub (`parallel-agents`), the
ClickUp integration, or the GitHub harness. It now lists the missing modules, recommends the ones
the repository's facts support (the same rules as `/adopt`), and installs the chosen ones in the same
upgrade pull request with their customize steps. Choosing `parallel-agents` moves the upgrade into a
worktree of its own, so the main checkout starts as a clean hub (`aplyca-framework` 0.2.4).
**Upgrade impact:** framework-internal; update the plugin.

### The plugin installs per project, never for the whole machine

The install docs (README, plugin README, `docs/SETUP.md`) installed the plugin at Claude Code's default
`user` scope, which turns it on in every project on the machine. They now install it with
`--scope project` from the project's folder — recorded in the committed `.claude/settings.json`, so
the team is offered it and every worktree of a hub gets it — or `--scope local` to try it alone.
Both READMEs open with an install prompt to paste into any Claude Code session — terminal, desktop
app, or IDE: it runs the two commands, skips a plugin the project already declares, stops in a hub's
main checkout, and reports a leftover user-scope copy. The plugin README adds the steps for the
desktop app's Code tab (**+ → Plugins → Add plugin**, scope "this project"). `/adopt` commits
that setting with the adoption and checks it; `/upgrade` offers to add it when the project doesn't
have it. `docs/MCP-INTEGRATION.md` pointed MCP servers at `.claude/mcp.json` or a global file; it now
uses the project's `.mcp.json`.
**Upgrade impact:** merge `docs/MCP-INTEGRATION.md` (one line, § Wiring it into AI tools).
**Migration:** if you installed the plugin at user scope, let `/upgrade` add the project setting; once
every project you use it in has it, run `claude plugin uninstall aplyca-framework@aplyca --scope user`
and `claude plugin marketplace remove aplyca --scope user`.

### Adopt in one prompt — and in a new project

A Claude Code session told "Adopt the Agentic Development Framework in this project: <repository URL>"
had nothing to follow, so it could copy the skeleton by hand and skip the fact-checking, the version
stamp, and the pull request. A new `ADOPT.md` at the repository root, pointed to from the top of the
README, is the procedure for agents: confirm with the developer, check the project (new, already
adopted, or a hub's main checkout), install the plugin with `--scope project`, then run `/adopt` — in
a new session, or in the same one by following the skill's file from the marketplace folder.
`/adopt` gains a mode for a new project with no code yet: it offers `git init` and the first commit,
asks for the planned stack instead of reading it, marks those entries
`<!-- planned: not in the repository yet -->`, records the stack as ADR-0001 (`proposed`), and
delivers without a remote. `/init-project` is the step that replaces the planned entries once the
first code lands. `/adopt` and `/upgrade` find the marketplace folder through
`claude plugin marketplace list --json` instead of assuming its path.
**Upgrade impact:** overwrite `.claude/skills/init-project/SKILL.md`; the rest is framework-internal —
update the plugin.

### Test first in every lane; the hub enforced

([0014](docs/decisions/0014-test-first-in-every-lane.md); [0008](docs/decisions/0008-dispatcher-and-worker-worktrees.md), addendum)

#### Changed
- **The fast and careful lanes are test-first.** Write or update the test that asserts the new
  behavior and watch it fail — for a bug, the regression test — then make the change until it passes.
  Before, red-first was required only for bugs, so a precise change could be tested after the fact.
  A copy-only change updates an existing assertion first rather than adding a test that restates
  the text, and a change that amends a spec updates the affected tests first. `/review` checks the
  red-then-green evidence in every lane.
- **`/adopt` recommends the parallel-agents module** to any team whose agents may work in parallel:
  each task gets its own worktree, branch, pull request, and session. It stays opt-in
  (`aplyca-framework` 0.2.3).

#### Added
- **`protect-hub.sh`** (core hook, PreToolUse on file edits). With the parallel-agents module
  installed, it stops every file edit in the main checkout — the hub, where the dispatcher edits
  nothing — and lets edits in worktrees through. Without the module it does nothing, and an empty
  `HUB_READONLY` in `config.sh` turns it off. File writes made through Bash aren't seen.
- **`/upgrade` and `/adopt` (adding modules) run from a worktree of their own** in a hub repository,
  and stop if started in the main checkout.

#### Upgrade impact
- **Overwrite:**
  - `.claude/hooks/protect-hub.sh` (new) and `.claude/hooks/README.md`.
  - `.claude/rules/testing.md`, `.cursor/rules/testing.mdc`.
  - `.claude/skills/{triage,spec-workflow,review}/SKILL.md`.
  - With the module: `.claude/skills/dispatch/SKILL.md`.
- **Merge:**
  - `.claude/settings.json` — add `protect-hub.sh` to the PreToolUse `Edit|Write|MultiEdit` hooks,
    after `protect-paths.sh`.
  - `.claude/hooks/config.sh` — add `HUB_READONLY="1"` with its comment.
  - `AGENTS.md` — the fast lane's steps (§ 2); `CLAUDE.md` — the fast lane's row and the
    `protect-hub` guardrail row; `GEMINI.md`, `CONTRIBUTING.md`, `README.md`, `specs/README.md` —
    the fast lane's wording.
  - With the module: `docs/PARALLEL-AGENTS.md` — the enforcement note under § Two roles.

### Parallel agents — portable defaults, environment info, and `/handoff`

Field findings from the project the `parallel-agents` module came from, generalized
([0008](docs/decisions/0008-dispatcher-and-worker-worktrees.md), addendum).

#### Changed
- **The `parallel-agents` defaults assume nothing about the project.**
  - Ports are off (`PORT_SLOTS=0`), and `ENV_OVERRIDES` no longer names a container project.
  - No env file is written when the project has none to seed from.
  - `worktree-new.sh` mentions the project name and the start commands only when the project uses
    them.
  - A project that runs no server gets a worktree, a branch, and a session per task, and nothing it
    has to switch off. Ports, overrides, and `READY_URL` sit in a "when each worktree runs a server"
    section of `worktree.conf` and `docs/PARALLEL-AGENTS.md`.
- **`worktree-ls.sh`** shows port and state columns only when some worktree has a port. It also flags
  task work sitting in one of Claude Code's own worktrees. `--info` runs `ENV_INFO_CMD` in each
  worktree for whatever someone needs to use it (its URLs, the accounts to sign in with), derived on
  each run.
- **`docs/PARALLEL-AGENTS.md`** leads with what every project gets. Shared services are described
  generically: a task that would change one for everyone gets its own copy through
  `START_CMD`/`STOP_CMD`.
- **The session-context hook gives a session no role in Claude Code's own worktrees**
  (`.claude/worktrees/`), which the scripts never set up. That's fine for reading; for task work it
  asks for a dispatch. Before, such a session was told it was a worker.

#### Added
- **`/handoff`** (core skill): hand work in progress to a teammate, another machine, or a fresh
  session as a short message of pointers — task, branch and commit, spec folder, pull request, done,
  next, open questions. It puts the state in the record first, never copies the spec or the process,
  and shows the message to the developer rather than posting it.

#### Fixed — framework-internal
- `CLAUDE.md` gave the framework's former name as its current one, a slip of the rename in
  [#10](https://github.com/Aplyca/AgenticDevelopmentFramework/pull/10).
- `/adopt` offers `parallel-agents` for any project with several sessions at once, not only projects
  where each needs a running app (`aplyca-framework` 0.2.2).

#### Upgrade impact
- **Overwrite:**
  - With the module: `scripts/agent/{_worktree-lib,worktree-new,worktree-ls}.sh`.
  - Core: `.claude/hooks/session-context.sh`, `.claude/skills/spec-workflow/SKILL.md`,
    `docs/COST-MODEL.md`.
- **Merge:** `scripts/agent/worktree.conf` — keep your values. If you relied on the old defaults
  (ports on, `COMPOSE_PROJECT_NAME` in `ENV_OVERRIDES`), set them explicitly: `PORT_SLOTS=180` and
  `ENV_OVERRIDES='COMPOSE_PROJECT_NAME=${PROJECT}'`. New installs start with both off.
- **Merge:** `docs/PARALLEL-AGENTS.md` — keep your recorded shared-services decision; take the
  restructured sections.
- **Additive:** `.claude/skills/handoff/SKILL.md`.

## 3eb7777 — 2026-10-01 — Lanes, model choice, and a sharper process (`aplyca-framework` 0.2.1)

Everything since `ed3d1a1`: the field-practices reconciliation ([#9](https://github.com/Aplyca/AgenticDevelopmentFramework/pull/9)), the rename to the
Agentic Development Framework ([#10](https://github.com/Aplyca/AgenticDevelopmentFramework/pull/10)), practices adapted from a public skills collection
([#11](https://github.com/Aplyca/AgenticDevelopmentFramework/pull/11)), and the plugin and model-alias changes before them.

**Upgrading a repository whose baseline is older than this release.** `/upgrade` does this for you.
By hand, in this order:

1. **The three fixes first**, even if you upgrade nothing else. They affect every adopted
   repository: the `@AGENTS.md` import, the hook schema, and `user_invocable`. The steps are in
   *Field-practices reconciliation → Upgrade impact*, below.
2. **Then each part's Upgrade impact, newest first:** Sharper process, Field-practices
   reconciliation, Renamed and READMEs, then the earlier changes. Where two parts touch the same
   file, copy the newest version once and apply the older parts' migration notes only.
3. **Update the plugin to 0.2.1** (`claude plugin marketplace update aplyca && claude plugin update
   aplyca-framework@aplyca`), then restart Claude Code.
4. **Re-stamp the baseline** at the top of `CLAUDE.md` with the framework commit you upgraded to.

### Sharper process — practices adapted from a public skills collection

Practices from [mattpocock/skills](https://github.com/mattpocock/skills) (MIT), rewritten into the
skills, rules, and docs we already have rather than installed beside them
([0013](docs/decisions/0013-adapt-practices-not-a-second-workflow.md)).

#### Changed
- **`/debug` and `@debugger` start with a failing signal:**
  - One command that fails on *this* bug — run, and shown — before any theory. When the cause is
    plain from the code, the regression test is that command.
  - Then a shrunk reproduction, and 3–5 ranked hypotheses, each with what would disprove it, shown
    to the developer and tested one at a time.
  - Debug logs are tagged so one search removes them; the report adds the signal and what was ruled
    out.
  - If no correct level for the regression test exists, that's a finding for the pull request.
- **Questions come in rounds** (`AGENTS.md` § Working economically; `/triage`, `/write-spec`,
  `/write-plan`): every question that doesn't depend on another open answer, numbered, each with a
  recommended answer — so the developer can reply "as recommended". Facts are looked up, not asked.
- **An opinionated glossary:** `docs/GLOSSARY.md` holds one term per concept, the words to avoid,
  and no implementation details. `/write-spec` uses its terms and adds new ones as they settle. The
  naming rule in `code-quality.md` points at it, and `AGENTS.md` reads it whenever anything is named.
- **Merge danger** in `/open-pr` and the github module's PR template: does a revert undo the change,
  and what it affects if wrong. `/review` checks it fits the diff.
- **Tests that can fail** (`.claude/rules/testing.md`, `.cursor/rules/testing.mdc`): expected values
  from outside the code; checks through the public interface; mocks only at the system boundary.
- **`/record-decision` has a threshold:** an ADR only when the decision is hard to reverse,
  surprising without its context, and a real trade-off; every team rule still gets a PDR.
- **`/triage` checks prior decisions:** for new behavior, *already built?* (search by concept) and
  *declined before?* (the *Out of scope* sections and decision records, surfaced with their reason).
- **`COST-MODEL.md` § Between phases:** continue, `/clear`, hand off, hand to an agent, or `/compact` —
  asked in that order, at a phase boundary.
- **`/context-audit` and `/deep-context-audit`** also flag:
  - instructions that change nothing;
  - copies of what the repository already shows;
  - material only some tasks need, in an always-loaded file;
  - a "don't" with no statement of what to do instead.
- **The `triage-first` hook also catches a new branch.** It runs on Bash as well, and stops a
  session's first `git switch -c`, `git checkout -b`, `git branch <name>`, or `git worktree add` once
  when no lane is stated yet — the session evals showed models branching before triage, which the
  edit-only hook let through. Still one reminder per session; other Bash commands are never stopped.
  The reminder now says what it saw (no reply text yet, or no reply naming a lane), after models
  answered it with "the triage is stated above". In headless reruns it fired at the branch every
  time but didn't make the model write the triage — it stays a nudge, not a lock.

#### Added — framework-internal
- Evals:
  - A static check that these practices stay in place.
  - A `debug` suite for the session evals: a fixture project runnable with Node's test runner, a
    clear-cause case, and an unclear-cause case.
  - A `declined-before` triage case.
  - `evals/dynamic/run-triage-evals.sh` is now `run-session-evals.sh` (`--suite triage|debug`).
- The debugging scenario follows the new method; the catalogs and the README's bug diagram match.

#### Upgrade impact
- **Overwrite:**
  - Skills: `.claude/skills/{debug,triage,write-spec,write-plan,open-pr,review,record-decision,context-audit,spec-workflow}/SKILL.md`.
  - Agent: `.claude/agents/debugger/agent.md`.
  - Rules: `.claude/rules/{testing,code-quality}.md` and `.cursor/rules/testing.mdc`.
  - `.claude/workflows/deep-context-audit.js` and `docs/COST-MODEL.md`.
  - `.claude/hooks/triage-first.sh` and `.claude/hooks/README.md`.
- **Merge:**
  - `.claude/settings.json` — add `triage-first.sh` to the PreToolUse `Bash` matcher, after
    `guard-git.sh`.
  - `CLAUDE.md` — the `triage-first` row of the guardrails table; `.claude/hooks/config.sh` — the
    comment above `TRIAGE_FIRST`.
  - `AGENTS.md` — § Working economically gains the question-round and between-phases bullets; the
    glossary row in § Project documentation changes.
  - `GEMINI.md` — the glossary row.
  - `CONTRIBUTING.md` — the glossary and decision-record bullets.
  - `docs/GLOSSARY.md` — keep your terms; turn *Aliases* into *Avoid*, and move implementation
    details to `docs/reference/`.
  - With the github module: `.github/pull_request_template.md` gains § Merge danger.

### Field-practices reconciliation (`aplyca-framework` 0.2.0)

Practices proven in client projects — some built on this framework, some grown alongside it — reconciled into the skeleton, generalized for any stack, and tested. The rationale for each decision is in [`docs/decisions/`](docs/decisions/README.md).

#### Fixed — affects every adopting repository
- **Claude Code never loaded `AGENTS.md`.** When a repository has both files, Claude Code reads `CLAUDE.md` *instead of* `AGENTS.md`; the skeleton's `CLAUDE.md` didn't import it, so the workflow, critical rules, and conventions were invisible to Claude Code. `CLAUDE.md` now starts with `@AGENTS.md` (and `GEMINI.md` does the same).
- **Hooks never ran.** `.claude/settings.json` declared hooks as flat `{"matcher", "command"}` entries reading `$CLAUDE_FILE_PATH`; Claude Code requires a nested `hooks` array and passes tool input as JSON on stdin. Replaced with a valid schema and tested scripts.
- **Skill frontmatter `user_invocable` was ignored** (the key is `user-invocable`; unknown keys are silently dropped). Removed; `/open-pr` uses `disable-model-invocation: true`.
- **Stray test text** committed into `specs/_template.md` (commit `719f27b`) is gone with the new templates.
- **Links that break in adopting repos** — the skeleton pointed at framework-only docs (`docs/ONBOARDING.md`, `docs/scenarios/`, `evals/STRATEGY.md`) and at example files that don't exist. Fixed, and a static check now fails on any such link.
- `permissions.allow` contained `Bash(git branch:*)`, which also auto-approved `git branch -D`. Removed.
- The skeleton's `CONTRIBUTING.md` sent contributors to `CLAUDE.md` for project rules (now `AGENTS.md`); `/init-project` had duplicate step numbers.
- The reference MCP server in `docs/MCP-INTEGRATION.md` misread its own URIs (`specs` parses as the URL host, so every path segment was off by one) and cut sections with `\Z`, which JavaScript treats as a literal `Z`. Rewritten for spec folders and legacy specs, and the helpers were tested.

#### Added
- **Spec folders** — `specs/README.md` (the process: lanes, flow, granularity, status, change requests) and `specs/_templates/{spec,plan,tasks}.md`, replacing `specs/_template.md`. A change request appends a `CR N` part to each file, its tasks numbered from `T<N>00` ([0001](docs/decisions/0001-spec-folders-as-record-of-intent.md)).
- **Skills:** `/triage` ([0004](docs/decisions/0004-triage-before-setup.md)), `/write-plan` with the approval gate ([0002](docs/decisions/0002-one-approval-gate-on-the-change-surface.md)), `/open-pr` and `/stakeholder-update` (the client-facing update, generalized from a field-proven skill; it starts from a plain request such as "update the client" and posts only after showing the draft — links, CMS entries, and statuses are project settings in `docs/TRACKER-INTEGRATION.md`) ([0005](docs/decisions/0005-outward-actions-and-draft-prs.md)), `/record-decision` ([0007](docs/decisions/0007-process-decision-records.md)), `/context-audit`.
- **Agent:** `@spec-analyzer` — adversarial, read-only analysis of a spec folder before the gate.
- **Three lanes — ceremony follows risk, not size** ([0011](docs/decisions/0011-lanes-ceremony-follows-risk.md)): **fast** (a precise request, a few files, no trigger — edit, prove it with a test, commit), **careful** (the same in a risk area — plus that area's checklist and the developer's yes), **full** (something to decide — the spec-driven flow). Defined in `specs/README.md` § Lanes with escalation triggers, careful-lane checklists, and **light change requests** (a short `CR N` entry committed with the change). Triggers are rechecked while working, and `/review` checks the diff fits its lane. Measured on real sessions, small precise changes routed through the full flow cost several times more, and the extra calls went into spec files rather than tests or verification.
- **The developer's call:** raising the lane is always honored; lowering it keeps a risk area's checklist unless the developer accepts the risk, recorded in the pull request. **Sensitive areas** are configuration: `AGENTS.md` § Sensitive areas, mirrored in `CAREFUL_GLOBS` (`.claude/hooks/config.sh`), enforced by the new `careful-paths.sh` hook, which stops the first edit in each area once per session so the agent confirms the lane. A `triage-first.sh` hook (`TRIAGE_FIRST` in `config.sh`) stops a session's first file edit once when its reply text states no lane — a nudge, not a lock: the routing evals showed models acting before stating the triage, or treating a triage decided in their thinking as stated, and a second reminder changed nothing.
- **Working economically** — `AGENTS.md` gains one task per session, short tool output, targeted tests while iterating and the full gate once, agent browser checks only when asked or visual, and batched questions; `.claude/rules/testing.md` gains a verification budget.
- **Dynamic workflows** (`.claude/workflows/`): `/deep-review`, `/deep-spec-analysis`, `/deep-context-audit`, `/deep-drift-sweep` — fan-out with independent verification of every finding.
- **Guardrail hooks** (`.claude/hooks/`): `session-context.sh` (branch, worktree role, and the spec folder the branch belongs to — change-request branches included), `guard-git.sh`, `protect-paths.sh`, `check-env-declared.sh`, with project values in `config.sh` ([0006](docs/decisions/0006-guardrails-as-configuration.md)). `permissions.ask` on pushes and pull-request actions; `permissions.deny` on reading `.env` files.
- **Docs:** `docs/process/` (PDR index and template; records are named `NNNN-<slug>.md`, like ADRs), `docs/reference/` (on-demand, code-level subsystem pages), `docs/TRACKER-INTEGRATION.md` (requirements pipeline, rules for agents, MCP setup with a read-only allowlist).
- **Optional modules** (`modules/`, [0009](docs/decisions/0009-optional-modules.md)): `github` (PR template with traceability and constitution gates, issue forms, secret scan, base-branch policy, `.gitleaks.toml`), `git-hooks` (tool-agnostic `pre-push`), `clickup` (ClickUp's official MCP server in `.mcp.json` plus a read-only permission allowlist — every write prompts; `install.sh` merges into existing files and is safe to rerun), `parallel-agents` (worktree scripts — idempotent create, env seeded from the main checkout, ports reserved under a lock, `--no-start` / `--setup-only` / `--refresh-env` / `--from <tag>`, a warning when reusing a stale branch — plus `/dispatch` and `docs/PARALLEL-AGENTS.md`; [0008](docs/decisions/0008-dispatcher-and-worker-worktrees.md)).
- **Framework decision records** — `docs/decisions/0001`–`0012`.
- **Evals:** `evals/static/test-hooks.sh`, `test-modules.sh`, and `test-plugin.sh` (functional tests in throwaway repositories and synthetic transcripts); `check-skills.sh` now also checks agents, workflows, the settings and hook schema, the `@AGENTS.md` import, the spec templates, links, modules, the lanes, and the plugin. Dynamic routing evals for `/triage` (`evals/dynamic/fixtures/triage/`): fast, careful, full, a sensitive area, the developer raising and lowering the lane, and an answer-only task — run against real headless Claude Code sessions on Sonnet and Opus by `evals/dynamic/run-triage-evals.sh`, with graded reports in `evals/dynamic/reports/`.

#### Changed
- **The feature workflow:** triage → spec → plan and tasks → **one approval gate on scope, change surface, and assumptions** → `spec:` commit → docs first → **one red → green cycle and one commit per task** → gate results recorded in `tasks.md` → review → **draft** pull request only when asked ([0002](docs/decisions/0002-one-approval-gate-on-the-change-surface.md), [0003](docs/decisions/0003-tdd-at-task-granularity.md), [0005](docs/decisions/0005-outward-actions-and-draft-prs.md)). Change requests amend the same spec folder (`CR N`) on a fresh branch named after the feature and the change (`feat/newsletter-signup-topics`); hotfixes that changed behavior are backfilled the same way.
- **`AGENTS.md`** restructured: ground rules (constitution precedence, never invent requirements, nothing outward unasked), how work flows, requirements & traceability, delivery rules, boundaries & antipatterns, the comments rule. **`CLAUDE.md`** rewritten around the import, skills/agents/workflows, and the table of enforced guardrails.
- **Skills updated:** `write-spec` (folders, change-request mode; approval moved to the gate), `write-tests` (task, acceptance, and standalone modes), `write-docs` (driven by the plan's documentation plan), `implement` (per-task loop, change-surface discipline, gate results, then `status: implemented`), `review` (change surface, constitution, evidence, comments rule, PR vs diff), `refactor` (characterization tests proven able to fail, a step plan with its file list, one `refactor:` commit per green step, an ADR for lasting structural decisions), `commit`, `spec-workflow`, `spec-drift`, `orchestrate`, `init-project`, `debug`.
- **Agents updated** for spec folders; `security-reviewer` checks authorization loosening; `test-runner` requires red for the right reason and reports evidence.
- **`docs/COST-MODEL.md`** — what a session costs (calls × context, measured), the cost of each lane, the effort dials and their cost, keeping sessions cheap, measuring; the advice to run `/commit` on Haiku is withdrawn — a model switch mid-session re-reads the whole context uncached.
- **Rules:** `code-quality` gains "Comments — write almost none" and "types are load-bearing"; `git-workflow` covers per-task commits (the docs-first tasks share one; test-only tasks are proven able to fail), where the pull-request link and gate results are committed, `<type>/<slug>` branches, outward actions, drafts, "CI is a signal; review is the gate"; `testing` covers red-then-green per task and evidence.
- **Templates:** `CONSTITUTION.md` (field-proven example principles, precedence, amendment via PDR and never in the PR that benefits), `CONTRIBUTING.md` (two branching models, draft PRs, status vocabulary, what's enforced), `SPEC-MODEL.md` (folders; the Technical section moves to `plan.md`), `COST-MODEL.md` (aliases, current models and prices, workflow cost), `MEMORY-STRATEGY.md` (new layers), `DEV-SETUP.md` (one command surface), `.claudeignore` (`.claude/worktrees/`), Cursor rules, `GEMINI.md`.
- **Default model** is the alias `"sonnet"` — shipped in the model-aliases entry below; [0010](docs/decisions/0010-model-aliases.md) records why.
- **The model follows the work** ([0012](docs/decisions/0012-choose-the-model-by-the-work.md), version-less aliases only): `sonnet` for the fast and careful lanes, bug fixes, investigations, reviews, and implementing an approved plan; `opus` for the full lane's spec and plan, ambiguous or long-horizon work, and bugs that resist two hypotheses. Switch where it's cheap — session start, right after triage, or a fresh session after the gate (each model has its own prompt cache). `/triage` names the model when the session's doesn't fit the lane; `/write-plan` hands off to a fresh Sonnet session; `/debug` suggests Opus after two disproven hypotheses. `COST-MODEL.md` gains § Choosing between Sonnet and Opus (with effort guidance), `CLAUDE.md` a Model column. Agents: `@code-reviewer`, `@security-reviewer`, and `@ux-reviewer` move from `haiku` to `sonnet`; `@spec-analyzer` and `@architect` to `opus`. Skills pin no model.
- **Plugin 0.2.0:** a new `/cost-report` skill reports what agent sessions on a project cost — calls, active time, context, tokens, estimated cost — from Claude Code's local transcripts, flagging long context, pauses past the cache lifetime, browser loops, and spec-heavy small changes. `/adopt` asks for the sensitive areas and can register the marketplace for the whole team (`extraKnownMarketplaces`, in the object form Claude Code expects — a static check rejects the array form), offers modules, discovers the branching model and tracker, configures the hooks, records PDR-0001, and verifies hooks and the import; it can add modules to an adopted repo. `/upgrade` handles modules, the new buckets, and changelog migration steps.
- **Framework docs:** README (install and update steps, a workflow per situation), SETUP, UPGRADING, ONBOARDING, SKILLS-REFERENCE, AGENTS-REFERENCE, worked examples (now a spec folder and a change request), and scenarios (new: change request, answer-only task, parallel agents).

#### Removed
- `skeleton/specs/_template.md` (replaced by `specs/_templates/`).
- `docs/scenarios/modifying-existing-feature.md` (replaced by `change-request.md`); the examples' separate test, doc, and implementation plans (folded into `plan.md` and `tasks.md`).

#### Upgrade impact
- **Migration — do these even if you skip everything else:**
  1. Add `@AGENTS.md` as the first instruction of `CLAUDE.md` (below the `Skeleton source` comment). Start a new session and confirm with `/memory` that both files load.
  2. Replace any flat hook entry in `.claude/settings.json` with the nested `{"matcher": …, "hooks": [{"type": "command", "command": …}]}` form. Copy `.claude/hooks/`, set `config.sh`, and port custom hooks to read the event from stdin (`tool_input.file_path`, `tool_input.command`) and exit 2 to block or report.
  3. Remove `user_invocable:` from custom skills (use `user-invocable` / `disable-model-invocation`).
- **Overwrite:** all skills (six new), all agents (`spec-analyzer` new), `.claude/workflows/` (new), hook scripts (new), `.claude/rules/{code-quality,git-workflow,testing}.md`, `.cursor/rules/*`, `docs/SPEC-MODEL.md`, `docs/COST-MODEL.md`, `docs/MEMORY-STRATEGY.md`, `docs/process/0000-pdr-template.md`, `specs/_templates/` (new).
- **Merge:** `AGENTS.md` (restructured — move your critical rules into Ground rules, add Boundaries & antipatterns, the lanes, Sensitive areas, and Working economically; keep identity, conventions, structure, commands), `CLAUDE.md` (rewritten — keep your project name and stamp, add the import), `GEMINI.md`, `CONTRIBUTING.md` (keep the branching model you use; add the status vocabulary), `.claude/settings.json` (alias model, `ask`/`deny`, hooks — including `careful-paths.sh` under PreToolUse `Edit|Write|MultiEdit`), `.claude/hooks/config.sh` (new — set protected branches, sensitive areas in `CAREFUL_GLOBS`, append-only and generated paths), `docs/CONSTITUTION.md` (keep your principles; adopt the precedence and amendment wording), `.claudeignore`, `docs/getting-started/DEV-SETUP.md`, `README.md`.
- **Additive:** `specs/README.md`, `docs/process/README.md`, `docs/reference/README.md`, `docs/TRACKER-INTEGRATION.md`.
- **Specs:** existing single-file specs are untouched; new work uses folders; move a legacy spec into a folder the next time it changes. Delete `specs/_template.md` if you never customized it.
- **Modules:** optional — install with `/adopt` (module mode) or `cp -R modules/<name>/files/.` (`clickup`: `modules/clickup/install.sh <repo>`), and list them in the stamp.
- **Framework-internal:** `docs/decisions/`, `evals/`, the plugin, examples, scenarios, onboarding.

### Renamed to the Agentic Development Framework; READMEs

- **Renamed to the Agentic Development Framework** (formerly the AI-Assisted Development Framework), matching the repository: the READMEs, `CLAUDE.md`, `CONTRIBUTING.md`, the catalogs, the evals READMEs, the marketplace and plugin descriptions, and `/adopt` — including the commit message it suggests (`aplyca-framework` 0.2.1). Past changelog entries keep the name they were written with. **Upgrade impact:** Overwrite for `evals/README.md`, if your repository kept the evals scaffold — one sentence names the framework; nothing else lands in adopted repositories.
- **READMEs catch up with the field-practices release.** The framework README now shows each workflow as a Mermaid diagram (triage, the fast and careful lanes, the full lane, delivery, change requests, bugs and hotfixes) and covers choosing the model (a Model column in the workflow table, a "Model and cost" section, and the fresh Sonnet session after the gate), the `triage-first` and `careful-paths` hooks, agents' model tiers, the `clickup` module's sign-in, `/cost-report`, and the triage routing evals, and fixes the skill count (19, plus `/dispatch` from a module). `skeleton/README.md`: triage also names the model. **Upgrade impact:** Merge for `README.md`, and optional — the project README is yours; add the line if your README describes the workflow.

### Earlier changes since `ed3d1a1`

#### Changed
- **Version-less model aliases instead of pinned model IDs.** `skeleton/.claude/settings.json` now sets `"model": "sonnet"` (was `claude-sonnet-5`), and `skeleton/CLAUDE.md` explains that the alias follows the latest Sonnet as Claude Code updates. Pinned IDs went stale with every model release, and every adopting project inherited the outdated pin. Agent frontmatter already used `haiku` / `sonnet` and needed no change. `skeleton/docs/COST-MODEL.md`: the tier table lists aliases with their current models (Haiku 4.5, Sonnet 5.5, Opus 5.5); relative costs refreshed to current list prices (1× / 2× / 4× Haiku — previously ~3-5× / ~15×), with notes on the newer tokenizer, cache-read pricing, and `fable` above the tiers; savings claims softened to match the narrower Sonnet-vs-Opus gap; `/model` examples use aliases; `/fast` rewritten (Opus 5.5 / 5 / 4.8, premium pricing, Anthropic API or usage credits only). Framework-internal: `evals/dynamic/run-dynamic.md` keeps a full model ID (the Messages API doesn't accept Claude Code aliases), updated to `claude-sonnet-5-5`, and now reads the first text block since Sonnet 5.5 thinks by default. **Upgrade impact:** Merge for `.claude/settings.json` and `CLAUDE.md` — if your settings pin a model (e.g. `claude-sonnet-5`), switch it to the alias during this upgrade unless your team deliberately pins a version; Overwrite for `docs/COST-MODEL.md`.
- **Repo renamed: `aplyca/ai-dev-starter-kit` → `aplyca/AgenticDevelopmentFramework`** (`aplyca-framework` 0.1.3, framework-internal). GitHub redirects the old URLs (web, clone, push), so existing checkouts, marketplace installs, and adopted repos keep working — but update remotes and re-add the marketplace under the new slug at the next opportunity: `claude plugin marketplace add aplyca/AgenticDevelopmentFramework`. All live references in README, docs, and the plugin (homepage, clone fallbacks, baseline stamp) now use the new slug; historical changelog entries are left as written. Nothing lands in adopted repos — already-stamped `Skeleton source:` lines referencing the old name stay valid.
- **`/adopt` refinements from the first pilot adoption** (`aplyca-framework` 0.1.2, framework-internal): `evals/` is now opt-in — the skill asks whether the team writes custom skills/rules/spec patterns needing automated checks and deletes the scaffold otherwise (the pilot's review dropped it as unused); the skill also prunes `.claudeignore` entries that can't apply to the target stack.
- **`skeleton/.claudeignore` is now self-documenting** — explanatory header covering why the file exists (context quality, secret defense-in-depth, token cost), how it's enforced (advisory patterns; Claude Code's hard read-protection lives in `.claude/settings.json` permissions), and a CUSTOMIZE note to tailor entries per stack. Also added `.claudeignore` to UPGRADING.md's merge-required bucket — teams tailor its entries.

#### Fixed
- **Plugin skills' skeleton resolution on installed machines** (`aplyca-framework` 0.1.1) — installed plugins run from a version cache (`~/.claude/plugins/cache/…`), so `${CLAUDE_PLUGIN_ROOT}/../../skeleton` never resolves there (found during the first live `/upgrade` run). Both skills now resolve in order: repo checkout (dev installs) → marketplace checkout (`~/.claude/plugins/marketplaces/<name>/`, the normal installed case, after a `marketplace update`) → fresh clone. `/upgrade`'s clone fallback is now explicitly a full clone — the OLD_SHA → NEW_SHA diff needs history. Framework-internal; nothing lands in adopted repos.

#### Added
- **Open-source release readiness** — `LICENSE` (MIT; the README already declared it but no license file existed, so GitHub couldn't detect it), `CONTRIBUTING.md`, `CODE_OF_CONDUCT.md`, `SECURITY.md`, a Contributing section in `README.md`, and `.github/workflows/evals.yml` so the static evals actually run on every pull request as the README already claimed. Also removed the last organization-specific wording from the skeleton: `skeleton/docs/COST-MODEL.md` and `skeleton/docs/MEMORY-STRATEGY.md` no longer say "Aplyca-style consultancy". **Upgrade impact:** Overwrite for `docs/COST-MODEL.md` and `docs/MEMORY-STRATEGY.md` (wording only, safe to skip); the root community files are framework-internal and don't land in adopted repos.
- **`skeleton/docs/CONSTITUTION.md`** — non-negotiable principles template (Agentic Development Guide alignment). Short principles list + amendment process; `/write-spec` now gate-checks specs against it before approval (new step in mandatory-section enforcement + verification checklist). Referenced from `AGENTS.md` Critical rules.
- **Context metadata headers** — `<!-- owner · last_updated · scope -->` on every customizable doc template (ARCHITECTURE, GLOSSARY, SECURITY, OVERVIEW, DEV-SETUP, CONSTITUTION), with guidance in SETUP.md: context without an owner rots silently.
- **Nested `AGENTS.md` guidance** — monorepo guidance in `skeleton/AGENTS.md` (Project structure) and SETUP.md: nested files per module, nearest wins.
- **`plugins/aplyca-framework/` + `.claude-plugin/marketplace.json` — the framework repo is now its own Claude Code plugin marketplace.** The plugin carries two skills: `/adopt` (automates `docs/SETUP.md`: inspect the target repo, copy the skeleton, fill placeholders from verified repo facts only, stamp the baseline SHA, deliver an adoption PR) and `/upgrade` (automates `docs/UPGRADING.md`: OLD_SHA → NEW_SHA diff, three-bucket classification, plan-then-execute merge). Install: `claude plugin marketplace add aplyca/ai-dev-starter-kit && claude plugin install aplyca-framework@aplyca`. The plugin contains no framework content — adopted repos still get plain committed files readable by all AI tools; the plugin is installer/updater tooling only.
- `docs/UPGRADING.md` — guide for upgrading a target project to a newer skeleton version. Covers the three-bucket file taxonomy, OLD_SHA → NEW_SHA procedure, AI-assisted upgrade pattern, and four common scenarios.
- `CHANGELOG.md` (this file) — per-commit changelog so upgrade consumers don't have to read git log.
- `<!-- Skeleton source: [SHA] ([date]) -->` template line at the top of `skeleton/CLAUDE.md`. Adopting projects fill in their baseline SHA so future upgrades have a known starting point.
- `skeleton/.claude/settings.json` — wired the default model (`claude-sonnet-4-6`) and a starter `permissions.allow` list of universally-safe read-only commands (git status/diff/log, ls, rg, grep, find). Cuts permission-prompt interruptions and aligns the default with `docs/COST-MODEL.md` instead of relying on each user's tool-level setting.
- `skeleton/CLAUDE.md` — new "Lightweight mode — when to skip the full workflow" section with a per-change-type table (feature vs bug fix vs typo vs refactor vs tooling vs spike) and a perf tip about deleting unused rule files to shrink the auto-loaded prefill.
- `skeleton/docs/COST-MODEL.md` — new "Switching tiers in Claude Code" subsection documenting `/model`, agent `model:` frontmatter, and the `/fast` Opus-4.6-only output-speed toggle.
- `docs/AGENTS-REFERENCE.md` and `docs/SKILLS-REFERENCE.md` (in the framework repo, NOT in `skeleton/docs/`) — full catalogs of the seven shipped agents and thirteen shipped skills. These document framework-defined deliverables, so they live in the framework repo as the single source of truth — adopting projects don't get a local copy. Skills are grouped (workflow phase / reference + setup / quality + analysis); agents include tool access and model tier.

#### Changed
- **Model defaults updated to the Claude 5 family** — `skeleton/.claude/settings.json` and `skeleton/CLAUDE.md` now default to `claude-sonnet-5`; `docs/COST-MODEL.md` tier table updated (`claude-sonnet-5`, `claude-opus-5`; Haiku unchanged), `/model` examples updated, `/fast` description corrected (available on Opus 5 and 4.8). Agent frontmatter uses tier aliases (`haiku`/`sonnet`) and needed no change.
- `README.md` — added pointer to `docs/UPGRADING.md` in the Get started section.
- `docs/SETUP.md` — replaced the brief "Updating" paragraph with a pointer to the full upgrading guide.
- `skeleton/CLAUDE.md` cost-model paragraph now points at `.claude/settings.json` as the source of truth for the default model.
- **Scope cleanup — removed framework-author voice from skeleton-targeted files.** Target-project files should not narrate the framework that produced them; that voice belongs in framework docs only. Changes:
  - `skeleton/CLAUDE.md` perf tip — "the framework auto-loads…" → "Claude Code auto-loads…" (the original phrasing was ambiguous since "framework" reads as the project's web framework in a target context).
  - `skeleton/CLAUDE.md` Evals section — removed *"Evals test the framework that produced this skeleton, not your project"* meta-narration; rewritten in target-project voice.
  - `skeleton/evals/README.md` — full rewrite. Was written as a letter from framework authors to adopters (5 references to "the framework"); now reads like a normal target-project README with one closing reference to the source repo as a worked example.
  - `skeleton/.claude/skills/spec-drift/SKILL.md` and `skeleton/.claude/rules/git-workflow.md` — single-word swaps: "The framework uses…" / "The framework enforces…" → "This workflow uses…" / "This workflow enforces…".
- **Prefill trim — moved duplicated content out of the always-loaded files.** `AGENTS.md` and `CLAUDE.md` load on every turn for every adopting project; trimming them compounds across every conversation. Changes:
  - `skeleton/AGENTS.md` — left the full 15-step feature workflow + 4-step hotfix path **intact** (workflow detail is the framework's flagship and stays maximally visible in the always-loaded prefill). Only trimmed the duplicated 6-row commit-prefix table (~9 lines) → 1-line pointer at `.claude/rules/git-workflow.md`, which has the full 7-prefix table with phase semantics. Net: ~9 lines removed.
  - `skeleton/CLAUDE.md` — replaced the "Specialized agents" table (~14 lines) and the "Workflow skills" table (~18 lines) with a single 3-line section pointing at the framework's `AGENTS-REFERENCE.md` and `SKILLS-REFERENCE.md` catalogs. Type `@` or `/` to see the live index; the long-form catalogs live in the framework repo. Kept the "When to use skills vs agents" guidance section (load-bearing for routing). Net: ~26 lines removed.
  - `skeleton/CLAUDE.md` perf tip corrected — earlier version claimed Claude Code auto-loads `.claude/rules/`, which is false (rule bodies load on demand; only Cursor auto-loads `.cursor/rules/*.mdc` by glob). Replaced with accurate guidance that points to the highest-leverage trim targets.
  - Total per-turn skeleton-side prefill reduction: ~38 lines (~17%). No skill/agent descriptions were trimmed (preserves routing quality). The 15-step workflow in `AGENTS.md` was preserved verbatim — explicit choice to favor procedural visibility over marginal cost savings, since the workflow IS the framework's flagship.

#### Upgrade impact
- **Merge**: `.claudeignore` — reapply your pruned/extended entries under the new header (newly classified as merge-required).
- **Additive**: `skeleton/docs/CONSTITUTION.md` — drop in and customize.
- **Merge**: `skeleton/AGENTS.md` (constitution pointer + nesting guidance), `skeleton/.claude/settings.json` (model id), `skeleton/CLAUDE.md` (model id), customizable docs (metadata headers).
- **Overwrite**: `skeleton/.claude/skills/write-spec/SKILL.md`, `skeleton/docs/COST-MODEL.md`.
- **Framework-internal (not copied to adopting projects)**: `plugins/aplyca-framework/`, `.claude-plugin/marketplace.json` — installer tooling lives in the framework repo only; nothing lands in adopted repos beyond what the skeleton already defines.
- **Additive**: `docs/UPGRADING.md`, `CHANGELOG.md`. Drop in.
- **Framework-internal (not copied to adopting projects)**: `docs/AGENTS-REFERENCE.md`, `docs/SKILLS-REFERENCE.md` — these live in the framework repo and adopting projects link to them, so there is nothing to merge or copy on upgrade.
- **Merge**: `skeleton/AGENTS.md` (Development workflows + Commit prefixes sections were trimmed to pointers — if your project customized either, condense your customizations the same way and keep the pointers); `skeleton/CLAUDE.md` (new comment line near the top, updated cost-model paragraph, new Lightweight-mode section, scope-cleanup edits, perf tip rewritten, agent/skill tables replaced with pointers — keep your project name and any team-specific notes); `skeleton/.claude/settings.json` (if your project added hooks or extra permissions, merge them on top of the new model + permissions block); `skeleton/evals/README.md` (full rewrite — overwrite unless you customized it).
- **Overwrite**: `skeleton/.claude/skills/spec-drift/SKILL.md` and `skeleton/.claude/rules/git-workflow.md` (single-word phrasing fixes; safe verbatim).
- **Overwrite-with-care**: `README.md` and `docs/SETUP.md` are framework-owned and not part of the skeleton, so adopting projects don't copy these. The change is internal to the framework repo.

## ed3d1a1 — 2026-04-29 — Mermaid diagrams + MCP integration

### Added
- Mermaid subsection in `specs/_template.md` with worked examples for system context, sequence, state, and ER diagrams.
- `skeleton/docs/MCP-INTEGRATION.md` — when to set up an MCP server, what to expose, reference TypeScript implementation, wiring instructions for Claude Code / Cursor / Antigravity.

### Upgrade impact
- **Overwrite**: `skeleton/docs/MCP-INTEGRATION.md` (new file).
- **Merge**: `specs/_template.md` if your team has customized the template; otherwise overwrite.
- Existing filled-in specs are project-owned and unaffected.

## 6020538 — 2026-04-29 — `/orchestrate` skill

### Added
- `skeleton/.claude/skills/orchestrate/` — dispatches multiple specialized agents in parallel for review or investigation. Built-in task types: `review`, `investigate`, `pre-commit`, `custom`.

### Notes
- Explicitly does NOT auto-progress through workflow phases — preserves the plan-then-execute discipline.
- More expensive than `/review`; use only for high-stakes diffs or multi-angle exploration.

### Upgrade impact
- **Overwrite**: skill directory.
- **Merge**: `skeleton/CLAUDE.md` skills table — add a row for `/orchestrate`.

## 348cc2d — 2026-04-29 — Memory strategy doc

### Added
- `skeleton/docs/MEMORY-STRATEGY.md` — documents the six persistence layers (`AGENTS.md`, `CLAUDE.md`, `.claude/rules/`, specs, ADRs, persistent memory) and a decision tree for where any given fact belongs. Includes consultancy-specific guidance for per-client vs cross-client memory.

### Upgrade impact
- **Overwrite**: new file.

## a1c5736 — 2026-04-28 — `/spec-drift` skill

### Added
- `skeleton/.claude/skills/spec-drift/` — read-only audit that detects divergences between a committed spec and the current code, tests, and docs. Reports findings categorized by severity; does not fix.
- Recommended cadence: monthly per spec area.

### Upgrade impact
- **Overwrite**: skill directory.
- **Merge**: `skeleton/CLAUDE.md` skills table — add a row for `/spec-drift`.

## 4fac0ec — 2026-04-28 — Cost model and model tiering doc

### Added
- `skeleton/docs/COST-MODEL.md` — three-tier model recommendation (Haiku / Sonnet / Opus), per-skill recommendations, per-agent recommendations, prompt-caching strategy, cost attribution patterns for consultancies, tool integrations (Anthropic Console, Helicone, LiteLLM), budget enforcement guidance.

### Changed
- Agent frontmatter `model:` fields adjusted to match recommendations:
  - Haiku: `@code-reviewer`, `@security-reviewer`, `@architect`, `@ux-reviewer`
  - Sonnet: `@spec-writer`, `@test-runner`, `@debugger`

### Upgrade impact
- **Overwrite**: `skeleton/docs/COST-MODEL.md` (new file), all `.claude/agents/*` files (the `model:` field is framework-owned; if your team intentionally overrode it, document the override and re-apply after copying).

## 23f009c — 2026-04-28 — Eval framework for the framework itself

### Added
- Top-level `evals/` directory in the framework repo with static structural checks (bash + grep) and dynamic fixture-based AI-invocation evals.
- Currently 48/48 static checks passing.

### Notes
- Adopting projects do NOT get evals copied in by default. The pattern is documented in `evals/README.md` for teams that author custom skills / rules / spec patterns and want regression coverage.

### Upgrade impact
- **N/A for adopting projects** — framework-internal change. Optionally adopt the pattern for your custom artifacts; see `evals/README.md`.

## 965d253 — 2026-04-28 — Docs-first phase coverage in onboarding, examples, Antigravity guide

### Fixed
- Onboarding, worked examples, and Antigravity (`GEMINI.md`) guidance now explicitly cover the docs-first phase between tests and implement.

### Upgrade impact
- **Merge**: `skeleton/GEMINI.md` if your team uses Antigravity.
- **Overwrite**: docs/onboarding files.

## 8277b5d — 2026-04-28 — Cursor rules and agents extended to multi-perspective + docs-first

### Changed
- `.cursor/rules/*.mdc` files updated to reflect the multi-perspective spec model and the docs-first phase.

### Upgrade impact
- **Overwrite**: all `.cursor/rules/*.mdc` files.

## 9332f73 — 2026-04-28 — Docs-first delivery as a third discipline

### Added
- `/write-docs` skill — plans and writes pre-implementable user-facing docs (admin guides, API contracts, end-user copy defaults) BEFORE implementation.
- New phase added to the workflow between tests and implement; `/write-docs` skips cleanly when the spec has no pre-implementable docs.
- `docs:` commit prefix added to `git-workflow.md` for the new phase.

### Upgrade impact
- **Overwrite**: `skeleton/.claude/skills/write-docs/`, `skeleton/.claude/rules/git-workflow.md`.
- **Merge**: `skeleton/CLAUDE.md` skills table.

## 2b22837 — 2026-04-27 — Multi-perspective spec model + repositioning

### Added
- Multi-perspective spec model: every spec captures input from all relevant roles (business, functional, security, accessibility, privacy, design, performance, testing, documentation, deployment, etc.) in one document. Mandatory sections enforced before approval.
- `skeleton/docs/SPEC-MODEL.md` — full structure and worked examples.
- `docs/scenarios/` playbooks (modifying-existing-feature, hotfix, refactor, debugging).
- `docs/examples/newsletter-signup/` end-to-end worked example on Next.js + Contentful + Vercel.

### Changed
- Framework repositioned from "starter kit" to "AI-Assisted Development Framework" in all user-facing materials. Repo slug `ai-dev-starter-kit` preserved for URL stability.

### Upgrade impact
- **Overwrite**: `skeleton/docs/SPEC-MODEL.md`, `specs/_template.md` (if unmodified by your team).
- **Merge**: `specs/_template.md` if customized; `AGENTS.md` and `CLAUDE.md` if your team's wording referenced "starter kit".

## 466d205 — 2026-04-26 — Anti-rationalization tables, verification gates, red flags

### Added
- Skills now include explicit anti-rationalization tables (common excuses for skipping a step → why they don't apply), verification gates, and red-flag patterns.

### Upgrade impact
- **Overwrite**: all `skeleton/.claude/skills/*/SKILL.md`.

## cd04fa6 — 2026-04-26 — Explicit plan-then-execute gates

### Added
- `/write-tests` and `/implement` skills now have explicit plan-then-execute gates: the AI presents a plan and waits for approval before writing tests or code.

### Upgrade impact
- **Overwrite**: `skeleton/.claude/skills/write-tests/`, `skeleton/.claude/skills/implement/`.

## c68e165 — 2026-04-26 — TDD by committing tests before implementation

### Changed
- Workflow enforces committing tests before implementation. Tests are the verification contract that defines "done".
- `test:` commit prefix formalized in `git-workflow.md`.

### Upgrade impact
- **Overwrite**: `skeleton/.claude/rules/git-workflow.md`, affected skills.

## e447f90 — 2026-04-26 — Initial release

### Added
- Initial skeleton with 7 specialized AI agents, 11 workflow skills, 9 engineering standards (4 universal + 5 customizable), spec template, documentation templates, AGENTS.md / CLAUDE.md / GEMINI.md, Cursor compatibility, Antigravity compatibility.

### Upgrade impact
- **N/A** — this is the baseline.

## See also

- [`docs/UPGRADING.md`](docs/UPGRADING.md) — how to apply these changes to an existing project
- [`docs/SETUP.md`](docs/SETUP.md) — initial adoption
- [`README.md`](README.md) — what's in the skeleton
