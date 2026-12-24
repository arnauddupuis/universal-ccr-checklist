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
  name: 'm4-wave-4-j-and-sidewinder-tests',
  description: 'Milestone M4, wave 4, task J (the cell reminders wired into the application: two implementers one after the other in one new worktree) and, beside it, the tests of the rules that follow the Sidewinder sheet after the answers of Arnaud to Q41 to Q46 (one implementer in its own new worktree); all on Opus 5.5',
  phases: [
    { title: 'J', detail: 'part 1: one scheduler built by the start-up, the deletions through it, the frame interface and its runner, the reminder texts, the wiring test; part 2: the touch route, the wall fixtures, the order cancel-then-forget, the integration test of the gate, the documents' },
    { title: 'Sidewinder tests', detail: 'the sheet of the third round committed as given, then the tests on the shipped files follow it' },
  ],
}

// args: { main: the commit of main at the launch }

const ROOT = '/home/arnaud/Code/universal-ccr-checklist'
const SP = '/tmp/claude-1000/s/999080772659/scratchpad/'
const M4 = 'docs/step-7/reviews/m4/'

const NEW_WORKTREE = `You work in a NEW git worktree of your own, cut from main at ${args.main}. Check first "git rev-parse --show-toplevel", "git branch --show-current" and that ${args.main} is an ancestor of your HEAD. A new worktree has no packages and no generated code: tools/check.sh makes them (run it once before any change, and report its exit code).`

const RULES = (where, scratch) => `${where} Flutter is /home/arnaud/Local_Installs/flutter/bin/flutter (not on PATH).

DO NOT CALL THE "advisor" TOOL, at any moment, even if your instructions suggest it: it runs on another model and Arnaud has asked that sub-agents never use it. Decide by yourself and report.

YOUR SCRATCH FOLDER, yours alone: ${scratch} (create it). Every copy, fault and log goes there. Never write or delete anything else under /tmp, and never write in the main checkout ${ROOT} nor in another worktree: every path you write starts with your worktree or with your scratch folder. /tmp is a memory disk with a quota: keep at most ONE copy of the project in your scratch folder, and delete its build and .dart_tool folders when you have finished.

RULES THAT HOLD. You commit on the branch of your worktree only (new commits; never amend, never a merge, never a push, and no git command that rewrites a file: to undo an edit of yours, edit the file back); commit as soon as a part stands. NOTHING FROM MEMORY: no limit, level, duration, age, unit or sentence about rebreathers or cells comes from you; every domain value is read from the repositories, the generated files or the rules, and a test computes an expected day or level from them or reads it from the quoted sentence of REQUIREMENTS.md, never types it. A test that proves a requirement names it beside the sentence of REQUIREMENTS.md that it quotes, word for word ("python3 -I tools/gate.py M4"); never name a requirement that the test does not prove; where a sentence has several parts and your test proves one, its name says which. Where what you build rests on a question that Arnaud has not answered, build what the code does today and name the test "present behaviour, not decided". Arnaud, the domain expert, has asked for fewer questions (decision D20 of docs/step-7/decisions.md): a point of engineering or of presentation is a decision that you take and list under "Decisions taken", never a question for him; only a diving question that no file answers goes under "Questions for Arnaud". The decisions of docs/step-7/decisions.md are choices of the main session, not requirements: follow them, and where one cannot hold, stop on that point and say why.
An existing test that your change breaks is yours to correct: only the lines that your change makes wrong, never an assertion weakened, each listed in your report with its reason. tools/check.sh must exit 0 on your last commit, with a clean tree, before you report. For each thing you build, a test that fails without it: make the faults in the copy of your scratch folder and say what each test printed.
`

