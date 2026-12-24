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
  name: 'm4-wave-3-g-corrections',
  description: 'Milestone M4, third wave, task G, corrections after its four reviews (decision D51): two implementers on Opus 5.5, one after the other in the worktree of the task: the wall test, then the frame and the home screen',
  phases: [
    { title: 'Wall', detail: 'every file of lib/ read as a screen but four places; every unresolved access refused; one fixture per form; the seam of the deletions held' },
    { title: 'Frame and home', detail: 'the reading order of a unit card, the tests that see the whole screen, the base of a view model, two texts' },
  ],
}

// args: { start }: the head of the branch at the launch (main merged into it).

const ROOT = '/home/arnaud/Code/universal-ccr-checklist'
const WT = ROOT + '/.claude/worktrees/wf_725792d9-b37-1'
const SP = '/tmp/claude-1000/s/825097398976/scratchpad/'
const M4 = 'docs/step-7/reviews/m4/'

const COMMON = (round, at, scratch, reviews, probes) => `You are called as the implementer of this project, for ${round} of the CORRECTION ROUND of task G of the third wave of milestone M4, "Units, cells, settings" (the wall that keeps the screens off the database layer, the frame of the screens, the home screen). The task was written by two implementers and read by four reviewers; you correct what they found, as the main session decided it (decision D51), and nothing else.

WHERE YOU WORK. You are NOT given a new worktree. Work in the existing worktree of the task: ${WT} (branch worktree-wf_725792d9-b37-1, ${at}, a clean tree; main is an ancestor of it, and main now holds FORMAT.md version 3 and the growth of the checklist file format). YOUR SHELL MAY START IN ANOTHER FOLDER: go into that worktree first, and check "git rev-parse --show-toplevel" and "git branch --show-current" before any change. New commits only: never amend, never a merge, never a push. Commit as soon as a correction stands.

DO NOT CALL THE "advisor" TOOL, at any moment, even if your instructions suggest it: it runs on another model and Arnaud has asked that sub-agents never use it. Decide by yourself and report.

YOUR SCRATCH FOLDER: ${scratch} (create it). Never write or delete anything else under /tmp, and never write in the main checkout ${ROOT} nor in another worktree. /tmp is a memory disk with a quota: keep at most one copy of the project in your scratch folder, and delete its build and .dart_tool folders when you have finished.

READ FIRST, in your worktree: DECISION D51 of docs/step-7/decisions.md (the last row of its table: your specification, letter by letter), with D44 to D49 above it; the reviews: ${reviews} (each finding has its evidence and the correction its reviewer recommends); the brief of the task, tools/workflows/m4-wave-3-g.js, whose rules hold (nothing about rebreathers from memory; a test names a requirement only beside its sentence, word for word; "present behaviour, not decided" for what rests on an open question; every text a diver reads is a draft, in the five files of lib/l10n; Arnaud is asked nothing about engineering or presentation, decision D20; an existing test that your change breaks is corrected in the lines that your change makes wrong only, never weakened).
The probes and fault scripts of the reviewers may still be on this machine, read only: ${probes}. Copy the ones that proved a finding into your scratch folder, run them again on your last commit, and say what each gives now; if a file is gone, rebuild it from the text of its review.

FOR EACH CORRECTION: a test that fails without it (the fault of the reviewer, made in a copy in your scratch folder, and what the test printed). tools/check.sh must exit 0 on your last commit, with a clean tree, before you report.

Final report: tools/check.sh (last lines, exit code); the line of "python3 -I tools/gate.py M4"; the commit you started from and each commit you made; git status --short; each numbered correction below: done (commit, test, what the fault printed, what the reviewer's probe gives now), or not done and why; "Decisions taken"; what changes in the section "For tasks H and I" of ${M4}wave-3-report-g-frame-and-home.md, written whole for the lines that change (H and I are cut from it); "What I did not do"; "Questions for Arnaud" (a diving question only, or "none").
`

