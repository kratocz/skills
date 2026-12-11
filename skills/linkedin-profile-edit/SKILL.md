---
name: linkedin-profile-edit
description: Edit the user's own LinkedIn profile through browser automation — headline, About, positions, Featured links, licenses and certifications, Open to Work — including a profile kept in two languages. Carries the traps that motivate it — typed text silently losing characters (verify by the field's character counter), every language tab saved on its own, the headline overwritten after a position is added, and defaults that notify the network or offer a post. Use when the user says "přidej to i do LinkedInu", "uprav můj profil na LinkedInu", "změň titulek na LinkedInu", "přidej pozici na LinkedIn", "update my LinkedIn profile", "add this position to LinkedIn", "change my LinkedIn headline". Not a LinkedIn post, comment or message — this skill only edits profile sections.
license: MIT
---

# LinkedIn Profile Edit

Change sections of the user's own LinkedIn profile in their logged-in browser, through whatever browser automation the harness offers (Claude in Chrome, for example). The profile is public and usually belongs to someone who is being looked up right now, so every edit is verified twice: by the character counter before saving and by reading the saved text back.

Interface labels quoted below come from the Czech interface and are examples; the same controls carry other labels in other interface languages. LinkedIn changes its forms often: when a control is missing or behaves differently from what is written here, trust the page, say so in the report, and keep the checks.

## Rules for every edit

- **Change only what the user asked for, with text the user approved.** If you find something else wrong while reading the profile, report it and ask; do not fix it on your own.
- **No announcements.** Leave "Oznámit v síti" (notify network) off, decline every offer to post or share ("Přeskočit", "Ne, děkuji"), skip "people you may know" screens without connecting anyone, close Premium offers.
- **Never sign in for the user.** If the browser is logged out, ask the user to log in and continue afterwards.
- **Add no personal data** (birth date, address, identification numbers, phone) unless the user asks for that field by name.
- **Do not upload files** (a CV in PDF, images) unless asked.

## Step 1 — Read the current state

1. Open the profile and read its text. Sections below the fold load lazily, so scroll before reading.
2. Find out how many languages the profile has: the "Jazyk profilu" (profile language) box lists them, one of them primary.
3. For a field that exists per language, do not trust the profile page. The owner's view mixes languages: on 2026-12-11 it showed the About text of the secondary language under the headline of the primary one. Open the edit dialog and read each language tab.

The two dialogs used most have direct addresses: `/in/<profile-slug>/edit/intro/` (name, headline, current position) and `/in/<profile-slug>/edit/forms/summary/new/` (About). The others open from the pencil and plus icons of their sections.

## Step 2 — Agree on the text

Show the user the exact text for every language the profile has and wait for approval. Then compute the length of each approved text locally (a one-line script, not by eye); that number is what the form's counter has to show. Limits seen: headline 220 characters, About 2,600, position description 2,000.

## Step 3 — Enter the text

How to enter text depends on the kind of field:

- **A real text field** (`<textarea>`, `<input>`, a select): set its value with the tool's form-filling action, not by simulated typing. Typing into the small description field of the edit-position dialog dropped about 13 of 715 characters on 2026-12-02, and the result looked plausible in a screenshot.
- **A rich editor** (a `contenteditable` block: the About editor, the headline, the description in the add-position form): form filling fails there ("DIV is not a supported form input"), so click into it and type.
  - To replace the whole text: click into the editor, select all, type.
  - To change one place in a long text, replace a single word instead of retyping everything: click into the word, move to the start of the word (Alt+Left on macOS), extend the selection by one word (Shift+Alt+Right), look at a zoomed screenshot to confirm which word is highlighted, then type the replacement. A double-click does not select a word in these editors, and a click can land in the neighbouring word, so confirm the highlight every time.

After entering, compare the counter under the field with the number from step 2. If they differ, find the difference and fix it before saving.

## Step 4 — Save, one language at a time

Each language tab is saved on its own. Save the primary language first. LinkedIn then offers to update the other language ("Aktualizovat profil"); accept, or reopen the dialog and switch the tab. Save before switching tabs: whether unsaved text survives a tab switch has not been verified.

After a save, close whatever LinkedIn puts on top: a Premium offer, an offer to post the change, a list of people to connect with.

## Section notes

**Positions.**
- The company has to be chosen from the suggestions under the field (that also attaches its logo); typed text alone is not enough.
- "V současné době tady pracuji" (I currently work here) is pre-checked and the start date defaults to the current month. For a past position uncheck it first; only then do the end-date fields appear.
- Before saving, make sure notify-network is off and nothing like "update my headline" or "end my current position" is checked.
- **After adding or editing a position, open the intro dialog and read the headline on every language tab.** On 2026-12-11 a profile was found with its primary headline replaced by "<job title> ve společnosti <company>" of a two-month contract from eleven years earlier, a week after that position had been added, and with the primary-language headline sitting in the secondary tab. The add-position form had shown no headline checkbox, so a missing checkbox proves nothing. If the headline changed, tell the user and restore the approved text once they agree.

**Featured.**
- The preview of a new link often fails the first time and loads after "Zkusit znovu" (try again). GitHub addresses that point into a branch or folder never get a preview; repository roots do.
- A new item lands first and the reorder dialog reacted neither to dragging nor to the keyboard, so add items in the reverse of the wanted order.
- "Smazat" (delete) removes the item without asking.

**Licenses and certifications.**
- An entry saved with a year but no month shows as issued in January ("Vydáno 1/<year>"). Get the real month before saving.
- After saving, LinkedIn offers a post about the certificate; decline.

**Open to Work.** After saving the preferences LinkedIn offers a post; decline.

## Step 5 — Verify and report

1. Reload the profile and read the changed section back as text.
2. For a per-language field, open the dialog, read every tab, and close it without saving.
3. Close the tabs you opened.
4. Report: what changed in which language, the counter values, which offers you declined, and anything you found wrong and left alone, with a question whether to fix it.
