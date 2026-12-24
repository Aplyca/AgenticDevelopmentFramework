#!/usr/bin/env bash
# SessionStart hook. Prints a few lines of orientation that Claude Code adds to the session's
# context: which checkout this is, the branch, and the spec folder that branch belongs to — the
# facts an agent needs for its first step (triage) and that it would otherwise guess or re-derive.
# Claude Code runs it again after a compaction, when it also says where the run stands (decision 0098).
set -uo pipefail
source "${CLAUDE_PLUGIN_ROOT}/hooks/_lib.sh"

cwd="$(json_get '.cwd')"
[ -d "$cwd" ] || cwd="${CLAUDE_PROJECT_DIR:-$PWD}"
root="$(git -C "$cwd" rev-parse --show-toplevel 2>/dev/null)" || exit 0
event_source="$(json_get '.source')" # startup, resume, clear, or compact

branch="$(git -C "$root" symbolic-ref --short -q HEAD 2>/dev/null || echo "detached HEAD")"
git_dir="$(git -C "$root" rev-parse --absolute-git-dir 2>/dev/null)"
common_dir="$(git -C "$root" rev-parse --git-common-dir 2>/dev/null)"
changes="$(git -C "$root" status --porcelain 2>/dev/null | wc -l | tr -d ' ')"

echo "Session context (the session-context hook):"
# Git reports the main checkout's git dir and common dir alike (.git), a linked worktree's apart.
if [ "$(git -C "$root" rev-parse --git-dir 2>/dev/null)" = "$common_dir" ]; then
  checkout="main checkout"
else
  checkout="linked worktree"
fi
echo "- ${checkout}: $root — branch $branch, $changes uncommitted change(s)"

# Claude Code reads AGENTS.md only when no CLAUDE.md or CLAUDE.local.md is in the project or a folder
# above it (decision 0024). Such a file replaces this project's instructions with no error, so say so —
# unless a CLAUDE.md here still imports AGENTS.md, or the developer's settings load both.
if [ -f "$root/AGENTS.md" ] && ! grep -q '^@AGENTS.md' "$root/CLAUDE.md" 2>/dev/null &&
  ! grep -q 'claude-md-and-agents-md' "$HOME/.claude/settings.json" 2>/dev/null; then
  dir="$root"
  while :; do
    for name in CLAUDE.md CLAUDE.local.md .claude/CLAUDE.md; do
      [ -f "$dir/$name" ] && [ "$dir/$name" != "$HOME/.claude/CLAUDE.md" ] || continue
      echo "- $dir/$name replaces this project's AGENTS.md: Claude Code reads AGENTS.md only when no CLAUDE.md or CLAUDE.local.md is here or above. Read AGENTS.md now, and tell the developer: move or remove that file, or set Project instructions to claude-md-and-agents-md in /config."
      break 2
    done
    [ "$dir" = "/" ] && break
    dir="$(dirname "$dir")"
  done
fi

if is_protected_branch "$branch"; then
  echo "- $branch is protected: create a work branch (<type>/<slug>) before changing anything."
fi

# A branch joins its spec folder by slug: feat/newsletter-signup → specs/007-newsletter-signup/, and a
# change request's branch (feat/newsletter-signup-topics) joins the longest folder slug it starts with.
slug="${branch#*/}"
if [ "$slug" != "$branch" ] && [ -d "$root/$SPECS_DIR" ]; then
  spec_dir=""
  best=0
  while IFS= read -r dir; do
    folder_slug="${dir##*/}"
    [ "${folder_slug:0:1}" != "." ] && [ -f "$dir/spec.md" ] || continue
    [[ $folder_slug =~ ^[0-9]+-(.*)$ ]] && folder_slug="${BASH_REMATCH[1]}"
    if [ "$slug" = "$folder_slug" ] || [ "${slug#"$folder_slug"-}" != "$slug" ]; then
      if [ "${#folder_slug}" -gt "$best" ]; then
        spec_dir="$dir"
        best="${#folder_slug}"
      fi
    fi
  done < <(find "$root/$SPECS_DIR" -mindepth 1 -maxdepth 1 -type d 2>/dev/null)
  if [ -n "$spec_dir" ]; then
    status="" status_line='^status:[[:space:]]*([a-z-]+)'
    [[ "$(grep -m 1 -E "$status_line" "$spec_dir/spec.md")" =~ $status_line ]] && status="${BASH_REMATCH[1]}"
    echo "- Spec folder for this branch: ${spec_dir#"$root"/}/ (status: ${status:-unknown})"
    # A compaction drops which phase or skill was running; the folder still says where the run stands
    # (decision 0098). A line it can't read stays unsaid (0096).
    if [ "$event_source" = "compact" ]; then
      next="" ticked="" task_line='^- \[([ xX])\] (T[0-9]+)(.*)$'
      while IFS= read -r line || [ -n "$line" ]; do
        [[ $line =~ $task_line ]] || continue # a struck-through task (~~T005~~) is neither
        if [ "${BASH_REMATCH[1]}" != " " ]; then ticked=1 && continue; fi
        title="${BASH_REMATCH[3]# \[P\]}"
        title="${title# — }" && title="${title%% (test:*}" && title="${title%% (→*}"
        next="${BASH_REMATCH[2]}${title:+ — $title}"
        break
      done < <(cat "$spec_dir/tasks.md" 2>/dev/null)
      if [ -n "$next" ]; then
        echo "- After the compaction: the next task in tasks.md is $next."
      elif [ -n "$ticked" ]; then
        echo "- After the compaction: every task in tasks.md is ticked. The run goes on with the reconcile, the full gate, the local check, and /adf:open-pr — whichever hasn't happened yet."
      fi
      if [ "$status" = "approved" ]; then
        echo "- The approval authorizes the run to a pull request ready for review: re-read the running skill's SKILL.md, continue, and stop only for a decision."
      fi
    fi
  else
    echo "- No spec folder matches '$slug' — triage decides whether this work needs one."
  fi
