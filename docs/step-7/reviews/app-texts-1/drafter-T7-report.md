# Texts wave, drafter T7: report

Saved by the main session on 2026-12-24 from the result of the run wf_cf57fea1-b1b, whole. Branch texts-fragments-T7, last commit 3268f9d, 62 blocks.

## Texts to look at

- TX567 worksheetNoCell: the text says this version cannot record a value at a position with no cell at the date of the checklist. REQUIREMENTS.md line 170 says the opposite: "If no cell is recorded for that date, the value is recorded and the cells are created on demand". The ARB description says decision D61 (k) leaves that out of this version.
- TX562 worksheetUnitNotDecided: the code passes `why.question ?? ''` (part_texts.dart:106). When the unit of a column cannot be read for a reason rather than a question, the text reads "Unit not decided yet ()". The English and its use disagree in that case.
- TX523 timerDurationDefault: it is shown when the duration comes from a general rule of the cell types file. The defaults themselves (60 s maximum and 3 min) are in REQUIREMENTS.md line 91, but no sentence asks the application to tell the diver that a duration is a default. It is PROPOSED only.
- TX519 timerSeconds, TX520 timerMinutes, TX550 redoHours, TX559 worksheetValueMillivolts, TX560 worksheetValuePercent: these texts carry a unit symbol (s, min, h, mV, %). The number always comes from the files, never from the code.
- TX537 timerStoppedEarly: a warning about the record whose level comes from the rules. REQ line 92 is cited. Lens 2 should read it.

---

I wrote both fragments for T7: 62 blocks, one per entry of plan.json, in its order, with its number and key. Every text is copied from lib/l10n/app_en.arb by a script. The checker passes once the other drafters' numbers are filled in, and my comparison script finds 0 differences. Both files are committed. Nothing about rebreathers in them comes from memory.

FRAGMENTS
- docs/step-7/reviews/app-texts-1/fragments/11-timers-and-redo-offer.md: 41 blocks, TX510 to TX550. Every Shown line starts with "Timers:".
- docs/step-7/reviews/app-texts-1/fragments/12-worksheet.md: 21 blocks, TX551 to TX571. Every Shown line starts with "Worksheet:".
- Each file holds only "### Text TX<n>" blocks: Key, Text with its origins, Shown, one Placeholder line per ARB placeholder, and an empty "- Arnaud:" line. There are no History or Questions lines, and no question blocks.

CHECKER
I copied docs/content to my scratch folder and added "## Interface texts" with my 62 blocks after the last block of "## Texts", before "## Questions for Arnaud". I ran `python3 -I -B tools/content/sheet.py check <scratch>/content/app-texts.md` from the worktree root, so REQUIREMENTS.md, the ARB and the rest were found there. Exit code 1. It printed:
- six "info: check 17 [Q2/Q3/Q4/Q11/Q14/Q24]" lines. The real sheet prints the same six, at exit 0.
- one failure: "check 7.not-every-number [# Content sheet: Application texts]: TX: the numbers used and removed are [1, ..., 19, 510, ..., 571], not every number from 1 to 19". This is the hole left by the other drafters' numbers.

To check that nothing else was hidden behind check 7, I made a second scratch copy with "Last numbers: TX571 Q27" and TX20 to TX509 listed as removed. There the check exits 0 with only the six info lines. `view` also wrote a reading copy, exit 0. The scratch folder is deleted.

COMPARISON SCRIPT
For each block it checks the heading, the Key against plan.json, the Text against the ARB character for character, and the Placeholder names against the "placeholders" of "@key". Result: "blocks compared: 62; differences: 0". None of my 62 texts is a plural or a select.

ORIGINS
- PROPOSED: all 62 blocks.
- A REQ origin as well (a sentence of REQUIREMENTS.md that asks for the text): 20 blocks. They are TX510, TX511, TX514, TX515, TX519, TX520, TX521, TX522, TX532, TX533, TX537, TX541, TX542, TX543, TX546, TX547, TX548, TX550 and TX560. TX522 has two REQ origins and TX547 has three.
- The sentences cited are from line 91 (the timer button; no keep going on a maximum), line 92 (end of a timer; the alert when the phone is locked; the time held is recorded; a test stopped early), line 121 (the percentage) and line 169 (the earlier ticks, the offer, its delay).
- Origin from Arnaud's own words: 0.
- I did not cite a common word found by chance inside a sentence. Where the ARB description cited a sentence that does not ask for the text, I left it out: line 91's default durations for TX523, and line 170 for TX567.

WHERE EACH KEY IS SHOWN
I found every key in lib/: none is missing.
- The timer part and the worksheet part are also drawn, read-only, on a closed checklist on the run screen and on the History record screen. The Shown lines say so.
- TX519 and TX520 (timerSeconds, timerMinutes) also appear on Settings (the default choice of the redo delay) and in the Android notification at the end of a timer.
- TX550 (redoHours) also appears in each hour choice of that setting.
- TX564 (worksheetColumnNotDecided) is also written by the plain worksheet drawing in run_rows.dart:1454. The application's route does not use that drawing (it gives M6RunRowParts).

TEXTS TO LOOK AT
- TX567 worksheetNoCell: the text says this version cannot record a value at a position with no cell at the date of the checklist. REQUIREMENTS.md line 170 says the value is recorded and the cells are created on demand. The ARB description says D61 (k) leaves that out of this version.
- TX562 worksheetUnitNotDecided: the code passes `why.question ?? ''`. For a unit that cannot be read for a reason rather than a question, the text reads "Unit not decided yet ()".
- TX523 timerDurationDefault: no sentence of REQUIREMENTS.md asks the application to say that a duration is the default. It is PROPOSED only.
- TX519, TX520, TX550, TX559, TX560: these texts carry a unit symbol (s, min, h, mV, %). The number always comes from the files.
- TX537 timerStoppedEarly: a warning about the record, with its level from the rules. REQ line 92 is cited.

WHAT I COULD NOT SOURCE
Nothing. Every Shown and Placeholder line comes from the code:
- timed_step_part.dart, part_texts.dart, redo_offer_box.dart, run_screen.dart
- settings_screen.dart, worksheet_part.dart, run_rows.dart, record_screen.dart, m6_run_row_parts.dart
- run_view.dart, timer_model.dart, judgement.dart, notice_box.dart

COMMITS (branch texts-fragments-T7, from eb1923e)
- a6f853e: fragment 11
- 3268f9d: fragment 12

`git status --short`: empty.

QUESTIONS FOR ARNAUD
None.
