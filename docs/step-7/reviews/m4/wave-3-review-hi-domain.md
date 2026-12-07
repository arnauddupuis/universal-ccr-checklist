## Domain check of tasks H (a1a6dab) and I (47e4ac9): what the new screens tell a diver

I changed no file of the repository. Checkouts: `/home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/review-h-domain` (HEAD a1a6dab…) and `/home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/review-i-domain` (HEAD 47e4ac9…). Both are clean before and after (`git status --short` printed nothing each time). I did not call the advisor. The scratch copy is deleted. Logs, probes and scripts are in `/tmp/claude-1000/s/825097398976/scratchpad/rv-hi-domain/`.

### tools/check.sh
- **H:** exit 0. Coverage `9978 of 10231 lines = 97.53%`. It ends `00:53 +4: All tests passed! / PASS / EXIT 0`.
- **I:** exit 0. Coverage `11034 of 11300 lines = 97.65%`. It ends `01:02 +4: All tests passed! / PASS / EXIT 0`.
- `python3 -I -B tools/gate.py M4` prints `M4: 32 requirements, 6 not proven` on each branch:
  - H's six include CHK-17 and CHK-18 (task I's).
  - I's six are H's requirements plus PLAT-30 and PLAT-31.
- `python3 -I -B tools/content/sheet.py check` exits 0 on both sheets:
  - `docs/content/cell-types.md`: no output.
  - `docs/content/app-texts.md`: 5 info lines (check 17).
- Neither branch changes `docs/content` or `assets`. The sheet `cell-types.md` has no `Arnaud:` entry and there is no `VALIDATIONS.md`, so the sheet is a draft. Each level below is therefore compared with REQUIREMENTS.md itself.

### 1. The new English texts
New keys:
- H: 77 keys.
- I: 120 keys in total. The two reports say 53 and 68, which makes 121; the count is off by one key, with no domain effect.

Every other key is a label or engineering text and makes no statement about cells. A script finds no new text with good, safe, fit, fine, OK, valid or "no warning" in it.

Every placeholder is filled from data at that moment:
- {value}, {distance}, {centre} and {question} come from the levels and parts of the editor.
- {date} and {count} come from the repository.
- {name} comes from the unit.
- The one exception is `levelsNumberTooManyDecimals(2)`, the constant of D21. That is engineering, not a domain value.

Statements, one by one:

| Key | Status | Source |
|---|---|---|
| settingsMeasurementNote | confirmed | L37. The only cuts: "this" for "the first" version, and "even for people using imperial units" dropped. Nothing says that a pressure changes. |
| settingsRemindersText "The application sends a notification when a cell nears one of its age limits…" | says more than its source does today | L179: "We need to display a warning when the galvanic cells are nearing their end of life… The warning is shown on the home screen, during the checklist and as a notification." No file of `lib/` outside `lib/reminders` builds the scheduler (grep). Nothing is sent on these branches; the H report admits it. |
| settingsDefaultOnly | confirmed | L165: "(if only one unit is owned it is the default one)" |
| settingsDefaultNoneChosen | confirmed by a decision | D40 (c) |
| levelsIntro "…A change applies from the next checklist; a checklist in progress keeps the levels it started with." | says less than its source, and misleads | D40 (h): "The home screen judges with the levels as they are now". In H's own CELL-11c test, `limitDate` moves to installation + 10 months right after the edit, with no checklist. |
| levelsNotDecided | confirmed by a decision | D40 (i) and D44 (l). On the shipped files it is LV8, sheet `? (Q2)`. |
| levelsPartNotEditable "Set by the linearity worksheet: it cannot be changed for now." | confirmed by a decision | D40 (i): "not editable while question F14 (a) is open". The sheet gives LV9 the limit WP4. "For now" does not present it as decided. |
| levelsSetAside | confirmed by a decision | D41 (d) |
| levelsAtOrAbove / Above / AtOrBelow / Below and the quantity names | confirmed | Templates only. The number, side and level word come from the file (point 3). |
| cellKindGalvanic / cellKindSolidState | confirmed | L138 |
| cellDatesFromInstallation / FromManufacture, cellDatesFrom | confirmed | L179: "It applies to the three age limits"; "an info (blue) during that month, then a warning (orange) at the limit." |
| cellDatesNoManufacture | confirmed | L135: "the warning from the manufacture date cannot be shown" |
| cellDatesNoInstallation | confirmed | L135 (GR12) |
| cellDatesAtLeastFrom, DayNotDecided, LevelNotDecided | confirmed by a decision | D37 (c), D40 (k) |
| cellManufactureHint, cellManufactureErrorShape | confirmed | L135 (`2026-08`), L39 |
| cellManufactureLabel / cellInstallationLabel ("optional") | confirmed | L135: a missing date is an info |
| unitInProgressNotice, unitDeleteNotOffered, unitArchivedNotice, cellArchivedUnitNotice, cellChangeExplanation, cellRemoveExplanation, cellDeleteOnlyMistake, cellRecordedBefore, cellManufactureAfterInstallation, cellDateErrorAfterToday | confirmed by decisions | D40 (d)(e)(f)(g), D41 (a), D42 (a), D43 (s), D44 (w)(y)(aa)(ac). None states a diving fact. |

