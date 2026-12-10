# Algolia — records, settings, and facets of one application

`/adf-connect:connect` reads this when the service is Algolia: the profile at steps 4 to 7, and what
to write down at step 8.

Algolia's Productivity MCP is read-only on Algolia's side: it "can't create, update, or delete
indices, records, or settings". It reaches every application the signed-in login can — it "scopes to
your Algolia account, not to individual applications" — and has no option that names one. So the
login is the only scope.

## The profile

- **A login that sees this application alone.** Ask who signs in, and recommend an Algolia user
  that only the project's application is shared with (the application's team settings, where its
  owner invites them). A login that other projects' applications are shared with lets a session here
  read those too. If the developer signs in with one anyway, say what it reaches, and write it in
  their line in `DEV-SETUP.md`.
- **One server per project, named after it:** `algolia-<project>`, with `<project>` the repository's
  name in lowercase letters, digits, and hyphens. Claude Code keeps a server's sign-in under its
  name, so each project keeps its own login. A server named plain `algolia` shares one sign-in, and
  every application it reaches, with each project that uses that name.
- **Allow,** each as `mcp__algolia-<project>__<tool>`: `algolia_discover_tools`,
  `algolia_describe_tool`, and `algolia_call_read_tool`.
  - The server is a gateway: `algolia_call_read_tool` runs any of its reads — about 60, from records
    and index settings to rules, synonyms, search logs, and analytics — named in its arguments, which
    a permission rule can't see. Algolia refusing every write is what makes allowing it safe.
- **Step 6 checks,** each through `algolia_call_read_tool`:
  - `algolia_whoami` names the login the developer chose. A browser already signed in to Algolia as
    someone else can sign the server in as them: sign out there and sign in to the server again.
  - `algolia_application_list` returns this project's application alone.
  - `algolia_application_get_info` returns no API key. If it does, leave `algolia_call_read_tool` off
    the allow list, so every read prompts, and tell the developer why.
  - `algolia_index_get_settings` on a development index returns its settings, the facets
    (`attributesForFaceting`) among them.
- **Production indices** hold production data, and their records can hold end users' data. Reading
  them takes the developer's yes, written down. Until then, read the development indices that
  `DEV-SETUP.md` names for each environment.
- **Search logs and analytics** (`algolia_get_logs`, the `algolia_analytics_*` tools) carry end
  users' queries. Quote only what the task needs, and never copy them into the repository, a
  tracker, or a pull request.

## Algolia's Public MCP, when search is enough

Algolia scopes this server itself: one application and up to five indices, picked when someone with
dashboard access creates it
([algolia.com/doc/guides/model-context-protocol/public-mcp](https://www.algolia.com/doc/guides/model-context-protocol/public-mcp)).
It searches those indices, returns facet values, and recommends; it reads no settings and no record
by its ID. Offer it when that's all the task needs, or when no login that sees this application alone
can be had.

- **Its URL is the access.** `https://<APP_ID>.algolia.net/mcp/1/<UNIQ_ID>/mcp` works without a
  sign-in, so the entry is `"url": "${ALGOLIA_MCP_URL}"`, which each developer sets in their own
  environment, and `.env.example` declares without its value (step 8).
- **Name it `algolia-search-<project>`.** Every tool it has reads: after step 6 lists them, allow
  each by name.
- **Point it at development indices.** Production indices take the developer's yes, as above.

## Rationalizations (do not accept these)

| Agent says... | Why it's wrong |
|---|---|
| "My own Algolia login works, I'll sign in with it" | It reaches every application shared with it, other projects' included, and the server has no other scope. A login that sees this application alone keeps a session here out of the rest. |
| "It's read-only, so production indices are fine" | Read-only stops changes, not exposure: records can hold end users' data. Production reads take the developer's yes, written down. |
| "The Public MCP's URL isn't a key, I'll commit it" | It works without a sign-in, so whoever has the URL can query those indices. A `${VARIABLE}` each developer sets. |
