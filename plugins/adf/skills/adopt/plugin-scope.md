# The plugin outside the documented install

`/adf:adopt` reads this when the plugin's settings are missing from `.claude/settings.json` or name
`aplyca` (Step 5), or this machine's copy of the marketplace isn't at the pin (Step 6).

**The settings are missing** — a user- or local-scope install: offer to add them (the marketplace
key must be the pinned release's, `aplyca-v<X-Y-Z>`, the name `enabledPlugins` refers to), and for a
user-scope install, give the commands that remove it (the plugin's README § Install). A user-scope
copy of another release runs beside the project's, every hook twice (decision 0117).

**The settings name `aplyca`** — the install added a release from before decision 0117, whose
marketplace had that one name: the release Step 1 pins has its own, so add the marketplace again
at its tag, which registers that name, and write it in the settings' three places.

**Why the pin isn't enough on this machine:** Claude Code keeps its copy of the marketplace at the
ref it was first added with (decision 0091). A pin that later moves reaches each machine through the
commands `/adf:upgrade` gives (decision 0090).

**The marketplace isn't at the pin** — its `ref` differs from the settings' `"ref"`, or is missing
(added without a release, it follows the default branch). It's a GAP, fixed after the merge, from
the project's folder: `claude plugin marketplace add <source>#v<X.Y.Z> --scope project`, then
`claude plugin uninstall` and `claude plugin install` (`--scope project`) for each plugin the
settings turn on, by its full name (`adf@aplyca-v<X-Y-Z>`: a bare `adf` takes whichever marketplace
lists it), then `git restore .claude/settings.json`. `claude plugin update` isn't enough: at
the release's version it keeps the files it installed from the default branch (decision 0091).
