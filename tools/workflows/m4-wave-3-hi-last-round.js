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
  name: 'm4-wave-3-hi-last-round',
  description: 'Milestone M4, third wave, tasks H and I, the last small round after the correction review (decision D58): two implementers on Opus 5.5 at the same time, each back in the worktree of its branch',
  phases: [
    { title: 'Last round', detail: 'H: the settings read in order with one unit, the running save of the dialog, three tests; I: the age limits read after their heading, a deletion that ends, the date error, the missing tests' },
  ],
}

// args: { h, i }: the head of each branch at the launch (main at de70a39 is an ancestor of both).

const ROOT = '/home/arnaud/Code/universal-ccr-checklist'
const WT = ROOT + '/.claude/worktrees/'
const OLD = '/tmp/claude-1000/s/825097398976/scratchpad/'
const RC = '/tmp/claude-1000/s/999080772659/scratchpad/'
const M4 = ROOT + '/docs/step-7/reviews/m4/'

const COMMON = (letter, worktree, branch, head, scratch, reviews, probes, other) => `You are called as the implementer of this project, for the LAST SMALL ROUND of task ${letter} of the third wave of milestone M4, "Units, cells, settings". The task was written, reviewed by five agents, corrected (decision D56 of docs/step-7/decisions.md), and the correction was reviewed by three agents on the two tasks merged together. Two of them say "merge"; the third found two places where a screen reader reads a row before its heading. The main session decided what this round takes (decision D58, given below letter by letter: it is NOT in your worktree yet). You do what is numbered below, and nothing else. ${other}

WHERE YOU WORK. You are NOT given a new worktree. Work in the existing worktree of the task: ${worktree} (branch ${branch}, at ${head}, a clean tree; main is an ancestor of it). No other agent works in it: if you see a commit or an edit that is not yours appear while you work, stop and report. YOUR SHELL MAY START IN ANOTHER FOLDER: go into that worktree first, and check "git rev-parse --show-toplevel", "git branch --show-current" and "git status --short" before any change. New commits only: never amend, never a merge, never a push, and no git command that rewrites a file (no checkout of a file, no restore, no stash, no reset: to undo an edit, edit the file back). Commit as soon as a correction stands.

DO NOT CALL THE "advisor" TOOL, at any moment, even if your instructions suggest it: it runs on another model and Arnaud has asked that sub-agents never use it. Decide by yourself and report.

YOUR SCRATCH FOLDER: ${scratch} (it holds the logs and fault scripts of the earlier rounds; you may use them). Never write or delete anything else under /tmp, and never write in the main checkout ${ROOT} nor in another worktree. /tmp is a memory disk with a quota: keep at most one copy of the project in your scratch folder (bring it to the state of your worktree before any run in it), and delete its build and .dart_tool folders when you have finished.

READ FIRST: the reviews of the correction, in the MAIN checkout, read only (they are not committed yet): ${reviews}. Each finding has its evidence, the probe that showed it and the correction its reviewer recommends. The probes and faults of those reviewers are on this machine, read only: ${probes}. Copy what proved a finding into your scratch folder and run it again on your last commit. Then, in your worktree: decision D56 with D44 and D51 to D55, and the brief of the round before, tools/workflows/m4-wave-3-hi-corrections.js, whose rules hold: nothing about rebreathers, cells, limits or dates from memory; a test names a requirement only beside its sentence, word for word; every text a diver reads is a draft, in the FIVE files of lib/l10n, under the prefixes of your task, with the mark of a draft; Arnaud is asked nothing about engineering or presentation (decision D20); the wall test is never loosened; an existing test that your change breaks is corrected in the lines that your change makes wrong only, never weakened.

FOR EACH NUMBERED POINT: a test that fails without it (the fault or the probe of the reviewer, run in the copy of your scratch folder, and what the test printed). tools/check.sh must exit 0 on your last commit, with a clean tree, before you report; if it fails for a reason that is not in your files, say exactly which line fails and stop there.

Final report (short): tools/check.sh (last lines, exit code); the line of "python3 -I tools/gate.py M4"; the commit you started from and each commit you made; git status --short; each numbered point: done (commit, test, what the fault or the probe printed) or not done and why; every text that changed or is new, in the five languages, before and after; "Decisions taken"; "What I did not do"; "Questions for Arnaud" (a diving question only, or "none"). In the structured answer, "stopped" is true ONLY if you stopped before the end on a point that needs the main session.
`

