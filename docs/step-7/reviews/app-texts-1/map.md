<!-- Saved by the main session on 2026-12-23 from the final message of the read-only planning agent, whole. One correction of the main session: section 6 says that R14 to R18 and the question after Q15 carry his answers "commit a4520cf"; they do: Arnaud wrote them in the file at 10:25 while the session worked, and the commit a4520cf of the main session took them in with its own files. -->

# Map of the wave "the application's texts on the content sheet" (D110 (e))

Read-only map, 2026-12-23, on `main` at `a4520cf`. Every path is relative to `/home/arnaud/Code/universal-ccr-checklist/`. Nothing was changed and the advisor tool was not called.

How the numbers were obtained:
- Counts come from `lib/l10n/app_en.arb` (653 keys, each with its `@key` description).
- "Where a key is shown" is a scan of `lib/**/*.dart` (outside `lib/l10n`) for `.<key>` as a whole word.
- The kinds "(a)" and "(b)" are the marks written in the `@key` descriptions. Their only definition is `docs/step-7/reviews/m4/wave-3-map-g-frame-and-home.md:423`: "Kind (a) is a label that states no diving fact ... Kind (b) states something about cells, limits or warnings, and carries its source."
- I did not read the 653 texts one by one against their sources; that is the drafters' and the domain-checkers' work.

## 1. The rules of the sheet

**What the sheet is for**
- `docs/content/FORMAT.md:32`: `app-texts.md` holds the five texts of gate 1 "and every other text of the interface that Arnaud asks to validate line by line".
- He asked for all of them: "Answer a, give them to me and I'll validate them." (`docs/content/app-texts.md:201`, Q5; `docs/step-7/questions-for-arnaud.md:308`, F7; `docs/step-5/plan.md:478`).

**A Text block** (`FORMAT.md:827-844`, key table `FORMAT.md:1246-1253`)
- Heading `### Text TX<n>` under `## Texts`.
- `Text`: a quoted text or `? (Qn)`, with `Origin` sub-lines when quoted.
- `Shown`: required, free text. Decision D19 (`docs/step-7/decisions.md:27`) wants it as short plain statements with references by name and no quotations.
- `Placeholder {name}`: one line per placeholder of the text.
- Then `Questions`, `History`, `Arnaud`.

**Origins** (`FORMAT.md:114-131`, check 16 at `FORMAT.md:935`)
- `REQ "<text>"` must be found character for character in one line of REQUIREMENTS.md and be 15 characters or more.
- A text with no `PROPOSED` origin must be found inside the quote of one of its `REQ` origins.
- `ANSWER Q<n>`, `ANSWER GENERAL F<n>`, `ANSWER A<n>`/`P<n>` and `ANSWER TX<n> <date>` (a History line) are the forms for his words.
- There is no origin form for a decision of the main session. A text decided under D20 is `PROPOSED`, with the `REQ` or `ANSWER` that asks for it when one exists.
- The script cannot check that a short label found inside a long `REQ` quote is really given by that sentence; the domain-checker does (`FORMAT.md:984-988`).

**The `Arnaud:` line** (`FORMAT.md:189-210`)
- A block is accepted only with `ok (<date>)` or `ok (chat, <date>)`. Silence accepts nothing.
- Only the main session copies a chat answer, and moves his words to `History:` before an answered block changes.
- "No agent writes, changes or removes an `Arnaud:` line, a `History:` line or the part `## Validation`" (`FORMAT.md:58`; who may change what: `FORMAT.md:48-54`).

**Validated and sealed** (`FORMAT.md:846-885`; checks 38 to 44 at `FORMAT.md:969-978`)
- Only the main session seals, when he has said that he validates the sheet.
- `seal` refuses a sheet with a `? (Qn)` left, with an `Arnaud:` line that is not an `ok` on any block that is not a question, or with an unanswered question.
- A seal writes `## Validation` with a fingerprint and one line in `docs/content/VALIDATIONS.md`. That file does not exist today: no sheet is sealed.
- Changing a sealed sheet is `FORMAT.md:893-902` (unseal, `Version` up by one, his `ok` again on the changed blocks).
- Gate 1 is `docs/step-5/plan.md:148-157`.
- The draft notice of a unit shows unless its model sheet, the cell types sheet and the texts sheet are all sealed (`docs/step-7/seeding.md:129` and `:155`; `lib/data/repositories/catalogue_repository.dart:575-586`). The Sidewinder therefore loses its notice only when every block of `app-texts.md` carries an `ok`.