const J_HEAD = (where, part) => `You are called as the implementer of this project, for TASK J of the fourth and last wave of milestone M4, "Units, cells, settings" (docs/step-5/plan.md, "Milestones", row M4; docs/step-7/gates.md, row M4): THE CELL REMINDERS WIRED INTO THE APPLICATION. The scheduler (lib/reminders, wave 2), the notification plumbing (lib/platform/notifications, wave 1) and the screens (wave 3) are on main; nothing runs the scheduler yet. The task is done by TWO implementers one after the other in ONE worktree: ${part} A small task K follows task J (the sentence of explanation of the permission on the screen of a unit, and the section of the settings): it is NOT yours, but it builds on the interface of the frame that part 1 makes. Another implementer works at the same time in ANOTHER worktree on the tests that follow the Sidewinder content sheet (test/rules, test/data/format, tools/content/tests): none of its files is yours; if a test of YOUR folders reads the shipped Sidewinder file (test/startup/home_cells_test.dart and integration_test/durable_saving_test.dart name it), do not change the lines that depend on the content of that sheet: that implementer corrects them on its branch.

${RULES(where, SP + 'm4w4-j')}
READ FIRST, in your worktree:
- REQUIREMENTS.md, whole;
- THE MAP OF THE WAVE, whole: ${M4}wave-4-map.md. A planning agent wrote it on the code as it is now: what exists (section A, with files and lines), the work items W1 to W12 with the decision behind each, their files, their tests and what can go wrong (section B), the cut (section C: you are J), what the device test needs from the code (section D). It is your working plan. It is not a requirement: where the code shows that the map is wrong, follow the code and say so in your report;
- DECISION D59 of docs/step-7/decisions.md: the main session's answers to the open points of the map; it wins over the map. Then the decisions that the map quotes: D40 (l), D41, D43 (w), (ac), (ae), D44 (z), D45 (a), (c), (o), (p), (q), (s), D48 (d), D49 (b), D51 (k), D53 (c), (d), D55 (a) to (d), D56 "Kept", D58 (d);
- docs/step-7/cell-reminders.md, docs/step-7/database.md ("How wave 4 wires the scheduler" and "A screen imports the repositories, never the layer"), docs/step-7/shell-settings.md, ${M4}wave-3-for-h-and-i.md (the frame), ${M4}device-probe-of-the-restart.md.

THE FILES OF TASK J (the table of section C of the map, row J; each part takes those of its items): lib/startup/start_up.dart, lib/startup/cell_reminders_wiring.dart (new), lib/startup/cell_reminder_texts.dart (new), lib/app.dart, lib/ui/common/cell_reminders.dart (new), lib/ui/common/cell_reminders_runner.dart (new), lib/navigation/app_navigation.dart, lib/platform/notifications/**, the five files of lib/l10n (the keys of a reminder only, prefix "reminder", after an anchor of their own; NOT the keys of the permission nor of the settings, which are K's), test/startup/**, test/support/app_fixtures.dart, the tests of the navigation and of the frame that the touch route changes, test/ui/common/** for the runner, test/platform/notifications/**, test/data/repositories/wall.dart with its test and its fixtures, test/reminders/**, integration_test/cell_notification_test.dart, integration_test/durable_saving_test.dart (only what the stop of the wiring needs), docs/step-7/cell-reminders.md, docs/step-7/database.md, docs/step-7/shell-settings.md. You do NOT touch lib/reminders (the scheduler is right as it is: if the wiring needs a change in it, stop on that point and report), lib/ui/units, lib/ui/cells, lib/ui/settings, lib/ui/levels, lib/rules, lib/data, test/rules, the content sheets.

THE WALL. test/data/repositories/screens_reach_the_repositories_test.dart reads every file of lib/ that is not the layer as a screen, lib/app.dart included: no screen imports lib/reminders, nor a file of lib/startup other than application_data.dart. The wiring passes it AS IT IS, by the interface of the frame; it is never loosened.
`