const H = COMMON('H (the settings and the editor of the levels)', WT + 'wf_783ee934-979-1', 'worktree-wf_783ee934-979-1', args.h, OLD + 'm4w3-h',
  M4 + 'wave-3-correction-review-hi-a11y.md (called A11Y below: its points on the settings and on the dialog of a level) and ' + M4 + 'wave-3-correction-review-h.md (called H)',
  RC + 'rc-a11y (sem.txt and sem-rect.txt are its dumps of the semantics; n-faults.out, h-faults.out, x-faults.out) and ' + RC + 'rc-h (probes/, my_faults.py, p-*.log)',
  'The files of task I that are in your worktree (lib/ui/units/**, lib/ui/cells/**, lib/widgets/**, their tests) are an OLD copy of that task and are NOT yours: another implementer works on task I in its own worktree at the same time; change no line of them.') + `
YOUR FILES: lib/ui/settings/**, lib/ui/levels/**, test/ui/settings/**, test/ui/levels/**, test/ui/screen_cases/settings_cases.dart, your keys in the five files of lib/l10n.

THE POINTS.
1. (D58 (a); A11Y, "Must" 1) On the settings with ONE unit and none archived, the most common state, the row of the unit is a node of its own and is read AFTER the heading "Your units"; "Add a unit", "Default unit" and their sentences are read in the order drawn, none as a child of the row. The row "Levels of the cell types" has the same fault: it is a node of its own, and the heading of the reminders and its text are not its children. The test of the order of the nodes (test/ui/settings/settings_screen_test.dart) reads the whole screen in the state with one unit and in the state with none, beside the state with two that it already reads. The reviewer's probe gives the right order in English and in German; a fault that removes the node of the row fails the test.
2. (D58 (c); H, S1, first part) The dialog of a level shows that a save runs: while it runs, the button "Save" says so (a text of a running save in place of its label, as the forms of task I do with their wide button; a new key under your prefix, or the shared one if the frame has one: look before adding), and a screen reader still reads it as a button with a name. No time limit is added: that is decided in wave 4. A test with a held write; a fault that drops the running state fails it.
3. (D58 (c); H, S3 and R1) Three tests that the reviewer's faults showed missing: with exactly ONE archived unit the row "Archived units (1)" is shown (fault X7), and on a real database seeded from the shipped files the count is read after each step of archive, archive, bring back, bring back (the reviewer's probe is ready to adapt: rc-h/probes); after a save that fails, the number that the diver typed is still in the field (fault X5: one expectation in case (C) of level_dialog_save_test.dart); the done key of the keyboard saves (fault X13).
4. Nothing that was right may move: the faults of the earlier rounds that failed a test still fail (run the fault script of the round before again, or say which you ran).
`

