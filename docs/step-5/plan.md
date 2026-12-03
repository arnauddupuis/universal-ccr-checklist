# Step 5: development plan

This is the plan asked for in step 5 of [REQUIREMENTS.md](../../REQUIREMENTS.md), for Arnaud to validate in step 6. No application code exists yet, and none is written before he validates.

The plan says how the application is built, in which order, and what proves each part. It does not decide what the pre-configured checklists contain: that is decided with Arnaud, unit by unit, during development (see "Three gates").

## What Arnaud has to decide

1. **30 questions,** at the end of this file. They are the ones that change the data model, a safety rule, or the way step 7 runs.
2. **24 proposed defaults,** in a numbered table. They are about presentation and tooling. Each stands unless he refuses it by number.
3. **The Sidewinder merge,** row by row, in [sidewinder-merge-worksheet.md](sidewinder-merge-worksheet.md). Three of the 30 questions decide its shape first.
4. **The plan itself:** the technical choices, the milestones and the three gates.

## How this plan was made

- **Six research agents,** one per subject, on 2026-12-02. Their full results are in [research/](research/):

| Subject | File | What it gives |
|---|---|---|
| Requirements | [requirements-trace.md](research/requirements-trace.md) | REQUIREMENTS.md read line by line: 221 numbered requirements, 6 contradictions, 40 gaps |
| UI/UX | [uiux.md](research/uiux.md) | 220 findings with their sources, and the rules they imply |
| Import of paper sheets | [paper-import.md](research/paper-import.md) | Candidate engines, and a measurement on Arnaud's six sheets |
| Storage | [storage.md](research/storage.md) | Database, file format, immutability, numbers |
| Build and test | [build-test.md](research/build-test.md) | Project setup, languages, tests, release, several agents |
| Sidewinder | [sidewinder/](research/sidewinder/) | The KISS "Predive Checklist" transcribed, side by side with the Protec sheet |

- **Every technical statement has a source** in those files: the address of the page and a quote, or a command and its output. This plan points to them and does not repeat them.
- **No domain value is restated here.** Limits, durations and procedures are named by the number of their requirement (for example CELL-13), listed in [requirements-coverage.md](requirements-coverage.md).
- **The agents raised 144 questions.** [question-map.md](question-map.md) gives the destination of each one. A script checks that none is missing.
- **What was checked again on this machine by the main session:** that Flutter 3.50.1 deprecates `package:flutter/material.dart` in favour of `material_ui`, and that Android platform 37 is installed.
- **Limits.** Quotes in the import research came through a tool that summarises pages; the ones a decision rests on are re-read before that decision (milestone M1). Package versions are those of 2026-12-02.

## What the research changes

1. **The import of an unknown form is not proven.** On a desktop computer one engine read 28 of the 36 millivolt values of the six sheets, but only when our own code gave it one table cell at a time, and that code found the table with the help of the words printed on this form. The requirement is a form the application does not know (IMP-01). The plan makes this the first thing to measure on a device, with a fallback (gate 3).
2. **The standard number parser stores wrong values without an error.** With the usual Flutter library, "10.2" typed in German or Spanish becomes 102 ([uiux.md](research/uiux.md), finding F8.34). The application gets its own strict parser.
3. **Floating point numbers give wrong warnings.** A value exactly on a limit can be judged outside it ([storage.md](research/storage.md), section 8). Values are stored and compared as exact decimals.
4. **REQUIREMENTS.md contradicts itself in six places** ([requirements-trace.md](research/requirements-trace.md), section 2). Four need an answer from Arnaud and are among the questions: A1, A5, A10 and A30.
5. **The content of the pre-configured checklists is much less decided than their rules.** For the rEvo almost nothing is fixed: which document gives the steps, which variations ship, which battery each voltage is for. Section 5 of the requirements trace lists, per unit, what is fixed and what is not.
6. **The two Sidewinder documents overlap little.** 7 of the 29 KISS items share a subject with a Protec step, and the order of calibration differs. "Merge them" needs choices that only Arnaud can make.
7. **Toolchain.** Flutter 3.50 moved Material to a package (`material_ui`), which breaks translations unless the list of localisation delegates is written by hand. The notification plugin needs `compileSdk` 37. Both were reproduced in a sample build ([build-test.md](research/build-test.md), sections 2 and 3).