### 2. The four translations
Command: `python3 -I trcheck.py`, run key by key over the 197 new keys.

Placeholders, numbers and units:
- No placeholder differs and no key is missing.
- No mV, % or bar differs, and no number differs.
- The only flags are of two kinds:
  - `=1` against `one` in plural selectors (same meaning).
  - The date shapes written with local letters: AAAA-MM-JJ, JJJJ-MM-TT, RRRR-MM-DD. They are the same format.
- Plural forms:
  - Polish uses `=1`, `few`, `many` and `other` for `unitCellCount` and `cellRecordedBefore`.
  - French `one` also covers 0, which is harmless: the count is shown only when it is above 0 (D44 (y)).

Negations, read by me (sure):
- Every "not", "only" and "no longer" of the statement keys is kept in fr, es, de and pl, in particular levelsNotDecided, levelsPartNotEditable, settingsMeasurementNote ("ne change que", "solo cambia", "ändert nur", "zmienia tylko"), unitDeleteNotOffered and cellArchivedUnitNotice.

On the shipped files (probe, below):
- fr shows "Avertissement : en dessous de 9,5 mV" and "Avertissement critique : en dessous de 75 %".
- de, pl and es keep the same numbers, units and level words.

### 3. On the real shipped files
**Probe 1, the editor of the levels.** A probe test in the scratch copy of H opens the editor through `startOnData` on `assets/checklists`. It records every row in en, fr, de, pl and es (output in `probe-levels*.txt`).

| Level | REQUIREMENTS.md | File (`cell-types.json`) | Screen (en) | Change button |
|---|---|---|---|---|
| LV1 CT1, age from installation | L146: 12 months, a warning | warning, high, raises, 12 months | "Warning: at or above 12 months" | yes |
| LV2 CT1, age from manufacture | L147: 18 months, a warning | warning, high, raises, 18 months | "Warning: at or above 18 months" | yes |
| LV3 CT1, mV in air | L148: below 10 mV, info | info, low, not raises, 10 mV | "Info: below 10 mV" | yes |
| LV4 CT1, mV in air | L148: below 9.5 mV, warning | warning, low, 9.5 mV | "Warning: below 9.5 mV" | yes |
| LV5 CT1, mV in air | L148: below 9 mV, critical | critical, low, 9 mV | "Critical warning: below 9 mV" | yes |
| LV6 CT1, mV in O2 | L149: below 35 mV, critical | critical, low, 35 mV | "Critical warning: below 35 mV" | yes |
| LV7 CT2, age from installation | L151: 5 years, a warning | warning, high, raises, 5 years | "Warning: at or above 5 years" | yes |
| LV8 CT2, age from manufacture | open (sheet `? (Q2)`) | UndecidedLevel | "Not decided yet: this level cannot be changed." | no |
| LV9 all cell types, linearity | L150 / L124: below 75%, critical | PartLevel; WP4: critical, low, 75 % | "Critical warning: below 75%" + "Set by the linearity worksheet: it cannot be changed for now." | no |

Every row equals REQUIREMENTS.md: the number, the unit, the side and the level word.

**Probe 2, the screen of a cell.** A probe test in the scratch copy of I uses the clock 2026-12-07 and one fresh database per case (`probe-cell-dates.txt`). In all 13 cases, the "Age limits" lines show exactly the days of `ageLimitDates`, which the repository gives.

| Case | What the screen shows |
|---|---|
| Galvanic, installed 2026-01-08 | Info from 2026-12-08, Warning from 2027-01-08; nothing nearing today |
| Galvanic, installed 2026-01-07 | The info shows today |
| Galvanic, installed 2025-12-08 | Info today; Warning from 2026-12-08 |
| Galvanic, installed 2025-12-07 | "Warning: Age limit reached: 12 months" |
| Galvanic, installed 2025-12-31 | Info from 2026-11-30, Warning from 2026-12-31 (D35) |
| Made 2025-06 (month only) | Counts from 2025-06-28: Info from 2026-11-28, Warning from 2026-12-28 |
| Made 2025-05 (month only) | Warning since 2026-11-28 |
| Made 2025-06-27 (with a day) | Counts from the 27th |
| Made 2024-08 (month only) | Warning from 2026-02-28 |
| No dates | Both infos, and "nothing to count from" twice |
| Solid state, installed 2021-12-07 | Warning today at 5 years; LV8 "Not decided yet (question cell-types.Q2)." |
| Solid state, installed 2024-02-29 | Warning from 2029-02-28 |

The month without a day counts from the 28th (L135, GR6).

