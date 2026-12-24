---
# CUSTOMIZE: Update paths to match your project structure
paths:
  - "src/api/**"
  - "app/api/**"
  - "lib/**"
  - "src/lib/**"
---

# Observability Rules

What to log, and what never reaches the client, is in `code-quality.md` § Error handling and
`security.md`.

## What this project runs
<!-- CUSTOMIZE: Check off what applies to your project, and name the tool -->
- [ ] Structured logging (JSON format, log levels, correlation IDs)
- [ ] Error tracking service (Sentry, Datadog, etc.)
- [ ] Health check endpoints for each service
- [ ] Monitoring dashboards for key metrics
- [ ] Alerting on critical failures