## Technical choices

Each line is a recommendation. Arnaud validates them with the plan.

| Subject | Choice | Why | Source |
|---|---|---|---|
| Framework | Flutter 3.50.1, Dart 3.14.0, as installed. Android only for now; a Linux target for tests that need no device. No `ios/` folder until the port starts. | One code base (PLAT-01). An iOS folder nobody can build here would go stale. | build-test 1, 8 |
| Android levels | `minSdk` 34, `targetSdk` 36, `compileSdk` 37 | PLAT-02, TEST-03; 37 is required by the notification plugin and changes neither the minimum nor the target. | build-test 1, 3 |
| UI toolkit | `material_ui` (Material 3), four themes: light and dark, each in normal and high contrast | `material.dart` is deprecated in this Flutter version. | uiux 8 |
| Architecture | The official Flutter guide: views, view models, repositories. The database is the state; screens listen to it. `provider` for wiring. | The state must survive a process kill at any moment (CHK-07). Reading it back from the database is the only state there is. | storage 6 |
| Database | One plain SQLite file, through `drift` on the SQLite library shipped with the application | Open data (DATA-07): any SQLite tool opens the file. Tests run without a device. | storage 1 |
| Saving | One transaction per field change, in the durable write mode | CHK-07 | storage 2 |
| Immutability | Completed runs are protected in the database itself: triggers refuse any update or delete, and each run stores a hash of its content and a frozen copy of the checklist and limits it was run with | CHK-14. A later edit of a checklist or of a cell-type level must not change what a past record shows. | storage 3 |
| Checklist format | Our own versioned JSON format, with a published JSON Schema. Texts carry one entry per language. Limits and durations are decimal strings with their kind and their source. | DATA-02, INT-04, BAK-04, PRE-23; section 6 of the step 3 report | storage 4 |
| Numbers | Exact decimals, stored as scaled integers. Our own parser: one separator, comma or point. | Findings 2 and 3 above | storage 8, uiux 8 |
| Languages | Flutter's `gen-l10n` with one file per language for the interface. Checklist texts are translated inside the checklist file. Our own date field for YYYY-MM-DD. | PLAT-13, PLAT-14. The Material date field refuses YYYY-MM-DD. | build-test 2 |
| Cell reminders | `flutter_local_notifications`, inexact, scheduled again each time the application starts. No background service. | CHK-19, offline (PLAT-07) | build-test 3 |
| Screen on | The window flag, only on the run screen | PLAT-10 | uiux 6 |
| Charts | `fl_chart` | STAT-01 to STAT-03 | storage 7 |
| Export | A copy of the database made by SQLite itself, sent through the share sheet or the system file picker. This already reaches Google Drive with no sign-in. | DATA-07; BAK-03 says Drive is not mandatory. See question A10. | storage 5 |
| Import engine | **Not chosen.** Two candidates are measured on a device first (gate 3). | Finding 1 above | paper-import 8 |
| Release | App bundle with Play App Signing; closed test started early | PLAT-03 | build-test 6 |

Every plugin must support iOS and sits behind an interface of ours, so that the port stays possible (PLAT-01; build-test 8).

## Data model

Names and relations. Each entity is traced to REQUIREMENTS.md in the "First sketch of the entities" of [storage.md](research/storage.md).

