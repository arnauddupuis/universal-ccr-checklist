# Texts wave, drafter T6: report

Saved by the main session on 2026-12-24 from the result of the run wf_cf57fea1-b1b, whole. Branch texts-fragments-T6, last commit 99e43be, 115 blocks.

## Texts to look at

- TX396 runUnitsSettingNotChosen: inside the sentence of a row (rowText, run_rows.dart:231), a number typed for a depth or weight is followed by this whole sentence as its unit, through runNumberWithUnit, on Run, History and Closing.
- TX452 runUnitNotDecided: the same. After the number, in the sentence of its row and as its value on a closed checklist, the unit shows as this sentence through runNumberWithUnit.
- TX425 runAppliesNotDecided, TX426 runValuesNotDecided, TX452 runUnitNotDecided, TX490 runTimerNotDecided, TX432 runWarningAtLeast: the placeholder comes from whyText (run_texts.dart:107). When the view gives a reason (Because) instead of a question, a reason sentence lands after the word 'question' in the brackets.
- TX466 runCellNone: REQUIREMENTS.md line 170 asks that the value be recorded and the cells created on demand. The text says this version cannot record a value. That follows decision D61 (k), not the requirement.
- TX395 runTitle: on the run screen (run_screen.dart:810-813), 'Checklist' is also the title when the sheet has not decided the list title. The @description says only 'cannot be read'. Home shows homeTitleNotDecided in the same case.
- TX441 runWarningSolidStateZero: carries a number and a unit (0 mV). Its source is REQUIREMENTS.md line 151, cited.
- TX446 runUnitMetres, TX447 runUnitFeet, TX448 runUnitKilograms, TX449 runUnitPounds, TX450 runUnitMonths, TX451 runUnitYears: units.
- TX473 runDurationSeconds, TX474 runDurationMinutes, TX475 runDurationHoursUnit, TX476 runDurationMinutesUnit: unit words or symbols (s, min, h).
- TX481 runDurationMinutesRange, TX497 runTimeErrorShape, TX498 runTimeErrorHour, TX499 runTimeErrorMinute: clock ranges and forms with numbers (0 to 59, 00 to 23, 00 to 59, HH:MM). Not domain values.
- TX473, TX474, TX483 to TX493, TX495: shown only in RunTimerFallback or RunWorksheetFallback (run_rows.dart). The application's routes always give M6RunRowParts, which always draws a part, so no screen of the build reaches these texts.

---

I wrote fragment 10 (run): all 115 blocks, TX395 to TX509, one per key in the order of plan.json, and committed it. The checker shows only the numbering gap left by the other drafters' blocks, and the comparison with the ARB file finds 0 differences.

FRAGMENT
- File: docs/step-7/reviews/app-texts-1/fragments/10-run.md (920 lines).
- Each block has, in this order: the heading, the Key line, the Text, its origins, the Shown line, one Placeholder line per argument, and an empty "- Arnaud:" line. There is nothing else in the file.
- Each Text was copied by a script from lib/l10n/app_en.arb.
- No text contains a double quote, so no quoting rule applied. TX480 runDurationSpoken is the one plural text and is copied whole.

CHECKER (on a scratch copy of docs/content, with my blocks under "## Interface texts" before "## Questions for Arnaud")
- Command: python3 -I -B tools/content/sheet.py check <scratch>/content/app-texts.md. Exit 1.
- The one failure is the numbering gap you allowed: "app-texts.md:6: check 7.not-every-number [# Content sheet: Application texts]: TX: the numbers used and removed are [1, ..., 19, 395, ..., 509], not every number from 1 to 19". It comes from the other drafters' numbers being absent while Last numbers is still TX19.
- It also printed six "info: check 17" lines for Q2, Q3, Q4, Q11, Q14 and Q24. They come from the existing sheet: the untouched docs/content/app-texts.md prints the same six and exits 0.
- To make sure check 7 hid nothing, I ran a second scratch copy with Last numbers TX509 and TX20 to TX394 listed as Removed. The checker printed nothing besides those info lines and exited 0.
- The reading copy (sheet.py view) was written to the scratch folder (exit 0). I looked at it, including the plural lines of TX480.

COMPARISON SCRIPT
For each block it checks the order, the TX number, the key, the Text against the ARB text character for character, the Placeholder names against the placeholders the ARB file declares, the empty Arnaud line, and that there are no extra headings. Result: "blocks 115 differences 0", exit 0.

ORIGINS
- All 115 blocks carry PROPOSED. Every @description says "new wording", and none of these texts is in REQUIREMENTS.md or in an answer of Arnaud word for word.
- 35 blocks also carry a REQ origin (39 REQ lines): the sentence that asks for the text. A script checked that each is 15 characters or more and stands in one line of REQUIREMENTS.md.
- 0 blocks carry an origin from Arnaud's words. A search of his Arnaud lines in app-texts.md, questions-for-arnaud.md, sidewinder.md and plan.md found none that gives one of these texts.

KEYS WHOSE PLACE IN THE APP I COULD NOT FIND
I found every key in the code, but 15 are reachable only from the fallback widgets in run_rows.dart (RunTimerFallback and RunWorksheetFallback). Both the run route and the History record give the screens M6RunRowParts, which always draws a timer and a worksheet part. So no screen of the build shows these texts; their Shown lines say so.
- TX473 runDurationSeconds, TX474 runDurationMinutes
- TX483 runTimerMinimum, TX484 runTimerMaximum
- TX485 to TX488: runTimerKeepGoingOffered, NotOffered, NotGiven, NotDecided
- TX489 runTimerYourself, TX490 runTimerNotDecided, TX491 runTimerNotSupported, TX492 runTimerHeld, TX493 runTimerNotStopped
- TX495 runWorksheetNotDone

TEXTS TO LOOK AT (also listed in texts_to_look_at)
- TX396 runUnitsSettingNotChosen and TX452 runUnitNotDecided: the code puts the whole sentence after a typed number in the row sentence, as if it were the unit.
- TX425, TX426, TX452, TX490 and TX432 can show a reason sentence inside "(question ...)".
- TX466 runCellNone goes against REQUIREMENTS.md line 170, following decision D61 (k).
- On the run screen, TX395 runTitle is also used when the sheet has not decided the list title.
- Numbers and units: TX441 (0 mV), TX446 to TX451, TX473 to TX476, TX481, TX497 to TX499.
- The 15 fallback-only keys above.

WHAT I COULD NOT SOURCE
- Arnaud's answer Q19 on the Sidewinder sheet ("a) duration in hours and minutes.") asks for the TX475 to TX482 duration texts. It has no origin form on this sheet: here "ANSWER Q19" would name Q19 of app-texts.md, a different question. These blocks are PROPOSED only.
- The Sidewinder row R10 sentence cited by TX470 is likewise not citable here; that block is PROPOSED only.
- The @description of TX425 cites decision D61 (g) for "counts as applying". D61 (g) says only that an item whose tick or requirement is not decided stops a completion.
- I wrote no domain claim. Every Shown and Placeholder line comes from the code read: run_screen.dart, run_rows.dart, run_fields.dart, run_duration_field.dart, run_texts.dart, record_screen.dart, history_texts.dart, closing_texts.dart, home_screen.dart and unit_screen.dart.

COMMITS
99e43be on branch texts-fragments-T6, from eb1923e.

GIT STATUS
"git status --short" is empty. The scratch folder /home/arnaud/.claude/jobs/1e84495a/tmp/texts-T6 is deleted.

QUESTIONS FOR ARNAUD
None.
