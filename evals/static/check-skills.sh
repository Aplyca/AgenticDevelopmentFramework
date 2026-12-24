#!/usr/bin/env bash
#
# Static evals — structural checks of the framework's skills, agents, rules, workflows, hooks,
# settings, templates, and links. Zero AI invocation. Runs in seconds. Exit 0 on all-pass.
#
# Usage: ./check-skills.sh
#

set -uo pipefail

SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
# This script lives at evals/static/ in the framework repo; the files under evaluation live under
# plugins/ (the machinery's source, decision 0028), skeleton/, and modules/.
REPO_ROOT="${REPO_ROOT:-$( cd "$SCRIPT_DIR/../.." && pwd )}"
SKELETON="$REPO_ROOT/skeleton"

if [ ! -d "$REPO_ROOT/plugins/adf/skills" ] || [ ! -d "$SKELETON" ]; then
    echo "ERROR: cannot locate plugins/adf/skills and skeleton/ under $REPO_ROOT" >&2
    echo "       This script must be run from inside the framework repo." >&2
    exit 2
fi

# Most checks read the machinery the way a committed project keeps it: scripts/build-committed.py
# writes that copy from the plugins, with every module's skills, and the skeleton's config.sh joins it.
COMMITTED="$(mktemp -d)"
trap 'rm -rf "$COMMITTED"' EXIT
if ! python3 "$REPO_ROOT/scripts/build-committed.py" "$COMMITTED" --modules all >/dev/null; then
    echo "ERROR: scripts/build-committed.py couldn't write the committed install" >&2
    exit 2
fi
cp "$SKELETON/.claude/hooks/config.sh" "$COMMITTED/.claude/hooks/"
SKILLS_DIR="$COMMITTED/.claude/skills"
AGENTS_DIR="$COMMITTED/.claude/agents"
WORKFLOWS_DIR="$COMMITTED/.claude/workflows"
HOOKS_DIR="$COMMITTED/.claude/hooks"
SETTINGS="$SKELETON/.claude/settings.json"
TEMPLATES="$SKELETON/specs/_templates"
AGENTS_MD="$SKELETON/AGENTS.md"
CLAUDE_LAYER="$SKELETON/.claude/rules/claude-code.md"
GIT_RULE="$SKELETON/.claude/rules/git-workflow.md"
MODULES_DIR="$REPO_ROOT/modules"

PASS=0
FAIL=0

pass() {
    PASS=$((PASS+1))
    echo "✓ $1"
}

fail() {
    FAIL=$((FAIL+1))
    echo "✘ $1"
    [ -n "${2:-}" ] && echo "    $2"
}

file_contains() {
    grep -qE "$2" "$1" 2>/dev/null
}

file_contains_literal() {
    grep -qF -- "$2" "$1" 2>/dev/null
}

count_matches() {
    local n
    n=$(grep -cE "$2" "$1" 2>/dev/null) || n=0
    echo "$n"
}

count_section_table_rows() {
    # Extract from heading to next ##/### heading and count lines starting with |
    local n
    n=$(sed -n "/$2/,/^#\{2,3\} /p" "$1" 2>/dev/null | grep -c '^|') || n=0
    echo "$n"
}

frontmatter() {
    # Print the YAML frontmatter block of a markdown file (between the first two --- lines).
    awk 'NR==1 && $0!="---" {exit} NR==1 {next} $0=="---" {exit} {print}' "$1"
}

# Skills that carry the full discipline: rationalizations table + verification checklist.
DISCIPLINE_SKILLS="write-spec write-plan write-tests write-docs implement review commit refactor debug spec-drift triage open-pr stakeholder-update record-decision context-audit dispatch dev-env e2e unit wrap-up track-time end-user-docs framework-feedback"
# Skills with side effects outside this machine as soon as they run: user-invoked only.
OUTWARD_SKILLS=""  # /open-pr runs on its own after the local check (decisions 0022, 0045)
# Skills that may start from a plain request but post only after showing the draft.
DRAFT_FIRST_SKILLS="stakeholder-update track-time end-user-docs framework-feedback"

is_discipline_skill() {
    case " $DISCIPLINE_SKILLS " in *" $1 "*) return 0 ;; esac
    return 1
}

# ─── Skills ────────────────────────────────────────────────────────────────

check_skill_frontmatter() {
    local skill_dir="$1"
    local name; name=$(basename "$skill_dir")
    local file="$skill_dir/SKILL.md"

    if [ ! -f "$file" ]; then
        fail "skill '$name': SKILL.md exists" "expected $file"
        return
    fi
    if [ "$(head -1 "$file")" != "---" ]; then
        fail "skill '$name': has YAML frontmatter" "first line is not '---'"
        return
    fi
    local fm; fm=$(frontmatter "$file")
    if ! printf '%s\n' "$fm" | grep -qE "^name: $name$"; then
        fail "skill '$name': frontmatter 'name:' matches its directory"
        return
    fi
    if ! printf '%s\n' "$fm" | grep -qE '^description: .{40,}'; then
        fail "skill '$name': frontmatter has a meaningful 'description:'"
        return
    fi
    # Claude Code silently ignores unknown keys — underscore spellings never take effect.
    local bad
    bad=$(printf '%s\n' "$fm" | grep -oE '^(user_invocable|disable_model_invocation|allowed_tools|argument_hint|when_to_use_it|disallowed_tools):' | tr '\n' ' ')
    if [ -n "$bad" ]; then
        fail "skill '$name': frontmatter keys use hyphens" "invalid (silently ignored): $bad"
        return
    fi
    pass "skill '$name': valid frontmatter"
}

check_skill_has_steps_or_phases() {
    local name; name=$(basename "$1")
    local file="$1/SKILL.md"
    [ -f "$file" ] || return
    if file_contains "$file" '^## (Steps|Phase|Workflow)' || file_contains "$file" '^### Phase'; then
        pass "skill '$name': has Steps / Phase / Workflow sections"
    else
        fail "skill '$name': missing '## Steps', '## Phase', or '## Workflow' section"
    fi
}

check_skill_discipline() {
    local name; name=$(basename "$1")
    local file="$1/SKILL.md"
    [ -f "$file" ] || return
    is_discipline_skill "$name" || return

    if file_contains "$file" '^## Rationalizations'; then
        local rows; rows=$(count_section_table_rows "$file" '^## Rationalizations')
        # Header + separator + at least 4 rows
        if [ "$rows" -ge 6 ]; then
            pass "skill '$name': Rationalizations table ($rows table rows)"
        else
            fail "skill '$name': Rationalizations table too thin" "found $rows table rows, expected ≥6"
        fi
    else
        fail "skill '$name': missing '## Rationalizations' section"
    fi

    if file_contains "$file" '^## Verification'; then
        local boxes; boxes=$(count_matches "$file" '^- \[ \]')
        if [ "$boxes" -ge 4 ]; then
            pass "skill '$name': Verification checklist ($boxes items)"
        else
            fail "skill '$name': Verification checklist too thin" "found $boxes, expected ≥4"
        fi
    else
        fail "skill '$name': missing '## Verification' section"
    fi
}

check_outward_skills_user_invoked() {
    local name file
    for name in $OUTWARD_SKILLS; do
        file="$SKILLS_DIR/$name/SKILL.md"
        if [ ! -f "$file" ]; then
            fail "outward skill '$name' exists"
        elif frontmatter "$file" | grep -qE '^disable-model-invocation: true$'; then
            pass "skill '$name': user-invoked only (disable-model-invocation: true)"
        else
            fail "skill '$name': acts outside the machine but can be auto-invoked" "add 'disable-model-invocation: true'"
        fi
    done
    for name in $DRAFT_FIRST_SKILLS; do
        file="$SKILLS_DIR/$name/SKILL.md"
        if [ ! -f "$file" ]; then
            fail "draft-first skill '$name' exists"
        elif grep -q 'Show the full draft' "$file" && grep -q 'ask before posting' "$file"; then
            pass "skill '$name': shows the draft, and asks before posting"
        else
            fail "skill '$name': can start from a plain request but doesn't show the draft and ask before posting"
        fi
    done
}

