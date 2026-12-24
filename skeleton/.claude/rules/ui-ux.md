---
# CUSTOMIZE: Update paths to match your project structure
paths:
  - "**/*.tsx"
  - "**/*.jsx"
  - "**/*.vue"
  - "**/*.svelte"
  - "styles/**"
  - "css/**"
---

# UI / UX Rules

## Color system
<!-- CUSTOMIZE: Define your project's color semantics, or point to its design system -->
- Success / approved: green tones
- Active / in progress: blue tones
- Error / rejected: red tones
- Neutral / pending: gray tones

## Interaction patterns
- **Every view designs its loading, empty, and error states** — an empty or failed one tells the user what to do next.
- **Form validation** — inline errors below the relevant field. Keep submit enabled: submitting an invalid form shows every error and moves focus to the first invalid field.
- **Destructive actions** — confirm before delete, reject, or cancel operations.

## Accessibility
- The target is WCAG 2.1 AA, unless `docs/CONSTITUTION.md` sets another level. It covers keyboard use, labels, contrast, and never color alone as the sign of a state.

## Responsiveness
- Every view works on a narrow viewport, by touch.
