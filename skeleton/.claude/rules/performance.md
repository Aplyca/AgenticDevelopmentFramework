---
# CUSTOMIZE: Update paths to match your project structure
paths:
  - "**/*.tsx"
  - "**/*.jsx"
  - "**/*.vue"
  - "**/*.svelte"
  - "package.json"
  - "requirements.txt"
  - "go.mod"
  - "Cargo.toml"
---

# Performance Rules

- **Measure before optimizing.** A change made for speed says what was measured, before and after.
- **Weigh a dependency's size** where it ships to the client, and load heavy modules on demand.

## Budgets and known slow paths
<!-- CUSTOMIZE: what this project holds itself to and what already hurts. Delete what doesn't apply.
- Page weight or load time: e.g. LCP under 2.5s on the article page
- Response time: e.g. p95 under 300ms for /api/search
- Known slow paths: e.g. the export query — page it, never load it whole -->
