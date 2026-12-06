# Step 5: development plan

This is the plan asked for in step 5 of [REQUIREMENTS.md](../../REQUIREMENTS.md). **Arnaud validated it on 2026-12-04** (step 6), with its proposed defaults. No application code existed at that date.

The plan says how the application is built, in which order, and what proves each part. It does not decide what the pre-configured checklists contain: that is decided with Arnaud, unit by unit, during development (see "Three gates").

## What Arnaud decided

State on 2026-12-04.

1. **The plan is validated:** the technical choices, the milestones and the three gates. His words: "The defaults stand and I validate the plan."
2. **The 37 questions and their follow-ups are all answered:** see "Answers from Arnaud".
3. **The proposed defaults P1 to P31 stand.** He amended one, P19: he also wants a version signed with a private key of ours.

Still his during step 7: each content sheet, line by line (gate 1); the limits and the scope of the import after its measurement (gate 3); and the disclaimer. The two signed versions share one signature (agreed on 2026-12-05).

## How this plan was made

- **Six research agents,** one per subject, on 2026-12-02. Their full results are in [research/](research/):

| Subject | File | What it gives |
|---|---|---|
| Requirements | [requirements-trace.md](research/requirements-trace.md) | REQUIREMENTS.md read line by line: 221 numbered requirements, 6 contradictions, 40 gaps |
| UI/UX | [uiux.md](research/uiux.md) | 220 findings with their sources, and the rules they imply |
| Import of paper sheets | [paper-import.md](research/paper-import.md) | Candidate engines, and a measurement on Arnaud's six sheets |
| Storage | [storage.md](research/storage.md) | Database, file format, immutability, numbers |
| Build and test | [build-test.md](research/build-test.md) | Project setup, languages, tests, release, several agents |
| Sidewinder | [sidewinder/](research/sidewinder/) | The KISS "Predive Checklist" transcribed twice, and laid side by side with the Protec sheet |

- **Every technical statement has a source** in those files: the address of the page and a quote, or a command and its output. This plan points to them and does not repeat them.
- **Domain values are not restated here,** except inside a question, where the source is named. Limits, durations and procedures are named by the number of their requirement (for example CELL-13), listed in [requirements-coverage.md](requirements-coverage.md).
- **The agents raised 144 questions.** [question-map.md](question-map.md) gives the destination of each one. A script checks that none is missing.
- **Three review agents** then read the plan against REQUIREMENTS.md: one for the coverage of the requirements, one for domain claims, one for feasibility and order. This version includes their corrections; the section "Review" at the end says what they found.
- **Checked again on this machine by the main session:** that Flutter 3.50.1 deprecates `package:flutter/material.dart` in favour of `material_ui`, and that Android platform 37 is installed.
- **Limits.** Quotes in the import research came through a tool that summarises pages; the ones a decision rests on are re-read before that decision (milestone M1). Package versions are those of 2026-12-02.

## What the research changes

1. **The import of an unknown form is not proven.** On a desktop computer one engine read 28 of the 36 millivolt values of the six sheets, but only when our own code gave it one table cell at a time, and that code found the table with the help of the words printed on this form. The requirement is a form the application does not know (IMP-01). The plan measures this on a device before any import code is written (gate 3).
2. **The standard number parser stores wrong values without an error.** With the usual Flutter library, "10.2" typed in German or Spanish becomes 102 ([uiux.md](research/uiux.md), finding F8.34). The application gets its own strict parser.
3. **Floating point numbers give wrong warnings.** A value exactly on a limit can be judged outside it ([storage.md](research/storage.md), section 8). Values are stored and compared exactly.
4. **REQUIREMENTS.md contradicts itself in six places** ([requirements-trace.md](research/requirements-trace.md), section 2). They are listed below with the question that settles each.
5. **The content of the pre-configured checklists is much less decided than their rules.** For the rEvo almost nothing is fixed: which document gives the steps, which variations ship, which battery each voltage is for. Section 5 of the requirements trace lists, per unit, what is fixed and what is not.
6. **The two Sidewinder documents overlap little.** 7 of the 29 KISS items share a subject with a Protec step, and the order of calibration differs. Merging them needs choices that only Arnaud can make.
7. **Toolchain.** Flutter 3.50 moved Material to a package (`material_ui`), which breaks translations unless the list of localisation delegates is written by hand. The notification plugin needs `compileSdk` 37. Both were reproduced in a sample build ([build-test.md](research/build-test.md), sections 2 and 3).

## Technical choices

Each line was a recommendation. Arnaud validated them with the plan.