const J1 = J_HEAD(NEW_WORKTREE, 'YOU ARE PART 1 (the wiring itself: the items W1, W2, W3, W5, W7 and W8 of the map); a second implementer then takes, in your worktree, the touch route, the fixtures of the wall test, the test of the order "cancel, then forget", the integration test of the gate and the documents (W6, W9 to W12): leave those to it.') + `
WHAT YOU BUILD (the items of the map, with D59):
1. W1 and W2. ONE scheduler for the process, built by the start-up over the opened data, our notification interface and the texts of the language shown; it captures no BuildContext. The deletions of a unit and of a cell go THROUGH it: the start-up builds the frame's DiverDeletions over the scheduler and always hands it to the application (the application keeps its fallback for the widget tests: D59 (b); a test of startApplication holds that production gets the start-up's, D55 (c)). An error of the phone after a deletion was kept is logged once, by type, and the call returns normally (D51 (k)). No log line per pass (D59 (g)); a stop() that waits for the pass in progress, called by the tests that close the data.
2. W3. The interface of the frame, lib/ui/common/cell_reminders.dart (a status that a screen can watch: permitted or not, and how many reminders wait for the permission; a pass in the language shown; ask the permission, then a pass; open the notification settings of Android; the units touched), with a plain implementation for the widget tests; and the runner, a widget below MaterialApp and above the gate of the disclaimer (D59 (c)), which runs a pass once the shell settings are loaded, again when the language shown changes (compare the locales: a change of theme is not one), and on the return to the foreground. The wiring follows the change signal of the database itself, after its first pass. The runner does NOT yet act on a touch of a notification (part 2), but the interface already gives the stream of the units touched, and the wiring already listens ONCE to the touches of our notification interface and calls its start() at the first pass. The interface is what part 2 and task K build on: its doc comments say exactly what each member does, when the status changes, and what a screen may and may not do with it.
3. W7 and W8. The texts of a reminder in the five files, all drafts, as D59 (d) and the table of the map give them (the channel, the title, the sentence of each kind of limit with and without a date); the adapter that builds them is not a screen and lib/reminders stays without a word; a sentence is ONE text with its placeholders, never two texts joined in the code. Our notification interface gains openSettings() and active(), in the plugin and in the fake (D59 (h)), with their tests.
4. W5. The wiring test on a real database seeded from the shipped files, with the real cell types as they apply now (an edited level, and an edit set aside), the real deleteCell and deleteUnit, a refused deletion that cancels nothing: every expected day is computed by the rules in the test, none typed; it names CHK-19 beside its sentence for the part "as a notification". The tests of the runner with a fake of the interface.
5. If the fixture p4 of the wall test fails only because lib/app.dart moved (the map, A.9 and W9), make it compute its expected line from its copy, as W9 (2) says, and tell part 2 that it is done; the other two fixtures are part 2's.

FAULTS: at least eight, among them: a second scheduler built for the deletions; the fallback deletions handed over in production; a pass before the settings are loaded; no pass on a change of the language; a pass on a change of theme; a deletion that cancels before it is kept; a text of a reminder joined in the code from two texts; the runner placed under the gate.

Final report: tools/check.sh (last lines, exit code); the line of "python3 -I tools/gate.py M4"; your worktree path, your branch, the commit you started from and each commit you made; git status --short; what you built, item by item, with the commit and the tests; where you left the map, and why; the requirements that your tests now prove, each with its test; the faults and what each printed; the table of the new texts in the five languages; "FOR PART 2 AND FOR TASK K": the interface as built, member by member, with an example of a screen that watches the status and asks the permission, the provider that gives it, how a widget test fakes it, how the units touched reach the runner, what the start-up exposes for the integration test of the gate (the reports of the passes, stop()), and the anchors of the .arb files; "Decisions taken"; the changes you need in files that are not yours; "What I did not do"; "Questions for Arnaud" (a diving question only, or "none").
`

const J2 = (first) => J_HEAD(`You are NOT given a new worktree: you continue in the worktree of part 1: ${first.worktree} (branch ${first.branch}, at ${first.end_commit}; it reported tools/check.sh at exit ${first.check_exit_code}). YOUR SHELL MAY START IN ANOTHER FOLDER: go into that worktree first, and check "git rev-parse --show-toplevel", "git branch --show-current", "git rev-parse HEAD" and "git status --short" (clean) before any change. No other agent works in it now: if a commit or an edit that is not yours appears while you work, stop and report. The worktree already has its packages and generated code; run tools/check.sh once before any change and report its exit code: if it does not exit 0, that is said first, and you correct what part 1 left before your own items.`, 'YOU ARE PART 2 (the items W6, W9, W10, W11 and W12 of the map); part 1 built the wiring itself (W1, W2, W3, W5, W7, W8) and its report is at the end of this brief: trust none of its claims, read its code.') + `
WHAT YOU BUILD (the items of the map, with D59):
1. W6. A touch on a notification opens the screen of its unit ON TOP of what is shown, and does nothing when that unit is already on top (D59 (e)); a form or a dialog under it keeps what was typed and the outcome of a save that runs; the touch that launched the application is delivered after the first frame; a touch whose text is not "unit/<id>" opens nothing; a unit that is gone shows the screen's own "gone" state. A save of the dialog of a level that fails after the touch is still said in the dialog when the diver comes back (decision D58 (d)); a touch while the disclaimer is shown is seen after "Accept". The frame's openUnitFromNotification and its tests change with it; the runner of part 1 listens to the units touched.
2. W9. The three fixtures of the wall test of D55 (d) (the one of the copy of lib/app.dart may already be done by part 1), with no rule loosened and no exception added; the paragraph of database.md on lib/app.dart says what is true.
3. W10. The test of the order "cancel, then forget" (D49 (b)) in test/reminders, and its sentence in cell-reminders.md. You change no line of lib/reminders.
4. W11. integration_test/cell_notification_test.dart becomes the test of the gate, in phases chosen by a dart-define, as section D of the map describes (D.1 says what it must print and expose so that a device tester can follow the sequence D.2 and observe the two sequences of D.3); on the Linux target of tools/check.sh its default phase runs on the fake. You start no device. No domain number is typed in it: the day of a reminder is read from the row or computed by the rules.
5. W12. The three documents say what is built (cell-reminders.md no longer tells a screen to call the scheduler; database.md, "How wave 4 wires the scheduler"; shell-settings.md, the run on a change of the language).
6. A reading of part 1 as its first reviewer: whatever you find wrong in its wiring while you build on it, you correct with a test, in a commit of its own, and list in your report under "What I corrected of part 1".

FAULTS: at least eight, among them: the touch route that removes the routes again; the same unit pushed twice; a touch delivered before the first frame; "forget, then cancel"; the gate test that passes with no pending notification; a fixture of the wall test that no longer fails on the import it guards.

Final report (the report of the WHOLE task J for the reviewers: your part in full, and one paragraph on part 1 with its commits): tools/check.sh (last lines, exit code); the line of "python3 -I tools/gate.py M4"; the worktree path, the branch, the commit of main it was cut from, each commit of part 1 and each commit of yours; git status --short; what you built, item by item, with the commit and the tests; "What I corrected of part 1"; where you left the map, and why; the requirements that the tests of the task now prove, each with its test; the faults and what each printed; the table of the new texts in the five languages (part 1's, checked by you against the five files); "FOR TASK K": the interface as it stands, member by member, with the example of a screen, the provider and the fake; "FOR THE DEVICE TESTER": the exact commands of each phase of the gate test and the line each prints; "Decisions taken"; the changes you need in files that are not yours; "What I did not do"; "Questions for Arnaud" (a diving question only, or "none").

THE REPORT OF PART 1:
${first.report}
`

