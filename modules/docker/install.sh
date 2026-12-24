#!/usr/bin/env sh
#
# Copies the module's rule, .claude/rules/docker.md, when the repository has none, and merges the
# module's permissions into its .claude/settings.json — never overwrites: existing rules keep their order, and only missing ones are added. Docker commands and
# the project's tasks run without a prompt, with no ask rule: they act on this project's local
# stack (decision 0078). Nothing an agent runs changes the local mode, which only the developer sets.
# `make run` has no rule either: in native mode it runs on the host without a prompt, and a project
# that wants one adds its own ask rule (0089).
# An upgrade's migrations take out the ask rules this script once added; this script only adds, and
# moves a rule it now denies out of the ask list.
# Safe to run again (an upgrade picks up new rules the same way).
#
# Usage: modules/docker/install.sh [path/to/repository]    (default: the current directory)
#
set -eu

MODULE_DIR=$(cd "$(dirname "$0")" && pwd)
TARGET=${1:-.}

[ -d "$TARGET" ] || { echo "install.sh: no such directory: $TARGET" >&2; exit 1; }
command -v python3 >/dev/null 2>&1 || { echo "install.sh: python3 is required" >&2; exit 1; }

python3 - "$MODULE_DIR" "$TARGET" <<'PY'
import json
import os
import shutil
import sys

module, target = sys.argv[1], sys.argv[2]


def load(path):
    if not os.path.exists(path):
        return {}
    with open(path, encoding="utf-8") as f:
        try:
            return json.load(f)
        except json.JSONDecodeError as e:
            sys.exit(f"install.sh: {path} is not valid JSON ({e}); fix it and run again")


def save(path, data):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    tmp = path + ".tmp"
    with open(tmp, "w", encoding="utf-8") as f:
        json.dump(data, f, indent=2, ensure_ascii=False)
        f.write("\n")
    os.replace(tmp, path)


def append_missing(items, additions):
    added = [a for a in additions if a not in items]
    items.extend(added)
    return added


fragment = load(os.path.join(module, "settings-fragment.json"))["permissions"]
settings_path = os.path.join(target, ".claude", "settings.json")
settings = load(settings_path)
permissions = settings.setdefault("permissions", {})
allowed = append_missing(permissions.setdefault("allow", []), fragment["allow"])
asked = append_missing(permissions.setdefault("ask", []), fragment["ask"])
denied = append_missing(permissions.setdefault("deny", []), fragment.get("deny", []))
# A rule the module once asked about and now denies (the mode overrides, M10) leaves the ask list.
permissions["ask"] = [r for r in permissions["ask"] if r not in fragment.get("deny", [])]
save(settings_path, settings)
rule = os.path.join(".claude", "rules", "docker.md")
if os.path.exists(os.path.join(target, rule)):
    print(f"{rule}: already there, left as it is")
else:
    os.makedirs(os.path.join(target, ".claude", "rules"), exist_ok=True)
    shutil.copyfile(os.path.join(module, "files", rule), os.path.join(target, rule))
    print(f"{rule}: added")
print(f".claude/settings.json: {len(allowed)} docker command(s) allowed, "
      f"{len(asked)} set to ask, {len(denied)} mode change(s) denied")
PY