fi

if worktree_conf="$(worktree_settings "$root")"; then
  # The parallel-agents module: its settings, which both installs commit (the scripts themselves are
  # the plugin's commands in a packaged one, decision 0027). What this project's worktrees need beyond
  # what Claude Code gives its own — a port, setup or start commands, a base branch other than the
  # default — comes from the scripts' defaults, then worktree.conf, read as data, never run.
  PORT_SLOTS=0 SETUP_CMD="" START_CMD="" BASE_BRANCH="main" ENV_FILE=".env"
  read_settings "$worktree_conf" PORT_SLOTS SETUP_CMD START_CMD BASE_BRANCH ENV_FILE
  needs=""
  [ "$PORT_SLOTS" -gt 0 ] 2>/dev/null && needs="a port"
  [ -z "$SETUP_CMD$START_CMD" ] || needs="${needs:+$needs and }setup or start commands"
  base_branch="$BASE_BRANCH" env_file="$ENV_FILE"
  default_branch="$(git -C "$root" symbolic-ref --short -q refs/remotes/origin/HEAD 2>/dev/null)"
  default_branch="${default_branch#origin/}"
  other_base=""
  if [ -n "$base_branch" ] && [ -n "$default_branch" ] && [ "$base_branch" != "$default_branch" ]; then
    other_base=1
  fi
  main="$(dirname "$common_dir")" # a linked worktree's common dir is absolute: <main checkout>/.git

  if [ "$checkout" = "main checkout" ]; then
    # Each task takes the session it starts in (decision 0042): after triage, /adf:dispatch creates the
    # task's worktree under .claude/worktrees/ with the scripts (decision 0083) and moves this session
    # there with EnterWorktree (decision 0085). Hooks don't run again after the move, so the route is
    # spelled out here.
    echo "- Main checkout: sessions start here, and edits are stopped here. Triage the task first. A change, or an answer that runs the app, the tests, or the database, then gets its own worktree: /adf:dispatch creates it under .claude/worktrees/${base_branch:+, on a new branch from $base_branch,} and moves this session there with EnterWorktree. An answer that only reads stays here. Once this session has a task, another one goes to a new session — /adf:dispatch offers it."
  else
    echo "- Role: WORKER. One task, in its own worktree — start with triage (/adf:triage). Another task goes to a new session: /adf:dispatch offers it."
    # The scripts mark the worktrees they set up; ones made before the marker are named after their branch.
    folder="$(printf '%s' "$branch" | tr '[:upper:]' '[:lower:]' | tr '/' '-' | tr -cs 'a-z0-9_-' '-')"
    while [[ $folder == -* ]]; do folder="${folder#-}"; done
    while [[ $folder == *- ]]; do folder="${folder%-}"; done
    if [ ! -f "$git_dir/agent-worktree" ] && [ "$(basename "$root")" != "$folder" ]; then
      generated="" generated_name='^(worktree-|claude/)' # Claude Code's own names; <type>/<slug> isn't
      if [ "$branch" != "detached HEAD" ]; then
        if [[ $branch =~ $generated_name ]] || [ "${branch#*/}" = "$branch" ]; then generated=1; fi
      fi
      if [ "$branch" = "detached HEAD" ] || [ -n "$generated" ]; then
        # Claude Code's own worktree, not yet a task's: the desktop app gives every chip's session one, so
        # a dispatched worker starts here and moves to the task's worktree (decisions 0040 and 0083),
        # with EnterWorktree: the app refuses change_directory from its own worktree (decision 0085).
        # The app reuses this folder for a later session, so a task worked here would hand its files
        # and its stack on to that one.
        if [ -n "$generated" ]; then on="a generated branch ($branch)"; else on="a detached HEAD"; fi
        echo "- This session started in Claude Code's own worktree, on $on. A task gets a worktree of its own, named after its branch: triage the task, then /adf:dispatch creates it under .claude/worktrees/ on the branch triage names and moves this session there with EnterWorktree (the app refuses change_directory from here). Edit and commit nothing here, and don't rename this branch: the app reuses this folder once the session is archived."
      else
        if [ -n "$env_file" ] && [ -f "$main/$env_file" ] && [ ! -e "$root/$env_file" ]; then
          echo "- No $env_file here. Claude Code copies it into the worktrees it creates when .worktreeinclude lists it."
        fi
        if [ -n "$other_base" ]; then
          echo "- Claude Code started this worktree from $default_branch, but tasks here start from $base_branch: ask the developer to /adf:dispatch the task before the first commit."
        elif [ -n "$needs" ]; then
          echo "- Not set up by adf-worktree-new, so it lacks $needs: fine for work that doesn't run the app. To run it, ask the developer to /adf:dispatch the task."
        fi
      fi
    fi
  fi
