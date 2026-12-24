# Google Analytics — reports and settings of one property

`/adf-connect:connect` reads this when the service is Google Analytics: the entry at steps 4 and 5,
the profile at steps 6 and 7, and what to write down at step 8.

Google publishes the server (`googleanalytics/google-analytics-mcp`, the `analytics-mcp` package) and
hosts no endpoint for it: it runs on each developer's machine. It reads unless it's started with
`--allow-write`. It has no option that names a property, and reaches every property its credentials
can. So the credentials are the only scope.

## The entry

```json
"google-analytics": {
  "command": "pipx",
  "args": ["run", "--spec", "analytics-mcp==<version>", "analytics-mcp"],
  "env": {
    "GOOGLE_APPLICATION_CREDENTIALS": "${GA_CREDENTIALS_<PROJECT>}",
    "GOOGLE_CLOUD_PROJECT": "<cloud-project-id>",
    "GOOGLE_CLOUD_QUOTA_PROJECT": "<cloud-project-id>"
  }
}
```

- **Pin the version:** the current one on [pypi.org/project/analytics-mcp](https://pypi.org/project/analytics-mcp/)
  (1.1.1 on 2026-12-23). Unpinned, each developer runs whatever was published last, with their
  credentials.
- **Never `--allow-write`,** nor `ANALYTICS_MCP_ALLOW_WRITE`, unless the developer asks for a write by
  name. The credentials then need the `analytics.edit` scope too; leave it out until then.
- **The variable holds the path** to the credentials file, never its contents. It carries the
  project's name (`<PROJECT>` in capitals, digits, and underscores), so each project keeps its own
  credentials. The Cloud project's ID isn't a secret.
- **Each machine needs** Python 3.10 or later, `pipx`, and the `gcloud` CLI. The Cloud project needs
  the Google Analytics Admin API and Data API enabled.

## The credentials

- **A service account that sees this property alone.** Recommend one with the Viewer role on the
  project's property and nothing else, which each developer impersonates, so there's no key file to
  share. Its owner lets each developer impersonate it (the Service Account Token Creator role).
- **The developer creates them,** in their own terminal:

  ```bash
  CLOUDSDK_CONFIG="$HOME/.config/gcloud-ga-<project>" gcloud auth application-default login \
    --impersonate-service-account=<service-account-email> \
    --scopes=https://www.googleapis.com/auth/analytics.readonly,https://www.googleapis.com/auth/cloud-platform
  ```

  `gcloud` keeps one such file per configuration folder. A folder of its own leaves the credentials
  the developer's other tools use alone. The command prints the file's path, which the variable takes.
- **The file is a secret.** Keep it outside the repository, and never read or print it.
- **The developer's own Google account instead** reaches every property shared with it, other
  projects' included, and needs the team's own OAuth client (`--client-id-file`). If they choose it,
  say what it reaches, and write it in `DEV-SETUP.md`.

## The profile

- **Allow,** each as `mcp__google-analytics__<tool>`: `get_account_summaries`,
  `get_property_details`, `list_google_ads_links`, `list_property_annotations`, `list_key_events`,
  `get_custom_dimensions_and_metrics`, `run_report`, `run_funnel_report`, `run_conversions_report`,
  `run_realtime_report`.
- **Prompt:** `create_property_annotation`, `create_custom_dimension`, `create_key_event`.
- **Step 6 has no sign-in:** the developer sets the variable, starts a new session, and approves the
  server in `/mcp`. Then `get_account_summaries` returns this project's property alone.
- **A live site's property is production data.** Reading it takes the developer's yes, written down.
  Where the project has a development or staging property, start there.
- **Reports can carry users' data:** user IDs, or page addresses with an email or a search in them.
  Quote only what the task needs, and never copy such rows into the repository, a tracker, or a pull
  request.
- **Reports spend the property's Data API quota,** which its dashboards and other tools share. Ask for
  the dates and dimensions the task needs.

## Rationalizations (do not accept these)

| Agent says... | Why it's wrong |
|---|---|
| "The developer's own login already works, I'll use it" | It reaches every property shared with it, and the server has no other scope. A service account on this property alone keeps a session here out of the rest. |
| "I'll commit the service account's key so the team is set up" | Whoever has the repository then reads the property. Each developer impersonates the account, and the variable holds a path. |
| "It's only aggregate data, so production is fine" | Page addresses and custom dimensions can identify users. Production reads take the developer's yes, written down. |
