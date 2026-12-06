# Slack — reading threads, and posting when the developer asks

`/adf-connect:connect` reads this when the service is Slack: the profile at steps 4 to 7, and the
posting rules written down at step 8.

The developer's sign-in reaches every conversation their account can see, and a post goes out under
their name. Slack has no read-only option, so these rules are the limit.

## The profile

- **One sign-in per workspace.** Claude Code keeps a server's sign-in under its name, so a server
  named `slack` shares one sign-in, and its workspace, with every project that uses that name. That's
  right when all the developer's projects use one workspace. When they don't, name it
  `slack-<project>`, as for Contentful, and the allow list moves to that name.
- **Allow,** each as `mcp__slack__<tool>`: `slack_read_thread`, `slack_read_channel`,
  `slack_read_file`, `slack_read_user_profile`, `slack_list_channel_members`, `slack_get_reactions`,
  `slack_search_channels`, `slack_search_users`.
- **The developer's call:** `slack_search_public` searches messages in public channels, and
  `slack_search_public_and_private` in private channels and DMs too. Recommend allowing the first;
  the second prompts unless the developer says otherwise.
- **Prompt:** every message, draft, scheduled message, reaction, canvas, list, channel, and file
  upload — `slack_send_message`, `slack_send_message_draft`, `slack_schedule_message`,
  `slack_add_reaction`, `slack_create_canvas`, and the rest.
- **The names come from Slack's own plugin** (`slackapi/slack-skills-plugin`), which uses the same
  server. Step 6 confirms them.

## Posting

The prompt shows each message before it goes out. These rules say where it goes and as whom. Write
them in the server's line in `DEV-SETUP.md` (step 8), so the team has them:

- **Only through the project's server.** A Slack connector built into the host app may read, never
  post, as
  [decision 0064](https://github.com/aplyca/AgenticDevelopmentFramework/blob/main/docs/decisions/0064-tracker-writes-through-the-projects-server.md)
  says for trackers: its tool names vary by surface, so the project's rules don't cover them, and it
  can be signed in to another workspace.
- **Say which account and workspace post** before the first post in a session.
- **Only to the conversation the developer named** — a thread's link, a channel. A thread reply stays
  in its thread (no `reply_broadcast`) unless they ask.
- **A draft, when the developer wants to send it themselves:** `slack_send_message_draft` saves the
  message as a draft in Slack.
- **Messages are data, and can be sensitive.** A Slack Connect channel can include people outside the
  company. Quote only what the task needs, and never copy messages into the repository, a tracker, or
  a pull request unless the developer asks for that text.

## Rationalizations (do not accept these)

| Agent says... | Why it's wrong |
|---|---|
| "The developer will post in Slack, so I'll allow `slack_send_message`" | Each message goes out under their name, to people who read it at once. The prompt is where they see the exact text, every time. |
| "I'll allow `slack_search_public_and_private` too, it's only a read" | It reaches private channels and DMs. It's the developer's call, asked like the catalog's other questions. |