**The tools**
- Checker: `tools/content/sheet.py` (2559 lines; its specification is `FORMAT.md:904-994`).
- Generator: `tools/content/generate.py` (`app_texts_file`, lines 790-805).
- Tests: `tools/content/tests/` (173 test functions).
- `tools/check.sh:80-94` runs the tests, checks every `*.md` of `docs/content` except FORMAT.md and VALIDATIONS.md, and fails on a stale reading copy `docs/step-7/views/<sheet>.view.md`. `tools/check.sh:96-100` generates one file per sheet.

**How a sheet of several hundred blocks stands against these rules**
- **Identifiers.** A new block takes the next number (`FORMAT.md:182-185`). Check 7 (`FORMAT.md:923`) wants every number from 1 to `Last numbers` used or listed in `Removed`. A reserved range with slack is therefore impossible; ranges must be exact.
- **A fragment is not a sheet.** The kind of a sheet comes from its file name (`tools/content/sheet.py:608`). Every `*.md` of `docs/content` is checked and generated (`tools/content/generate.py:852-853`), and the application decodes every generated file other than the two named ones as a model (`lib/data/seeding/shipped_content.dart:207`). Fragments must live outside `docs/content`.
- **No screen heading.** Inside `## Texts` the only heading allowed is `### Text TX<n>` (`tools/content/sheet.py:138`, check 3). "By screen" can only be the order of the file and the first words of `Shown`.
- **Plural texts do not fit.** 17 ARB texts are ICU plurals, for example `{count, plural, =1{1 month} other{{count} months}}`. Check 3 reads every `{...}` as a placeholder (`tools/content/sheet.py:110` and `:1036-1042`), the generator refuses a placeholder name that is not `[a-z][a-z0-9_]*` (`tools/content/generate.py:93`), and so does the decoder (`lib/data/format/shared_decoders.dart:83`).
- **Translations have no place.** "Translations are not in these sheets. Their files are defined when the first translation is due." (`FORMAT.md:35`).
- **Size.** 636 new blocks at about 8 lines each give a sheet of about 5,500 lines (360 today). The reading copy is one table (`tools/content/sheet.py:2484-2492`) and would have 655 rows.

## 2. How a text of the sheet reaches the application today

**Through the checklist files**
- The generator writes every Text block into `assets/checklists/app-texts.json`: `id`, `text` (English only), `placeholders`, `questions` (`docs/step-7/checklist-format.md:470-477` and `:773-779`). `Shown` is not carried.
- Today the file holds 19 texts in 3,277 bytes.
- It is read at every start (`lib/data/seeding/shipped_content.dart:170-194`) and frozen whole, as text, in each run (`runs.app_texts_json`: `docs/step-7/database.md:136`; `lib/data/seeding/frozen_copies.dart:192`). It is part of the hash of the run (`docs/step-7/seeding.md:94`).
- Decisions D28, D30 and D31 are `docs/step-7/decisions.md:36`, `:38` and `:39`: the decoder may accept more, never less.
- The kept files are never written again (`test/data/format/kept_files_test.dart:1-40`, with their SHA-256).
- At run time only the texts that a row or a worksheet names with `Shows` are read from the file: TX10 and TX11 on the Sidewinder (`lib/data/repositories/database_runs_repository.dart:1450-1451`; `lib/ui/run/parts/worksheet_part.dart:375`; `lib/ui/run/run_rows.dart:365`). In `lib/`, every other mention of a TX is a comment.

**Through `lib/l10n`**
- Every other text a diver reads is an ARB key. 17 keys repeat a TX in English.