fi

# On the base branch, and behind origin's (as of the last fetch: no network here), the next branch
# would start from old code — and in a hub's main checkout, the dispatcher would list old specs/.
base="${base_branch:-}"
if [ -z "$base" ]; then
  base="$(git -C "$root" symbolic-ref --short -q refs/remotes/origin/HEAD 2>/dev/null)"
  base="${base#origin/}"
fi
if [ -n "$base" ] && [ "$branch" = "$base" ] && git -C "$root" show-ref --verify --quiet "refs/remotes/origin/$base"; then
  behind="$(git -C "$root" rev-list --count "HEAD..origin/$base" 2>/dev/null || echo 0)"
  if [ "$behind" -gt 0 ]; then
    echo "- $base is $behind commit(s) behind origin/$base (as of the last fetch): update it with git pull --ff-only before creating a branch or reading specs/."
  fi
fi

# A packaged project reads the framework's reference docs from the adf plugin, which links in
# the project's files only point at on GitHub (decision 0019) — the parallel-agents guide too, with
# the module (decision 0044).
if [ -n "${CLAUDE_PLUGIN_ROOT:-}" ] && [ -d "${CLAUDE_PLUGIN_ROOT}/docs" ] && [ ! -f "$root/docs/SPEC-MODEL.md" ]; then
  guide=""
  [ -n "${worktree_conf:-}" ] && guide=", PARALLEL-AGENTS.md"
  echo "- The framework's reference docs — SPEC-MODEL.md, COST-MODEL.md, MEMORY-STRATEGY.md, MCP-INTEGRATION.md$guide — are in ${CLAUDE_PLUGIN_ROOT}/docs/: read them there, not on GitHub."
fi

