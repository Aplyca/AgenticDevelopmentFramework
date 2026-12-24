# Contentful — reading entries and the content model

`/adf-connect:connect` reads this when the service is Contentful: the server's name at step 4, and the
profile at steps 5 to 7.

Contentful enforces read-only itself: a space
admin sets each environment's tools to read-only in the Contentful MCP app. Ask for that first. The
allow list is the second layer.
- **One server per project, named after it.** The URL carries no space: the developer picks spaces
  when signing in, and Claude Code keeps a server's sign-in under its name. Name the server
  `contentful-<project>`, with `<project>` the repository's name in lowercase letters, digits, and
  hyphens. Each project then has its own sign-in, where the developer picks only this project's
  space and environments.
  - **A server named plain `contentful`** shares one sign-in, and the spaces picked in it, with every
    other project that uses that name.
  - **Found one in step 3?** Offer the rename. Each developer signs in again under the new name, and
    the allow list moves to it.
- **Allow,** each as `mcp__contentful-<project>__<tool>`: `get_initial_context`, `list_spaces`, `get_space`,
  `list_environments`, `list_content_types`, `get_content_type`, `search_entries`, `get_entry`,
  `list_locales`, `get_locale`, `list_assets`, `get_asset`, `list_tags`.
- **Prompt:** every tool that creates, updates, patches, publishes, unpublishes, deletes, uploads, or
  schedules, and every AI action.
- **The names come from Contentful's open-source server** (`contentful/contentful-mcp-server`). The
  hosted server is expected to match them, and step 6 confirms it.
