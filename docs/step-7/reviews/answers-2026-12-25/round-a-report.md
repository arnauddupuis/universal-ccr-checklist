# Round A of his answers of 2026-12-25: the documenter

Worktree: `/home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_17a48362-505-1`. Branch: `answers25-a-requirements`, cut from `main` at `779d542` (checked first: the top level was the worktree, HEAD `779d542`, status empty).

Commits, in order:

1. `f413181` REQUIREMENTS.md: W13 to W38 (W30 held), and everything that quotes a changed sentence. Whole check: exit 0.
2. `9c05ab0` the new file `docs/step-7/reviews/answers-2026-12-25/proposed-sentences.md` (W39 to W50).
3. `aa3f053` `docs/step-7/requirements-findings.md`: notes for FU1 and FU2.
4. `8b0d426` `docs/step-7/database.md`: a note for FU7.
5. `16b40ca` `docs/step-7/reviews/answers-2026-12-23/proposed-sentences.md`: a note at the top, and one note per item of "Wait for a follow-up". Whole check on this last commit, clean tree: exit 0.

## The whole checks

- **First check, before any edit (on `779d542`).** The first try was stopped by me. One test had already failed, `test/data/db/run_hash_storage_test.dart`, "the identifiers of what a run points to …", with "TimeoutException after 0:00:30.000000". The machine was very busy then (load average 44). Run alone, that file passed: "00:04 +14: All tests passed!". I ran the whole check again before any edit. Its last lines: "02:50 +10: All tests passed!", "PASS", "exit 0". Unit and widget tests: "+8756 ~1: All tests passed!".
- **Check on `f413181` (the REQUIREMENTS.md commit alone, clean tree).** Last lines: "02:10 +10: All tests passed!", "PASS", "exit 0". Tests: "+8756 ~1: All tests passed!".
- **Check on `16b40ca` (the last commit, clean tree).** Last lines: "01:56 +10: All tests passed!", "PASS", "exit 0". Tests: "+8756 ~1: All tests passed!".
- Before the commit I also ran: `dart format --set-exit-if-changed lib test` (0 changed); the flutter tests of the 13 test files I changed plus `test/l10n` ("+373: All tests passed!"); the tests of `tools/content` ("Ran 485 tests", OK); `tools/license_headers.py check` (exit 0); `sheet.py check` of the three sheets (exit 0); `python3 -I tools/gate.py M0 M2 M3 M4` (22, 16, 49, 35 requirements, 0 not proven).

## `wc -l REQUIREMENTS.md`

257 before, 257 after. No line was added or removed. 21 lines changed: 11, 34, 37, 39, 76, 78, 84, 90, 92, 96, 98, 101, 105, 116, 121, 137, 142, 169, 172, 173, 223.

## W13 to W38, one by one

His words for all of them: "all yes" (`docs/step-7/questions-for-arnaud.md`, line 137, under "## Sentences for REQUIREMENTS.md from your answers of 2026-12-23 (W13 to W38)"). A script copied each sentence from between the backticks of its entry in `docs/step-7/reviews/answers-2026-12-23/proposed-sentences.md`. No sentence was retyped. Each sentence now stands in REQUIREMENTS.md exactly as it is between those backticks. It is quoted below after the place.

**In: 25 sentences. Held: W30 only.**

