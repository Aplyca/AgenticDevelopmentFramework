#!/usr/bin/env bash
#
# Functional tests for the scripted upgrade (decision 0046): scripts/upgrade.py, its migrations, the
# rule for dropping covered allow rules, and the adf-upgrade command. Builds throwaway projects adopted
# at an older release from this repository's own history, and upgrades them to this tree (as an
# unreleased commit). No AI invocation, no network. Needs bash, git, python3, and the release tags
# (a full clone: CI checks out with fetch-depth 0). Exit 0 on all-pass.
#
set -uo pipefail

SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
REPO_ROOT="${REPO_ROOT:-$( cd "$SCRIPT_DIR/../.." && pwd )}"
UPGRADE="$REPO_ROOT/scripts/upgrade.py"
FROM="${UPGRADE_FROM:-v2.3.0}"

PASS=0
FAIL=0
WORK="$(cd "$(mktemp -d)" && pwd -P)"
trap 'rm -rf "$WORK"' EXIT

check() { # check <description> <shell condition>
    if eval "$2"; then PASS=$((PASS+1)); echo "✓ $1"; else FAIL=$((FAIL+1)); echo "✘ $1"; fi
}

echo ""
echo "Upgrade tests — scripts/upgrade.py"
echo "=================================="

if ! git -C "$REPO_ROOT" rev-parse --verify -q "$FROM^{commit}" >/dev/null; then
    echo "(skipped: no $FROM tag here — a shallow clone; fetch the tags to run these)"
    exit 0
fi

# ─── covered allow rules (§ 4) ──────────────────────────────────────────────
out=$(python3 - "$REPO_ROOT/scripts" <<'PY'
import importlib.util, json, sys
spec = importlib.util.spec_from_file_location("upgrade", sys.argv[1] + "/upgrade.py")
u = importlib.util.module_from_spec(spec); spec.loader.exec_module(u)
s = {"permissions": {
    "allow": ["Bash(make *)", "Bash(make test)", "Bash(make test *)", "Bash(make)", "Bash(makefile-lint)",
              "Bash(git *)", "Bash(git status)", "Bash(git status)", "Bash(npm:*)", "Bash(npm run build)",
              "Read(src/**)", "Read(src/a.ts)", "Bash(a * b *)", "Bash(a * b c)"],
    "ask": ["Bash(make reset*)", "Bash(make *)"],
    "deny": ["Bash(git push --force *)"]}}
dropped = u.prune_allow(s)
print(json.dumps({"allow": s["permissions"]["allow"], "ask": s["permissions"]["ask"],
                  "deny": s["permissions"]["deny"], "dropped": dropped}))
PY
)
has() { python3 -c "import json,sys; d=json.loads(sys.argv[1]); sys.exit(0 if $2 else 1)" "$out"; }
check "prune: Bash(make *) covers Bash(make test) and Bash(make test *)" \
    "has x '\"Bash(make test)\" not in d[\"allow\"] and \"Bash(make test *)\" not in d[\"allow\"]'"
check "prune: Bash(make) and Bash(makefile-lint) stay (no space after the prefix)" \
    "has x '\"Bash(make)\" in d[\"allow\"] and \"Bash(makefile-lint)\" in d[\"allow\"]'"
check "prune: the :* spelling covers too (Bash(npm run build))" "has x '\"Bash(npm run build)\" not in d[\"allow\"]'"
check "prune: an exact duplicate goes, once" "has x 'd[\"allow\"].count(\"Bash(git *)\") == 1 and \"Bash(git status)\" not in d[\"allow\"]'"
check "prune: Read rules and wildcard prefixes are never touched" \
    "has x '\"Read(src/a.ts)\" in d[\"allow\"] and \"Bash(a * b c)\" in d[\"allow\"]'"
check "prune: ask and deny are never touched" \
    "has x 'd[\"ask\"] == [\"Bash(make reset*)\", \"Bash(make *)\"] and d[\"deny\"] == [\"Bash(git push --force *)\"]'"

# ─── the commands for each machine (decisions 0090, 0117) ────────────────────
out=$(python3 - "$REPO_ROOT/scripts" <<'PY'
import importlib.util, json, sys
spec = importlib.util.spec_from_file_location("upgrade", sys.argv[1] + "/upgrade.py")
u = importlib.util.module_from_spec(spec); spec.loader.exec_module(u)
github = {"source": "github", "repo": "aplyca/AgenticDevelopmentFramework", "ref": "v9.1.0"}
fork = {"source": "git", "url": "https://git.example.com/tools/adf.git", "ref": "v9.1.0"}
new = {"adf@aplyca-v9-1-0", "adf-dev@aplyca-v9-1-0"}
print(json.dumps({
    "moved": u.machine_commands({"adf@aplyca-v9-0-0"}, new, github, "v9.1.0", "aplyca-v9-1-0"),
    "first": u.machine_commands({"adf@aplyca"}, {"adf@aplyca-v9-1-0"}, github, "v9.1.0", "aplyca-v9-1-0"),
    "legacy": u.machine_commands({"adf@aplyca"}, {"adf@aplyca", "adf-dev@aplyca"}, github, "v9.1.0", "aplyca"),
    "fork": u.machine_commands({"adf@aplyca"}, {"adf@aplyca-v9-1-0"}, fork, "v9.1.0", "aplyca-v9-1-0"),
    "stays": u.machine_commands({"adf@aplyca-v9-0-0"}, {"adf@aplyca-v9-0-0"}, github, None, "aplyca-v9-0-0"),
    "directory": u.machine_commands({"adf@aplyca"}, {"adf@aplyca"}, {"source": "directory", "path": "/x"}, "v9.1.0"),
    "off": u.machine_commands(set(), set(), github, "v9.1.0", "aplyca-v9-1-0")}))
PY
)
check "machines: a moved pin adds the marketplace at the new tag, at project scope, before any install" \
    "has x 'd[\"moved\"][0].startswith(\"claude plugin marketplace add aplyca/AgenticDevelopmentFramework#v9.1.0 --scope project\") and \"aplyca-v9-1-0\" in d[\"moved\"][0]'"