| Entity | What it is |
|---|---|
| Model | A type of rebreather. Has checklist definitions and, for some models, hardware options. |
| Unit | A rebreather the user owns: a model, its hardware options, its number of cells, its cells, its runs. |
| Cell type | Galvanic or solid state, with its editable rules: age, millivolts, linearity. |
| Cell | Its own identity, type, manufacture date, installation date, position in the order of the dive computer, and the date it was removed. |
| Checklist definition | Belongs to a model. Origin (shipped, created, imported), our version, the manufacturer's document and revision, kind (checklist or reminder), sections, steps, notes, texts per language. |
| Step | Label, text, answer type, mandatory or not, the hardware it needs, sub-steps, limits, a duration. |
| Answer type | Tick; number with a unit; choice; text; date; cell value; battery value; worksheet. |
| Limit | Low side, high side, warning level, and its source: printed on the form, the manufacturer's manual, or Arnaud. |
| Duration | Value, kind (minimum, maximum or default), and whether the diver may keep going. |
| Run | One use of a checklist on a unit: status (in progress, completed, aborted), date and time, diver, origin (run in the application, typed from paper, scanned), notes, the frozen copy of the definition, a hash. |
| Answer | Belongs to a run and to a step: ticked or not, a value, the cell or battery it is about. |
| Recorded warning | Belongs to an answer: the level, the limit applied, and where that limit came from. |

Three rules of the model matter for safety:

- **A value points to the cell, not to its position.** Cells are entered by position and are replaced over time. The run screen maps each position to the cell installed at the date of the run.
- **The date of a run can be in the past** (CHK-08). The age of a cell, and which cell was installed, are computed for that date.
- **No limit and no duration lives in the code.** They live in the cell types and in the checklist files. The code only knows how to compare (gate 2).

Still open in the model, with their question: whether a battery has an identity (A29), what a rEvo variation is (decided with the rEvo content sheet), and what a reminder is (A7).

## Milestones

Step 7 is cut in twelve milestones. Each ends with a gate that is a command or a recorded validation, not an opinion. [requirements-coverage.md](requirements-coverage.md) gives, for each of the 221 requirements, the milestone whose tests must prove it.

| | Milestone | What it delivers | Gate |
|---|---|---|---|
| M0 | Foundations | Project, `tools/check.sh`, themes, the five languages wired, exact decimals and the number parser, date field, agent setup | `tools/check.sh` passes. Parser and decimal tests cover every case found by the research (comma, point, a value exactly on a limit). |
| M1 | Import feasibility | A throwaway harness on a device, with the two candidate engines, scored on the six confirmed sheets | A number per engine, in a short report. Arnaud chooses the scope of the import from it (gate 3). |
| M2 | Data layer | Schema, checklist file format and its validator, repositories, immutability | Tests on an in-memory database. A test proves that a completed run cannot be changed or deleted by any path. |
| M3 | Rules | Limits with two sides and three levels, the most conservative of two limits, cell age rules, linearity, kinds of duration | Table-driven tests. Each expected result names the requirement it comes from. No domain value in the code (gate 2). |
| M4 | Running a checklist | Run screen, ticks, values, warnings in place, timers, the worksheet filled over several steps, save and restore, final confirmation, aborted outcome, history | Widget tests, the four accessibility checks of Flutter on every screen in every theme, and a device test that kills the application in the middle of a run and finds every value again. |
| M5 | Units, cells, settings | Settings, units, cells and their change, age warnings on the home screen, notification | Tests of each warning date, computed for a run in the past and for today. |
| M6 | Pre-configured content | One checklist file per list of each unit, built from a content sheet | Gate 1: Arnaud validates each content sheet line by line. A script checks that every shipped text is found in its source document. |
| M7 | Create and share | The creation wizard, export of a checklist, import with validation | A checklist made in the wizard is exported, imported and run. Malformed files are refused with a clear message. |
| M8 | Import of a paper sheet | Capture or pick a photo, locate, read, review, save | The scope chosen after M1. The six sheets are test data; the review screen shows the photo beside each value. |
| M9 | Statistics | Millivolts per cell over time, time since a cell was changed, battery values over time | Tests on a prepared history. |
| M10 | Export and backup | Export of the whole database; import that replaces everything, with its warning | Round trip on a device. |
| M11 | Release readiness | Disclaimer, licences, complete translations, full functional tests on Android 16 devices, coverage, Play internal track | `tools/check.sh` at 85% coverage (TEST-02), the device suite green on API 36 (TEST-03), and the report of step 8. |

Order and parallel work:

- M0 comes first, alone.
- M1 starts with M0 and runs beside everything else: it shares no code with the application.
- M2 then M3. M6 can start as soon as the file format of M2 exists, because it is content work with Arnaud.
- M4 and M5 after M3, in parallel.
- M7, M8, M9 and M10 after M4, in parallel.
- M11 last.