# Claude Code keeps one copy of a marketplace's plugins per machine, at one ref. A session in another
# project or worktree that pins another release under the same marketplace moves it, and every project
# on the machine that shares the name follows: the skills, agents, and hooks come from that release, the
# project's own files from its pin, and nothing else says so (decision 0116). Each release is its own
# marketplace, aplyca-v<X-Y-Z>, so a project past decision 0117 shares its copy with no other release;
# a project still on `aplyca` does. A release pin the loaded plugin doesn't match is reported, with the
# commands that bring this machine back (decision 0090), and so is a copy from another release's
# marketplace (a user- or local-scope install), which runs beside the project's. Only a plugin with
# this check can report: until every pin on the machine has it, an older release stays silent.
settings="$root/.claude/settings.json"
if [ -n "${CLAUDE_PLUGIN_ROOT:-}" ] && [ -f "$settings" ]; then
  loaded="$(json_file_get .version "${CLAUDE_PLUGIN_ROOT}/.claude-plugin/plugin.json")"
  market="$(grep -oE '"aplyca(-v[0-9]+-[0-9]+-[0-9]+)?"[[:space:]]*:[[:space:]]*\{' "$settings" | head -1 | cut -d'"' -f2)"
  pin=""
  [ -n "$market" ] && pin="$(json_file_get ".extraKnownMarketplaces.$market.source.ref" "$settings")"
  # This copy's marketplace, from its folder in Claude Code's cache: …/plugins/cache/<marketplace>/adf/<version>.
  here=""
  case "${CLAUDE_PLUGIN_ROOT%/}" in
    */plugins/cache/*) here="${CLAUDE_PLUGIN_ROOT#*/plugins/cache/}" && here="${here%%/*}" ;;
  esac
  [[ $here =~ ^aplyca(-v[0-9]+-[0-9]+-[0-9]+)?$ ]] || here=""
  if [ -n "$market" ] && [ -n "$here" ] && [ "$here" != "$market" ]; then
    echo "- These adf plugins, $loaded, come from the marketplace $here, not from this checkout's $market (${pin:-no pin}): they're turned on at user scope or in .claude/settings.local.json, and run beside this checkout's own copy, if it's installed — every hook twice. Tell the developer before the first step. To remove them, from this folder:"
    echo "  claude plugin uninstall <plugin>@$here --scope user   # each one on: adf, and adf-dev or adf-connect; --scope local for .claude/settings.local.json"
    echo "  claude plugin install adf@$market --scope project   # if /plugin doesn't list it"
    echo "  git restore .claude/settings.json   # the commands above rewrite it"
  elif [ -n "$loaded" ] && [[ $pin =~ ^v[0-9]+\.[0-9]+\.[0-9]+$ ]] && [ "v$loaded" != "$pin" ]; then
    source_arg="$(json_file_get ".extraKnownMarketplaces.$market.source.repo" "$settings")"
    [ -n "$source_arg" ] || source_arg="$(json_file_get ".extraKnownMarketplaces.$market.source.url" "$settings")"
    [ -n "$source_arg" ] || source_arg="aplyca/AgenticDevelopmentFramework"
    plugins="$(grep -oE "\"[a-z0-9-]+@$market\"[[:space:]]*:[[:space:]]*true" "$settings" | grep -oE "[a-z0-9-]+@$market" | tr '\n' ' ')"
    plugins="${plugins% }"
    if [ "$market" = aplyca ]; then
      why="Claude Code keeps one copy of them per machine, and a session in a project or worktree that pins another release moved it"
      everyone="every project on this machine on the marketplace aplyca follows"
    else
      why="this machine registered the marketplace $market at another ref"
      everyone="every checkout that names $market follows"
    fi
    echo "- The adf plugins running here are $loaded, but this checkout pins $pin in .claude/settings.json. $why: the skills, agents, and hooks are $loaded's, this checkout's files $pin's. Tell the developer before the first step."
    IFS=. read -r pin_major pin_minor pin_patch <<<"${pin#v}"
    IFS=. read -r run_major run_minor run_patch <<<"$loaded"
    if [ "$((pin_major * 1000000 + pin_minor * 1000 + pin_patch))" -lt "$((${run_major:-0} * 1000000 + ${run_minor:-0} * 1000 + ${run_patch:-0}))" ] 2>/dev/null; then
      # The older pin is likely a branch cut before an upgrade: moving the machine back moves the others.
      echo "  This checkout's pin is the older one: if its branch is behind the base branch, bring it up to date, which moves the pin. To run $pin anyway — $everyone — run from this folder:"
    else
      echo "  To bring this machine to $pin, run from this folder:"
    fi
    echo "  claude plugin marketplace add $source_arg#$pin --scope project"
    echo "  claude plugin update <plugin>   # each one: ${plugins:-adf@$market}"
    echo "  git restore .claude/settings.json   # the commands above rewrite it"
    echo "  Then /reload-plugins, or a new session."
    if [ "$market" = aplyca ]; then
      echo "  For good: an upgrade to a release with decision 0117 gives this project a marketplace of its own release, aplyca-v<X-Y-Z>, which no other checkout moves."
    fi
    # Only a checkout under the same marketplace name shares this copy, and moves it.
    others=""
    while IFS= read -r line; do
      tree="${line#worktree }"
      [ "$line" != "$tree" ] && [ "$tree" != "$root" ] || continue
      other="$(json_file_get ".extraKnownMarketplaces.$market.source.ref" "$tree/.claude/settings.json")"
      [ -n "$other" ] && [ "$other" != "$pin" ] && others="${others:+$others, }$tree ($other)"
    done < <(git -C "$root" worktree list --porcelain 2>/dev/null)
    if [ -n "$others" ]; then
      echo "- Checkouts of this repository that pin another release under the same marketplace, $market, and move the copy again when a session starts there: $others. Bring their branches up to date with the base branch, or remove the worktrees that are done."
    fi
  fi
fi

exit 0
