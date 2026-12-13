# Shared helpers for the hook scripts in this directory. Sourced, never executed.
# Claude Code passes each hook its event as JSON on stdin; exit 2 blocks a PreToolUse call and
# feeds stderr back to Claude (for PostToolUse, the tool already ran and stderr reaches Claude).

HOOKS_DIR="${CLAUDE_PLUGIN_ROOT}/hooks"

# The plugin's copy of a hook (adf, decision 0016) acts only in a packaged project — the stamp
# on AGENTS.md's first line says `install: packaged` (on CLAUDE.md's, in a project adopted before
# decision 0024). A committed project runs its own copies from its settings, and a project that hasn't
# adopted the framework runs none.
stamped_packaged() { head -n 1 "$1" 2>/dev/null | grep -q 'install: packaged'; }
if [ -n "${CLAUDE_PROJECT_DIR:-}" ] &&
  [ "$(cd "${CLAUDE_PLUGIN_ROOT}/hooks" && pwd -P)" != "$(cd "$CLAUDE_PROJECT_DIR/.claude/hooks" 2>/dev/null && pwd -P)" ] &&
  ! stamped_packaged "$CLAUDE_PROJECT_DIR/AGENTS.md" && ! stamped_packaged "$CLAUDE_PROJECT_DIR/CLAUDE.md"; then
  exit 0
fi

# The skeleton config.sh's values, so a project file that lacks a key behaves as the default does
# (the static checks compare the two).
PROTECTED_BRANCHES="main master"
APPEND_ONLY_GLOBS=""
GENERATED_GLOBS="package-lock.json npm-shrinkwrap.json pnpm-lock.yaml yarn.lock bun.lock bun.lockb poetry.lock uv.lock Pipfile.lock Gemfile.lock composer.lock Cargo.lock go.sum"
ENV_TEMPLATE=""
ENV_IGNORE="NODE_ENV CI HOME PATH PWD USER SHELL TERM TZ LANG MODE DEV PROD SSR BASE_URL"
ENV_CHECK_EXCLUDE="*.test.* *.spec.* *_test.* test_*.py tests/* */tests/* */__tests__/* docs/* *.md"
CAREFUL_GLOBS=".github/workflows/* .gitlab-ci.yml .gitlab/ci/* .githooks/* .husky/* .claude/settings.json .claude/hooks/*"
TRIAGE_FIRST="1"
HUB_READONLY="1"
APPROVE_WORKTREE_MOVE="1"
PR_STATE="1"
PR_WATCH_HOURS="8"
SESSION_TITLE="1"
APPROVE_STATUS_MOVE=""
STATUS_MOVE_FIELDS="task_id status"
SPECS_DIR="specs"
# in_words <word> <space-separated list> — exact membership.
in_words() {
  case " $2 " in *" $1 "*) return 0 ;; esac
  return 1
}

# is_protected_branch <branch> — whether a word of PROTECTED_BRANCHES matches it, each word a shell
# glob: "main release/*" protects release/1.0 too.
is_protected_branch() {
  local branch="$1" pattern
  [ -n "$branch" ] || return 1
  set -f
  for pattern in $PROTECTED_BRANCHES; do
    # shellcheck disable=SC2254 # the pattern is meant to match as a glob
    case "$branch" in $pattern) set +f; return 0 ;; esac
  done
  set +f
  return 1
}

