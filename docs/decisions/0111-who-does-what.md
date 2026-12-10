# 0111: Who does what — five roles and a RACI matrix in the specs README

- **Status:** accepted
- **Date:** 2026-12-10

## Context

The framework's rules say who acts at each step, but they say it piece by piece:

- `AGENTS.md`'s ground rules say agents implement and review, and humans decide (0072).
- Its delivery rules make the push, the draft, and ready the agent's, and the merge the developer's.
- `docs/TRACKER-INTEGRATION.md` says which tracker writes are the agent's and which wait for a yes.
- `specs/README.md` § Records name roles lists the roles a record names: requester, developer, tech
  lead, legal.
- The framework's guide lists four hats the developer wears: specifier, orchestrator, verifier, and
  context curator.

Nowhere does one page say, for every step, who does it, who decides, who's asked, and who's told. A
team adopting the framework, asked "who signs off scope?" or "who merges?", had to piece it together
from several files. The pieces didn't all agree: `specs/README.md`'s flow table said the reviewers
merge, while `AGENTS.md` and 0047 make the merge the developer's.

## Decision

- **Five roles take part in a change:**
  - **Requester:** asked for the change, and owns what's needed. The tracker task is the source of
    truth for WHAT (0073).
  - **Followers:** everyone watching the task. They're told, never asked.
  - **Developer:** works with the agent, decides at every gate, reviews on the preview, and merges.
  - **Reviewers:** the people `CONTRIBUTING.md` names, requested at ready.
  - **Agent:** the session's agent and the agents and workflows it starts.

  The product's end users aren't a role in the flow: they're who the usage guide and end-user docs
  are for. One person can hold two roles.
- **A RACI matrix** in `specs/README.md` § Who does what gives each step, from the requirement to
  the release statuses, one accountable role:
  - **The requester answers for the requirement:** what's needed.
  - **The developer answers for every step after it,** the agent's work included.
  - **The agent is responsible for most steps and accountable for none,** which is 0072 in RACI
    terms. Its R stops at a gate.
- **Another sign-off at the approval gate,** such as a tech lead's or legal's, is consulted by the
  developer and named in `approvals:`.
- **The flow table's Deliver row** now says the developer merges, as `AGENTS.md` and 0047 do.
- **It lives in `specs/README.md`,** next to the flow it describes and § Records name roles.
  `AGENTS.md`'s documentation table names it in the `specs/README.md` row.

## Consequences

- **Positive:**
  - One table answers "who does this?" for every step, for a new team member and for the agent.
  - Accountability is explicit: the requester owns WHAT, the developer owns the rest, and the agent
    owns nothing.
- **Negative / cost:**
  - **A second place that states who acts.** The rules stay the source; a change to a gate or to who
    moves a status has to update the table too.
  - **About 3 KB more in `specs/README.md`,** which agents read when starting any change.

## Alternatives considered

- **Its own page, `docs/ROLES.md`.** It would be easier to find, but it needs its own row in
  `AGENTS.md`'s documentation table, which is at its size limit, and an entry in the upgrade
  buckets. It would also sit away from the flow it describes.
- **The developer accountable for the requirement too,** with the requester consulted. The
  framework treats the tracker task as the requester's channel and the source of truth for WHAT, and
  has the agent ask the requester rather than invent a requirement. The developer decides whether
  the question goes out, and is consulted on what's needed, but doesn't own it.
- **Reviewers accountable for the merge,** as the flow table said. The developer is the one who asks
  for the merge and answers for what ships; the reviewers' approval is input to it.
- **The four roles as first proposed: user, stakeholder, developer, agent.** "User" could mean the
  developer at the keyboard or the product's end user. "Stakeholder" folds two roles that the
  framework treats differently: the requester, who is asked things, and the followers, who are only
  told. And the reviewers were missing.
