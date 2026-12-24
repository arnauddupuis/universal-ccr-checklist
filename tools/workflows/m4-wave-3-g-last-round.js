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
  name: 'm4-wave-3-g-last-round',
  description: 'Milestone M4, third wave, task G, the last small round after the review of its corrections (decision D53): one implementer on Opus 5.5 in the worktree of the task',
  phases: [
    { title: 'Correct', detail: 'the wall test (a crash, lib/data, the seam), the base of a view model, one shared app bar' },
  ],
}

// args: { start }: the head of the branch at the launch (main merged into it).

const ROOT = '/home/arnaud/Code/universal-ccr-checklist'
const WT = ROOT + '/.claude/worktrees/wf_725792d9-b37-1'
const SP = '/tmp/claude-1000/s/825097398976/scratchpad/'
const M4 = 'docs/step-7/reviews/m4/'

const BRIEF = `You are called as the implementer of this project, for the LAST SMALL ROUND of task G of the third wave of milestone M4, "Units, cells, settings" (the wall that keeps the screens off the database layer, the frame of the screens, the home screen). The task was written, reviewed, corrected and reviewed again; you correct what the last two reviews found, as the main session decided it (decision D53), and nothing else. Keep it small. Tasks H and I are cut from this branch as soon as it is merged.

WHERE YOU WORK. You are NOT given a new worktree. Work in the existing worktree of the task: ${WT} (branch worktree-wf_725792d9-b37-1, at ${args.start}, a clean tree; main is an ancestor of it). YOUR SHELL MAY START IN ANOTHER FOLDER: go into that worktree first, and check "git rev-parse --show-toplevel" and "git branch --show-current" before any change. New commits only: never amend, never a merge, never a push, and no git command that rewrites a file (to undo an edit of yours, edit the file back). Commit as soon as a correction stands.

DO NOT CALL THE "advisor" TOOL, at any moment, even if your instructions suggest it: it runs on another model and Arnaud has asked that sub-agents never use it. Decide by yourself and report.

YOUR SCRATCH FOLDER: ${SP}m4w3-g-3 (create it). Never write or delete anything else under /tmp, and never write in the main checkout ${ROOT} nor in another worktree. /tmp is a memory disk with a quota: keep at most one copy of the project in your scratch folder, and delete its build and .dart_tool folders when you have finished.

READ FIRST, in your worktree: DECISION D53 of docs/step-7/decisions.md (the last row of its table: your specification, letter by letter), with D51 above it; the two reviews, ${M4}wave-3-correction-review-g-wall.md (called WALL below) and ${M4}wave-3-correction-review-g-frame.md (called FRAME below): each finding has its evidence and the correction its reviewer recommends; the briefs before this one, tools/workflows/m4-wave-3-g.js and m4-wave-3-g-corrections.js, whose rules hold (nothing about rebreathers from memory; a test names a requirement only beside its sentence; every text a diver reads is a draft, in the five files of lib/l10n; Arnaud is asked nothing about engineering or presentation, decision D20; an existing test that your change breaks is corrected in the lines that your change makes wrong only, never weakened).
The probes and fault scripts of the reviewers may still be on this machine, read only: ${SP}rc-g-wall (probes/, tools/faults.py, the probe fbound.dart and the probes q1 to q4) and ${SP}rc-g-frame (its probes P9, P11, P12, N1). Run again the ones that proved a finding, and say what each gives now; if a file is gone, rebuild it from the text of its review.

FOR EACH CORRECTION: a test that fails without it (the fault or the probe of the reviewer, in a copy in your scratch folder, and what the test printed). tools/check.sh must exit 0 on your last commit, with a clean tree, before you report.

THE CORRECTIONS.
1. (D53 (a); WALL M1) test/data/repositories/wall.dart: a type parameter bounded by itself (T extends Comparable<T>; class N<T extends N<T>>) no longer makes the test recurse without end: the type parameters already visited are remembered. Both forms are fixtures of ordinary code that passes.
2. (D53 (b); WALL S1) The files of lib/data are read under the rules of a screen, except lib/data/db, lib/data/repositories and lib/data/seeding; no screen imports a file of lib/data/seeding. If a real file of lib/data then fails, correct it only where the correction is a typed parameter or a narrower name; otherwise stop on that point and report.
3. (D53 (c); WALL S2) Only lib/app.dart builds the frame's implementation of the deletions (RepositoryDeletions): its constructor called from any other screen is refused, with a fixture.
4. (D53 (e); WALL S4, S5) Fixtures for the three faults that passed (r1: "==" on a dynamic value; r9: a public member of layer type that a class INHERITS; r12: an assertion that the screens read by the test on lib/ include files of lib/core, lib/rules and lib/app.dart), and "call" torn off a value of function type is allowed, with its fixture among the ordinary code.
5. (D53 (d); WALL S2, S3) docs/step-7/database.md, the paragraph of the wall: what the test holds now; the gaps that the review found and that stay (a closure over the layer or over a deletion built by code that is not a screen and handed to a screen; a helper or an extension of lib/data/repositories or of lib/startup/application_data.dart that deletes); and HOW WAVE 4 WIRES THE SCHEDULER WITH NO EXCEPTION: the start-up, which is not a screen and holds the opened data, builds the deletions that go through the scheduler and hands them to lib/app.dart as the frame's interface (DiverDeletions); lib/app.dart imports nothing of lib/reminders. Check with a probe in your copy that this passes the wall as it is, and say what the start-up must hand over. The comment of lib/ui/common/diver_deletions.dart follows.
6. (D53 (f); FRAME must 1, should 3) lib/ui/common/reading_view_model.dart: after an error on the change signal, a new day subscribes again before it reads (the reviewer's probe P9: an error, a new day, then a change: the change gives a read); a change stream that CLOSES is treated like one that fails (probe P12).
7. (D53 (h); FRAME should 2) A base for the view model of ONE row (a unit, a cell, a level), beside the base of a screen that reads: in it, saying when the row is gone is REQUIRED (an abstract member), so that a row view model cannot forget it; a list keeps the plain base. Tests of the base: after "gone", a signal reads nothing, also when a new row takes the same number.
8. (D53 (i); FRAME should 4) AppNavigation.onUnknownRoute shows the home screen and logs ONE fixed warning with the name of the route (never its arguments).
9. (D53 (g); FRAME must 2) ONE shared widget for the bar of a screen, in lib/ui/common: its title wraps (no line limit) and its height follows the size of the text (MediaQuery's text scaler), so that no title is cut at 200% on a phone 360 dp wide; the home screen and the three stubs use it. The title of the HOME screen becomes "CCR Checklist" (REQUIREMENTS.md, "Name": "The name under the icon is "CCR Checklist"."), in the five files of lib/l10n, a draft like the others; the full name "Universal CCR Checklist" stays wherever else it is shown (the disclaimer, the title of the application for the system): change nothing there, and list where it still appears. test/ui/screens_test.dart: the bar is no longer left out of the check of cut texts; a title that is cut fails a test (make one too long in a copy).
10. (D53 (j); FRAME should 1) test/ui/home/home_screen_test.dart: the label that a screen reader is given for the card of a unit equals the texts that the card draws, joined in the order drawn, in the five languages, on the long fixture (the reviewer's fault N1 must fail it).
YOUR FILES: test/data/repositories/wall.dart, screens_reach_the_repositories_test.dart and its fixtures; docs/step-7/database.md (the paragraph of the wall); lib/ui/**, lib/navigation/**, lib/widgets/**, lib/app.dart, lib/l10n (your keys), test/ui/**, test/navigation/**, test/support/**, test/widgets/**. Not lib/data (but correction 2, as said), not lib/rules, lib/reminders, lib/startup.

Final report: tools/check.sh (last lines, exit code); the line of "python3 -I tools/gate.py M4"; the commit you started from and each commit you made; git status --short; each numbered correction: done (commit, test, what the fault or the probe printed) or not done and why; "Decisions taken"; what changes in the section "For tasks H and I" (the base of a row view model, the shared bar, the unknown route, the deletions), written whole for the lines that change, as the main session will give them to H and I; "What I did not do"; "Questions for Arnaud" (a diving question only, or "none").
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

phase('Correct')
const result = await agent(BRIEF, { label: 'implementer G (last round): the wall, the base of a view model, the shared bar', phase: 'Correct', agentType: 'implementer', schema: SCHEMA })
return { result }