check "machines: never refreshes at the old ref when the pin moved" "has x 'not any(\"marketplace update\" in c for c in d[\"moved\"])'"
check "machines: a new release's name installs every plugin under it, and updates none (0117)" \
    "has x '\"claude plugin install adf@aplyca-v9-1-0 --scope project\" in d[\"moved\"] and \"claude plugin install adf-dev@aplyca-v9-1-0 --scope project\" in d[\"moved\"] and not any(\" update \" in c for c in d[\"moved\"])'"
check "machines: the old name's plugins are uninstalled for this checkout, after the installs (0117)" \
    "has x 'any(c.startswith(\"claude plugin uninstall adf@aplyca-v9-0-0 --scope project\") for c in d[\"moved\"]) and max(i for i, c in enumerate(d[\"moved\"]) if \" install \" in c) < min(i for i, c in enumerate(d[\"moved\"]) if \" uninstall \" in c)'"
check "machines: a project leaving the shared name uninstalls adf@aplyca (0117)" \
    "has x 'any(c.startswith(\"claude plugin uninstall adf@aplyca --scope project\") for c in d[\"first\"])'"
check "machines: under one name, installs a plugin the upgrade turned on and updates one already on (0090)" \
    "has x '\"claude plugin install adf-dev@aplyca --scope project\" in d[\"legacy\"] and \"claude plugin update adf@aplyca\" in d[\"legacy\"]'"
check "machines: restores the committed settings the commands rewrite, then shows the versions" \
    "has x 'd[\"moved\"][-2].startswith(\"git restore .claude/settings.json\") and d[\"moved\"][-1].startswith(\"claude plugin list\") and \"Version: 9.1.0\" in d[\"moved\"][-1]'"
check "machines: a fork's git source is re-added by its URL" \
    "has x 'd[\"fork\"][0].startswith(\"claude plugin marketplace add https://git.example.com/tools/adf.git#v9.1.0 --scope project\")'"
check "machines: a pin that stays, or a local directory, only refreshes, by the marketplace's name" \
    "has x 'd[\"stays\"][0] == \"claude plugin marketplace update aplyca-v9-0-0\" and d[\"directory\"][0] == \"claude plugin marketplace update aplyca\"'"
check "machines: nothing when no plugin from aplyca is on" "has x 'd[\"off\"] == []'"

# ─── the marketplace's name moves with the pin (decision 0117) ─────────────
out=$(python3 - "$REPO_ROOT/scripts" <<'PY'
import importlib.util, json, sys, types
spec = importlib.util.spec_from_file_location("upgrade", sys.argv[1] + "/upgrade.py")
u = importlib.util.module_from_spec(spec); spec.loader.exec_module(u)

def settings(name, tag, extra_plugins=()):
    return {
        "extraKnownMarketplaces": {
            "other": {"source": {"source": "github", "repo": "example/tools"}},
            name: {"source": {"source": "github", "repo": "aplyca/AgenticDevelopmentFramework", "ref": tag},
                   "autoUpdate": True}},
        "enabledPlugins": {"adf@" + name: True, "adf-connect@" + name: False, "tool@other": True,
                           **{p + "@" + name: True for p in extra_plugins}},
        "permissions": {"allow": ["Bash(git *)", f"Read(~/.claude/plugins/cache/{name}/adf/**)",
                                  "Read(~/.claude/plugins/cache/other/tool/**)"],
                        "deny": [f"Read(~/.claude/plugins/cache/{name}/adf/secrets/**)"]}}

def step(start, released=True, added=()):
    class WS:
        def __init__(self, s): self.s = s
        def settings(self): return self.s
        def save_settings(self, s): self.s = s
        def exists(self, rel): return True
    up = u.Upgrade.__new__(u.Upgrade)
    up.ws, up.released, up.install, up.added_modules = WS(start), released, "packaged", list(added)
    up.new = types.SimpleNamespace(tag="v9.1.0", module_json=lambda m: {"plugin": "adf-dev"})
    up.report = {"applied": {"pin": None, "marketplace": None, "allow_rules_dropped": []},
                 "needs_you": {"migrations": [], "permission_changes": []}}
    up.settings_steps()
    return up.ws.s, up.report, sorted(up.enabled_after)

first, r1, on1 = step(settings("aplyca", "v9.0.0"), added=["docker"])
again, r2, _ = step(settings("aplyca-v9-0-0", "v9.0.0"))
same, r3, _ = step(settings("aplyca-v9-1-0", "v9.1.0"))
head, r4, _ = step(settings("aplyca-v9-0-0", "v9.0.0"), released=False)
print(json.dumps({"first": first, "r1": r1, "on1": on1, "again": again, "r2": r2, "r3": r3, "head": head, "r4": r4,
                  "names": [u.marketplace_name("v2.14.0"), u.is_ours("adf@aplyca"), u.is_ours("adf@aplyca-v2-14-0"),
                            u.is_ours("adf@aplyca-dev"), u.is_ours("adf@other"), u.marketplace_key({"extraKnownMarketplaces": {"x": {}, "aplyca-v2-14-0": {}}})]}))
PY
)
check "marketplace: a release's name is its tag with the dots as hyphens; aplyca and aplyca-v… are ours, nothing else" \
    "has x 'd[\"names\"] == [\"aplyca-v2-14-0\", True, True, False, False, \"aplyca-v2-14-0\"]'"
