# Where the pages live — settled before the first draft

`/adf:end-user-docs` reads this at step 1, when `docs/END-USER-DOCS.md` doesn't name the end-user doc
or the drafts location yet (a placeholder, a `TODO(team)`), and with the argument `settings`.
`/adf:adopt` and `/adf:upgrade` read it when they add the module. Asked in the middle of a feature,
these two questions get a quick answer, and the pages end up away from the guides people use.

1. **List what's there first.** The team may already keep its guides in the tool, one page per feature.
   Read only, through the project's server for the doc tool:
   - **ClickUp:** the Docs in the tracker's space — `clickup_search` with `asset_types: ["doc"]` and
     the space in `location.projects`, every page of results. Then `clickup_list_document_pages` for
     each one that could hold guides: its page tree, and who can see it (`privacy`).
   - **Another tool:** its server's search or list, in the space the team works in.
   - **No server connected in this session:** say so, and ask for the links.
2. **Ask both, in one round,** each with what you found and your recommended answer:
   - **The end-user doc:** the one its readers already use. Recommend the doc whose pages are guides
     to the product, and say who can see it.
   - **The drafts location,** one of two:
     - **A private doc its readers aren't shared on.** Recommend it when the end-user doc is shared
       with people outside the team.
     - **The end-user doc itself,** as `[Draft]` pages where the final ones will go. Everything stays
       in one place, but its readers see each draft, so the team has to accept that.
3. **Create a doc only when the developer names it:** its name, where it goes, and who can see it, in
   their answer. Neither question's answer is "I'll create one". Create it as named, read back where it
   is and who can see it, and give its link.
4. **Write the answers** in `docs/END-USER-DOCS.md`, each doc with its link and ID: in the adoption's or
   the upgrade's pull request, or on the feature's branch in a commit of its own
   (`docs: settle where the end-user pages live`). Ask for any other placeholder left there in the
   same round.
5. **No answer yet:** leave `TODO(team)` with the question. At an adoption or an upgrade, add the line
   to the pull request's `## Follow-ups`:
   `- [ ] \`/adf:end-user-docs settings\` — nothing can be drafted until the end-user doc and the drafts location are named (module end-user-docs)`.
   In a feature, the page's draft waits for the answer. Its line in the spec stays: the page is
   needed, wherever it goes.

Before going on, check:

- [ ] The tool's existing docs were listed before the question, or the report says no server was connected
- [ ] The end-user doc and the drafts location are in `docs/END-USER-DOCS.md` with their links, or a `TODO(team)` and its follow-up are
- [ ] No doc was created that the developer didn't name

## Rationalizations (do not accept these)

| Agent says... | Why it's wrong |
|---|---|
| "There's no drafts location, so I'll create a doc for it" | In a field case it landed at a folder's root, away from the guides, and archiving it still left it in search. Ask which place; create one only when the developer names it. |
| "The settings can wait for the first draft" | By then the spec is approved around them. In a field case, the page was marked Not applicable while they were empty, and came back as a change request. |
