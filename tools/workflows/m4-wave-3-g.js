// Copyright 2026 Arnaud Dupuis
//
// Licensed under the Apache License, Version 2.0 (the "License");
// you may not use this file except in compliance with the License.
// You may obtain a copy of the License at
//
//     http://www.apache.org/licenses/LICENSE-2.0
//
// Unless required by applicable law or agreed to in writing, software
// distributed under the License is distributed on an "AS IS" BASIS,
// WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
// See the License for the specific language governing permissions and
// limitations under the License.

export const meta = {
  name: 'm4-wave-3-g',
  description: 'Milestone M4, third wave, task G: two implementers on Opus 5.5, one after the other in one worktree: first the wall that keeps the screens off the database layer, made whole (decision D49 (a)); then the frame of the screens and the home screen (map G, decision D44)',
  phases: [
    { title: 'Wall', detail: 'the source test of the wall reads directives and static types with the analyzer package; every probe of the three reviews among its fixtures' },
    { title: 'Frame and home', detail: 'routes, providers, the clock of the day, the shared widget of the warnings of a cell, the shared texts, the home screen, rules.md 2.9' },
  ],
}

const ROOT = '/home/arnaud/Code/universal-ccr-checklist'
const SP = '/tmp/claude-1000/s/825097398976/scratchpad/'
const M4 = 'docs/step-7/reviews/m4/'

const COMMON = (round, scratch) => `You are called as the implementer of this project, for ${round} of TASK G of the third wave of milestone M4, "Units, cells, settings" (docs/step-5/plan.md, "Milestones", row M4; docs/step-7/gates.md, row M4). Task G is the frame of the screens and the home screen; tasks H (the settings and the editor of the levels) and I (the units and the cells) follow it, at the same time, once G is merged.

Milestones M0, M2 and M3 have met their gates; the first two waves of M4 are on main (schema version 2 and the data layer; the dates of the age limits; the notification plumbing; the settings of the shell; the repositories that the screens read and write; the logic of the scheduler of the cell reminders). A new worktree has no packages and no generated code: tools/check.sh makes them. Flutter is /home/arnaud/Local_Installs/flutter/bin/flutter (not on PATH).

DO NOT CALL THE "advisor" TOOL, at any moment, even if your instructions suggest it: it runs on another model and Arnaud has asked that sub-agents never use it. Decide by yourself and report.

YOUR SCRATCH FOLDER, yours alone: ${scratch} (create it). Every copy, fault and log goes there. Never write or delete anything else under /tmp, and never write in the main checkout ${ROOT} nor in another worktree: every path you write starts with your worktree or with your scratch folder. /tmp is a memory disk with a quota: keep at most ONE copy of the project in your scratch folder, and delete its build and .dart_tool folders when you have finished.

RULES THAT HOLD: you commit on the branch of your worktree only (new commits; never amend, never a merge, never a push); commit as soon as a part stands. Nothing from memory: no limit, level, duration or text about rebreathers comes from you; every domain value is read from the generated files or quoted from REQUIREMENTS.md with its line. A test that proves a requirement names it beside the sentence of REQUIREMENTS.md that it quotes, word for word ("python3 -I tools/gate.py M4": 32 requirements, 11 not proven today: PLAT-21, PLAT-30, PLAT-31, CELL-05b, CELL-06, CELL-07b, CELL-11c, CHK-01d, CHK-01f, CHK-17, CHK-18); never name a requirement that the test does not prove. Where what you build rests on a question that Arnaud has not answered, build what the code does today, name the test "present behaviour, not decided", and quote no sentence that does not say it (D40 (p)). Arnaud has asked for fewer questions (decision D20): an engineering or presentation point is a decision that you take and list under "Decisions taken", never a question for him; only a diving question that no file answers goes under "Questions for Arnaud". An existing test that no task owns and that your change breaks is yours to correct: only the lines that your change makes wrong, never an assertion weakened to pass, each listed in your report with its reason. The decisions D40 to D49 of docs/step-7/decisions.md are choices of the main session, not requirements, and not for you to reopen; if one cannot be done as written, stop on that point and report. tools/check.sh must exit 0 on your last commit, with a clean tree, before you report. For each thing you build, a test that fails without it: make the fault in the copy in your scratch folder and say what the test printed.
`