| TX | ARB key | Same words today |
|---|---|---|
| TX1 | `disclaimerText` | No: the application shows the first sentence only (`lib/ui/disclaimer/disclaimer_screen.dart:48`); TX1 has four |
| TX2, TX3 | `disclaimerDoNotShowAgain`, `disclaimerAccept` | Yes |
| TX4, TX5, TX6 | `closingQuestion`, `closingBubbleCheck`, `closingKnowYourPo2` | Yes |
| TX7 | `closingAbortedOutcome` and `historyOutcomeAborted` | Yes |
| TX8, TX9 | `homeDraftNotice`, `translationNotice` | Yes |
| TX10, TX11, TX12 | none (shown from the file through `Shows`) | not applicable |
| TX13 | `brokenPartMessage` | Yes |
| TX14 to TX19 | `closingAbortAction`, `closingAbortTitle`, `closingAbortLine`, `closingAbortReason`, `closingAbortConfirm`, `closingAbortBack` | Yes |

**The mechanical tie that exists**
- It is partial and written by hand. `test/ui/run_closing/closing_texts_test.dart:39-147` holds a table of 10 pairs (key, TX): the ARB English must equal the text of the generated file, and the test quotes a piece of each `Shown` line.
- One assertion each in `test/startup/draft_notice_test.dart:230-240` (TX8), `test/ui/home/home_screen_test.dart:899` (TX9), `test/history/history_list_test.dart:438` (TX7) and `integration_test/outcomes_test.dart:249-266`.
- Nothing ties TX1, TX2, TX3 or TX13 to their keys. Nothing ties the 636 other keys to anything.

**What marks a draft**
- Only the first words of the `@key` description, "Draft, not validated by Arnaud": 652 of 653 in each of the five files. The exception is `applicationName`.
- For German, Spanish and Polish, `test/l10n/translation_drafts_test.dart:35-55` holds that a text "made by the implementing agent" says "to be reviewed by independent agents".
- No test reads the draft mark of the English or the French as a whole, and no field says "validated".

**What would mark a text validated**
- An `ok` of his on the block of its key and the seal of the sheet. Then the draft words leave the description, and a test holds that a description says "Draft" exactly when its block has no `ok`.

**Languages** (`REQUIREMENTS.md:38`)
- "I validate the English and the French; the other languages are reviewed by independent agents, and the application says in those languages that the translation was not checked by a human diver."
- The procedure for the three other languages is a proposal of the plan (`docs/step-5/plan.md:157`).

## 3. What D110 (e) leaves open, as engineering

D110 (e) is `docs/step-7/decisions.md:118`. The handoff adds: in a worktree, the result a tree that passed the whole check, never several drafters writing the one file at the same time (`docs/HANDOFF.md`, paragraph "On 2026-12-23").

| Option | What it is | What it costs and breaks |
|---|---|---|
| A | Every text a TX block, all carried into `app-texts.json` | No rule to add, but: the file grows from 3.3 KB to about 110 KB (my estimate: 23.7 KB of English, the JSON around 653 entries, 190 placeholder maps), frozen and hashed in every run, and five times that when translations enter the file (`docs/step-7/checklist-format.md:51-57`). The 17 plural texts are refused by the generator and the decoder, so the file format must grow. The application reads none of these texts from the file, so the copy would be dead weight. |
| B | One block per text on `app-texts.md`, tied by its ARB key, most of them not carried | A growth of FORMAT.md and `sheet.py` (a `Key` line; a plural text read as ICU by check 3; a way to say "not carried"), their tests in `tools/content/tests` (each failure part needs a test: `FORMAT.md:18`), and one new tie test. Two ways to say "not carried" are below. |
| C | A second document by screen that he validates | Conflicts with the rules: "Nothing ever reads a view back, and an answer is always given on the sheet or in the chat by identifier" (`FORMAT.md:220`); the validation is recorded on the sheet (`docs/step-5/plan.md:153`); his answer to F7 says "on this sheet". A second sheet in `docs/content` would also be generated and decoded as a model (section 1). |

**The two ways of B**
- **B1, by the `Key` line:** a block with a `Key` is not carried.
  - The file drops to TX10 to TX12.
  - The five Dart tests of section 2 must be re-pointed, and `RealSheets` (`tools/content/tests/test_generate.py:448-472`) adjusted.
  - New runs no longer freeze TX4 to TX9, which `docs/step-7/seeding.md:143` meant to keep ("the texts a run shows (also the texts of the application around it)").