- **W13, in, line 11.** Place: right after "I validate a proposal for its text.", as the entry says. Text: `A build may go to the testers, or to my own phone, with a disclaimer text that I have not validated yet.` Row: INT-14 (MC).
- **W14, in, line 11.** Place: at the end of line 11, as the entry says. Text: `When the text of the disclaimer changes, it is shown again, also to a diver who ticked "Do not show anymore".` Row: INT-15 (M0).
- **W15, in, line 11.** Place: at the end of line 11, after W14, as the entry says. Text: `When Android has stopped the application, or has closed only its screen, the application starts again from its first screen when the diver comes back: the disclaimer is then shown again if "Do not show anymore" was not ticked.` Row: INT-16 (M0).
- **W16, in, line 34.** Place: at the end of line 34, as the entry says. Text: `The copyright notice appears on the "About" screen and in a NOTICE file, with the year starting at 2026. Every source file gets the Apache header.` No new row: the row PLAT-29 is extended (see "Rows").
- **W17, in, line 37.** Place: right after "the Imperial setting only changes depths to feet and weights to pounds (lb).", as the entry says. Text: `With the Imperial setting, the reminder "a bubble check before 3 m" is shown in feet.` Row: PLAT-37 (MC).
- **W18, in, line 39.** Place: at the end of line 39, as the entry says. Text: `The time of a checklist is written on 24 hours, with no seconds, in every language, English included: for example "14:05".` Row: PLAT-38 (M0).
- **W19, in, line 76.** The entry gives line 76 and no place, so the sentence goes at the end of line 76 (the rule of the brief). Line 76 ends with a comma, so the line now reads "- a **label** to identify it, The label is internal, …". Text: `The label is internal, for us to identify the field: the diver never sees it.` Row: FIELD-60 (M5).
- **W20, in, line 84.** Place: at the end of line 84, as the entry says. Text: `On the Sidewinder, while the millivolts in air are empty, the diver can tick the steps after them and fill the millivolts later.` Row: FIELD-61 (M5).
- **W21, in, line 90.** The entry gives line 90, "the line that names these marks", and no place: at the end of line 90. Text: ``The marks of the paper forms (the `**` and square brackets of the rEvo form, the `***` of the O2ptima form, the bullets of the FX CCR) are not shown: the diver sees only the text without the marks.`` Row: FIELD-62 (MC).
- **W22, in, line 92.** Place: in place of the words after "**End of a timer:**", up to "in the settings.", as the entry says. The title is not written twice. Text: `the application shows it, vibrates and plays a sound. In the settings the diver can turn off either the sound or the vibration; both cannot be off at the same time (both can be on).` No new row: FIELD-43 now quotes the new sentence.
- **W23, in, line 92.** Place: right after "The time a test was really held is recorded.", as the entry says. Text: `When a timer is left running, the application is left for a long time and "keep going" is chosen on the way back, the whole time since the start is the time held.` Row: FIELD-63 (M6).
- **W24, in, line 96.** Place: right after "They are shown under their step.", which ends line 96. Text: `On the FX CCR, the lettered sub-steps have no tick of their own: only the step has a tick, as on the form.` Row: FIELD-64 (MC).
- **W25, in, line 101.** Place: at the end of line 101, as the entry says. Text: `Every pre-configured checklist gets both, as optional fields, also when its form prints neither.` Row: FIELD-65 (MC).
- **W26, in, line 98.** The entry gives only the section "Fields". I chose line 98, "Every step is a tick", because the sentence completes it ("only words to confirm with the tick"). The other candidate was line 88 (printed limits that are not about cells): it is about values outside a range, and this sentence is about steps with no number. Text: `A step that prints a state to check and no number ("the cylinder is full", "it maintains full pressure", "stable") is only words to confirm with the tick, with no warning.` Row: FIELD-66 (MC).
- **W27, in, line 78.** The entry gives only the section "Fields". I chose line 78, "an **answer**, which has a type.", the line of the answer that is typed. The other candidate was line 80 (types that are not basic, such as `O2Cell`): it is about what a value means, not about how a number is typed. Text: `A number typed with something around it (a space, as in " 10.2", or a unit, as in "52 mV") is refused and a message is shown.` Row: FIELD-67 (M5).
- **W28, in, line 116.** The entry names lines 114 and 116 and no place. I chose the end of line 116: it is the later of the two and ends the list of the four steps, and the sentence is about both computed columns. Text: `Printed words that tell the diver to fill a column that the application computes itself are changed so that they no longer ask the diver to compute.` Row: LIN-23 (MC).
- **W29, in, line 121.** Place: at the end of line 121, as the entry says. Text: `The other values that the application computes, for example the "/ .21" column of the worksheet, are shown the same way: 2 decimals, cut.` Row: LIN-24 (M6).
- **W30, HELD, line 138.** Held by decision D130 (d) until his answer to FU12. Not written.
- **W31, in, line 142.** The entry says "after the list of lines 139 to 142": at the end of line 142, the last item of that list. Text: `A diver may not set the levels of one reading out of order, for example a warning below 8 mV while the critical level is below 9 mV.` Row: CELL-35 (M4).
- **W32, in, line 142.** Place: right after W31, as the entry says. Text: `The age limits are counted in whole months or whole years.` Row: CELL-36 (M4).
- **W33, in, line 137.** The entry gives only the section "O2 cells". I chose line 137, the line of the cells of a unit (how many, chosen when the unit is created); the sentence is about a unit whose cells are not entered. The other candidate was line 135: it is about the dates of one cell, not about the cells of a unit. Text: `When none of the cells of a unit are entered, the application warns that cells of the unit are not entered: it is a critical warning (red).` Row: CELL-37 (M4).
- **W34, in, line 169.** Place: at the end of line 169, as the entry says. Text: `The delay is a setting: the diver can set it up to 24 hours, and can turn the offer off altogether (it is his or her responsibility).` Row: CHK-50 (M7).
- **W35, in, line 172.** Place: right after "The exception is a scanned paper list dated the same day as the scan.", which ends line 172. Text: `The date that is compared is the one written on the paper: it has priority.` Row: CHK-51 (M9).
- **W36, in, line 173.** Place: at the end of line 173, as the entry says. Text: `A checklist aborted before any reading is typed still records the warning for the age of a cell that the screen showed.` Row: CHK-52 (M7).
- **W37, in, line 223.** The entry says "added to line 223", with no finer place: at the end of line 223. Text: `A version is a whole number (1, 2, 3…) that goes up by one each time a validated checklist changes, a corrected word included.` Row: PRE-47 (MC).
- **W38, in, line 105.** The entry gives no line. I chose line 105, "Wording": it is the line about what becomes of the words of the paper forms (their spelling mistakes are corrected), and this sentence says what of the forms is left out. The other candidate was line 90: it is about items that depend on hardware. Text: `The logos and the page numbers that the forms print are left out of the application, on every unit.` Row: FIELD-68 (MC).