const GIVE = SP + 'sw3/give/'

const SW = `You are called as the implementer of this project, for ONE TASK beside milestone M4: THE TESTS THAT READ THE SHIPPED SIDEWINDER FILE FOLLOW ITS CONTENT SHEET, after the third round on the answers of Arnaud. Two other implementers work at the same time in ANOTHER worktree on the cell reminders (lib/startup, lib/app.dart, lib/navigation, lib/platform, test/startup, test/reminders, test/support, integration_test, the wall test): those files are theirs. Two tests of their folders read the shipped Sidewinder file (test/startup/home_cells_test.dart and integration_test/durable_saving_test.dart): if the new sheet breaks one, you correct ONLY the lines that the sheet makes wrong, list each in your report with its reason, and touch nothing else in those folders.

${RULES(NEW_WORKTREE, SP + 'sw3-tests')}
THE STATE. Arnaud, the domain expert, answered questions Q41 to Q46 of the Sidewinder sheet on 2026-12-07. A content-drafter wrote what his answers decide and two domain-checkers found nothing to correct (docs/step-7/reviews/sidewinder-answers-3/: the four reports; decision D57 of docs/step-7/decisions.md). The sheet of that round is NOT on main: main holds the sheet with his six lines only. It is given to you as two files, read only: ${GIVE}sidewinder.md (the sheet) and ${GIVE}sidewinder.view.md (its reading copy).

WHAT YOU DO, in this order:
1. Run tools/check.sh in your new worktree: exit 0 is expected (report it).
2. Copy the two given files over docs/content/sidewinder.md and docs/step-7/views/sidewinder.view.md of your worktree, byte for byte ("cmp" each with its source), and commit them alone, unchanged, as your first commit. You never edit a content sheet nor a reading copy: if a test can only pass with a change of the sheet, stop on that point and report. The reading copy was generated from the sheet by the main session and compared; if tools/check.sh still says "stale reading copy", say it first in your report and commit the copy that the check regenerated as a second commit of its own.
3. Run tools/check.sh: it regenerates assets/checklists from the sheet, and the tests that held the old content fail. That list of failures is your work list: report it whole (each test, what it expected, what the file now gives).
4. Make the tests follow the sheet, each expected value read from the sheet, from the generated file by a reader of its own, or from the quoted sentence of REQUIREMENTS.md, never typed from the failure message. What changed, by decision D57 and the drafter's report (check each against the sheet itself, and report anything that the list misses):
 - column C1 of the worksheet W1: the limit above 13 mV in air is now CRITICAL, and its edge is decided: a reading above the number raises it, the number itself does not (his answers to Q45 and Q46); it was an open level and an open edge (decisions D37, D52 (a), D54 (a)): the tests that held "not judged", "at least" or "may be higher" for it now hold a decided critical warning above 13 mV and nothing at exactly 13 mV;
 - column C3: the limit above 60 mV in oxygen stays a warning, and its edge is decided the same way (nothing at exactly 60 mV);
 - row R12 and its two values V6 and V7 are gone from the list; row R20 keeps its tick, its voltage field and its limit;
 - the planned depth (value V1 of row R4) is optional; the text field of the other mixtures (value V20 of row R17) is required, on a step that stays optional; the ticks of rows R22 and R23 are optional;
 - one question is left open on the sheet (Q9, for the unit of the weight of row R24, which waits for Arnaud's yes to W9 (a)): whatever rests on it stays "present behaviour, not decided".
5. Decision D54 (b), left by the review of the round before (docs/step-7/reviews/sidewinder-answers-2/tests-review.md, "Should be corrected", 1 and 2): the whole-run tests compare the "not judged" entries by key AND place, and assert the warning where every answer raises one; the test of CELL-31 quotes the whole sentence of REQUIREMENTS.md. Do both.
6. A REQUIRED VALUE ON AN OPTIONAL STEP (decision D46 (a), written in docs/content/FORMAT.md and docs/step-7/checklist-format.md by D57 (c)): "a required value belongs to its step: it is asked when the step is marked as passed; on an optional step that is skipped or left unanswered, no value is asked". Find what lib/rules does TODAY with value V20 of row R17 (and V10 of R15) when the step is left unanswered, when it is skipped, and when it is passed with the field empty: write a test for each case on the shipped file. If the rules already follow D46 (a), the tests name it. If they do NOT (a run with R17 left unanswered is refused or judged for its empty field), do not change lib/rules: name the tests "present behaviour, differs from decision D46 (a)" and say it FIRST in your report, with the lines of lib/rules: the main session decides.

YOUR FILES: the two given files (first commit only); the tests that read the shipped files and their fixtures (test/rules/**, test/data/format/**, test/data/seeding/**, tools/content/tests/**, and any other test that your work list shows: say which); the comments or examples of lib/data/format that a test refuses because a number of the sheet now meets them by coincidence (decision D54 (c): reword the comment or the example, never the test). You change no code of lib/ beyond that, no content sheet, no document but your report.

FAULTS, at least ten, each in a COPY of the sheet or of the code in your scratch folder: the level of C1 back to a warning; C1 that raises at exactly 13 mV; C3 that raises at exactly 60 mV; C3 made critical; R12 back in the list; V1 required; V20 optional; the tick of R22 mandatory; a solid state sensor skipped on a column limit (the fault that D54 (b) says passed the whole-run tests); the warning beside a "may be higher" dropped. Say what each test printed.

Final report: tools/check.sh (the first run, the run after the sheet, the last run: last lines and exit code of each); the line of "python3 -I tools/gate.py M3" and of M4; your worktree path, your branch, the commit you started from and each commit you made; git status --short; "cmp" of the two given files with what you committed; the work list of step 3 and what you did with each test; point 6, said first if the rules differ from D46 (a); the faults and what each printed; "Decisions taken"; "What I did not do"; "Questions for Arnaud" (a diving question only, or "none").
`

