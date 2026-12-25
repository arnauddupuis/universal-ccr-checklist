# Round A of his answers of 2026-12-25: domain check of 779d542..16b40ca (branch answers25-a-requirements)

## Verdict: merge

Nothing in the list of blocking causes was found. Findings for the main session are under "Should be corrected (later)", points L1 and L2 first.

## How I read the commit

- My worktree is /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_17a48362-505-5, HEAD 8420146. I did NOT detach-check-out 16b40ca: my persona forbids any command that writes the checkout.
- Instead I extracted both trees with "git archive <commit> | tar -x" into the scratch folder (/home/arnaud/.claude/jobs/1e84495a/tmp/r25-a-check-1/new and /old). I read both trees there and ran the scripts with "env -C <tree>". The scratch folder is deleted at the end.
- sheet.py reads REQUIREMENTS.md from the working directory (REQ_FILE = 'REQUIREMENTS.md', sheet.py line 49). My first run had the wrong working directory and read the REQUIREMENTS.md of 8420146: app-texts gave 13 false "17.req" failures and exit 1. I ran it again inside the 16b40ca tree; the results below come from that second run.
- I ran no tools/check.sh and no flutter command. For the whole check I rely on the documenter's report (check.sh exit 0 on f413181 and on 16b40ca, clean tree). I did not verify that claim.
- I did not call the advisor tool.

## Must be corrected before the merge

None.

## Should be corrected (later)

- L1. TX105 of docs/content/app-texts.md (lines 846 to 848) now has one more Origin line, and the block keeps "Arnaud: ok (chat, 2026-12-25)".
  - Before: one line, Origin: REQ "In the first version ... pounds (lb). PO2 is always in bar, even for people using imperial units."
  - After: two Origin REQ lines, cut at the place of W17. The quoted words are unchanged, and so are the Text and the Shown line.
  - Decision D130 (b) lets an ok stay when ONLY the quoted sentence of an Origin REQ line follows REQUIREMENTS.md. Here a line is added to the block, not only a quote changed.
  - The main session should say whether D130 (b) covers this, or record it. The documenter flagged it itself.
- L2. test/data/format/format_decoder_test.dart, lines 196 to 199.
  - The test name of FIELD-01 says "REQUIREMENTS.md, "Fields", lines 74 to 78, joined". It quotes "Every field has: a **label** to identify it, a **question / checklist item** displayed to the user, an **answer**, which has a type."
  - W19 (line 76) and W27 (line 78) now stand inside that span, so the join is no longer contiguous.
  - Each piece is still word for word on its line, and no replaced sentence is involved, so I do not count it as an old quote left behind.
  - Possible correction: add "[...]" at the two places, or write "lines 74 to 78, the beginnings joined".
- L3. REQUIREMENTS.md line 76 now reads "- a **label** to identify it, The label is internal, ...": a capital letter after a comma. This is the brief's rule (end of the line), and the meaning is unchanged. Presentation only.
- L4. REQUIREMENTS.md line 142: W31 and W32 now end the sub-item "  - **linearity health** (optional).".
  - The entry said "after the list of lines 139 to 142", and no line may be added.
  - In this place they read as part of the linearity item, though W31's example is in mV and W32 is about ages. The words are self-explanatory, so the meaning is unchanged.
  - When a line can be added one day, they belong after the list. The same holds for W28 at the end of step 4 (line 116).
- L5. W44 in proposed-sentences.md of 2026-12-25: "is accepted with a warning".
  - In REQUIREMENTS.md "a warning" is the orange level (line 89). The check of the readings (FU4, 4 (a)) says the level of that warning is not settled, and D130 (f) makes it "a notice in the editor".
  - The sentence uses his own words, so it is not wider.
  - But the entry does not say that the level is not in the sentence, as the W43 entry does for its own open points. Suggested addition to the entry: "Which level the warning has is not in this sentence."
