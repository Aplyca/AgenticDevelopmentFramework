# Screenshots in a stakeholder update

`/adf:stakeholder-update` reads this at step 4: for the review update of a change people see, and
for any other update whose change words can't show.

## When they're needed

**The review update of a change people see** — a new control, a layout, a design, a flow — carries
them by default, each beside the step it shows. Numbered steps that describe a control don't stand
in for it: the followers check there that it looks right before it goes live. The developer keeps
or drops each one before the update posts (`review.md`).

Elsewhere, a screenshot earns its place when words can't do the job:

- a before and after of something visual;
- a choice between designs, in a question that asks them to pick — a draft for the developer's yes.

Not for back-end work, for a text change a sentence can quote, or as proof that it works: the
preview link and the sentence do that. The delivered update rarely needs one — the review update
showed the change, and each update adds only what's new.

**Around three to an update.** Take more only when each extra one shows something the others
don't — another state, or a screen size where the change differs — and say in your report why each
extra one is there. Each image sits next to the sentence it illustrates.

## Taking them

Take them from the preview or the live site, **read-only**: submit no form, change no setting, edit
no content.

**Neither shows the change** — it appears only once someone enters data there, as a new filter does
before there's anything to filter: take them on the local environment, with its test data. Start it
again with the project's start task if `/adf:open-pr` stopped it (`AGENTS.md` § Quick reference),
stop it after with the stop task — never down or reset — and say in the update that the pictures
show test data. Check them as closely: test data can still look like a real person's.

With Playwright (the `e2e` module, or a browser tool the session has):

- Use a desktop viewport, such as 1440×900, and `deviceScaleFactor: 2`, so text stays sharp
  when the tracker scales the image down.
- Wait for the data the shot depends on: the element with its content, not only the page load.
- Hide consent banners by injecting CSS after load, such as
  `page.addStyleTag({ content: '<banner selector> { display: none !important; }' })`. **Never
  accept or decline cookies** — either one records a consent choice on the site.
- Screenshot the element the sentence points at (`locator.screenshot()`), not the full page.
- Save each file outside the repository, named for what it shows.

Look at each image before it's used, and drop one that shows what it shouldn't: personal data, a
draft entry, an error. Your report names each file you posted or handed over.

## Posting them

When `docs/TRACKER-INTEGRATION.md` § Stakeholder updates › **Images in comments** says the comment
tool can show an image inline, the update carries its screenshots, each beside its sentence —
whether it posts on its own or on a yes. Read it back: each image shows where it should.

When it can't:

- **An update that posts on its own** carries no placeholder: post the text, and hand the files to
  the developer in your report, to add in the tracker if they want them.
- **A draft** — the review update is one — carries a `[Screenshot N: <what it shows>]` line of its
  own where each image goes, with each file's path next to its placeholder. Once it's approved,
  post the text with the lines in place, and ask the developer to paste each image over its
  placeholder. Once they have, read the comment again where the tracker shows a pasted image in
  its text (§ Stakeholder updates), to confirm each one replaced its placeholder.

Never upload the images to the task as attachments to "embed" them, unless that's how
**Images in comments** says the tool shows one inline: an attachment lands on the task, away from
the sentence it illustrates.

## Rationalizations (do not accept these)

| Agent says... | Why it's wrong |
|---|---|
| "The numbered steps describe the new control, so the review update needs no picture" | A control described in words is hard to picture and harder to approve. A change people see carries its screenshots; the developer drops what they don't want. |
| "The preview shows nothing until data is entered, so there's nothing to capture" | Take them locally, with the test data, and say so. The update may be the only place the followers see the change before it's live. |
| "A screenshot proves the change works" | The preview link and the sentence say that. A picture is for what they need to see: a design to validate, a choice to make. |
| "I'll add a shot of every page it touches, so they see everything" | More pictures bury the one that matters. Around three, each showing what words can't; an extra one says why it's there. |
| "I'll upload the screenshots to the task so they're embedded" | An attachment lands on the task, not in the comment. Post them inline when the tool can; otherwise hand the files over. |
| "I'll accept the cookie banner to get it out of the shot" | That records a consent choice on the site. Hide the banner with CSS after load. |

## Red flags (stop and reassess)

- A review update of a change people see, with no screenshot and no reason given.
- A screenshot of a back-end change, or of text a sentence could quote.
- More than about three screenshots, with no reason given for the extra ones.
- A screenshot you haven't looked at, or one taken by clicking through a consent banner.