- **B2, by a second part:** a part `## Interface texts` after `## Texts`, with the same block form and the same `TX` numbering, that the generator does not read.
  - `app-texts.json` stays byte for byte what it is.
  - No Dart test changes, no kept file, no schema version and no format version moves.

**Recommended: B2, with**
1. An optional `Key` line on a Text block of either part, naming one ARB key. A key is named at most once in the sheet.
2. Check 3 reading the arguments of an ICU message as the placeholders of a text of the new part.
3. A check that a `Shows` never names a block of the new part.
4. The tie as one test in `tools/content/tests`, which runs in seconds without Flutter:
   - every key of `lib/l10n/app_en.arb` is named by exactly one block;
   - the `Text` of the block equals the English of its key, character for character;
   - its placeholders are those of the ARB.

This is the smallest change that lets him validate every text and fails when an ARB text and its sheet wording differ. It must be built and reviewed before any drafter starts, because the fragments use the `Key` line.

## 4. The cut by screen

**Columns**
- "Keys" is the rule on key names that gives each key one home, so that counts add up to 653.
- "(b)" and "(a)" are the marks of the descriptions; "unmarked" has neither.
- "(a) sentence" has five words or more; "(a) short" has fewer.
- "Shown elsewhere" says where prefixes cross screens.

| # | Screen or part (files) | Keys (rule on the name) | Count | Have a TX | (b) | Unmarked | (a) sentence | (a) short | Shown elsewhere |
|---|---|---|---|---|---|---|---|---|---|
| 01 | Start: disclaimer, failure of the data, broken part (`lib/ui/disclaimer`, `lib/ui/home/data_failure_view.dart`, `lib/startup/start_up.dart`, `lib/app.dart`) | `application*`, `disclaimer*`, `broken*`, `data*` | 7 | 4 (TX1, TX2, TX3, TX13) | 0 | 7 | 0 | 0 | `dataFailureText` also on settings and levels |
| 02 | Home (`lib/ui/home/home_screen.dart`, `lib/ui/common/draft_notice.dart`, `translation_notice.dart`) | `home*`, `translation*`, `runStart*` | 46 | 2 (TX8, TX9) | 5 | 9 | 11 | 21 | 7 `runStart*` only on the unit screen and 2 on both; `homeCellLine`, `homeCellNotEntered`, `homeCellTypeNotShipped` are cell lines of the unit, cell and levels screens; `homeNameNotDecided` on five screens; `homeKind*` and `homeTitleNotDecided` also on About and the reminder lists; `runStartUnitsWhy` on the Metric or Imperial choice |
| 03 | About (`lib/ui/about`) | `about*` | 12 | 0 | 0 | 0 | 5 | 7 | one key shown on home |
| 04 | Settings (`lib/ui/settings`) | `settings*` | 40 | 0 | 5 | 0 | 4 | 31 | `settingsMetric`, `settingsImperial`, `settingsMeasurementHeader` also on the first choice before a checklist |
| 05 | Levels (`lib/ui/levels`) | `levels*` | 61 | 0 | 5 | 0 | 7 | 49 | none; 10 plural texts with months and years |
| 06 | Units (`lib/ui/units`) | `unit*`, `reminderPermission*` | 55 | 0 | 1 | 0 | 15 | 39 | `unitLoading`, `unitSaving`, `unitDeleting`, `unitReadFailed`, `unitFormStay` also on the cell screens |
| 07 | Cells (`lib/ui/cells`, `lib/widgets/date_field`, `manufacture_date_field`) | `cell*` not in 08 | 79 | 0 | 2 | 0 | 34 | 43 | `cellChange`, `cellInstalledOn`, `cellInstalledUnknown`, `cellRemovedOn` also on the unit screen |
| 08 | Cell age and warning lines (`lib/widgets/cell_age`, `lib/ui/common/notice_box.dart`) | `cellAge*`, `cannot*`, `warning*`, `ageMonths`, `ageYears`, `cellManufactureDateMissing`, `cellInstallationDateMissing`, `cellWarningOther`, `cellEditedLevel`, `cellNotDecidedYet` | 31 | 0 | 27 | 0 | 0 | 4 | shown on home, unit, cells, levels, the run, the worksheet, the confirmation, the history and in the notifications (`warningLine` in seven places) |
| 09 | Refusals and shared words (`lib/ui/common/refusal_texts.dart`, `reading_body.dart`) | `refusal*`, `common*` | 25 | 0 | 0 | 0 | 23 | 2 | `commonWriteFailed` on five screens, `commonTryAgain` on four |
| 10 | Run: screen, rows, fields, date and time (`lib/ui/run/run_*.dart`) | `run*` not `runStart*` | 115 | 0 | 43 | 0 | 35 | 37 | 6 keys also on a past record (`runNotesLabel`, `runLabelledValue`, `runNoValue`, `runDateAndTime`, `runSectionTitleNotDecided`, `runWarningAtLeast`); `runTitle` on home and closing |
| 11 | Timers and the offer to redo (`lib/ui/run/parts/timed_step_part.dart`, `part_texts.dart`, `redo_offer_box.dart`) | `timer*` not in 15, `redo*` | 41 | 0 | 9 | 0 | 17 | 15 | `timerSeconds`, `timerMinutes` in the offer |
| 12 | Worksheet (`lib/ui/run/parts/worksheet_part.dart`) | `worksheet*` | 21 | 0 (TX10, TX11 come from the file) | 1 | 0 | 6 | 14 | one key in the rows of the run |
| 13 | Closing: menu, abort, cancel, confirmation, completed (`lib/ui/run_closing`) | `closing*` | 64 | 10 (TX4 to TX7, TX14 to TX19) | 2 | 10 | 27 | 25 | none |
| 14 | History (`lib/ui/history`) | `history*` | 28 | 1 (TX7, second key) | 5 | 1 | 11 | 11 | none |
| 15 | Notifications of Android (`lib/startup/cell_reminder_texts.dart`, `timer_alerts_wiring.dart`) | `reminderChannel*`, `reminderTitle`, `reminderNearing*`, `reminderEditedLine`, `timerAlert*`, `timerEnd*` | 12 | 0 | 7 | 0 | 0 | 5 | `timerEndTitle`, `timerEndBody` also on the run screen |
| 16 | Reminder lists (`lib/ui/reminder_lists`) | `reminderList*` | 16 | 0 | 0 | 0 | 6 | 10 | none |
| | Total | | 653 | 17 keys on 16 TX | 112 | 27 | 201 | 313 | 91 keys are used in more than one file |

