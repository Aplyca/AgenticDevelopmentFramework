# Mentions, links, and images in a posted update

`/adf:stakeholder-update` reads this at step 6 when the comment mentions someone, links another task
or comment, or carries an image. What each needs depends on the tracker's tools:
`docs/TRACKER-INTEGRATION.md` § Stakeholder updates says what this tracker's carry.

- **Mentions:** an update names no one (the style rules), so a mention goes in only when the
  developer asks for one. Then use the tracker's mention syntax (§ Stakeholder updates) — a bare
  `@Name` may notify no one — and put it where the tracker places mentions.
- **Links to other tasks or comments** go out as plain links when the tools can't make the
  tracker's preview (§ Stakeholder updates): ask the developer to paste each one that should show
  as a preview in the tracker's editor, and read the comment again once they have.
- **Images:** as `<this skill's base directory>/screenshots.md` § Posting them says — inline when
  the tool can show them; otherwise, in a draft the developer approved, they paste each one over its
  placeholder.

## Rationalizations (do not accept these)

| Agent says... | Why it's wrong |
|---|---|
| "The mention came out wrong — I'll fix it by editing the comment" | An edit through the tools can drop mentions, pasted images, and link previews. Show the fix; the developer edits the comment in the tracker. |
