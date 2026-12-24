# Watch for the merge

`/adf:open-pr` reads this at step 8, once the pull request is ready for review — never for a
draft. Nothing tells a session that its pull request merged: the host app's panel shows it to the
developer only, and its Auto-fix wakes you for a failing check, a conflict, or a comment. A background command that ends at the merge does.

**Start one, as a background command,** with the pull request's number:

```bash
for i in $(seq 720); do s="$(gh pr view <n> --json state --jq .state 2>/dev/null)"; case "$s" in MERGED | CLOSED) break ;; esac; sleep 120; done; echo "Pull request <n>: ${s:-unknown}"
```

On GitLab, `s="$(glab mr view <n> --output json | jq -r .state)"`, with `merged | closed`.

It asks the host every two minutes for a day, and costs no model call until it ends. One per pull
request: a later push or a refresh doesn't start another while it runs. It isn't part of the local
environment, so stopping that at ready leaves it running. Don't check on it or mention it on later turns.

**Its last line only informs you:** the pull request is `MERGED` or `CLOSED`. Decide what's next from
where the task stands. Still `OPEN` after the day, start it again and say nothing; `unknown` means the
CLI couldn't answer, so say that.

It ends with the session. In one resumed later on a pull request that is ready and still open, start
it again the next time the pull request comes up.