| Subject | Choice | Why | Source |
|---|---|---|---|
| Framework | Flutter 3.50.1, Dart 3.14.0, as installed. Android only for now; a Linux target for tests that need no device. No `ios/` folder until the port starts. | One code base (PLAT-01). An iOS folder nobody can build here would go stale. | build-test 1, 8 |
| Android levels | `minSdk` 34, `targetSdk` 36, `compileSdk` 37 | PLAT-02, TEST-03; 37 is required by the notification plugin and changes neither the minimum nor the target. | build-test 1, 3 |
| UI toolkit | `material_ui` (Material 3), four themes: light and dark, each in normal and high contrast | `material.dart` is deprecated in this Flutter version. The chart package was checked under it by the feasibility review. | uiux 8 |
| Architecture | The official Flutter guide: views, view models, repositories. The database is the state; screens listen to it. `provider` for wiring. | The state must survive a process kill at any moment (CHK-07). Reading it back from the database is the only state there is. | storage 6 |
| Database | One plain SQLite file, through `drift` on the SQLite library shipped with the application | Open data (DATA-07): any SQLite tool opens the file. Tests run without a device. | storage 1 |
| Saving | One transaction per field change, in the durable write mode. A typed value is saved while it is typed, not only when the field is left. | CHK-07. The cost of a durable write per change on a phone is not measured yet: it is measured in M2. | storage 2 |
| Immutability | Completed and aborted runs are protected in the database itself: triggers refuse any update or delete, and each run stores a hash of its content and a frozen copy of the checklist and limits it was run with | CHK-14. A later edit of a checklist or of a cell-type level must not change what a past record shows. | storage 3 |
| Checklist format | Our own versioned JSON format, with a published JSON Schema. Texts carry one entry per language. Limits and durations are decimal strings with their kind and their source. | DATA-02, INT-04, BAK-04, PRE-23; section 6 of the step 3 report | storage 4 |
| Numbers | Typed values are exact decimals, stored as scaled integers. Our own parser: one separator, comma or point. A computed value such as the linearity is not stored as a rounded number: the two readings are stored. One exception, decided by Arnaud (A6): the 75% limit is judged on the percentage as it is shown, with two decimals, cut and not rounded. | Findings 2 and 3 above | storage 8, uiux 8 |
| Languages | Flutter's `gen-l10n` with one file per language for the interface. Checklist texts are translated inside the checklist file. Our own date field for YYYY-MM-DD. | PLAT-13, PLAT-14. The Material date field refuses YYYY-MM-DD. | build-test 2 |
| Cell reminders | `flutter_local_notifications`, inexact, scheduled again each time the application starts and after the phone restarts (the plugin's boot receiver, declared by the application). No background service. | CHK-19, offline (PLAT-07). Android cancels alarms when the phone shuts down. | build-test 3 |
| Timer alerts | When a timer ends, the application shows it, vibrates and plays a sound, each of them a setting. To alert when the application is in the background or the phone is locked, the end of the timer is an exact alarm. On Android 14 and later the diver grants that permission in a system screen; when it is refused, the timer itself says that it cannot alert in the background. | Arnaud's answer A9. An inexact alarm can be an hour late; a foreground service is reviewed by Google Play. Not built or measured yet: the first task of M6 is a small test of this on a device. | uiux 6 (R6.11) |
| Screen on | The window flag, only on the run screen | PLAT-10 | uiux 6 |
| Charts | `fl_chart` | STAT-01 to STAT-03 | storage 7 |
| Export | A copy of the database made by SQLite itself, sent through the share sheet or the system file picker. This already reaches Google Drive with no sign-in. | DATA-07; BAK-03 says Drive is not mandatory. Agreed by Arnaud (A14). | storage 5 |
| Import engine | **Not chosen.** Two candidates are measured on a device first (gate 3). | Finding 1 above | paper-import 8 |
| Release | App bundle with Play App Signing; closed test started early; an APK signed with a key of ours for installs outside Play (P19 as amended) | PLAT-03 | build-test 6 |

Every plugin must support iOS and sits behind an interface of ours, so that the port stays possible (PLAT-01; build-test 8).

## Data model

Names and relations. Each entity is traced to REQUIREMENTS.md in the "First sketch of the entities" of [storage.md](research/storage.md).

| Entity | What it is |
|---|---|
| Model | A type of rebreather. Has checklist definitions, the numbers of cells it allows and, for some models, hardware options. |
| Unit | A rebreather the user owns: a model, its hardware options, its number of cells, its cells, its runs. |
| Cell type | Galvanic or solid state, with its rules: age, millivolts, linearity. Each level remembers whether it is the shipped value or was edited by the user. |
| Cell | Its own identity, type, manufacture date (a month, with or without a day), installation date, position in the order of the dive computer, and the date it was removed. A cell does not move to another position or unit in the first version (A15). |
| Battery | Not an entity: a name on the unit, and the series of values recorded for it (A18). |
| Checklist definition | Belongs to a model. Origin (shipped, created, imported), a mark when the user altered a shipped one (A20), our version, the manufacturer's document and revision, kind (checklist or reminder), sections, steps, notes, texts per language. A reminder is text only: it is never run and nothing is recorded for it (A8). |
| Step | Label, text, answer type, the hardware it needs, sub-steps, limits, a duration. Two separate flags: the step is optional or not, and its value is required or not (A2, A4). |
| Answer type | Tick; number with a unit; choice; text; date; cell value; battery value; worksheet. |
| Limit | Low side, high side, warning level, and its source: printed on the form, the manufacturer's manual, Arnaud, or edited by the user. |
| Rule between two answers | A comparison of two recorded values of the same run, for the FX CCR leak test (PRE-13b). A limit with a low and a high side cannot express it. |
| Duration | Value, kind (a minimum or a maximum), whether it comes from the source document or is the application's default, and whether the diver may keep going. A maximum never offers it (A1). |
| Run | One use of a checklist on a unit: status (in progress, completed, aborted), an optional reason when aborted (A10), date and time, diver, origin (run in the application, typed from paper, scanned), notes, location and buddy, the frozen copy of the definition, a hash. A cancelled checklist is not recorded (A11). |
| Answer | Belongs to a run and to a step: one of four states (not answered, passed, failed, skipped), a value, the cell or battery it is about, and for a timed step the instant its timer started and the time the test was really held (A2, A3, A9). |
| Recorded warning | Belongs to an answer: the level, the limit applied, and where that limit came from. |

Rules of the model that matter for safety:

- **A value points to the cell, not to its position.** Cells are entered by position and are replaced over time. The run screen maps each position to the cell installed at the date of the run.
- **The number of cells belongs to the unit.** The model says which numbers are allowed (CELL-04, CELL-05a); the worksheet and the millivolt steps take the number from the unit.
- **No limit and no duration lives in the code** (gate 2).
- **Where a checklist or a level comes from is never taken from a file.** A checklist read from an imported file is always marked "imported", whatever the file says. The shipped checklists and the shipped cell-type levels always come from the installed application: an import of a database or a restore of a backup brings back runs, units, cells, the user's own checklists and the user's edits, and never an old copy of a shipped limit.
- **A run says which limits judged it.** When a level was edited by the user, the recorded warning says so.

Rules that come from Arnaud's answers:

- **A step that is not optional must be answered** before the checklist can be completed, and cannot be skipped. A required value must be filled. A failed step is a warning if the step is optional and a critical warning if it is mandatory (A2 to A4); "mandatory" means "not optional" (A3). An optional step left unanswered at completion, the pre-breathe included, is recorded as skipped (A2).
- **A run in the past** takes the cells that were installed at its date; if none is recorded, the cells are created on demand (A13).
- **rEvo.** The first version ships the default variation, with 5 cells (A28). Arnaud listed seven things that distinguish rEvo units; which of them change a checklist, and which steps each one switches, are questions of the rEvo content sheet.

Solid state sensors: Arnaud's own millivolt levels for galvanic cells do not apply to them; a millivolt range printed by the model's documentation does; the age limit and the 75% linearity limit always do (A17).

## Milestones

Step 7 is cut in thirteen milestones and one stream of content work. Each milestone ends with a gate that is a command or a recorded validation. [requirements-coverage.md](requirements-coverage.md) gives, for each of the 221 requirements, the milestone whose tests must prove it.

| | Milestone | What it delivers | Gate |
|---|---|---|---|
| MC | Content | The content sheets of gate 1: one per unit, one for the cell types, one for the texts the application writes itself (disclaimer, warnings, the two closing lines); the checklist files generated from them; the translations | Gate 1 |
| M0 | Foundations and shell | A new line by line reading of REQUIREMENTS.md as it stands then, and the coverage table regenerated from it; project, `tools/check.sh`, the coverage rule and its exclusions, themes, the five languages wired, exact decimals and the number parser, date field, navigation and an empty home screen, error handling and a local log, the disclaimer shown at start with its "Accept" button and its "do not show anymore" box (A33), the agent setup | `tools/check.sh` exits 0. Parser and decimal tests cover every case found by the research (comma, point, a value exactly on a limit). |
| M1 | Import measurement | A throwaway harness on a device, with the two candidate engines, scored on the confirmed sheets; at its end, a build that Arnaud tests on a real phone (A24 b) | A report with the numbers of gate 3. No application code depends on it. |
| M2 | Data layer | Schema, migrations, checklist file format and its validator, the seeding of shipped definitions, repositories, immutability | Tests on a file database. A test lists every run table and fails if one has no trigger. A migration test upgrades a database holding completed and aborted runs and checks every hash. The format encodes every draft content sheet that exists. Durable saving is timed on a device. |
| M3 | Rules and shipped cell types | Limits with two sides and three levels, the most conservative of two limits, the rule between two answers, cell age rules, linearity, kinds of duration; the shipped cell-type file | Table-driven tests where each row names its requirement. A test asserts each shipped level against its requirement (CELL-11b to CELL-18) and the default of FIELD-10. The mechanical checks of gate 2. |
| M4 | Units, cells, settings | Settings (name, units, default unit, theme, measurement system, language), creating a unit with its number of cells and its hardware options, cells changed one by one, the cell-type editor, the age warnings on the home screen (an info one month before each of the three limits, a warning at the limit, an info for a missing manufacture date), one notification per cell and per limit, when the month before the limit starts (A16) | Tests of each warning date, for today and for a run in the past. A device test asserts that the notification is pending after the application starts and after a restart of the device. |
| M5 | Running a checklist | Start for a unit, pre-filled header with editable date and time, the scrollable list, the four states of a step (Pass in one touch, Fail and Skip behind a second control), values with mandatory rules, warnings in place, sub-steps, printed notes, free notes, location and buddy, hardware-dependent steps, the cell-age warning shown during the checklist (CHK-19), the screen kept on, saving and restoring | Widget tests. Contrast and target-size tests with the values of P14 and P15, not Flutter's defaults. A device test types a value without leaving the field, stops the application with `adb`, starts it again and finds the value. |
| M6 | Timers and worksheet | Timers of each kind of duration, their end (display, vibration, sound, alert in the background), the time held, the pre-breathe, the worksheet filled over several steps with its result and its warning texts | Tests with a controlled clock: a minimum, a maximum that stops, a duration with "keep going", and the two defaults of A1. A device test puts the application in the background and finds the alert at the end of the timer. Worksheet results compared with the confirmed readings of step 2. |
| M7 | Completion, history, reminders | One checklist at a time, the final confirmation, the critical-warning variant, aborting at any moment with a second confirmation and an optional reason, cancelling, the two closing lines after a completion only, the offer to redo the positive check after a long pause, the list of past checklists and their read-only view, the "About" tab, reminders as text with a general timer | Widget and device tests of each outcome. A test proves that no screen offers a change of a completed or aborted run. |
| M8 | Create and share | The creation wizard, export of a checklist, import of a checklist file | A checklist made in the wizard is exported, imported and run, in one test. A set of malformed files is refused, each with its message. An imported file that claims to be shipped is marked imported. |
| M9 | Import of a paper sheet | Capture or pick a photo, locate, read, review, save | The scope and the pass figures chosen by Arnaud after M1 (gate 3), as a scored test on the confirmed sheets. One camera test with media injection (TEST-04). |
| M10 | Statistics | Values per cell over time, time since a cell was changed, battery values over time, and possibly a filter that leaves out aborted checklists (Arnaud: "maybe", A10) | Tests on a prepared history. |
| M11 | Export, backup, upgrades | Export of the whole database; import that replaces everything, with its warning; restore from a file of an older schema; installing a new version of a shipped checklist | One device test exports, wipes, imports and compares every run with its hash. A second imports a prepared export of an older schema and runs the hash checks of M2. A third asserts that the shipped limits after an import equal those of the installed application. The system file picker itself is outside what a Flutter test can drive: that one screen is checked by hand. |
| M12 | Release readiness | Licences, complete and validated translations, the full device suite, the Play closed test (12 testers for 14 days is assumed, A32) | `tools/check.sh` at 85% coverage (TEST-02); the device suite green on API 36 (TEST-03) and once on API 34 (PLAT-02); the report of step 8. |

Order:

- **M0 first.** MC and M1 start with it and run beside everything else.
- **M2, then M3.** The file format of M2 is not frozen before the content sheets of every unit exist at least as drafts.
- **M4 before M5.** A run needs a unit, its cells and the diver's name.
- **M5, then M6 and M7 in parallel.**
- **M8, M9, M10 and M11 after M7, in parallel.**
- **M12 last.**

## What still waits for an answer

Nothing blocks the start of step 7: every question is answered, the defaults stand and the plan is validated. The signing key is decided too (P19): one signature for both versions.

## Three gates

These three rules are the part of the plan that protects the diver.

### Gate 1: nothing a diver reads is in the public release before Arnaud has validated it

- **One content sheet per unit.** It lists every step of every list of the unit, in order, with its exact source (form and step number, or manual and page), its answer type, whether the tick and the value are required, each limit with its level and its source, each duration with its kind, and what is a reminder.
- **Two more sheets.** One for the cell types and their shipped levels. One for the texts the application writes itself and that have no source document: the disclaimer, the warning on the linearity worksheet, the warning on re-used absorbent, the final question, the two closing lines.
- **Built from the transcriptions** of step 1 and from section 5 of the requirements trace, which already separates, for each unit, what is fixed, what is printed, what a source states and what is undecided. The rules for writing them are those of REQUIREMENTS.md (FIELD-13, FIELD-24 to FIELD-29). FIELD-13 is about the application's own words: a manufacturer's sentence is kept as printed (A31).
- **Open choices are questions on the sheet,** not defaults. 49 of the agents' questions are of this kind ([question-map.md](question-map.md), destination "C").
- **Arnaud validates each sheet line by line.** The validation is recorded in the sheet with its date.
- **The shipped file is generated from the validated sheet by a script,** never written by hand. The fingerprint of each sheet is recorded when Arnaud validates it, and `tools/check.sh` fails if a sheet changed after its validation or if a shipped file does not match its sheet.
- **Texts are checked against their source by script,** as in step 1. Where a text must differ from its source (a corrected spelling, a field added by PRE-06, an adapted word), the difference is listed on the sheet and validated with it.
- **Translations.** A checklist is offered in a language only once its translation has been validated. Arnaud validates English and French. Spanish, German and Polish are reviewed by independent agents (A29). How is not his decision but a proposal of this plan: one agent translates; a second, which has not seen the English, translates back; a third compares the result with the English and lists every difference of meaning; the differences are settled before the translation is accepted. In those three languages the application says that the translation was not checked by a human diver. For every language a script checks that each number and each unit of a translated step equals the English one. Until a translation is validated, the checklist is shown in English.
- **A unit without a validated sheet is not in the public release,** and the first version may ship with fewer than six units (A32). Builds for the testers carry every unit, validated or not, to collect feedback; a unit that is not validated yet shows a visible notice that it is a draft and must not be used for a dive (A32).
- **Sources that are missing today.** The three FX CCR steps of PRE-14 come from the iQsub manual, which is not in the repository: it is downloaded again from the address and fingerprint in the step 3 evidence, and transcribed with the step 1 method.
- **The Sidewinder sheet** is drafted from Arnaud's rules (A25 to A27): one list; the KISS order, with the Protec assembly steps between the two KISS sheets; the Protec order for the gases; the Protec style; the Protec words when both documents have the step; the KISS text adapted to the Sidewinder if it is cheap. For a KISS item that has no Protec counterpart, the plan proposes new wording in the Protec style, marked as new on the sheet for him to accept or change. [sidewinder-merge-worksheet.md](sidewinder-merge-worksheet.md) is its starting point.
- **Order proposed:** the Sidewinder first, since Arnaud dives it and it is the unit of the six sheets; then the O2ptima CM and the Symbios, whose forms are identical to what their makers publish today (step 3 report, section 5); then the FX CCR and the JJ; the rEvo last, because the most is undecided.

### Gate 2: no domain value in the code

- **Limits, levels, durations and formulas' constants exist only in data files:** the checklist files, the cell-type file, and the definition of the worksheet. All three are generated from validated sheets (gate 1).
- **Three mechanical checks,** run by `tools/check.sh`:
  - a lint that forbids numeric literals in the folder that holds the rules;
  - a test that changes one value in a data file and expects the warning to move with it;
  - a test that asserts each shipped value against the requirement that gives it.
- **The rules are tested with tables.** Each row gives an input, the expected warning and the number of the requirement that says so. A change of REQUIREMENTS.md changes a row, not the code.
- **Every recorded warning keeps its origin:** the limit that was applied and where it came from.

### Gate 3: the import is measured before it is built

- **What is known.** The measurement in [paper-import.md](research/paper-import.md), section 5, and its limits in sections 5.5 and 5.7: a desktop computer, one hand, one form, settings tuned on the same photos, and 36 values, which is too few to tell 28 from 32.
- **M1 measures** two candidates on a device, in one throwaway harness: the PaddleOCR recognition model run with ONNX Runtime, and Google ML Kit Text Recognition. The whole photo goes in and values come out, with the settings frozen beforehand, so that finding the fields is measured too.
- **What M1 reports, per candidate:** values read exactly; values read wrong but plausible; values left empty; ticked and empty boxes told apart; dates; whether it runs without Google Play Services; time per sheet. On the six sheets and on the new test sheets of question A23, which include another form.
- **No pass figure is proposed here.** After M1, Arnaud sets two limits: how many wrong values shown as read he accepts, and how many empty fields. He then chooses the scope among the options of section 7 of that file, from "read and pre-fill" down to "locate the fields and let the diver type".
- **In every case** the review screen shows the piece of the photo beside each value, and nothing read from a photo is saved before the diver has reviewed it (IMP-03).
- **Unknown forms.** If reading a form the application does not know is out of reach, the import is limited to the forms it ships and says so. This narrows IMP-01; Arnaud agreed to it for that case (A21). IMP-01 itself is unchanged until the measurement says so.
- **Already decided by Arnaud:** a false value is worse than an empty field (A21), from which the plan proposes that a reading that is not sure is left empty; an import that needs Google Play Services is acceptable, and so are ML Kit's usage metrics (A22); the photo is taken in the application or picked from the gallery (A24).
- **Test material.** The two photos added on 2026-12-04 give the first sheet with an empty box, the first sheet of another form, and decimals written with a comma. They are read twice and confirmed by Arnaud at the start of M1, as in step 2.

## Upgrades

Testers will hold real histories as soon as the closed test starts. From M2 on:

- **Every change of the schema is a migration with a test** that upgrades a database holding completed and aborted runs, recreates the triggers and checks every hash.
- **A new version of a shipped checklist** is installed beside the old one. Past runs keep their frozen copy. P26 proposes what happens to a run in progress.
- **A file from an older version** (export or backup) is migrated on import, then checked the same way.
- **How an import replaces everything.** The whole database file is replaced, after it was checked; no row of a completed or aborted run is ever deleted by a statement, so the triggers need no bypass (storage 3, point 1). At the next start the application writes its own shipped checklists and shipped cell-type levels over those of the file. The user's edits of levels are kept, as edits. Arnaud accepted this as the one exception to immutability (A14).
- **A build never goes to a tester without the disclaimer,** which is why it is in M0.

## How step 7 is run

- **One script decides.** `tools/check.sh` regenerates the generated files, then runs the formatter, the analyser, the completeness of the translations, the checks of gates 1 and 2, all tests and the coverage. Its exit code is the only meaning of "it passes", for an agent, for the main session and for Arnaud (build-test, recommendation 5).
- **Three levels of tests.** Unit and widget tests on this machine; integration tests on the Linux target; integration tests on Android 16 Genymotion Cloud devices, run by one agent that always stops the devices (build-test, recommendation 4).
- **Several agents, one worktree each,** started from the local `main`. An agent runs `tools/check.sh` before it reports, and the main session merges.
- **One owner for each shared file.** The dependency files, the translation files, the database schema, the navigation and the content sheets each have one agent that may change them at a time; the others ask. Generated files are not committed. Only one Android build runs at a time.
- **Commits.** An agent commits only on the branch of its own worktree; the main session alone commits on `main` and merges into it. Arnaud agreed to this and to the sentence that replaces the present rule of CLAUDE.md (A37); CLAUDE.md is changed at the start of M0, with the `.genymotion.json` that allows 10 cloud devices.
- **Reviews by fresh agents.** Each milestone is reviewed by an agent that did not write it. For M3 and MC a second agent checks every domain value against REQUIREMENTS.md and the content sheets.
- **Nothing from memory,** as in the first steps: an agent that meets an unanswered domain question returns it in a list "Questions for Arnaud" and does not pick a default.
- **Devices.** Android 16 cloud devices for the functional tests; the local device when Google Play Services are needed. The Desktop licence is permanent (A37).

## Contradictions in REQUIREMENTS.md

Found by the line by line reading ([requirements-trace.md](research/requirements-trace.md), section 2). Arnaud's answers settled all of them but C6; REQUIREMENTS.md was changed with each answer.

| | The two sentences | Settled by |
|---|---|---|
| C1 | No warning level above 75% (LIN-11), against the FX CCR's printed tolerance, which is a printed limit under CELL-09 | A6, answered: outside the printed tolerance is a warning |
| C2 | 3 minutes when a checklist has no duration (FIELD-10), against the Sidewinder negative test stopped at 60 seconds (PRE-17b) | A1, answered: the default is now 60 seconds, as a maximum, for the negative check |
| C3 | The pre-breathe is not described as a scrubber test (FIELD-13), against the text of JJ step 21, which ships | A31, answered: FIELD-13 is about the application's own words; the manufacturer's sentence is kept |
| C4 | A completed checklist is never deleted (CHK-14), against an import that replaces everything (BAK-02) | A14, answered: the import is the one accepted exception |
| C5 | The open points said there were none, while the Sidewinder merge and the rEvo variations are undecided | Corrected: the open points now point to this plan |
| C6 | PRE-07d names two rEvo documents; there are three since the v0.6 card was added | The rEvo content sheet |
| T1 | A mandatory value is "needed to move forward" (FIELD-03), against "never blocks" (CHK-13) | A4, answered: a missing mandatory value prevents completion |

## Proposed defaults

About presentation and tooling. **Arnaud accepted them on 2026-12-04 ("The defaults stand"), with one amendment, on P19.** Their history: issued again on 2026-12-04, when P1, P12, P16 and P21 were rewritten after his answers; P6 and P31 were decided by his answers A3 and A11; P28 was withdrawn and became question A6 (d). The sources are in the research files; the question behind each one is in [question-map.md](question-map.md).

| | Default |
|---|---|
| P1 | A scanned sheet under review is the one checklist in progress. Like any other it can be cancelled. |
| P2 | The date and the time of a run are both editable until it is completed. |
| P3 | Millivolts, volts and bar accept up to two decimals and are stored exactly as typed. |
| P4 | When typing, a comma and a point are both accepted as the decimal mark. Numbers are shown with the mark of the phone's region. |
| P5 | Android's automatic backup stays on, configured explicitly. |
| P6 | Decided by A3: a step is marked as passed with a large box at the edge of the row, not by touching anywhere on the row. |
| P7 | The run screen has a button that jumps to the next unticked step, and shows the progress as "12 / 31". |
| P8 | Sections cannot be folded. |
| P9 | A measurement field always starts empty. No plus and minus buttons. |
| P10 | No delay between ticks; only a protection against a double tap on the same row. |
| P11 | The big button shows the question of CHK-10; a second touch completes. No press-and-hold, no delay. |
| P12 | The confirmation lists, above the question, the recorded warnings, the failed steps and the skipped steps, which include the optional steps left unanswered (A2). Its buttons are named after the outcome ("Mark as completed", "Aborted / Do not dive"). |
| P13 | A pre-configured checklist keeps the lines and the order of its source document. A line is split or moved only by a decision of Arnaud on the content sheet. |
| P14 | Look: the theme follows the phone by default; forcing full brightness is a setting, off at first; one fixed palette on every phone; contrast of at least 4.5:1 everywhere and 7:1 on the run screen; text follows the phone's size up to 200%, the worksheet scrolling sideways if needed. |
| P15 | One field test by Arnaud before release, with wet hands and in full sun, to confirm the sizes proposed by the research (64 dp controls on the run screen, a final button 120 dp high). |
| P16 | Timers on screen: the end of a timer does not mark the step as passed; a running timer stays visible while scrolling; "keep going" counts up; several timers can run at once. |
| P17 | Charts: one line per cell, at most four lines per chart (five cells give two charts with the same scale); the axis follows the data; the levels of the cell type are drawn; the battery chart is in the unit recorded; no statistic on the time a checklist took. |
| P18 | The 85% coverage is measured on unit and widget tests; generated code is excluded. |
| P19 | The APK on GitHub is the one signed by Play, so that a diver can change channel without losing the history. **Amended by Arnaud on 2026-12-04:** "I would also have a version signed with a private key of ours for people to install the application without using the play store if they so desire." Android updates an application only over one signed with the same key, so two different keys would make two applications. The research gives one way to have a single signature: generate our own app signing key and give a copy to Google when Play App Signing is configured (build-test 6.3). Recommended to him on 2026-12-04. **He agreed on 2026-12-05:** "Yes for the signing key, same signature for both." |
| P20 | No size limit for the application; recognition models of up to about 30 MB are accepted. |
| P21 | A step with a required value keeps its own Pass control: typing the value does not mark the step as passed. |
| P22 | The lists of a unit are shown in the order of their source documents. The application does not chain one checklist into the next. |
| P23 | "Everything else that can be measured" (STAT-04): any number recorded in a checklist can be shown over time. |
| P24 | To import a paper sheet, the diver first chooses the unit and the checklist. |
| P25 | A checklist file is imported in two steps: the application checks it, then shows every step and every limit, and the user accepts. It stays marked "imported". |
| P26 | When an update brings a new version of a shipped checklist, a run in progress finishes on the version it started with. |
| P27 | If the statistics get a filter for aborted checklists, it is off at first: they are included. The delay before the offer to redo the positive check (6 hours) is a setting. |
| P28 | Withdrawn: it became question A6 (d), which Arnaud answered (cut, not rounded). |
| P29 | The 6 hours of the offer to redo the positive check count from the last change made in the checklist. |
| P30 | On the 3 minute default of the positive check, "keep going" is offered, since it is not a maximum. |
| P31 | Decided with A11 (c): cancelling a checklist asks for a confirmation, and is possible at any moment before the checklist is completed. |

## Not in the first version

Already decided: post-dive checklists (PRE-21), pre-entry checklists to run (FIELD-21), a formula editor (LIN-16), iOS (INT-01). Decided with the answers: the Google Drive API (A14), a cell that changes position or unit (A15), reminders with ticks (A8).

## Risks

| Risk | What the plan does |
|---|---|
| The import does not read handwriting well enough on a phone | Measured first (M1); Arnaud sets the limits and the scope before any import code is written |
| A wrong limit or a wrong step ships | Gates 1 and 2: shipped files generated from validated sheets, fingerprints checked, each shipped value asserted against its requirement |
| A translated safety step says something else | Gate 1: Arnaud for English and French, the three-agent procedure for the others, numbers compared with the English by script, English shown until validated. Halcyon's own translations differ from its English checklist at a calibration step (step 3 report, question 19). |
| A history is lost or altered by an upgrade | Migration tests with hash checks from M2; shipped limits never restored from a file |
| An old or foreign file brings back a wrong limit | Origins are never taken from a file; imported checklists are shown in full before they are accepted |
| The content sheets take longer than the code | MC starts with M0; a unit ships only when validated, and the first version may ship without a late unit (A32) |
| The rights do not cover the manufacturers' manuals | Arnaud confirmed that they do; the texts can be reworded to be sure (A30) |
| Play's closed test delays the release, or 12 testers cannot be found | Started as soon as a build with the disclaimer exists. The APK on GitHub does not depend on it. |
| A translation reviewed only by agents is wrong | The three-agent procedure of gate 1, the script on numbers and units, and the notice shown in those languages |
| The alert of a timer in the background is not delivered on some phones | Tested first in M6; the timer says when it cannot alert; the display stays right because it is computed from the start instant |
| A package changes or is abandoned | Every plugin behind an interface of ours; versions pinned in M0 |
| Durable saving at each change is slow on a phone | Timed on a device in M2, before the run screen is built |

## Questions for Arnaud

**All 37 were answered on 2026-12-03 and 2026-12-04: see "Answers from Arnaud" below.** They are kept here as they were asked.

Numbered A1 to A37, with lettered parts. Each can be answered alone. "I don't know" is a valid answer: the point stays open.

**Rules for every unit**

- **A1. Timers.** Two readings are waiting for your word. (a) The 3 minute default for the negative and positive checks applies only when neither the checklist nor the manufacturer's manual gives a duration: yes or no? (b) "Keep going" is not offered where a duration is a maximum: yes or no?
- **A2. Unticked steps.** (a) Can a checklist be completed with steps left unticked, other than the pre-breathe: yes or no? (b) Do you want a third state for a step, "skipped / not applicable", distinct from ticked and unticked? (c) How should a pre-breathe left unticked appear in the record?
- **A3. Failed step.** Every step is a tick. How does the diver record that a step failed, for example a negative test that does not hold: by leaving it unticked, or with a "failed" mark that is recorded?
- **A4. Missing mandatory value.** REQUIREMENTS.md says both that a mandatory value "is needed to move forward" and that the application "never blocks". (a) Can a checklist be completed while a mandatory value, for example a sensor's millivolts, is missing? (b) Same question for a scanned sheet on which that value cannot be read.
- **A5. Limits that are not about cells.** REQUIREMENTS.md says, in the section on cells, that a value outside a printed range is a warning (orange). (a) Does this also apply to battery voltages, intermediate pressures and PO2? (b) For the intermediate pressures of the JJ and the FX CCR, where the manuals say "It is prohibited to dive", is it orange or red?
- **A6. The FX CCR tolerance, and values exactly on a limit.** (a) The FX CCR form prints a tolerance for its two tables: the reading in oxygen "should be +/- 2mV" of the expected value, and the PO2 within 0.05. REQUIREMENTS.md has two sentences that disagree here: "There is no warning level above 75% and no rule for a result above 100%" and "A value outside the range printed by a checklist is a warning." On the FX CCR, does a reading outside the printed tolerance raise a warning, or nothing? For reference: every reading on your own Sidewinder sheets is more than 2 mV below the expected value, and you explained it by the air left in the loop during the flush. (b) Is a value exactly on a tolerance inside it or outside? (c) Is "below 75%" judged on the value shown with two decimals, or on the exact value?
- **A7. Millivolts where the paper has no blank.** The JJ and Symbios checklists have no millivolt step, the O2ptima Survival Checklist only says "check mV readings", and the rEvo v0.4 checklist records them in air only. Without values these units have no cell statistics. (a) Do we add millivolt fields in air and in oxygen to these checklists? (b) Where both readings exist, do we compute the linearity?
- **A8. Reminders.** (a) Is a reminder list text only, or does it have ticks? (b) When is it shown: after the checklist is completed, or at any time from the unit? (c) Is anything recorded? (d) Does a reminder offer a timer? The rEvo pre-breathe is only in the pre-jump check, which is a reminder. (e) A reminder that is one step inside a checklist, such as the FX CCR pre-jump drill: shown in place, without a tick?
- **A9. End of a timer.** (a) At the end: display only, a vibration, a sound? (b) Must the phone alert you when the application is in the background or the phone is locked? This matters most for a duration that is a maximum, such as the Sidewinder negative test. On Android 14 and later it needs a permission you grant in the system settings. (c) Is the time a test was really held recorded?

**Records**

- **A10. "Aborted / Do not dive".** (a) Can the diver abort at any moment, or only at the end? (b) Is an aborted checklist kept in the history and immutable, like a completed one? (c) Does it ask for a reason, and does it need its own confirmation? (d) Do its values count in the statistics? (e) Are the two closing lines ("Always perform a bubble check", "Always know your PO2") shown after an abort too?
- **A11. Checklist in progress.** When one is in progress and the diver wants to start another, must the first be completed or aborted, or can it be thrown away with no trace?
- **A12. After a long pause.** Units are often prepared the night before. When a checklist is reopened hours later: (a) do the earlier ticks stay as they are, or do you want a notice, or an offer to start again? (b) Does it reopen where you left it, or at the first unticked step?
- **A13. A run dated in the past.** (a) Do its millivolts belong to the cells that were installed at that date? (b) If the application has no cell recorded for that date, what should happen?
- **A14. Google Drive.** (a) The plan proposes, for the first version, an export file sent through the share sheet (which reaches Drive) and no Drive sign-in: yes or no? (b) An import replaces everything, completed checklists included: is it the one accepted exception to "neither modified nor deleted"?
- **A15. Changing cells.** (a) Are cells changed one by one in the application, or all at once? (b) What should happen to the warning from the manufacture date when that date is not known? (c) Can a cell change position, or move to another unit, during its life?
- **A16. "Nearing end of life".** (a) How long before the limit should the warning start? (b) Does it apply to the three age limits (installation, manufacture, solid state)? (c) Is the notification sent once, or repeated until the cell is changed?
- **A17. Solid state sensors.** (a) Past its age limit: which warning level? (b) Is there any millivolt or linearity rule for them, or the age only?
- **A18. Batteries.** Does a battery need an identity and a replacement date, like a cell, or is a series of voltages per battery of the unit enough?
- **A19. Imperial.** (a) What does the setting change: pressures in psi, depths in feet? (b) Are limits printed in bar converted and shown in psi?
- **A20. Editing a shipped checklist.** (a) Can the user edit a pre-configured checklist and its limits, or only copy it? (b) If edited or copied, are the checklist and its records marked as modified from the original?

**Import of a paper sheet**

- **A21. Scope.** (a) If reading a form the application does not know proves out of reach, is it acceptable that the import only works on the forms it ships? (b) On the review screen, which mistake is worse: a value shown as read that is wrong but plausible, or an empty field you have to type?
- **A22. Google.** (a) Is an import that needs Google Play Services acceptable, or must it work on a phone without them? (b) ML Kit sends usage metrics to Google although the images stay on the phone: acceptable for an application described as offline first?
- **A23. Test material.** All 84 boxes of your six sheets are ticked, so telling a ticked box from an empty one cannot be tested. (a) Can you provide photos of sheets with some boxes left empty? (b) Can you fill by hand, as test material, a printed copy of another checklist, and one sheet with a comma as decimal mark?
- **A24. Photo and phone.** (a) Is the photo taken inside the application, picked from the gallery, or both? (b) Can the measurement of M1 also run on your own phone?

**Sidewinder merge** (then the worksheet)

- **A25. Shape.** The Protec sheet is one list of 14 steps, mostly assembly. The KISS checklist is two sheets: 17 items "prior to suiting up" and 12 items on the assembled unit. One merged list, or several checklists, and which ones?
- **A26. Order.** (a) When the two documents order things differently, which one leads: Protec, KISS, or an order you give? (b) The order of the gases. Protec, first step: "Turn on computer, note millivolts and fill in coloumn 1 and 2 of Linearity Worksheet"; then, twelfth step: "Open mouthpiece slightly, flush with oxygen. Monitor cells for smooth, even increases. Calibrate if necessary. Fill coloumn 3 and 4 of Linearity worksheet". KISS: "I’ve calibrated the sensors in oxygen. I have verified the sensor readings in air." The KISS manual has the same order as the KISS checklist. REQUIREMENTS.md already describes the linearity worksheet with the reading in air first. Which order goes in the merged checklist?
- **A27. Words.** (a) Protec writes instructions, KISS writes statements in the first person: which style? (b) When both documents have the same step, whose words are kept? (c) The KISS text is written for all KISS units (it says "BOV/DSV" and "counterlung's" in the plural): do we adapt it to the Sidewinder or keep it as printed?

**Content and rights**

- **A28. rEvo variations.** (a) What distinguishes them: the number of cells (3, 4 or 5), a Shearwater controller or not, the rMS or not, something else? (b) Which variations ship in the first version?
- **A29. Translations.** (a) Are all pre-configured checklists translated into French, Spanish, German and Polish for the first version? (b) Who reads and validates the translated safety steps in each language?
- **A30. Rights.** Do the rights to ship also cover text taken from the KISS manual (merged Sidewinder checklist) and from the iQsub manual (three FX CCR steps)? The KISS manual prints no reuse statement.
- **A31. JJ step 21.** It says to breathe "in order to check that the soda lime is functioning correctly". Your rule is that the application does not describe the pre-breathe as a scrubber test. Do we keep the manufacturer's sentence, or cut that part?
- **A32. Fewer than six units.** (a) If the content sheet of a unit is not validated in time, may the first version ship without that unit? (b) May a build go to closed-test users before every unit is validated, with the validated units only?
- **A33. Disclaimer.** (a) Do you write its text, or validate a proposal? (b) When is it shown: at first start only, or each time? (c) Must it be accepted?

**Project and tools**

- **A34. Media injection.** It is documented as a widget only. (a) Is there a way to inject an image as the back camera from a script, on Cloud and on Desktop? (b) If not, is one manual step in the import tests acceptable?
- **A35. Identity.** (a) The application ID (permanent after the first Play upload): which reverse domain and which name? (b) The name under the icon? (c) Who is the copyright owner in the Apache notices?
- **A36. Play.** (a) Do you have a developer account, personal or organisation? Per the page quoted in the research, a personal account created after 2023-11-13 needs 12 testers for 14 days before production. (b) Where will the privacy policy be hosted?
- **A37. Tools.** (a) `gmsaas` and Flutter use two different Android SDKs and `adb` versions: will you point `gmsaas` to `/home/arnaud/Android/Sdk`? (b) `gmtool license info` says the Desktop licence ends on 2026-12-04: will it be renewed? (c) May an agent commit on its own worktree branch, the main session alone merging into `main`? (d) May we commit a `.genymotion.json` that allows 10 cloud devices? The skill stops at 5 by default.

## Answers from Arnaud

The numbers are those of the questions above. The plan was revised with them on 2026-12-04; the texts of the questions were left as asked. "Answered" is recorded in REQUIREMENTS.md.

### Answered on 2026-12-03 (A1 to A9)

- **A1. Timers.** (a) Yes: the default applies only when neither the checklist nor the manufacturer's manual gives a duration. The default itself changes: 60 seconds, as a maximum, for the negative check, and 3 minutes for the positive check. This replaces the 3 minutes for both checks that he gave on 2026-12-02. (b) Yes: "keep going" is not offered where a duration is a maximum.
- **A2. Unticked steps.** (a) Yes, if and only if the step is marked optional. (b) Yes to a third state, "skipped / not applicable". (c) A pre-breathe left unticked appears as skipped: there is no way of knowing whether it was done.
- **A3. Failed step.** A "failed" mark, recorded. How it is entered: see the follow-ups of 2026-12-03.
- **A4. Missing mandatory value.** (a) No: a checklist cannot be completed while a mandatory value is missing. (b) No for a scanned sheet too. His proposal of a default value: see the follow-ups of 2026-12-03.
- **A5. Limits that are not about cells.** (a) Yes: outside a printed range is a warning, also for battery voltages, intermediate pressures and PO2. (b) Red when the manual says "prohibited".
- **A6. FX CCR tolerance.** (a) A reading outside the printed tolerance is a warning. (b) A value exactly on a tolerance is inside it. (c) The 75% is judged on the value with two decimals.
- **A7. Millivolts where the paper has no blank.** (a) Yes, fields in air and in oxygen are added. (b) Yes, the linearity is computed where both readings exist.
- **A8. Reminders.** (a) Text only for the first version. (b) Both: shown after the checklist is completed, and at any time from the unit. (c) Nothing is recorded. (d) Yes to a timer, "as a general tool". (e) Yes: a reminder step inside a checklist is shown in place, without a tick.
- **A9. End of a timer.** (a) Display, vibration and sound, each modifiable in the settings. (b) Yes: the phone must alert in the background and when locked. (c) Yes: the time held is recorded.

### Follow-ups answered on 2026-12-03

- **A3, the mechanism.** Arnaud had suggested an overlay with three options on each step and asked for an opinion. The main session proposed a variant from the findings of [research/uiux.md](research/uiux.md) (R1.5 to R1.8, R4.1, F5.5, F5.31), and he agreed: one touch on the box for Pass, and a second, separate control on the row for Fail and Skip / Not applicable.
- **A4 (b).** He had proposed a default value of 0.0 for an unreadable mandatory value of a scanned sheet. Shown that a saved 0.0 is a recorded measurement (a critical warning, a zero on the charts, no linearity), he chose the alternative: the field stays empty and must be filled before the sheet is saved.
- **A1.** Confirmed: the new default replaces the 3 minutes for both checks, and applies only where neither the checklist nor the manual gives a duration. The FX CCR keeps its 3 minutes with "keep going".
- **A7.** Confirmed: the added millivolt fields are mandatory. This is for the first version, to be reviewed with the users' feedback.
- **A8 (d).** Confirmed: a timer started from the reminder screen, not tied to a step, nothing recorded.
- **A9 (b).** He knows that an alert on a locked phone needs a system permission on Android 14 and later, and that the technical choice is still to research.

### Answered on 2026-12-04 (A10 to A37)

- **A10. Aborted.** (a) At any moment. (b) Kept in the history and immutable. (c) An optional reason; a second confirmation is a must, to avoid aborting by mistake. (d) Its values count in the statistics, maybe with a filter to exclude aborted ones. (e) The two closing lines are not shown.
- **A11. In progress.** It must be completed or aborted.
- **A12. Long pause.** (a) The ticks stay as they are; the application can offer to redo the positive check. Arnaud: the negative one is going to be false because the unit is still full of oxygen. (b) It reopens where it was left.
- **A13. Run in the past.** (a) Its millivolts belong to the cells installed at that date. (b) If none is recorded, the value is recorded and the cells are created on demand.
- **A14. Google Drive.** (a) Yes: an export file through the share sheet, no Drive sign-in in the first version. (b) Yes: an import that replaces everything is the accepted exception.
- **A15. Cells.** (a) Changed one by one. (b) Without a manufacture date the warning from that date cannot be shown; another warning says the date is missing, and stays until it is filled. On his cells the date is a year and a month, with no day. (c) No change of position or unit in the first version.
- **A16. Nearing end of life.** (a) One month before the limit. (b) For the three age limits. (c) The notification is sent once.
- **A17. Solid state.** (a) Past the limit is a warning. (b) He does not know of a millivolt or linearity rule. Answered later: see A17 (b), (c) and (d) in the follow-ups.
- **A18. Batteries.** No identity: a series of voltages per battery of the unit.
- **A19. Imperial.** (a) Pressures in psi, depths in feet, PO2 in bar. (b): see the follow-ups of 2026-12-04, first and fourth rounds.
- **A20. Editing a shipped checklist.** (a) Editing is allowed, a copy is preferred, and the metadata record that the user altered it. (b) Its records are marked as modified.
- **A21. Scope of the import.** (a) Yes, limiting it to the shipped forms is acceptable if an unknown form proves out of reach. IMP-01 is not changed: the measurement comes first. (b) A false value is worse than an empty field.
- **A22. Google.** (a) Play Services are acceptable. (b) ML Kit's usage metrics are acceptable.
- **A23. Test material.** He added two photos to `input_data/scanned_checklists`: a Sidewinder sheet with a box left unticked, and an O2ptima assembly sheet filled by hand, with boxes left unticked and decimals written with a comma and with a dot. They are not reference data yet: they are read twice and confirmed by him at the start of M1, as in step 2.
- **A24. Photo.** (a) Taken in the application or picked from the gallery: both. (b): see the third round of follow-ups.
- **A25. Sidewinder shape.** One merged list.
- **A26. Order.** (a) The KISS order leads. (b) For the gases, the Protec order: air first, then the oxygen flush.
- **A27. Words.** (a) The Protec style. (b) The Protec words when both have the step. (c) The KISS text is adapted to the Sidewinder if it is cheap.
- **A28. rEvo.** (a) Units differ by size, frame material, canister size, counterlung size, manual (mCCR) or hybrid (hCCR), the rMS, and the computer (with or without a Shearwater Petrel). The number of sensors is 3 minimum for a mCCR, 4 minimum for a hCCR, and 5 by default. These figures have Arnaud as their source; the page he gave (https://www.revo-rebreathers.com/products/revo-iii-closed-circuit-rebreather/compare-units/) has not been read yet. (b) The first version ships the default variation, with 5 cells. Which of the options above it assumes is decided on the rEvo content sheet.
- **A29. Translations.** (a) All pre-configured checklists are translated. (b) He validates English and French; Spanish, German and Polish are reviewed by independent agents.
- **A30. Rights.** They cover the texts of the KISS and iQsub manuals; the text can be reformulated to be sure.
- **A31. JJ step 21.** Kept as printed: it is a quick dry test during preparation, which everybody does. The same holds for every checklist with that case. The pre-breathe is something else: a full 5 minutes of breathing and monitoring just before entering the water.
- **A32. Fewer units.** (a) The first version may ship without a unit that is not validated in time. (b): see the follow-ups of 2026-12-04.
- **A33. Disclaimer.** (a) He validates a proposal. (b) Shown at start, with a "do not show anymore" checkbox. (c) An "Accept" button blocks until it is accepted.
- **A34. Media injection.** (a) Through the media folder described in Genymotion's documentation, which is not ideal. (b) A manual step is acceptable.
- **A35. Identity.** The application is "Universal CCR Checklist"; the name under the icon is "CCR Checklist"; the copyright owner is Arnaud Dupuis. The application ID: see A35 (a) in the third and fourth rounds of follow-ups.
- **A36. Play.** (a) A personal account. (b) The privacy policy is hosted on GitHub.
- **A37. Tools.** (a) Done: `gmsaas config list` shows `/home/arnaud/Android/Sdk`. (b) The Desktop licence is permanent. (c) Yes, an agent may commit on its own worktree branch. (d) Yes to the `.genymotion.json`. Both (c) and (d) are applied at the start of M0, not before.

### Follow-ups answered on 2026-12-04, first round

- **A3 (a).** A step that is not optional cannot be skipped. **(b)** A failed step is a warning if the step is optional, a critical warning if it is mandatory.
- **A11 (b).** A checklist started by mistake must not end as an aborted one for ever. Arnaud adds a third way out: a checklist can simply be cancelled, and is then not registered in the statistics.
- **A12 (c).** The offer to redo the positive check appears after 6 hours by default: a shorter delay would bother cave divers, who often walk a long way to their dive site. **(d)** On every checklist that has a positive check.
- **A15 (d).** A manufacture date without a day counts from the 28 of that month. The main session had proposed the first day. **(e)** The warning for a missing manufacture date is an info (blue).
- **A16 (d).** Yes: an info during the month before a limit, a warning at the limit.
- **A17 (b).** Solid state sensors can be tested with the same linearity worksheet as galvanic cells: no difference is needed for the linearity check. He had first answered that he did not know of any millivolt or linearity rule; the millivolt half was answered later: see A17 (c) and (d).
- **A19 (b).** He does not know: everything stays in bar for the first version. How this reads with A19 (a): see A19 (c) in the fourth round.
- **A26 (c).** Yes: the Protec assembly steps go between the two KISS sheets.
- **A28.** The sensor counts come from the official rEvo website.
- **A29 (c).** Yes: the application says, in Spanish, German and Polish, that the translation was not checked by a human diver.
- **A31 (b).** Yes: JJ step 21 is a normal step, ticked like the others.
- **A32 (b).** A build goes to the testers with all the units there are, to collect feedback. His Play account dates from 2017, was deactivated for inactivity and is being recovered: the plan assumes it counts as created after 2023-11-13, so 12 testers for 14 days.
- **A37 (c).** Yes to the sentence proposed for CLAUDE.md, shown to him in the chat: "A sub-agent may commit only on the branch of its own git worktree. Only the main session commits on `main` and merges into it." It is applied at the start of M0.
- **Sidewinder worksheet.** Yes: he does not fill it. The merged checklist is drafted from A25 to A27 as the first content sheet of step 7, and he validates it line by line.

### Follow-ups answered on 2026-12-04, second round

- **A2 (d).** An optional step left unanswered at completion is recorded as skipped.
- **A3 (c).** Yes: in "critical if mandatory", mandatory means every step that is not optional.
- **A6 (d).** Cut, not rounded: an exact 74.996% is shown as 74.99 and raises the critical warning. The value shown is the cut one too, so that the screen and the warning agree.
- **A16 (e).** Yes: one notification per cell and per limit, when the month before the limit starts.

In the same message Arnaud asked that the implementation and review agents run on Opus 5.5, and that agent personas be written before development starts. He did not say that he validates the plan.

### Follow-ups answered on 2026-12-04, third round

- **A11 (c).** A cancelled checklist is not recorded.
- **A17 (c).** He has no answer on millivolt levels for solid state sensors and sets a default: if the documentation of the CCR model gives values for the galvanic cells, the same values are used for the solid state cells; if it does not, the 75% threshold is used.
- **A24 (b).** Yes, in this form: a build is made at the end of M1 and he tests it on a real phone.
- **A35 (a).** He first chose `io.github.universalccrchecklist`, then corrected it the same day: the application ID is `io.github.arnauddupuis.universalccrchecklist`, because the project is hosted under his GitHub account and its website will be at https://arnauddupuis.github.io/universal-ccr-checklist/. It is valid on Android: four segments, letters only.

### Follow-ups answered on 2026-12-04, fourth round

- **A17 (d).** The reading of his default is correct: for a solid state sensor, his own millivolt levels for galvanic cells do not apply; a millivolt range printed by the model's checklist or manual does; the age limit and the 75% linearity limit always apply. He had not seen a question labelled A17 (d): it was this reading, given to him without the label.
- **A19 (c).** Yes: in the first version every pressure is typed and shown in bar, also in Imperial, and Imperial only changes depths to feet. This replaces "pressures in psi" of A19 (a).
- **A32 (c).** Yes: on a unit he has not validated yet, a test build shows a visible notice that it is a draft and must not be used for a dive.
- **A11 (c) and P31.** The reading is correct: a cancelled checklist is not recorded. That reading was given to him with default P31 (cancelling asks for a confirmation and is possible at any moment before completion); the main session counts P31 as accepted with it, and told him so.
- **A35 (a).** See above: `io.github.arnauddupuis.universalccrchecklist`.
- **Agents.** The six personas of `.claude/agents/` are all set to run on Opus 5.5, the device tester and the documenter included; for these two it is to be confirmed by a new probe (see the handoff). He agreed that a project settings file (agent worktrees started from the local `main`, and a list of commands agents may run without asking) is created at the start of M0.

### Validation, 2026-12-04

Arnaud: "The defaults stand and I validate the plan. For P19, I would also have a version signed with a private key of ours for people to install the application without using the play store if they so desire." He then asked for the handoff to be updated, to clear the context before step 7 starts.

### Open

No question of the plan is open. The one point that came with the validation, whether the version signed with our own key and the Play version share one signature, was answered on 2026-12-05: yes, the same signature for both, with our own signing key given to Google when Play App Signing is set up (see P19).

### What the answers changed in the plan

Applied in the revision of 2026-12-04. Kept as the record of what moved:

- **Step states** (A2, A3): a step has four states (unanswered, pass, failed, skipped), and an "optional" flag. This changes the data model (Step, Answer), the file format (M2), the run screen (M5), the confirmation (M7, default P12) and default P21.
- **Timer alert in the background** (A9b): an exact alarm, with the permission granted by the diver ([research/uiux.md](research/uiux.md), rule R6.11). Whether it holds on iOS later is not researched.
- **Time held** (A9c): one more value on the Answer of a timed step.
- **Default durations** (A1): FIELD-10 in REQUIREMENTS.md is rewritten; the rules of M3 have two defaults, one of them a maximum.
- **Added millivolt fields** (A7): where they go in each checklist is decided on the content sheets of the JJ, the Symbios, the O2ptima CM and the rEvo.
- **Reminders** (A8): a definition of kind "reminder" has no run and no answers; a general timer tool is one more screen in M7.
- **Aborted runs** (A10, A11): a status of its own, immutable, with an optional reason; maybe a filter in the statistics (M7, M10). A checklist can also be cancelled (A11 b).
- **Cells** (A13, A15, A16): a manufacture date with a month precision; cells created on demand for a run in the past; a "missing date" warning; "nearing" warnings one month before each of the three limits, one notification each (M3, M4).
- **Batteries** (A18): no entity; a battery is a named series of values of the unit.
- **Imperial** (A19): his first answer was psi and feet; his second, everything in bar for the first version. A19 (c) settles it: every pressure in bar, and Imperial only changes depths to feet.
- **Edited checklists** (A20): an "altered by the user" mark on the definition and on its runs (M2, M8).
- **Import** (A21, A22, A24): both candidates of M1 stay possible, Play Services included; uncertain readings are left empty, which was default P24 of the first version; camera and gallery.
- **Gate 1, translations** (A29): the "named reader" is Arnaud for English and French, and independent agents for Spanish, German and Polish. The procedure for those three is a proposal of the plan, in gate 1.
- **Gate 1, FIELD-13** (A31): the rule applies to the texts the application writes itself, not to the manufacturers' sentences.
- **Sidewinder** (A25 to A27, A30): the merged checklist is drafted from these rules as the first content sheet. For the KISS items that have no Protec counterpart the plan proposes new wording in the Protec style, each listed on the sheet for him to accept or change. The worksheet becomes that sheet's starting point.
- **Release** (A32, A33, A35, A36): the disclaimer flow; units can be left out; the application ID is `io.github.arnauddupuis.universalccrchecklist` (A35 a).
- **Defaults overtaken by answers:** P1, P6, P12, P16 and P21. They are rewritten in the table of defaults.

## Corrections of 2026-12-05

Made by the main session after the new reading of REQUIREMENTS.md at the start of M0 ([findings](../step-7/requirements-findings.md), X1 to X3). They change no decision:

- Five sentences said "completed runs" where REQUIREMENTS.md makes an aborted checklist immutable too ("An aborted checklist is kept in the history and is immutable like a completed one."): "Technical choices" (Immutability), the gates of M2 and M7, and two sentences of "Upgrades" now name aborted runs.
- The row of M1 now names the build that Arnaud tests on a real phone (A24 b).
- The sentence on the gaps that are only partly covered now points to their status of 2026-12-05.

Made by the main session after Arnaud's answers on the sheet of the application's texts, the same day ([the general list](../step-7/questions-for-arnaud.md), W5 to W7; REQUIREMENTS.md was changed with his yes). The sentences of the plan above are left as he validated them on 2026-12-04; where they differ, these lines and REQUIREMENTS.md win:

- Milestone M7 says "the two closing lines after a completion only". REQUIREMENTS.md now says when they are not shown and gives one exception: "They are not shown when a scanned sheet or a past checklist typed by hand is validated: it is a past sheet. The exception is a scanned paper list dated the same day as the scan." (requirements CHK-47 to CHK-49; the scanned sheet belongs to M9).
- Gate 1 and the row of MC name five texts that the application writes itself. Arnaud validates every such text on its sheet, not only these five (his answer to F7: "Answer a, give them to me and I'll validate them.").
- Default P11: he chose that the question is written on the big button and that a second touch on the same button completes (Q19 of the sheet). For default P12 he said yes to this (Q24 of the sheet): the first touch on the big button opens the final confirmation, with the list of warnings, failed steps and skipped steps, the same big button under it and a button "Aborted / Do not dive", which comes first when there is a critical warning; a second touch on the big button completes; no button is named "Mark as completed". The button "Aborted / Do not dive" of the final confirmation opens "Abort this checklist?" with its reason field (Q23); whether that is the same screen as during the checklist, whole, is asked of him (Q26). Line 171 of REQUIREMENTS.md still says "When the user clicks it, we mark the checklist as completed.": whether it changes is asked of him (W8 of the general list).
- The disclaimer is not shown again when the application comes back from the background, and the application follows the language of the phone (requirements INT-13 and PLAT-36, both in M0).

## Review

Three agents that did not write the plan reviewed its first version on 2026-12-02. What they found, and what changed:

| Review | Main findings | Change |
|---|---|---|
| Coverage of the requirements | Five defaults decided more than presentation. The shipped cell-type levels and the application's own texts had no milestone and no gate. Several screens were in no milestone. Three gaps of the trace were dealt with nowhere. | Those defaults are now questions (A4, A9, A12, A13, A21). Two more content sheets in gate 1. Milestones cut again, each screen named. New defaults P21 to P25, new questions A32 and A33. |
| Domain claims | 60 statements and 14 quotations checked; the 43 texts of the worksheet equal their transcriptions. Translations had no gate. The gate validated a sheet, not the shipped file. Two questions were worded toward one answer. A file or an edit could bypass the gates. | Translations in gate 1. Shipped files generated from the sheets, with fingerprints. A6 and A26 rewritten with both sides quoted. Origins never taken from a file. Two cells of the worksheet corrected. |
| Feasibility and order | No upgrade path. The checks of gate 2 and the pass figure of gate 3 were not sound. The run screen and the units milestone depended on each other; the file format was frozen too early. Notifications were lost at restart. | Section "Upgrades" and milestone M11. Gate 2 has three mechanical checks. Gate 3 has no figure before the measurement. New order, content first. Boot receiver. Shared files have one owner. |

The reviewers' reports were given to the main session and are not kept as files: this table is their record.

**What those three reviews do not cover.** They read the first version, of 2026-12-02. The plan was rewritten after them, then revised on 2026-12-04 with Arnaud's answers. The revision of 2026-12-04 was read by one more independent agent, against REQUIREMENTS.md and against his answers. It compared the 37 answers and 20 follow-ups. It found no wrong number, duration or warning level in REQUIREMENTS.md. It found fifteen places where the record or the plan went further than an answer, presented an open point as decided, or kept stale text: among them the 75% limit judged two ways, Imperial pressures, the cancelled checklist, the translation procedure presented as his decision, and the Sidewinder wording rule shortened. All were corrected. It raised seven questions for Arnaud: four went to "Open" (A2 d, A3 c, A6 d, A16 e), two became proposed defaults (P29, P30), and one is covered by the open point A32 (c). The corrections themselves were not reviewed again.

**Findings that stay open:**

- REQUIREMENTS.md still names two rEvo documents where there are three. It is corrected with the rEvo content sheet.
- The gates of M7, M8 and M12 are described by what the tests prove, not yet by the exact commands. The commands are written in M0, with `tools/check.sh`.
- The import measurement of M1 has no pass figure, by design: Arnaud sets it after seeing the numbers.
- Some gaps of the requirements trace are only partly covered by a question or a default. They were checked again on 2026-12-05, at the start of M0: section 7 of [the findings of the new reading](../step-7/requirements-findings.md) gives the status of each of the 40 gaps, and ten are still partly answered. They are checked again when each milestone starts.
