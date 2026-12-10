## Round K13: report

All seven letters, (a) to (g), are done and committed. `tools/check.sh` exits 0 on my last commit `fa69b8d` with a clean tree: 7783 tests, plus the integration tests on Linux. I did not call the advisor.

## First, two things to know

**1. No seam changed.** The signatures and meanings of `runs_repository.dart`, `run_view.dart`, `run_row_parts.dart`, `timer_alerts.dart`, the route arguments, `CompleteButton` and `RunClosingMenu` are all unchanged.

**2. One sentence of the brief is false.** The brief expects "Nearing its end of life" on the run screen too ("and in a checklist, where the run screen shows it"). The run screen cannot say it without changing a seam:
- Row R10 of a run draws `CellAgeWarnings` from `RunEntryCellAge`, which is in the seam `lib/data/repositories/run_view.dart`. It has `installationDate`, `age`, `judged` and `dates`, but no kind of cell (`lib/ui/run/run_rows.dart:1222`).
- The warnings of a run, in progress or recorded, are worded by `warningSentence` in `lib/ui/run/run_texts.dart:158`. A `JudgedWarning` carries no kind and the line names no limit.
- So, by the rule of letter (a) ("a limit whose cell type or origin is not known to the line"), a checklist now shows "Nearing an age limit…" for every cell. For a galvanic cell from its installation it says "Nearing an age limit: on {date} it reaches 12 months from its installation." That is true, but it is not "end of life".
- Giving the run line the kind would mean a new field in `RunEntryCellAge`, which is a seam change. I did not make it.

**Files of `lib/` outside my list, and why:**
- `lib/ui/units/unit_screen.dart` and `lib/ui/cells/cell_screen.dart`: one argument each, `kind: cell.cell.kind` and `kind: cell.kind`. They are the places that hand the widget its kind, on the unit screen and the cell screen. The home screen's place, `lib/widgets/cell_age/unit_positions.dart`, is in my files.
- `lib/ui/run/run_texts.dart:158`: the warning of a run now uses the neutral key `cellAgeNearingLimitNoLimit`, because that line knows neither kind nor origin. This changes what a checklist and a record show.

**Quotes checked with `grep -F`:** all four are word for word in REQUIREMENTS.md (lines 145, 179, 147 "purely argumentative", 151 "a 5 year limit").

## `tools/check.sh`
- **Before any change** (on `a800901`): exit 0. "06:32 +7768 ~1: All tests passed!", then integration "02:51 +10: All tests passed!", "PASS". It printed the line "This database has already been closed" 6 times.
- **On `fa69b8d`:** exit 0. "06:23 +7783 ~1: All tests passed!", then "02:07 +10: All tests passed!", "PASS". The line "This database has already been closed" appears 0 times.
- `python3 -I tools/gate.py M4`: "M4: 32 requirements, 0 not proven".
- `git status --short`: empty.

## Commits (from `a800901`)
- `ab6dad5` (a)
- `91684c9` (b)
- `f65a808` (c)
- `cf12177` (d)
- `d9dd0bc` (e)
- `ed3aa4f` (f)
- `555bafb` (g) the comment and the About test
- `538d0f6` (g) the "already closed" lines
- `fa69b8d` the pictures

## (a) The words of a cell that nears an age limit: done (`ab6dad5`)

**How the choice is made:**
- `CellAgeWarnings` has a new optional `kind` (`Decided<CellKind>?`), taken from `CellView.kind`, which the cell types file gives.
- `_endOfLife(limit)` is true only when `kind?.valueOrNull == CellKind.galvanic` and `limit?.quantity == Quantity.ageFromInstallation`. Both come from the file and from what `ageLimitDates` returns.
- No cell type is named by its identifier and no number is written in the code.
- When no limit is found among the dates (origin unknown), the line says "Nearing an age limit.".
- When the limit is a galvanic installation limit but its number is not whole, the line keeps "Nearing its end of life." (`cellAgeNearingNoLimit`).
- The texts of a limit reached and of the notifications are unchanged; their tests pass unchanged.

**New keys** (in all five files, each description says "Draft, not validated by Arnaud: new wording", where it is shown, and the sources, lines 145, 179, 147, 151 and D62 (c); de, es and pl add "to be reviewed by independent agents"):