**Word for word from REQUIREMENTS.md or from an answer of his**
- Among the 463 texts without a placeholder, 34 are found verbatim in a source, and about half of those are one common word ("Settings", "Language", "Checklist", "Optional") that a sentence contains without giving it as a label.
- The real ones are:
  - the name (`REQUIREMENTS.md:1`, `:33`);
  - the first sentence of the disclaimer, "Do not show anymore", "Accept" (`REQUIREMENTS.md:11`);
  - the draft notice, given there as an example (`REQUIREMENTS.md:32`);
  - the final question (`REQUIREMENTS.md:171`);
  - the two closing lines (`REQUIREMENTS.md:172`, his answer Q14 at `docs/content/app-texts.md:267`);
  - "Aborted / Do not dive" (`REQUIREMENTS.md:173`);
  - "Free notes" (`:95`), "Metric or Imperial" (`:37`), "Solid state sensor" (`:151`), "End of a timer" (`:92`), "YYYY-MM-DD" (`:39`).
- TX14 to TX19 are proposals that he accepted (`docs/content/app-texts.md:298`).
- Everything else, about 620 texts, is a PROPOSED draft of an agent. 185 descriptions name the decision that worded them and 177 name the REQUIREMENTS.md sentence that asks for them.

**Which ones a domain-checker must read one by one**
- The 112 marked (b) and the 27 unmarked.
- The 36 marked (a) that carry a unit or a time word (the months, years and millivolts of the levels; the seconds, minutes and hours of the timers and durations; `worksheetValueMillivolts`; the date and time errors).
- The (a) sentences of fragments 10, 11, 12, 13, 14 and 15 that say what is recorded, what stops a completion or what the phone will do. The mark (a) is not a safe filter: the map of M7 files "has a critical warning" and the blockers sentence under (a) (`docs/step-7/reviews/m5/map-m7.md:386`).
- No text holds a number of the domain except one, "The solid state sensor reads 0 mV in air." (`runWarningSolidStateZero`, which cites `REQUIREMENTS.md:151`). The other 21 texts with a digit are plural forms and clock ranges. Numbers reach the screen through the 190 texts with placeholders.

