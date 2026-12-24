# MCP integration

How to expose this project's specs, ADRs, runbooks, and other knowledge artifacts as **Model Context Protocol (MCP) resources** so AI tools (Claude Code, Antigravity, others) can query them via a uniform protocol instead of file reads.

This is **optional**. The framework works without MCP. But for projects with a large `specs/` directory, many ADRs, or multiple runbooks, exposing them as queryable MCP resources turns "find all specs touched in the last week" or "give me the Security section of every spec in the marketing area" from a manual file-walk into a single AI-readable query.

## Why expose framework artifacts via MCP

The framework's primary artifacts (specs, ADRs, runbooks, admin guides) are markdown. Without MCP, an AI tool reads them via the file system — fine for small projects, awkward at scale because:

- Cross-spec queries ("which specs reference the Mailchimp integration?") require manual greps
- Section-level access ("show me the Security section of all UI specs") requires custom parsing
- The AI loads more context than necessary (full spec files vs. just the relevant section)
- No way to cleanly expose specs to multiple AI tools with the same interface

MCP solves this by giving you a server that can:
- List specs/ADRs/runbooks as discoverable resources
- Return full content OR specific sections by URI
- Filter by metadata (feature-type, area, status, last-modified)
- Surface relationships (which specs reference which ADRs)

## When to set up an MCP server for this framework

**Yes:**
- You have ≥30 specs and section-level queries are getting tedious
- Multiple teams / multiple AI tools query the same spec corpus
- You want consistent access across Claude Code and Antigravity without each tool implementing its own parsing
- You need authenticated access (e.g., specs that include sensitive client info)

**No / not yet:**
- <10 specs and grepping works fine
- Single team, single AI tool — file reads are simpler
- You're not willing to maintain a small TypeScript/Python service

## What to expose

For most projects adopting this framework:

| Resource family | URI pattern (example) | Use |
|---|---|---|
| Specs | `mcp://specs/<folder>` | Full `spec.md` content (or a legacy single-file spec) |
| Spec sections | `mcp://specs/<folder>/section/<heading>` | E.g. `mcp://specs/007-newsletter-signup/section/Security` |
| Spec metadata | `mcp://specs/<folder>/meta` | Frontmatter only — feature-type, status, owners, approvals |
| Plan and tasks | `mcp://specs/<folder>/plan`, `…/tasks` | The change surface, test strategy, and gate results |
| Spec list | `mcp://specs?filter=<query>` | Filtered list — e.g. `?feature-type=ui&status=approved` |
| ADRs | `mcp://adrs/<number>` | Full ADR content |
| Admin docs | `mcp://docs/admin/<name>` | Pre-implementable user-facing docs |
| Runbooks | `mcp://docs/runbooks/<name>` | Operational docs |

Don't expose code as MCP resources — that's what file system access is for.

## Building the server

The framework ships no server. Ask the AI for one, with the table above as its contract. What it needs
to know about this project:

- A spec is a folder, `specs/NNN-<slug>/`, with `spec.md`, `plan.md`, and `tasks.md`; an older one may
  be a single file, `specs/<name>.md`. Skip `specs/_templates/` and `specs/README.md`.
- A section runs from its `## <heading>` line to the next `## `.
- Keep it read-only, on the stdio transport, unless the team needs more (§ Authentication & secrets).

## Wiring it into AI tools

### Claude Code

Add to `.mcp.json` at the repository root — project scope, so the team shares it and it's on in this
project only:

```json
{
  "mcpServers": {
    "specs": {
      "command": "node",
      "args": ["./tools/spec-mcp-server/dist/server.js"]
    }
  }
}
```

In Claude Code, the resources appear in the resource picker and can be referenced via `mcp://specs/<name>` URIs. Resource definitions are deferred — only the resource names consume context until you read one.

### Antigravity / Gemini

Gemini CLI reads MCP servers from `mcpServers` in `.gemini/settings.json`; Antigravity configures them in its own MCP settings. Same command/args pattern.

## Authentication & secrets

- **Local-only servers** (stdio transport, runs as you): no auth needed; the MCP server has whatever filesystem access you have.
- **Network-exposed servers** (HTTP transport): use the MCP spec's authentication mechanisms (OAuth, API keys). Don't expose specs over the network without auth — they often contain client / business-sensitive details.
- **Read-only by default.** Don't grant the MCP server write access to your specs directory unless you have a specific reason. Spec edits should go through the normal `/adf:write-spec` workflow with human review.

## See also

- [modelcontextprotocol.io](https://modelcontextprotocol.io) — the spec
- [Anthropic MCP guidance](https://platform.claude.com/docs/en/agents-and-tools/mcp) — Claude Code-specific docs
- [`SPEC-MODEL.md`](SPEC-MODEL.md) — the spec structure that determines what's worth exposing
- [`COST-MODEL.md`](COST-MODEL.md) — why MCP's deferred-by-default loading helps cost
- [`MEMORY-STRATEGY.md`](MEMORY-STRATEGY.md) — how MCP resources fit alongside other persistence layers