Points for the main session to look at (presentation, not domain):

- Line 76 now reads "it, The label …": the brief's rule puts the sentence at the end of the line, and the line ends with a comma.
- On line 11, W13 now stands before "It is shown when the application starts". "It" still means the disclaimer, but it now follows "a disclaimer text that I have not validated yet".

## Rows of `docs/step-7/requirements-reading.json`

There are 23 new rows, all with status "new", and 2 changed rows. The file was stamped with `reading.py stamp` (sha `bcb25505e80f…`): 393 rows, result OK. The milestone of each new row is set in `tools/step5-plan/generate.py`, in a commented block after `new('MC', 'PRE', 46)`.

**New rows under a milestone whose gate is met (`tools/gates-done.txt`: M0, M2, M3, M4).** Each is named in the test that already proves it. I added a comment only: no logic, no test name changed.

- INT-15 (M0, W14): `test/ui/disclaimer/disclaimer_test.dart`, the comment above "a choice kept for another text shows the disclaimer (U9)".
- INT-16 (M0, W15): `test/ui/disclaimer/disclaimer_test.dart`, a comment above "\"Accept\" with the box unticked: … the disclaimer is shown again at the next start". **For the reviewer:** the test proves the part of the application, that a new start with the box unticked shows the disclaimer again. That Android starts the application again from its first screen in the two cases was seen on a device (`docs/step-7/m0-device-run.md`, steps 7 and 9). The comment says so.
- PLAT-38 (M0, W18): `test/core/dates/clock_time_test.dart`, the header comment. Its old sentence "REQUIREMENTS.md gives no format for a time of day … it is listed as a question for Arnaud" was replaced by the PLAT-38 quote.
- CELL-35 (M4, W31): `test/data/repositories/level_order_test.dart`, the header comment.
- CELL-36 (M4, W32): `test/data/repositories/level_editor_test.dart`, a comment above "a number of months or years that is not whole is refused …".
- CELL-37 (M4, W33): `test/ui/units/cells_not_entered_test.dart`, the header comment.
- `gate.py` after the change: M0 22 requirements, 0 not proven; M2 16, 0; M3 49, 0; M4 35, 0.

**New rows under a milestone whose gate is not met.** These need no test now:

- INT-14 (MC)
- PLAT-37 (MC)
- FIELD-60 (M5)
- FIELD-61 (M5)
- FIELD-62 (MC)
- FIELD-63 (M6)
- FIELD-64 (MC)
- FIELD-65 (MC)
- FIELD-66 (MC)
- FIELD-67 (M5)
- FIELD-68 (MC)
- LIN-23 (MC)
- LIN-24 (M6)
- CHK-50 (M7)
- CHK-51 (M9)
- CHK-52 (M7)
- PRE-47 (MC)

The milestone choice is mine. It follows the plan's table: content of a sheet is MC, the run screen is M5, timers and the worksheet are M6, completion and the record are M7, the import is M9. Where a row of the same kind sits on the same line, I used its milestone. The main session may move any of them.

**Changed rows:**

- PLAT-29 (M0, status stays "new"). Its quotes and text take W16, and the note says why. U11, the answer behind W16, was already proven under PLAT-29: the About screen and NOTICE in `test/ui/about/application_about_screen_test.dart`, the header by `tools/check.sh` ("# PLAT-29"). So no new row was made for W16.
- FIELD-43 (M6, status stays "new"). Its quote "this behaviour can be modified in the settings." became the second sentence of W22. Its text and note follow.

## Held: needs a test

None. Every new row under M0 or M4 has a test that already proves it (see the list above).

## Every file that followed a changed sentence (commit `f413181`, numstat: added and removed lines)

- `REQUIREMENTS.md`: 21 / 21.
- `docs/step-7/requirements-reading.json`: 215 / 7.
- `docs/step-7/requirements-reading.md` (generated): 27 / 4.
- `docs/step-5/requirements-coverage.md` (generated): 34 / 11.
- `tools/step5-plan/generate.py`: 11 / 0 (the `new(...)` table and its comment).
- `docs/content/app-texts.md`: 15 / 14.
  - The 13 `Origin: REQ` lines that quote the first sentence of line 92 (W22): the quote only. Their "- Arnaud: ok (chat, 2026-12-25)" lines are not touched (decision D130 (b)).
  - TX105: its one `Origin: REQ` line quoted two sentences of line 37 as one piece, and W17 now stands between them. The piece is cut into two `Origin: REQ` lines at the place of W17, with the words unchanged. Its Text, Shown and Arnaud lines are not touched. **This adds one Origin line to the block: the main session should know.**
- `docs/step-7/views/app-texts.view.md` (regenerated): 14 / 14. The views of `cell-types` and `sidewinder` were regenerated too. Nothing in them changed.
- `lib/l10n/app_en.arb`: 7 / 7, descriptions only.
  - 6 descriptions quote line 92 (W22): the keys at lines 607, 615, 623, 956, 960 and 964 of the file.
  - 1 description, `settingsMeasurementNote`, quotes line 37 (W17): the quote is cut in two as for TX105.
  - No text changed. Every description keeps its beginning. The other four ARB files quote neither sentence.
- `lib/data/settings/timer_end_choice.dart` 3 / 2, `lib/ui/settings/settings_screen.dart` 3 / 2, `lib/startup/timer_alerts_wiring.dart` 3 / 2: the quote in a comment only.
- Tests, the quote only, in comments and in the FIELD-43 constants used in test names:
  - `test/data/settings/phone_settings_test.dart` 7 / 4
  - `test/startup/timer_end_choice_failed_read_test.dart` 6 / 4
  - `test/startup/timer_end_choice_first_read_test.dart` 6 / 4
  - `test/startup/timer_end_choice_new_process_test.dart` 6 / 4
  - `test/startup/timer_end_choice_wiring_test.dart` 7 / 4
  - `test/ui/settings/phone_settings_view_model_test.dart` 6 / 4
  - `test/ui/settings/settings_android_changes_test.dart` 7 / 4
  - `test/ui/settings/settings_phone_sections_test.dart` 7 / 4
- Tests that name a new row (comments only):
  - `test/ui/disclaimer/disclaimer_test.dart` 11 / 1
  - `test/core/dates/clock_time_test.dart` 4 / 3
  - `test/data/repositories/level_order_test.dart` 4 / 0
  - `test/data/repositories/level_editor_test.dart` 2 / 0
  - `test/ui/units/cells_not_entered_test.dart` 4 / 0