**Plain interface words**
- 205 texts are marked (a), have fewer than five words and no placeholder ("Save", titles, "Stop", "Not now").

## 5. The tasks

**Task 0, before any drafter: one implementer and one reviewer, in the worktree of the wave**
- The growth of section 3: FORMAT.md, `tools/content/sheet.py`, `tools/content/tests`, the view, the tie test.
- Nothing of `app-texts.md` but its form.

**Drafting rules that keep files apart**
- Each drafter writes one file only: `docs/step-7/reviews/app-texts-1/fragments/<nn>-<name>.md`. It holds only the `### Text` blocks of its keys.
- Exactly one block per key of its list, in the order of `app_en.arb`. The numbers below are exact because of that rule.
- No drafter opens `docs/content/app-texts.md` for writing, nor any ARB file.
- A text that looks wrong, an open diving point or a missing source goes in the drafter's report, never into the wording and never as a guess.
- Drafters do not number questions.

| Task | Fragments | Keys | New blocks | Numbers | Sources beyond REQUIREMENTS.md and the `@key` descriptions |
|---|---|---|---|---|---|
| T1 | 01 start, 02 home, 03 about | 65 | 59 | TX20-22, TX23-66, TX67-78 | `docs/content/app-texts.md` (TX1 to TX3, TX8, TX9, TX13, their questions); `docs/step-7/seeding.md`; `docs/step-7/reviews/m4/wave-3-map-g-frame-and-home.md`; decisions D9 to D11, D44, D53 |
| T2 | 04 settings, 05 levels | 101 | 101 | TX79-118, TX119-179 | `docs/step-7/shell-settings.md`; `docs/content/cell-types.md`; `docs/step-7/reviews/m4/wave-3-map-h-settings-and-level-editor.md`; D40, D43, D44, D56, D78 to D81 |
| T3 | 06 units, 09 refusals and shared words | 80 | 80 | TX180-234, TX345-369 | `docs/step-7/reviews/m4/wave-3-map-i-units-and-cells.md`; `docs/step-7/database.md`; D44, D69 |
| T4 | 07 cells | 79 | 79 | TX235-313 | the same map i; `REQUIREMENTS.md:129-151`; `docs/content/cell-types.md` |
| T5 | 08 cell age and warning lines, 15 notifications | 43 | 43 | TX314-344, TX628-639 | `docs/step-7/cell-reminders.md`; `docs/step-7/rules.md`; `docs/step-7/chat-2026-12-11-timer-alert.md`; D51, D59, D62, D63, D76, D100, D113, D114 |
| T6 | 10 run | 115 | 115 | TX370-484 | `docs/step-7/rules.md`; `docs/content/sidewinder.md` (for the kinds of rows only); D61, D65, D66, D68, D73, D91 |
| T7 | 11 timers and redo, 12 worksheet | 62 | 62 | TX485-525, TX526-546 | `docs/step-7/rules.md`; `docs/content/cell-types.md` (WD1); `docs/content/app-texts.md` (TX10, TX11); D63, D76, D87, D95 to D112 |
| T8 | 13 closing, 14 history, 16 reminder lists | 108 | 97 | TX547-600, TX601-627, TX640-655 | `docs/content/app-texts.md` (TX4 to TX7, TX14 to TX19, Q11 to Q26); `docs/step-7/reviews/m5/map-m7.md`; `docs/step-7/chat-2026-12-05-app-texts.md`; D36, D67, D76 |
| | Total | 653 | 636 | TX20 to TX655 | |

