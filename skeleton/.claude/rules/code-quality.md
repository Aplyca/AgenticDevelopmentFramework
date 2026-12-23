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

## Type safety
- Use the language's type system fully. Avoid escape hatches (`any` in TypeScript, `interface{}` in Go, `Any` in Python).
- Explicit types at API boundaries (function signatures, route handlers, component props).
- Use `unknown` + type guards (or equivalent) when handling external data.

## Naming

Follow the naming conventions in `AGENTS.md` § Coding conventions.

Name domain concepts with the terms in `docs/GLOSSARY.md`, never with a word it lists under
*Avoid*. A name that disagrees with the glossary makes code and specs talk about different things.

## File organization

1. Imports / dependencies
2. Types / interfaces
3. Constants
4. Helper functions (pure, no side effects)
5. Main export (component, handler, class)
6. Styles (if colocated)

## Principles

- **No premature abstraction** — three similar lines are better than a wrapper used once. Extract only when genuinely shared; splitting a file that outgrew its size (`architecture.md`) is structure, not abstraction.
- **No speculative features** — build what the spec says, nothing more. No feature flags, config options, or extension points "for the future."
- **Delete, don't comment** — when removing code, delete it. Git preserves history. No commented-out blocks or `// removed` markers.
- **Types are load-bearing** — don't silence the type system to clear an error (`any`, `@ts-ignore`, `# type: ignore`, non-null assertions forced through). Fix the underlying type.

## Comments — write almost none

Names, types, and structure carry the meaning — aim for code whose architecture "screams" what it
does. A comment is a **last resort**, used only when the code cannot be made to say it. Ten lines of
prose over two lines of code is a defect, not diligence.

**Delete the comment, fix the code.** Before writing one, try a better name, a named constant, an
extracted function, or a narrower type.

**Never write a comment that:**

- restates the code (`// loop over users`, `// set status to error`);
- repeats the signature or types as doc-comment boilerplate (`@param userId The user id`) — the type system already says it;
- labels a section (`// --- helpers ---`) or narrates steps (`// Step 1: validate`);
- describes what a well-named function plainly does;
- records history (`// changed to fix X`, `// previously used Y`) — that is what git is for.

**A comment earns its place only when it captures something invisible in the code** — in one or
two lines, never a paragraph:

- a non-obvious external behavior (a library sends the session token instead of the key; a service rejects a valid-looking request);
- a constraint someone will "clean up" and break (why validation must not run twice; why this call must come first);
- a deliberate deviation from the obvious approach, so it isn't refactored back;
- a security or authorization invariant that must survive edits.

Write the **why**, never the what. If the reason is a bug it prevents, name the bug and back it with
a test, so the comment isn't the only guard. The same rule applies to config files (CI YAML, env
templates, tool configs): one line when a value is surprising, nothing otherwise. Public API
documentation (the docs a library's consumers read) is documentation, not commentary — write it
where the project's conventions call for it.

## Error handling

- API endpoints: catch all errors, log with context (endpoint name, input shape, error message), return appropriate HTTP status codes. Never let stack traces reach the client.
- Frontend / client code: handle all fetch/request failures with `.catch()` or try/catch. Show user-friendly error states with actionable messages.
- Silent degradation for non-critical failures: if a secondary call fails (logs, analytics, optional data), show empty state rather than crashing the view.
- Guard external data before using it — check types, check for null/undefined, verify array before calling array methods.
- Don't use try/catch as flow control. Catch at the boundary, not around every line. Never swallow errors silently — at minimum, log them.

## Git

- Concise commit messages in imperative mood: the subject says what changed; the body says *why* when the diff doesn't (`.claude/rules/git-workflow.md`).
- One logical change per commit. Don't mix unrelated changes.
- Don't commit build artifacts or dependency directories.