**How I searched.** A script searched lib, test, integration_test, tools and docs/content for every quote that crosses a place where a sentence was inserted ("for its text. It is", "held is recorded. A timed", "pounds (lb). PO2") or that holds the replaced words of line 92. It joined comment lines and adjacent string literals before searching. It found only the places listed above. A quote that ends where a sentence is appended stays true, because the tests check "contains". Documents that record history (decisions, reviews, chat files, workflow scripts) were not touched.

## The new file `docs/step-7/reviews/answers-2026-12-25/proposed-sentences.md` (commit `9c05ab0`)

The file follows the form of the file of 2026-12-23. Each entry gives: the line concerned, quoted; where the sentence would go (always an existing line); the sentence between backticks; his words exactly, with the label of the question; "Yes, or your words?". A script checked his words against the "- Arnaud:" lines, and the quoted lines against REQUIREMENTS.md.

- **W39 (FU9, beside W27), line 78.** In a field that takes 2 decimals, the extra decimals are dropped (cut, not rounded) with no message. The example is the question's own: 10.2399 is kept as 10.23.
- **W40 (FU11), line 92.** The exception to "a timed test stopped before its duration is a warning": in the record of an aborted checklist, a timer that the abort stopped has its time held recorded, with no warning.
- **W41 (FU3, beside W33), line 137.** Two of three cells entered: the same notice, at the level warning (orange). "(orange)" comes from line 89, and the entry says so.
- **W42 (FU6 (a)), line 142.** The 75% is a level of each cell type, and the user can edit it. "Each cell type" comes from FU6 (a); "can edit" comes from F14 (a), which FU6 corrected only on "each cell".
- **W43 (FU4 (3), beside W31), line 142.** Two levels of one reading may not have the same number. For levels judged below a bound, a critical level must be below the warning level.
- **W44 (FU4 (1) and (2)), line 142.** A level set to 0 mV or 0 months is accepted with a warning, and there is no largest age.
- **W45 (FU6 (b)), line 151.** A solid state sensor has no warning from its manufacture date.
- **W46 (FU1), line 170.** The installation date of a cell created for a past checklist is one of the things the diver types.
- **W47 (FU2), line 170.** For a paper checklist typed by hand after the day it is dated, the age of a cell is judged on the date written on the checklist.
- **W48 (FU8), line 172.** A checklist is a past checklist typed by hand as soon as its date is changed to an earlier day. This is the term of line 172 only.
- **W49 (FU7, beside W36), line 173.** An abort after some readings also records the age warning of the cells that have no reading yet.
- **W50 (FU10), line 174.** The exception to "never blocks": a checklist that the application cannot judge or cannot read can only be aborted or cancelled.

Its list "Wait for a follow-up" (not proposed):

1. FU12: W30 and FU5.
2. FU13: the removal date (FU1).
3. FU14: other counts of cells (FU3).
4. FU15: equal levels refused or warned; 0 years and 0% (FU4).
5. FU16: Q4, the info of a missing manufacture date for a solid state sensor (FU6).
6. FU17: the missing-date infos in an aborted record (FU7).
7. FU18: a date changed back; the reminder lists (FU8).

**FU1.** D130 (f) says FU13 "holds FU1 and CHK-32" for the building. The check of the readings lists FU1 under "Also to propose". So I proposed only what his "yes" gives (the installation date is typed), and listed the removal date under FU13.

## The documents of (c)

- `aa3f053` `docs/step-7/requirements-findings.md`:
  - R2: "- Follow-up FU1 answered on 2026-12-25: see questions-for-arnaud.md. One part is asked again there: follow-up FU13."
  - R4: "- Follow-up FU2 answered on 2026-12-25: see questions-for-arnaud.md."
  - Gap G16, the last cell of its row: "follow-up FU2, answered on 2026-12-25: see questions-for-arnaud.md".
- `8b0d426` `docs/step-7/database.md`: "(an abort after a reading, follow-up FU7, not answered)" became "(…, follow-up FU7: answered on 2026-12-25, see questions-for-arnaud.md; not built yet)".
- `16b40ca` `docs/step-7/reviews/answers-2026-12-23/proposed-sentences.md`:
  - A note under the header comment: answered ("all yes"); W13 to W38 were written into REQUIREMENTS.md on 2026-12-25, except W30, held until FU12 (D130 (d)).
  - In "Wait for a follow-up", one note on each of the 9 items: "FUn answered on 2026-12-25: see questions-for-arnaud.md", with the label of its new proposal, or the follow-up it now waits for.