const WALL = COMMON('the FIRST of two rounds (the wall test)', 'at ' + args.start, SP + 'm4w3-g-wall-2',
  M4 + 'wave-3-review-g-wall.md (called WALL below) and, for the seam, ' + M4 + 'wave-3-review-g-frame.md',
  SP + 'rv-g-wall (its probes P1 to P13 and its 21 faults)') + `
YOUR FILES: test/data/repositories/wall.dart, screens_reach_the_repositories_test.dart and its fixtures; docs/step-7/database.md, the paragraph "A screen imports the repositories, never the layer"; and a file of lib/ ONLY where the wider test now refuses something that lib/ really does and the correction is a private name, a narrower export or a narrower type (say each one; if it is more than that, stop on that point and report). A second implementer comes after you in this worktree for the frame and the home screen: do not touch lib/ui, lib/widgets, lib/navigation, lib/l10n or their tests beyond what a refusal of your test forces, and say in your report whatever your test now asks of its files.

THE CORRECTIONS.
1. (D51 (a); WALL M2) Which files are screens: EVERY file of lib/ is read under the rules of a screen, except lib/data/, lib/startup/, lib/reminders/ and lib/main.dart; a new folder of lib/ is then a screen by default. From lib/startup a screen may import application_data.dart only (the rules of a file that a screen may import apply to it); no screen imports a file of lib/reminders. lib/app.dart is read as a screen: if it does today something that the rules refuse (it receives the application data: say exactly what, with the line), make the narrowest named exception, in the test, with its reason in a comment and a test that no other name is excepted, as the first round did for the four names of the opened data. The probes P1 to P5, P9, P12 and P13 of WALL are fixtures and each is refused.
2. (D51 (b); WALL M1) Under the screens, every member access whose element the analyzer does not resolve is refused (method call, property access, prefixed identifier, index, operator, a field of a pattern, an assignment), with the other forms that WALL found: an object pattern of type dynamic, a type parameter bounded by dynamic or Function, Function.apply. The probes P6, P7 and P8 are fixtures and each is refused. The real files of lib/ still pass: if one does not, it is a finding to correct or to report, not a rule to loosen.
3. (D51 (c); WALL S1) Each form that database.md lists has ONE fixture of its own, and the test compares what the check finds with what is expected by its kind, its detail and its line, not by a set of kinds: a check that is removed, narrowed or made to look at the wrong node must fail a test. The reviewer made 21 faults in the test's own code and 20 passed: make them again (its list is in WALL, point 3; its script may be in its scratch folder) and say for each which test fails now. Those that still pass are listed with the reason.
4. (D51 (d); WALL S2; decision D45 (o)) A screen deletes a unit or a cell only through the seam of the frame: under the screens, a call or a tear-off of deleteUnit or deleteCell of the repository is refused everywhere but in lib/ui/common/diver_deletions.dart, as the test already does for editLevel and resetLevel and level_editor.dart. Fixtures for the call and the tear-off.
5. The loop over the real files of lib/ reports every file that fails, not the first only.
6. (D51 (e); WALL M3 and point 7) database.md, the paragraph: each sentence is what the test holds now; the gaps that are left are named, no fewer than the review found and you could not close.
`

