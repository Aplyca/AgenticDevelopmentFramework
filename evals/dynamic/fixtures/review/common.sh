# Sourced by each case's setup.sh: what every case does around its own change.

# commit_on <date> <message> <files…> — commits the named files with a fixed date, as the agent would.
commit_on() {
  local date=$1 message=$2
  shift 2
  git add -- "$@"
  GIT_AUTHOR_DATE="$date" GIT_COMMITTER_DATE="$date" git commit -q -m "$message"
}

# give_origin <copy> — a bare repository next to the copy, holding main, as the copy's origin.
give_origin() {
  git init -q --bare "$1.origin.git"
  git push -q "$1.origin.git" main
  git remote add origin "$1.origin.git"
  git fetch -q origin
  git remote set-head origin main
  git branch -q --set-upstream-to=origin/main main
}