check "marketplace: an upgrade to a release renames aplyca's entry and pins the tag, keeping autoUpdate and the order" \
    "has x 'list(d[\"first\"][\"extraKnownMarketplaces\"]) == [\"other\", \"aplyca-v9-1-0\"] and d[\"first\"][\"extraKnownMarketplaces\"][\"aplyca-v9-1-0\"] == {\"source\": {\"source\": \"github\", \"repo\": \"aplyca/AgenticDevelopmentFramework\", \"ref\": \"v9.1.0\"}, \"autoUpdate\": True}'"
check "marketplace: each plugin under the old name follows, on or off; another marketplace's stays" \
    "has x 'd[\"first\"][\"enabledPlugins\"] == {\"adf@aplyca-v9-1-0\": True, \"adf-connect@aplyca-v9-1-0\": False, \"tool@other\": True, \"adf-dev@aplyca-v9-1-0\": True}'"
check "marketplace: the read rules under the old cache folder follow, in allow and deny; others stay" \
    "has x 'd[\"first\"][\"permissions\"][\"allow\"][:3] == [\"Bash(git *)\", \"Read(~/.claude/plugins/cache/aplyca-v9-1-0/adf/**)\", \"Read(~/.claude/plugins/cache/other/tool/**)\"] and d[\"first\"][\"permissions\"][\"deny\"] == [\"Read(~/.claude/plugins/cache/aplyca-v9-1-0/adf/secrets/**)\"]'"
check "marketplace: a module's plugin is turned on under the new name, with its read rule, as the one permission change" \
    "has x '\"Read(~/.claude/plugins/cache/aplyca-v9-1-0/adf-dev/**)\" in d[\"first\"][\"permissions\"][\"allow\"] and [c[\"rule\"] for c in d[\"r1\"][\"needs_you\"][\"permission_changes\"]] == [\"Read(~/.claude/plugins/cache/aplyca-v9-1-0/adf-dev/**)\"]'"
check "marketplace: the report says the name moved, and the plugins on after it carry the new name" \
    "has x 'd[\"r1\"][\"applied\"][\"marketplace\"] == {\"from\": \"aplyca\", \"to\": \"aplyca-v9-1-0\"} and d[\"on1\"] == [\"adf-dev@aplyca-v9-1-0\", \"adf@aplyca-v9-1-0\"]'"
check "marketplace: the previous release's name moves the same way" \
    "has x 'd[\"r2\"][\"applied\"][\"marketplace\"] == {\"from\": \"aplyca-v9-0-0\", \"to\": \"aplyca-v9-1-0\"} and \"adf@aplyca-v9-1-0\" in d[\"again\"][\"enabledPlugins\"]'"
check "marketplace: a name already the release's, or an unreleased upgrade, renames nothing" \
    "has x 'd[\"r3\"][\"applied\"][\"marketplace\"] is None and d[\"r4\"][\"applied\"][\"marketplace\"] is None and \"aplyca-v9-0-0\" in d[\"head\"][\"extraKnownMarketplaces\"] and d[\"head\"][\"extraKnownMarketplaces\"][\"aplyca-v9-0-0\"][\"source\"][\"ref\"] == \"v9.0.0\"'"

# ─── the connections catalog ────────────────────────────────────────────────
out=$(python3 - "$REPO_ROOT" <<'PY'
import importlib.util, json, sys
spec = importlib.util.spec_from_file_location("upgrade", sys.argv[1] + "/scripts/upgrade.py")
u = importlib.util.module_from_spec(spec); spec.loader.exec_module(u)
c = u.connect_catalog(open(sys.argv[1] + "/plugins/adf-connect/skills/connect/SKILL.md").read())
servers = {"analytics": {"command": "pipx", "args": ["run", "analytics-mcp==1.0.0"]}, "errors": {"url": "https://mcp.sentry.dev/mcp/a/b"}}
print(json.dumps({"services": list(c), "on": [s for s, m in c.items() if u.is_connected(m, servers)]}))
PY
)
check "connections: reads the catalog's table, and only it" \
    "has x '\"Supabase\" in d[\"services\"] and \"Jira, Confluence\" in d[\"services\"] and not any(\"Agent says\" in s for s in d[\"services\"])'"
check "connections: a local server is found by its package, a remote one by its host" \
    "has x 'sorted(d[\"on\"]) == [\"Google Analytics\", \"Sentry\"]'"

# ─── a project adopted at $FROM ─────────────────────────────────────────────
FW="$WORK/fw-$FROM"
mkdir -p "$FW" && git -C "$REPO_ROOT" archive "$FROM" skeleton modules | tar -x -C "$FW"
FROM_SHA=$(git -C "$REPO_ROOT" rev-parse --short "$FROM^{commit}")

