# 0117: Each release registers as its own marketplace

- **Status:** accepted
- **Date:** 2026-12-12
- **Amends:** [0016](0016-packaged-install.md) — the marketplace's name, `aplyca` until now;
  [0090](0090-each-machine-re-adds-the-marketplace-at-the-pin.md) — the commands for each machine
  install under the new name instead of re-pointing the old one;
  [0091](0091-the-install-adds-the-marketplace-at-the-newest-release.md) — the install names the
  marketplace of the release it adds; [0116](0116-a-session-says-when-its-plugins-arent-the-pin.md) —
  the session-context hook finds the project's marketplace by its name

## Context

- **Claude Code keeps one registration and one copy per marketplace name per machine** (decisions
  0016, 0090). Every project and worktree that turned on `adf@aplyca` shared them, whatever release
  it pinned. With Claude Code 2.1.332, a session that starts in a checkout with another pin moves
  them, and every project on the machine follows
  ([#212](https://github.com/aplyca/AgenticDevelopmentFramework/issues/212)): a worktree of a
  feature branch cut before an upgrade put a v2.13.1 project on v2.12.0's skills.
- **Decision 0116 reports the mismatch; it doesn't stop it.** Only a release with the check can
  report, and a feature branch cut before an upgrade keeps moving the copy until it's brought up to
  date or removed.
- **Tested on Claude Code 2.1.337** with a scratch configuration (`CLAUDE_CONFIG_DIR`), scratch
  projects, and a local repository served over HTTP with tags whose manifests carry different names
  (`aplyca`, `aplyca-v2-12`, `aplyca-v2-13`, `aplyca-v2-15`). No real registration changed, and no
  folder was trusted:
  - **The registration's name is the manifest's.**
    `claude plugin marketplace add <source>#<tag> --scope project` registers the marketplace under
    the `name` in `.claude-plugin/marketplace.json` at that tag; the add has no option to choose
    another. A settings key that differs from that name is never
    registered: `claude plugin install adf@<key> --scope project` answered that the marketplace has
    no `adf`.
  - **Two names from one repository live side by side.** Added at two tags, `aplyca-v2-12` and
    `aplyca-v2-13` got a clone each, a cache each (`cache/aplyca-v2-12/adf/2.12.0`,
    `cache/aplyca-v2-13/adf/2.13.1`), and an install record each. Each project loaded its own
    release, and the skill stayed `adf:hello` in both: the prefix is the plugin's name, not the
    marketplace's.
  - **One name at two refs still moves.** With `aplyca-v2-15` at v2.15.0, an add at v2.15.1 from
    another project answered that the marketplace "now points at" v2.15.1, and that its installed
    plugins update from the new source. So a name per minor line leaves the patch releases sharing,
    and 9 of the 28 tags are patches.
  - **An upgrade on a machine is an add and an install.** A project moved from `aplyca` at one tag
    to `aplyca-v2-15` at the next loaded the new release after `marketplace add` and
    `plugin install adf@aplyca-v2-15 --scope project`. Another project still on `aplyca` kept its
    release. `claude plugin uninstall adf@aplyca --scope project` removed only the first project's
    install record. The add dropped `"autoUpdate": true` from the settings, as 0090 found.
  - **Two `adf` plugins from different marketplaces both load.** With `adf@aplyca-v2-12` at user
    scope and `adf@aplyca-v2-13` in the project, the session listed both plugins and loaded both
    skill folders, under one `adf:hello`. Under one marketplace name, the user's and the project's
    install were one plugin.
  - **A bare `claude plugin install adf --scope project` picks a marketplace on its own** when
    several list `adf`: it installed `adf@aplyca-v2-12` in a project whose settings named
    `aplyca-v2-15`.
  - **Removing an old marketplace is clean once nothing uses it.** `claude plugin marketplace remove
    aplyca-v2-12`, from a folder whose settings don't name it, removed the registration and every
    install record from it on the machine, and left the other projects' settings alone.
  - A release costs a machine about 6 MB of clone and 1–2 MB of cache for the three plugins.

## Decision

- **Each release is its own marketplace, `aplyca-v<X-Y-Z>`:** its tag with the dots as hyphens,
  `aplyca-v2-15-0` for v2.15.0. `scripts/build-plugins.sh` writes the name into
  `.claude-plugin/marketplace.json` from `adf`'s version, as it writes the other plugins' versions
  (decision 0023), so a release pull request sets it and its tag carries it. The static checks fail
  on drift.
- **A project names it in three places in `.claude/settings.json`,** all written by `/adf:adopt` for
  the release it pins:

  ```json
  {
    "extraKnownMarketplaces": {
      "aplyca-v2-15-0": {
        "source": { "source": "github", "repo": "aplyca/AgenticDevelopmentFramework", "ref": "v2.15.0" },
        "autoUpdate": true
      }
    },
    "enabledPlugins": { "adf@aplyca-v2-15-0": true },
    "permissions": { "allow": ["Read(~/.claude/plugins/cache/aplyca-v2-15-0/adf/**)"] }
  }
  ```

- **`scripts/upgrade.py` renames them on every upgrade to a release:** the marketplace's key, each
  `<plugin>@<old name>` in `enabledPlugins`, and each permission rule that names
  `plugins/cache/<old name>/`. The old name is `aplyca` in a project pinned before this decision,
  or the previous release's. An upgrade to an unreleased commit keeps the pin, and so the name.
  The report says the name moved, beside the pin.
- **The commands for each machine install under the new name.** A new name is a new plugin id, so
  there's nothing to update:

  ```bash
  claude plugin marketplace add aplyca/AgenticDevelopmentFramework#v<X.Y.Z> --scope project
  claude plugin install <plugin>@aplyca-v<X-Y-Z> --scope project    # each plugin the settings turn on
  claude plugin uninstall <plugin>@<old name> --scope project       # each one under the old name
  git restore .claude/settings.json
  claude plugin list
  ```

  The uninstall drops this checkout's install record of the old release, and only that one: a
  worktree that still pins it keeps its own.
- **Joining and installing name the marketplace too.** A shell install derives it from the tag:
  `claude plugin install "adf@aplyca-${tag//./-}" --scope project`. Never a bare `adf`.
- **The session-context hook finds the project's marketplace by its name** (`aplyca` or
  `aplyca-v…`), and reports a copy of the plugins from another marketplace: a user- or local-scope
  install of another release, which runs every hook beside the project's copy. It lists another
  checkout of the repository only when that checkout pins another release under the same name,
  the only case in which it still moves this one's copy.
- **`"autoUpdate": true` stays.** A tag doesn't move, so it changes nothing for a release pin, and it
  still keeps a branch pin current between releases. A branch's manifest takes the next release's
  name when that release is cut, so a project that pins a branch by hand renames its key to match,
  as an upgrade does.
- **A project pinned before this decision keeps `aplyca`** until its next upgrade, and shares that
  registration with the other projects still on it. Decision 0116's report covers them.

## Consequences

- **Positive:**
  - A project runs the release it pins, whatever another project or worktree on the machine pins.
    A feature branch cut before an upgrade runs the release its files were written for, and moves
    nobody else's.
  - An upgrade adds a name the machine hasn't registered, or has at the same tag. The re-pointing
    0090 needed, and the old ref it left behind (#174), are gone for every project past this
    decision.
- **Negative / cost:**
  - **Every upgrade renames a few more lines** in `.claude/settings.json`: the marketplace's key,
    one `enabledPlugins` key and one read rule per plugin. The script does it, and the pull request
    shows it.
  - **A machine keeps a clone and a cache per release it used,** about 8 MB each. Once no checkout on
    the machine pins one, `claude plugin marketplace remove aplyca-v<X-Y-Z>` drops it, run from a
    folder whose settings don't name it.
  - **A user-scope install of another release now runs beside the project's copy:** both copies'
    hooks run. The framework already advises against user scope (the plugin's README § Install),
    and the session-context hook now names the extra copy.
  - **Docs can't name the marketplace literally;** they write `aplyca-v<X-Y-Z>`, and a shell line
    derives it from the tag.
  - **Until the first release with this decision is tagged,** the default branch's manifest names a
    marketplace no tag carries, and the newest tag still says `aplyca`, so the install's derived
    name doesn't resolve. Release soon after merging.
  - **Untested: an interactive session.** Headless runs register no marketplace and install nothing
    from a project's settings. What a trusted interactive session does with a name it hasn't seen —
    the prompt Claude Code's docs describe, or a silent install — needs a signed-in session.

## Alternatives considered

- **One name per minor line** (`aplyca-v2-14`, the issue's suggestion): fewer renames, but a patch
  upgrade re-points the line's registration, and every project on the line follows — #212 for the
  patch releases, a third of them.
- **Keep one name, and only report** (decision 0116): a machine still runs another release's skills
  whenever that release has no check, and the branches cut before an upgrade keep moving it.
- **A name per project:** impossible. The name comes from the manifest at the tag, which every
  project shares.
- **Edit `known_marketplaces.json`, or one clone per project:** an undocumented file Claude Code
  owns (0090).