const WALL = COMMON('the FIRST of two rounds (the wall)', SP + 'm4w3-g-wall') + `
YOUR ROUND, small and before any screen is written (decision D49 (a), with D48 (a) and (e), D43 (ag), (p), D42 (d)): the source test that keeps the screens off the database layer is made whole. A second implementer comes after you in this worktree for the frame and the home screen: write no screen, no route, no text.

READ FIRST: test/data/repositories/screens_reach_the_repositories_test.dart, whole, with its fixtures; docs/step-7/database.md, the paragraph "A screen imports the repositories, never the layer" (it lists what the test holds today and what it does NOT see); the three reviews that broke it: ${M4}wave-2-correction-review-e-units-and-cells.md (finding S2: probes h, i, j, l, m), ${M4}wave-2-correction-review-e-level-editor.md (S1) and ${M4}wave-2-last-round-review.md (E-M1 and E-S1: faults cf1, cf3, cf4, cf7, ways r1 and r2). Their probe files may still be on this machine, read only: ${SP}rc-m4w2-e-units/probes/wall (e to m), ${SP}rc-m4w2-e-units/probes/wall-first-review (a to d) and ${SP}rl-m4w2 (if a file is gone, rebuild it from the text of its review).

WHAT TO BUILD:
1. The test reads the Dart files with the analyzer package, not with patterns on their text. The package is already locked through drift_dev (pubspec.lock): make it a direct dev dependency in pubspec.yaml AT THE VERSION THAT IS LOCKED, so that tools/check.sh still finds the packages exactly as pubspec.lock gives them (say every line of pubspec.yaml and pubspec.lock that changed; no other package may move). If the resolved types cost too much time for a unit test (measure it: say how long the test takes), keep the resolved part to the files under the screen folders and to lib/data/repositories and lib/startup, and say what you chose.
2. What the test must hold, each with a fixture that it refuses:
   - under lib/ui, lib/navigation and lib/widgets: no import or export of a file of lib/data/db, whatever the form of the directive (a comment inside it, two literals side by side, a percent sign in the path, a directive that does not start its line, a "package:" address with "..", a conditional or a deferred import); no import of lib/startup/start_up.dart; no expression, variable, parameter, field or return whose STATIC TYPE is LocalDatabase, ShippedContent, OpenedData or DatabaseApplicationData, also when the type is inferred and never named; no name of an implementation of a repository (the list of D48 (a); RunStarter and RunCloser are not refused: milestone M5 decides); no call on a receiver of type dynamic (checked INSIDE THE TEST, for those three folders only: do not turn on a lint for the whole project in analysis_options.yaml, which would fail code that is not yours and branches in progress);
   - from a file that a screen may import (lib/data/repositories, lib/startup/application_data.dart and what they export, followed through every export): no export that hands out a declaration of lib/data/db other than the value types listed in database.md (with or without "show", with "hide", through a "package:" address), and no public name whose type is, or contains (a typedef, a record, a generic argument, a function type), LocalDatabase or ShippedContent;
   - what the test already held and still holds: only level_editor.dart calls or tears off editLevel and resetLevel outside lib/data/db.
3. Every probe and fault of the three reviews is a fixture: a, b, c, d of the first review of E; e, f, g and h, i, j, k, l, m of the review of the units; the cast probe of the editor review; cf1, cf3, cf4, cf7, r1, r2 of the last review. For each, the report says whether the test or the analysis refuses it. Then try to get around your own test in five new ways, and say what each gave.
4. database.md: the paragraph says exactly what the test holds now, and no longer lists as "kept" what you closed.
YOUR FILES: that test and its fixtures, test/support if a helper is shared, pubspec.yaml and pubspec.lock for the one dev dependency, docs/step-7/database.md (that paragraph). If the test now refuses something that lib/ really does (a file of lib/data/repositories or lib/startup that hands out the layer), do not hide it: correct it if the correction is a private name or a narrower export, with a test, and otherwise stop on that point and report.

Final report: tools/check.sh (last lines, exit code, and how long the new test takes); your worktree path, your branch, the commit you started from and each commit you made; git status --short; each point above: done (commit, fixture, what the fault printed) or not done and why; the table of the probes; "Decisions taken"; "What I did not do"; "Questions for Arnaud" (or "none").
`

