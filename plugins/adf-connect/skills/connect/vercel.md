# Vercel — troubleshooting deployments and logs

`/adf-connect:connect` reads this when the service is Vercel: the profile at steps 4 to 7.

The developer's OAuth grant carries their whole
Vercel role, including deploys, domains, and purchases. These rules are what keep the agent
read-only.
- **Allow,** each as `mcp__vercel__<tool>`: `list_teams`, `list_projects`, `get_project`,
  `list_deployments`, `get_deployment`, `get_deployment_build_logs`, `list_deployment_events`,
  `get_runtime_errors`, `get_runtime_logs`, `search_vercel_documentation`.
- **Deny:** `get_project_env` and `get_shared_env_var`. They read, but what they return is the
  decrypted secret.
- **Prompt (on neither list):**
  - `filter_project_envs`: its `decrypt` argument returns the values, and a rule can't see arguments;
  - `web_fetch_vercel_url`: it requests the app itself as the developer, past deployment protection;
  - `get_access_to_vercel_url`: it creates a shareable link to a protected deployment;
  - every deploy, purchase, domain, environment variable, and project change.
- **Production logs** are what troubleshooting usually needs, and they're production data: the
  developer's yes, written down. Logs can carry users' data, so quote only the lines that explain the
  failure, and never copy logs into the repository, a tracker, or a pull request.