| Key | en | fr | de | es | pl |
|---|---|---|---|---|---|
| `cellAgeNearingLimitInstallation` | Nearing an age limit: on {date} it reaches {limit} from its installation. | Approche d'une limite d'âge : le {date}, elle atteint {limit} depuis son installation. | Nähert sich einer Altersgrenze: Sie erreicht am {date} {limit} seit ihrem Einbau. | Se acerca a un límite de edad: el {date} alcanza {limit} desde su instalación. | Zbliża się do limitu wieku: {date} upłynie {limit} od jego instalacji. |
| `cellAgeNearingLimitManufacture` | Nearing an age limit: on {date} it reaches {limit} from its manufacture. | Approche d'une limite d'âge : le {date}, elle atteint {limit} depuis sa fabrication. | Nähert sich einer Altersgrenze: Sie erreicht am {date} {limit} seit ihrer Herstellung. | Se acerca a un límite de edad: el {date} alcanza {limit} desde su fabricación. | Zbliża się do limitu wieku: {date} upłynie {limit} od jego produkcji. |
| `cellAgeNearingLimitInstallationNoDate` | Nearing an age limit: it nears {limit} from its installation. | Approche d'une limite d'âge : elle approche {limit} depuis son installation. | Nähert sich einer Altersgrenze: Sie nähert sich {limit} seit ihrem Einbau. | Se acerca a un límite de edad: se acerca a {limit} desde su instalación. | Zbliża się do limitu wieku: zbliża się {limit} od jego instalacji. |
| `cellAgeNearingLimitManufactureNoDate` | Nearing an age limit: it nears {limit} from its manufacture. | Approche d'une limite d'âge : elle approche {limit} depuis sa fabrication. | Nähert sich einer Altersgrenze: Sie nähert sich {limit} seit ihrer Herstellung. | Se acerca a un límite de edad: se acerca a {limit} desde su fabricación. | Zbliża się do limitu wieku: zbliża się {limit} od jego produkcji. |
| `cellAgeNearingLimitNoLimit` | Nearing an age limit. | Approche d'une limite d'âge. | Nähert sich einer Altersgrenze. | Se acerca a un límite de edad. | Zbliża się do limitu wieku. |

- The French colon follows a non-breaking space, as `translation_drafts_test` requires.
- I removed `cellAgeNearingManufacture` and `cellAgeNearingManufactureNoDate` from the five files: no line uses them any more.
- The English descriptions of the three kept "end of life" keys now say that they apply only to a galvanic cell from its installation date.

**Every place that shows such a line:**
- the home screen (`unit_positions.dart`);
- the unit screen and the cell screen (galvanic from installation gets "end of life"; the others get the neutral words);
- the run screen, row R10 (`run_rows.dart`, no kind: neutral words for all);
- every warning of a run, in progress or in a record (`run_texts.dart`, `warningSentence`: "Nearing an age limit.").

**Tests:**
- New file `test/ui/cells/cell_age_words_on_data_test.dart`, one test per language (en, fr, de, es, pl). It uses a real database seeded from the shipped files and a unit with three cells whose dates the rules confirm are inside the month before each limit:
  - a galvanic cell from installation;
  - a galvanic cell from manufacture;
  - a solid state sensor from installation.
- It checks the home screen, the unit screen, the cell screen and the run screen of a started checklist. It names CHK-19 and CHK-45 beside their sentences, plus the sources of D100 (c).
- `cell_age_warnings_test.dart` gained the four kinds (galvanic, solid state, left open, not given) against both origins.

**Faults (each made tests fail):**
- **Old words for the manufacture limit:** 10 expectations failed, for example `Expected: 'Info: Nearing an age limit: on 2031-04-09 it reaches 7 months from its manufacture.' Actual: 'Info: Nearing its end of life: on 2031-04-09 it reaches 7 months from its manufacture.'`, and `en, home, galvanic, manufacture: [... Info: Nearing its end of life ...]`.
- **Old words for a solid state sensor** (the kind ignored): failed with `Expected: 'Info: Nearing an age limit: on 2031-04-09 it reaches 7 months from its installation.' Actual: 'Info: Nearing its end of life: …'` and `en, home, solid state, installation: [...]`.
- **Neutral words for a galvanic cell from installation:** 11 failed, for example `Expected: 'Info: Nearing its end of life: it nears 7 months from its installation.' Actual: 'Info: Nearing an age limit: it nears 7 months from its installation.'`.