## Three gates

These three rules are the part of the plan that protects the diver.

### Gate 1: no checklist ships before Arnaud has validated its content

- **One content sheet per unit.** It lists every step of every list of the unit, in order, with its exact source (form and step number, or manual and page), its answer type, whether a value is mandatory, each limit with its level and its source, each duration with its kind, and what is a reminder.
- **Built from the transcriptions** of step 1 and from section 5 of the requirements trace, which already separates, for each unit, what is fixed, what is printed, what a source states and what is undecided.
- **Open choices are questions on the sheet,** not defaults. 50 of the agents' questions are of this kind ([question-map.md](question-map.md), destination "C").
- **Arnaud validates each sheet line by line.** The validation is recorded in the sheet. A unit without a validated sheet is not in the release.
- **Texts are checked by script** against the source document, as in step 1.
- **Sources that are missing today.** The three FX CCR steps of PRE-14 come from the iQsub manual, which is not in the repository: it is downloaded again from the address and fingerprint in the step 3 evidence and transcribed with the step 1 method. The KISS checklist was transcribed for this plan and a second, independent reading is run before the merge is used.
- **Order proposed:** Sidewinder first, since Arnaud dives it and it is the unit of the six sheets; then the units whose form is identical to the manufacturer's current one (O2ptima CM, Symbios, FX CCR, JJ); the rEvo last, because the most is undecided.

### Gate 2: no domain value in the code

- **Limits, levels and durations exist only in checklist files and cell types.** A script searches the application code for numeric literals next to units and fails the build on a match outside the test data.
- **The rules are tested with tables.** Each row gives an input, the expected warning and the number of the requirement that says so. A change of REQUIREMENTS.md changes a row, not the code.
- **Every recorded warning keeps its origin:** the limit that was applied and where it came from.

### Gate 3: the import is measured before it is built

- **What is known.** The measurement in [paper-import.md](research/paper-import.md), section 5, and its limits in section 5.7: a desktop computer, one hand, one form, settings tuned on the same photos.
- **M1 measures** two candidates on a device, in one throwaway harness: the PaddleOCR recognition model run with ONNX Runtime on cells we locate, and Google ML Kit Text Recognition. The harness also answers whether each runs without Google Play Services.
- **Arnaud then chooses the scope** among the options of section 7 of that file. The plan proposes this rule, for him to change (question A16): the import reads and pre-fills values only if at least 30 of the 36 millivolt values are read exactly on the device; below that, it locates the fields and shows each piece of the photo beside an empty field.
- **In every case** the review screen shows the photo beside each value, and nothing read from a photo is saved before the diver has reviewed it (IMP-03).
- **Unknown forms.** If reading a form the application does not know is out of reach, the import is limited to the forms it ships and says so. This narrows IMP-01 and needs Arnaud's agreement (A16).

## How step 7 is run

- **One script decides.** `tools/check.sh` runs the formatter, the analyser, the completeness of the translations, all tests and the coverage. Its exit code is the only meaning of "it passes", for an agent, for the main session and for Arnaud (build-test, recommendation 5).
- **Three levels of tests.** Unit and widget tests on this machine; integration tests on the Linux target; integration tests on Android 16 Genymotion Cloud devices, run by one agent that always stops the devices (build-test, recommendation 4).
- **Several agents, one worktree each.** An agent works in its own git worktree, runs `tools/check.sh` before it reports, and the main session merges. Whether an agent may commit on its own branch is question A28: today CLAUDE.md says that only the main session commits, and this plan does not change CLAUDE.md.
- **Reviews by fresh agents.** Each milestone is reviewed by an agent that did not write it. For M3 and M6 a second agent checks every domain value against REQUIREMENTS.md and the content sheets.
- **Nothing from memory,** as in the first steps: an agent that meets an unanswered domain question returns it in a list "Questions for Arnaud" and does not pick a default.
- **Devices.** Android 16 cloud devices for the functional tests; the local device when Google Play Services are needed. The local Genymotion Desktop licence was reported as ending on 2026-12-04 (A28).

