#!/usr/bin/env bash
#
# Checks that a project is laid out for the packaged install (decision 0016, docs/SETUP.md § Packaged
# install), pinned to <release>: no framework machinery committed, the plugin pinned and turned on, no
# hooks block, the stamp on AGENTS.md's first line and no CLAUDE.md (decision 0024), and the names people type — and, on a release whose plugin carries the
# reference docs (decision 0019), none of them in docs/, links to them at the release, and the rule that
# lets Claude read them; on one whose plugin carries /dispatch (decision 0020), no committed copy of it;
# and for each module in the stamp whose skills another plugin carries at the release (decision 0023), that plugin on.
# Prints ✓ or ✘ per check. Read-only.
# Usage: check-packaged.sh <project> <release, e.g. v1.0.6> <the release's commit, short> [<framework checkout>]
#
cd "$1" || exit 1
release="$2" commit="$3" fw="${4:-}"
check() { if eval "$2"; then echo "- ✓ $1"; else echo "- ✘ $1"; fi; }
# The release's marketplace: the name its manifest gives — aplyca-v<X-Y-Z> from decision 0117, aplyca
# before. Without the framework checkout, the one the settings name.
market=""
[ -n "$fw" ] && market=$(git -C "$fw" show "$release:.claude-plugin/marketplace.json" 2>/dev/null | python3 -c 'import json, sys; print(json.load(sys.stdin)["name"])' 2>/dev/null)
[ -n "$market" ] || market=$(python3 -c 'import json, re; print(next((k for k in json.load(open(".claude/settings.json")).get("extraKnownMarketplaces", {}) if re.fullmatch(r"aplyca(-v\d+-\d+-\d+)?", k)), "aplyca"))' 2>/dev/null)
check "the stamp names $release, its commit $commit, and \`install: packaged\`" \
  "head -1 AGENTS.md | grep -q -F 'Skeleton source: $release · $commit' && head -1 AGENTS.md | grep -q -F 'install: packaged'"
check "no framework skills, agents, or workflows committed" \
  "[ ! -e .claude/skills/triage ] && [ ! -e .claude/skills/write-spec ] && [ ! -e .claude/agents ] && [ ! -e .claude/workflows ]"
check "\`.claude/hooks/\` holds only \`config.sh\`" "[ -f .claude/hooks/config.sh ] && [ \"\$(ls .claude/hooks)\" = config.sh ]"
check "the settings: no \`hooks\` block, the marketplace \`$market\` pinned to $release, \`adf\` turned on" "python3 - '$release' '$market' <<'PY'
import json, sys
s = json.load(open('.claude/settings.json'))
source = s.get('extraKnownMarketplaces', {}).get(sys.argv[2], {}).get('source', {})
ok = 'hooks' not in s and source.get('repo', '').lower() == 'aplyca/agenticdevelopmentframework' \
    and source.get('ref') == sys.argv[1] and s.get('enabledPlugins', {}).get('adf@' + sys.argv[2]) is True
sys.exit(0 if ok else 1)
PY"
check "\`.claude/rules/claude-code.md\` says the project uses the packaged install" "grep -q 'uses the packaged install' .claude/rules/claude-code.md"
check "no \`CLAUDE.md\` or \`CLAUDE.local.md\` to read instead of \`AGENTS.md\` (decision 0024)" "[ ! -e CLAUDE.md ] && [ ! -e CLAUDE.local.md ]"
check "\`DEV-SETUP.md\` gives the commands by their full names" "grep -q '/adf:triage' docs/getting-started/DEV-SETUP.md"
if [ -n "$fw" ] && git -C "$fw" cat-file -e "$release:plugins/adf/docs" 2>/dev/null; then
  names='COST-MODEL|MCP-INTEGRATION|MEMORY-STRATEGY|SPEC-MODEL'
  check "no reference docs in \`docs/\` — the plugin carries them" \
    "! ls docs 2>/dev/null | grep -qE '^($names)\.md\$'"
  check "the project's files link the reference docs at $release, none locally" \
    "grep -qE 'blob/$release/(skeleton|plugins/adf)/docs/SPEC-MODEL.md' AGENTS.md && ! grep -qE '(^|[^/.A-Za-z0-9_-])docs/($names)\.md' AGENTS.md .claude/rules/claude-code.md CONTRIBUTING.md README.md specs/README.md specs/_templates/spec.md 2>/dev/null"
  check "the settings let Claude read the plugin's folder" "python3 -c 'import json; s = json.load(open(\".claude/settings.json\")); exit(0 if \"Read(~/.claude/plugins/cache/$market/adf/**)\" in s.get(\"permissions\", {}).get(\"allow\", []) else 1)'"
fi
if [ -n "$fw" ] && [ -f ops/agent/worktree.conf ] && git -C "$fw" cat-file -e "$release:plugins/adf/docs/PARALLEL-AGENTS.md" 2>/dev/null; then
  check "no \`docs/PARALLEL-AGENTS.md\` — the plugin carries the guide, and the project keeps \`docs/SHARED-SERVICES.md\` (decision 0044)" \
    "[ ! -e docs/PARALLEL-AGENTS.md ] && [ -f docs/SHARED-SERVICES.md ]"
fi
if [ -n "$fw" ] && git -C "$fw" cat-file -e "$release:plugins/adf/skills/dispatch/SKILL.md" 2>/dev/null; then
  check "no committed \`/dispatch\` — the plugin carries it (decision 0020)" "[ ! -e .claude/skills/dispatch ]"
fi
# A module whose module.json, at the release, names a plugin other than adf (decision 0023):
# that plugin is turned on, Claude may read its folder, the module's skills aren't committed, and
# DEV-SETUP.md names them by their full names.
modules=$(head -1 AGENTS.md | sed -n 's/.*· modules: \([^·]*\).*/\1/p' | tr ',' ' ')
for m in $modules; do
  [ -n "$fw" ] || break
  p=$(git -C "$fw" show "$release:modules/$m/module.json" 2>/dev/null | python3 -c 'import json, sys; print(json.load(sys.stdin)["plugin"])' 2>/dev/null)
  [ -n "$p" ] && [ "$p" != adf ] || continue
  check "the settings turn on \`$p\` and let Claude read its folder" "python3 -c 'import json; s = json.load(open(\".claude/settings.json\")); exit(0 if s.get(\"enabledPlugins\", {}).get(\"$p@$market\") is True and \"Read(~/.claude/plugins/cache/$market/$p/**)\" in s.get(\"permissions\", {}).get(\"allow\", []) else 1)'"
  # From v2.0.0 module.json lists the skills (decision 0028); before, they were in the module's files/.
  skills=$(git -C "$fw" show "$release:modules/$m/module.json" 2>/dev/null | python3 -c 'import json, sys; print(" ".join(json.load(sys.stdin).get("skills", [])))' 2>/dev/null)
  [ -n "$skills" ] || skills=$(git -C "$fw" ls-tree --name-only "$release:modules/$m/files/.claude/skills" 2>/dev/null)
  for skill in $skills; do
    check "no committed \`/$skill\` — \`$p\` carries it (decision 0023)" "[ ! -e .claude/skills/$skill ]"
    check "\`DEV-SETUP.md\` names \`/$p:$skill\`" "grep -q '/$p:$skill' docs/getting-started/DEV-SETUP.md"
  done
done
check "everything is committed" "[ -z \"\$(git status --short)\" ]"