const FRAME = (first) => COMMON('the SECOND of two rounds (the frame of the screens and the home screen)', SP + 'm4w3-g') + `
WHERE YOU WORK. You are NOT given a new worktree: work in the worktree of the first round, ${first.worktree_path} (branch ${first.branch}; the first round ended at ${first.end_commit}, and the main session then merged main into the branch, so its head is a merge commit above that one; a clean tree). YOUR SHELL MAY START IN ANOTHER FOLDER: go into that worktree first, and check "git rev-parse --show-toplevel" and "git branch --show-current" before any change. The first round made the wall test whole (its report is at the end of this brief): your screens must pass it as it is; you do not loosen it. The main session read its one open point and accepts it: the wall test exempts exactly the four public names of OpenedData that give the database and the shipped content to the code that is not a screen (decision D48 (a)); nothing is to change there.

READ FIRST, in your worktree:
- REQUIREMENTS.md, whole;
- THE MAP OF YOUR TASK, whole: ${M4}wave-3-map-g-frame-and-home.md. A planning agent wrote it on 2026-12-06: what exists, the requirements with their sentences (its section 2 fixes WHICH REQUIREMENTS YOUR TESTS NAME, each beside its sentence), the screens with their states, the texts with their kind and their source (section 5), the view models and the tests with the faults to try (section 6), the files that are yours and the cut (section 7). It is your working plan. It is not a requirement: where the code shows that the map is wrong, follow the code and say so in your report;
- DECISION D44 of docs/step-7/decisions.md, which answers the open points of the map (its section 8), letter by letter: (a) to (k) are yours. Where the map and a decision differ, the decision wins. Then D45 to D49, for what changed since the map was written;
- ${M4}README.md, "The second wave: what was done with each finding", and its list "Kept, by wave": the lines for task G and for wave 3 are yours.

WHAT CHANGED SINCE THE MAP WAS WRITTEN (the map read branches that were corrected twice since; THE API AS IT IS NOW is at the end of ${M4}wave-2-correction-report-e1-units-and-cells.md, of wave-2-correction-report-e2-level-editor.md and of wave-2-last-round-report-e-repositories.md, and in the code, which wins):
- G1 is done: CellToday carries the dates of the age limits of its cell (CellToday.dates), so a warning of the home screen says which of the three limits raised it and the day it is reached (pair warning.limit.key with the levelKey of a date).
- A row that is gone is the typed DiverRowGoneException, not a StateError; a refusal is DiverRefusedException with a DiverRefusal (18 values now). The number of a deleted cell or unit can be given again: a screen reads again on the change signal and keeps no number across a deletion (D48 (d)).
- The editor of the levels is an interface with its own changes(); level_editor.dart and lib/data/format both declare a WarningLevel and a LimitSide: a file that imports both uses "show" or a prefix.
- No screen judges by itself (D44 (g)): the provider of the cell rules in lib/app.dart goes, with its test.
- THE SEAM OF THE DELETIONS (D45 (o)): the screens of task I will delete a unit or a cell through ONE seam of the frame, an interface that the frame provides and whose implementation today calls the repository directly (UnitsRepository.deleteUnit, deleteCell); wave 4 will put the scheduler there (CellReminderScheduler.deleteUnit(unitId, delete), deleteCell(cellId, delete)). Build the seam, its provider and its test now, and say in your report exactly how task I calls it. You do not wire the scheduler: lib/reminders is not yours.
- A screen never waits on a choice of the shell settings to draw it (D45 (b)); the notice on translations of the home screen follows D44 (k).
- rules.md 2.9 is yours to rewrite with the home screen (map, section 4.6; D43 (o); D45 (l): no cell types file can hold a hardware condition on a level; the pairing of 2.9 is narrower than 2.4.4 when one quantity has two levels, which no shipped file has).
- The Sidewinder content sheet changed on 2026-12-06 (Arnaud answered its questions) and the generated Sidewinder file with it; the cell types sheet did not.

THE TEXTS. This task adds texts that a diver reads: each is a draft, added to the FIVE files of lib/l10n under your prefixes and after your anchor (map, section 7), with the mark of a draft that the other texts carry; the English is yours, and the four translations are drafts of yours that no diver has checked. No text states a fact about cells or limits that REQUIREMENTS.md or the generated files do not give: a text of kind (b) of section 5 of the map quotes its source in its description. Your report holds the table of every new key: the English, its kind, its source. A content-drafter puts them on the sheet of the application's texts after the wave.

YOUR FILES: those of phase 1 of section 7 of the map (lib/navigation/**, lib/app.dart, lib/core/dates/app_day.dart, lib/ui/common/**, lib/widgets/cell_age/**, lib/ui/home/**, the two stub screens, test/support/**, test/ui/**, test/navigation/**, the home and start tests, docs/step-7/rules.md section 2.9, your keys in lib/l10n). Not yours: lib/data/**, lib/rules/**, lib/reminders/**, lib/platform/**, pubspec.*, android/**, tools/**. If the frame needs a read that the repositories do not give, do not reach around them: describe it in your report.

Final report: tools/check.sh (last lines, exit code); the line of "python3 -I tools/gate.py M4"; the commit you started from and each commit you made; git status --short; what you built, item by item, with the commit and the tests; where you left the map, and why; the requirements that your tests now prove, each with its test; the faults of section 6 of the map and what each printed; the table of the new texts; "Decisions taken"; FOR TASKS H AND I, exact and whole: the routes and their arguments, the providers and what each gives, the base of a view model, the shared widgets and texts with one example of a call for each, the fakes of test/support, the seam of the deletions, the anchors of the .arb files, and the screen_cases file that each fills; the changes you need in files that are not yours; "What I did not do"; "Questions for Arnaud" (a diving question only, or "none").

THE REPORT OF THE FIRST ROUND:
${first.report}
`