# read_settings <file> <KEY>… — set each listed KEY from its KEY=value line. The file is data and
# never runs: double- or single-quoted or bare values, indentation and trailing comments.
read_settings() {
  local file="$1" line setting value
  shift
  while IFS= read -r line || [ -n "$line" ]; do
    line="${line#"${line%%[![:space:]]*}"}"
    setting="${line%%=*}"
    [[ $setting =~ ^[A-Z_][A-Z0-9_]*$ ]] || continue
    in_words "$setting" "$*" || continue
    value="${line#*=}"
    case "$value" in
      \"*) value="${value#\"}" && value="${value%%\"*}" ;;
      \'*) value="${value#\'}" && value="${value%%\'*}" ;;
      *) value="${value%%[[:space:]]*}" ;;
    esac
    printf -v "$setting" '%s' "$value"
  done < <(cat "$file")
}
# worktree_settings <root> — print the parallel-agents module's settings file in <root>: ops/agent/,
# or scripts/agent/ in a project that hasn't moved it there yet (decision 0032). Fails with neither.
worktree_settings() {
  local dir
  for dir in ops/agent scripts/agent; do
    if [ -f "$1/$dir/worktree.conf" ]; then
      printf '%s\n' "$1/$dir/worktree.conf"
      return 0
    fi
  done
  return 1
}

# The settings sit next to the scripts in a committed install. In the packaged install (the
# adf plugin, decision 0016) the scripts come from the plugin and the settings stay the
# project's: .claude/hooks/config.sh under CLAUDE_PROJECT_DIR.
for config in "${CLAUDE_PLUGIN_ROOT}/hooks/config.sh" "${CLAUDE_PROJECT_DIR:+$CLAUDE_PROJECT_DIR/.claude/hooks/config.sh}"; do
  if [ -n "$config" ] && [ -f "$config" ]; then
    read_settings "$config" PROTECTED_BRANCHES APPEND_ONLY_GLOBS GENERATED_GLOBS CAREFUL_GLOBS TRIAGE_FIRST \
      HUB_READONLY APPROVE_WORKTREE_MOVE PR_STATE PR_WATCH_HOURS SESSION_TITLE APPROVE_STATUS_MOVE STATUS_MOVE_FIELDS ENV_TEMPLATE ENV_IGNORE \
      ENV_CHECK_EXCLUDE SPECS_DIR
    break
  fi
done
unset config

HOOK_INPUT="$(cat)"

# json_get <.dotted.path> — print a string field of the hook input, or nothing.
json_get() {
  if command -v jq >/dev/null 2>&1; then
    printf '%s' "$HOOK_INPUT" | jq -r --arg path "$1" -f "${CLAUDE_PLUGIN_ROOT}/hooks/json-get.jq" 2>/dev/null
  elif command -v python3 >/dev/null 2>&1; then
    printf '%s' "$HOOK_INPUT" | python3 "${CLAUDE_PLUGIN_ROOT}/hooks/json-get.py" "$1"
  else
    echo "$(basename "$0"): install jq or python3 to enable this hook" >&2
    exit 1
  fi
}

# json_file_get <.dotted.path> <file> — print a string field of a JSON file, or nothing.
json_file_get() {
  [ -f "$2" ] || return 0
  local text
  text="$(cat -- "$2" 2>/dev/null)"
  if command -v jq >/dev/null 2>&1; then
    printf '%s' "$text" | jq -r --arg path "$1" -f "${CLAUDE_PLUGIN_ROOT}/hooks/json-get.jq" 2>/dev/null
  elif command -v python3 >/dev/null 2>&1; then
    printf '%s' "$text" | python3 "${CLAUDE_PLUGIN_ROOT}/hooks/json-get.py" "$1"
  fi
}

# tool_input_keys — print the top-level field names of the tool call's input, one per line.
tool_input_keys() {
  if command -v jq >/dev/null 2>&1; then
    printf '%s' "$HOOK_INPUT" | jq -r -f "${CLAUDE_PLUGIN_ROOT}/hooks/tool-input-keys.jq" 2>/dev/null
  elif command -v python3 >/dev/null 2>&1; then
    printf '%s' "$HOOK_INPUT" | python3 "${CLAUDE_PLUGIN_ROOT}/hooks/tool-input-keys.py"
  fi
}

