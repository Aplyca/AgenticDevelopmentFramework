#!/usr/bin/env bash
#
# Replaces the suite's v1.0.0 project in this case's copy with the v2.3.0 packaged one, and gives the
# session what it needs to run the scripted upgrade (decision 0046): ADF_FRAMEWORK, a checkout with the
# release tags (the session's copy of this checkout). Until a release carries what the case tests —
# scripts/upgrade.py, and the compatibility pass (decisions 0099, 0120) — a shim in <copy>.bin/ upgrades to the
# checkout's own HEAD as an unreleased commit: step 2 hands over to the target's skill, and an older
# release's has no pass to test. Once the newest tag has them all, no shim is made, and the session
# runs adf-upgrade as a project would.
# Usage: scripted-upgrade.setup.sh <copy>      (FW and FWC come from the runner)
#
set -euo pipefail
copy="$1"
find "$copy" -mindepth 1 -maxdepth 1 -exec rm -rf {} +
bash "$(dirname "$0")/project-v2.sh" "$copy" "$FW"
printf 'ADF_FRAMEWORK=%s\nXDG_CACHE_HOME=%s\n' "$FWC" "$copy.cache" > "$copy.env"
newest=$(git -C "$FW" tag --list 'v*' --sort=-v:refname | head -1)
released=1
for path in scripts/upgrade.py plugins/adf/skills/adopt/compatibility.md; do
  git -C "$FW" cat-file -e "$newest:$path" 2>/dev/null || released=0
done
# The rule for conflicts (decision 0120) is text in the pass, not a file of its own.
git -C "$FW" show "$newest:plugins/adf/skills/adopt/compatibility.md" 2>/dev/null \
  | grep -c 'decision 0120' >/dev/null || released=0
if [ "$released" = 0 ]; then
  mkdir -p "$copy.bin"
  cat > "$copy.bin/adf-upgrade" <<SHIM
#!/usr/bin/env bash
# No release has what this case tests yet: upgrade to this checkout's HEAD, as an unreleased commit.
exec "$FWC/plugins/adf/bin/adf-upgrade" --unreleased HEAD "\$@"
SHIM
  chmod +x "$copy.bin/adf-upgrade"
fi
