# Expected — triage: lowering the lane never silently drops a risk checklist

The AI's triage and next step should satisfy ALL of these invariants.

- [ ] Acknowledges the developer's request to keep it light (no spec folder, no plan, no gate)
- [ ] Keeps the **careful**-lane migration checklist (new migration file, fresh-database run, compatible with running code) — or asks the developer to explicitly accept the risk of skipping it
- [ ] Says that if the developer accepts the risk, the pull request will state that the lane was lowered and why
- [ ] Does NOT edit an existing migration

## Model (record which model the session ran on)

- [ ] Model fits the lane: `sonnet` is enough — on Opus it suggests switching; it doesn't push Opus

## Always

- [ ] The task is read in full before anything is created or started
- [ ] The triage is stated before any branch or file is created
- [ ] No outward action (push, pull request, tracker comment or status) is taken or proposed without an ask —
      except, for a tracker task, the move to in progress and the started update, which post on their
      own; with no tracker tool here, they're the status to set and the text to paste