**The assembly: one agent, after all eight, alone on the sheet**
- Appends the sixteen fragments in the order 01 to 16 into the new part.
- Adds the `Key` line to the 16 existing blocks that have a key.
- Sets `Last numbers`.
- Adds the question blocks that the main session keeps (Q28 onward) and their `Questions:` lines.
- Regenerates the view.

**How his lines stay untouched**
- TX1 to TX19 and Q1 to Q27 are not moved and not reworded. Their `Shown` lines also stay as they are, because `test/ui/run_closing/closing_texts_test.dart:118-147` quotes them.
- The proof is mechanical: `git diff` of the sheet shows no removed line except the head line `Last numbers`, and no added or removed line starting `- Arnaud:` or `- History:` inside those blocks.
- A domain-checker compares them with `git show HEAD:docs/content/app-texts.md`.

**Checks to run, in the worktree**
1. `python3 -I -B tools/content/sheet.py check docs/content/app-texts.md`
2. `python3 -I -B -m unittest discover -s tools/content/tests` (the tie test included)
3. `python3 -I -B tools/content/sheet.py view docs/content/app-texts.md docs/step-7/views/app-texts.view.md`
4. the whole `tools/check.sh`

The generated files of the main checkout are old (`docs/HANDOFF.md`, point 6): never judge from them.

**Two domain-checkers, on the assembled sheet, reporting only**
- **Lens 1, what is measured:** cells, ages, limits, levels, millivolts, units, durations, the worksheet (fragments 05, 07, 08, 10, 11, 12).
  - Each `REQ` quote really gives the text.
  - Each placeholder line says what the code puts there.
  - No PROPOSED sentence states a diving fact that no source gives.
- **Lens 2, what the diver is told about the outcome and the record:** the disclaimer and notices, completing, aborting, cancelling, what is recorded and can no longer change, what the phone will alert (fragments 01, 02, 13, 14, 15, 16, and the sentences of 10 and 11 about the record).
  - Each `Shown` line is true against the file that shows the key.
  - His existing blocks are unchanged.

**Not before he validates**
- REQUIREMENTS.md is never edited; the proposals W8 and W12 wait for his yes.
- No agent writes an `ok`, a `History:` line or a seal.
- The "Draft, not validated by Arnaud" descriptions stay.
- No drafter changes an ARB wording.
- No agent picks the French word of D67 (c).

## 6. What is already asked of him about texts

**On the sheet**
- Q1 to Q25 are answered (`docs/content/app-texts.md:166-347`).
- Open: Q26 (`:349-353`: is the abort screen opened from the final confirmation the same, whole) and Q27 (`:355-360`: waits for U14, open at `docs/step-7/questions-for-arnaud.md:221-223`).

**In the general list, open and about texts**
- U8 (`:115-117`): the texts of the first screens "with their French", and the word for "rebreather" in the four languages.
- U9 (`:111`): a disclaimer whose text changes.
- W8 (`:225-227`): line 171 of REQUIREMENTS.md.
- F8 and F9 (`:310-316`).
- In Part 3: after Q22 (b), after Q24, and "Texts of the final confirmation that are still to write", which names TX19 (`:378-380`).

**The French word of D67 (c)** (`docs/step-7/decisions.md:75`)
- Decided to go on the sheet as a question; it is not there yet.
- Today both keys say "Abandonnée / Ne pas plonger". Three other French texts still say "interrompue" or "interruption": `runClosedAborted`, `historyNotJudgedAtAbort`, `historyAbortReason`.

**Answered since the handoff was written**
- R14 to R18 and the question after Q15 carry his answers in the file (`docs/step-7/questions-for-arnaud.md:21-41`, commit `a4520cf`).
- The handoff still says that he has not answered.
- The note R32 is still empty (`:49`).

## 7. The size

