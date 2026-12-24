# Wrap-up of another task

`/adf:wrap-up` reads this before step 2 when the task to close up isn't this session's: the developer
named it, by its pull request, branch, or tracker task, and its own session is gone. Close up only
the one they named. If its session is still open, say so instead: removing its worktree would take
that session's folder away.

1. **Leave the worktree you're in, if you entered it** with `EnterWorktree` (`/adf:dispatch`): run
   `ExitWorktree` with `keep` before any git command. Claude Code refuses this session's git commands
   in any other checkout until then, with `git -C` and `cd` alike. You're back in the folder the
   session started in, and your own worktree stays as it is, uncommitted work included.
2. **Follow the skill's steps from there, for the named task.** In the main checkout, step 1's
   "close it up as an answer" isn't for this: the task has its own pull request, branch, and
   worktree. What changes:
   - **Step 2, the reads:**
     - **The pull request** by its number or branch: `gh pr view <n>`.
     - **The working tree** is the task's: `git worktree list` gives its path, then
       `git -C <its worktree> status --porcelain` and
       `git -C <its worktree> log --oneline <headRefOid>..HEAD`. With no worktree left, read its
       local branch: `git log --oneline <headRefOid>..<branch>`.
     - **Stashes** are shared by every worktree: only those `git stash list` shows on its branch count.
     - **The record** is the spec folder in its worktree.
     - **What its session promised** and never wrote down can't be read from here: say so in the report.
     - **What's running** is that worktree's environment. This session's own commands and
       environment belong to its own task: leave them running.
   - **Step 4, the time:** give `/adf:track-time` the task's link, or it measures this session's task.
   - **Step 6.1, the stop:** only that worktree's environment, with the stop command run in it.
   - **Step 6.6, the archive:** skip it, and drop its line from step 5's list: this session has a task
     of its own. Only a session with none, opened for this close-up, is archived.
3. **Go back to your own task** before the report: `EnterWorktree` with the path of the worktree you
   left in 1.

Before the report, check:

- [ ] Only the task the developer named was closed up; this session's worktree, branch, and environment are as they were, and it's back in its worktree

## Rationalizations (do not accept these)

| Agent says... | Why it's wrong |
|---|---|
| "`git -C` was refused, so I'll `cd` there first" | Claude Code refuses both while the session is in a worktree it entered. `ExitWorktree` with `keep` is the way out, and it loses nothing. |
| "The close-up ends with the archive" | It ends the task's own session. This one still has its task: archiving it stops that work. |
