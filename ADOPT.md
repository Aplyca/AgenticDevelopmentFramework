# Adopt the framework — for AI agents

You were asked to adopt, use, install, or set up the Agentic Development Framework in a project. This
page is the procedure. Don't copy files from this repository by hand: the adoption fills the skeleton
from verified facts about the project, stamps the version it came from, and lands as a draft pull
request — the `adf` plugin's `/adf:adopt` does all of that.

The project is the one the developer named, usually your session's folder. Before step 1, tell the
developer what you'll do — install the plugin for this project only, then adopt the framework on a
branch, delivered as a draft pull request — and wait for their go-ahead.

## 1. Check the project

- **Not a git repository?** Offer `git init -b <default branch>` (ask for the name; suggest `main`).
  A new project with no code yet is fine: `/adopt` has a mode for it.
- **Already adopted?** If the first line of `AGENTS.md` — or of `CLAUDE.md`, before v2.0.0 — is a
  `Skeleton source:` stamp, the framework is already here.
  When `.claude/settings.json` enables `adf@aplyca-v<…>` or `adf@aplyca`, a developer joining the project has
  nothing to install: they start a new session and accept the prompt to trust the folder. Ask
  whether they want an upgrade instead; if so, follow steps 2 and 3 with `/upgrade` in place of
  `/adopt`.
- **The main checkout of a hub?** If `ops/agent/worktree.conf` (or `scripts/agent/worktree.conf`)
  exists and `git rev-parse --git-dir` equals `git rev-parse --git-common-dir`, stop: the hub takes no edits. Ask
  the developer to start a session in a worktree and run this there.

## 2. Install the plugin for this project only

Skip this step when `.claude/settings.json` already enables `adf@aplyca-v<…>`, `adf@aplyca`, or
`aplyca-adf@aplyca`, its name before v2.0.0. Otherwise find the newest release, the first tag
`git ls-remote --tags --refs --sort=-v:refname https://github.com/aplyca/AgenticDevelopmentFramework 'v*'`
prints, and run, from the project's root, with that tag in place of `<tag>`:

```bash
claude plugin marketplace add aplyca/AgenticDevelopmentFramework#<tag> --scope project
claude plugin install adf@<marketplace> --scope project
```

`<marketplace>` is the name the first command prints: each release is its own marketplace,
`aplyca-v2-15-0` for v2.15.0
([decision 0117](docs/decisions/0117-each-release-is-its-own-marketplace.md)). Never a bare `adf`:
Claude Code takes whichever marketplace on the machine lists it.

Always at the tag, the release `/adopt` pins: Claude Code keeps one copy of the marketplace per
machine, at the ref it was first added with. Added without one, it follows the default branch,
unreleased changes included, and the pin doesn't move it
([decision 0091](docs/decisions/0091-the-install-adds-the-marketplace-at-the-newest-release.md)).
Always with `--scope project`: without it, Claude Code installs at user scope, which turns the plugin
on in every project on the machine. If `claude plugin list` also shows the plugin at user scope, tell
the developer, with the commands that remove that copy (the plugin's
[README § Install](plugins/adf/README.md#install)); don't run them.

The install changes `.claude/settings.json`. Show the developer the diff and leave it uncommitted: the
adoption's pull request carries it.

## 3. Run the adoption

The plugin's skills load when a session starts, so this session doesn't have `/adopt` yet. Either:

- **Hand over:** tell the developer to start a new session in the project and run
  `/adf:adopt` (`/adf:upgrade` for an adopted project; `/aplyca-adf:upgrade` in one adopted before
  v2.0.0, whose settings still enable `aplyca-adf@aplyca` — it renames the plugin as it upgrades).
- **Continue here:** find the marketplace's folder — the `installLocation` of that marketplace in
  `claude plugin marketplace list --json` — then read
  `plugins/adf/skills/adopt/SKILL.md` (or `upgrade/SKILL.md`) inside it and follow it step
  by step. It is the same procedure `/adopt` runs.

Its ground rules hold either way: every filled placeholder traces to a file you read, nothing is
committed to the default branch (except a new repository's first commit, with the developer's yes),
and nothing is pushed until the developer approves. The project's own `AGENTS.md`, `CLAUDE.md`,
`GEMINI.md`, and rules go through its compatibility pass (`adopt/compatibility.md`, beside the skill)
before they're merged. A process line of their own, such as "ask before each commit", is dropped or
recorded as an override, never kept beside the framework's
([decision 0099](docs/decisions/0099-a-compatibility-pass-for-legacy-instructions.md)).