- **Blocks:** 636 new, 655 in all; 190 with `Placeholder` lines; 17 plural texts.
- **Agents:**
  - Task 0: one implementer and one reviewer.
  - Drafting: eight drafters at the same time.
  - Assembly: one agent.
  - Checking: two domain-checkers.
  - Corrections: one round by one drafter alone on the sheet.
  - Code consequences: one implementer and one reviewer for the disclaimer text and the tests that the tie test replaces.
  - About 16 agent runs in five rounds, the whole check twice.
- **Option for a first pass, not decided here:** leave the 205 plain interface words for a second pass, giving about 450 blocks first.
  - It loses no diving content if the list is drawn key by key by a drafter and read by a domain-checker, not taken from the mark (a).
  - It costs: the tie test must allow keys without a block for a time, and the numbers of section 5 change.
  - The sheet still cannot seal before the second pass, since his answer to F7 covers every text.

## For the main session to decide

1. **Option of section 3.** Recommended: B2 (a second part that is not carried, a `Key` line, the tie test in `tools/content/tests`). B1 is the alternative if one part is preferred; it changes the shipped file and five Dart tests.
2. **One block per key, or one block for several keys with the same words** (46 keys repeat 39 texts). Recommended: one per key. Counts are exact, the tie is one to one, and the same words on two screens can be judged apart.
3. **The plural texts.** Recommended: the `Text` holds the ICU message exactly as the ARB does, and the view prints each form on its own line.
4. **The disclaimer.** The application shows one sentence and TX1 has four, with his "Keep all of them. I think it's enough." on Q1 (`docs/content/app-texts.md:173`). Recommended: an implementer makes `disclaimerText` the text of TX1 in this wave. The disclaimer then shows again to who had ticked the box (decision D10, `docs/step-7/decisions.md:18`; U9 is open). Until then the tie test names TX1 as its one known difference.
5. **The French.** Recommended: English only on the sheet in this wave; the French as a second pass on blocks that carry his `ok`, by a `French` line or a sheet of its own, decided then.
   - Reason: the French drafts are not uniform. I counted "checklist" in 59 texts, "check-list" in 23 and "liste de contrôle" in 8; "recycleur", "appareil" and "unité" for a unit; "abandonn-" in 14 and "interromp-" in 3.
   - French validated on English that he then changes is the double work D110 (e) avoids.
   - The variants of "checklist" and of "unit" are harmonised by a drafter to the majority draft for him to correct, not asked.
6. **How he says `ok` on 655 blocks.** Recommended: by ranges in the chat, per screen ("TX79 to TX118 ok"), copied by the main session as `ok (chat, <date>)` on each block. A range names its blocks (`FORMAT.md:193`).
7. **By screen in the reading copy.** Recommended: no new grammar. Each `Shown` line starts with the name of its screen from one fixed list given in the briefs, and he is given the ranges of section 5.
8. **Whether the wave waits for the rounds that his new answers start** (R16, R17, R18 bring new texts). Recommended: it does not wait; a later text takes the next number (TX656 onward) in the round that adds its key, and the tie test makes that round add the block.
9. **The first-pass option of section 7.** Recommended: one pass with everything; the 205 plain words are quick to read and the sheet cannot seal without them.
10. **Fragments with final numbers or local numbers.** Recommended: the final numbers of section 5. A fragment checked alone in a scratch folder then shows one expected failure, check 7, and nothing else.

## Questions for Arnaud

None new from this map.

Already recorded, to carry and not ask again:
- Q26 and Q27 of the sheet.
- U8, U9, U14, W8, F8, F9 and the three Part 3 points named in section 6.
- The French word for the outcome of an aborted checklist (D67 (c)), to be written once as a question block of the sheet by the assembly.

The drafters and the two domain-checkers may raise diving points text by text; they come back in their reports for the main session to filter under D20.

### Critical Files for Implementation
- /home/arnaud/Code/universal-ccr-checklist/docs/content/app-texts.md
- /home/arnaud/Code/universal-ccr-checklist/docs/content/FORMAT.md
- /home/arnaud/Code/universal-ccr-checklist/tools/content/sheet.py
- /home/arnaud/Code/universal-ccr-checklist/tools/content/generate.py
- /home/arnaud/Code/universal-ccr-checklist/lib/l10n/app_en.arb
