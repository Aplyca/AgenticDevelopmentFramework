---
# Every language the project writes: add an extension that is missing.
paths:
  - "**/*.ts"
  - "**/*.tsx"
  - "**/*.js"
  - "**/*.jsx"
  - "**/*.py"
  - "**/*.go"
  - "**/*.rs"
  - "**/*.php"
  - "**/*.rb"
  - "**/*.java"
  - "**/*.kt"
  - "**/*.cs"
  - "**/*.swift"
  - "**/*.vue"
  - "**/*.svelte"
---

# Code Quality Rules

## Naming

Follow the naming conventions in `AGENTS.md` § Coding conventions.

Name domain concepts with the terms in `docs/GLOSSARY.md`, never with a word it lists under
*Avoid*. A name that disagrees with the glossary makes code and specs talk about different things.

## Principles

- **No premature abstraction** — three similar lines are better than a wrapper used once. Extract only when genuinely shared; splitting a file that outgrew its size (`architecture.md`) is structure, not abstraction.
- **No speculative features** — build what the spec says, nothing more. No feature flags, config options, or extension points "for the future."
- **Delete, don't comment** — when removing code, delete it. Git preserves history. No commented-out blocks or `// removed` markers.
- **Types are load-bearing** — don't silence the type system to clear an error (`any`, `@ts-ignore`, `# type: ignore`, non-null assertions forced through). Fix the underlying type.

## Comments — write almost none

Names, types, and structure carry the meaning. Before writing a comment, try a better name, a named
constant, an extracted function, or a narrower type.

A comment earns its place only when it captures a **why** that is invisible in the code, in one or two
lines:

- a non-obvious external behavior (a service rejects a valid-looking request);
- a constraint someone will "clean up" and break (why this call must come first);
- a deliberate deviation from the obvious approach;
- a security or authorization invariant that must survive edits.

Never restate the code or the signature, label a section, narrate steps, or record history. If the
reason is a bug it prevents, name the bug and back it with a test. The same rule applies to config
files. Public API documentation is documentation, not commentary: write it where the project's
conventions call for it.

## Error handling

- **Catch at the boundary,** not around every line, and never swallow an error silently: log it with its context (the endpoint or function, the input's shape, the message). What reaches the client is in `security.md`.
- **A secondary call that fails** (analytics, optional data) degrades to an empty state; it never crashes the view.
- **Guard external data** before using it — `unknown` and type guards, or the language's equivalent.