- L6. W43 in proposed-sentences.md of 2026-12-25: "Two levels of one reading may not have the same number".
  - These are the words of the question ("May two levels ... have the same number") with his "No", so the sentence is not wider.
  - Next to W31 ("may not set ... out of order", which is refused), a reader may still take it as a refusal. The entry rightly says that "refused or warned" waits for FU15 (a).
  - No change needed if the main session accepts this.
- L7. Some test names still say a follow-up is open.
  - test/ui/units/cells_not_entered_test.dart line 199 ("FU3 is open"), test/ui/units/unit_screen_test.dart line 213, test/data/repositories/level_order_test.dart line 245 ("FU4 (3) is open").
  - They are true of the code today, which is not built yet (round C and later). They should follow when FU3 and FU4 are built.
  - The same goes for docs/step-7/rules.md line 353 (FU7) and app-texts.md line 545 (FU3). The documenter listed both as outside its task.
- L8. INT-16 (M0) is named in test/ui/disclaimer/disclaimer_test.dart (the comment above "\"Accept\" with the box unticked ...").
  - The test proves the part done by the application: a new start with the box unticked shows the disclaimer.
  - That Android restarts from the first screen in both cases is not proven by a test. It is the device record docs/step-7/m0-device-run.md, "Second run", steps 7 and 9, and the comment says so.
  - gate.py counts INT-16 as proven, so that "proven" rests partly on a device run.

## What I checked, with status and source

### (1) The 25 sentences in REQUIREMENTS.md

Method (cmp.py, in scratch):
- Each sentence was taken from between the backticks of its entry in docs/step-7/reviews/answers-2026-12-23/proposed-sentences.md (16b40ca) and searched in the new REQUIREMENTS.md.
- Then each changed line, with the inserted sentences removed, was compared with the old line.

Results:
- wc -l REQUIREMENTS.md: 257 before (779d542), 257 after (16b40ca). Equal.
- 21 lines changed: 11, 34, 37, 39, 76, 78, 84, 90, 92, 96, 98, 101, 105, 116, 121, 137, 142, 169, 172, 173, 223.
- On 20 of them, the new line minus the inserted sentences equals the old line exactly.
- On line 92, the only other difference is the W22 replacement: "the application shows it, vibrates and plays a sound; this behaviour can be modified in the settings." was replaced by the W22 sentence. The title "**End of a timer:**" stays once.
- Nothing else in REQUIREMENTS.md changed.
- W30: count 0 in the new REQUIREMENTS.md. Not written. Status: matches (D130 (d)).
- Each of the 25 sentences is found exactly once, character for character, on the line in the table below. Status: matches (requirement: his "all yes", docs/step-7/questions-for-arnaud.md line 137).

| W | Line | Place | Against the entry and the brief |
|---|---|---|---|
| W13 | 11 | after "I validate a proposal for its text." | as the entry says |
| W14 | 11 | end of line | as the entry says |
| W15 | 11 | end of line, after W14 | as the entry says |
| W16 | 34 | end of line | as the entry says |
| W17 | 37 | after "...pounds (lb)." | as the entry says |
| W18 | 39 | end of line | as the entry says |
| W19 | 76 | end of line | the entry gives no place, so the brief's rule applies (see L3) |
| W20 | 84 | end of line | as the entry says |
| W21 | 90 | end of line | the entry gives no place; the line it names |
| W22 | 92 | in place of the words after the title | as the entry says |
| W23 | 92 | after "The time a test was really held is recorded." | as the entry says |
| W24 | 96 | after "They are shown under their step." (end of line) | as the entry says |
| W25 | 101 | end of line | as the entry says |
| W26 | 98 | end of line | the entry gives no line; "Every step is a tick" is the line it completes; reasonable |
| W27 | 78 | end of line | the entry gives no line; the line of the typed answer; reasonable |
| W28 | 116 | end of line | the entry names lines 114 and 116; the later one (see L4) |
| W29 | 121 | end of line | as the entry says |
| W31 | 142 | end of line | "after the list of lines 139 to 142" (see L4) |
| W32 | 142 | after W31 | as the entry says |
| W33 | 137 | end of line | the entry gives no line; the line of the cells of a unit; reasonable |
| W34 | 169 | end of line | as the entry says |
| W35 | 172 | after "...same day as the scan." (end of line) | as the entry says |
| W36 | 173 | end of line | as the entry says |
| W37 | 223 | end of line | as the entry says |
| W38 | 105 | end of line | the entry gives no line; "Wording", about what happens to the words of the forms; reasonable |

