---
name: evaluate
description: Deep analysis of a question, proposal, or decision — research, options with pros, cons, and risks, and a recommendation with its rationale. Use for design decisions, tech choices, or a second opinion on an approach.
argument-hint: "[question, proposal, or decision to evaluate]"
---

> **Step 0 — which copy.** This is the packaged copy ([decision 0016](https://github.com/aplyca/AgenticDevelopmentFramework/blob/main/docs/decisions/0016-packaged-install.md)). Unless this project's instructions say "This project uses the packaged install", stop here: open `.claude/skills/evaluate/SKILL.md` and follow that file instead — it's the version this project upgraded to. If it doesn't exist, the project doesn't use this skill: say so and stop.

# Evaluate

Help the developer decide: a recommendation, with what it rests on. This changes nothing in the
repository.

## Steps

- **Start from this project:** `AGENTS.md`, `docs/ARCHITECTURE.md`, and the decisions in
  `docs/architecture/decisions/`, plus `docs/security/SECURITY.md` and `docs/infrastructure/OVERVIEW.md`
  when the decision touches them. Read the code the decision is about.
- **Question the premise.** When the real problem is another one, or the proposal has a fundamental
  flaw, say so first.
- **Compare the options that are really viable,** each with its costs and risks here, not in general.
  When only one is, say why the others fall.
- **Recommend one,** with the reason, what would change your mind, and what you couldn't confirm.

A decision that is hard to reverse is worth a record: offer `/adf:record-decision`.
