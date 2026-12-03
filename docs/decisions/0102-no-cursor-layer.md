# 0102: The framework drops Cursor support

- **Status:** accepted
- **Date:** 2026-12-03
- **Amends:** [0016](0016-packaged-install.md), [0018](0018-packaged-by-default.md),
  [0025](0025-no-gemini-md.md), and [0099](0099-a-compatibility-pass-for-legacy-instructions.md),
  which named Cursor among the tools the framework supports

## Context

The skeleton shipped `.cursor/rules/*.mdc`, eight Cursor rules that mirrored the workflow skills'
steps in short. They were in the overwrite bucket, so every release that changed a skill also had
to keep its `.mdc` in step. Nothing checked that it did, and no eval ran in Cursor. The docs, the
adoption skill, the context audit, and the onboarding guide named Cursor as a supported tool beside
Claude Code, Antigravity, Gemini CLI, and Copilot.

The maintainers no longer use Cursor or plan to test the framework in it, and decided to stop
supporting it. A layer nobody maintains or tests is worse than no layer: it tells a team the
framework works there.

## Decision

- **The skeleton ships no `.cursor/`.** The eight `.mdc` files are gone, and so is their
  `upgrade-buckets.json` pattern and their row in `docs/UPGRADING.md`.
- **Nothing names Cursor as a supported tool:** the README, `SETUP.md`, `ONBOARDING.md`, the
  reference docs (`MCP-INTEGRATION.md`, `MEMORY-STRATEGY.md`), `/adf:adopt`, and `/adf:context-audit`
  and its deep workflow. `AGENTS.md` is still an open standard that Cursor and many other tools read;
  a team can keep using one, with no framework layer of its own.
- **The compatibility pass (0099) reads any AI tool's rule files** a project already has, without
  naming a tool, so a team's own Cursor rules are still sorted at adoption.
- **An upgrade removes the old layer as any file deleted upstream.** `scripts/upgrade.py` deletes a
  project's `.cursor/rules/*.mdc` that's identical to the old release's copy, and the folder once
  it's empty; it lists an edited one under *needs you*. The manual procedure does the same. No
  migration script is needed.
- **History stays as it was:** past CHANGELOG sections and decision records keep their Cursor
  mentions; the decisions that named Cursor carry a status note pointing here. Two upgrade-eval
  fixtures still remove `.cursor` from the old release tags they build from, since those tags ship
  it.

## Consequences

- One less layer to keep in step with the skills on every release.
- A team on Cursor still gets `AGENTS.md` and the rules it reads as plain Markdown, and reads a
  step's `SKILL.md` by hand, like Copilot or Codex. It no longer gets `.mdc` rules, and an upgrade
  takes away the ones it had unless it edited them.
- A team that edited its `.mdc` files keeps them as its own, unmaintained by the framework.