Meaning of the lines they join: I found no place that changes the meaning of a line, or of a sentence that a test quotes. On line 11, "It is shown when the application starts" now follows W13. "It" still refers to the disclaimer, since W13's subject is a disclaimer text, and that order is the one the entry gives. Presentation remarks are in L3 and L4.

### (2) Each sentence against his words

His words for all 25: "all yes" (docs/step-7/questions-for-arnaud.md line 137), said to the 26 sentences as worded in the 2026-12-23 file. Each sentence in REQUIREMENTS.md is word for word that wording, so none is wider than what he said yes to.

The check of the readings (its section "W13 to W38") says that W27, W31, W33 and W36 stay right for their case after the FU answers, and that only W30 is held.

I compared each sentence with its list "Readings that would be wider than his words". None of the 25 states:
- partial counts of cells,
- equal levels,
- 0 as a level,
- info levels,
- extra decimals,
- a timer stopped by an abort,
- an abort after readings.

Status: matches (requirement), for each of the 25.

### (3) What quoted a replaced sentence

Only W22 replaces words. Two searches:
- grep -rn "behaviour can be modified" over the whole 16b40ca tree.
- A joined search (join.py) over lib, test, integration_test, tools (workflows left out) and docs/content. It strips comment markers, joins adjacent string literals and collapses spaces. It looked for the old W22 words and for every phrase that crosses a place where a sentence was inserted mid-line: "for its text. It is", "pounds (lb). PO2", "held is recorded. A timed", "plays a sound; this".