const I = COMMON('I (the units and the cells)', WT + 'wf_783ee934-979-2', 'worktree-wf_783ee934-979-2', args.i, OLD + 'm4w3-i',
  M4 + 'wave-3-correction-review-hi-a11y.md (called A11Y below: its points on the units, the cells and the date fields) and ' + M4 + 'wave-3-correction-review-i.md (called I)',
  RC + 'rc-a11y (sem.txt and sem-rect.txt are its dumps of the semantics; n-faults.out, i-faults.out, x-faults.out) and ' + RC + 'rc-i (its probes P1 to P7 and its faults R1 to R10)',
  'Another implementer works on task H (the settings and the editor of the levels) in its own worktree at the same time: you never touch lib/ui/settings, lib/ui/levels or their tests, and you do not rename what the settings call (AppNavigator and AppNavigation methods, UnitsRoutes.openArchivedUnits, ArchivedUnitsScreen).') + `
YOUR FILES: lib/ui/units/**, lib/ui/cells/**, lib/widgets/manufacture_date_field/**, lib/widgets/date_field/**, lib/navigation/routes/units_routes.dart, test/ui/units/**, test/ui/cells/**, test/widgets/**, test/support/units_fixtures.dart, test/ui/screen_cases/units_cases.dart, your keys in the five files of lib/l10n.

THE POINTS.
1. (D58 (a); A11Y, "Must" 2) On the screen of a cell, the age limits are read AFTER their heading "Age limits", each limit as a node of its own (its lines in the order drawn: what it is counted from, the mark of an edited limit, each date with its level), never all the limits merged into one node read before the heading. A test reads the order of the nodes of the whole screen of a cell, for a cell with several limits, one of them edited. These are the dates of the warnings: the test also holds that every date and level drawn is read, none twice, none missing. A fault that removes the node of a limit fails it.
2. (D58 (b); I, S1) While a deletion, or any other write of the screen of a unit or of a cell, runs, the buttons that open another screen ("Correct the unit"; "Correct the cell", "Change the cell", "Remove the cell"; and a row that opens a cell or a form, if it can be touched then) are disabled, so that the screen that closes when the deletion ends is its own, and no form opened meanwhile is closed with what the diver typed in it. Tests with a held delete followed by that touch, on the screen of a unit and on the screen of a cell (the reviewer's probes P4 and P7 give the right thing; a fault that leaves the button enabled fails a test). The comment of the code ("a deletion that ends leaves this screen, never the one under it") is then true.
3. (D58 (c); A11Y, "Should" 2 and 3; D56 (c)) The error under a date field (the shared date field and the manufacture date field) is read ONCE by a screen reader (with its field; the drawn text is not a second node), is announced when it appears, as the field messages of the forms are (a live region), and has the look of those field messages: ONE style for both (the same text style, the same icon size, the same padding), from one shared place of your files. The contrast test of the neutral error in the four themes and the two screen cases of a refused date at 200% still pass and still fail on the reviewers' faults.
4. (D58 (c); I, S3; A11Y, "Should" 4) Tests that the reviewers' faults showed missing: an edited limit counted from the MANUFACTURE date is drawn with its mark of an edited limit (fault R8); a manufacture month ALONE is drawn with the text of a month, tested in French, where the two texts differ (fault R9); the button of a running save keeps a name for a screen reader (its running label), the heading of an option is read once, the error of the manufacture date is the hint of its field (the faults N12, N13, N14 of A11Y).
5. Nothing that was right may move: the two probes of the dates (the typed dates, 20 cases; the cell dates of the domain check) give what they gave; the faults of the earlier rounds that failed a test still fail (run your fault script of the round before again, or say which you ran).
`

const SCHEMA = {
  type: 'object',
  properties: {
    start_commit: { type: 'string' },
    end_commit: { type: 'string' },
    check_exit_code: { type: 'integer' },
    gate_m4_line: { type: 'string' },
    advisor_called: { type: 'boolean' },
    stopped: { type: 'boolean', description: 'true ONLY if you stopped before the end on a point that needs the main session' },
    stopped_on: { type: 'string' },
    report: { type: 'string', description: 'the whole final report, in markdown' },
  },
  required: ['end_commit', 'check_exit_code', 'stopped', 'report'],
}

phase('Last round')
const [h, i] = await parallel([
  () => agent(H, { label: 'implementer H (last round): the settings in order, the running save, three tests', phase: 'Last round', agentType: 'implementer', schema: SCHEMA }),
  () => agent(I, { label: 'implementer I (last round): the age limits in order, a deletion that ends, the date error, the tests', phase: 'Last round', agentType: 'implementer', schema: SCHEMA }),
])
return { h, i }
