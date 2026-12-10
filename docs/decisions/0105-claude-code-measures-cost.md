# 0105: Claude Code measures cost — the framework drops `/adf:cost-report`

- **Status:** accepted
- **Date:** 2026-12-09
- **Amends:** [0011](0011-lanes-ceremony-follows-risk.md) — a team measures cost with Claude Code's
  own tools, and `COST-MODEL.md` § Measuring says what to look for;
  [0104](0104-claude-codes-auto-window-bounds-the-conversation.md) — whether the stretch between
  the old cap and the `auto` window matters shows in Claude Code's numbers, not in
  `/adf:cost-report`

## Context

- **What the skill did.** `/adf:cost-report` read a project's transcripts in `~/.claude/projects/`
  and reported each session's calls, active time, tokens, and estimated cost, what an Opus or Fable
  session would have cost on Sonnet, and four flags: long context, pauses past the cache lifetime,
  browser loops, and spec-heavy small changes (issue
  [#219](https://github.com/aplyca/AgenticDevelopmentFramework/issues/219)).
- **Claude Code now ships most of it** (Claude Code's docs, "Manage costs effectively" and
  "Monitoring"):
  - `/usage` (also `/cost` and `/stats`): the session's estimated cost at list prices, the plan's
    limits, and activity. `/context`: what fills the context. `/skill-doctor`: each skill's context
    cost and how often it runs.
  - `/insights`: an HTML report on recent sessions on the machine — how the developer works, where
    it stalls, and suggestions. It reports patterns, not cost.
  - OpenTelemetry: `claude_code.cost.usage` and `claude_code.token.usage`, by model, session, user,
    skill, and agent, with `OTEL_RESOURCE_ATTRIBUTES` for a team's own tags. Claude Code ignores
    the exporter variables in a project's `.claude/settings.json`: each developer, or managed
    settings, turns it on.
  - The Claude Console's cost page and Claude Code dashboard, and a Team or Enterprise plan's spend
    report per user and model.
- **The skill's upkeep.** A parser of Claude Code's transcript files, whose format Claude Code
  doesn't document, and a price table kept by hand in step with `COST-MODEL.md`, with a static check
  to hold the two together. Of the 12 changes to the skill since June 2026, most re-priced a model
  or corrected a fact — one priced Sonnet 5.5's cache reads at Sonnet 5's rate (PR 189).
- **What only the skill did** is thinner than it looks:
  - **Project totals** covered one machine's transcripts: one developer's sessions, never the
    team's.
  - **The Sonnet comparison** is a ratio `COST-MODEL.md` already states: Opus 5.5 costs twice
    Sonnet 5.5 on every kind of token.
  - **The flags** are four patterns a developer can look for in `/usage`, `/context`, and the
    session itself. `spec-heavy` was a question about the lane, asked with a count of edits.

## Decision

- **The `adf` plugin drops `/adf:cost-report`:** its `SKILL.md`, `session_cost.py`, and the
  script's tests.
- **`COST-MODEL.md` § Measuring points to Claude Code's tools** — `/usage`, `/context`, and
  `/skill-doctor` in a session; `/insights` across a developer's sessions; OpenTelemetry and the
  organization's dashboards across a team — and lists what to look for in a session that cost more
  than its lane's range: long context, pauses, browser loops, the model, and a spec-heavy small
  change. § Keeping sessions cheap has each fix.
- **A static check keeps `COST-MODEL.md` consistent with itself:** its tier ratios and "Opus costs
  twice Sonnet" must follow from the list prices it states. Before, it compared them with the
  script's table.
- **`/adf:track-time` keeps its own active-time math** in `session_time.py` (0043): it reads which
  branch each event ran on, which no built-in does.

## Consequences

- **Positive:**
  - No price table to keep by hand and no parser of an undocumented format: the numbers come from
    Claude Code, which tracks its own transcripts and prices.
  - One skill, one script, 15 functional tests, and one static check fewer.
  - A team that wants totals across developers gets them from OpenTelemetry or its dashboards — which
    the skill, reading one machine, never gave.
- **Negative / cost:**
  - A developer who wants a project's totals over the last few weeks, on one machine, needs
    OpenTelemetry or the organization's dashboards; `/usage` covers one session.
  - The flags are no longer computed. A developer reads them from `/usage`, `/context`, and the
    session, with § Measuring as the checklist.
  - OpenTelemetry can't be committed with the project: each developer turns it on in their shell or
    user settings, or the organization does in managed settings.
- **Upgrade:** the skill ran only from the plugin, so nothing in a committed or packaged project
  changes; `/adf:cost-report` is gone after the plugin updates.

## Alternatives considered

- **Keep only what Claude Code doesn't do** — project totals, the Sonnet comparison, and the flags.
  Rejected. Those are the parts that need the parser and the price table, so the upkeep stays.
- **Keep the skill as it is.** Rejected. It repeats `/usage`, and every price change has to land in
  two places.