## Corrections to REQUIREMENTS.md that wait for an answer

Found by the line by line reading ([requirements-trace.md](research/requirements-trace.md), section 2). Nothing is changed in REQUIREMENTS.md until Arnaud answers.

| | The two sentences | Question |
|---|---|---|
| C1 | No warning level above 75% (LIN-11), against the FX CCR's printed tolerance, which CELL-09 turns into a warning | A5 |
| C2 | 3 minutes when a checklist has no duration (FIELD-10), against the Sidewinder negative test stopped at 60 seconds (PRE-17b) | A1 |
| C3 | The pre-breathe is not described as a scrubber test (FIELD-13), against the text of JJ step 21, which ships | A30 |
| C4 | A completed checklist is never deleted (CHK-14), against an import that replaces everything (BAK-02) | A10 |
| C5 | "Open points: None", while the Sidewinder merge and the rEvo variations are undecided | Corrected with this plan: the open points now name them |
| C6 | "The 2 rEvo documents" (PRE-07d): there are three since the v0.6 card was added | rEvo content sheet |

## Proposed defaults

About presentation and tooling. Each stands unless Arnaud refuses it by number. The sources are in the research files; the question behind each one is in [question-map.md](question-map.md).

| | Default |
|---|---|
| P1 | A missing mandatory value blocks only the completion of the checklist, never the steps after it. |
| P2 | A scanned sheet under review is the one checklist in progress. |
| P3 | A run entered for a past date uses the cells that were installed at that date, and their age at that date. |
| P4 | The date and the time of a run are both editable until it is completed. |
| P5 | Millivolts, volts and bar accept up to two decimals and are stored exactly as typed. |
| P6 | When typing, a comma and a point are both accepted as the decimal mark. Numbers are shown with the mark of the phone's region. |
| P7 | Android's automatic backup stays on, configured explicitly. |
| P8 | A step is ticked with a large box at the edge of the row, not by touching anywhere on the row. |
| P9 | The run screen has a button that jumps to the next unticked step, and shows the progress as "12 / 31". |
| P10 | Sections cannot be folded. |
| P11 | A measurement field always starts empty. No plus and minus buttons. |
| P12 | No delay between ticks; only a protection against a double tap on the same row. |
| P13 | A checklist reopens where it was left, with a line saying when it was last changed. Earlier ticks are never treated as stale. |
| P14 | The big button shows the question of CHK-10; a second touch completes. No press-and-hold, no delay. |
| P15 | The confirmation lists the steps left unticked and the recorded warnings above the question. Its buttons are named after the outcome ("Mark as completed", "Aborted / Do not dive"). |
| P16 | A pre-configured checklist keeps the lines and the order of its source document. A line is split or moved only by a decision of Arnaud on the content sheet. |
| P17 | Look: the theme follows the phone; forcing full brightness is a setting, off at first; one fixed palette on every phone; contrast of at least 4.5:1 everywhere and 7:1 on the run screen; text follows the phone's size up to 200%, the worksheet scrolling sideways if needed. |
| P18 | One field test by Arnaud before release, with wet hands and in full sun, to confirm the sizes proposed by the research (64 dp controls on the run screen, a final button 120 dp high). |
| P19 | Timers: display and vibration at the end, no sound; the end of a timer does not tick the step; a running timer stays visible while scrolling; "keep going" counts up; no alert when the application is in the background, in the first version. |
| P20 | Charts: one line per cell, at most four lines per chart (five cells give two charts with the same scale); the axis follows the data; the levels of the cell type are drawn; the battery chart is in the unit recorded; no statistic on the time a checklist took. |
| P21 | The 85% coverage is measured on unit and widget tests; generated code is excluded. |
| P22 | The APK on GitHub is the one signed by Play, so that a diver can change channel without losing the history. |
| P23 | No size limit for the application; recognition models of up to about 30 MB are accepted. |
| P24 | On the review screen of an import, an uncertain reading is left empty beside its piece of the photo; it is not pre-filled. |

## Not in the first version