## (b) The draft notice on two screens (PLAT-21): done (`91684c9`)
- New test in `change_and_remove_test.dart` for the change screen (`changeDraftNotice`).
- New tests in `cell_form_test.dart` for the cell form, new and corrected (`cellFormDraftNotice`).
- In each, a draft unit shows the notice and a sealed one does not. PLAT-21 is named beside line 32.
- **Fault 7a** (notice removed from `change_cell_screen.dart`): fails with "Expected: exactly one matching candidate / Actual: Found 0 widgets with key 'changeDraftNotice' / draft true".
- **Fault 7b** (`cell_form_screen.dart`): fails twice (new and corrected), with key 'cellFormDraftNotice'.

## (c) CELL-06: done (`f65a808`)
- Both "present behaviour, not decided (R9)" tests now name CELL-06, with the sentence of line 138 quoted.
- Each says it does not prove the rest of that sentence, whose meaning waits for R9.

## (d) A level edited after a run is closed: done (`cf12177`)
- In `history_real_test.dart`: after every other read of the file, every level that can be edited is edited through `DatabaseLevelEditor`. The new numbers are invented: ten times the shipped number.
- The record is then read again: same warnings, same placed values, and `afterLevels == after`. The test names CHK-14.
- **Fault** (in a scratch copy, the record judged with today's levels): the test failed. Its "Actual" holds `JudgedWarning[WarningLevel.critical, WarningCause.valueLimit, ... AppliedLimitSpec[cell-types.LV5, ..., 90, ..., FormatUnit.millivolts, SourceKind.user, true]]`, where "Expected" held the recorded `cellAge LV1 12 months` warning.

## (e) PLAT-30: done (`d9dd0bc`)
- **Repository test** in `runs_repository_test.dart`: the pressures are read from every shipped model file (every value whose unit is `bar`, the only pressure unit of the format). There are three: V2 (a header value), V18 and V19.
  - Under Imperial, each is typed in bar, stored as typed and shown back in bar.
- **Widget test** `test/ui/run/run_pressure_imperial_test.dart`: on a real database under Imperial, the field of the first pressure shows "bar", no other unit, and the number typed.
- **Fault** (a bar value following the Imperial setting): the repository test fails ("Expected: RunUnitOfFile[FormatUnit.bar] Actual: RunUnitBySetting[weight, imperial] / sidewinder.V2 typed in bar"). The widget test fails ("Found 0 widgets with text "bar"").

## (f) The length of the wait of a timer button: done (`ed3aa4f`)
- In the D97 (b) test: a press at `noPressAfterChange − redrawEvery` changes nothing; a press at exactly `noPressAfterChange` starts the test again.
- **Fault** (a wait of half a second in `_noPressNow`): R35, R37 and R46 fail, for example "Expected: ['saveTimer(41, sidewinder.R37, …, 180000000)'] Actual: [..., 'saveTimer(41, sidewinder.R37, 2026-12-07T18:03:01.800Z, null)']".
- Setting the constant itself to half a second is caught only by the existing test "the wait … is one second".

## (g) Small things: done (`555bafb`, `538d0f6`)
- **The comment** at `cell_reminder_facts.dart:70` no longer names the probe. It now says that a touch may also open the end of a timer (`timer/`, `timer_alerts_wiring.dart`) or a text from an older build, and that `integration_test/cell_notification_test.dart` took the probe's place.
- **The About test** now also measures from the visible box of the draft notice (16 today: its lower margin of 8 plus the version's 8). With a margin of 12 it fails: "Expected: <16> Actual: <20.0>".
- **The "already closed" lines: the cause is the tests, not a defect of `lib/`.**
  - The run screen reads the run once more when it is disposed (`_forgetPlaceIfClosed`, `run_screen.dart:719`), and that read runs in a transaction (`runSnapshot` → `_readConsistently`).
  - The teardowns removed the screen and closed the database at once. drift then rolled back that transaction on a closed database (`_StatementBasedTransactionExecutor.rollback` ← `ServerImplementation._abandonExecutor`).
  - Proof: one extra second of real time before the close removed all five lines of `run_join_on_data_test`.
  - The fix: the teardowns of `run_join_on_data_test`, `sub_steps_test` and my two new files first wait for a read of their own, which queues behind the screen's read, then close.
  - Whole check: 0 lines.

## The pictures
They were made by a test in my scratch copy: real home screen, 412 x 915 with a bottom padding of 48, Roboto and Material Icons from the SDK.
- `docs/step-7/trip-device-run/k13-home-100.png`: the unit card, the draft notice, then three blue Info boxes, all readable:
  - "Cell 1 · Galvanic cell / Info: Nearing its end of life: on 2026-12-21 it reaches 12 months from its installation."
  - "Cell 2 · Galvanic cell / Info: Nearing an age limit: on 2026-12-21 it reaches 18 months from its manufacture."
  - "Cell 3 · Solid state sensor / Info: Nearing an age limit: on 2026-12-21 it reaches 5 years from its installation."
- `docs/step-7/trip-device-run/k13-home-200.png`: at 200% only cell 1 is in view; its text wraps cleanly with nothing cut.
- I added `k13-home-200-scrolled.png`: cells 1 and 2 whole and the start of cell 3, nothing squeezed.
- A unit can carry a solid state sensor: every cell type is offered on every unit (R9, present behaviour).

## Existing tests corrected
- `test/startup/home_cells_test.dart`, CHK-45: each case now carries its expected nearing text. The solid state case now expects the neutral words and the manufacture case the new key. Reason: letter (a).
- `test/widgets/cell_age/cell_age_warnings_test.dart`:
  - `_show` takes `kind`.
  - The tests of the installation limit pass `kind: galvanic` (they hold "end of life").
  - The manufacture expectation now uses `cellAgeNearingLimitManufacture`.
  - The D51 (i) placeholder-order test lists the new keys in place of the removed one.
  - The "no dates" tests now expect `cellAgeNearingLimitNoLimit`.
  - The "not a whole number" test checks both kinds.
  - Reason for all: letter (a).
- `timer_no_press_test.dart`: in the D97 (b) test, the line `advance(_wait)` became the two presses of letter (f); its title says so.
- The teardowns of `run_join_on_data_test.dart` and `sub_steps_test.dart`: letter (g).
- The fixture helpers `_unit5` and `_cell51` gained an optional `draft` parameter; existing calls are unchanged.

## For the device tester (today 2026-12-10, with the shipped levels, not edited in the settings)
Put all three cells on one unit. Each limit is reached on 2026-12-24, so its month started on 2026-11-24.
1. **Galvanic cell, limit from installation:** installation 2025-12-24, manufacture 2025-12. Expect "Info: Nearing its end of life: on 2026-12-24 it reaches 12 months from its installation." on the home screen, the unit screen and the cell screen.
2. **Galvanic cell, limit from manufacture:** manufacture 2025-06-24 typed with its day, installation for example 2026-11-10. Expect "Info: Nearing an age limit: on 2026-12-24 it reaches 18 months from its manufacture." If the manufacture date is typed as "2025-06" (no day), the limit counts from the 28th: it is reached on 2026-12-28 and is still inside its month.
3. **Solid state sensor:** installation 2021-12-24, manufacture 2021-12. Expect "Info: Nearing an age limit: on 2026-12-24 it reaches 5 years from its installation." Its limit from the manufacture date is still undecided (Q2); the cell screen shows it as not decided.
4. **In a checklist started on that unit:** row R10 shows "Nearing an age limit…" for all three, including cell 1. This is the false sentence above.

## Decisions taken
- How the choice is made: the widget reads the kind from the cell types file, and the three places that know it hand it to the widget.
- The two now-unused manufacture keys were removed rather than left as dead text.
- "Nearing its end of life." stays for a galvanic installation limit whose number is not whole.
- The wording of the five drafts follows each language's existing sentence and its notification title ("approche d'une limite d'âge", "nähert sich einer Altersgrenze", "se acerca a un límite de edad", "zbliża się do limitu wieku").
- In the PLAT-30 widget test, the unit is checked as the literal "bar" (line 37), not through the application's own function.
- The barrier read in the teardowns, rather than a longer fixed wait.
- A third picture (`-200-scrolled`).

## What I did not do
- No seam change, so the run screen does not say "end of life". It could only with a kind added to `RunEntryCellAge`, which is a decision for the main session.
- I left untouched the comments of other files that still name the device probe of wave 1 (`plugin_notifications.dart`, `notifications.dart`, `timer_alerts_wiring.dart`, `start_up.dart`, `schema.drift`): not my files.
- No package built, no device started.
- The scratch copy is deleted; only small logs and the pictures remain in the scratch folder.

## Questions for Arnaud
None. One remark for the main session, not a question: REQUIREMENTS.md line 179 itself says "It applies to the three age limits (installation, manufacture, solid state)" right after "nearing their end of life", and the coverage rows CHK-43 and CHK-45 call it "the end-of-life warning". D100 (c) reads "end of life" more narrowly. I applied D100 (c) as written.