new_project() { # new_project <dir> <packaged|committed> <modules, comma-separated>
    local P="$1" install="$2" modules="$3"
    mkdir -p "$P" && cp -R "$FW/skeleton/." "$P/"
    local m
    for m in ${modules//,/ }; do
        [ -d "$FW/modules/$m/files" ] && cp -R "$FW/modules/$m/files/." "$P/"
    done
    python3 - "$P" "$install" "$modules" "$FROM" "$FROM_SHA" <<'PY'
import json, os, sys
p, install, modules, tag, sha = sys.argv[1:]
path = os.path.join(p, ".claude", "settings.json")
s = json.load(open(path))
s["permissions"]["allow"] += ["Bash(git status)", "Bash(make *)", "Bash(make test)"]
s["extraKnownMarketplaces"] = {"aplyca": {"source": {"source": "github", "repo": "aplyca/AgenticDevelopmentFramework", "ref": tag}}}
s["enabledPlugins"] = {"adf@aplyca": True}
if install == "packaged":
    s.pop("hooks", None)
json.dump(s, open(path, "w"), indent=2); open(path, "a").write("\n")
agents = os.path.join(p, "AGENTS.md")
text = open(agents).read().split("\n", 1)[1]
stamp = f"<!-- Skeleton source: {tag} · {sha} (2026-10-15) · modules: {modules.replace(',', ', ') or 'none'}"
stamp += " · install: packaged" if install == "packaged" else ""
open(agents, "w").write(stamp + " — update on every framework upgrade. See docs/UPGRADING.md in AgenticDevelopmentFramework. -->\n" + text)
# The team's customizations: one line in AGENTS.md, one in a customizable rule.
with open(agents, "a") as f:
    f.write("\n## Team notes\n\nThe newsletter service owns the subscriber list.\n")
rule = os.path.join(p, ".claude", "rules", "deployment.md")
with open(rule, "a") as f:
    f.write("\n<!-- team: deploys go through the newsletter pipeline -->\n")
PY
    if [ "$install" = "packaged" ]; then
        rm -f "$P"/ops/agent/*.sh
    else
        python3 - "$FW" "$REPO_ROOT" "$FROM" "$P" "$modules" <<'PY'
import os, subprocess, sys, tempfile
fw, repo, tag, p, modules = sys.argv[1:]
tree = tempfile.mkdtemp()
subprocess.run(f"git -C {repo} archive {tag} | tar -x -C {tree}", shell=True, check=True)
args = [sys.executable, f"{tree}/scripts/build-committed.py", p] + (["--modules", modules] if modules else [])
subprocess.run(args, check=True, capture_output=True)
PY
    fi
    for m in ${modules//,/ }; do
        [ -f "$FW/modules/$m/install.sh" ] && sh "$FW/modules/$m/install.sh" "$P" >/dev/null
    done
    git init -q -b main "$P"
    git -C "$P" config user.email test@example.com
    git -C "$P" config user.name test
    git -C "$P" add -A && git -C "$P" commit -qm "adopt $FROM"
    # The upgrade runs in its own worktree, as in a hub: the main checkout takes no edits.
    git -C "$P" worktree add -q -b chore/skeleton-upgrade "$P-up"
}
upgrade() { # upgrade <project> [options] — the report on stdout, the exit code kept
    python3 "$UPGRADE" "$1" --history "$REPO_ROOT" --unreleased "${@:2}"
}
gitdir() { git -C "$1" rev-parse --absolute-git-dir; }
report() { python3 -c "import json,sys; r=json.load(open(sys.argv[1]+'/adf-upgrade/report.json')); sys.exit(0 if $2 else 1)" "$(gitdir "$1")"; }

# ─── packaged, with parallel-agents and docker ──────────────────────────────
new_project "$WORK/packaged" packaged "parallel-agents,docker"
P="$WORK/packaged-up"
# The team recorded its shared services in the guide's copy.
python3 - "$P/docs/PARALLEL-AGENTS.md" <<'PY'
import sys
p = sys.argv[1]; t = open(p).read()
marker = "<!-- CUSTOMIZE: what worktrees share, what a task may copy, and what that costs -->"
t = t.replace("[team or person]", "platform team", 1).replace(marker, marker + "\n\nWorktrees share the newsletter sandbox; a task may copy its database.", 1)
open(p, "w").write(t)
PY
# Vercel and Contentful (under its own name, on the EU host), connected before their read-only profiles.
printf '{"mcpServers":{"vercel":{"type":"http","url":"https://mcp.vercel.com"},"cms":{"type":"http","url":"https://mcp.eu.contentful.com/mcp"}}}\n' > "$P/.mcp.json"
git -C "$P" add .mcp.json
git -C "$P" commit -qam "record shared services"
HEAD_BEFORE=$(git -C "$P" rev-parse HEAD)

upgrade "$P" --dry-run > "$WORK/dry.md"; rc=$?
check "dry run: exits 0" "[ $rc -eq 0 ]"
check "dry run: changes nothing in the project" "[ -z \"\$(git -C '$P' status --porcelain)\" ]"
check "dry run: the report says it's a dry run" "grep -q 'dry run: nothing changed' '$WORK/dry.md'"
check "dry run: a clean branch has nothing before the real run" "! grep -q 'Before the real run' '$WORK/dry.md'"
touch "$P/scratch.txt"
upgrade "$P" --dry-run > "$WORK/dry-dirty.md"; rc=$?
check "dry run: lists what the real run would refuse" \
    "[ $rc -eq 0 ] && grep -q 'Before the real run' '$WORK/dry-dirty.md' && grep -q 'uncommitted changes' '$WORK/dry-dirty.md'"
rm -f "$P/scratch.txt"

upgrade "$P" > "$WORK/run.md" 2>"$WORK/run.err"; rc=$?
check "run: exits 0" "[ $rc -eq 0 ] || { cat '$WORK/run.err'; false; }"
check "run: AGENTS.md keeps the team's notes" "grep -q 'The newsletter service owns the subscriber list' '$P/AGENTS.md'"
check "run: restamped, packaged, with the modules" \
    "head -1 '$P/AGENTS.md' | grep -Eq \"Skeleton source: (v[0-9.]+ · )?$(git -C "$REPO_ROOT" rev-parse --short=7 HEAD) .* modules: parallel-agents, docker · install: packaged — update on every\""
check "run: the customized rule keeps its line" "grep -q 'newsletter pipeline' '$P/.claude/rules/deployment.md'"
check "run: a docker project gets the module's rule, out of claude-code.md (0119)" \
    "grep -q 'configured mode' '$P/.claude/rules/docker.md' && ! grep -q 'DEV_MODE' '$P/.claude/rules/claude-code.md'"
check "run: settings.json parses and has no hooks block" \
    "python3 -c 'import json,sys; s=json.load(open(sys.argv[1])); sys.exit(\"hooks\" in s)' '$P/.claude/settings.json'"
check "run: the skeleton's old model default is gone, so the developer's holds (0123)" \
    "git -C '$P' show HEAD:.claude/settings.json | grep -q '\"model\": \"sonnet\"' && ! grep -q '\"model\"' '$P/.claude/settings.json'"
check "run: Bash(make test) dropped, covered by Bash(make *)" "report '$P' '{\"rule\": \"Bash(make test)\", \"covered_by\": \"Bash(make *)\"} in r[\"applied\"][\"allow_rules_dropped\"]'"
check "run: Bash(git status) dropped, covered by Bash(git *)" "! grep -q '\"Bash(git status)\"' '$P/.claude/settings.json'"
check "run: autoUpdate added (v2.4.0's migration)" \
    "python3 -c 'import json,sys; sys.exit(not json.load(open(sys.argv[1]))[\"extraKnownMarketplaces\"][\"aplyca\"].get(\"autoUpdate\"))' '$P/.claude/settings.json'"
check "run: the guide's copy is split — SHARED-SERVICES.md keeps the team's text and owner" \
    "grep -q 'newsletter sandbox' '$P/docs/SHARED-SERVICES.md' && grep -q 'owner: platform team' '$P/docs/SHARED-SERVICES.md'"
check "run: the packaged copy of the guide is gone" "[ ! -f '$P/docs/PARALLEL-AGENTS.md' ]"
check "run: no worktree scripts committed in a packaged project" "[ -z \"\$(ls '$P'/ops/agent/*.sh 2>/dev/null)\" ] && [ -f '$P/ops/agent/worktree.conf' ]"
check "run: every hook's smoke test passes, with both variables exported" \
    "report '$P' 'all(c[\"ok\"] for c in r[\"checks\"]) and any(c[\"check\"].startswith(\"hook \") for c in r[\"checks\"])'"
check "run: clean merges carry a hunk count" \
    "report '$P' 'r[\"applied\"][\"clean_merges\"] and all(c[\"hunks\"] > 0 for c in r[\"applied\"][\"clean_merges\"])'"
check "run: the report has every section, Follow-ups last" \
    "grep -n '^## ' \"\$(gitdir '$P')/adf-upgrade/report.md\"  | cut -d' ' -f2- | tr '\n' '|' | grep -q '^Releases|Needs you|Applied|Checks|On each machine|Follow-ups|$'"
check "run: the machines' commands update adf" "grep -q 'claude plugin update adf@aplyca' '$WORK/run.md'"
check "run: the machines' commands are one bash block, ending with the version check" \
    "sed -n '/^## On each machine/,/^## Follow-ups/p' '$WORK/run.md' | grep -A12 -x '\`\`\`bash' | grep -q '^claude plugin list'"
check "run: a renamed marketplace shows in the report, beside the pin (0117)" \
    "python3 - '$REPO_ROOT/scripts' \"\$(gitdir '$P')/adf-upgrade/report.json\" <<'PY' | grep -qF -- '- marketplace: \`aplyca\` → \`aplyca-v9-1-0\`'
import importlib.util, json, sys
spec = importlib.util.spec_from_file_location('upgrade', sys.argv[1] + '/upgrade.py')
u = importlib.util.module_from_spec(spec); spec.loader.exec_module(u)
r = json.load(open(sys.argv[2]))
r['applied']['marketplace'] = {'from': 'aplyca', 'to': 'aplyca-v9-1-0'}
print(u.render(r))
PY"
check "run: the docker spec change gives a dev-env follow-up, or none when it didn't change" \
    "report '$P' 'all(set(f) == {\"command\", \"why\", \"source\", \"plugin\", \"when\"} for f in r[\"follow_ups\"])'"
check "run: Vercel and Contentful servers get /adf-connect:connect follow-ups, found by name and by host (0057)" \
    "report '$P' '{(f[\"command\"], f[\"plugin\"]) for f in r[\"follow_ups\"]} >= {(\"/adf-connect:connect vercel\", \"adf-connect\"), (\"/adf-connect:connect contentful\", \"adf-connect\")}'"
check "run: offers the services the catalog gained since $FROM, marked new" \
    "report '$P' '{\"Sentry\", \"Google Analytics\", \"Slack\"} <= {c[\"service\"] for c in r[\"needs_you\"][\"connections\"] if c[\"new\"]}' && grep -q '^- New in this upgrade: .*Sentry' '$WORK/run.md'"
check "run: an older service isn't new; a connected one, or one without a server of its own, isn't offered" \
    "report '$P' '(lambda c: c.get(\"Supabase\") is False and not {\"Vercel\", \"Contentful\", \"GitHub\", \"GitLab\", \"ClickUp\"} & set(c))({c[\"service\"]: c[\"new\"] for c in r[\"needs_you\"][\"connections\"]})'"
check "run: .mcp.json is left as it was" "[ -z \"\$(git -C '$P' diff HEAD -- .mcp.json)\" ]"
check "run: commits nothing (the skill commits after approval)" "[ \"\$(git -C '$P' rev-parse HEAD)\" = '$HEAD_BEFORE' ]"

git -C "$P" add -A && git -C "$P" commit -qm upgrade
upgrade "$P" > /dev/null 2>"$WORK/again.err"; rc=$?
check "again: refuses — the project is already at this commit (exit 2)" "[ $rc -eq 2 ] && grep -q 'already at' '$WORK/again.err'"

# ─── migrations run twice change nothing ────────────────────────────────────
python3 - "$REPO_ROOT" "$P" > "$WORK/twice.out" 2>&1 <<'PY'
import importlib.util, os, sys
root, p = sys.argv[1:]
spec = importlib.util.spec_from_file_location("upgrade", root + "/scripts/upgrade.py")
u = importlib.util.module_from_spec(spec); spec.loader.exec_module(u)

class Fake:  # just enough of an Upgrade for a migration's context
    pass
f = Fake()
f.ws = u.Workspace(p, False); f.repo = p; f.install = "packaged"; f.modules = ["parallel-agents", "docker"]
f.dry = False; f.touched = set(); f.history = root; f.add_follow_up = lambda *a: None
f.old = u.Release(root, "v2.3.0", "v2.3.0"); f.new = u.Release(root, "HEAD", "v2.7.0")
ctx = u.MigrationContext(f)
for folder, name, path in u.discover_migrations(root, "v2.0.0", "v2.7.0", True):
    status, text = u.load_migration(path).run(ctx)
    print(f"{folder}/{name}: {status}")
PY
check "migrations: a second run returns done for each" "! grep -qv ': done$' '$WORK/twice.out' && [ -s '$WORK/twice.out' ]"
check "migrations: the tree is unchanged after them" "[ -z \"\$(git -C '$P' status --porcelain)\" ]"

# ─── make run's ask rule leaves: no rule or hook decides it (0077, 0089) ─────
R="$WORK/make-run"; mkdir -p "$R/.claude/hooks"
python3 - "$REPO_ROOT" "$R" > "$WORK/make-run.out" 2>&1 <<'PY'
import importlib.util, json, os, sys
root, r = sys.argv[1:]
spec = importlib.util.spec_from_file_location("upgrade", root + "/scripts/upgrade.py")
u = importlib.util.module_from_spec(spec); spec.loader.exec_module(u)
migration = u.load_migration(root + "/scripts/migrations/v2.9.0/01-make-run-by-mode.py")
settings_path = os.path.join(r, ".claude", "settings.json")

def migrate(install, modules, ask):
    json.dump({"permissions": {"ask": ask}}, open(settings_path, "w"))
    class Fake:  # just enough of an Upgrade for a migration's context
        pass
    f = Fake()
    f.ws = u.Workspace(r, False); f.repo = r; f.install = install; f.modules = modules
    f.dry = False; f.touched = set(); f.history = root; f.add_follow_up = lambda *a: None
    f.old = u.Release(root, "v2.8.0", "v2.8.0"); f.new = u.Release(root, "HEAD", "v2.8.0")
    status, _ = migration.run(u.MigrationContext(f))
    again, _ = migration.run(u.MigrationContext(f))
    return status, again, json.load(open(settings_path))["permissions"]["ask"]

rules = ["Bash(make *reset*)", "Bash(make run *)"]
print("packaged:", migrate("packaged", ["docker"], rules))
print("committed:", migrate("committed", ["docker"], rules))
print("no module:", migrate("packaged", ["github"], rules))
PY
check "make run: a packaged project loses the ask rule, keeps make reset's, and a second run changes nothing" \
    "grep -qx \"packaged: ('applied', 'done', \\['Bash(make \\*reset\\*)'\\])\" '$WORK/make-run.out' || { cat '$WORK/make-run.out'; false; }"
check "make run: a committed project loses it too, with no hook to wire (0089)" \
    "grep -qx \"committed: ('applied', 'done', \\['Bash(make \\*reset\\*)'\\])\" '$WORK/make-run.out'"
check "make run: a project without the docker module is left alone" \
    "grep -qx \"no module: ('done', 'done', \\['Bash(make \\*reset\\*)', 'Bash(make run \\*)'\\])\" '$WORK/make-run.out'"

# ─── the docker module's ask rules leave, a project's own stay (0078) ───────
python3 - "$REPO_ROOT" "$R" > "$WORK/docker-asks.out" 2>&1 <<'PY'
import importlib.util, json, os, sys
root, r = sys.argv[1:]
spec = importlib.util.spec_from_file_location("upgrade", root + "/scripts/upgrade.py")
u = importlib.util.module_from_spec(spec); spec.loader.exec_module(u)
migration = u.load_migration(root + "/scripts/migrations/v2.9.0/02-docker-asks.py")
settings_path = os.path.join(r, ".claude", "settings.json")
old = json.loads(u.run(["git", "-C", root, "show", "v2.8.0:modules/docker/settings-fragment.json"]).stdout)["permissions"]["ask"]

def migrate(modules, ask):
    json.dump({"permissions": {"ask": ask}}, open(settings_path, "w"))
    class Fake:  # just enough of an Upgrade for a migration's context
        pass
    f = Fake()
    f.ws = u.Workspace(r, False); f.repo = r; f.install = "packaged"; f.modules = modules
    f.dry = False; f.touched = set(); f.history = root; f.add_follow_up = lambda *a: None
    f.old = u.Release(root, "v2.8.0", "v2.8.0"); f.new = u.Release(root, "HEAD", "v2.8.0")
    status, _ = migration.run(u.MigrationContext(f))
    again, _ = migration.run(u.MigrationContext(f))
    return status, again, json.load(open(settings_path))["permissions"]["ask"]

own = ["Bash(gh pr merge *)", "Bash(make db-drop*)"]
print("v2.8.0's rules:", migrate(["docker"], own[:1] + old + own[1:]))
print("no module:", migrate(["github"], old)[:2], len(migrate(["github"], old)[2]) == len(old))
PY
check "docker asks: every rule v2.8.0's module added leaves but make run's, a project's own stay, and a second run changes nothing" \
    "grep -qx \"v2.8.0's rules: ('applied', 'done', \['Bash(gh pr merge \*)', 'Bash(make run \*)', 'Bash(make db-drop\*)'\])\" '$WORK/docker-asks.out' || { cat '$WORK/docker-asks.out'; false; }"
check "docker asks: a project without the docker module is left alone" \
    "grep -qx \"no module: ('done', 'done') True\" '$WORK/docker-asks.out'"

# ─── a Contentful server is profiled once it's named after its project (0068) ─
X="$WORK/contentful"; mkdir -p "$X/.claude"
python3 - "$REPO_ROOT" "$X" > "$WORK/contentful.out" 2>&1 <<'PY'
import importlib.util, json, os, sys
root, x = sys.argv[1:]
spec = importlib.util.spec_from_file_location("upgrade", root + "/scripts/upgrade.py")
u = importlib.util.module_from_spec(spec); spec.loader.exec_module(u)
migration = u.load_migration(root + "/scripts/migrations/v2.7.0/01-connect-profiles.py")

def follow_ups(servers, allow):
    json.dump({"mcpServers": servers}, open(os.path.join(x, ".mcp.json"), "w"))
    json.dump({"permissions": {"allow": allow}}, open(os.path.join(x, ".claude", "settings.json"), "w"))
    class Fake:  # just enough of an Upgrade for a migration's context
        pass
    f = Fake(); queued = []
    f.ws = u.Workspace(x, False); f.repo = x; f.install = "packaged"; f.modules = []
    f.dry = False; f.touched = set(); f.history = root; f.add_follow_up = lambda *a: queued.append(a[0])
    f.old = u.Release(root, "v2.3.0", "v2.3.0"); f.new = u.Release(root, "HEAD", "v2.7.0")
    migration.run(u.MigrationContext(f))
    return queued

url = {"type": "http", "url": "https://mcp.contentful.com/mcp"}
print("named, allowed:", follow_ups({"contentful-newsletter": url}, ["mcp__contentful-newsletter__get_entry"]))
print("plain, allowed:", follow_ups({"contentful": url}, ["mcp__contentful__get_entry"]))
print("named, not allowed:", follow_ups({"contentful-newsletter": url}, []))
PY
check "contentful: a server named after its project, with its reads allowed, gets no follow-up" \
    "grep -qx 'named, allowed: \[\]' '$WORK/contentful.out' || { cat '$WORK/contentful.out'; false; }"
check "contentful: a server named plain contentful gets the follow-up, even with its reads allowed" \
    "grep -qx \"plain, allowed: \['/adf-connect:connect contentful'\]\" '$WORK/contentful.out'"
check "contentful: a server named after its project without its reads allowed gets the follow-up" \
    "grep -qx \"named, not allowed: \['/adf-connect:connect contentful'\]\" '$WORK/contentful.out'"

# ─── committed, with parallel-agents still in scripts/agent/ ────────────────
new_project "$WORK/committed" committed "parallel-agents"
C="$WORK/committed-up"
mkdir -p "$C/scripts" && git -C "$C" mv ops/agent scripts/agent && git -C "$C" commit -qm "the folder before 0032"
echo "# the team's own line" >> "$C/.claude/skills/triage/SKILL.md" && git -C "$C" commit -qam "edit a skill"
# Vercel with its secret reads already denied by hand; Contentful not yet profiled.
printf '{"mcpServers":{"vercel":{"type":"http","url":"https://mcp.vercel.com/acme/newsletter"},"contentful":{"type":"http","url":"https://mcp.contentful.com/mcp"}}}\n' > "$C/.mcp.json"
python3 - "$C/.claude/settings.json" <<'PY'
import json, sys
p = sys.argv[1]; s = json.load(open(p))
s["permissions"].setdefault("deny", []).extend(["mcp__vercel__get_project_env", "mcp__vercel__get_shared_env_var"])
json.dump(s, open(p, "w"), indent=2); open(p, "a").write("\n")
PY
git -C "$C" add -A && git -C "$C" commit -qm "connect vercel and contentful"
upgrade "$C" > "$WORK/committed.md" 2>"$WORK/committed.err"; rc=$?
check "committed: exits 0" "[ $rc -eq 0 ] || { cat '$WORK/committed.err'; false; }"
check "committed: scripts/agent/ moved to ops/agent/ before the merges (module.json's moved_from)" \
    "[ ! -d '$C/scripts/agent' ] && [ -x '$C/ops/agent/worktree-new.sh' ] && [ -f '$C/ops/agent/worktree.conf' ]"
check "committed: an unchanged skill is overwritten from the new build" \
    "diff -q '$C/.claude/skills/refactor/SKILL.md' <(python3 -c 'import sys; sys.path.insert(0, sys.argv[1]); from forms import Machinery; print(Machinery(sys.argv[2]).committed_files([\"parallel-agents\"])[\".claude/skills/refactor/SKILL.md\"][0], end=\"\")' '$REPO_ROOT/scripts' '$REPO_ROOT') >/dev/null"
check "committed: a skill renamed upstream leaves its old copy and arrives under the new name (debug → diagnose, 0115)" \
    "[ ! -e '$C/.claude/skills/debug/SKILL.md' ] && grep -q '^name: diagnose$' '$C/.claude/skills/diagnose/SKILL.md'"
check "committed: the edited skill keeps the team's line, flagged as edited machinery" \
    "grep -q \"the team's own line\" '$C/.claude/skills/triage/SKILL.md' || report '$C' 'any(c[\"file\"].endswith(\"triage/SKILL.md\") for c in r[\"needs_you\"][\"conflicts\"])'"
check "committed: the guide becomes the built one" "! grep -q 'owner:' '$C/docs/PARALLEL-AGENTS.md' && [ -f '$C/docs/SHARED-SERVICES.md' ]"
check "committed: the connect follow-up keeps its plugin's name, and skips a Vercel server already profiled (0057)" \
    "report '$C' '[f[\"command\"] for f in r[\"follow_ups\"] if \"connect\" in f[\"command\"]] == [\"/adf-connect:connect contentful\"]'"
check "committed: the stamp has no install: packaged" "! head -1 '$C/AGENTS.md' | grep -q 'install: packaged'"
check "committed: hooks smoke-tested from the project's .claude/hooks" \
    "report '$C' 'all(c[\"ok\"] for c in r[\"checks\"])'"

# ─── refusals ───────────────────────────────────────────────────────────────
new_project "$WORK/dirty" packaged ""
D="$WORK/dirty-up"
echo x >> "$D/README.md"
upgrade "$D" > /dev/null 2>&1; rc=$?
check "refuses a dirty working tree (exit 2)" "[ $rc -eq 2 ]"
git -C "$D" checkout -q -- README.md
upgrade "$WORK/dirty" > /dev/null 2>&1; rc=$?
check "refuses the default branch (exit 2)" "[ $rc -eq 2 ]"
# On the commit a release tag names, the tree is that release: there is nothing to refuse.
if git -C "$REPO_ROOT" describe --tags --exact-match HEAD >/dev/null 2>&1; then
    echo "(skipped: HEAD is a release tag, so the tree is a release)"
else
    python3 "$UPGRADE" "$D" --history "$REPO_ROOT" > /dev/null 2>"$WORK/rel.err"; rc=$?
    check "refuses a tree that isn't a release without --unreleased" "[ $rc -eq 2 ] && grep -q 'unreleased' '$WORK/rel.err'"
fi
python3 "$UPGRADE" "$D" --history "$REPO_ROOT" --protocol 9 > /dev/null 2>&1; rc=$?
check "refuses a wrapper protocol it doesn't speak" "[ $rc -eq 2 ]"
new_project "$WORK/old" packaged ""
OLD="$WORK/old-up"
python3 - "$OLD/AGENTS.md" "$(git -C "$REPO_ROOT" rev-parse --short 'v1.4.0^{commit}')" <<'PY'
import re, sys
p, sha = sys.argv[1:]; t = open(p).read()
open(p, "w").write(re.sub(r"v\d+\.\d+\.\d+ · [0-9a-f]+", f"v1.4.0 · {sha}", t, count=1))
PY
git -C "$OLD" commit -qam old
upgrade "$OLD" > /dev/null 2>"$WORK/floor.err"; rc=$?
check "refuses a project below v2.0.0, pointing at the manual procedure" "[ $rc -eq 2 ] && grep -q 'v2.0.0' '$WORK/floor.err'"

# ─── adf-upgrade: the plugin's command ──────────────────────────────────────
new_project "$WORK/wrapper" packaged ""
W="$WORK/wrapper-up"
mkdir -p "$WORK/cache"
out=$(cd "$W" && XDG_CACHE_HOME="$WORK/cache" ADF_FRAMEWORK="$REPO_ROOT" "$REPO_ROOT/plugins/adf/bin/adf-upgrade" "$FROM" --offline --dry-run 2>&1); rc=$?
check "adf-upgrade: a release without scripts/upgrade.py says to follow the manual procedure" \
    "[ $rc -eq 2 ] && printf '%s' \"\$out\" | grep -q 'predates the scripted upgrade'"
out=$(cd "$W" && XDG_CACHE_HOME="$WORK/cache" ADF_FRAMEWORK="$REPO_ROOT" "$REPO_ROOT/plugins/adf/bin/adf-upgrade" --unreleased HEAD --offline --dry-run 2>&1); rc=$?
check "adf-upgrade: runs the target's own script from the cached tree" \
    "[ $rc -eq 0 ] && [ -f '$WORK/cache/adf/trees/$(git -C "$REPO_ROOT" rev-parse HEAD)/.complete' ] && printf '%s' \"\$out\" | grep -q 'dry run: nothing changed'"
check "adf-upgrade: passes --dry-run through" "[ -z \"\$(git -C '$W' status --porcelain)\" ]"
# The framework's checkout from a marketplace folder: aplyca or a release's name, the first with history (0117).
stub_claude() { # stub_claude <name of the marketplace at this repository>
    mkdir -p "$WORK/stub-bin"
    cat > "$WORK/stub-bin/claude" <<EOF
#!/bin/sh
printf '%s' '[{"name": "aplyca-v9-0-0", "installLocation": "$WORK/nowhere"}, {"name": "$1", "installLocation": "$REPO_ROOT"}]'
EOF
    chmod +x "$WORK/stub-bin/claude"
}
stub_claude aplyca-v9-1-0
out=$(cd "$W" && PATH="$WORK/stub-bin:$PATH" XDG_CACHE_HOME="$WORK/cache-empty" "$REPO_ROOT/plugins/adf/bin/adf-upgrade" --unreleased HEAD --offline --dry-run 2>&1); rc=$?
check "adf-upgrade: finds the framework in a release's marketplace folder, past one without history (0117)" \
    "[ $rc -eq 0 ] && printf '%s' \"\$out\" | grep -q 'dry run: nothing changed'"
stub_claude other
out=$(cd "$W" && PATH="$WORK/stub-bin:$PATH" XDG_CACHE_HOME="$WORK/cache-empty" "$REPO_ROOT/plugins/adf/bin/adf-upgrade" --unreleased HEAD --offline --dry-run 2>&1); rc=$?
check "adf-upgrade: another marketplace's folder isn't the framework's" \
    "[ $rc -eq 2 ] && printf '%s' \"\$out\" | grep -q 'no cached checkout'"
out=$(cd "$WORK" && "$REPO_ROOT/plugins/adf/bin/adf-upgrade" 2>&1); rc=$?
check "adf-upgrade: outside a repository it says so" "[ $rc -eq 2 ] && printf '%s' \"\$out\" | grep -q 'not inside a git repository'"

echo "======================================="
echo "Results: $PASS passed, $FAIL failed"
[ "$FAIL" -eq 0 ]
