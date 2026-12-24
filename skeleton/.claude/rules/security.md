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

# Security Rules

## Non-negotiable

1. **No injection vulnerabilities** — never interpolate user input into HTML, SQL, shell commands, HTTP headers, or file paths without proper escaping or parameterization.
2. **No credentials in client code** — API keys, passwords, tokens, and private service URLs stay in environment variables, read only in server-side code.
3. **No secrets in git** — `.env`, `.env.local`, credential files, and private keys must be in `.gitignore`. Never commit real passwords or API keys.
4. **Validate at system boundaries** — the server validates every request before processing it. Client-side validation is for UX, not security.
5. **No internal details in a response** — stack traces, database errors, and service messages are logged server-side; the client gets a generic message.
6. **No sensitive data in client storage** — localStorage, sessionStorage, or cookies without httpOnly.

## Dependencies
- Before adding one, check that it is maintained and has no known vulnerabilities. Address high and critical findings from the language's audit tool.
