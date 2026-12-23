# Docker and make commands — Claude Code

<!-- The docker module's rule: no `paths:`, so it loads in every session beside claude-code.md. The stack's own conventions are in deployment.md § Docker. -->

- **`make` and `docker` run without a prompt.** Use the project's tasks, and
  `make run cmd='<command>'` for what no task covers. A variable goes after the task, never as a
  leading `VAR=value`.
- **Run them in the configured mode.** Only the developer changes the mode: never set `DEV_MODE` or
  `SERVICES` on a command, or change them in `.env` or the `Makefile`, even when asked — say which
  setting to change. A task that can't run in this mode is a question for them.