check_skill_size() {
    # After a compaction, Claude Code attaches each skill the session ran again — whole only while its
    # estimate, characters / 4, is 5,000 tokens or less: 20,000 characters. A longer one is cut there
    # and loses its end, the verification and the last steps (decision 0098). What it attaches is the
    # body without the frontmatter, after a "Base directory for this skill:" line, with
    # ${CLAUDE_PLUGIN_ROOT} spelled out as the plugin's path. Bytes count the frontmatter and each em
    # dash's three bytes, so they never undercount those characters; the 1,000 left over covers the
    # base directory line (about 150) and the paths (about 50 more each). A case only some runs reach
    # goes in a reference file beside the skill (decision 0063).
    local limit=19000 file size over=()
    for file in "$REPO_ROOT"/plugins/*/skills/*/SKILL.md; do
        size=$(wc -c < "$file" | tr -d ' ')
        [ "$size" -le "$limit" ] || over+=("${file#"$REPO_ROOT"/}: $size bytes")
    done
    if [ ${#over[@]} -eq 0 ]; then
        pass "skills: every SKILL.md is within 19,000 bytes, so a compaction keeps it whole (0098)"
    else
        fail "skills: over 19,000 bytes, which a compaction cuts — move a case only some runs reach into a reference file (0063, 0098)" "$(printf '%s; ' "${over[@]}")"
    fi
    # The run's two long skills say to re-read themselves after a compaction (0098).
    local name missing=()
    for name in implement open-pr; do
        tr -s ' \n' ' ' < "$REPO_ROOT/plugins/adf/skills/$name/SKILL.md" | grep -q 'compacted conversation, re-read this `SKILL.md` before going on' \
            || missing+=("/$name")
    done
    if [ ${#missing[@]} -eq 0 ]; then
        pass "skills: /implement and /open-pr re-read themselves in a compacted conversation (0098)"
    else
        fail "skills: no re-read after a compaction (0098)" "${missing[*]}"
    fi
}

# ─── Agents ────────────────────────────────────────────────────────────────

check_agent() {
    local file="$1"
    local dir_name; dir_name=$(basename "$(dirname "$file")")
    local fm; fm=$(frontmatter "$file")
    if ! printf '%s\n' "$fm" | grep -qE "^name: $dir_name$"; then
        fail "agent '$dir_name': frontmatter 'name:' matches its directory"
        return
    fi
    if ! printf '%s\n' "$fm" | grep -qE '^description: .{40,}'; then
        fail "agent '$dir_name': frontmatter has a meaningful 'description:'"
        return
    fi
    local model; model=$(printf '%s\n' "$fm" | sed -n 's/^model: *//p')
    case "$model" in
        haiku|sonnet|opus|fable|inherit|claude-*) pass "agent '$dir_name': valid frontmatter (model: $model)" ;;
        *) fail "agent '$dir_name': model is an alias or full model ID" "got '$model'" ;;
    esac
}

# ─── Workflows ─────────────────────────────────────────────────────────────

check_workflow() {
    local file="$1"
    local name; name=$(basename "$file" .js)
    if ! grep -q '^export const meta = {' "$file"; then
        fail "workflow '$name': starts with 'export const meta = {'"
        return
    fi
    local meta; meta=$(sed -n '/^export const meta = {/,/^}/p' "$file")
    if ! printf '%s\n' "$meta" | grep -qE "name: '$name'"; then
        fail "workflow '$name': meta.name matches the file name"
        return
    fi
    if ! printf '%s\n' "$meta" | grep -qE "description: '"; then
        fail "workflow '$name': meta has a description"
        return
    fi
    if printf '%s\n' "$meta" | grep -qE '\$\{|Date\.now|Math\.random'; then
        fail "workflow '$name': meta is a pure literal" "no interpolation or calls"
        return
    fi
    if grep -qE 'Date\.now\(\)|Math\.random\(\)|new Date\(\)' "$file"; then
        fail "workflow '$name': no Date.now / Math.random / new Date() (they break resume)"
        return
    fi
    local declared used
    declared=$(printf '%s\n' "$meta" | grep -oE "title: '[^']+'" | sed "s/title: //" | sort -u | tr '\n' ' ')
    used=$( { grep -oE "phase\('[^']+'\)" "$file" | sed -E "s/phase\('([^']+)'\)/'\1'/"; grep -oE "phase: '[^']+'" "$file" | sed "s/phase: //"; } | sort -u | tr '\n' ' ')
    if [ "$declared" != "$used" ]; then
        fail "workflow '$name': phase titles in meta match the phases used" "meta: $declared | used: $used"
        return
    fi
    if command -v node >/dev/null 2>&1; then
        # Workflow scripts use top-level await and return: wrap them in an async function to parse.
        local tmp; tmp=$(mktemp -d)
        { echo "(async () => {"; sed 's/^export const meta/const meta/' "$file"; echo "})"; } > "$tmp/workflow.js"
        if ! node --check "$tmp/workflow.js" 2>/dev/null; then
            rm -rf "$tmp"
            fail "workflow '$name': JavaScript parses"
            return
        fi
        rm -rf "$tmp"
    fi
    pass "workflow '$name': valid meta, phases, and syntax"
}

# ─── Settings and hooks ────────────────────────────────────────────────────

check_settings() {
    if ! command -v python3 >/dev/null 2>&1; then
        fail "settings.json checks need python3"
        return
    fi
    local report
    report=$(python3 - "$SETTINGS" "$COMMITTED" <<'PY'
import json, os, re, sys
path, skeleton = sys.argv[1], sys.argv[2]
problems = []
try:
    settings = json.load(open(path))
except ValueError as error:
    print(f"invalid JSON: {error}")
    sys.exit(0)
if "model" in settings:
    problems.append("it sets a model, which is the developer's choice (0123)")
for event, entries in settings.get("hooks", {}).items():
    for entry in entries:
        if "command" in entry or not isinstance(entry.get("hooks"), list):
            problems.append(f"{event}: entry must nest its commands in a 'hooks' array")
            continue
        for hook in entry["hooks"]:
            command = hook.get("command", "")
            if hook.get("type") != "command" or not command:
                problems.append(f"{event}: hook without type 'command' and a command")
            if "CLAUDE_FILE_PATH" in command:
                problems.append(f"{event}: $CLAUDE_FILE_PATH does not exist — read tool_input.file_path from stdin")
            match = re.search(r'\.claude/hooks/[\w.-]+', command)
            if match:
                script = os.path.join(skeleton, match.group(0))
                if not os.path.isfile(script):
                    problems.append(f"{event}: {match.group(0)} does not exist")
                elif not os.access(script, os.X_OK):
                    problems.append(f"{event}: {match.group(0)} is not executable")
# Claude Code's matching, as documented: a * matches any text, a trailing " *" also matches the bare
# command, and an ask rule wins over any allow rule. git, gh, and glab are allowed broadly, and what
# must still prompt is asked by name (decisions 0022, 0033, 0038, 0074).
allow_rules = settings.get("permissions", {}).get("allow", [])
ask_rules = settings.get("permissions", {}).get("ask", [])
def matches(rules, command):
    return any(r.startswith("Bash(") and (re.fullmatch(".*".join(map(re.escape, r[5:-1].split("*"))), command)
               or (r[5:-1].endswith(" *") and command == r[5:-3])) for r in rules)
def verdict(command):
    return "ask" if matches(ask_rules, command) else "allow" if matches(allow_rules, command) else "prompt"
expected = {
    # The draft pull request, its upkeep and promotion to ready, and local git work, run (0022, 0033, 0038, 0070).
    "git push": "allow", "git push -u origin feat/newsletter-signup": "allow",
    "gh pr create --draft --title x": "allow", "gh pr edit 12 --body-file b.md": "allow",
    "gh pr comment 12 --body x": "allow", "gh pr view 12": "allow", "gh run view 99": "allow",
    "git add src/a.ts": "allow", "git add -A": "allow", "git commit -m x": "allow",
    "git commit --amend --no-edit": "allow", "git switch -c feat/x": "allow", "git rebase main": "allow",
    "git log --oneline -5": "allow", "git push origin --delete feat/x": "allow",
    # A pull request's state, a reviewer's voice, issues, releases, the repository, secrets, auth.
    "gh pr ready 12": "allow", "gh pr merge 12": "ask", "gh pr review 12 --approve": "ask",
    "gh issue comment 3 --body x": "allow", "gh issue create --title x": "allow",
    "gh release create v1": "ask", "gh repo delete x": "ask", "gh secret set X": "ask",
    "gh auth token": "ask", "gh api repos/x/y -X DELETE": "ask",
    # Auth asks before a login, a switch, or a token shown; checking who is signed in runs (0096).
    "gh auth login": "ask", "gh auth switch --user x": "ask", "gh auth status --show-token": "ask",
    "gh auth status -t": "ask", "gh auth status": "allow", "glab auth status": "allow",
    "glab auth login --hostname x": "ask", "glab auth status --show-token": "ask",
    # Releases and secrets ask before a write, not a read (0088).
    "gh release new v1": "ask", "gh release edit v1 --draft=false": "ask",
    "gh release upload v1 a.zip": "ask", "gh release delete v1": "ask",
    "gh release delete-asset v1 a.zip": "ask", "gh secret delete X": "ask", "gh secret remove X": "ask",
    "gh release list": "allow", "gh release view v1": "allow", "gh release download v1": "allow",
    "gh secret list": "allow",
    # Rare and recoverable: they run (the shorter list the developer chose).
    "gh pr close 12": "allow", "gh workflow run ci.yml": "allow", "gh label create bug": "allow",
    "gh run cancel 99": "allow", "git stash clear": "allow",
    # Discarding local work and issue writes run (the developer's choice); tags leaving the machine
    # ask. git config has no rule: the git guard hook asks before a change and lets a read run (0088).
    "git reset --hard HEAD~1": "allow", "git clean -fd": "allow", "git checkout -- src/a.ts": "allow",
    "git restore src/a.ts": "allow", "git stash drop": "allow", "git branch -D feat/x": "allow",
    "git config --get core.hooksPath": "allow", "git config core.hooksPath /dev/null": "allow",
    "git push origin --tags": "ask",
    # GitLab, the same split (0074): the draft merge request, its upkeep, ready, reviewers, issues, reads.
    "glab mr create --draft --target-branch main --title x": "allow",
    "glab mr update 12 --description-file b.md": "allow", "glab mr update 12 --ready": "allow",
    "glab mr update 12 --reviewer +a": "allow", "glab mr note create 12 --message x": "allow",
    "glab mr view 12 --output json": "allow", "glab ci status --wait": "allow", "glab mr close 12": "allow",
    "glab issue note 3 --message x": "allow", "glab issue update 3 --label x": "allow",
    "glab api user": "allow", "glab api projects/:id/protected_branches": "allow",
    # Merging, approving, releases, the repository, secrets (CI/CD variables, secure files), auth, API writes.
    "glab mr merge": "ask", "glab mr merge 12": "ask", "glab mr accept 12": "ask",
    "glab mr approve": "ask", "glab mr approve 12": "ask", "glab mr revoke 12": "ask",
    "glab mr unapprove 12": "ask", "glab release create v1": "ask", "glab repo delete x": "ask",
    "glab variable get X": "ask", "glab var list": "ask", "glab securefile download 1": "ask",
    "glab auth logout": "ask", "glab token create t": "ask", "glab api projects/:id -X PUT": "ask",
    "glab api projects/:id/notes -f body=x": "ask", "glab api projects/:id/uploads --form file=@a.png": "ask",
}
for command, want in expected.items():
    if verdict(command) != want:
        problems.append(f"'{command}': {verdict(command)}, expected {want} (0038)")
print("\n".join(problems) if problems else "OK")
PY
)
    if [ "$report" = "OK" ]; then
        pass "settings.json: valid JSON, no model, nested hooks pointing at executable scripts, git, gh, and glab allowed broadly, with what must still prompt asked by name — merging, reviews, release and secret writes, auth, API writes, tags — and their reads running"
    else
        fail "settings.json: structural problems" "$(printf '%s' "$report" | tr '\n' ';')"
    fi
}

check_hook_defaults() {
    # A project config.sh that lacks a key gets _lib.sh's default, so the two must agree.
    local report
    report=$(python3 - "$REPO_ROOT/plugins/adf/hooks/_lib.sh" "$SKELETON/.claude/hooks/config.sh" <<'PY'
import re, sys
lib = dict(re.findall(r'^([A-Z_]+)="([^"]*)"$', open(sys.argv[1]).read(), re.M))
cfg = dict(re.findall(r'^([A-Z_]+)="([^"]*)"$', open(sys.argv[2]).read(), re.M))
print("; ".join(f"{k}: _lib.sh '{lib[k]}', config.sh '{cfg[k]}'" for k in sorted(lib.keys() & cfg.keys()) if lib[k] != cfg[k]))
PY
)
    if [ -z "$report" ]; then
        pass "hooks: _lib.sh's defaults match the skeleton's config.sh"
    else
        fail "hooks: _lib.sh's defaults differ from config.sh" "$report"
    fi
}

check_cost_ratios() {
    # COST-MODEL.md's tier ratios and "Opus costs twice Sonnet" must follow from the list prices it
    # states, so a price changed in one sentence can't leave the others behind (the drift PR 189 fixed).
    local report
    report=$(python3 - "$REPO_ROOT/plugins/adf/docs/COST-MODEL.md" <<'PY'
import re, sys
model = " ".join(open(sys.argv[1], encoding="utf-8").read().split())
problems = []
def grab(pattern, what):
    m = re.search(pattern, model)
    if not m:
        problems.append(f"{what}: the sentence the check reads is gone — update the check with it")
        return None
    return tuple(float(g) for g in m.groups())
haiku = grab(r"Haiku 5\.5 \$([\d.]+) / \$([\d.]+) for prompts", "Haiku 5.5's list price")
prices = {"Sonnet": grab(r"Sonnet 5\.5 \$([\d.]+) / \$([\d.]+)", "Sonnet 5.5's list price"),
          "Opus": grab(r"Opus 5\.5 \$([\d.]+) / \$([\d.]+)", "Opus 5.5's list price"),
          "Fable": grab(r"Fable 5\.2, \$([\d.]+) / \$([\d.]+)", "Fable 5.2's list price")}
reads = grab(r"Cache reads cost \$([\d.]+) / MTok on Sonnet 5\.5 and \$([\d.]+) on Opus 5\.5", "the cache-read prices")
ratios = {"Sonnet": grab(r"\(Sonnet 5\.5\) \|[^|]*\| (\d+)× Haiku", "Sonnet's tier ratio"),
          "Opus": grab(r"\(Opus 5\.5\) \|[^|]*\| (\d+)× Haiku", "Opus's tier ratio"),
          "Fable": grab(r"Fable 5\.2, [^;]*?(\d+)× Haiku", "Fable's ratio")}
if not problems:
    for name, price in prices.items():
        follows = {price[0] / haiku[0], price[1] / haiku[1]}
        if follows != {ratios[name][0]}:
            problems.append(f"{name}: {ratios[name][0]:g}× Haiku, but the list prices give {sorted(follows)}")
    sonnet, opus = prices["Sonnet"], prices["Opus"]
    if (opus[0] / sonnet[0], opus[1] / sonnet[1], reads[1] / reads[0]) != (2, 2, 2):
        problems.append("'Opus costs twice Sonnet' no longer follows from the list prices")
print("; ".join(problems))
PY
)
    if [ -z "$report" ]; then
        pass "cost: COST-MODEL.md's tier ratios follow from the list prices it states"
    else
        fail "cost: COST-MODEL.md's ratios and list prices disagree" "$report"
    fi
}

check_hook_scripts_syntax() {
    local script bad=""
    for script in "$HOOKS_DIR"/*.sh; do
        bash -n "$script" 2>/dev/null || bad="$bad $(basename "$script")"
    done
    if [ -z "$bad" ]; then pass "hook scripts: bash syntax OK"; else fail "hook scripts: bash syntax errors" "$bad"; fi
}

# ─── Instruction files ─────────────────────────────────────────────────────

check_instruction_files() {
    # Claude Code reads AGENTS.md natively, and reads a CLAUDE.md or CLAUDE.local.md INSTEAD of it
    # (decision 0024): the skeleton ships neither, the stamp is AGENTS.md's first line, and the Claude
    # Code layer is a rule with no paths:, which loads in every session.
    if [ ! -e "$SKELETON/CLAUDE.md" ] && [ ! -e "$SKELETON/CLAUDE.local.md" ] && [ ! -e "$SKELETON/.claude/CLAUDE.md" ]; then
        pass "skeleton: no CLAUDE.md to read instead of AGENTS.md"
    else
        fail "skeleton: ships a CLAUDE.md" "Claude Code would read it instead of AGENTS.md (decision 0024)"
    fi
    # No GEMINI.md either (decision 0025): Antigravity reads AGENTS.md natively and loads a GEMINI.md
    # beside it; Gemini CLI reads AGENTS.md through .gemini/settings.json.
    if [ ! -e "$SKELETON/GEMINI.md" ] && python3 -c 'import json, sys; sys.exit(0 if "AGENTS.md" in json.load(open(sys.argv[1]))["context"]["fileName"] else 1)' "$SKELETON/.gemini/settings.json" 2>/dev/null; then
        pass "skeleton: no GEMINI.md; .gemini/settings.json points Gemini CLI at AGENTS.md"
    else
        fail "skeleton: a GEMINI.md, or .gemini/settings.json doesn't name AGENTS.md in context.fileName" "decision 0025"
    fi
    if head -n 1 "$AGENTS_MD" | grep -q '^<!-- Skeleton source:'; then
        pass "AGENTS.md: the skeleton-source stamp is its first line"
    else
        fail "AGENTS.md: the 'Skeleton source:' stamp must be its first line" "/upgrade and the plugin's hooks read it there"
    fi
    if [ -f "$CLAUDE_LAYER" ] && ! frontmatter "$CLAUDE_LAYER" | grep -q '^paths:' && file_contains "$CLAUDE_LAYER" '^## Skills, agents, and workflows'; then
        pass ".claude/rules/claude-code.md: the Claude Code layer, with no paths: so it loads in every session"
    else
        fail ".claude/rules/claude-code.md: missing, scoped by paths:, or without its skills section"
    fi
}

check_agents_md_workflow() {
    local missing=()
    file_contains "$AGENTS_MD" '[Tt]riage' || missing+=("triage")
    file_contains "$AGENTS_MD" '[Aa]pproval gate' || missing+=("approval gate")
    file_contains "$AGENTS_MD" '[Cc]hange surface' || missing+=("change surface")
    file_contains "$AGENTS_MD" '[Dd]ocs first' || missing+=("docs first")
    file_contains "$AGENTS_MD" 'watch it fail' || missing+=("red before green")
    file_contains "$AGENTS_MD" '[Cc]hange request' || missing+=("change requests")
    file_contains "$AGENTS_MD" '[Dd]on.t invent requirements' || missing+=("don't invent requirements")
    file_contains "$AGENTS_MD" '[Bb]oundaries' || missing+=("boundaries section")
    file_contains "$AGENTS_MD" '\*\*Lane\*\*' || missing+=("lane in the triage")
    file_contains "$AGENTS_MD" '\*\*Fast\*\*' && file_contains "$AGENTS_MD" '\*\*Careful\*\*' && file_contains "$AGENTS_MD" '\*\*Full\*\*' || missing+=("the three lanes")
    file_contains "$AGENTS_MD" '^## Sensitive areas' || missing+=("sensitive areas section")
    file_contains "$AGENTS_MD" '^## Working economically' || missing+=("working economically section")
    if [ ${#missing[@]} -eq 0 ]; then
        pass "AGENTS.md: workflow covers triage, lanes, gate, change surface, docs first, red-green, change requests, sensitive areas, economy, boundaries"
    else
        fail "AGENTS.md: workflow is missing" "${missing[*]}"
    fi
    local lines; lines=$(wc -l < "$AGENTS_MD" | tr -d ' ')
    if [ "$lines" -le 200 ]; then
        pass "AGENTS.md: $lines lines (≤ 200 — it loads every session)"
    else
        fail "AGENTS.md: $lines lines — keep the always-loaded file under 200"
    fi
    # Lines can run long, so the budget that holds is in characters: the always-loaded text is read on
    # every call (decision 0065). Raise a budget only with a reason in the CHANGELOG.
    local chars; chars=$(wc -c < "$AGENTS_MD" | tr -d ' ')
    if [ "$chars" -le 21000 ]; then
        pass "AGENTS.md: $chars characters (≤ 21,000)"
    else
        fail "AGENTS.md: $chars characters — over its 21,000 budget: move procedure into the skill that runs it"
    fi
    local layer; layer=$(cat "$SKELETON/.claude/rules/claude-code.md" "$SKELETON/.claude/rules/git-workflow.md" | wc -c | tr -d ' ')
    if [ "$layer" -le 10500 ]; then
        pass "claude-code.md + git-workflow.md: $layer characters (≤ 10,500 — both load in every session)"
    else
        fail "claude-code.md + git-workflow.md: $layer characters — over their 10,500 budget"
    fi
}

check_git_workflow_prefixes() {
    local missing=()
    local prefix
    for prefix in spec: test: docs: feat: fix: refactor: chore:; do
        file_contains_literal "$GIT_RULE" "\`$prefix\`" || missing+=("$prefix")
    done
    if [ ${#missing[@]} -eq 0 ]; then
        pass "git-workflow rule: documents the commit prefixes"
    else
        fail "git-workflow rule: missing prefixes" "${missing[*]}"
    fi
    if file_contains "$GIT_RULE" '[Dd]raft' && file_contains "$GIT_RULE" 'only when'; then
        pass "git-workflow rule: draft pull requests and outward actions only when asked"
    else
        fail "git-workflow rule: missing draft-PR / outward-action rules"
    fi
}

check_agent_descriptions_not_misleading() {
    local file="$AGENTS_DIR/test-runner/agent.md"
    [ -f "$file" ] || return
    if grep -E '^description:.*[Uu]se after implementation' "$file" >/dev/null 2>&1; then
        fail "agent test-runner: description says 'use after implementation' (wrong for TDD)"
    else
        pass "agent test-runner: description positions tests before implementation"
    fi
}

# ─── Workflow integrity ────────────────────────────────────────────────────

check_workflow_integrity() {
    file_contains "$SKILLS_DIR/write-spec/SKILL.md" '[Mm]andatory section enforcement' \
        && pass "/write-spec: enforces mandatory sections" || fail "/write-spec: missing mandatory section enforcement"
    file_contains "$SKILLS_DIR/write-spec/SKILL.md" 'CR N' \
        && pass "/write-spec: has change-request (CR) mode" || fail "/write-spec: missing change-request mode"
    file_contains "$SKILLS_DIR/write-plan/SKILL.md" '[Aa]pproval gate' && file_contains "$SKILLS_DIR/write-plan/SKILL.md" '[Cc]hange surface' \
        && pass "/write-plan: holds the approval gate on the change surface" || fail "/write-plan: missing approval gate or change surface"
    file_contains "$SKILLS_DIR/implement/SKILL.md" 'status: approved' \
        && pass "/implement: refuses to start without an approved spec" || fail "/implement: missing the approved-spec prerequisite"
    file_contains "$SKILLS_DIR/implement/SKILL.md" 'watch it fail' \
        && pass "/implement: red before green per task" || fail "/implement: missing red-before-green"
    file_contains "$SKILLS_DIR/implement/SKILL.md" '[Rr]econcile' \
        && pass "/implement: reconciles docs with reality" || fail "/implement: missing doc reconciliation"
    file_contains "$SKILLS_DIR/implement/SKILL.md" '[Gg]ate results' \
        && pass "/implement: records gate results" || fail "/implement: missing gate results"
    file_contains "$SKILLS_DIR/write-docs/SKILL.md" '[Ss]kip cleanly' \
        && pass "/write-docs: documents the skip-clean condition" || fail "/write-docs: missing skip-clean condition"
    file_contains "$SKILLS_DIR/open-pr/SKILL.md" 'gh pr create --draft' && file_contains "$SKILLS_DIR/open-pr/SKILL.md" 'Mark it ready once your own tests pass' \
        && pass "/open-pr: opens a draft and marks it ready once its own tests pass" || fail "/open-pr: missing draft / ready-once-tested rule (0070)"
}

# ─── Spec templates ────────────────────────────────────────────────────────

check_spec_templates() {
    local spec="$TEMPLATES/spec.md" plan="$TEMPLATES/plan.md" tasks="$TEMPLATES/tasks.md"
    local file
    for file in "$spec" "$plan" "$tasks" "$SKELETON/specs/README.md"; do
        [ -f "$file" ] || { fail "spec scaffold: ${file#$SKELETON/} exists"; return; }
    done
    pass "spec scaffold: specs/README.md and _templates/{spec,plan,tasks}.md exist"
    [ ! -e "$SKELETON/specs/_template.md" ] && pass "spec scaffold: legacy single-file template removed" \
        || fail "spec scaffold: legacy specs/_template.md still present"

    local missing=()
    local field
    for field in feature-type personal-data owners references tracker approvals status; do
        file_contains "$spec" "^$field:" || missing+=("$field")
    done
    [ ${#missing[@]} -eq 0 ] && pass "spec.md: frontmatter has the required fields" \
        || fail "spec.md: frontmatter missing fields" "${missing[*]}"

    missing=()
    local section
    for section in 'Business' 'Functional' 'Out of scope' 'Security' 'Testing' 'Documentation'; do
        file_contains "$spec" "^## $section \\[REQUIRED\\]" || missing+=("$section")
    done
    file_contains "$spec" '^## Clarifications \[REQUIRED' || missing+=("Clarifications")
    [ ${#missing[@]} -eq 0 ] && pass "spec.md: all always-required sections present" \
        || fail "spec.md: missing required sections" "${missing[*]}"

    file_contains "$spec" 'Pre-implementable docs' && file_contains "$spec" 'Post-implementable docs' \
        && pass "spec.md: Documentation has Pre- and Post-implementable subsections" \
        || fail "spec.md: Documentation missing the Pre/Post-implementable split"

    missing=()
    for section in 'Constitution check' 'Change surface' 'Test strategy' 'Documentation plan' 'Assumptions'; do
        file_contains "$plan" "^## $section" || missing+=("$section")
    done
    [ ${#missing[@]} -eq 0 ] && pass "plan.md: has constitution check, change surface, test strategy, documentation plan, assumptions" \
        || fail "plan.md: missing sections" "${missing[*]}"

    file_contains "$tasks" '^## Gate results' && file_contains "$tasks" 'watch it fail' \
        && pass "tasks.md: TDD loop per task and a Gate results section" \
        || fail "tasks.md: missing the TDD loop or Gate results"
}

# ─── Links ─────────────────────────────────────────────────────────────────

check_links() {
    # Relative markdown links inside the skeleton must resolve inside the adopted repo — it has no
    # framework docs next to it. That repo is the skeleton plus, in a committed install, the machinery
    # build-committed.py writes (the reference docs among it); module files may point at either.
    local report
    report=$(python3 - "$SKELETON" "$MODULES_DIR" "$COMMITTED" <<'PY'
import os, re, sys
skeleton, modules, committed = sys.argv[1], sys.argv[2], sys.argv[3]
link = re.compile(r'\]\(([^)\s#]+)(#[^)]*)?\)')
fence = re.compile(r'^\s*(```|~~~)')
broken = []
def scan(root, fallbacks):
    for directory, _, files in os.walk(root):
        if "/.git" in directory:
            continue
        for name in files:
            if not name.endswith((".md", ".mdc")):
                continue
            path = os.path.join(directory, name)
            in_fence = False
            for number, line in enumerate(open(path, encoding="utf-8"), 1):
                if fence.match(line):
                    in_fence = not in_fence
                    continue
                if in_fence:
                    continue
                for target, _ in link.findall(line):
                    if re.match(r'^[a-z]+:', target) or target.startswith("/"):
                        continue
                    candidates = [os.path.normpath(os.path.join(directory, target))]
                    relative_dir = os.path.relpath(directory, root)
                    candidates += [os.path.normpath(os.path.join(base, relative_dir, target)) for base in fallbacks]
                    if not any(os.path.exists(candidate) for candidate in candidates):
                        where = os.path.relpath(path, committed) if path.startswith(committed) else os.path.relpath(path, os.path.dirname(skeleton))
                        broken.append(f"{where}:{number} -> {target}")
scan(skeleton, [committed])
scan(committed, [skeleton])
if os.path.isdir(modules):
    for module in os.listdir(modules):
        files = os.path.join(modules, module, "files")
        if os.path.isdir(files):
            scan(files, [skeleton, committed])
print("\n".join(broken) if broken else "OK")
PY
)
    if [ "$report" = "OK" ]; then
        pass "links: every relative link in skeleton/, the committed machinery, and modules/*/files resolves inside the adopted repo"
    else
        fail "links: broken relative links (framework-only targets don't exist in adopting repos)" "$(printf '%s' "$report" | tr '\n' ';')"
    fi
}

# ─── Modules ───────────────────────────────────────────────────────────────

check_modules() {
    [ -d "$MODULES_DIR" ] || { fail "modules/ directory exists"; return; }
    local module name
    for module in "$MODULES_DIR"/*/; do
        name=$(basename "$module")
        # A module whose plugin carries all it adds (a skill, decision 0028) has no files/ of its own.
        if [ -f "$module/MODULE.md" ] && { [ -d "$module/files" ] || [ -f "$module/module.json" ]; }; then
            pass "module '$name': has MODULE.md, and files/ or a module.json"
        else
            fail "module '$name': needs MODULE.md, and a files/ tree or a module.json"
        fi
        if [ -f "$module/files/README.md" ]; then
            fail "module '$name': files/README.md would overwrite the adopting repo's README"
        fi
        # A module names the plugin that carries its skills and agents (decision 0023): adf
        # for the process, adf-dev for development.
        local problem
        problem=$(python3 - "$module" "$name" "$REPO_ROOT/plugins" <<'PY'
import json, os, sys
module, name, plugins = sys.argv[1], sys.argv[2], sys.argv[3]
claude = os.path.join(module, "files", ".claude")
# A module's skills and agents are its plugin's, never files the module copies (decision 0028).
for kind in ("skills", "agents", "workflows", "hooks"):
    if os.path.isdir(os.path.join(claude, kind)):
        print(f"ships files/.claude/{kind}/: its plugin carries a module's skills, and a committed install takes them from there")
manifest = os.path.join(module, "module.json")
if not os.path.exists(manifest):
    sys.exit()
try:
    data = json.load(open(manifest, encoding="utf-8"))
except Exception as e:
    print(f"module.json is not valid JSON: {e}"); sys.exit()
if "plugin" not in data or not set(data) <= {"plugin", "skills", "commands", "docs", "moved_from"}:
    print(f"module.json takes plugin and, optionally, skills, commands, docs, and moved_from — it has {sorted(data)}")
elif not os.path.exists(os.path.join(plugins, str(data["plugin"]), ".claude-plugin", "plugin.json")):
    print(f"module.json names {data['plugin']}, which isn't a plugin in plugins/")
for skill in data.get("skills", []):
    if not os.path.isfile(os.path.join(plugins, str(data.get("plugin")), "skills", skill, "SKILL.md")):
        print(f"module.json names the skill {skill}, which plugins/{data.get('plugin')} doesn't carry")
# Decision 0027: the scripts a plugin carries as commands, each named after the plugin.
commands = data.get("commands", {})
for command, rel in commands.items():
    if not command.startswith(f"{data.get('plugin')}-") or not os.path.isfile(os.path.join(module, "files", rel)):
        print(f"module.json: command {command} must be named {data.get('plugin')}-<name> and come from a script in files/")
# Decision 0044: a module's guide, which adf carries with the reference docs and the module doesn't copy.
for doc in data.get("docs", []):
    if not os.path.isfile(os.path.join(plugins, "adf", "docs", f"{doc}.md")):
        print(f"module.json names the doc {doc}, which plugins/adf/docs doesn't carry")
    elif os.path.exists(os.path.join(module, "files", "docs", f"{doc}.md")):
        print(f"copies docs/{doc}.md, which adf carries as the module's guide (decision 0044)")
if not data.get("skills") and not commands:
    print("has a module.json but no skills or commands for a plugin to carry")
# Decision 0032: the folder the commands' scripts lived in before, which the commands still read.
folders = {os.path.dirname(rel) for rel in commands.values()}
if "moved_from" in data and (len(folders) != 1 or not isinstance(data["moved_from"], str) or data["moved_from"] in folders):
    print("module.json: moved_from is the one folder all its commands' scripts lived in before, not the one they're in")
PY
)
        if [ -n "$problem" ]; then
            fail "module '$name': $problem"
        elif [ -f "$module/module.json" ]; then
            pass "module '$name': module.json names the plugin that carries its skills and commands"
        fi
    done
    local fragment problems
    for fragment in "$MODULES_DIR"/*/settings-fragment.json; do
        [ -f "$fragment" ] || continue
        name=$(basename "$(dirname "$fragment")")
        # A module may pre-approve MCP tools and commands only if they read: a write must always
        # prompt, and so must a command that prints secrets. The one exception is decided: the docker
        # module allows its tasks and its containers' commands broadly (decision 0038) and asks before
        # none of them (decision 0078). An ask rule there would also win over the hook that decides
        # make run by the mode (decision 0077).
        problems=$(python3 - "$fragment" "$(dirname "$fragment")/files/.mcp.json" "$name" <<'PY'
import json, re, sys
fragment, mcp, module = sys.argv[1], sys.argv[2], sys.argv[3]
out = []
decided = {"docker": {"Bash(make *)", "Bash(docker *)"},
           # Fixed test scripts and unit's run mode: they read the code and write only reports (0058).
           "unit": {"Bash(npm run test:smoke)", "Bash(npm run test:smoke *)", "Bash(npm run test:critical)",
                      "Bash(npm run test:critical *)", "Bash(npx --no-install vitest run *)"}}
# Only the developer changes the local mode (dev-env's M10): what would change it is denied.
decided_denies = {"docker": {"Bash(make *DEV_MODE=*)", "Bash(make *SERVICES=*)", "Bash(DEV_MODE=*)", "Bash(SERVICES=*)",
                             "Bash(export DEV_MODE*)", "Bash(export SERVICES*)", "Edit(.env)", "Write(.env)"}}
try:
    permissions = json.load(open(fragment)).get("permissions", {})
    allow = [r for r in permissions.get("allow", []) if r not in decided.get(module, set())]
except Exception as e:
    print(f"settings-fragment.json is not valid JSON: {e}"); sys.exit()
if module == "docker" and (permissions.get("ask") or any(r.startswith("Bash(make run") for r in permissions.get("deny", []))):
    out.append("asks before no docker or make command (0078), make run included: a prompt for it is the project's own rule (0089)")
for deny in sorted(decided_denies.get(module, set()) - set(permissions.get("deny", []))):
    out.append(f"must deny {deny}: only the developer changes the local mode (M10)")
write = re.compile(r"(create|update|delete|remove|add|set|send|post|move|attach|start|stop|edit|comment|assign|resolve|merge|upload)", re.I)
changes = re.compile(r"\b(down|rm|rmi|prune|kill|stop|restart|start|exec|run|up|build|pull|push|cp|create|inspect|login|delete|remove)\b")
for rule in allow:
    if rule.startswith("mcp__"):
        tool = rule.split("__", 2)[-1]
        if tool in ("", "*") or write.search(tool):
            out.append(f"allows a tool that may write: {rule}")
    elif rule.startswith("Bash("):
        command = rule[5:-1]
        if changes.search(command) or command.rstrip(" *").endswith(" config") or re.search(r"\bconfig\b(?! --(quiet|services)\b)", command):
            out.append(f"allows a command that changes state or prints secrets: {rule}")
        elif re.fullmatch(r"[\w-]+( \*)?", command):
            out.append(f"allows a whole program: {rule}")
try:
    servers = json.load(open(mcp)).get("mcpServers", {})
    for name, cfg in servers.items():
        if set(cfg) & {"headers", "env"} or re.search(r"(token|key|secret)=", json.dumps(cfg), re.I):
            out.append(f".mcp.json server '{name}' carries credentials or env")
except FileNotFoundError:
    pass
except Exception as e:
    out.append(f"files/.mcp.json is not valid JSON: {e}")
print("; ".join(out))
PY
)
        if [ -z "$problems" ]; then
            pass "module '$name': pre-approves read-only MCP tools and commands only, or what decision 0038 names with its asks; no credentials in .mcp.json"
        else
            fail "module '$name': $problems"
        fi
    done
}

check_lanes() {
    local readme="$SKELETON/specs/README.md" triage="$SKILLS_DIR/triage/SKILL.md" missing=()
    file_contains "$readme" '^## Lanes' || missing+=("specs/README.md § Lanes")
    file_contains "$readme" '^### Escalation triggers' || missing+=("specs/README.md § Escalation triggers")
    file_contains "$readme" '^### Careful-lane checklists' || missing+=("specs/README.md § Careful-lane checklists")
    file_contains "$readme" '^### The developer decides' || missing+=("specs/README.md § The developer decides")
    file_contains "$readme" '\*\*Light\*\*' || missing+=("specs/README.md light change request")
    for lane in fast careful full; do
        file_contains "$triage" "$lane" || missing+=("/triage: $lane lane")
    done
    file_contains "$triage" "developer's call" || missing+=("/triage: the developer's call")
    file_contains "$SKILLS_DIR/review/SKILL.md" 'Check the lane' || missing+=("/review: lane check")
    file_contains "$SKILLS_DIR/review/SKILL.md" '`/code-review medium` in the fast and careful lanes, `/code-review high` in the full lane' && file_contains "$SKILLS_DIR/review/SKILL.md" 'never `--max-findings`' \
        || missing+=("/review: correctness by /code-review in every lane — medium in the fast and careful lanes, high in the full — given its level and nothing else (0108, 0113)")
    file_contains "$SKILLS_DIR/review/SKILL.md" 'start the reviewers the lane requires before you read the diff' && file_contains "$SKILLS_DIR/review/SKILL.md" "A required reviewer you didn't" \
        || missing+=("/review: the lane's reviewers start before its own read, and one it skips blocks approval (0109)")
    file_contains_literal "$SKILLS_DIR/review/SKILL.md" "holds the diff's text: run \`git diff <base>...HEAD\` and, in your next call, start the agent" && file_contains_literal "$AGENTS_DIR/security-reviewer/agent.md" 'Read the removed lines as closely as the added ones' \
        || missing+=("/review: @security-reviewer, which can't run git, gets the diff's text in its prompt, and reads what the change removed (0118)")
    file_contains_literal "$SKILLS_DIR/review/SKILL.md" 'In the fast and careful lanes, files beyond the ones stated are a **Warning**' && file_contains_literal "$AGENTS_DIR/code-reviewer/agent.md" "files the triage or the commit bodies didn't state are a warning, however small the edit, one in a sensitive area too" \
        || missing+=("/review and @code-reviewer: files beyond the stated ones are a Warning in the careful lane too, in a sensitive area too (0095)")
    file_contains_literal "$SKILLS_DIR/review/SKILL.md" "\`git log --format='%h %s%n%b' <base>..HEAD\` and \`git diff --stat <base>...HEAD\` give" && ! file_contains_literal "$SKILLS_DIR/review/SKILL.md" '`git log --oneline <base>..HEAD`' && file_contains_literal "$AGENTS_DIR/code-reviewer/agent.md" "\`git log --format='%h %s%n%b' <base>..HEAD\`" \
        || missing+=("/review and @code-reviewer: the commits come with their bodies, which carry the fast and careful lanes' Lane, Files, Red, and Green lines (0095)")
    file_contains "$WORKFLOWS_DIR/deep-review.js" "phase: 'Merge'" && file_contains "$WORKFLOWS_DIR/deep-review.js" 'search for its callers \(git grep\)' && ! file_contains "$WORKFLOWS_DIR/deep-review.js" "key: '(conventions|tests-and-evidence)'" \
        || missing+=("/deep-review: findings merge by problem before they're verified, correctness searches for callers, and conventions and tests-and-evidence fold into other dimensions (0114)")
    file_contains_literal "$WORKFLOWS_DIR/deep-review.js" 'log(`Gap in the review — ${gap}`)' && grep -A 2 '^return {$' "$WORKFLOWS_DIR/deep-review.js" | grep -q '^  gaps,$' \
        || missing+=("/deep-review: each reviewer's gaps are logged and come first in the result")
    file_contains "$AGENTS_DIR/code-reviewer/agent.md" '^### Spec compliance and correctness' && file_contains "$AGENTS_DIR/code-reviewer/agent.md" 'Do the callers still work\?' \
        || missing+=("@code-reviewer: its correctness section names the spec check and searches each changed function's callers (0114)")
    file_contains "$HOOKS_DIR/config.sh" '^CAREFUL_GLOBS=' || missing+=("config.sh: CAREFUL_GLOBS")
    grep -q 'careful-paths.sh' "$SETTINGS" || missing+=("settings.json: careful-paths hook")
    file_contains "$HOOKS_DIR/config.sh" '^TRIAGE_FIRST=' || missing+=("config.sh: TRIAGE_FIRST")
    python3 - "$SETTINGS" <<'PY' || missing+=("settings.json: triage-first hook on Edit|Write|MultiEdit and Bash")
import json, sys
pre = json.load(open(sys.argv[1]))["hooks"]["PreToolUse"]
wired = {e["matcher"] for e in pre for h in e["hooks"] if h["command"].endswith("triage-first.sh")}
sys.exit(0 if {"Bash", "Edit|Write|MultiEdit"} <= wired else 1)
PY
    file_contains "$TEMPLATES/spec.md" '· light' || missing+=("spec template: light change request")
    if [ ${#missing[@]} -eq 0 ]; then
        pass "lanes: defined in specs/README.md, decided by /triage, checked by /review, enforced for sensitive paths"
    else
        fail "lanes: missing" "${missing[*]}"
    fi
}

check_practices() {
    local missing=()
    file_contains "$SKILLS_DIR/diagnose/SKILL.md" 'Get a failing signal' || missing+=("/diagnose: failing signal first")
    file_contains "$SKILLS_DIR/diagnose/SKILL.md" 'Rank 3–5 hypotheses' || missing+=("/diagnose: ranked hypotheses")
    file_contains "$SKILLS_DIR/diagnose/SKILL.md" 'DEBUG-' || missing+=("/diagnose: tagged debug logs")
    file_contains "$AGENTS_MD" 'Ask questions in rounds' || missing+=("AGENTS.md: question rounds")
    file_contains "$SKILLS_DIR/write-spec/SKILL.md" 'Ask in rounds' || missing+=("/write-spec: question rounds")
    file_contains "$SKELETON/docs/GLOSSARY.md" '\*\*Avoid:\*\*' || missing+=("GLOSSARY.md: Avoid list")
    file_contains "$SKILLS_DIR/open-pr/body.md" '^## Merge danger' || missing+=("/open-pr body.md: merge danger")
    file_contains "$MODULES_DIR/github/files/.github/pull_request_template.md" '## Merge danger' || missing+=("PR template: merge danger")
    file_contains "$SKELETON/.claude/rules/testing.md" 'Expected values come from outside the code' || missing+=("testing rule: independent expected values")
    file_contains "$SKILLS_DIR/record-decision/SKILL.md" 'hard to reverse' || missing+=("/record-decision: threshold")
    file_contains "$SKILLS_DIR/triage/SKILL.md" 'Declined before' || missing+=("/triage: declined-before check")
    file_contains "$COMMITTED/docs/COST-MODEL.md" '^## Between phases' || missing+=("COST-MODEL.md: between phases")
    file_contains "$SKILLS_DIR/handoff/SKILL.md" 'never a copy' || missing+=("/handoff: pointers, not copies")
    file_contains "$SKILLS_DIR/wrap-up/SKILL.md" 'only when nothing is left' || missing+=("/wrap-up: closes up only when the check finds nothing left (0036)")
    file_contains "$SKILLS_DIR/wrap-up/SKILL.md" '^5\. \*\*Ask once' || missing+=("/wrap-up: one yes for the whole close-up (0036)")
    file_contains "$SKILLS_DIR/wrap-up/SKILL.md" "unless the developer's own word ended the task" || missing+=("/wrap-up: the developer's own word closes up a merged task with nothing left or to choose (0055)")
    file_contains "$SKILLS_DIR/open-pr/sync.md" '^# Sync — bring the base branch in' || missing+=("/open-pr: the sync procedure lives in the skill (0055)")
    file_contains "$SKILLS_DIR/triage/SKILL.md" "fit the session's effort to the lane" || missing+=("/triage: fits the session's effort to the lane (0055, 0123)")
    for file in "$REPO_ROOT"/plugins/adf/skills/*/*.md "$REPO_ROOT"/plugins/adf/hooks/*.sh "$SKELETON/AGENTS.md" "$SKELETON/README.md" "$SKELETON"/.claude/rules/*.md; do
        ! grep -vE '^model: ' "$file" | grep -qiE 'set_session_model|/model (sonnet|opus|haiku|fable)|`(sonnet|opus|fable)`|model: *(<?sonnet|<?opus|<?fable)' || missing+=("${file#"$REPO_ROOT"/}: names or switches the session's model, the developer's choice (0123)")
    done
    for name in context-audit spec-drift; do
        frontmatter "$SKILLS_DIR/$name/SKILL.md" | grep -q '^context: fork$' || missing+=("/$name: runs in a forked subagent (0055)")
    done
    for name in adopt init-project; do
        ! frontmatter "$REPO_ROOT/plugins/adf/skills/$name/SKILL.md" | grep -q '^disable-model-invocation: true$' || missing+=("/$name: Claude can start it from a plain request")
    done
    grep -q 'Use whenever tests come before code' "$REPO_ROOT/plugins/adf/skills/write-tests/SKILL.md" || missing+=("/write-tests: its description keeps its trigger")
    grep -q 'Already initialized?' "$REPO_ROOT/plugins/adf/skills/init-project/SKILL.md" || missing+=("/init-project: an initialized project gets only the edit asked for")
    file_contains "$SKELETON/.claude/rules/git-workflow.md" '/wrap-up' || missing+=("git-workflow rule: after the merge, /wrap-up (0036)")
    for name in stakeholder-update end-user-docs write-docs framework-feedback; do
        file_contains "$SKILLS_DIR/$name/SKILL.md" 'Then run the prose pass|Run the prose pass\*\* on every message' \
            && file_contains "$SKILLS_DIR/$name/SKILL.md" 'docs/PROSE-PATTERNS\.md' \
            || missing+=("/$name: runs the prose pass, docs/PROSE-PATTERNS.md, before the draft is shown (0086)")
    done
    file_contains "$SKILLS_DIR/track-time/SKILL.md" 'time tracking tool is the only record' || missing+=("/track-time: the time tracking tool is the only record (0043)")
    file_contains "$SKILLS_DIR/track-time/SKILL.md" 'names `time-tracking`' || missing+=("/track-time: acts only where the stamp names the time-tracking module (0043)")
    file_contains "$SKILLS_DIR/track-time/SKILL.md" 'whole hours, rounded up' || missing+=("/track-time: numbers in whole hours, rounded up (0043, 0094)")
    file_contains "$SKILLS_DIR/track-time/SKILL.md" 'An activity with no\s*$|evidence isn.t in the draft' || missing+=("/track-time: each off-session activity rests on its evidence (0043)")
    file_contains "$MODULES_DIR/time-tracking/files/docs/TIME-TRACKING.md" '^## Activities' || missing+=("time-tracking module: docs/TIME-TRACKING.md lists the activities (0043)")
    file_contains "$SKILLS_DIR/track-time/SKILL.md" 'One entry per outcome' || missing+=("/track-time: one entry per outcome, not per session or day (0092)")
    file_contains "$SKILLS_DIR/track-time/SKILL.md" 'never a half hour, a decimal, or minutes' || missing+=("/track-time: every time shown or written is whole hours (0092, 0094)")
    file_contains "$SKILLS_DIR/track-time/SKILL.md" 'The unit is one hour, in every project' && ! file_contains "$MODULES_DIR/time-tracking/files/docs/TIME-TRACKING.md" '^- \*\*Unit:\*\*' || missing+=("/track-time: the unit is one hour, not a setting (0094)")
    file_contains "$SKILLS_DIR/track-time/SKILL.md" 'Set the midpoint' || missing+=("/track-time: a midpoint between the AI-assisted time and the manual estimate, set by activity (0092)")
    file_contains "$MODULES_DIR/time-tracking/files/docs/TIME-TRACKING.md" '\| Activity \| Evidence it looks for \| Midpoint \|' || missing+=("time-tracking module: § Activities says where each activity's midpoint sits (0092)")
    file_contains "$SKILLS_DIR/wrap-up/modules.md" 'names the `time-tracking` module, ask whether to log' || missing+=("/wrap-up: asks to log the time before the close-up, only with the time-tracking module (0043, 0061)")
    file_contains "$SKILLS_DIR/wrap-up/SKILL.md" 'the follow-ups start before it' || missing+=("/wrap-up: starts the follow-ups before the worktree is removed (0061)")
    file_contains "$SKILLS_DIR/write-plan/SKILL.md" 'Never start another' || missing+=("/write-plan: the phases after the gate stay in this session (0062)")
    file_contains "$SKILLS_DIR/write-plan/SKILL.md" "Don't wait for a command, a compaction, or a model" || missing+=("/write-plan: goes on after the approval, with no stop for a compaction or a model switch (0097)")
    file_contains "$SKILLS_DIR/write-plan/SKILL.md" '/compact Keep the lane, the spec folder' || missing+=("/write-plan: the gate offers the compaction before approving (0097)")
    ! file_contains "$SKILLS_DIR/implement/SKILL.md" 'send this command again' || missing+=("/implement: never stops for a model switch (0097)")
    file_contains "$SKILLS_DIR/implement/SKILL.md" 'One run, from the approval to a pull request ready for review' || missing+=("/implement: the approval authorizes the run to a ready pull request, with no check-ins (0097)")
    file_contains "$SKELETON/AGENTS.md" 'the approval authorizes steps 4–7' || missing+=("AGENTS.md: the approval gate authorizes the rest of the full lane (0097)")
    file_contains "$SKILLS_DIR/open-pr/SKILL.md" 'go on to ready with no stop but for a decision' || missing+=("/open-pr: the end of the run the approval authorized (0097)")
    python3 -c 'import json,sys; sys.exit("autoCompactWindow" in json.load(open(sys.argv[1])))' "$SETTINGS" || missing+=("settings.json: sets no autoCompactWindow, so the developer's /autocompact holds (0104)")
    file_contains "$SKILLS_DIR/write-plan/SKILL.md" 'When the compaction can.t pay back' || missing+=("/write-plan: leaves the compaction out when it can't pay back (0062, 0097, 0123)")
    file_contains "$REPO_ROOT/plugins/adf/docs/COST-MODEL.md" '^\*\*A phase never moves to another session\*\*' || missing+=("COST-MODEL.md: a phase never moves to another session (0062)")
    file_contains "$SKILLS_DIR/triage/SKILL.md" 'refuses a session.s change to itself' || missing+=("/triage: names the effort menu where the desktop app refuses the change (0062)")
    for file in "$REPO_ROOT"/plugins/adf/skills/*/SKILL.md "$REPO_ROOT"/plugins/adf/docs/*.md "$SKELETON/AGENTS.md" "$SKELETON/.claude/rules/claude-code.md" "$REPO_ROOT/README.md"; do
        ! grep -qiE 'fresh `?sonnet`? session|fresh session (on|after|from)' "$file" || missing+=("${file#"$REPO_ROOT"/}: no fresh session for a task's next phase (0062)")
    done
    file_contains "$SKILLS_DIR/end-user-docs/SKILL.md" 'names `end-user-docs`' || missing+=("/end-user-docs: acts only where the stamp names the end-user-docs module (0048)")
    file_contains "$SKILLS_DIR/end-user-docs/SKILL.md" 'The doc tool is their only home' || missing+=("/end-user-docs: the doc tool is the end-user docs' only home (0048)")
    # Where the pages live is asked when the module is added; a guide is a page, never a doc of its own (0122).
    file_contains "$SKILLS_DIR/end-user-docs/SKILL.md" 'A guide is a page, never a doc of its own' && file_contains "$SKILLS_DIR/end-user-docs/settings.md" 'Create a doc only when the developer names it' \
        || missing+=("/end-user-docs: a guide is a page of the end-user doc; a new doc only when the developer names it (0122)")
    for f in adopt/modules.md upgrade/SKILL.md; do
        file_contains "$REPO_ROOT/plugins/adf/skills/$f" 'end-user-docs/settings\.md' || missing+=("/adf:${f%%/*}: asks where the end-user pages live when it adds the module (0122)")
    done
    file_contains "$SKILLS_DIR/write-spec/SKILL.md" 'an empty setting is a question, never a reason for Not applicable' || missing+=("/write-spec: empty end-user-docs settings are a question, not Not applicable (0122)")
    file_contains "$SKILLS_DIR/end-user-docs/SKILL.md" 'Read the live page first' || missing+=("/end-user-docs: reads the live page before replacing it (0048)")
    file_contains "$SKILLS_DIR/stakeholder-update/SKILL.md" 'the published end-user page' || missing+=("/stakeholder-update: the delivered update links the published end-user page (0048, 0053)")
    file_contains "$MODULES_DIR/end-user-docs/files/docs/END-USER-DOCS.md" '^## Page structure' || missing+=("end-user-docs module: docs/END-USER-DOCS.md has the page structure (0048)")
    file_contains "$TEMPLATES/spec.md" '^### End-user docs' || missing+=("spec template: Documentation › End-user docs (0048)")
    file_contains "$SKILLS_DIR/wrap-up/modules.md" '`end-user-docs` module, the pull request merged' || missing+=("/wrap-up: offers to publish end-user docs only with the end-user-docs module (0048)")
    file_contains "$SKILLS_DIR/stakeholder-update/SKILL.md" 'The started and delivered updates post on their own' || missing+=("/stakeholder-update: updates that inform post on their own; a message that asks the requester for something is a draft (0073, 0100)")
    # The review update waits for the developer's review; a visible change's carries screenshots (0110).
    file_contains "$SKILLS_DIR/stakeholder-update/SKILL.md" 'The review update posts on the' || missing+=("/stakeholder-update: the review update posts on the developer's word (0110)")
    file_contains "$SKILLS_DIR/stakeholder-update/review.md" '^## When it goes out' && file_contains "$SKILLS_DIR/stakeholder-update/review.md" 'Post it on the developer.s word' \
        || missing+=("/stakeholder-update review.md: drafted at ready, posted on the developer's word (0110)")
    file_contains "$SKILLS_DIR/open-pr/tracker.md" 'Draft it now, and post it on the developer.s word' || missing+=("/open-pr tracker.md: drafts the review update for the developer's word (0110)")
    file_contains "$SKILLS_DIR/stakeholder-update/screenshots.md" 'The review update of a change people see' && file_contains "$SKILLS_DIR/stakeholder-update/screenshots.md" 'Neither shows the change' \
        || missing+=("/stakeholder-update screenshots.md: a visible change's review update carries screenshots, taken locally when the preview can't show it (0110)")
    file_contains "$SKILLS_DIR/write-plan/SKILL.md" 'A change request.s gate drafts one only when' || missing+=("/write-plan: a change request's gate drafts a planned update only when it changes what was told (0110)")
    ! grep -rqE 'gh pr comment|glab mr note' "$SKILLS_DIR/stakeholder-update" || missing+=("/stakeholder-update: posts nothing on the pull request (0053)")
    # Once the pull request is ready, each later push gets one comment for the team (0112).
    file_contains "$SKILLS_DIR/open-pr/refresh.md" 'Already ready\? Say what the push changed, in one comment' && file_contains "$SKILLS_DIR/open-pr/refresh.md" 'A draft gets none' \
        || missing+=("/open-pr refresh.md: a comment for each push once it's ready, none on a draft (0112)")
    file_contains "$SKILLS_DIR/open-pr/gitlab.md" 'Comment on what a push changed' || missing+=("/open-pr gitlab.md: the comment's glab command (0112)")
    file_contains "$REPO_ROOT/skeleton/.claude/rules/git-workflow.md" 'each later push gets one comment there' && file_contains "$AGENTS_MD" 'a comment on later pushes' \
        || missing+=("git-workflow.md and AGENTS.md: the comment after a push is the agent's; any other waits for a human (0112)")
    file_contains "$SKILLS_DIR/stakeholder-update/screenshots.md" '\[Screenshot N: <what it shows>\]' || missing+=("/stakeholder-update: a placeholder where an image the tracker can't inline goes (0053)")
    file_contains "$SKILLS_DIR/stakeholder-update/screenshots.md" 'Never upload the images to the task' || missing+=("/stakeholder-update: never attaches images to the task to embed them (0053)")
    file_contains "$SKILLS_DIR/stakeholder-update/screenshots.md" 'accept or decline cookies' || missing+=("/stakeholder-update: hides consent banners, never accepts or declines cookies (0053)")
    file_contains "$SKILLS_DIR/stakeholder-update/SKILL.md" 'Read it back' || missing+=("/stakeholder-update: reads a posted comment back (0053)")
    file_contains "$SKELETON/docs/TRACKER-INTEGRATION.md" '\*\*Stable preview address:\*\*' || missing+=("TRACKER-INTEGRATION.md: the stable preview address (0053)")
    file_contains "$SKILLS_DIR/triage/SKILL.md" 'can be read more than one way' || missing+=("/triage: a stakeholder reply open to more than one reading is confirmed first (0053)")
    file_contains "$SKILLS_DIR/stakeholder-update/SKILL.md" '^## Moments' || missing+=("/stakeholder-update: four moments — started, planned, in review, delivered (0053, 0100)")
    file_contains "$SKILLS_DIR/triage/SKILL.md" 'gets its started update' || missing+=("/triage: a tracker task gets its started update (0053, 0100)")
    # Stakeholder updates at triage and the gate, each adding only what's new, for the followers (0100).
    file_contains "$SKILLS_DIR/triage/SKILL.md" 'posted on its own, for the task.s followers' || missing+=("/triage: the started update posts on its own, for the task's followers (0100)")
    file_contains "$SKILLS_DIR/stakeholder-update/started.md" '\*\*The full lane:\*\* leave the solution out' || missing+=("/stakeholder-update started.md: the full lane's solution waits for the planned update (0100)")
    file_contains "$SKILLS_DIR/stakeholder-update/SKILL.md" '\*\*The planned update\*\* is a draft in `/(adf:)?write-plan`.s gate message' || missing+=("/stakeholder-update: the planned update is approved at the gate (0100)")
    [ -f "$SKILLS_DIR/stakeholder-update/planned.md" ] || missing+=("/stakeholder-update: planned.md, the planned update's template (0100)")
    file_contains "$SKILLS_DIR/write-plan/SKILL.md" 'Stakeholder update\*\* — for a tracker task, the planned update.s draft' || missing+=("/write-plan: the gate shows the planned update's draft (0100)")
    file_contains "$SKILLS_DIR/write-plan/SKILL.md" 'post the planned update on the tracker task' || missing+=("/write-plan: the approval posts the planned update (0100)")
    file_contains "$SKILLS_DIR/stakeholder-update/SKILL.md" '\*\*Each update adds only what.s new\.\*\*' || missing+=("/stakeholder-update: each update adds only what's new (0100)")
    file_contains "$SKILLS_DIR/stakeholder-update/SKILL.md" 'with "Hi all", and name no one' || missing+=("/stakeholder-update: updates are for the task's followers, by no name (0100)")
    ! grep -rqF '<names>' "$SKILLS_DIR/stakeholder-update" || missing+=("/stakeholder-update: no template greets by name (0100)")
    file_contains "$SKELETON/AGENTS.md" 'each adding only what.s new' || missing+=("AGENTS.md: each stakeholder update adds only what's new, for the followers (0100)")
    file_contains "$SKELETON/docs/TRACKER-INTEGRATION.md" '\*\*Planned\*\* — the full lane.s plan is approved' || missing+=("TRACKER-INTEGRATION.md: the planned moment (0100)")
    # The upgrade asks about the permission changes in its first round (0046).
    file_contains "$REPO_ROOT/plugins/adf/skills/upgrade/SKILL.md" '\*\*Permission changes\*\* with them, in plain words' || missing+=("/upgrade: the first round shows the permission changes (0046)")
    file_contains "$REPO_ROOT/plugins/adf/skills/upgrade/SKILL.md" 'every permission change approved at step 3' || missing+=("/upgrade: no second stop when nothing is left to approve (0046)")
    file_contains "$REPO_ROOT/plugins/adf/skills/upgrade/manual.md" 'Read the permission changes before anything runs' || missing+=("/upgrade manual.md: the permission changes are approved before Step 5 (0046)")
    # The task read again after an hour, screenshots when needed, description sections (0101).
    file_contains "$SKELETON/docs/TRACKER-INTEGRATION.md" '\*\*Read the task again at each checkpoint, once an hour has passed since the last read\*\*' || missing+=("TRACKER-INTEGRATION.md: checkpoints read the task again once an hour has passed (0101)")
    file_contains "$SKELETON/docs/TRACKER-INTEGRATION.md" '\*\*Read again after:\*\*' || missing+=("TRACKER-INTEGRATION.md: the Read again after setting (0101)")
    file_contains "$SKELETON/docs/TRACKER-INTEGRATION.md" '\*\*Description sections:\*\* \[the sections the agent keeps' || missing+=("TRACKER-INTEGRATION.md: the Description sections setting (0101)")
    file_contains "$SKILLS_DIR/triage/SKILL.md" 'Give the read.s time \(`date`\)' || missing+=("/triage: the read reports its time (0101)")
    file_contains "$SKILLS_DIR/write-plan/SKILL.md" 'for a tracker task, nothing on it that the spec misses' || missing+=("/write-plan: the task is read again before the gate (0101)")
    file_contains "$SKILLS_DIR/open-pr/SKILL.md" 'nothing new on the tracker task changes what was agreed' || missing+=("/open-pr: the task is read again before ready (0101)")
    file_contains "$SKILLS_DIR/stakeholder-update/SKILL.md" 'again once an hour has passed since the last read' || missing+=("/stakeholder-update: the task is read again once an hour has passed (0101)")
    file_contains "$SKILLS_DIR/stakeholder-update/screenshots.md" '^## When they.re needed' || missing+=("/stakeholder-update screenshots.md: when a screenshot is needed (0101)")
    file_contains "$SKILLS_DIR/stakeholder-update/screenshots.md" '\*\*Around three to an update\.\*\*' || missing+=("/stakeholder-update screenshots.md: around three to an update (0101)")
    file_contains "$SKILLS_DIR/stakeholder-update/SKILL.md" 'base directory>/description\.md' || missing+=("/stakeholder-update: reads description.md for the description sections (0101)")
    file_contains "$SKILLS_DIR/stakeholder-update/description.md" 'Read the description right before each edit' || missing+=("/stakeholder-update description.md: every edit reads the description right before (0101)")
    file_contains "$SKILLS_DIR/stakeholder-update/description.md" 'The requester.s text stays as it is' || missing+=("/stakeholder-update description.md: the requester's text stays as it is (0101)")
    file_contains "$SKILLS_DIR/open-pr/SKILL.md" '\*\*The review update\*\* \(`/(adf:)?stakeholder-update review`\)' || missing+=("/open-pr: posts the review update once the pull request is ready (0053, 0073)")
    file_contains "$SKILLS_DIR/stakeholder-update/SKILL.md" '^## Status moves' || missing+=("/stakeholder-update: the task's status moves on its own at each moment (0059)")
    file_contains "$SKILLS_DIR/wrap-up/SKILL.md" 'maps to `delivered`' || missing+=("/wrap-up: the task moves to delivered once live (0059, 0073)")
    file_contains "$AGENTS_MD" 'its status moves on your own' && ! file_contains "$AGENTS_MD" 'before changing task state' || missing+=("AGENTS.md: the status moves on its own; messages still need a yes (0059)")
    for name in triage open-pr wrap-up; do
        file_contains "$SKILLS_DIR/$name/SKILL.md" 'no skill to load' && file_contains "$SKILLS_DIR/$name/SKILL.md" 'forward only; the status alone' \
            || missing+=("/$name: moves the task's status in a step of its own, by the rules (0063)")
        ! file_contains "$SKILLS_DIR/$name/SKILL.md" 'stakeholder-update status' || missing+=("/$name: loads /stakeholder-update only to draft a message, never for a status move (0063)")
    done
    file_contains "$SKELETON/docs/TRACKER-INTEGRATION.md" '\*\*Status at each moment:\*\*' || missing+=("TRACKER-INTEGRATION.md: the task status for each moment (0053)")
    file_contains "$SKELETON/docs/TRACKER-INTEGRATION.md" "Write only through the project's tracker tool" || missing+=("TRACKER-INTEGRATION.md: writes go through the project's server, never a host connector (0064)")
    file_contains "$SKELETON/docs/TRACKER-INTEGRATION.md" '\*\*Editing posted text:\*\*' || missing+=("TRACKER-INTEGRATION.md: what an edit to posted text keeps (0064)")
    file_contains "$SKILLS_DIR/stakeholder-update/SKILL.md" 'say which account will post' || missing+=("/stakeholder-update: says which account will post before the first post (0064)")
    file_contains "$SKILLS_DIR/stakeholder-update/SKILL.md" 'the developer edits the comment in the tracker' || missing+=("/stakeholder-update: a correction an edit would damage is the developer's (0064)")
    file_contains "$AGENTS_MD" 'never the merged branch' || missing+=("AGENTS.md: a change request after the merge gets a fresh branch (0065)")
    file_contains "$AGENTS_MD" 'or another protected branch' || missing+=("AGENTS.md: no commit on any protected branch (0065)")
    file_contains "$AGENTS_MD" 'Never do silently' || missing+=("AGENTS.md: no irreversible change or skipped step done silently (0065)")
    file_contains "$SKILLS_DIR/implement/SKILL.md" '^## When reality departs from the plan' || missing+=("/implement: what a plan that meets reality needs, which AGENTS.md points to (0065)")
    file_contains "$SKILLS_DIR/write-plan/SKILL.md" 'A diff a teammate could merge without new docs has none' || missing+=("/write-plan: no docs for a diff that needs none (0065)")
    file_contains "$AGENTS_MD" 'Local check before the pull request' || missing+=("AGENTS.md: the agent's local check before the pull request (0022, 0045)")
    file_contains "$AGENTS_MD" 'never push to check it on the preview instead' || missing+=("AGENTS.md: a change that can't run locally isn't pushed (0045)")
    file_contains "$AGENTS_MD" 'Then on the preview' || missing+=("AGENTS.md: the agent checks locally first, then on the preview (0039)")
    file_contains "$AGENTS_MD" 'Tell the developer where to test it' || missing+=("AGENTS.md: the developer gets the local and preview URLs (0045)")
    file_contains "$AGENTS_MD" '^- Preview: ' || missing+=("AGENTS.md: Quick reference says where previews deploy (0039)")
    file_contains "$SKILLS_DIR/open-pr/SKILL.md" 'Check the preview' || missing+=("/open-pr: checks the preview once it deploys, read-only (0039)")
    file_contains "$SKILLS_DIR/open-pr/SKILL.md" "Close with their next step, once" || missing+=("/open-pr: the report names the developer's next step once, with no reminders (0039, 0047)")
    file_contains "$AGENTS_MD" "Don't remind them or offer to merge it" || missing+=("AGENTS.md: no nudges to review or merge (0039, 0070, 0072)")
    file_contains "$SKELETON/.claude/rules/git-workflow.md" 'follows `AGENTS.md` § Delivery rules' || missing+=("git-workflow rule: the work branch's pull request follows AGENTS.md § Delivery rules, not a copy of them (0065)")
    file_contains "$AGENTS_MD" 'Mark it ready yourself' || missing+=("AGENTS.md: the agent marks its pull request ready once its tests pass (0070)")
    file_contains "$SKILLS_DIR/open-pr/SKILL.md" 'only a shared service has' || missing+=("/open-pr: a criterion only a shared service has is walked on the preview (0070)")
    file_contains "$AGENTS_MD" "End every turn with what's next" || missing+=("AGENTS.md: every turn ends with who acts next (0047)")
    file_contains "$AGENTS_MD" "the team's standing go-ahead: never ask for them" || missing+=("AGENTS.md: commits, the push, and the draft need no yes, in every lane (0049)")
    file_contains "$SKILLS_DIR/open-pr/SKILL.md" "Careful lane: no stop before the push" || missing+=("/open-pr: the careful lane pushes without a yes (0049)")
    file_contains "$SKELETON/.claude/rules/claude-code.md" "desktop app's next-step box" || missing+=("claude-code rule: no asking for commits, the push, or the draft (0049)")
    file_contains "$SKILLS_DIR/wrap-up/SKILL.md" "answer delivered" || missing+=("/wrap-up: an answer delivered closes up (0047)")
    file_contains "$SKILLS_DIR/wrap-up/SKILL.md" "origin's stays" || missing+=("/wrap-up: an abandoned task keeps its branch on origin (0047)")
    file_contains "$SKILLS_DIR/wrap-up/SKILL.md" "\*\*on hold\*\* isn't ending" || missing+=("/wrap-up: a task on hold isn't closed up (0047)")
    file_contains "$SKILLS_DIR/wrap-up/SKILL.md" "Close it up as an answer, from here" || missing+=("/wrap-up: a session in the main checkout closes up as an answer (0081)")
    file_contains "$SKILLS_DIR/wrap-up/SKILL.md" "switch it, pull it, or delete it, here or on origin" || missing+=("/wrap-up: the main checkout's branch is never switched, pulled, or deleted (0081)")
    file_contains "$SKILLS_DIR/wrap-up/SKILL.md" "Only what this session made counts" || missing+=("/wrap-up: in the shared main checkout, only what this session made counts as left over (0081)")
    grep -q 'pr-state.sh' "$SETTINGS" || missing+=("settings.json: pr-state hook (0047)")
    file_contains "$HOOKS_DIR/config.sh" '^PR_STATE=' || missing+=("config.sh: PR_STATE (0047)")
    grep -q '"asyncRewake": true' "$SETTINGS" || missing+=("settings.json: the pr-state hook's idle watch at Stop (0087)")
    file_contains "$HOOKS_DIR/config.sh" '^PR_WATCH_HOURS=' || missing+=("config.sh: PR_WATCH_HOURS (0087)")
    grep -q 'session-title.sh' "$SETTINGS" || missing+=("settings.json: session-title hook")
    file_contains "$HOOKS_DIR/config.sh" '^SESSION_TITLE=' || missing+=("config.sh: SESSION_TITLE")
    file_contains "$SKILLS_DIR/triage/SKILL.md" 'session-title hook does' || missing+=("/triage: in a terminal, the session-title hook names the session")
    file_contains "$SKILLS_DIR/open-pr/SKILL.md" 'the \*\*local check\*\*.*the gate for the push' || missing+=("/open-pr: stops without the agent's own local check (0022, 0045)")
    file_contains "$SKILLS_DIR/open-pr/SKILL.md" 'Report — once, after the preview walk' || missing+=("/open-pr: one report, after the preview walk (0045)")
    file_contains "$SKILLS_DIR/open-pr/SKILL.md" 'Once it.s ready, stop the local environment you started' || missing+=("/open-pr: stops the local environment once the pull request is ready (0071)")
    file_contains "$SKILLS_DIR/open-pr/SKILL.md" 'Never `make down`, `make reset`' || missing+=("/open-pr: the stop never downs, kills, or removes (0071)")
    file_contains "$AGENTS_MD" 'Agents implement and review; humans decide' || missing+=("AGENTS.md: agents implement and review; humans decide (0072)")
    file_contains "$SKILLS_DIR/open-pr/SKILL.md" 'Run `/(adf:)?review`, in every lane' || missing+=("/open-pr: /adf:review before the push, in every lane (0072)")
    file_contains "$SKILLS_DIR/open-pr/SKILL.md" 'Then request the reviewers' || missing+=("/open-pr: requests the project's reviewers once ready (0072)")
    file_contains "$SKILLS_DIR/open-pr/preview.md" 'Then \*\*review\*\* what a person sees' || missing+=("/open-pr: reviews what a person sees on the preview (0072)")
    file_contains "$SKELETON/CONTRIBUTING.md" '^- \*\*Reviewers:\*\*' || missing+=("CONTRIBUTING.md: the Reviewers line (0072)")
    file_contains "$HOOKS_DIR/guard-git.sh" 'glab mr create' || missing+=("guard-git.sh: a GitLab merge request opens only as a draft (0072)")
    # The ticket is for stakeholders, the pull request for the developer (0073).
    file_contains "$AGENTS_MD" 'The ticket is for business communication with stakeholders' || missing+=("AGENTS.md: the ticket for stakeholders, the pull request for the developer (0073)")
    file_contains "$SKILLS_DIR/stakeholder-update/SKILL.md" '^## Live' || missing+=("/stakeholder-update: delivered means live (0073)")
    file_contains "$SKILLS_DIR/stakeholder-update/SKILL.md" 'Between review and delivered, the task is the developer' || missing+=("/stakeholder-update: the statuses between review and delivered are the developer's (0073)")
    file_contains "$SKILLS_DIR/stakeholder-update/SKILL.md" 'second message' || missing+=("/stakeholder-update: questions for the requester are a second message, a draft (0073)")
    file_contains "$SKILLS_DIR/stakeholder-update/status.md" 'Delivered means live' || missing+=("/stakeholder-update status.md: delivered only once live (0073)")
    file_contains "$SKILLS_DIR/stakeholder-update/status.md" 'never create one' || missing+=("/stakeholder-update status.md: a missing label is a question (0073)")
    file_contains "$SKILLS_DIR/stakeholder-update/review.md" 'For reference, the change is in this' || missing+=("/stakeholder-update review.md: the pull request, for reference (0073)")
    # A task delivered in parts: the list in each spec, an update as each goes live, delivered with the last (0121).
    file_contains "$REPO_ROOT/skeleton/specs/_templates/spec.md" '^parts: \[\]' && file_contains "$REPO_ROOT/skeleton/specs/README.md" '\*\*A task delivered in parts\*\*' \
        || missing+=("specs: the template has \`parts:\` and the README says how a task delivered in parts is listed (0121)")
    file_contains "$SKILLS_DIR/write-spec/SKILL.md" 'every part in `parts:`' || missing+=("/write-spec: lists the parts of a task delivered in parts (0121)")
    file_contains "$SKILLS_DIR/stakeholder-update/delivered.md" '^## One part of the task' && file_contains "$SKILLS_DIR/stakeholder-update/SKILL.md" 'delivered once every part' \
        || missing+=("/stakeholder-update: a part that goes live gets its own update, and the task is delivered with the last one (0121)")
    file_contains "$SKILLS_DIR/wrap-up/SKILL.md" 'while another part of the task isn' || missing+=("/wrap-up: one part live posts its update and leaves the status (0121)")
    file_contains "$SKILLS_DIR/end-user-docs/SKILL.md" 'waits until every part it describes is live' || missing+=("/end-user-docs: a page is published once every part it describes is live (0121)")
    file_contains "$SKILLS_DIR/stakeholder-update/guide.md" 'Usage guide \(draft\)' || missing+=("/stakeholder-update guide.md: the usage guide's draft on the task (0073)")
    file_contains "$SKILLS_DIR/open-pr/SKILL.md" 'Write the review instructions first' || missing+=("/open-pr: the review instructions go in the description before ready (0073)")
    file_contains "$SKILLS_DIR/open-pr/body.md" '^## How to review and test' || missing+=("/open-pr body.md: the description's How to review and test section (0073)")
    file_contains "$SKILLS_DIR/open-pr/SKILL.md" '`Refs #N`, never `Closes`' || missing+=("/open-pr: a requester's issue is referenced, never closed by the merge (0073)")
    file_contains "$SKILLS_DIR/wrap-up/SKILL.md" 'Merged, not live yet' || missing+=("/wrap-up: merged but not live posts nothing and moves nothing (0073)")
    for name in triage open-pr wrap-up; do
        file_contains "$SKILLS_DIR/$name/SKILL.md" 'assigned to them or not' || missing+=("/$name: the session's own task needs no assignment check (0073)")
    done
    file_contains "$SKILLS_DIR/write-spec/SKILL.md" 'The usage guide is written now' || missing+=("/write-spec: the usage guide is written with the spec (0073)")
    file_contains "$SKELETON/specs/_templates/spec.md" '^### Usage guide' || missing+=("spec template: Documentation › Usage guide (0073)")
    file_contains "$REPO_ROOT/plugins/adf/docs/SPEC-MODEL.md" 'Documentation › Usage guide' || missing+=("SPEC-MODEL.md: Documentation › Usage guide (0073)")
    file_contains "$MODULES_DIR/github/files/.github/pull_request_template.md" '^## How to review and test' || missing+=("pull request template: How to review and test (0073)")
    for setting in 'Updates post' 'Live when' 'Usage guide'; do
        file_contains "$SKELETON/docs/TRACKER-INTEGRATION.md" "^- \*\*$setting:\*\*" || missing+=("TRACKER-INTEGRATION.md: the $setting setting (0073)")
    done
    file_contains "$SKELETON/docs/TRACKER-INTEGRATION.md" '^## Issues as the tracker' || missing+=("TRACKER-INTEGRATION.md: issues as the tracker (0073)")
    # Every tracker action has its gh and glab command (0073).
    for action in 'gh issue view' 'glab issue view' 'gh issue edit' 'glab issue update' 'gh issue comment' 'glab issue note' 'gh issue close' 'glab issue close' 'Refs #<n>' 'Related to #<n>'; do
        grep -qF -- "$action" "$SKELETON/docs/TRACKER-INTEGRATION.md" 2>/dev/null || missing+=("TRACKER-INTEGRATION.md § Issues as the tracker: no \`$action\` (0073)")
    done
    # Every host action /open-pr takes has its glab command (0072).
    for action in 'glab mr create --draft' 'glab ci status --wait' 'glab mr view <n> --output json' \
                  'glab mr update <n> --description-file' 'glab mr update <n> --ready' \
                  'glab mr update <n> --reviewer +' '/request_review'; do
        grep -qF -- "$action" "$SKILLS_DIR/open-pr/gitlab.md" 2>/dev/null || missing+=("/open-pr gitlab.md: no \`$action\` (0072)")
    done
    file_contains "$HOOKS_DIR/guard-git.sh" 'check_pr_create' || missing+=("guard-git.sh: a pull request opens only as a draft (0022)")
    file_contains "$SKELETON/.claude/rules/git-workflow.md" 'opened after the local check' || missing+=("git-workflow rule: a pull request opens after the local check (0022)")
    file_contains "$HOOKS_DIR/session-context.sh" ', so it lacks ' || missing+=("session-context.sh: Claude Code's own worktrees are workers, told what they lack (0015)")
    [ -f "$MODULES_DIR/parallel-agents/files/.worktreeinclude" ] || missing+=("parallel-agents: .worktreeinclude")
    file_contains "$SKILLS_DIR/dispatch/SKILL.md" 'worktree-new.sh <type>/<slug> --no-start' || missing+=("/dispatch: creates the task's worktree with the scripts (0021)")
    file_contains "$SKILLS_DIR/dispatch/SKILL.md" 'Move this session into it' || missing+=("/dispatch: moves this session into the task's worktree (0042)")
    file_contains "$SKILLS_DIR/dispatch/SKILL.md" '^1\. \*\*After the triage,\*\*' || missing+=("/dispatch: the move comes after triage, which names the branch (0042)")
    file_contains "$SKILLS_DIR/dispatch/SKILL.md" 'An answer that only reads' || missing+=("/dispatch: an answer that only reads needs no worktree (0042)")
    file_contains "$SKILLS_DIR/dispatch/SKILL.md" '^### A new session' || missing+=("/dispatch: another task gets a new session (0042)")
    file_contains "$SKILLS_DIR/dispatch/SKILL.md" "never rename its generated branch" || missing+=("/dispatch: a session in the app's worktree moves to the task's, never renaming its branch (0040)")
    file_contains "$HOOKS_DIR/session-context.sh" 'started in Claude Code.s own worktree' || missing+=("session-context.sh: a session in the app's worktree is sent to the task's worktree under .claude/worktrees/ (0040, 0083)")
    file_contains "$SKILLS_DIR/dispatch/SKILL.md" 'task.s title' || missing+=("/dispatch: the chip's title is the task's, without the branch (0021, amended)")
    file_contains "$HOOKS_DIR/session-context.sh" 'Triage the task first' || missing+=("session-context.sh: in the main checkout, triage first, then the task's worktree (0042)")
    file_contains "$SKILLS_DIR/triage/SKILL.md" 'the task gets its own worktree first' || missing+=("/triage: with the module, a change moves to its own worktree right after the triage (0042)")
    file_contains "$SKILLS_DIR/dispatch/SKILL.md" 'worktree.conf` in this' || missing+=("/dispatch: stops without the module's settings, since the plugin carries it (0020, 0027)")
    file_contains_literal "$HOOKS_DIR/protect-hub.sh" 'worktree_settings "$root" >/dev/null || exit 0' || missing+=("protect-hub.sh: the module's settings show it's installed, in either install (0027)")
    file_contains "$REPO_ROOT/plugins/adf/.generated" '^bin$' || missing+=("the plugin carries the worktree scripts as commands (0027)")
    [ -f "$REPO_ROOT/plugins/adf/skills/dispatch/SKILL.md" ] || missing+=("the plugin carries /dispatch (0020)")
    file_contains "$MODULES_DIR/parallel-agents/files/ops/agent/worktree.conf" '^PORT_SLOTS=0 ' || missing+=("worktree.conf: ports off by default")
    file_contains "$AGENTS_MD" 'write or update the test that asserts the new behavior and watch it fail' || missing+=("AGENTS.md: the fast lane is test-first")
    file_contains "$SKELETON/.claude/rules/testing.md" '^## Red, then green — every change, in every lane' || missing+=("testing rule: red then green in every lane")
    grep -q 'protect-hub.sh' "$SETTINGS" || missing+=("settings.json: protect-hub hook")
    file_contains "$HOOKS_DIR/config.sh" '^HUB_READONLY=' || missing+=("config.sh: HUB_READONLY")
    grep -q 'approve-worktree-move.sh' "$SETTINGS" || missing+=("settings.json: approve-worktree-move hook (0035)")
    file_contains "$HOOKS_DIR/config.sh" '^APPROVE_WORKTREE_MOVE=' || missing+=("config.sh: APPROVE_WORKTREE_MOVE (0035)")
    # The app refuses change_directory from its own worktree: the session moves with EnterWorktree (0085).
    grep -q '"matcher": "EnterWorktree|mcp__ccd_directory__change_directory"' "$SETTINGS" || missing+=("settings.json: approve-worktree-move answers EnterWorktree too (0085)")
    file_contains "$SKILLS_DIR/dispatch/SKILL.md" 'Move this session into it\*\* with `EnterWorktree`' || missing+=("/dispatch: the session moves with EnterWorktree, in the desktop app too (0085)")
    file_contains "$SKILLS_DIR/wrap-up/SKILL.md" '`ExitWorktree` with `keep`' || missing+=("/wrap-up: a session that entered its worktree leaves it before the main checkout's git steps (0085)")
    # Closing up another task from a worktree the session entered: it leaves that worktree first, and isn't archived (#227).
    file_contains "$SKILLS_DIR/wrap-up/SKILL.md" "Another task's:" && file_contains "$SKILLS_DIR/wrap-up/SKILL.md" 'another-task\.md` before step 2' \
        || missing+=("/wrap-up: step 1 sends a close-up of another task to another-task.md before any read (#227)")
    file_contains "$SKILLS_DIR/wrap-up/another-task.md" '`ExitWorktree` with `keep` before any git command' && file_contains "$SKILLS_DIR/wrap-up/another-task.md" 'Step 6\.6, the archive:\*\* skip it' \
        || missing+=("/wrap-up another-task.md: leaves the entered worktree first, and doesn't archive this session (#227)")
    # A status-only tracker update needs no prompt (0076): the hook, its settings, and the rule that keeps the call status-only.
    grep -q 'approve-status-move.sh' "$SETTINGS" || missing+=("settings.json: approve-status-move hook (0076)")
    file_contains "$HOOKS_DIR/config.sh" '^APPROVE_STATUS_MOVE=""' || missing+=("config.sh: APPROVE_STATUS_MOVE, empty in the skeleton (0076)")
    file_contains "$HOOKS_DIR/config.sh" '^STATUS_MOVE_FIELDS=' || missing+=("config.sh: STATUS_MOVE_FIELDS (0076)")
    file_contains "$SKILLS_DIR/stakeholder-update/status.md" 'Send the status alone' || missing+=("/stakeholder-update status.md: the status goes alone, in a call of its own (0076)")
    file_contains "$MODULES_DIR/clickup/MODULE.md" 'APPROVE_STATUS_MOVE="mcp__clickup__clickup_update_task"' || missing+=("clickup module: names its status tool for APPROVE_STATUS_MOVE (0076)")
    file_contains "$REPO_ROOT/plugins/adf/skills/upgrade/SKILL.md" "Offer the modules the project doesn't have" || missing+=("/upgrade: offers missing modules")
    file_contains_literal "$REPO_ROOT/plugins/adf/skills/upgrade/SKILL.md" "**Offer the connections the project doesn't have**" || missing+=("/upgrade: offers the connections a release adds (0023)")
    file_contains "$REPO_ROOT/plugins/adf/skills/adopt/new-project.md" '^# Adopting into a new project' || missing+=("/adopt: new-project mode")
    file_contains "$REPO_ROOT/plugins/adf/skills/upgrade/SKILL.md" "don't follow into the worktree" || missing+=("/upgrade: carries uncommitted changes into the hub's worktree")
    file_contains "$REPO_ROOT/plugins/adf/skills/adopt/SKILL.md" 'Ask how to install' || missing+=("/adopt: committed or packaged (0016)")
    file_contains "$REPO_ROOT/plugins/adf/skills/adopt/SKILL.md" 'Packaged\*\* — the default' || missing+=("/adopt: packaged is the default (0018)")
    file_contains "$REPO_ROOT/plugins/adf/skills/adopt/SKILL.md" 'Adopt from a release' || missing+=("/adopt: takes the framework at the release it pins")
    file_contains "$REPO_ROOT/plugins/adf/skills/upgrade/manual.md" "sort=-v:refname" || missing+=("/upgrade: moves a packaged project to the newest release tag")
    file_contains "$REPO_ROOT/plugins/adf/skills/upgrade/before-v2.md" 'aplyca-framework@aplyca' || missing+=("/upgrade: migrates the plugin's old name")
    file_contains "$REPO_ROOT/plugins/adf/skills/upgrade/before-v2.md" 'aplyca-adf@aplyca' || missing+=("/upgrade: renames aplyca-adf to adf (v2.0.0, 0023)")
    python3 -c 'import json, sys; sys.exit(0 if json.load(open(sys.argv[1])).get("renames") == {"aplyca-framework": "aplyca-adf", "aplyca-adf": "adf"} else 1)' "$REPO_ROOT/.claude-plugin/marketplace.json" || missing+=("marketplace: renames aplyca-framework → aplyca-adf → adf, append-only")
    file_contains "$REPO_ROOT/plugins/adf/skills/upgrade/switch-install.md" 'Record the switch' || missing+=("/upgrade: records an install switch as a PDR")
    file_contains "$REPO_ROOT/plugins/adf/skills/adopt/modules.md" 'Turn on the plugin that carries a module' || missing+=("/adopt: turns on the plugin that carries a module in a packaged install (0023)")
    file_contains "$REPO_ROOT/plugins/adf/skills/adopt/SKILL.md" 'Offer `adf-connect`' || missing+=("/adopt: offers adf-connect (0023)")
    file_contains "$HOOKS_DIR/session-context.sh" "replaces this project's AGENTS.md" || missing+=("session-context.sh: warns when a CLAUDE.md replaces AGENTS.md (0024)")
    file_contains "$REPO_ROOT/plugins/adf/skills/upgrade/before-v2.md" 'From `CLAUDE.md` to `AGENTS.md`' || missing+=("/upgrade: moves CLAUDE.md into AGENTS.md and the rule (0024)")
    file_contains "$REPO_ROOT/plugins/adf/skills/adopt/ai-tools.md" 'An existing `CLAUDE.md`' || missing+=("/adopt: merges an existing CLAUDE.md (0024)")
    file_contains "$REPO_ROOT/plugins/adf/skills/upgrade/before-v2.md" '\*\*No `GEMINI.md`\*\*' || missing+=("/upgrade: removes GEMINI.md (0025)")
    file_contains "$REPO_ROOT/plugins/adf/skills/adopt/ai-tools.md" 'An existing `GEMINI.md`' || missing+=("/adopt: merges an existing GEMINI.md (0025)")
    [ ! -e "$REPO_ROOT/CLAUDE.md" ] || missing+=("this repository: its instructions are AGENTS.md, with no CLAUDE.md (0024)")
    local connect="$REPO_ROOT/plugins/adf-connect/skills/connect/SKILL.md"
    file_contains_literal "$connect" 'No credentials in the repository.' || missing+=("/connect: no credentials committed")
    file_contains_literal "$connect" 'Read-only and not production, unless the developer decides otherwise.' || missing+=("/connect: read-only, not production")
    file_contains_literal "$connect" 'Never allow `mcp__<server>__*`.' || missing+=("/connect: never pre-approves a whole server")
    file_contains_literal "$connect" 'Asking for a write — drafted, not sent — prompts' || missing+=("/connect: verifies that writes prompt")
    file_contains_literal "$connect" '**Deny reads that return secrets.**' || missing+=("/connect: denies reads that return secrets (0057)")
    file_contains_literal "$connect" '## Read-only profiles' || missing+=("/connect: read-only profiles for Vercel and Contentful (0057)")
    file_contains_literal "${connect%/*}/contentful.md" '`mcp__contentful-<project>__<tool>`' || missing+=("/connect: a Contentful server is named after its project (0068)")
    file_contains "$REPO_ROOT/plugins/adf/skills/adopt/modules.md" 'modules/docker/install.sh' || missing+=("/adopt: offers and installs the docker module")
    file_contains "$REPO_ROOT/plugins/adf/skills/upgrade/SKILL.md" '<plugin>@aplyca' || missing+=("/upgrade: turns on the plugin that carries a module (0023)")
    file_contains "$REPO_ROOT/plugins/adf/skills/upgrade/manual.md" 'modules/docker/install.sh' || missing+=("/upgrade: reruns and installs the docker module")
    file_contains "$SKILLS_DIR/dev-env/SKILL.md" 'list names `docker`' || missing+=("/dev-env: stops without the module, since a plugin carries it (0023)")
    file_contains "$SKILLS_DIR/dev-env/SKILL.md" 'this is the main checkout, which takes no edits' || missing+=("/dev-env: in the main checkout, moves to the task's worktree first (0042)")
    file_contains "$SKILLS_DIR/dev-env/SKILL.md" 'without `--quiet`' || missing+=("/dev-env: never prints a resolved Compose config")
    file_contains "$SKILLS_DIR/dev-env/SPECIFICATION.md" 'No `env_file:`' || missing+=("dev-env's specification: services get their variables from environment:, never env_file: (0032)")
    file_contains "$SKILLS_DIR/dev-env/SPECIFICATION.md" 'one folder per target' || missing+=("dev-env's specification: ops/ has one folder per target (0034)")
    file_contains "$SKILLS_DIR/dev-env/SKILL.md" 'are an example' || missing+=("/dev-env: the templates are an example of the specification, not the source (0034)")
    file_contains "$SKILLS_DIR/dev-env/SKILL.md" 'base directory>/templates/' || missing+=("/dev-env: writes a missing stack from its templates (0032)")
    file_contains "$SKILLS_DIR/dev-env/SKILL.md" '`make urls`' || missing+=("/dev-env: the ports Docker picked come from make urls (0032)")
    file_contains "$SKILLS_DIR/dev-env/SPECIFICATION.md" '^- \*\*C9\.\*\*' || missing+=("dev-env's specification: every task runs without a prompt, run included (C9, 0078, 0089)")
    file_contains "$SKILLS_DIR/dev-env/SPECIFICATION.md" '^- \*\*C10\.\*\*' || missing+=("dev-env's specification: make run runs in a container in Docker mode (C10, 0077, 0084)")
    # make run (0077, 0089): the spec's boundary, no hook, the native-mode note, the task in both modes, the migration.
    file_contains_literal "$SKILLS_DIR/dev-env/SPECIFICATION.md" '**What it doesn'"'"'t bound:**' || missing+=("dev-env's specification: says what the container doesn't protect — the checkout, local data, credentials, the network (C10, 0077)")
    file_contains "$SKILLS_DIR/dev-env/SPECIFICATION.md" '^- \*\*D5\.\*\*' || missing+=("dev-env's specification: the app's service gets nothing of the host but the checkout (D5, 0077)")
    file_contains_literal "$SKILLS_DIR/dev-env/SKILL.md" 'In Docker mode, commands run in the container, never on the host.' || missing+=("/dev-env: in Docker mode, a named task or make run, never the host (C10, 0077)")
    ! grep -q 'approve-container-run' "$SETTINGS" "$HOOKS_DIR/config.sh" "$REPO_ROOT/plugins/adf/hooks/hooks.json" || missing+=("no hook decides make run: the session's permission mode does (0089)")
    file_contains_literal "$SKILLS_DIR/dev-env/SPECIFICATION.md" '**In native mode the command runs on the host,**' && file_contains_literal "$MODULES_DIR/docker/MODULE.md" 'add `Bash(make run *)` to' || missing+=("docker module and dev-env's specification: in native mode make run runs on the host without a prompt, and a project adds its own ask rule for one (C10, 0089)")
    for mode in docker native; do file_contains "$SKILLS_DIR/dev-env/templates/ops/$mode/Makefile" '"\$\$cmd"$' && ! grep -q '\$(cmd)' "$SKILLS_DIR/dev-env/templates/ops/$mode/Makefile" || missing+=("dev-env templates: ops/$mode/Makefile's run passes the command from the environment, never \$(cmd) (C10)"); done
    [ -f "$REPO_ROOT/scripts/migrations/unreleased/01-make-run-by-mode.py" ] || ls "$REPO_ROOT"/scripts/migrations/v*/[0-9][0-9]-make-run-by-mode.py >/dev/null 2>&1 || missing+=("migration: make run's ask rule leaves (0077, 0089)")
    file_contains "$SKILLS_DIR/dev-env/SKILL.md" 'deletes data under a name other than `reset`' || missing+=("/dev-env: names each project task that deletes data, since no prompt stops it (C9, 0078)")
    python3 -c 'import json,sys; p=json.load(open(sys.argv[1]))["permissions"]; sys.exit(0 if {"Bash(make *)","Bash(docker *)"} <= set(p["allow"]) and p["ask"] == [] else 1)' "$MODULES_DIR/docker/settings-fragment.json" || missing+=("docker module: allows make * and docker *, and asks before none (C9, 0038, 0078)")
    file_contains_literal "$SKILLS_DIR/dev-env/SKILL.md" 'so the yes in chat is the only check' || missing+=("/dev-env: no prompt stops a destructive step, so the developer's yes in chat does (0078)")
    [ -f "$REPO_ROOT/scripts/migrations/unreleased/02-docker-asks.py" ] || ls "$REPO_ROOT"/scripts/migrations/v*/[0-9][0-9]-docker-asks.py >/dev/null 2>&1 || missing+=("migration: the docker module's ask rules leave on upgrade (0078)")
    file_contains "$REPO_ROOT/plugins/adf/skills/upgrade/SKILL.md" 'SPECIFICATION.md` C9' || missing+=("/upgrade: removes the make allows a project's tasks fail (C9)")
    file_contains "$SKELETON/.claude/rules/claude-code.md" '^## Commands that run without a prompt' || missing+=("claude-code rule: write commands an allow rule can read (0038)")
    file_contains "$SKILLS_DIR/dev-env/SPECIFICATION.md" '^- \*\*M10\.\*\*' || missing+=("dev-env's specification: an agent runs every task in the configured mode (M10)")
    local docker_rule="$MODULES_DIR/docker/files/.claude/rules/docker.md"
    file_contains "$docker_rule" 'Run them in the configured mode' && ! frontmatter "$docker_rule" | grep -q '^paths:' || missing+=("docker module's rule: agents never override the local mode, in every session (M10, 0119)")
    ! grep -qE 'DEV_MODE|make run' "$SKELETON/.claude/rules/claude-code.md" || missing+=("claude-code rule: the docker module's rules ship with the module (0119)")
    file_contains_literal "$SKELETON/.claude/rules/claude-code.md" 'as `AGENTS.md` § Quick reference writes them' && ! grep -qE '(^|[^A-Za-z])[tf]=<' "$SKELETON/.claude/rules/claude-code.md" \
        || missing+=("claude-code rule: names no task variable a project's Makefile may not take; the Quick reference writes them (issue 175)")
    file_contains "$AGENTS_MD" '^- Tests: .* · one file: ' && file_contains "$AGENTS_MD" '^- Lint: .* · one file: ' || missing+=("AGENTS.md: Quick reference writes one test and one file's lint (issue 175)")
    file_contains_literal "$SKILLS_DIR/dev-env/SKILL.md" 'name each task and what it takes (C3)' || missing+=("/dev-env: the audit names a test or lint that doesn't take C3's variable (issue 175)")
    ! grep -q 'DEV_MODE=native`$' "$docker_rule" || missing+=("docker module's rule: no DEV_MODE override as an example for agents (M10)")
    file_contains "$REPO_ROOT/plugins/adf/skills/adopt/modules.md" 'modules/e2e/install.sh' || missing+=("/adopt: offers and installs the e2e module (0037)")
    file_contains "$REPO_ROOT/plugins/adf/skills/upgrade/manual.md" 'modules/e2e/install.sh' || missing+=("/upgrade: reruns and installs the e2e module (0037)")
    file_contains "$SKILLS_DIR/e2e/SKILL.md" 'list names `e2e`' || missing+=("/e2e: stops without the module, since a plugin carries it (0023)")
    file_contains "$SKILLS_DIR/e2e/SKILL.md" 'this is the main checkout' || missing+=("/e2e: stops in the hub")
    file_contains "$SKILLS_DIR/e2e/SKILL.md" 'Prove each test can fail' || missing+=("/e2e: each smoke test is seen failing before it's committed (0037)")
    file_contains "$SKILLS_DIR/e2e/SPECIFICATION.md" "checkout's own stack" || missing+=("e2e's specification: the suite runs against the checkout's own stack (0037)")
    file_contains "$SKILLS_DIR/e2e/SPECIFICATION.md" 'Tests own their data' || missing+=("e2e's specification: tests own their data (0037)")
    [ ! -e "$REPO_ROOT/plugins/adf-dev/skills/e2e/templates" ] && file_contains "$SKILLS_DIR/e2e/SPECIFICATION.md" 'there are no templates' || missing+=("e2e: no templates; the project writes its suite to the specification (0037)")
    file_contains "$SKILLS_DIR/e2e/SPECIFICATION.md" "exactly .@playwright/test.'s" || missing+=("e2e's specification: the image at the engine's exact version (0037)")
    file_contains "$SKILLS_DIR/e2e/SPECIFICATION.md" 'npx --no-install playwright' || missing+=("e2e's specification: npx never downloads a package (0037)")
    file_contains "$SKILLS_DIR/e2e/SKILL.md" "dev-env.'s M10" && file_contains "$SKILLS_DIR/e2e/SPECIFICATION.md" 'never switches modes' \
        || missing+=("e2e: the suite is proved in the configured mode, never by switching modes (0037, amended)")
    ! grep -qE 'DEV_MODE=<each mode>|in each mode the project uses|request to check every mode' "$SKILLS_DIR/dev-env/SKILL.md" "$SKILLS_DIR/dev-env/SPECIFICATION.md" \
        && file_contains "$SKILLS_DIR/dev-env/SPECIFICATION.md" 'only the developer changes it' \
        || missing+=("dev-env: everything runs in the configured mode, and only the developer changes it (M10, 0034 amended)")
    ! grep -qE 'passes in each (local )?mode|in each (local )?mode the project uses' "$SKILLS_DIR/e2e/SKILL.md" "$SKILLS_DIR/e2e/SPECIFICATION.md" "$MODULES_DIR/e2e/MODULE.md" \
        || missing+=("e2e: no run in each local mode — only the configured one (0037, amended)")
    file_contains "$SKELETON/.claude/rules/testing.md" '^## End-to-end' || missing+=("testing rule: § End-to-end, which every session follows (0037)")
    file_contains "$SKILLS_DIR/write-tests/SKILL.md" '§ End-to-end' || missing+=("/write-tests: an end-to-end test follows testing.md § End-to-end (0037)")
    file_contains "$REPO_ROOT/plugins/adf/skills/upgrade/manual.md" 'git mv scripts/agent ops/agent' || missing+=("/upgrade: moves the parallel-agents module to ops/agent/ (0032)")
    file_contains "$SKELETON/.claude/rules/deployment.md" '^  - "compose.yaml"$' || missing+=("deployment.md: its paths name compose.yaml (0032)")
    file_contains "$SKELETON/.claude/rules/deployment.md" 'env_file:' || missing+=("deployment.md: the three levels of variables, no env_file: (0032)")
    ! grep -rqF '.env.example .env.local' "$SKELETON" || missing+=("skeleton: copies .env.example to .env, which Compose reads, not .env.local (0032)")
    ! file_contains "$REPO_ROOT/CONTRIBUTING.md" 'Bump the plugin version' || missing+=("CONTRIBUTING.md: the plugin's version changes only in a release (0017)")
    file_contains "$REPO_ROOT/docs/SETUP.md" '## Packaged install' || missing+=("SETUP.md: the packaged install")
    file_contains_literal "$REPO_ROOT/ADOPT.md" '--scope project' || missing+=("ADOPT.md: the agent entry point installs per project")
    file_contains_literal "$REPO_ROOT/README.md" '(ADOPT.md)' || missing+=("README.md: points agents to ADOPT.md")
    file_contains "$SKELETON/docs/getting-started/DEV-SETUP.md" 'needs no install step' || missing+=("DEV-SETUP.md: joining a project needs no install")
    file_contains_literal "$SKELETON/docs/getting-started/DEV-SETUP.md" 'claude plugin marketplace add aplyca/AgenticDevelopmentFramework#v<X.Y.Z> --scope project' || missing+=("DEV-SETUP.md: the commands when trusting the folder didn't download the plugin add the marketplace at the pin (#80, 0090)")
    ! file_contains_literal "$SKELETON/docs/getting-started/DEV-SETUP.md" 'claude plugin marketplace update aplyca' || missing+=("DEV-SETUP.md: a refresh keeps the machine's old ref; the joining commands add the marketplace at the pin (0090)")
    grep -A16 -F '**Joining a project that already uses it?**' "$REPO_ROOT/README.md" | grep -qF 'claude plugin marketplace add aplyca/AgenticDevelopmentFramework#v<X.Y.Z> --scope project' || missing+=("README.md: joining adds the marketplace at the pin when trusting the folder didn't download the plugin (#80, 0090)")
    grep -A16 -F '**Joining a project that already uses it?**' "$REPO_ROOT/README.md" | grep -qF 'git restore .claude/settings.json' || missing+=("README.md: joining restores the settings the commands rewrite (0090)")
    file_contains "$REPO_ROOT/README.md" 'there is nothing to install' || missing+=("install prompt: stops when the project already turns the plugin on")
    file_contains "$REPO_ROOT/docs/SETUP.md" 'by their full names' || missing+=("SETUP.md: a packaged DEV-SETUP.md names the commands in full")
    if [ ${#missing[@]} -eq 0 ]; then
        pass "practices: signal-first debugging, question rounds, glossary, merge danger, test independence, decision threshold, handoff, worktree roles, portable worktree defaults, test-first in every lane, the hub enforced, /upgrade offers modules, adopting from one prompt and in a new project, joining one with no install (and the commands when the plugin didn't download), the local environment's conventions (0032), the prose pass (0086)"
    else
        fail "practices: missing" "${missing[*]}"
    fi
}

# Spec folders name roles, a change request can ride the open pull request, and a split feature
# shares one written contract (0050).
check_spec_records() {
    local readme="$SKELETON/specs/README.md" missing=()
    file_contains "$readme" '^## Records name roles' || missing+=("specs/README.md § Records name roles")
    grep -qE '<who>|\[who\]|, who\)' "$TEMPLATES/spec.md" "$TEMPLATES/plan.md" "$TEMPLATES/tasks.md" "$readme" \
        && missing+=("templates and specs/README.md: attribution by role, never <who>")
    file_contains "$TEMPLATES/spec.md" '<role>' || missing+=("spec template: approvals name a role")
    file_contains "$SKILLS_DIR/write-spec/SKILL.md" 'Roles, not names' || missing+=("/write-spec: roles, not names")
    file_contains "$SKILLS_DIR/write-plan/SKILL.md" 'Roles, not names' || missing+=("/write-plan: roles, not names")
    file_contains "$AGENTS_DIR/spec-analyzer/agent.md" 'Roles, not names' || missing+=("@spec-analyzer: flags names and tracker quotes")
    file_contains "$SKILLS_DIR/context-audit/SKILL.md" 'People in spec folders' || missing+=("/context-audit: flags names and tracker quotes in spec folders")
    file_contains "$WORKFLOWS_DIR/deep-context-audit.js" 'check:spec-records' || missing+=("/deep-context-audit: sweeps the spec folders")
    # The examples' spec folders use roles; their fictional names stay in the story.
    grep -qwE 'Dana|Sam|Lee' "$REPO_ROOT"/docs/examples/newsletter-signup/{spec,plan,tasks}.md "$REPO_ROOT"/docs/examples/newsletter-topics/*-diff.md \
        && missing+=("docs/examples: a spec folder names a person")
    file_contains "$readme" '^### Before the merge' || missing+=("specs/README.md § Before the merge")
    # Who does what: five roles and one accountable role per step (0111).
    file_contains "$readme" '^## Who does what' && file_contains "$readme" '^\| Step \| Requester \| Followers \| Developer \| Reviewers \| Agent \|' \
        || missing+=("specs/README.md § Who does what: the RACI matrix over the five roles (0111)")
    ! awk -F'|' '/^## Who does what/{f=1;next} /^## /{f=0} f && /^\|/ && $2 !~ /^ (Step|-)/ {n=0; for(i=3;i<=7;i++) if($i ~ /(^| )A(,| |$)/) n++; if(n!=1) bad=1} END{exit !bad}' "$readme" \
        || missing+=("specs/README.md § Who does what: every step has exactly one A (0111)")
    file_contains "$REPO_ROOT/skeleton/AGENTS.md" '`specs/README.md` \| Starting any change — who does what' || missing+=("AGENTS.md: the docs table names who does what in specs/README.md (0111)")
    file_contains "$SKILLS_DIR/spec-workflow/SKILL.md" 'Feedback on an open pull request' || missing+=("/spec-workflow: routes feedback on an open pull request")
    file_contains "$SKILLS_DIR/write-spec/SKILL.md" 'Before the merge' || missing+=("/write-spec: a change request before the merge")
    file_contains "$SKILLS_DIR/implement/SKILL.md" 'Feedback arrives on the open pull request' || missing+=("/implement: feedback on the open pull request is a change request")
    file_contains "$readme" 'A feature split across spec folders' || missing+=("specs/README.md: a split feature's contract")
    file_contains "$TEMPLATES/plan.md" 're-checks it against the provider' || missing+=("plan template: the consumer re-checks the contract after a base sync")
    file_contains "$SKILLS_DIR/dispatch/SKILL.md" 'One part of a split feature' || missing+=("/dispatch: the brief carries the contract")
    file_contains "$AGENTS_DIR/spec-analyzer/agent.md" 'flag it against that consumer spec' || missing+=("@spec-analyzer: flags a contract change against a consumer spec")
    if [ ${#missing[@]} -eq 0 ]; then
        pass "spec records: roles, not names; change requests before the merge; one contract for a split feature (0050)"
    else
        fail "spec records: missing" "${missing[*]}"
    fi
}

# What an agent finds along the way is reported and routed — never dropped, never fixed in passing (0054).
check_found_along_the_way() {
    local missing=()
    file_contains "$AGENTS_MD" 'Report what you find along the way' || missing+=("AGENTS.md: report and route what you find")
    file_contains "$SKELETON/specs/README.md" '^## Found along the way' || missing+=("specs/README.md § Found along the way")
    file_contains "$SKELETON/specs/README.md" "isn't a change\s*$|isn't a change request" || missing+=("specs/README.md: a bug in the branch's own work isn't a change request")
    file_contains "$SKILLS_DIR/implement/SKILL.md" 'You find something along the way' || missing+=("/implement: routes findings")
    file_contains "$SKILLS_DIR/review/SKILL.md" '\*\*outside the diff\*\*' || missing+=("/review: lists findings outside the diff apart")
    file_contains "$SKILLS_DIR/diagnose/SKILL.md" 'Other bugs you met on the way' || missing+=("/diagnose: routes other bugs")
    file_contains "$AGENTS_DIR/code-reviewer/agent.md" '\[outside\]' || missing+=("@code-reviewer: [outside] findings")
    file_contains "$WORKFLOWS_DIR/deep-review.js" 'followUps' || missing+=("/deep-review: returns follow-ups apart")
    file_contains "$SKILLS_DIR/open-pr/body.md" '^## Follow-ups' || missing+=("/open-pr body.md: the body has ## Follow-ups")
    file_contains "$MODULES_DIR/github/files/.github/pull_request_template.md" '^## Follow-ups' || missing+=("PR template: ## Follow-ups")
    file_contains "$SKILLS_DIR/wrap-up/follow-ups.md" 'Offered after any ending' || missing+=("/wrap-up: offers findings after any ending")
    file_contains "$SKILLS_DIR/handoff/SKILL.md" '^   Found: ' || missing+=("/handoff: carries findings not yet in a pull request")
    file_contains "$SKILLS_DIR/dispatch/SKILL.md" 'survives a chip nobody started' || missing+=("/dispatch: a found task is also a follow-up")
    file_contains "$SKELETON/specs/README.md" 'files it as an issue in this repository' || missing+=("specs/README.md: a finding is filed as an issue with github or gitlab (0082)")
    file_contains "$SKILLS_DIR/wrap-up/follow-ups.md" 'gh issue create' || missing+=("/wrap-up: files the findings as issues (0082)")
    file_contains "$SKILLS_DIR/wrap-up/SKILL.md" 'File as issues in' || missing+=("/wrap-up: the close-up lists the issues to file (0082)")
    file_contains "$SKILLS_DIR/dispatch/SKILL.md" 'files as an issue' || missing+=("/dispatch: no chip at once for a finding with github or gitlab (0082)")
    if [ ${#missing[@]} -eq 0 ]; then
        pass "found along the way: reported, routed, kept as follow-ups, offered at the close-up, filed as issues with github or gitlab (0054, 0082)"
    else
        fail "found along the way: missing" "${missing[*]}"
    fi
}

check_plugin() {
    local skill
    for skill in "$REPO_ROOT"/plugins/*/skills/*/; do
        [ -d "$skill" ] && check_skill_frontmatter "$skill"
    done
    local report
    report=$(python3 - "$REPO_ROOT/plugins" <<'PY'
import os, re, sys
plugins = sys.argv[1]
owner = {}
for plugin in sorted(os.listdir(plugins)):
    for kind in ("skills", "agents"):
        folder = os.path.join(plugins, plugin, kind)
        for entry in sorted(os.listdir(folder)) if os.path.isdir(folder) else []:
            name = entry[:-3] if kind == "agents" else entry
            if (kind, name) in owner:
                print(f"{kind[:-1]} '{name}' is in both {owner[kind, name]} and {plugin}")
            owner[kind, name] = plugin
            if kind == "agents":
                head = open(os.path.join(folder, entry), encoding="utf-8").read().split("\n---\n")[0]
                if not re.search(rf"^name: {re.escape(name)}$", head, re.M):
                    print(f"{plugin}/agents/{entry}: frontmatter 'name:' isn't {name}")
                if not re.search(r"^description: .{40,}", head, re.M):
                    print(f"{plugin}/agents/{entry}: no meaningful description")
PY
)
    if [ -z "$report" ]; then
        pass "plugins: every skill and agent name is unique across plugins; flat agents have valid frontmatter"
    else
        fail "plugins: $report"
    fi
    local script
    for script in "$REPO_ROOT"/plugins/*/skills/*/*.py; do
        [ -f "$script" ] || continue
        if python3 -c 'import sys; compile(open(sys.argv[1], encoding="utf-8").read(), sys.argv[1], "exec")' "$script" 2>/dev/null; then
            pass "plugin script '$(basename "$script")': compiles"
        else
            fail "plugin script '$(basename "$script")': does not compile"
        fi
    done
}

check_skill_reference_files() {
    # A skill's reference files load only when a step of its SKILL.md sends the agent to them (decision
    # 0063): each one is named there, each file a SKILL.md names in its base directory exists, and none
    # names ${CLAUDE_PLUGIN_ROOT}, which nothing fills in for a file read with the Read tool.
    local report
    report=$(python3 - "$REPO_ROOT/plugins" <<'PY'
import glob, os, re, sys
plugins = sys.argv[1]
for skill in sorted(glob.glob(os.path.join(plugins, "*", "skills", "*", "SKILL.md"))):
    folder = os.path.dirname(skill)
    rel = os.path.relpath(folder, os.path.dirname(plugins))
    text = open(skill, encoding="utf-8").read()
    for name in re.findall(r"<this skill.s base directory>/([\w./-]+)", text):
        if not os.path.exists(os.path.join(folder, name.rstrip("/."))):
            print(f"{rel}/SKILL.md names {name}, which is not beside it")
    for ref in sorted(f for f in os.listdir(folder) if f.endswith(".md") and f != "SKILL.md"):
        tick = chr(96)
        if tick + ref + tick not in text and "/" + ref + tick not in text:
            print(f"{rel}/{ref}: no step of its SKILL.md names it")
        if "${CLAUDE_PLUGIN_ROOT}" in open(os.path.join(folder, ref), encoding="utf-8").read():
            print(f"{rel}/{ref}: names " + "${CLAUDE_PLUGIN_ROOT}" + ", which nothing fills in for a file read with the Read tool")
PY
)
    if [ -z "$report" ]; then
        pass "skills' reference files: each named by a step of its SKILL.md, each one named there present, none relying on \${CLAUDE_PLUGIN_ROOT} (0063)"
    else
        fail "skills' reference files" "$(printf '%s' "$report" | tr '\n' ';')"
    fi
}

check_host_parity() {
    # The framework works on GitHub and GitLab (decision 0074): a skill whose folder names a `gh`
    # command names the `glab` one too — in its steps or a reference file beside them — and so does
    # each agent, workflow, hook script, and skeleton file that names one. The github module is GitHub's own.
    local report
    report=$(python3 - "$REPO_ROOT" <<'PY'
import glob, os, re, sys
root = sys.argv[1]
gh = re.compile(r"(?<![\w-])gh (pr|issue|api|run|release|repo|label|auth|secret|workflow|search|browse|cache|variable)\b")
glab = re.compile(r"(?<![\w-])glab\b")
units = [(os.path.relpath(d, root) + "/", sorted(glob.glob(os.path.join(d, "*.md"))))
         for d in sorted(glob.glob(os.path.join(root, "plugins", "*", "skills", "*"))) if os.path.isdir(d)]
singles = glob.glob(os.path.join(root, "plugins", "*", "agents", "**", "*.md"), recursive=True) \
    + glob.glob(os.path.join(root, "plugins", "*", "workflows", "**", "*"), recursive=True) \
    + glob.glob(os.path.join(root, "plugins", "*", "hooks", "*.sh")) \
    + glob.glob(os.path.join(root, "skeleton", "**", "*.md"), recursive=True) \
    + glob.glob(os.path.join(root, "skeleton", "**", "*.mdc"), recursive=True)
units += [(os.path.relpath(f, root), [f]) for f in sorted(singles) if os.path.isfile(f)]
for rel, files in units:
    text = "".join(open(f, encoding="utf-8", errors="replace").read() for f in files)
    if gh.search(text) and not glab.search(text):
        print(f"{rel}: names a gh command and no glab one")
PY
)
    if [ -z "$report" ]; then
        pass "GitHub and GitLab: every skill, agent, workflow, hook, and skeleton file that names a gh command names its glab one (0074)"
    else
        fail "GitHub and GitLab: a gh command without its glab one" "$(printf '%s' "$report" | tr '\n' ';')"
    fi
}

check_host_templates() {
    # The gitlab module's merge request template is the github module's pull request template in
    # GitLab's words (decision 0075): the same sections, agent-owned markers, labels, and checklist,
    # in the same order, so /adf:open-pr fills either one the same way.
    local report
    report=$(python3 - "$MODULES_DIR/github/files/.github/pull_request_template.md" \
        "$MODULES_DIR/gitlab/files/.gitlab/merge_request_templates/Default.md" <<'PY'
import re, sys
shape = re.compile(r"^(## .*|<!-- /?adf:[a-z-]+ -->|\*\*[^*]+:\*\*|- \[ \] .*|- [A-Z][a-z ]+:|\d+\.)\s*(?:<!--.*)?$")
def skeleton(path):
    try:
        lines = open(path, encoding="utf-8").read().split("\n")
    except FileNotFoundError:
        return None
    return [m.group(1).rstrip() for m in map(shape.match, lines) if m]
github, gitlab = skeleton(sys.argv[1]), skeleton(sys.argv[2])
if github is None or gitlab is None:
    print("a template is missing"); sys.exit()
if github != gitlab:
    for a, b in zip(github + [""] * len(gitlab), gitlab + [""] * len(github)):
        if a != b:
            print(f"pull request template has '{a}' where the merge request template has '{b}'"); break
PY
)
    if [ -z "$report" ]; then
        pass "templates: the gitlab module's merge request template has the github pull request template's sections, markers, and checklist (0075)"
    else
        fail "templates: the merge request template differs from the pull request template" "$report"
    fi
}

check_packaged_plugin() {
    # The plugins are the machinery's source (decision 0028); build-plugins.sh generates the parts that
    # can't be kept by hand — the module commands in bin/; the spec model, the agents' checklists, and
    # the skills' steps in adf's workflows; and the version. A source change that wasn't rebuilt would
    # ship the old ones to every packaged project.
    local tmp report
    tmp="$(mktemp -d)"
    cp -R "$REPO_ROOT/plugins" "$tmp/plugins"
    cp -R "$REPO_ROOT/.claude-plugin" "$tmp/.claude-plugin"
    if ! "$REPO_ROOT/scripts/build-plugins.sh" "$tmp" >/dev/null 2>&1; then
        fail "plugins: scripts/build-plugins.sh failed" "$("$REPO_ROOT/scripts/build-plugins.sh" "$tmp" 2>&1 | tail -1)"
    elif diff -r "$tmp/plugins" "$REPO_ROOT/plugins" >/dev/null 2>&1 && diff -r "$tmp/.claude-plugin" "$REPO_ROOT/.claude-plugin" >/dev/null 2>&1; then
        pass "plugins/: the generated parts match the modules' scripts, the spec model, the agents' checklists, the skills' steps, and adf's version, and the marketplace is named for it (0117)"
    else
        fail "plugins/ or the marketplace's name is out of date with a module's scripts, the spec model, an agent's checklist, a skill's steps, or adf's version — run scripts/build-plugins.sh"
    fi
    # Every file a committed install carries comes back unchanged from its committed form, so the two
    # forms can't drift apart: a bare /triage, a local docs/ path, or a stale Step 0 fails here.
    if report=$(python3 "$REPO_ROOT/scripts/build-committed.py" --check 2>&1); then
        pass "plugins: every carried file survives the round trip to the committed form and back"
    else
        fail "plugins: the committed form doesn't round-trip" "$(printf '%s' "$report" | head -12 | tr '\n' ' ')"
    fi
    rm -rf "$tmp"
    report=$(python3 - "$REPO_ROOT" <<'PY'
import json, os, re, sys
root = sys.argv[1]
market = json.load(open(os.path.join(root, ".claude-plugin", "marketplace.json")))
folders = sorted(d for d in os.listdir(os.path.join(root, "plugins")) if os.path.isdir(os.path.join(root, "plugins", d)))
expected = ["adf"] + [d for d in folders if d != "adf"]
names = [p["name"] for p in market["plugins"]]
if names != expected:
    print(f"marketplace.json should list every plugin in plugins/, adf first, {expected} — it lists {names}")
for entry in market["plugins"]:
    if entry.get("source") != f"./plugins/{entry['name']}":
        print(f"{entry['name']}: source should be ./plugins/{entry['name']}")
    if "version" in entry:
        print(f"{entry['name']}: the marketplace entry sets a version — plugin.json carries it")
version = json.load(open(os.path.join(root, "plugins", "adf", ".claude-plugin", "plugin.json"))).get("version", "")
if not re.fullmatch(r"\d+\.\d+\.\d+", version):
    print(f"adf's version '{version}' isn't MAJOR.MINOR.PATCH (decision 0017)")
releases = re.findall(r"^## v(\d+\.\d+\.\d+) ", open(os.path.join(root, "CHANGELOG.md"), encoding="utf-8").read(), re.M)
if releases and releases[0] != version:
    print(f"adf is {version}, but the newest release in CHANGELOG.md is v{releases[0]}")
for name in expected:
    manifest = os.path.join(root, "plugins", name, ".claude-plugin", "plugin.json")
    data = json.load(open(manifest)) if os.path.exists(manifest) else {}
    if data.get("name") != name:
        print(f"plugins/{name}/.claude-plugin/plugin.json: name should be {name}")
    if data.get("version") != version:
        print(f"{name} is {data.get('version')}, adf is {version} — every plugin carries the release (decision 0023)")
PY
)
    if [ -z "$report" ]; then
        pass "marketplace lists every plugin, adf first; every plugin's version is the newest release"
    else
        fail "plugin versions and marketplace: $report"
    fi
}

check_plugin_workflow_paths() {
    # A packaged project keeps no copy of the agents or the skills, and a workflow script can't reach the
    # plugin's (decision 0019): a plugin workflow that names .claude/agents/ or .claude/skills/ sends its
    # agents to a file that isn't there. It carries the agent's checklist or the skill's steps it needs
    # instead (decisions 0029 and 0030).
    local report
    report=$(python3 - "$REPO_ROOT" <<'PY'
import glob, os, re, sys
root = sys.argv[1]
# What a packaged project has: the skeleton, and the files its modules copy.
bases = [os.path.join(root, "skeleton")] + glob.glob(os.path.join(root, "modules", "*", "files"))
for workflow in sorted(glob.glob(os.path.join(root, "plugins", "*", "workflows", "*.js"))):
    for number, line in enumerate(open(workflow, encoding="utf-8"), 1):
        if line.lstrip().startswith("//"):
            continue
        # A path to an agent or a skill; a glob over the project's own (.claude/skills/*/SKILL.md) names none.
        for path in re.findall(r"\.claude/(?:agents|skills)/[\w-][\w./-]*", line):
            path = path.rstrip(".")
            if not any(os.path.exists(os.path.join(base, path)) for base in bases):
                print(f"{os.path.relpath(workflow, root)}:{number} names {path}")
PY
)
    if [ -z "$report" ]; then
        pass "plugin workflows: no .claude/agents/ or .claude/skills/ path a packaged project lacks — each carries the checklists and steps it names"
    else
        fail "plugin workflows name an agent or skill file a packaged project lacks — carry the agent's checklist (const <AGENT>_CHECKLIST, decision 0029) or the skill's steps (const <SKILL>_STEPS, decision 0030)" "$(printf '%s' "$report" | tr '\n' ';')"
    fi
}

check_plugin_committed_paths() {
    # The skills, agents, reference docs, and hooks a packaged project runs are the plugin's: it has no
    # .claude/agents/, .claude/workflows/, or .claude/skills/ of the framework's, no agent.md, and no hook
    # script in .claude/hooks/ but config.sh. Text that names one sends a packaged project to a file that
    # isn't there, unless its paragraph says it's about a committed install. The Step 0 names the committed
    # copy on purpose, a glob names the project's own, and the installer's skills (no Step 0) cover both
    # installs.
    local report
    report=$(python3 - "$REPO_ROOT" <<'PY'
import glob, os, re, sys
root = sys.argv[1]
sys.path.insert(0, os.path.join(root, "scripts"))
from forms import STEP0, Machinery
machinery = Machinery(root)
files = glob.glob(os.path.join(root, "plugins", "*", "agents", "*.md"))
files += glob.glob(os.path.join(root, "plugins", "*", "docs", "*.md"))
files += [f for f in glob.glob(os.path.join(root, "plugins", "*", "hooks", "*"))
          if os.path.basename(f) not in ("hooks.json", "README.md")]
for name, plugin in machinery.skills.items():
    files += glob.glob(os.path.join(root, "plugins", plugin, "skills", name, "**", "*.md"), recursive=True)
committed_only = re.compile(r"\.claude/(?:agents|workflows|skills)(?:/[\w<>{}*./-]*)?"
                            r"|(?<![\w/-])agent\.md\b|\.claude/hooks/(?!config\.sh)[\w$][^\s\x60\x27\x22):]*")
for path in sorted(files):
    text = open(path, encoding="utf-8").read()
    step0 = STEP0.match(text)
    # The context that can say "a committed install": a paragraph of prose; one line of a script, where
    # a comment elsewhere in the block doesn't cover a message the hook prints.
    gap = "\n\n" if path.endswith(".md") else "\n"
    for m in committed_only.finditer(text):
        if "*" in m.group(0) or (step0 and len(step0.group(1)) <= m.start() < step0.end()):
            continue
        start = text.rfind(gap, 0, m.start())
        end = text.find(gap, m.end())
        if "committed" in text[start + 1:end if end != -1 else len(text)].lower():
            continue
        print(f"{os.path.relpath(path, root)}:{text.count(chr(10), 0, m.start()) + 1} names {m.group(0)}")
PY
)
    if [ -z "$report" ]; then
        pass "plugin skills, agents, docs, and hooks: no committed install's path (.claude/agents/, workflows/, skills/, agent.md, a hook script) outside a paragraph about a committed install"
    else
        fail "plugin text names a path only a committed install has — name the skill, agent, or workflow instead (/adf:review, @adf:code-reviewer), or say the paragraph is about a committed install" "$(printf '%s' "$report" | tr '\n' ';')"
    fi
}

check_builtin_names() {
    # A committed install's skills and workflows go by their bare names (/triage, /deep-review). One that
    # takes the name of a Claude Code command or bundled skill shadows it in that project: the project's
    # copy runs, and Claude Code's can't be reached (decision 0115). The list is Claude Code 2.1.337's, the
    # names a session lists at start and the commands it takes in a terminal; add a name when a release
    # brings one. review is kept on purpose: it shadows only a hidden alias of /code-review.
    local report
    report=$(python3 - "$REPO_ROOT" <<'PY'
import os, sys
root = sys.argv[1]
sys.path.insert(0, os.path.join(root, "scripts"))
from forms import Machinery
BUILTIN = set("""
add-dir advisor agents autocompact batch bug claude-api claude-approvals clear code-review color compact
config context cost debug deep-research doctor effort exit export extra-usage fast feedback
fewer-permission-prompts focus goal heapdump help hooks ide import init insights install-github-app
keybindings-help list-agents login logout loop mcp memory model output-style permissions plugin
pr-comments privacy-settings recap release-notes reload-plugins reload-skills rename resume review rewind
run schedule security-review ship simplify skill-doctor status statusline steward terminal-setup todos
ultrareview update-config upgrade usage verify vim workflow-authoring
""".split())
KEPT = {"review"}
machinery = Machinery(root)
files = machinery.committed_files(list(machinery.module_skills))
names = set()
for path in files:
    parts = path.split(os.sep)
    if parts[:2] == [".claude", "skills"] and parts[-1] == "SKILL.md" and len(parts) == 4:
        names.add(parts[2])
    elif parts[:2] == [".claude", "workflows"] and path.endswith(".js"):
        names.add(os.path.splitext(parts[2])[0])
for name in sorted((names & BUILTIN) - KEPT):
    print(f"/{name}")
missing = KEPT - names
if missing:
    print("kept on purpose, but no committed skill has the name: " + ", ".join(sorted(missing)))
PY
)
    if [ -z "$report" ]; then
        pass "committed install: no skill or workflow takes the name of a Claude Code command or bundled skill, but /review, kept on purpose (0115)"
    else
        fail "committed install: a skill or workflow shadows a Claude Code command or bundled skill — rename it in both forms (0115)" "$(printf '%s' "$report" | tr '\n' ';')"
    fi
}

check_module_plugins() {
    # Each plugin carries the skills of the modules that name it in module.json (decision 0023), and a
    # committed install carries every skill with a Step 0 (decision 0028). The ones without run only from
    # their plugin: adf's installer, and adf-connect's /connect. A Step 0 dropped by mistake would take a
    # skill out of every committed project.
    local report
    report=$(python3 - "$REPO_ROOT" <<'PY'
import os, re, sys
root = sys.argv[1]
sys.path.insert(0, os.path.join(root, "scripts"))
from forms import CORE, Machinery
try:
    machinery = Machinery(root)
except AssertionError as error:
    print(error); sys.exit()
plugin_only = {"adf": {"adopt", "upgrade"}, "adf-connect": {"connect"}}
for plugin in machinery.plugins:
    folder = os.path.join(root, "plugins", plugin, "skills")
    names = set(os.listdir(folder)) if os.path.isdir(folder) else set()
    only = names - {n for n, p in machinery.skills.items() if p == plugin}
    if only != plugin_only.get(plugin, set()):
        print(f"{plugin}'s skills without a Step 0 are {sorted(only)} — expected {sorted(plugin_only.get(plugin, set()))}")
for module, skills in machinery.module_skills.items():
    plugin = machinery.module_plugin[module]
    for name in skills:
        text = open(os.path.join(root, "plugins", plugin, "skills", name, "SKILL.md"), encoding="utf-8").read()
        for bare in re.findall(rf"/{re.escape(plugin)}:([\w-]+)", text):
            if not os.path.isdir(os.path.join(root, "plugins", plugin, "skills", bare)):
                print(f"{plugin}:{name} names /{plugin}:{bare}, which the plugin doesn't carry")
PY
)
    if [ -z "$report" ]; then
        pass "plugins by concern: each carries the skills its modules name; every skill but the installer's goes to a committed install"
    else
        fail "plugins by concern: $report"
    fi
}

check_marketplace_snippets() {
    # extraKnownMarketplaces is an object keyed by marketplace name; an array is silently ignored,
    # so a team registration copied from the docs would never offer the plugin.
    local hits
    hits=$(grep -rnE '"extraKnownMarketplaces"[[:space:]]*:[[:space:]]*\[' "$REPO_ROOT/plugins" "$REPO_ROOT/docs" \
        "$SKELETON" "$MODULES_DIR" "$REPO_ROOT/README.md" 2>/dev/null)
    if [ -z "$hits" ]; then
        pass "extraKnownMarketplaces snippets use the object form"
    else
        fail "extraKnownMarketplaces must be an object keyed by marketplace name: $hits"
    fi
}

check_marketplace_auto_update() {
    # A pin that moves updates no installed plugin unless the marketplace auto-updates, which a
    # third-party one doesn't by default; and a plugin an upgrade turns on needs installing
    # (decision 0041).
    local missing=()
    grep -qE '^[[:space:]]+"autoUpdate": true$' "$REPO_ROOT/docs/SETUP.md" || missing+=("SETUP.md's settings snippet")
    grep -qE '^[[:space:]]+"autoUpdate": true$' "$REPO_ROOT/plugins/adf/README.md" || missing+=("adf README's team snippet")
    file_contains "$REPO_ROOT/plugins/adf/skills/adopt/SKILL.md" '"autoUpdate": true' || missing+=("/adopt's plugin setting")
    file_contains "$REPO_ROOT/plugins/adf/skills/upgrade/manual.md" '"autoUpdate": true' || missing+=("/upgrade's pin step")
    file_contains "$REPO_ROOT/plugins/adf/skills/upgrade/SKILL.md" 'claude plugin install <plugin>@aplyca-v<X-Y-Z> --scope project' \
        || missing+=("/upgrade's commands for each machine")
    file_contains "$REPO_ROOT/docs/SETUP.md" 'claude plugin update adf-dev@aplyca' || missing+=("SETUP.md § Updating updates adf-dev")
    # A machine keeps the marketplace at the ref it was first added with: each one adds it again at the
    # moved pin, restores the settings the commands rewrite, and checks the versions (decision 0090).
    local doc
    for doc in plugins/adf/skills/upgrade/SKILL.md docs/UPGRADING.md; do
        file_contains_literal "$REPO_ROOT/$doc" 'claude plugin marketplace add aplyca/AgenticDevelopmentFramework#v<X.Y.Z> --scope project' \
            || missing+=("$doc: each machine adds the marketplace at the new pin (0090)")
        file_contains_literal "$REPO_ROOT/$doc" 'git restore .claude/settings.json' || missing+=("$doc: restores the settings the commands rewrite (0090)")
        file_contains_literal "$REPO_ROOT/$doc" 'each plugin shows Version: <X.Y.Z>' || missing+=("$doc: checks the installed versions (0090)")
    done
    ! grep -qF 'claude plugin marketplace update aplyca' <(sed -n '/^5\. \*\*Give the developer the commands for each machine/,/^ *```$/p' "$REPO_ROOT/plugins/adf/skills/upgrade/SKILL.md") \
        || missing+=("/upgrade's commands for each machine: a refresh keeps the old ref (0090)")
    ! grep -rqF -e 'carries a new' -e 'move to the pin in their next session' -e 'updates every teammate' \
        "$REPO_ROOT/docs/SETUP.md" "$REPO_ROOT/plugins/adf/README.md" "$REPO_ROOT/plugins/adf/skills" \
        || missing+=("a doc still says autoUpdate carries a moved pin to each machine (0090)")
    # Run where no project declares the marketplace, a user-scope remove uninstalls every plugin from it:
    # each one the docs give runs behind a guard that checks the project declares it (0090).
    local unguarded
    unguarded=$(grep -rn -F 'marketplace remove aplyca --scope user' "$REPO_ROOT/docs/UPGRADING.md" "$REPO_ROOT/docs/SETUP.md" \
        "$REPO_ROOT/README.md" "$REPO_ROOT/ADOPT.md" "$REPO_ROOT/plugins/adf/README.md" "$REPO_ROOT/plugins/adf/skills" \
        | grep -v -F "grep -q '\"aplyca\"' .claude/settings.json && claude plugin marketplace remove aplyca --scope user")
    [ -z "$unguarded" ] || missing+=("a user-scope marketplace remove without the guard: ${unguarded//$REPO_ROOT\//}")
    if [ ${#missing[@]} -eq 0 ]; then
        pass "the pinned marketplace auto-updates, and an upgrade names the commands for each machine, which add the marketplace at the new pin (0090)"
    else
        fail "marketplace auto-update (decision 0041) missing in: ${missing[*]}"
    fi
}

check_install_scope() {
    # Without --scope, `claude plugin marketplace add` and `claude plugin install` default to user
    # scope, which turns the plugin on in every project on the machine. Installs are per project.
    local hits
    hits=$(grep -rnE 'claude plugin (marketplace add|install) ' "$REPO_ROOT/plugins" "$REPO_ROOT/docs" \
        "$SKELETON" "$MODULES_DIR" "$REPO_ROOT/README.md" "$REPO_ROOT/ADOPT.md" 2>/dev/null | grep -vE -- '--scope (project|local)')
    if [ -z "$hits" ]; then
        pass "install commands pass --scope project or local"
    else
        fail "install commands without --scope project/local install for every project: $hits"
    fi
    # Each release is its own marketplace, and a bare plugin name takes whichever marketplace on the
    # machine lists it (decision 0117): every install names its marketplace, outside the decision that
    # records the test.
    hits=$(grep -rnE 'claude plugin install "?(adf|adf-dev|adf-connect) ' "$REPO_ROOT/plugins" "$REPO_ROOT/docs" \
        "$SKELETON" "$MODULES_DIR" "$REPO_ROOT/README.md" "$REPO_ROOT/ADOPT.md" 2>/dev/null \
        | grep -v '/docs/decisions/0117-')
    if [ -z "$hits" ]; then
        pass "install commands name the plugin's marketplace, never a bare plugin (0117)"
    else
        fail "install commands with a bare plugin name take any marketplace that lists it (0117): $hits"
    fi
}

check_install_prompt() {
    # The install prompt is printed in two READMEs; a fix made in one must reach the other.
    local report
    report=$(python3 - "$REPO_ROOT/README.md" "$REPO_ROOT/plugins/adf/README.md" <<'PY'
import sys, textwrap
blocks = []
for path in sys.argv[1:]:
    lines = open(path, encoding="utf-8").read().split("\n")
    try:
        start = next(i for i, l in enumerate(lines) if "<!-- install-prompt:" in l) + 2
        end = next(i for i in range(start, len(lines)) if lines[i].strip() == chr(96) * 3)  # the closing fence
    except StopIteration:
        print(f"{path}: no install prompt")
        continue
    blocks.append(textwrap.dedent("\n".join(lines[start:end])))
if len(blocks) == 2 and blocks[0] != blocks[1]:
    print("the copies in README.md and the plugin's README differ")
PY
)
    if [ -z "$report" ]; then
        pass "install prompt: identical in README.md and the plugin's README"
    else
        fail "install prompt: $report"
    fi
}

check_install_at_release() {
    # Claude Code keeps a machine's copy of a marketplace at the ref it was first added with, and a
    # pin written into the settings later doesn't move it. Added without a ref, it follows the
    # default branch and its unreleased changes, so every documented add names one (decision 0091).
    local missing=() hits prompt
    hits=$(grep -rnE 'marketplace add "?aplyca/AgenticDevelopmentFramework([^#]|$)' "$REPO_ROOT/README.md" "$REPO_ROOT/ADOPT.md" \
        "$REPO_ROOT/docs" "$REPO_ROOT/plugins" "$SKELETON" "$MODULES_DIR" 2>/dev/null | grep -v '/docs/decisions/')
    [ -z "$hits" ] || missing+=("an add of the framework's marketplace names no ref, so the machine follows the default branch: $hits")
    prompt=$(sed -n '/<!-- install-prompt:/,/^ *```$/p' "$REPO_ROOT/README.md")
    grep -qF -- "git ls-remote --tags --refs --sort=-v:refname https://github.com/aplyca/AgenticDevelopmentFramework 'v*'" <<<"$prompt" \
        || missing+=("install prompt: finds the newest release")
    grep -qF 'claude plugin marketplace add aplyca/AgenticDevelopmentFramework#<tag> --scope project' <<<"$prompt" \
        || missing+=("install prompt: adds the marketplace at the newest release")
    ! grep -qF 'marketplace update aplyca' <<<"$prompt" || missing+=("install prompt: a refresh keeps the machine's ref; the add at the tag needs none")
    local doc
    for doc in README.md plugins/adf/README.md docs/SETUP.md; do
        file_contains_literal "$REPO_ROOT/$doc" 'claude plugin marketplace add "aplyca/AgenticDevelopmentFramework#$tag" --scope project' \
            || missing+=("$doc: the commands add the marketplace at the newest release")
    done
    file_contains_literal "$REPO_ROOT/ADOPT.md" 'claude plugin marketplace add aplyca/AgenticDevelopmentFramework#<tag> --scope project' \
        || missing+=("ADOPT.md: adds the marketplace at the newest release")
    ! file_contains_literal "$REPO_ROOT/ADOPT.md" 'marketplace update aplyca' || missing+=("ADOPT.md: no refresh after the add at the tag")
    file_contains_literal "$REPO_ROOT/plugins/adf/skills/adopt/SKILL.md" "This machine's copy of the marketplace is at the pin" \
        || missing+=("/adf:adopt: Step 6 checks the machine's ref against the pin")
    file_contains_literal "$REPO_ROOT/plugins/adf/skills/adopt/SKILL.md" "\`claude plugin update\` isn't enough" \
        || missing+=("/adf:adopt: the fix reinstalls, since an update at the same version keeps the default branch's files")
    if [ ${#missing[@]} -eq 0 ]; then
        pass "the install adds the marketplace at the newest release, and /adf:adopt checks the machine's ref (0091)"
    else
        fail "install at a release (decision 0091): ${missing[*]}"
    fi
}

check_compatibility_pass() {
    # A project's own instructions written before the adoption keep a process of their own ("ask
    # before each commit"), and agents follow it or stall. One pass, beside /adf:adopt, sorts each
    # project line into four classes and shows its table before writing; /adf:adopt runs it where it
    # merges an existing AGENTS.md, CLAUDE.md, or GEMINI.md, /adf:upgrade on every upgrade, and
    # /adf:context-audit reports what it would catch (decision 0099).
    local missing=() pass_file="$REPO_ROOT/plugins/adf/skills/adopt/compatibility.md" class
    local adopt="$REPO_ROOT/plugins/adf/skills/adopt/SKILL.md" upgrade="$REPO_ROOT/plugins/adf/skills/upgrade/SKILL.md"
    if [ ! -f "$pass_file" ]; then
        missing+=("plugins/adf/skills/adopt/compatibility.md is missing")
    else
        for class in '**Project fact**' '**Process the framework owns**' '**Deliberate override**' "**Can't tell**"; do
            file_contains_literal "$pass_file" "| $class |" || missing+=("the pass: the class $class in its table")
        done
        file_contains_literal "$pass_file" '## Show the table, then write' || missing+=("the pass: shows its table before writing")
        file_contains_literal "$pass_file" 'changes no line before that approval' || missing+=("the pass: writes only after the approval")
        file_contains_literal "$pass_file" '## Keep the always-loaded budget' || missing+=("the pass: never grows AGENTS.md with process")
        file_contains_literal "$pass_file" 'CUSTOMIZE note after `AGENTS.md` § Delivery rules' || missing+=("the pass: honors the person-marks-ready override")
        file_contains_literal "$pass_file" 'is a PDR in' || missing+=("the pass: records any other override as a PDR")
        file_contains_literal "$pass_file" '`## Compatibility`' || missing+=("the pass: its table goes in the pull request's body")
        file_contains_literal "$pass_file" 'At an upgrade:' || missing+=("the pass: says which lines an upgrade checks")
        file_contains_literal "$pass_file" "they don't decide their own class" || missing+=("the pass: a hard case decides its line, whatever the session loads")
    fi
    # On a conflict the framework's rule wins by default, each case evaluated on its own (decision 0120).
    file_contains_literal "$pass_file" "**The framework's rule wins by default, and each conflict is evaluated on its own**" || missing+=("the pass: the framework's rule wins a conflict, case by case (0120)")
    for class in "**The framework's rule applies**" '**Both, narrowed**' "**The project's line stays**"; do
        file_contains_literal "$pass_file" "| $class |" || missing+=("the pass: the conflict outcome $class (0120)")
    done
    file_contains_literal "$pass_file" '**A constitution principle is never edited here.**' || missing+=("the pass: a constitution principle takes its own amendment (0120)")
    file_contains_literal "$upgrade" "**On a conflict, the framework's rule wins by default, case by case**" || missing+=("/adf:upgrade: the ground rule on conflicts (0120)")
    file_contains_literal "$upgrade" "isn't reapplied by default" || missing+=("/adf:upgrade Bucket 2: evaluates a customization that contradicts a framework rule (0120)")
    file_contains_literal "$adopt" "<this skill's base directory>/compatibility.md" || missing+=("/adf:adopt: names the pass in Step 2, beside the facts table")
    file_contains_literal "$adopt" 'merges by the compatibility table' || missing+=("/adf:adopt: merges an existing AGENTS.md or rule by the table")
    [ "$(grep -c 'Sort it by' "$(dirname "$adopt")/ai-tools.md")" -ge 2 ] || missing+=("/adf:adopt: sorts an existing CLAUDE.md and GEMINI.md by the table (ai-tools.md, 0098)")
    file_contains_literal "$adopt" 'compatibility table under `## Compatibility`' || missing+=("/adf:adopt: the pull request's body carries the table")
    file_contains_literal "$adopt" "**The project's old process lines don't set this run's stops**" || missing+=("/adf:adopt: a ground rule keeps the old CLAUDE.md's process lines from setting the run's stops")
    file_contains_literal "$pass_file" 'the table decides the rest of the run' || missing+=("the pass: once approved, the table decides the rest of the run")
    file_contains_literal "$adopt" '**Without a remote,** in a new project or an existing one' || missing+=("/adf:adopt: Step 7 shows the PR body without a remote, in any project")
    file_contains_literal "$upgrade" "<this skill's base directory>/../adopt/compatibility.md" || missing+=("/adf:upgrade: names the adopt skill's pass")
    file_contains_literal "$upgrade" 'The compatibility pass, on every upgrade' || missing+=("/adf:upgrade: runs the pass on every upgrade")
    [ "$(grep -c '## Compatibility' "$upgrade")" -ge 2 ] || missing+=("/adf:upgrade: both deliveries list the table in the pull request's body")
    file_contains_literal "$REPO_ROOT/plugins/adf/skills/upgrade/manual.md" 'compatibility pass' || missing+=("/adf:upgrade manual procedure: runs the pass")
    file_contains_literal "$SKILLS_DIR/context-audit/SKILL.md" '**Process the framework owns** (decision 0099)' || missing+=("/adf:context-audit: the PROCESS finding")
    file_contains_literal "$WORKFLOWS_DIR/deep-context-audit.js" "'PROCESS'" || missing+=("/adf:deep-context-audit: the PROCESS finding")
    file_contains_literal "$REPO_ROOT/ADOPT.md" 'compatibility pass' || missing+=("ADOPT.md: in step with /adf:adopt's pass")
    if [ ${#missing[@]} -eq 0 ]; then
        pass "the compatibility pass: four classes, the table before writing, run by /adf:adopt and every /adf:upgrade, reported by /adf:context-audit (0099)"
    else
        fail "compatibility pass (decision 0099): ${missing[*]}"
    fi
}

check_english() {
    # Everything in the repository is in English (CONTRIBUTING.md § Ground rules): adopting teams of
    # any language read it, and agents follow one language more consistently.
    git -C "$REPO_ROOT" rev-parse --is-inside-work-tree >/dev/null 2>&1 || return 0
    local hits
    # This check names the words it looks for, so it skips its own file.
    hits=$(git -C "$REPO_ROOT" ls-files -z -- '*.md' '*.mdc' '*.sh' '*.js' '*.json' '*.py' '*.jq' '*.yml' '*.yaml' ':!evals/static/check-skills.sh' | REPO_ROOT="$REPO_ROOT" python3 -c '
import os, re, sys
spanish = re.compile(r"[áíóúñÁÍÓÚÑ¿¡]|\b(también|según|además|herramienta|desarrollo|cómo|qué|está|nuestr[oa]s?)\b", re.I)
for path in sys.stdin.read().split("\0"):
    if not path:
        continue
    try:
        lines = open(os.path.join(os.environ["REPO_ROOT"], path), encoding="utf-8").read().split("\n")
    except (OSError, UnicodeDecodeError):
        continue
    for number, line in enumerate(lines, 1):
        if spanish.search(line):
            print(f"{path}:{number}")
            break
' 2>/dev/null)
    if [ -z "$hits" ]; then
        pass "language: every file is in English"
    else
        fail "language: Spanish text — write it in English (CONTRIBUTING.md § Ground rules)" "$(echo "$hits" | tr '\n' ' ')"
    fi
}

check_dev_env_templates() {
    # Decision 0032: the stack /dev-env writes from its templates keeps the local-environment
    # conventions — and the scripts any module or skill ships run on macOS's bash 3.2.
    local problems
    problems=$(python3 - "$REPO_ROOT" <<'PY'
import glob, os, re, sys
root = sys.argv[1]
tpl = os.path.join(root, "plugins", "adf-dev", "skills", "dev-env", "templates")
def read(rel):
    with open(os.path.join(tpl, rel), encoding="utf-8") as f:
        return f.read()
files = ["compose.yaml", "Makefile", "ops/docker/Makefile", "ops/native/Makefile", ".env.example",
         "ops/docker/guard.sh", "ops/docker/launch-json.sh", "ops/native/native.sh", "ops/docker/web/Dockerfile",
         "ops/docker/web/Dockerfile.dockerignore"]
missing = [f for f in files if not os.path.isfile(os.path.join(tpl, f))]
for f in missing:
    print(f"templates/{f} is missing")
if missing:
    sys.exit()
for script in ("ops/docker/guard.sh", "ops/docker/launch-json.sh", "ops/native/native.sh"):
    if not os.access(os.path.join(tpl, script), os.X_OK):
        print(f"templates/{script} isn't executable")

declared = {m.group(1): m.group(2) for m in re.finditer(r"^([A-Z_][A-Z0-9_]*)=(.*)$", read(".env.example"), re.M)}
for name, value in declared.items():
    if (name.endswith("_PORT") or name == "COMPOSE_PROJECT_NAME") and value:
        print(f".env.example: {name} has a value — empty lets Docker pick the port and the folder name the project")

compose = [l for l in read("compose.yaml").split("\n") if not l.lstrip().startswith("#")]
text = "\n".join(compose)
for key in ("env_file:", "container_name:"):
    if key in text:
        print(f"compose.yaml uses {key}")
if re.search(r"^name:", text, re.M):
    print("compose.yaml has a top-level name:")
for var in sorted(set(re.findall(r"[$][{]([A-Z_][A-Z0-9_]*)", text)) - set(declared)):
    print(f"compose.yaml uses the variable {var}, which .env.example doesn't declare")
for image in re.findall(r"^\s*image:\s*(\S+)", text, re.M):
    if ":" not in image or image.endswith(":latest"):
        print(f"compose.yaml: image {image} isn't pinned")
services, current, in_ports = {}, None, False
for line in compose:
    if re.match(r"^  [a-z][\w-]*:\s*$", line):
        current = line.strip()[:-1]
        services[current] = ""
    elif current and line.startswith("    "):
        services[current] += line + "\n"
    elif line and not line.startswith(" "):
        current = None
for name, body in services.items():
    for port in re.findall(r"^      - (.+)$", body.split("    ports:\n", 1)[1].split("\n    ", 1)[0], re.M) if "    ports:\n" in body else []:
        if not re.fullmatch(r'"127[.]0[.]0[.]1:[$][{][A-Z_][A-Z0-9_]*_PORT:-[}]:[0-9]+"', port.strip()):
            print(f"compose.yaml: {name} publishes {port.strip()}, not on 127.0.0.1 from an empty <NAME>_PORT")
    for dep, condition in re.findall(r"^      ([\w-]+):\n        condition: (\S+)", body, re.M):
        if condition != "service_healthy" or "healthcheck:" not in services.get(dep, ""):
            print(f"compose.yaml: {name} waits for {dep} without a healthcheck it waits on")

make = read("Makefile")
if not re.search(r"^\.DEFAULT_GOAL := help$", make, re.M):
    print("Makefile: help isn't the default target")
if not re.search(r"^include \$\(MODE_FILE\)$", make, re.M):
    print("Makefile doesn't load the mode's file (ops/<mode>/Makefile, decision 0034)")
# The templates are an example of the skill's specification: each mode's file, with the shared
# tasks, defines every task its C3 table requires (decision 0034).
spec_path = os.path.join(os.path.dirname(tpl), "SPECIFICATION.md")
spec = open(spec_path, encoding="utf-8").read() if os.path.isfile(spec_path) else ""
skill = open(os.path.join(os.path.dirname(tpl), "SKILL.md"), encoding="utf-8").read()
if not spec:
    print("dev-env has no SPECIFICATION.md")
elif "SPECIFICATION.md" not in skill:
    print("dev-env's SKILL.md doesn't send the agent to SPECIFICATION.md")
c3 = spec.split("- **C3.**", 1)[1].split("- **C4.**", 1)[0] if "- **C3.**" in spec else ""
required = re.findall(r"^\s*\| `([a-z][a-z-]*)` \|", c3, re.M)
if len(required) < 9:
    print("SPECIFICATION.md: C3 doesn't list the tasks every mode defines")
shared = set(re.findall(r"^([a-z][a-z-]*):", make, re.M))
for mode in ("docker", "native"):
    targets = shared | set(re.findall(r"^([a-z][a-z-]*):", read(f"ops/{mode}/Makefile"), re.M))
    for target in ["help", "env"] + required:
        if target not in targets:
            print(f"ops/{mode}/Makefile: no {target} target, which SPECIFICATION.md C3 requires")
make = "\n".join([make, read("ops/docker/Makefile"), read("ops/native/Makefile")])
for bad, why in ((r"^\.ONESHELL", ".ONESHELL"), (r"!=", "!="), (r"[$][(]file ", "the file function"), (r"^\s*-?include\s+\.env", "include .env"),
                 (r"^export\s*$", "a bare export"), (r"^\.EXPORT_ALL_VARIABLES", ".EXPORT_ALL_VARIABLES"),
                 (r"^export\s+[A-Z_]*(PORT|KEY|SECRET|TOKEN|PASSWORD)", "an export of a value from .env")):
    if re.search(bad, make, re.M):
        print(f"Makefile uses {why}, which GNU make 3.81 lacks or which leaks .env")
if re.search(r"^ +\S", "\n".join(l for l in make.split("\n") if not l.startswith("#") and "=" not in l.split(":")[0]), re.M):
    print("Makefile: a recipe line is indented with spaces, not a tab")
for logs in re.finditer(r"^logs:.*\n((?:\t.*\n)+)", make, re.M):
    if not re.search(r"--tail \d+", logs.group(1)) or re.search(r"(^|\s)(-f|--follow)(\s|$)", logs.group(1)):
        print("Makefile: logs must show the last lines and never follow")

bash4 = re.compile(r"declare -A|\bmapfile\b|\breadarray\b|\$\{\w+(,,|\^\^)|\|&|&>>|\bcoproc\b")
scripts = glob.glob(os.path.join(root, "modules", "*", "files", "**", "*.sh"), recursive=True)
scripts += glob.glob(os.path.join(root, "plugins", "*", "skills", "**", "*.sh"), recursive=True)
for script in sorted(scripts):
    for n, line in enumerate(open(script, encoding="utf-8"), 1):
        if not line.lstrip().startswith("#") and bash4.search(line):
            print(f"{os.path.relpath(script, root)}:{n} needs bash 4, and macOS has 3.2")
PY
)
    if [ -z "$problems" ]; then
        pass "dev-env templates: an example of its SPECIFICATION.md — compose.yaml, the Makefile and both mode files, and .env.example (0032, 0034); shipped scripts run on bash 3.2"
    else
        fail "dev-env templates" "$(echo "$problems" | tr '\n' ';')"
    fi
}

check_upgrade() {
    # The scripted upgrade's data (decision 0046): every file the skeleton and the modules give a
    # project has a bucket, every bucket entry is in docs/UPGRADING.md, and the changelog's Migration
    # text and scripts/migrations/ name each other — from the first release that has the script.
    local out
    out=$(python3 - "$REPO_ROOT" <<'PY'
import fnmatch, glob, json, os, re, sys
root = sys.argv[1]
data = json.load(open(os.path.join(root, "scripts", "upgrade-buckets.json")))
patterns = data["merge"] + data["overwrite"] + data["project-owned"]
problems = []
for top in [os.path.join(root, "skeleton")] + sorted(glob.glob(os.path.join(root, "modules", "*", "files"))):
    for directory, _, files in os.walk(top):
        for f in files:
            rel = os.path.relpath(os.path.join(directory, f), top)
            if not any(fnmatch.fnmatchcase(rel, p) for p in patterns):
                problems.append(f"{os.path.relpath(os.path.join(directory, f), root)} has no bucket in scripts/upgrade-buckets.json")
guide = open(os.path.join(root, "docs", "UPGRADING.md"), encoding="utf-8").read()
for p in patterns:
    if f"`{p}`" not in guide:
        problems.append(f"scripts/upgrade-buckets.json's `{p}` isn't in docs/UPGRADING.md's taxonomy")
changelog = open(os.path.join(root, "CHANGELOG.md"), encoding="utf-8").read()
named = set(re.findall(r"scripts/migrations/((?:v\d+\.\d+\.\d+|unreleased)/\d\d-[a-z0-9-]+\.py)", changelog))
for section in re.split(r"^## ", changelog, flags=re.M)[1:]:
    heading = section.split("\n", 1)[0]
    m = re.match(r"v(\d+)\.(\d+)\.(\d+)", heading)
    if not (heading.startswith("Unreleased") or (m and tuple(map(int, m.groups())) > (2, 4, 0))):
        continue
    for chunk in re.split(r"^- \*\*", section, flags=re.M)[1:]:
        title = " ".join(chunk.split("**", 1)[0].split())
        for line in re.findall(r"^.*\*\*[^*\n]*[Mm]igration[^*\n]*\*\*.*$", chunk, re.M):
            if "scripts/migrations/" not in chunk and "by hand" not in chunk:
                problems.append(f"CHANGELOG ({heading[:20]}): \"{title[:60]}\" has Migration text that names neither a script nor \"by hand\"")
                break
on_disk = {os.path.relpath(p, os.path.join(root, "scripts", "migrations"))
           for p in glob.glob(os.path.join(root, "scripts", "migrations", "*", "*.py"))}
for rel in sorted(on_disk - named):
    problems.append(f"scripts/migrations/{rel} isn't named by any CHANGELOG entry")
for rel in sorted(named - on_disk):
    problems.append(f"CHANGELOG names scripts/migrations/{rel}, which doesn't exist")
for rel in sorted(on_disk):
    if not re.fullmatch(r"(v\d+\.\d+\.\d+|unreleased)/\d\d-[a-z0-9-]+\.py", rel):
        problems.append(f"scripts/migrations/{rel} isn't <version>/NN-<slug>.py")
print("\n".join(problems))
PY
)
    if [ -z "$out" ]; then
        pass "upgrade: every skeleton and module file has a bucket, the buckets match docs/UPGRADING.md, and the changelog names each migration"
    else
        while IFS= read -r line; do fail "upgrade: $line"; done <<< "$out"
    fi
}

check_no_tracked_junk() {
    git -C "$REPO_ROOT" rev-parse --is-inside-work-tree >/dev/null 2>&1 || return 0
    local hits
    hits=$(git -C "$REPO_ROOT" ls-files | grep -E '(^|/)__pycache__/|\.py[cod]$|(^|/)\.DS_Store$|(^|/)Thumbs\.db$|\.swp$|(^|/)\.claude/settings\.local\.json$|(^|/)\.claude/worktrees/|(^|/)\.env(\.[^/]*)?$' | grep -v '\.env\.example$' | tr '\n' ' ')
    if [ -z "$hits" ]; then
        pass "no bytecode, OS files, local settings, worktrees, or env files are committed"
    else
        fail "committed files that .gitignore should keep out: $hits"
    fi
}

check_directory_rules() {
    git -C "$REPO_ROOT" rev-parse --is-inside-work-tree >/dev/null 2>&1 || return 0
    local links bad
    links=$(git -C "$REPO_ROOT" ls-files -s | awk '$1 == "120000" { print $4 }' | tr '\n' ' ')
    # The Claude Directory refuses a command whose file the shell computes, and inline programs: the
    # plugin's hooks name every file they load or run literally, and keep programs in files.
    bad=$(python3 - "$REPO_ROOT/plugins" <<'PY'
import glob, json, os, re, sys
hooks_dirs = sorted(glob.glob(os.path.join(sys.argv[1], "*", "hooks")))
for hooks_dir in hooks_dirs:
    wiring = os.path.join(hooks_dir, "hooks.json")
    if not os.path.exists(wiring):
        continue
    wired = json.load(open(wiring))
    for group in wired.get("hooks", {}).values():
        for entry in group:
            for hook in entry["hooks"]:
                if not re.fullmatch(r'"\$\{CLAUDE_PLUGIN_ROOT\}/hooks/[a-z-]+\.sh"', hook["command"]):
                    print(f"{os.path.relpath(wiring, sys.argv[1])}: {hook['command']}")
command = r'(?:^|[|;&({`]|\$\(|\bthen\b|\bdo\b|\belse\b)\s*'  # where a program name starts a command
rules = [
    (r'^\s*(\.|source)\s+(?!"\$\{CLAUDE_PLUGIN_ROOT\}/hooks/_lib\.sh"$)', "sources a computed path"),
    (r'\$HOOKS_DIR|dirname "\$0"|BASH_SOURCE', "computes the hooks folder"),
    (command + r'(awk|sed|perl|ruby|node)\b', "runs an inline program"),
    (command + r'python3?\s+(-c\b|-\s)', "runs inline Python"),
    (command + r'(ba)?sh\s+-c\b', "runs an inline shell program"),
    (r"<<-?\s*'?[A-Z]+'?\s*$", "feeds a program a here-document"),
    (command + r'jq\b(?!.*\s-f\s)', "runs an inline jq program"),
    (r'(^|[\s(])"?\$[{A-Za-z_][^"\s]*"?/\*', "lists files with a wildcard"),
    (r'\*/\*', "has a */* wildcard"),
    (r"-name\s+'[^']*\*", "has a find -name wildcard"),
    (r'\{\d*,\d*\}', "has a brace pattern"),
    (r'(^|[^<>&0-9])(>>?|<)\s*"?\$', "redirects to or from a computed path"),
    (r'\bcd\s+"\$\(', "changes into a computed directory"),
    (r'\b(jq|python3?)\b[^|]*\s"\$(?!1"|\{CLAUDE_PLUGIN_ROOT\})', "hands a program interpreter a computed path"),
    (r'\$\{TMPDIR:-/tmp\}', "builds a path from a defaulted variable"),
    (r'>\.', "has a greater-than sign before a period, read as a redirect to the folder"),
]
for path in sorted(p for d in hooks_dirs for p in glob.glob(os.path.join(d, "*.sh"))):
    for number, line in enumerate(open(path, encoding="utf-8"), 1):
        if line.lstrip().startswith("#"):
            continue
        for pattern, what in rules:
            if re.search(pattern, line):
                print(f"{os.path.relpath(path, sys.argv[1])}:{number} {what}")
PY
)
    bad+=$(git -C "$REPO_ROOT" grep -n -F '${CLAUDE_PLUGIN_ROOT}/..' -- plugins | sed 's/$/ reaches outside the plugin/')
    if [ -z "$links" ] && [ -z "$bad" ]; then
        pass "the Claude Directory's checks: no symlinks; the plugin's hooks name every file they load or run literally, with no inline programs; nothing reaches outside the plugin"
    else
        fail "the Claude Directory's checks: symlinks [$links] ${bad//$'\n'/; }"
    fi
}

# ─── Main ──────────────────────────────────────────────────────────────────

echo ""
echo "Static evals — framework structural checks"
echo "==========================================="
echo ""

for skill_dir in "$SKILLS_DIR"/*/; do
    [ -d "$skill_dir" ] || continue
    check_skill_frontmatter "$skill_dir"
    check_skill_has_steps_or_phases "$skill_dir"
    check_skill_discipline "$skill_dir"
done
check_outward_skills_user_invoked
check_skill_size

echo ""
for agent_file in "$AGENTS_DIR"/*/agent.md; do
    check_agent "$agent_file"
done
check_agent_descriptions_not_misleading

echo ""
for workflow in "$WORKFLOWS_DIR"/*.js "$REPO_ROOT"/plugins/*/workflows/*.js; do
    [ -f "$workflow" ] && check_workflow "$workflow"
done

echo ""
check_settings
check_hook_scripts_syntax
check_hook_defaults
check_cost_ratios
check_instruction_files
check_agents_md_workflow
check_git_workflow_prefixes

echo ""
check_workflow_integrity

echo ""
check_spec_templates

echo ""
check_links
check_modules
check_marketplace_snippets
check_marketplace_auto_update
check_packaged_plugin
check_plugin_workflow_paths
check_plugin_committed_paths
check_builtin_names
check_module_plugins
check_install_scope
check_install_prompt
check_install_at_release
check_compatibility_pass
check_lanes
check_practices
check_spec_records
check_found_along_the_way
check_plugin
check_skill_reference_files
check_host_parity
check_host_templates
check_dev_env_templates
check_upgrade
check_no_tracked_junk
check_english
check_directory_rules

echo ""
echo "==========================================="
echo "Results: $PASS passed, $FAIL failed"
echo ""

[ "$FAIL" -gt 0 ] && exit 1
exit 0
