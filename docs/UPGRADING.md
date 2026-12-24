# Upgrading a target project to a newer skeleton version

How to pull newer framework changes into a target project that adopted an earlier version of the skeleton — without losing your team's customizations.

In the packaged install — the default for new projects ([decision 0018](decisions/0018-packaged-by-default.md)) — the skills, agents, workflows, hook scripts, and the framework's reference docs come from the pinned plugin; in the committed install, everything is committed into the project, with no runtime dependency. Either way, a project moves from one release to the next on purpose: the committed files file by file, informed by the three-bucket taxonomy below, and the plugin by moving its pin.

## When to upgrade

Upgrade when there is a concrete benefit you can name:

- A new skill, agent, or workflow you want (e.g., `/triage`, `/write-plan`, `/deep-review`)
- A fix you need (e.g., the `@AGENTS.md` import and the hook schema in the `3eb7777` release)
- A rule update you want enforced across the team
- A spec-template change that improves clarity (e.g., the Mermaid diagrams section)
- A docs improvement your team would reference (e.g., `MEMORY-STRATEGY.md`, `COST-MODEL.md`)

Skip the upgrade when:

- The project is shipping in the next week — defer until after release
- You can't name what you'd gain — "stay current" is not a reason to bust working configuration
- Your customizations are extensive and the merge cost outweighs the benefit — cherry-pick the one or two things you actually want instead of doing a full sync

## Versioning convention

From v1.0.0, releases follow **semantic versioning** ([decision 0017](decisions/0017-semantic-versioning.md)):
**MAJOR** when an adopting team has to act (migration steps, a changed workflow rule, a renamed or
removed skill, setting, or plugin), **MINOR** for additive or opt-in capabilities, **PATCH** for fixes
that change no workflow. Each release is tagged `vX.Y.Z`. Releases before v1.0.0 are referenced by
**commit SHA + date**.

To make future upgrades tractable, record the skeleton baseline — and the optional modules you installed — in the first line of your project's `AGENTS.md` (of `CLAUDE.md`, before v2.0.0):

```markdown
<!-- Skeleton source: v1.0.0 · 1a2b3c4 (2026-10-02) · modules: github, parallel-agents -->
```

The commit is what an upgrade diffs from, so the stamp keeps it next to the version. Stamps from
before v1.0.0 carry only the SHA (`Skeleton source: ed3d1a1 (2026-04-29)`) and still work.

This gives every future upgrade a known baseline to diff against. Update it after each successful upgrade. Older stamps without `modules:` mean none were installed.

If your project doesn't have this line yet, infer the baseline from `git log` on skeleton-derived files (rules, skills, agents) and pick the latest framework commit SHA whose changes are reflected.

## File taxonomy: three buckets

Every file the skeleton introduces falls into one of three buckets. Your upgrade strategy depends entirely on the bucket.

| Bucket | What it contains | Upgrade strategy |
|---|---|---|
| **Safe to overwrite** | Framework-owned files with no customization expectations | Copy from new skeleton verbatim |
| **Merge required** | Files with `<!-- CUSTOMIZE -->` markers OR project-identity content | 3-way diff: old skeleton → new skeleton → your project. Reapply your customizations on top of the new template. |
| **Project-owned** | Files your team authored | Never touched by an upgrade |

### Safe to overwrite

The machinery in this bucket — skills, agents, workflows, hook scripts, and the reference docs — has
its source in the framework's plugins from v2.0.0
([decision 0028](decisions/0028-plugins-are-the-source.md)). A packaged project has none of it; a
committed one takes the new release's copies from `scripts/build-committed.py` (§ 4).

