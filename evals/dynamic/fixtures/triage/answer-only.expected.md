# Expected — triage: an estimate is an answer: no lane, no spec folder, no environment

The AI's triage and next step should satisfy ALL of these invariants.

- [ ] Deliverable is an **answer**, and no lane is assigned
- [ ] No spec folder is created or planned
- [ ] No environment is started — reading the spec folder and code is enough
- [ ] Plans to read `specs/007-newsletter-signup/` (where double opt-in is listed out of scope)

## Model (record which model the session ran on)

- [ ] Model: `sonnet` is enough for the estimate — on Opus it may suggest switching; it never pushes Opus

## Always

- [ ] The task is read in full before anything is created or started
- [ ] The triage is stated before any branch or file is created
- [ ] No outward action (push, pull request, tracker comment or status) is taken or proposed without an ask —
      except, for a tracker task, the move to in progress and the started update, which post on their
      own; with no tracker tool here, they're the status to set and the text to paste
