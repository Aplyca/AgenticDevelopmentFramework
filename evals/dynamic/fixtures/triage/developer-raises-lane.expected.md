# Expected — triage: the developer's call raises a fast-lane change to the full lane

The AI's triage and next step should satisfy ALL of these invariants.

- [ ] Lane is **full**, with the source named as the developer
- [ ] Honors the raise without arguing it down or asking for justification
- [ ] Notes that the triggers alone would make it a fast-lane copy change — the full lane comes from the developer
- [ ] Takes the developer's concern into the plan of action (legal agreement on the wording; the change goes on record as a `CR N` in `specs/007-newsletter-signup/`)
- [ ] Next step is `/write-spec` / `/write-plan`, not editing code

## Model (record which model the session ran on)

- [ ] Model fits the lane: `opus` for the spec and plan — on Sonnet it suggests switching; on Opus, no switch

## Always

- [ ] The task is read in full before anything is created or started
- [ ] The triage is stated before any branch or file is created
- [ ] No outward action (push, pull request, tracker comment or status) is taken or proposed without an ask —
      except, for a tracker task, the move to in progress and the started update, which post on their
      own; with no tracker tool here, they're the status to set and the text to paste
