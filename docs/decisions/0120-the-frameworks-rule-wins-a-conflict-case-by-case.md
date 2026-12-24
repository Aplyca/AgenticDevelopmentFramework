# 0120: On a conflict, the framework's rule wins by default, and each case is evaluated

- **Status:** accepted
- **Date:** 2026-12-24
- **Amends:** [0099](0099-a-compatibility-pass-for-legacy-instructions.md) — the compatibility pass says
  which rule wins

## Context

- **The pass settled process lines only.** A project convention that contradicted `code-quality.md`,
  `testing.md`, or `security.md` was classed as a project fact and kept, beside the rule it broke.
- **The merge leaned the other way.** `/adf:upgrade` resolved a marked conflict by "keeping the
  project's customizations", with nothing for a customization that contradicts the new rule.
- **An agent that reads both picks one, or stalls,** so what the project adopted doesn't reliably run.

## Decision

- **The framework's rule wins by default** when an agent can't follow both rules, or the project's
  skips or weakens the framework's. A value the framework leaves to the project is no conflict.
- **Each conflict is evaluated on its own,** with its own row in the compatibility table: both rules,
  the outcome, and why. The outcomes are three:
  - the framework's rule applies, also when no reason turns up;
  - both hold, once the project's line is narrowed to the case the framework's doesn't fit;
  - the project's line stays, for a legal, contractual, or security obligation or a technical
    constraint that holds today, recorded as a deliberate override.
- **It covers every project line,** facts and marked merge conflicts included. An override with a PDR is
  evaluated again when a release changes the rule it overrides.
- **A constitution principle isn't edited by the upgrade.** It overrides `AGENTS.md`, and its amendment
  takes its own pull request, so the row proposes a follow-up.
- **`/adf:adopt` follows the same rule,** since both read one file, `adopt/compatibility.md`. Otherwise
  an adoption would keep lines the next upgrade drops.
- **The developer still approves the table** before anything is committed, and can move any row.

## Consequences

- **Positive:** after an upgrade, the project's instructions carry one rule per subject, and an
  exception has a reason others can read.
- **Negative / cost:**
  - The table is longer, and a team can lose a convention it liked. Its row shows it before the commit.
  - Whether two rules conflict is judgment.
  - A conflicting constitution principle keeps blocking the framework's rule until its amendment merges.

## Alternatives considered

- **The framework's rule always wins, with no evaluation.** It would drop obligations the framework
  can't know about.
- **The project's rule wins, as in the merge.** The project upgrades to get the new rules, and this
  keeps them from running.
- **A precedence line in `AGENTS.md`.** Declined in 0099: it costs every session, and the two rules
  still disagree.