# path_matches <path-relative-to-root> <glob> — no "/" in the glob matches the file name only.
path_matches() {
  if [ "${2#*/}" != "$2" ]; then
    [[ $1 == $2 ]]
  else
    [[ ${1##*/} == $2 ]]
  fi
}

# matches_any <path-relative-to-root> <space-separated globs>
matches_any() {
  local glob
  set -f
  for glob in $2; do
    if path_matches "$1" "$glob"; then
      set +f
      return 0
    fi
  done
  set +f
  return 1
}

# physical_path <path> — the path with symlinks resolved, such as macOS's temporary folder, even
# when the file or its parent directories don't exist yet. Git reports physical paths, so paths must
# be compared in the same form.
physical_path() {
  local path="$1" rest=""
  while [ ! -d "$path" ] && [ "$path" != "/" ]; do
    rest="/$(basename "$path")$rest"
    path="$(dirname "$path")"
  done
  printf '%s%s' "$(cd "$path" && pwd -P)" "$rest"
}

# repo_root_for <path> — the git toplevel that contains a file or directory, or nothing.
repo_root_for() {
  local dir="$1"
  [ -d "$dir" ] || dir="$(dirname "$dir")"
  while [ ! -d "$dir" ] && [ "$dir" != "/" ]; do dir="$(dirname "$dir")"; done
  git -C "$dir" rev-parse --show-toplevel 2>/dev/null
}

# repo_relative <file path> — set file_path (absolute and physical; a relative one is read from
# the event's cwd), root (its git toplevel, physical), and relative (the path inside root). Fails
# outside a repository.
repo_relative() {
  local cwd
  file_path="$1"
  case "$file_path" in
    /*) ;;
    *)
      cwd="$(json_get '.cwd')"
      [ -d "$cwd" ] || cwd="$PWD"
      file_path="$cwd/$file_path"
      ;;
  esac
  file_path="$(physical_path "$file_path")"
  root="$(repo_root_for "$file_path")"
  [ -n "$root" ] || return 1
  root="$(physical_path "$root")"
  relative="${file_path#"$root"/}"
}

# transcript_replies — the visible text of this session's replies, as the developer saw them, from
# the event's transcript; nothing when it names none.
transcript_replies() {
  local transcript
  transcript="$(json_get '.transcript_path')"
  [ -n "$transcript" ] && [ -f "$transcript" ] || return 0
  if command -v jq >/dev/null 2>&1; then
    cat "$transcript" | jq -r -f "${CLAUDE_PLUGIN_ROOT}/hooks/transcript-text.jq" 2>/dev/null
  else
    cat "$transcript" | python3 "${CLAUDE_PLUGIN_ROOT}/hooks/transcript-text.py" 2>/dev/null
  fi
}

# lane_pattern <names> — an extended regex for a lane named within a few characters of the word:
# "Fast lane", "lane: careful". <names> is an alternation, e.g. "fast|careful|full".
lane_pattern() {
  printf '(%s)[^a-z]?[^a-z]?[^a-z]?lane|lane[^a-z]?[^a-z]?[^a-z]?[^a-z]?[^a-z]?[^a-z]?[^a-z]?[^a-z]?(%s)' "$1" "$1"
}

# in_project <file path> — whether the file is in the session's repository: the event's cwd's, or
# the project's. Sets file_path, root, and relative (repo_relative).
in_project() {
  local cwd here project
  repo_relative "$1" || return 1
  cwd="$(json_get '.cwd')"
  for here in "$cwd" "${CLAUDE_PROJECT_DIR:-}"; do
    [ -n "$here" ] && [ -d "$here" ] || continue
    project="$(repo_root_for "$here")"
    [ -n "$project" ] && [ "$(physical_path "$project")" = "$root" ] && return 0
  done
  return 1
}

# block <reason> — stop the call. The hook is named, not its path: the scripts run from .claude/hooks/
# in a committed install and from the adf plugin in a packaged one.
block() {
  echo "Blocked by the $(basename "$0" .sh) hook: $1" >&2
  exit 2
}