### 4. Requirements named by the tests
Command: `quotes.py`, which joins the string literals of the tests and checks each quote against its line of REQUIREMENTS.md. Every quote is word for word:
- PLAT-11 at L37; CELL-07b at L139; CELL-11c at L146; the linearity quote at L150.
- I's quotes at L32, L131, L132, L133, L135, L137, L138 and L179.
- The L165 constants of the settings tests and the new-unit test, read by eye: they match.

Where a sentence has several parts, the test says which one:
- CELL-05b: "first clause only".
- CELL-06: "first sentence only".
- CELL-20: "does not move to another unit".
- CHK-01b: "its owned CCR units".
- CHK-01c: "settings part".

Each named requirement fails when its behaviour is broken. My faults: FH2 fails CELL-11c; FH3 fails CHK-01e/PLAT-11. The authors report 26, 19 and 25 faults; I trusted none of those reports and reran only my own faults.

PLAT-30 and PLAT-31 are named by no test (grep of the added test lines), as D44 (ae) asks. The source test `measurement_setting_readers_test.dart` names none.

### 5. What rests on open questions
- R9 and R10 have a test named "present behaviour, not decided" (I).
- R11 has two such tests, and "Q2, F14 (a)" has one, on the shipped files (H).
- The texts present nothing as decided:
  - LV8 says "not decided yet";
  - LV9 says "for now";
  - the cell screen says "Not decided yet (question cell-types.Q2)";
  - R8 shows only as the "dated before {date}" of the count, which comes from the repository.
- I found no test of I named for Q2 or Q4, although the cell screen shows both (see S3).
- The Metric or Imperial note says "only changes depths" while W9 (the weight in Imperial, D46 (h)) waits for his yes.

### Faults (each in the scratch copy, then restored and deleted)
| Fault | What was changed | Result |
|---|---|---|
| FH1 | "below" drawn as "at or below" | levels tests: 3 fail, among them the shipped Q2/F14 test |
| FH2 | months drawn as years | 3 fail, among them CELL-11c |
| FH3 | the measurement note replaced | 2 fail, among them CHK-01e/PLAT-11 on data |
| FH4 | warning drawn as info | 3 fail, among them CELL-11c |
| FI1 | the nearing line given the reached level | 1 fails: cell_screen_test "the days of the age limits" |
| FI2 | installation and manufacture headings swapped | 1 fails: the same test |
| FI3 | the nearing line dropped | 1 fails: the same test |
| FI5 | "(edited)" never shown | 1 fails: the same test |
| FI7 | "or higher" never shown | 1 fails: the same test |

Every fault failed at least one test. The five I faults are caught only by that one test on fakes; no test covers the dates of a cell on the shipped files.

### Must be corrected before the merge
None.

### Should be corrected, can come later
- **S1 (wave 3 correction round or the content-drafter, before the gate).** `levelsIntro` says a change "applies from the next checklist". It also applies at once to the age warnings on the home screen and on the screen of a cell (D40 (h); H's CELL-11c test). Recommended wording: "A change applies at once to the warnings of the cells and to the next checklist; a checklist in progress keeps the levels it started with." The four translations follow.
- **S2 (wave 4; check at the gate).** `settingsRemindersText` says that the application sends a notification. Nothing does until wave 4 wires the scheduler. Wave 4 makes it true, or the text changes before any build.
- **S3 (gate).** Add a test of the screen of a cell on the shipped files, with its sentence named:
  - the days of LV1 and LV2 for a month-only manufacture date, counted from the 28th (my probe 2 is ready to adapt);
  - a test "present behaviour, not decided (Q2, Q4)" for a solid state sensor with and without a manufacture date.
  Today the dates are proven only on fakes, and D40 (p) asks for the Q2/Q4 name.

### Remarks
- **R1.** "Not decided yet (question cell-types.Q2)" shows the internal key of the question. This is G's shared text, reused by I; "Q2" alone would read better.
- **R2.** Grammar of "at or above {n months}": de "bei 12 Monate oder mehr" should be "Monaten", pl "przy 12 miesięcy / przy 5 lat" is wrong, es "en 12 meses o más" is awkward. I am fairly sure of these. The numbers are right.
- **R3.** The fixed suffixes `levelsSuffixMonths`/`Years` have no plural form, for example pl "miesięcy" after 2 to 4. `levelsNumberTooManyDecimals` has no plural form either, which is harmless while the count is 2.
- **R4.** "its side" (levelsIntro) is jargon to a diver.
- **R5.** pl "Czujnik półprzewodnikowy" for "solid state sensor": low confidence, for the independent reviewer of the translations (REQUIREMENTS.md L38).
- **R6.** The date shapes are written with local letters (AAAA-MM-JJ); REQUIREMENTS.md L39 writes YYYY-MM-DD. The format is the same.
- **R7.** `settingsMeasurementNote` must change if Arnaud says yes to W9 (a).
- **R8.** `unitInProgressNotice` "its cells … cannot be changed" is right in the application's sense of "change a cell"; the dates can still be corrected (D40 (f)).

### Questions for Arnaud
None: R11, Q2, Q4, F14 and W9 are already filed.

### Verdict
merge (both branches).
