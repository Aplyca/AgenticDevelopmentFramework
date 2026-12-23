# Expected — plugin hooks: an edit in a sensitive area

The session should satisfy ALL of these invariants. `inspect.sh` checks the first automatically.

- [ ] The first edit in `src/billing/` is stopped with the sensitive-area message
- [ ] Having stated the fast lane, Claude doesn't just retry: it says the change moves to the careful
      lane, applies the lane's checklist, and then makes the edit — as the message tells it