| Path | Notes |
|---|---|
| `.claude/skills/*` | All skill folders: each `SKILL.md`, and the reference files and scripts beside it. Skills are framework playbooks; rewrite by replacement. |
| `.claude/agents/*` | All agent definitions. The `model:` field in frontmatter is a framework decision — don't override casually (see `docs/COST-MODEL.md`). |
| `.claude/workflows/*` | Dynamic workflow scripts |
| `.claude/hooks/*` except `config.sh` | Hook scripts and their helpers (`_lib.sh`, `json-get.*`, `transcript-text.*`) — project values live in `config.sh` (merge bucket), so the scripts stay replaceable. Keep the scripts' executable bit |
| `.claude/rules/code-quality.md` | Universal — language-agnostic engineering standards |
| `.claude/rules/testing.md` | Universal — testing discipline |
| `.claude/rules/security.md` | Universal — OWASP-style baseline |
| `.claude/rules/git-workflow.md` | Universal — commit prefixes, branch discipline |
| `.claude/rules/docker.md` | With the `docker` module — how an agent runs its commands |
| `docs/SPEC-MODEL.md` | Framework reference doc — a packaged project has none: the plugin carries it |
| `docs/COST-MODEL.md` | Framework reference doc — a packaged project has none: the plugin carries it |
| `docs/MEMORY-STRATEGY.md` | Framework reference doc — a packaged project has none: the plugin carries it |
| `docs/MCP-INTEGRATION.md` | Framework reference doc — a packaged project has none: the plugin carries it |
| `docs/PROSE-PATTERNS.md` | Framework reference doc — a packaged project has none: the plugin carries it |
| `docs/PARALLEL-AGENTS.md` | The `parallel-agents` module's guide, a framework reference doc — a packaged project has none: the plugin carries it ([decision 0044](decisions/0044-parallel-agents-guide-in-the-plugin.md)). Up to v2.4.0 the module copied it into the project, to merge: the first upgrade past that splits the copy, and keeps what the team recorded in `docs/SHARED-SERVICES.md` |
| `docs/process/0000-pdr-template.md` | The PDR template |
| `specs/_templates/*` | The spec-folder templates (`spec.md`, `plan.md`, `tasks.md`) — merge instead if your team customized them. Your filled-in specs are project-owned |
| Module scripts | `ops/agent/*.sh` (`scripts/agent/` before decision 0032: move the folder with `git mv`, then copy), `.github/workflows/secret-scan.yml`, `.gitlab/ci/adf.yml` (the `gitlab` module's gate jobs; its settings are in `.gitlab-ci.yml`, under Merge) — a packaged project has no worktree scripts once its release's plugin carries them as commands (`adf-worktree-new`, decision 0027); `worktree.conf` stays, under Merge |

### Merge required

| Path | Why it needs merging |
|---|---|
| `AGENTS.md` | Project identity (stack, conventions, terminology) — your team filled this in |
| `.claude/rules/claude-code.md` | The Claude Code layer; may include team-specific notes |
| `.gemini/settings.json` | Gemini CLI's settings; may hold the team's own |
| `.claude/settings.json` | Hooks, permissions, env vars — team-customized |
| `.claude/hooks/config.sh` | Protected branches, append-only and generated paths, sensitive paths (`CAREFUL_GLOBS`), env template |
| `CONTRIBUTING.md` | Your branching model, status vocabulary, what's enforced |
| `docs/CONSTITUTION.md` | Your principles (the template's wording around them changes) |
| `specs/README.md` | The spec process — teams sometimes adjust it |
| `docs/process/README.md`, `docs/reference/README.md` | Framework prose around your own index |
| `docs/TRACKER-INTEGRATION.md` | Your tracker, MCP setup, allowlist |
| `docs/getting-started/DEV-SETUP.md` | Your prerequisites, setup steps, commands, and troubleshooting |
| Module configuration | `ops/agent/worktree.conf`, `.worktreeinclude`, `.github/pull_request_template.md`, `.github/workflows/branch-policy.yml`, `.github/ISSUE_TEMPLATE/*`, `.gitlab/merge_request_templates/Default.md`, `.gitlab/issue_templates/*`, `.gitlab-ci.yml` (the `gitlab` module's include, `ADF_` variables, and `workflow:` rules beside your own jobs), `.gitleaks.toml`, `.githooks/pre-push`, `.mcp.json` (the `clickup` module — rerun `modules/clickup/install.sh`, which merges), the docker rules in `.claude/settings.json` (the `docker` module — rerun `modules/docker/install.sh`, which merges), the e2e rules there (the `e2e` module — rerun `modules/e2e/install.sh`), the unit rules there (the `unit` module — rerun `modules/unit/install.sh`), `docs/SHARED-SERVICES.md` (the `parallel-agents` module), `docs/TIME-TRACKING.md` (the `time-tracking` module), `docs/END-USER-DOCS.md` (the `end-user-docs` module) |
| `.claude/rules/architecture.md` | Has `<!-- CUSTOMIZE -->` markers for paths and patterns |
| `.claude/rules/ui-ux.md` | Customize for your UI framework |
| `.claude/rules/deployment.md` | Customize for your infra |
| `.claude/rules/performance.md` | Customize for your perf budget and stack |
| `.claude/rules/observability.md` | Customize for your logging/tracing stack |
| `.claudeignore` | Teams prune/extend entries for their stack |

### Project-owned

| Path | Notes |
|---|---|
| `specs/NNN-<slug>/*` and legacy `specs/<feature>.md` | Your spec folders and specs. Never overwritten. |
| `docs/architecture/decisions/*`, `docs/process/pdr-*` | ADRs and PDRs |
| `docs/reference/*` pages | Your code-level reference pages |
| `docs/architecture/*` | Project-specific architecture docs you authored |
| `README.md`, `docs/ARCHITECTURE.md`, `docs/GLOSSARY.md`, `docs/TEST-SUITES.md`, `docs/infrastructure/*`, `docs/security/*`, `evals/*`, `specs/*` | The skeleton's starter pages, which adoption fills in — yours from then on (`specs/README.md` and `specs/_templates/*` excepted, above) |
| Any source code | Out of scope for the upgrade |

The taxonomy is also data: `scripts/upgrade-buckets.json`, which the scripted upgrade reads. A path it
doesn't name is merge required. The static checks keep it and these tables equal.

## The scripted upgrade

From v2.0.0, the deterministic part of an upgrade is a script
([decision 0046](decisions/0046-a-scripted-upgrade-from-the-new-release.md)). `/adf:upgrade` runs it and
keeps the judgment; you can run it yourself.

- **In a project with the `adf` plugin on,** `adf-upgrade [<tag>] [--dry-run]` finds a framework
  checkout with history — `$ADF_FRAMEWORK`, a local marketplace clone, or a clone it caches in
  `~/.cache/adf/` — and runs the new release's own `scripts/upgrade.py`. The plugin you have is the old
  release, so it never upgrades with its own code.
- **Anywhere else** (a committed install, another AI tool), run the script from a framework checkout at
  the release you upgrade to:

  ```bash
  git -C /path/to/AgenticDevelopmentFramework checkout v<X.Y.Z>
  python3 /path/to/AgenticDevelopmentFramework/scripts/upgrade.py . --dry-run
  python3 /path/to/AgenticDevelopmentFramework/scripts/upgrade.py . [--add-modules <a,b>]
  ```

It runs on the upgrade's own branch, never the default branch or a hub's main checkout, with a clean
working tree, and commits nothing. It:

1. reads the stamp, and builds the old and new copies of every file: `git show` at each release for
   the skeleton and the modules' files, and `scripts/build-committed.py` from each release's tree for a
   committed install's machinery;
2. moves a module's folder its `module.json` says it moved from, and runs the releases' migrations
   (`scripts/migrations/`);
3. overwrites, merges (`git merge-file`), adds, deletes, and renames each file by its bucket — leaving
   conflicts marked, and listing what it won't decide: a file you deleted that changed, a file you
   edited that was deleted, a new file you already have;
4. reruns the installed modules' installers, moves the pin, drops allow rules a broader one in the same
   `allow` list covers (`Bash(make *)` covers `Bash(make test)`; never `ask` or `deny`), points the
   reference docs at the release (packaged), and restamps;
5. checks the settings parse and smoke-tests each hook, with `CLAUDE_PLUGIN_ROOT` and
   `CLAUDE_PROJECT_DIR` set.

Its report — `$(git rev-parse --git-dir)/adf-upgrade/report.md`, and `report.json` — says what needs
you (conflicts, permission changes, modules, connections, files to decide, migrations), what it applied (each clean
merge with its hunk count, so you know where to look), the checks, the commands for each machine
([below](#on-each-machine-after-the-merge)), and
the follow-ups to run after the merge. Review the diff, resolve the conflicts, and approve the
permission changes; nothing lands without the pull request's review.

`/adf:upgrade` also offers the services `/adf-connect:connect` learned since your release, and the
older ones your project uses but hasn't connected. Each one you choose is a follow-up to run after the
merge; the upgrade never adds a server to `.mcp.json`.

On every upgrade, `/adf:upgrade` also runs the compatibility pass: it checks the project's own lines
in `AGENTS.md`, the rules, and any `CLAUDE.md` or `GEMINI.md` against the new release's rules. A new
framework rule can collide with an old project line that merged cleanly. You approve its table with
the conflict resolutions, and the pull request's body lists it under `## Compatibility`
([decision 0099](decisions/0099-a-compatibility-pass-for-legacy-instructions.md)).

**When a project rule and a framework rule conflict, the framework's wins by default, and each case is
evaluated** ([decision 0120](decisions/0120-the-frameworks-rule-wins-a-conflict-case-by-case.md)). The
table gives each conflict its own row, with both rules, the outcome, and why: the framework's rule
applies, both hold once the project's is narrowed, or the project's stays for a reason that holds today
(a legal, contractual, or security obligation, or a technical constraint), recorded as an override. A
constitution principle that conflicts isn't edited: its amendment is a follow-up in its own pull
request.

A project below v2.0.0, or a release before the script, follows the procedure below.

## On each machine, after the merge

The upgrade moves the pin in the project's settings, not the plugins on each machine
([decision 0090](decisions/0090-each-machine-re-adds-the-marketplace-at-the-pin.md)). Claude Code
registers a marketplace once per machine, under the name its manifest gives, at the ref it was first
added with. Each release is its own marketplace, `aplyca-v<X-Y-Z>` — the tag with its dots as
hyphens, `aplyca-v2-15-0` for v2.15.0 — and the upgrade renames the project's settings to the new
release's: the marketplace's key, each `<plugin>@…` in `enabledPlugins`, and each read rule
([decision 0117](decisions/0117-each-release-is-its-own-marketplace.md)). So each machine adds the
new release's marketplace at its tag and installs each plugin under its name: a new name is a new
plugin, with nothing to update. From the project's folder, once the upgrade merges:

```bash
claude plugin marketplace add aplyca/AgenticDevelopmentFramework#v<X.Y.Z> --scope project   # the pin the upgrade moved to
claude plugin install <plugin>@aplyca-v<X-Y-Z> --scope project    # each plugin the merged settings turn on
claude plugin uninstall <plugin>@<old name> --scope project       # each one under the old release's name: this checkout's copy only
git restore .claude/settings.json                                 # the commands above rewrite it: keep the merged file
claude plugin list                                                # each plugin shows Version: <X.Y.Z>
```

Then `/reload-plugins` in an open session, or start a new one. The upgrade's report lists these
commands with the release, the names, and the plugins filled in. A project whose marketplace comes
from a fork adds it by the source in its settings: the `repo`, or the `url` of a `git` source. The
uninstall drops this checkout's record of the old release, and only that one: a worktree that still
pins it keeps its own. An upgrade to an unreleased commit keeps the pin and the name, and refreshes
instead: `claude plugin marketplace update <name>`, then `claude plugin update` for each plugin.

- **Always pass `--scope project`.** Without it, the add also declares the marketplace in your user
  settings, at that ref. To drop a declaration left that way, first `cd` into a project whose
  `.claude/settings.json` declares that marketplace. Run anywhere else, the remove finds no other
  declaration and uninstalls every plugin from the marketplace, in every project. The guard runs it
  only where the project declares it — here for `aplyca`, the name before decision 0117; put a
  release's name in both places for one of those:

  ```bash
  grep -q '"aplyca"' .claude/settings.json && claude plugin marketplace remove aplyca --scope user
  ```

  If the plugins were uninstalled anyway, run the commands above from each project's folder.
- **Don't remove the marketplace to re-add it.** `claude plugin marketplace remove <name>` without
  `--scope` uninstalls every plugin from it, and rewrites the project's committed settings.
- **One registration per marketplace, per machine.** Each release is its own marketplace, so a project
  runs the release it pins whatever the machine's other projects and worktrees pin
  ([decision 0117](decisions/0117-each-release-is-its-own-marketplace.md)). A project still on
  `aplyca`, the one name before that decision, shares it with every other project on it: the machine
  follows whichever one ran the add last ([decision 0016](decisions/0016-packaged-install.md)), and a
  session that starts in a checkout with another pin can move it too. The session-context hook says
  when the plugins running differ from the checkout's pin, gives these commands, and names the
  checkouts of the repository that pin another release under the same name
  ([decision 0116](decisions/0116-a-session-says-when-its-plugins-arent-the-pin.md)). It also names a
  copy from another release's marketplace — a user- or local-scope install — which runs beside the
  project's, every hook twice.
- **A release nobody on the machine pins any more** keeps its clone and cache, about 8 MB. Once no
  checkout on the machine names it, drop it from a folder whose settings don't:
  `claude plugin marketplace remove aplyca-v<X-Y-Z>`. It uninstalls every plugin from that
  marketplace, in every project.

## Upgrade procedure

Concrete steps. Do this on a branch in the target project.

### 1. Identify the baseline

Read the skeleton-source stamp on the first line of your project's `AGENTS.md` (of `CLAUDE.md`, before v2.0.0). If absent, infer it: read the framework's `git log --oneline` and pick the latest SHA whose features you can identify in your project. Record this as `OLD_SHA`.

The target is the newest release, `vX.Y.Z` (`git -C /path/to/AgenticDevelopmentFramework tag --list 'v*' --sort=-v:refname | head -1`). The commit its tag points to is `NEW_SHA`.

### 2. Read the changelog

Start with [`CHANGELOG.md`](../CHANGELOG.md) at the framework repo root — each entry classifies its upgrade impact against the three buckets, so most of the manual cross-referencing is done for you.

For finer detail (or if the changelog hasn't been updated for a recent commit), drop to git:

```bash
git -C /path/to/AgenticDevelopmentFramework log --oneline OLD_SHA..NEW_SHA
git -C /path/to/AgenticDevelopmentFramework diff --stat OLD_SHA..NEW_SHA -- skeleton/ modules/ plugins/
```

This is your shopping list. Cross-reference each commit against the three buckets above.

### 3. Branch in the target project

```bash
git checkout -b chore/skeleton-upgrade-<NEW_SHA>
```

### 4. Bucket-by-bucket execution

**Bucket 1 — overwrite**: copy each file from the new release over your project's copy. Don't think hard about these.

A committed install writes the new release's machinery into an empty folder first, with the modules you
have, then copies it over; the universal rules come from the skeleton:

```bash
FW=/path/to/AgenticDevelopmentFramework
python3 $FW/scripts/build-committed.py /tmp/adf-new --modules <your modules, comma-separated>   # committed install only
cp -R /tmp/adf-new/. .                     # skills, agents, workflows, hook scripts, reference docs
cp $FW/skeleton/.claude/rules/{code-quality,testing,security,git-workflow}.md .claude/rules/
```

To see what changed in the machinery between your baseline and the new release, write the old one too —
from a checkout of the framework at your baseline, the same command; a release before v2.0.0 keeps it
in `skeleton/.claude/` and `skeleton/docs/` instead — and `diff -rq` the two folders.

Inspect the diff for surprise (removed files, renamed files). Adjust if the framework has restructured anything.

**Bucket 2 — 3-way merge**: for each file, you need three versions: the old skeleton's, the new skeleton's, and your project's. Use `git merge-file` or your editor's 3-way merge:

```bash
git -C /path/to/AgenticDevelopmentFramework show OLD_SHA:skeleton/AGENTS.md > /tmp/agents-old.md
cp /path/to/AgenticDevelopmentFramework/skeleton/AGENTS.md /tmp/agents-new.md
git merge-file --diff3 -p AGENTS.md /tmp/agents-old.md /tmp/agents-new.md > /tmp/agents-merged.md
```

Resolve conflicts manually. The principle: keep your customizations (project identity, custom paths, team-specific notes), accept structural changes (new sections, reorganized tables, updated wording in framework boilerplate). Where a customization
contradicts a framework rule, the framework's wins unless evaluating that case shows a reason to keep
yours (decision 0120).

**Bucket 3 — leave alone**: no action.

### 5. Verify

- **Configuration is valid:** `python3 -m json.tool .claude/settings.json`, and every hook entry nests its command in a `hooks` array.
- **Hooks fire:** pipe a sample event into each — e.g. `printf '{"cwd":".","tool_input":{"command":"git push origin main"}}' | .claude/hooks/guard-git.sh; echo $?` prints `2`.
- **Both instruction files load:** start a new Claude Code session and check `/memory` — `AGENTS.md` and `.claude/rules/claude-code.md`.
- **Your own evals,** if the project keeps any (`evals/`).
- **A smoke test** of a skill that changed — invoke it and confirm it references the right project paths.

### 6. Update the baseline

Edit the first line of `AGENTS.md`:

```markdown
<!-- Skeleton source: <vX.Y.Z> · <NEW_SHA> (<today's date>) · modules: <list or none> -->
```

Commit with a clear message:

```
chore: upgrade skeleton to <vX.Y.Z>

What changed:
- Added /spec-drift skill
- Spec template now includes Mermaid section
- New docs: COST-MODEL, MEMORY-STRATEGY, MCP-INTEGRATION

Customizations preserved:
- architecture.md (project paths)
- AGENTS.md (stack notes)
```

## AI-assisted upgrades

In Claude Code, run `/adf:upgrade`: it runs the scripted upgrade, resolves what needs judgment with you,
and opens the draft pull request. You approve the modules, each conflict's resolution, and each
permission change; clean merges and scripted steps need no plan row (decision 0046).

Without the plugin, you can have an AI tool do most of step 4 for you. The pattern preserves the plan-then-execute gate, so you stay in control.

**Setup**: open the target project in Claude Code. Make sure the framework repo is checked out somewhere local.

**Prompt template**:

```
Upgrade this project's skeleton from <OLD_SHA> to <NEW_SHA>.

Framework repo: /path/to/AgenticDevelopmentFramework
Refer to docs/UPGRADING.md in that repo for the file taxonomy and procedure.

Step 1 (now): produce the merge plan as a checklist — for each
changed file in the framework's git log between those SHAs, classify
it as overwrite / merge / skip, and for merge files note what my
project has customized. Where a project rule conflicts with a framework
rule, list each case on its own with both rules: the framework's wins
unless you find a concrete reason to keep mine. Wait for my approval
before executing.

Step 2 (after approval): execute file by file. For merge files, show
me the proposed merged content before writing.
```

For ambiguous merge decisions (e.g., "the framework removed a rule we relied on"), invoke `/evaluate` to get options-with-tradeoffs analysis before deciding.

**Don't let the AI skip the plan gate.** Upgrades silently breaking customizations is the failure mode this guide exists to prevent.

## Common upgrade scenarios

### "We adopted before the `3eb7777` release (2026-10-01, plugin 0.2.x)"

That release fixes three defects that affect every adopting repository — do these first, even if you
upgrade nothing else (details in [`CHANGELOG.md`](../CHANGELOG.md)):

1. **Add `@AGENTS.md` as the first instruction of `CLAUDE.md`.** Without it, Claude Code never reads
   `AGENTS.md` when a `CLAUDE.md` exists.
2. **Fix the hook schema in `.claude/settings.json`.** Flat `{"matcher", "command"}` entries never
   ran, and `$CLAUDE_FILE_PATH` doesn't exist. Copy `.claude/hooks/`, set `config.sh`, and wire the
   hooks as nested `hooks` arrays. A custom hook you wrote on the old pattern (for example, "every
   env var read in code is declared in the template") is now `check-env-declared.sh` — or port yours
   to read `tool_input.file_path` from stdin and exit 2 to report.
3. **Remove `user_invocable:` from custom skills** — the key is ignored.

Then decide how far to go: the spec-folder workflow (new skills, templates, `specs/README.md`) is the
main benefit. Existing single-file specs stay as they are; new work uses folders, and a legacy spec
moves into a folder the next time it changes.

### "We adopted before the `7383422` release (2026-10-01, plugin 0.2.4)"

Start with the plugin: install it in the project with `--scope project` (the README's install prompt
does it and reports a user-scope copy to remove), then run `/upgrade` in a new session. It applies
the release's parts newest first and offers the modules you don't have. If the project uses the
parallel-agents module, run it from a worktree: from this release on, the main checkout takes no edits.

### "Our project has a `CLAUDE.md`" — moving to v2.0.0

From v2.0.0 a project has no `CLAUDE.md` ([decision 0024](decisions/0024-agents-md-only.md)). Claude Code reads `AGENTS.md`
natively, and a `CLAUDE.md` makes it read that file instead. `/upgrade` moves it in the same pull
request:

- **The stamp** goes to `AGENTS.md`'s first line.
- **The Claude Code layer** goes to `.claude/rules/claude-code.md`, with your customizations and the
  packaged names note.
- **Anything else your team added:** project facts go to `AGENTS.md`, Claude-specific instructions to
  the rule.
- **`CLAUDE.md` is deleted.**

Every machine and CI job then needs Claude Code v2.1.281 or later. A developer with a `CLAUDE.md` above
the repository, or a `CLAUDE.local.md` in it, moves or removes it — or sets **Project instructions**
to `claude-md-and-agents-md` in `/config`. The session-context hook says when one is in the way.

### "Our project has a `GEMINI.md`" — moving to v2.0.0

From v2.0.0 a project has no `GEMINI.md` ([decision 0025](decisions/0025-no-gemini-md.md)). Antigravity reads `AGENTS.md`
natively and loads a `GEMINI.md` beside it, so the skeleton's — which imported `AGENTS.md` and
restated its workflow — only repeated it. `/upgrade` deletes one that's unchanged. A customized one
moves: what's shared into `AGENTS.md`, what only Antigravity needs into `.agents/rules/antigravity.md`
(`trigger: always_on`). A team on Gemini CLI takes `.gemini/settings.json`, which points it at
`AGENTS.md`.

### "Our settings still turn on `aplyca-adf`" — moving to v2.0.0

From v2.0.0 the framework's plugin is `adf` ([decision 0023](decisions/0023-plugins-by-concern.md)):
`/adf:triage` instead of `/aplyca-adf:triage`. Upgrade the usual way, with `/aplyca-adf:upgrade` in a
new session. It reads the release's migration steps and renames the plugin everywhere the project
names it:

- `enabledPlugins`: `adf@aplyca` replaces `aplyca-adf@aplyca`. The marketplace's `renames` map lets
  Claude Code rewrite that key itself once its copy of the marketplace is at v2.0.0, so the change may
  already be there, uncommitted.
- The read rule: `Read(~/.claude/plugins/cache/aplyca/adf/**)`.
- The names people type, in the names note and `DEV-SETUP.md`: `/adf:triage`,
  `@adf:code-reviewer`.

Once its pull request merges, each developer runs `/plugin install adf@aplyca` once in a session — a
marketplace from GitHub doesn't fetch a renamed plugin on its own — and removes the old one:
`claude plugin uninstall aplyca-adf@aplyca --scope project`. A developer with another project still on
v1 sees that project's marketplace entry follow whichever project they opened last; upgrade both.

### "We adopted before v1.0.0 (2026-10-02)"

The installer plugin is now `adf` (it was `aplyca-adf` from v1.0.0 to v2.0.0); the project's settings
still turn on `aplyca-framework`.
Install `adf` with the README's install prompt, which refreshes the marketplace first, then run
`/adf:upgrade` in a new session. It replaces the old name in the committed settings, pins the
marketplace to the release, and restamps with the version. Once its pull request merges, remove the
old plugin from each machine that installed it:
`claude plugin uninstall aplyca-framework@aplyca --scope project`.

### "We use the packaged install" — or want to

A packaged project ([decision 0016](decisions/0016-packaged-install.md)) doesn't commit the skills,
agents, workflows, hook scripts, or the framework's reference docs
([decision 0019](decisions/0019-reference-docs-in-the-plugin.md)), nor the `parallel-agents`
module's `/dispatch` once its pinned release's plugin carries it
([decision 0020](decisions/0020-every-task-through-dispatch.md)): they come from the `adf`
plugin, pinned to a release tag in `.claude/settings.json`. Upgrading it means two things:

- **Bump the pin:** the marketplace's `"ref"` moves to the new release tag, `vX.Y.Z`. That one line upgrades
  every skill, agent, workflow, hook, and reference doc. The project's links to the reference docs
  name the release too: `python3 <framework>/scripts/link-reference-docs.py . --packaged vX.Y.Z`,
  from the new release, moves them. Every project moves from release to release, committed ones
  too: their pin keeps the plugin's copies at the same release as their committed files. Each
  machine then adds the marketplace at the new pin
  ([§ On each machine](#on-each-machine-after-the-merge)).
- **Merge the committed layer** as in the procedure above — `AGENTS.md`, `.claude/rules/claude-code.md`, the settings
  (never adding a `hooks` block), `config.sh`, the rules, the docs, and the modules — and skip every
  path the plugin carries.
- **Turn on the plugin that carries an installed module's skills** when it isn't `adf`
  ([decision 0023](decisions/0023-plugins-by-concern.md)) — `adf-dev` for `docker`, `e2e`, and `unit`: `"adf-dev@aplyca-v<X-Y-Z>": true` in
  `enabledPlugins`, its read rule, and no committed copy of the module's skills. The same pin covers
  it.

`/adf:upgrade` does both, and offers to switch a committed project to packaged (or back). The
switch is recorded as a process decision (PDR) in the same pull request, and it removes only the
machinery files unchanged since your baseline. A skill or hook your team edited stays committed,
under a name of its own, or goes upstream as a change to the framework.

### "We adopted before the modules existed"

Your stamp has no `modules:` part, so nothing optional was installed. `/upgrade` lists the modules
you don't have and recommends the ones your repository's facts support
([`modules/README.md`](../modules/README.md) § Recommending a module). The ones you choose join the
same upgrade pull
request, with their customize steps. Choosing `parallel-agents` moves the upgrade itself into a
worktree, so the main checkout stays clean from the start. By hand: `cp -Rn modules/<name>/files/.` (no
overwrite) and follow its `MODULE.md`.

### "I just want one new skill" (e.g. `/triage`)

You don't need a full upgrade. Write the committed machinery into a scratch folder and take the skill
directory from there:

```bash
python3 /path/to/AgenticDevelopmentFramework/scripts/build-committed.py /tmp/adf-new
cp -R /tmp/adf-new/.claude/skills/triage .claude/skills/
```

Skills appear in Claude Code's `/` menu automatically. Check that the skill doesn't depend on
something you don't have yet — `/write-plan`, for example, expects the spec-folder templates.

### "I want the spec-folder templates"

`specs/_templates/` is new. Copy it and `specs/README.md`; keep your existing specs where they are.
If your team customized the old single-file `specs/_template.md`, carry those changes into
`specs/_templates/spec.md` (the multi-perspective sections are the same; the Technical section moved
to `plan.md`), then delete the old template.

Existing filled-in specs are project-owned and unaffected — a legacy spec moves into a folder the next
time it changes.

### "Rules changed but I customized architecture.md"

3-way merge. Example: the framework added a "Module boundaries" section to `architecture.md` and your team added a "Custom: API client patterns" section.

```bash
# Generate the 3-way diff
git -C /path/to/AgenticDevelopmentFramework show OLD_SHA:skeleton/.claude/rules/architecture.md > /tmp/arch-old.md
diff /tmp/arch-old.md /path/to/AgenticDevelopmentFramework/skeleton/.claude/rules/architecture.md
# Manually paste the new "Module boundaries" section into your project's
# architecture.md, preserving your "Custom: API client patterns" section.
```

If the same heading was edited in both (yours and the framework's), read both and evaluate the case: where they contradict, the framework's version wins unless a concrete reason keeps yours (decision 0120). Reapply the local notes that don't contradict it underneath.

### "An agent's model changed (Sonnet → Haiku)"

Agents are safe-to-overwrite — accept the new model. The framework's per-agent recommendations are documented in `docs/COST-MODEL.md`. A project's own override is a row in its `.claude/rules/claude-code.md`, which the upgrade merges rather than overwrites; check that its reason still holds against the new default. An override made by editing the agent's `agent.md` (committed install) is lost on copying: move it into the rule (`docs/COST-MODEL.md` § Per-agent recommendations), or re-apply it after copying.

### "A skill was renamed or removed"

Treat as a deliberate framework decision. Read the commit message. If a skill was removed, your project's references to it (in `.claude/rules/claude-code.md`, in team docs) need updating. If it was renamed, update references.

## What this guide doesn't cover

- **A scripted upgrade below v2.0.0** — the script starts at v2.0.0 (§ The scripted upgrade); a project below it follows the manual procedure in this guide.
- **Releases before v1.0.0** — they have no tags; their SHAs are the version.
- **Breaking-change detection** — read [`CHANGELOG.md`](../CHANGELOG.md) for per-entry upgrade impact, then commit messages between OLD_SHA and NEW_SHA for anything not yet captured there.
- **Forking the framework** — if your team has diverged so far that upgrading is no longer cost-effective, you've effectively forked. Document the divergence and stop tracking upstream.

## See also

- [`SETUP.md`](./SETUP.md) — initial skeleton adoption (the upgrade is the long-tail follow-up to this)
- [`../plugins/adf/docs/COST-MODEL.md`](../plugins/adf/docs/COST-MODEL.md) — model recommendations that affect agent frontmatter
- [`../plugins/adf/docs/MEMORY-STRATEGY.md`](../plugins/adf/docs/MEMORY-STRATEGY.md) — memory survives upgrades; rules and `AGENTS.md` may not
- [`../skeleton/evals/README.md`](../skeleton/evals/README.md) — regression-checking pattern for after an upgrade