const FRAME = (first) => COMMON('the SECOND of two rounds (the frame and the home screen)', 'the first round of this correction ended at ' + first.end_commit, SP + 'm4w3-g-2',
  M4 + 'wave-3-review-g-a11y.md (called A11Y below), ' + M4 + 'wave-3-review-g-frame.md (called FRAME below) and ' + M4 + 'wave-3-review-g-domain.md (called DOMAIN below)',
  SP + 'rv-g-a11y (its faults F1 to F13 and its probes), ' + SP + 'rv-g-frame (scripts/faults.py with M1 to M10 and O1 to O17, the probes P1 to P8) and ' + SP + 'rv-g-domain') + `
YOUR FILES: lib/ui/**, lib/widgets/**, lib/navigation/**, lib/app.dart, lib/core/dates/app_day.dart, lib/l10n (the keys of task G only), test/ui/**, test/widgets/**, test/navigation/**, test/support/**, test/startup/home_cells_test.dart, test/core/dates/**. Not the wall test (the first round corrected it; its report is at the end of this brief: your screens must pass it as it is now, and it now reads lib/app.dart and every folder of lib/ as a screen), not lib/data, lib/rules, lib/reminders.

THE CORRECTIONS.
1. (D51 (f); A11Y, must 1) The card of a unit on the home screen is read by a screen reader IN ORDER: the unit (its name, its model, "default unit", the draft notice), then each position with its cell and the warnings of THAT cell, the level word with each warning; the card stays one target that opens the unit, with a label that says so. Tests that read the semantics tree of a card with: no warning; one info; a warning that is "at least" its level; "cannot be judged"; the draft notice; two cells with one warning each (each warning is read with its own cell). The reviewer's fault F4 (the merge of the card replaced by a plain node) must fail a test. Write the shared part so that the screen of a unit of task I reuses it (D44 (x)), and say how in your report.
2. (D51 (g); A11Y, must 2 and 3, and its later points) test/ui/screens_test.dart and the screen_cases files: the contrast and the size of the targets are checked on EVERY part of each screen (scrolled step by step, or in a view tall enough), by a check that does not depend on finding a text inside a merged label; one case shows the notice on translations (the phone in German) so that its button is checked; a test fails when a screen of a route file (home, settings, units) is in no case; the three stub screens have their cases; the 200% case of the home screen has long unit and model names, five positions and three warnings on one cell, and a test fails when a text of the card is cut. The faults F3, F5 and F13 must each fail a test.
3. (D51 (j); A11Y, later points; DOMAIN S2, R1, R2) Tests: the draft notice is in the style of a warning, never of the critical level (F10); the band of a level has the accent of its level (F9); "Add a unit" has the full width (F7); the rows of the models open nothing (F8); the headers are headers for a screen reader (F11); the notice on translations is asserted in the style of an info; the test of CHK-01c says in its name that it proves the home part only; "nothing the day before" of the CHK-43 test counts every box, a neutral one included; CHK-44 on the shipped files runs in the four themes.
4. (D51 (h); FRAME S2, S4, R1, R2) lib/ui/common/reading_view_model.dart: a view model that reads one row (a unit, a cell, a level) stops reading for good once a read says that the row is gone, and shows "gone" (a latch in the base, with its test: after "gone", a signal reads nothing, also when a new row takes the same number); the signals that arrive while a read runs give ONE more read when it ends (the reviewer's probes P1 and P1b: ten signals, two reads; the screen does not stay on "loading" for ever); the change subscription has an onError that gives a failed read (probe P2); an older read that FAILS after a newer one succeeded changes nothing (fault O1 must fail a test); the day is no longer listened to after dispose, proved by counting the listeners (fault O3 must fail a test).
5. (D51 (h); FRAME S3, R4, R5, S4) The fakes of test/support behave as the repositories do: the level that is gone raises the typed exception of a row that is gone; the change stream of the fake editor gives the changes of the levels only; a read is not counted among the writes. A ScreenCase takes a clock, so that a case that shows a date does not run on the real day. A route opened with wrong arguments, or an unknown route, is harmless in a release (it shows the home screen or a neutral page; no exception at the caller); the test of the deep link also tries a route that exists (fault O15 must fail it).
6. (D51 (k); FRAME S1) lib/ui/common/diver_deletions.dart: the interface says that a call returns normally once the deletion is KEPT, whatever the phone then fails to cancel (wave 4 logs that error by its type and does not throw it), so that a screen never shows "could not be saved" for a deletion that was saved. A test with a fake seam whose implementation meets an error after the deletion.
7. (D51 (i); DOMAIN S1, R4, R6) The texts, in the five files: in English, French and Spanish the sentence of a limit that is near puts the date first ("on {date} it reaches {limit} from its installation", and the same for the manufacture), as the German and the Polish already do, so that the date is not read as the date of the installation; "(edited)" stands beside the number that the diver edited, not after the sentence (D44 (h)); the description of the key of the notice on translations names text TX9 of the sheet. They stay drafts. Give the table of every text that changed, in the five languages, before and after.
8. Nothing that was right may move: the faults M1 to M10 and O2, O4 to O14, O16 of FRAME each still fail a test; the home tests on the shipped files pass with the days and the numbers read from the repository.

THE REPORT OF THE FIRST ROUND OF THIS CORRECTION:
${first.report}
`

const SCHEMA = {
  type: 'object',
  properties: {
    start_commit: { type: 'string' },
    end_commit: { type: 'string' },
    check_exit_code: { type: 'integer' },
    gate_m4_line: { type: 'string' },
    advisor_called: { type: 'boolean' },
    stopped: { type: 'boolean', description: 'true ONLY if you stopped before the end on a point that needs the main session; false when every correction was done or reported as not done with its reason' },
    stopped_on: { type: 'string', description: 'empty unless stopped is true' },
    report: { type: 'string', description: 'the whole final report, in markdown' },
  },
  required: ['end_commit', 'check_exit_code', 'stopped', 'report'],
}

phase('Wall')
const first = await agent(WALL, { label: 'implementer G (corrections), round 1: the wall test', phase: 'Wall', agentType: 'implementer', schema: SCHEMA })
if (!first || first.check_exit_code !== 0 || first.stopped) {
  log('Round 1 did not end clean: round 2 (the frame and the home screen) is NOT started')
  return { first, second: null }
}
phase('Frame and home')
const second = await agent(FRAME(first), { label: 'implementer G (corrections), round 2: the frame and the home screen', phase: 'Frame and home', agentType: 'implementer', schema: SCHEMA })
return { first, second }