**Not written by me (outside my task), for the main session:**

- `docs/step-7/rules.md` line 353 (FU7, "not built").
- `docs/content/app-texts.md` line 545: the Shown line of the "none entered" text says "not on a unit with only some of its cells entered (follow-up FU3)".
- The deferrals "FU1" and "FU9" of TX466, TX502, TX567, TX195 and TX505 (check of the readings, FU1 and FU9).
- `docs/content/cell-types.md` Q1, Q2 and LV8 (FU6, round G).
- `docs/step-7/gates.md`: I did not check it.

## `git status --short` (after the last commit and the last check)

(empty)

## `GIT_OPTIONAL_LOCKS=0 git diff --stat 779d542 HEAD`

```
 REQUIREMENTS.md                                    |  42 ++--
 docs/content/app-texts.md                          |  29 +--
 docs/step-5/requirements-coverage.md               |  45 ++++-
 docs/step-7/database.md                            |   2 +-
 docs/step-7/requirements-findings.md               |   4 +-
 docs/step-7/requirements-reading.json              | 222 ++++++++++++++++++++-
 docs/step-7/requirements-reading.md                |  31 ++-
 .../answers-2026-12-23/proposed-sentences.md       |  20 +-
 .../answers-2026-12-25/proposed-sentences.md       | 131 ++++++++++++
 docs/step-7/views/app-texts.view.md                |  28 +--
 lib/data/settings/timer_end_choice.dart            |   5 +-
 lib/l10n/app_en.arb                                |  14 +-
 lib/startup/timer_alerts_wiring.dart               |   5 +-
 lib/ui/settings/settings_screen.dart               |   5 +-
 test/core/dates/clock_time_test.dart               |   7 +-
 test/data/repositories/level_editor_test.dart      |   2 +
 test/data/repositories/level_order_test.dart       |   4 +
 test/data/settings/phone_settings_test.dart        |  11 +-
 .../startup/timer_end_choice_failed_read_test.dart |  10 +-
 test/startup/timer_end_choice_first_read_test.dart |  10 +-
 .../startup/timer_end_choice_new_process_test.dart |  10 +-
 test/startup/timer_end_choice_wiring_test.dart     |  11 +-
 test/ui/disclaimer/disclaimer_test.dart            |  12 +-
 .../settings/phone_settings_view_model_test.dart   |  10 +-
 .../ui/settings/settings_android_changes_test.dart |  11 +-
 test/ui/settings/settings_phone_sections_test.dart |  11 +-
 test/ui/units/cells_not_entered_test.dart          |   4 +
 tools/step5-plan/generate.py                       |  11 +
 28 files changed, 576 insertions(+), 131 deletions(-)
```

## What I did not do

- I did not write W30.
- I did not write these:
  - any "Arnaud:" or "History:" line;
  - any text of an ARB file;
  - any row or text of a content sheet, beyond the quotes of the Origin lines and the cut of TX105 described above;
  - `docs/step-7/rules.md`, `gates.md`, `questions-for-arnaud.md`, `HANDOFF.md`, `decisions.md`, `docs/content/FORMAT.md`.
- No code of lib/ beyond quotes in comments. No assertion changed.
- I added no Apache header: no new file of a covered kind (`license_headers.py check` exit 0).
- No amend, merge or push.
- **Git and my persona.** The persona file of the documenter says "You have no worktree of your own: commit nothing … never run … checkout". This task gave me a worktree of my own, and CLAUDE.md allows "A sub-agent may commit only on the branch of its own git worktree". So I created the branch with `git checkout -b` and committed on it only.
- I stopped my own first check once, after a load timeout, and ran it again (see above). I never ran two checks at once in this worktree: I looked at `ps` and `/proc/<pid>/cwd` first. The other two checks I saw belonged to `wf_17a48362-505-2` and `-505-3`.
- I did not call the advisor tool.
- My scratch folder `/home/arnaud/.claude/jobs/1e84495a/tmp/r25-a` is deleted at the end, including its one partial copy of the project. This report stays.

## Questions for Arnaud

None.