Results:
- lib/, test/, docs/content/ and the five ARB files: no old W22 quote is left.
- Left, and right to leave (each is a history or a question already answered):
  - questions-for-arnaud.md line 35: R17, the question as it was asked.
  - The 2026-12-23 proposed-sentences.md line 88: the entry's quote of the old line.
  - The FIELD-43 note in requirements-reading.json and in requirements-reading.md: it records the change.
  - decisions.md, D41 and D86.
  - The review files: the app-texts-1 fragments and drafter report, m4, m5, and the answers-2026-12-23 map.
  - tools/workflows/*.js.
- "pounds (lb). PO2" is found in app_en.arb line 877 and app-texts.md line 845. Both are a TEXT (settingsMeasurementNote and TX105), not a quote, so they are right to leave. Their description and their Origin line were cut in two at W17.
- The 13 Origin REQ lines of app-texts.md now quote the new line 92: TX123 to TX127, TX532, TX663 to TX669. The checker passes check 17.req on them.
- These follow too, with only the quote changed (I read the diff):
  - the comments in lib: timer_end_choice.dart, timer_alerts_wiring.dart (around line 118) and settings_screen.dart;
  - the 8 test files with FIELD-43 constants.
- The FIELD-01 joined quote: see L2.

### (4) Arnaud and History lines, the ARB texts, the sheets, the views

- Arnaud and History lines: I filtered the +/- lines of the diff 779d542..16b40ca for "Arnaud:" or "History:". No output: no such line changed. Status: matches.
- ARB files, by script (arb.py: the json of all 5 files before and after, 1369 keys each):
  - No text value changed in any of the five files.
  - The metadata changed only in app_en, on 7 entries: settingsMeasurementNote, settingsTimerEndHeader, Text, Both, and timerAlertChannelDescription, SoundOnlyDescription, VibrationOnlyDescription.
  - In each, only "description" changed; the other fields are equal. Each description keeps its beginning: the common part runs 189 to 333 characters.
  - No metadata changed in the four translations.
  - Status: matches.
- Blocks with an ok: since the ok commit c515d18, app-texts.md was changed only by f413181. That covers the 13 W22 Origin quotes (within D130 (b)) and TX105 (see L1).
- sheet.py check, run in the 16b40ca tree:
  - app-texts.md: exit 0. Output: 6 info lines, check 17 on Q2, Q3, Q4, Q11, Q14 and Q24 ("the quote is kept as the record of what he was asked").
  - cell-types.md: exit 0. Output: 1 info line, check 36 on Q2.
  - sidewinder.md: exit 0. Output: 10 info lines of check 12 (M1 to M10) and 1 info line, check 17 on Q9.
  - The same checks on the 779d542 tree give the same info lines and exit 0, so nothing is new.
- Reading copies: I ran "sheet.py view <sheet> <scratch>/views/<sheet>.view.md" for the three sheets (exit 0 each). cmp with docs/step-7/views/*.view.md of 16b40ca: identical for all three. Status: matches.

### (5) The rows of requirements-reading.json

By script (rows.py):
- Rows: 370 before, 393 after, none removed. "withdrawn" and "not_requirements" are unchanged.
- 23 new rows: INT-14, INT-15, INT-16, PLAT-37, PLAT-38, FIELD-60 to FIELD-68, LIN-23, LIN-24, CELL-35, CELL-36, CELL-37, CHK-50, CHK-51, CHK-52, PRE-47.
- 2 changed rows: PLAT-29 (W16 added to its text and its quotes) and FIELD-43 (W22).
- Each quote of a new or changed row is found on the line of its sentence. Each new row quotes its whole W sentence. Status: matches.
- All quotes of all 393 rows are found within one line of the new REQUIREMENTS.md: 0 not found.
- The row texts paraphrase their sentence and add context (for example CHK-50: "The delay of the offer to redo the positive check ..."). I found none that adds a number, a level or a case.

The milestones come from tools/step5-plan/generate.py, the block after new('MC', 'PRE', 46). The rows under a done gate (tools/gates-done.txt: M0, M2, M3, M4) are INT-15, INT-16, PLAT-38 and the changed PLAT-29 (M0), and CELL-35, CELL-36, CELL-37 (M4). I opened each test:
- INT-15: disclaimer_test.dart, "a choice kept for another text shows the disclaimer (U9)". A kept version other than the current one shows the disclaimer, and test/l10n/localization_test.dart lines 216 to 222 make a text change raise disclaimerTextVersion. Proves it.
- INT-16: disclaimer_test.dart, "Accept with the box unticked ... shown again at the next start". It proves the part done by the application only (see L8).
- PLAT-38: test/core/dates/clock_time_test.dart. Parse takes HH:MM on 24 hours, format writes two digits, a colon and two digits, and fromDateTime drops the seconds. Proves the format. "In every language" is not shown by this file, and I did not look for a widget test in the other languages: not checked.
- CELL-35: test/data/repositories/level_order_test.dart, the group at line 183 ("strictly out of order is refused, nothing written"). Proves it.
- CELL-36: test/data/repositories/level_editor_test.dart line 741 ("a number of months or years that is not whole is refused"). Proves it.
- CELL-37: test/ui/units/cells_not_entered_test.dart lines 130 to 178 (one critical warning, red, for a unit with none entered). Proves it.
- PLAT-29 (W16): test/ui/about/application_about_screen_test.dart lines 43 to 134 ("Copyright 2026 Arnaud Dupuis" on About and in NOTICE), and tools/check.sh lines 62, 67 and 92 to 97 (the license headers). Proves it.

The generated files requirements-reading.md and requirements-coverage.md contain the new IDs: grep finds 3 each for INT-16, CELL-37 and PRE-47. I did not regenerate them, because the generator writes. That they match the generator rests on the documenter's check.sh claim.

### (6) The new docs/step-7/reviews/answers-2026-12-25/proposed-sentences.md

By script (ps.py):
- Each entry's quoted line is found on its REQUIREMENTS.md line (W43 and W44 give "as W42").
- No proposed sentence is already in REQUIREMENTS.md.
- Each quote under "Your words" is found word for word in questions-for-arnaud.md.

Then each entry against the check of the readings, by reading:

| W | Answer | The sentence's case | Status |
|---|---|---|---|
| W39 | FU9 | a field that takes 2 decimals; cut, no message; the question's example | narrow; matches the check FU9 and its wider-list |
| W40 | FU11 | the record of an aborted checklist; a timer that the abort stopped | narrow; the entry leaves out the big button and a timer the diver stopped; matches |
| W41 | FU3 | two of three cells: warning (orange) | narrow; "(orange)" flagged with line 89; other counts wait for FU14; matches |
| W42 | FU6 (a) and F14 (a) | each cell type; editable | matches the check FU6 3 (a); F14 cited for "can edit" only, not for "each cell" |
| W43 | FU4 (3) | the same number not allowed; for levels judged below a bound, critical below warning | narrow, as the brief asks; the entry leaves out info levels, the above side, refused or warned, and 8.9; see L6 |
| W44 | FU4 (1) and (2) | 0 mV or 0 months accepted with a warning; no largest age | narrow; 0 years and 0 % wait for FU15 (b); see L5 |
| W45 | FU6 (b) | a solid state sensor: no warning from the manufacture date | narrow; Q4 waits for FU16; matches |
| W46 | FU1 | the installation date of a cell created on demand is typed | narrow; the removal date waits for FU13; matches |
| W47 | FU2 | a paper checklist typed by hand: the age judged on its written date | narrow; scanned checklists left out; matches |
| W48 | FU8 | the term of line 172: the date changed to an earlier day | narrow; placed on line 172; the change back and the reminder lists wait for FU18; matches |
| W49 | FU7 | an abort after some readings: the age warning of the cells with no reading | narrow; the missing-date infos wait for FU17; matches |
| W50 | FU10 | the exception to "never blocks", line 174 | matches |

- Every place is an existing line, and no line is added.
- The labels follow the order of the lines: 78, 92, 137, 142, 142, 142, 151, 170, 170, 172, 173, 174.
- "Wait for a follow-up" lists FU12 (with W30 and FU5) and FU13 to FU18. Nothing that waits for FU12 to FU18 is proposed. Status: matches.
- The check's list "Also to propose" is covered: FU1, FU2, FU3, FU4 (2) and (3), FU6, FU7, FU8, FU9, FU10, FU11. FU5 rightly waits under FU12.

### (7) The gates

Command: env -C <16b40ca tree> python3 -I tools/gate.py <milestone>. I piped the output through tail -3, so the exit codes I printed were those of tail, not of gate.py. The output lines:
- "M0: 22 requirements, 0 not proven"
- "M2: 16 requirements, 0 not proven"
- "M3: 49 requirements, 0 not proven"
- "M4: 35 requirements, 0 not proven"

### (c) The commits of notes

- aa3f053, requirements-findings.md: R2 gets "Follow-up FU1 answered on 2026-12-25: see questions-for-arnaud.md. One part is asked again there: follow-up FU13.". R4 and G16 get the matching notes for FU2.
- 8b0d426, database.md: FU7 is now "answered on 2026-12-25, see questions-for-arnaud.md; not built yet".
- 16b40ca: the proposed-sentences.md of 2026-12-23 gets a header note and one note per item of "Wait for a follow-up".
- None of these notes rewords his words. Status: matches.

## Scripts

All in the scratch folder, all read-only; their outputs are quoted above. Each was compared with a script, not by eye, except where the text says "by reading".
- cmp.py: the sentences against their entries, and the rebuilt lines.
- join.py: the joined search for quotes.
- arb.py: the ARB values and descriptions.
- rows.py: the rows of requirements-reading.json.
- ps.py: the proposed entries against REQUIREMENTS.md and the questions file.
- sheet.py check (the 3 sheets, both trees), sheet.py view (the 3 sheets, written to scratch), gate.py (4 milestones).

## Not checked

- tools/check.sh and the flutter tests: not run, as the task asks.
- Whether the two generated documents equal what their generator writes.
- PLAT-38 "in every language" in a widget test.
- docs/step-7/gates.md.

## Questions for Arnaud

None new. FU12 to FU18 are already asked. L5 and L6 are about wording, which the main session can settle in the entries; they are not new diving questions.