Already decided: post-dive checklists (PRE-21), pre-entry checklists to run (FIELD-21), a formula editor (LIN-16), iOS (INT-01). Proposed by this plan: the Google Drive API (A10) and timer alerts in the background (P19).

## Risks

| Risk | What the plan does |
|---|---|
| The import does not read handwriting well enough on a phone | Measured first (M1); a fallback is defined before any import code is written |
| A wrong limit or a wrong step ships | Gates 1 and 2; texts checked against their source by script; a second agent checks every domain value |
| Translations of safety steps are wrong | Question A23. Halcyon's own translations differ from its English checklist at a calibration step (step 3 report, question 19). |
| The content sheets take longer than the code | M6 starts as soon as the file format exists; units ship only when validated, so a late unit does not block the others |
| The rights do not cover the manufacturers' manuals | Question A24, before the KISS and iQsub texts are used |
| Play's closed test delays the release | Started as soon as a build exists (A27) |
| A package changes or is abandoned | Every plugin behind an interface of ours; versions pinned in M0 |

## Questions for Arnaud

Numbered A1 to A30, with lettered parts. Each can be answered alone. "I don't know" is a valid answer: the point stays open and the plan says what waits for it.

**Rules for every unit**

- **A1. Timers.** Two readings are waiting for your word. (a) The 3 minute default for the negative and positive checks applies only when neither the checklist nor the manufacturer's manual gives a duration: yes or no? (b) "Keep going" is not offered where a duration is a maximum: yes or no?
- **A2. Unticked steps.** (a) Can a checklist be completed with steps left unticked, other than the pre-breathe? (b) If no: is completion refused until every step is ticked?
- **A3. Failed step.** Every step is a tick. How does the diver record that a step failed, for example a negative test that does not hold: by leaving it unticked, or with a "failed" mark that is recorded?
- **A4. Limits that are not about cells.** REQUIREMENTS.md says, in the section on cells, that a value outside a printed range is a warning (orange). (a) Does this also apply to battery voltages, intermediate pressures and PO2? (b) For the intermediate pressures of the JJ and the FX CCR, where the manuals say "It is prohibited to dive", is it orange or red?
- **A5. Values exactly on a limit, and the FX CCR tolerance.** (a) The FX CCR form says the reading in oxygen "should be +/- 2mV" of the expected value. On the FX CCR, does a reading outside that tolerance raise a warning, or nothing? Your rule today is "no warning level above 75%". For reference, every reading on your own sheets is more than 2 mV below the expected value. (b) Is a value exactly on a tolerance accepted? (c) Is "below 75%" judged on the value shown with two decimals, or on the exact value?
- **A6. Millivolts where the paper has no blank.** The JJ and Symbios checklists have no millivolt step, and the O2ptima Survival Checklist only says "check mV readings". Without values these units have no cell statistics. (a) Do we add millivolt fields in air and in oxygen to these checklists? (b) Where both readings exist, do we compute the linearity?
- **A7. Reminders.** (a) Is a reminder list text only, or does it have ticks? (b) When is it shown: after the checklist is completed, or at any time from the unit? (c) Is anything recorded? (d) Does a reminder offer a timer? The rEvo pre-breathe is only in the pre-jump check, which is a reminder.

**Records**

- **A8. "Aborted / Do not dive".** (a) Can the diver abort at any moment, or only at the end? (b) Is an aborted checklist kept in the history and immutable, like a completed one?
- **A9. Checklist in progress.** When one is in progress and the diver wants to start another, must the first be completed or aborted, or can it be thrown away with no trace?
- **A10. Google Drive.** (a) The plan proposes, for the first version, an export file sent through the share sheet (which reaches Drive) and no Drive sign-in: yes or no? (b) An import replaces everything, completed checklists included: is it the one accepted exception to "neither modified nor deleted"?
- **A11. Changing cells.** (a) Are cells changed one by one in the application, or all at once? (b) When the manufacture date of a cell is not known, is the warning from the manufacture date simply skipped? (c) Can a cell change position, or move to another unit, during its life?
- **A12. "Nearing end of life".** (a) How long before the limit should the warning start? (b) Does it apply to the three age limits (installation, manufacture, solid state)? (c) Is the notification sent once, or repeated until the cell is changed?
- **A13. Solid state sensors.** (a) Past its age limit: a warning, like a galvanic cell? (b) Is there any millivolt or linearity rule for them, or the age only?
- **A14. Imperial.** (a) What does the setting change: pressures in psi, depths in feet? (b) Are limits printed in bar converted and shown in psi?
- **A15. Editing a shipped checklist.** (a) Can the user edit a pre-configured checklist and its limits, or only copy it? (b) If edited or copied, are the checklist and its records marked as modified from the original?
- **A29. Batteries.** Does a battery need an identity and a replacement date, like a cell, or is a series of voltages per battery of the unit enough?

