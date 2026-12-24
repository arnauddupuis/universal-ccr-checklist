# Texts wave, drafter T3: report

Saved by the main session on 2026-12-24 from the result of the run wf_cf57fea1-b1b, whole. Branch texts-fragments-T3, last commit c26ed0f, 81 blocks.

## Texts to look at

- TX380 refusalLevelNotDecided: the level dialog (lib/ui/levels/level_dialog.dart, around line 269) shows this sentence for every level that cannot be edited (EditableLevel.editable is false). That includes a level the installed application no longer ships and a limit that is not a bound. For those two, the words 'not decided yet' do not match what the code checks.
- TX203 reminderPermissionText: its @description quotes the old line 179 of REQUIREMENTS.md ('the galvanic cells are nearing their end of life'). D118 (a) records this. The block cites the current line ('the cells are nearing...'). The English text itself does not use that phrase.
- TX218 unitCellCount: the text carries a digit, the plural form '=1{1 cell}'. The number shown comes from the model or the unit, never from this text.
- TX242 unitDeleteNotOffered against TX373 refusalRecordedRuns: the same situation is told in two wordings ('A checklist is recorded' and 'Checklists are recorded'). This is wording only, with no diving content.
- TX228 unitModelRetired and TX385 refusalModelRetired: two keys with the same words, so two blocks by D115 (c) (2). This needs no change.

---

I wrote both fragments for T3: 81 blocks, one per key of plan.json, in its order and with its numbers. They are committed on branch texts-fragments-T3. The checker's only failure is the gap in the TX numbers left by the other drafters' blocks. My comparison against app_en.arb found 0 differences.

FRAGMENTS
- docs/step-7/reviews/app-texts-1/fragments/06-units.md: 55 blocks, TX203 (reminderPermissionText) to TX257 (unitDeleting). Every Shown line starts "Units: ".
- docs/step-7/reviews/app-texts-1/fragments/09-refusals-and-shared-words.md: 26 blocks, TX369 (commonTryAgain) to TX394 (commonWriteFailed). Every Shown line starts "Refusals and shared words: ".

Each block has, in order: Key, Text (copied by script from lib/l10n/app_en.arb), its Origin sub-lines, Shown, one Placeholder line per argument, and an empty "- Arnaud:" line. There is nothing else in either file. Each Shown line comes from reading the widget and the condition that shows the key in lib/. Other texts are named by their TX number and key, not quoted (D19).

CHECKER
Set-up: I copied docs/content into my scratch folder and added "## Interface texts" with both fragments just before "## Questions for Arnaud" in the copy of app-texts.md. The checker was run from the worktree root, where it finds REQUIREMENTS.md, questions-for-arnaud.md and app_en.arb.

Command: python3 -I -B tools/content/sheet.py check <scratch>/content/app-texts.md. Exit code 1. It printed:
- Six "info: check 17 [Q2], [Q3], [Q4], [Q11], [Q14], [Q24]: a sentence that this answered question quotes is not in REQUIREMENTS.md; the quote is kept as the record of what he was asked". The unmodified docs/content/app-texts.md prints the same six.
- The only failure: "app-texts.md:6: check 7.not-every-number [# Content sheet: Application texts]: TX: the numbers used and removed are [1, ..., 19, 203, ..., 257, 369, ..., 394], not every number from 1 to 19". It comes from the head line "Last numbers: TX19" and the absent blocks of the other drafters.
- With "Last numbers: TX394" in the copy, the only failure left is that same check 7 gap.

I also checked that the new origin forms are really verified. In a probe copy, a wrong REQ quote gave "check 17.req [TX219]" and "ANSWER GENERAL R99" gave "check 17.general".

The reading copy (sheet.py view) was written with exit 0, and I read it.

COMPARISON SCRIPT
My own script read both fragments, plan.json and app_en.arb. For each block it compared the heading TX number, the Key, the Text against the ARB English, and the Placeholder names against both the ARB placeholders and the arguments of the ICU message. It also checked one Shown line and that the block ends with "- Arnaud:". Result: "blocks compared: 81, differences: 0", exit 0.

ORIGINS
- PROPOSED: all 81 blocks.
- REQ origin, 8 blocks:
  - TX203: line 179, "We need to display a warning when the cells are nearing their end of life. The warning is shown on the home screen, during the checklist and as a notification."
  - TX217, TX218, TX224: line 137, "The user chooses 3 or 4 cells when creating the unit, ..."
  - TX219, TX220, TX221, TX231: line 90, "some items only apply when the unit is equipped with specific hardware".
- His words, 2 blocks, as the answer that asks for the text: ANSWER GENERAL R11 on TX387 (R11 (c), "yes it's enough") and on TX389 (R11 (b), "no he may not").
- No text is his word for word.
- Several @descriptions cite decisions (D40, D44, D59, D78). These are not origins, so those texts are PROPOSED only.

CORRECTIONS BEFORE THE LAST COMMIT
I fixed two of my own Shown lines after checking them against the code:
- refusalModelRetired (TX385) is raised only when a unit is created. In addUnit, _refuse(modelRetired) runs before the shared field checks, and correctUnit never raises it.
- The list of archived units (TX246) is opened from the settings by the row of TX92.

KEYS WHOSE PLACE I COULD NOT FIND
None. I found every key in lib/ outside lib/l10n.

WHAT I COULD NOT SOURCE
Nothing that a text of mine depends on. Domain wording I did not change:
- TX203 says a cell "nears one of its age limits"; its source is line 179.
- TX389 concerns the order of the levels; its source is R11 (b).

COMMITS on texts-fragments-T3, from eb1923e
- 106d429: fragment 06
- d07c0f0: fragment 09
- c26ed0f: the two Shown corrections

"git status --short" is empty. The scratch folder /home/arnaud/.claude/jobs/1e84495a/tmp/texts-T3 is deleted. I wrote nothing under /tmp, in docs/content, or in any ARB file.

QUESTIONS FOR ARNAUD
None. The disagreement on TX380 is between a text and the code, not a diving point. It is in "Texts to look at" for the main session.