const SCHEMA = {
  type: 'object',
  properties: {
    worktree: { type: 'string' },
    branch: { type: 'string' },
    start_commit: { type: 'string' },
    end_commit: { type: 'string' },
    check_exit_code: { type: 'integer' },
    gate_m4_line: { type: 'string' },
    advisor_called: { type: 'boolean' },
    stopped: { type: 'boolean', description: 'true ONLY if you stopped before the end on a point that needs the main session' },
    stopped_on: { type: 'string' },
    report: { type: 'string', description: 'the whole final report, in markdown' },
  },
  required: ['worktree', 'branch', 'end_commit', 'check_exit_code', 'stopped', 'report'],
}

const [j, sw] = await parallel([
  async () => {
    const j1 = await agent(J1, { label: 'implementer J, part 1: one scheduler, the deletions, the frame interface, the runner, the texts', phase: 'J', agentType: 'implementer', isolation: 'worktree', schema: SCHEMA })
    if (!j1 || j1.stopped || j1.check_exit_code !== 0) return { j1, j2: null }
    const j2 = await agent(J2(j1), { label: 'implementer J, part 2: the touch route, the wall fixtures, the gate test, the documents', phase: 'J', agentType: 'implementer', schema: SCHEMA })
    return { j1, j2 }
  },
  () => agent(SW, { label: 'implementer: the tests follow the Sidewinder sheet (Q41 to Q46)', phase: 'Sidewinder tests', agentType: 'implementer', isolation: 'worktree', schema: SCHEMA }),
])
return { j, sw }