const SCHEMA = {
  type: 'object',
  properties: {
    worktree_path: { type: 'string' },
    branch: { type: 'string' },
    start_commit: { type: 'string' },
    end_commit: { type: 'string' },
    check_exit_code: { type: 'integer' },
    gate_m4_line: { type: 'string' },
    advisor_called: { type: 'boolean' },
    stopped_on: { type: 'string', description: 'empty when nothing stopped the task' },
    report: { type: 'string', description: 'the whole final report, in markdown' },
  },
  required: ['worktree_path', 'branch', 'end_commit', 'check_exit_code', 'report'],
}

phase('Wall')
const first = await agent(WALL, { label: 'implementer G, round 1: the wall made whole', phase: 'Wall', agentType: 'implementer', isolation: 'worktree', schema: SCHEMA })
// The first run of round 1 ended clean (check at 0) and wrote a remark in stopped_on, which the main session read and accepted
// (the four public names of OpenedData are exempted by the wall test: decision D48 (a)); the guard looks at the check alone.
if (!first || first.check_exit_code !== 0) {
  log('Round 1 did not end clean: round 2 (the frame and the home screen) is NOT started')
  return { first, second: null }
}
phase('Frame and home')
const second = await agent(FRAME(first), { label: 'implementer G, round 2: the frame of the screens and the home screen', phase: 'Frame and home', agentType: 'implementer', schema: SCHEMA })
return { first, second }