**Import of a paper sheet**

- **A16. Scope.** (a) If reading a form the application does not know proves out of reach, is it acceptable that the import only works on the forms it ships? (b) Do you agree with the rule of gate 3 (read and pre-fill only at 30 of 36 or better on a device, otherwise locate and let the diver type), or do you want another figure?
- **A17. Google.** (a) Is an import that needs Google Play Services acceptable, or must it work on a phone without them? (b) ML Kit sends usage metrics to Google although the images stay on the phone: acceptable for an application described as offline first?
- **A18. Test material.** All 84 boxes of your six sheets are ticked, so telling a ticked box from an empty one cannot be tested. (a) Can you provide photos of sheets with some boxes left empty? (b) Can you fill by hand, as test material, a printed copy of another checklist, and one sheet with a comma as decimal mark?
- **A19. Photo.** Taken inside the application, picked from the gallery, or both?

**Sidewinder merge** (then the worksheet)

- **A20. Shape.** The Protec sheet is one list of 14 steps, mostly assembly. The KISS checklist is two sheets: 17 items "prior to suiting up" and 12 items on the assembled unit. One merged list, or several checklists, and which ones?
- **A21. Order.** (a) When the two documents order things differently, which one leads: Protec, KISS, or an order you give? (b) Protec reads the millivolts in air first, then flushes with oxygen and calibrates. KISS: "I’ve calibrated the sensors in oxygen. I have verified the sensor readings in air." Which order?
- **A22. Words.** (a) Protec writes instructions, KISS writes statements in the first person: which style? (b) The KISS text is written for all KISS units (it says "BOV/DSV" and "counterlung's" in the plural): do we adapt it to the Sidewinder or keep it as printed?

**Content and rights**

- **A23. Translations.** (a) Are all pre-configured checklists translated into French, Spanish, German and Polish for the first version? (b) Who checks the translated safety steps in the languages you do not read?
- **A24. Rights.** Do the rights to ship also cover text taken from the KISS manual (merged Sidewinder checklist) and from the iQsub manual (three FX CCR steps)? The KISS manual prints no reuse statement.
- **A30. JJ step 21.** It says to breathe "in order to check that the soda lime is functioning correctly". Your rule is that the application does not describe the pre-breathe as a scrubber test. Do we keep the manufacturer's sentence, or cut that part?

**Project and tools**

- **A25. Media injection.** It is documented as a widget only. (a) Is there a way to inject an image as the back camera from a script, on Cloud and on Desktop? (b) If not, is one manual step in the import tests acceptable?
- **A26. Identity.** (a) The application ID (permanent after the first Play upload): which reverse domain and which name? (b) The name under the icon? (c) Who is the copyright owner in the Apache notices?
- **A27. Play.** (a) Do you have a developer account, personal or organisation? A personal account created after 2023-11-13 needs 12 testers for 14 days before production, per the page quoted in the research. (b) Where will the privacy policy be hosted?
- **A28. Tools.** (a) `gmsaas` and Flutter use two different Android SDKs and `adb` versions: will you point `gmsaas` to `/home/arnaud/Android/Sdk`? (b) `gmtool license info` says the Desktop licence ends on 2026-12-04: will it be renewed? (c) May an agent commit on its own worktree branch, the main session alone merging into `main`? CLAUDE.md says today that only the main session commits. (d) May we commit a `.genymotion.json` that allows 10 cloud devices? The skill stops at 5 by default.
