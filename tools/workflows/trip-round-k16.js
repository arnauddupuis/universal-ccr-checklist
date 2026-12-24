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
  name: 'trip-round-k16',
  description: 'Tests only, no package (decisions D102 (d), D107 (d), D108 (c)): the tests that the reviews of the rounds K13 to K15 found missing. No file of lib/ changes. One implementer, one reviewer. Two agents on Opus 5.5, one after the other.',
  phases: [
    { title: 'Round', detail: 'the missing tests of K13 to K15' },
    { title: 'Review', detail: 'one reviewer on the branch' },
  ],
}

// args: { main }   main: the commit of main the round is cut from

const ROOT = '/home/arnaud/Code/universal-ccr-checklist'
const SP = '/tmp/claude-1000/s/999080772659/scratchpad/'
const NO_ADVISOR = `DO NOT CALL THE "advisor" TOOL, at any moment, even if your instructions suggest it: it runs on another model and Arnaud has asked that sub-agents never use it. Decide by yourself and report.`

const SITUATION = `THE SITUATION. Arnaud, the domain expert and the only user so far, is on a dive trip and tests the application on his phone. The rounds K13 to K15 are on main and in the package he was given last (decisions D100 to D108 of docs/step-7/decisions.md): the words of a cell that nears an age limit; every notification of the application in a group of its own kind with its summary (docs/step-7/k14-research.md says why); an alert of a timer already pending for the same moment left alone. Their reviews said "merge" and left, under "Should be corrected", tests that are missing: this round, K16, writes them. IT CHANGES TESTS AND TEST COMMENTS ONLY: no file of lib/ (so nothing a diver sees or records changes, and no package is built). If a test you write FAILS on the code of today, that is a defect of lib/: STOP on that point, keep the failing test OUT of your commits, and report it FIRST with what it printed.`

const SPEC = `WHAT IS DONE (each point: the review that asks it; read that review first):
(a) THE KIND OF A CELL ON THE LINE OF A RUN COMES FROM THE FROZEN CELL TYPES (docs/step-7/reviews/m5/round-k13b-review.md, "Should be corrected" 1): a repository test (beside test/data/repositories/runs_repository_cell_kind_test.dart) where the cell types file FROZEN in the run gives a cell type another kind than the content of today (for instance left open in the frozen file and decided today, and the reverse): the entry of the run carries the FROZEN kind. Build that state honestly (a run started under one seeded content, then another content seeded: test/reminder_lists and test/data/repositories show how a second version is seeded; or the invented files of the existing test); the fault (the kind read from today's cell types) must fail it: what it printed.
(b) test/ui/run/run_warning_nearing_words_test.dart (the same review, 3): only a full stop AT THE END of the words is removed, not every full stop.
(c) THE SUMMARIES OF THE NOTIFICATION GROUPS (docs/step-7/reviews/m5/round-k14c-review.md, "Should be corrected" S-3 and S-4): one pure case of planSummary in test/platform/notifications/notification_groups_test.dart: no child shown, the pending summary ALREADY RIGHT, a child due after now: the plan is none (the fault F2 of that review, a due branch that schedules the right summary again, must fail it); and the contract tests of test/platform/notifications/notifications_test.dart on "a summary is not cancelled while a child is due" also at the moment itself (0 s) and near the end of the margin (29 s), on the fake and on the simulated Android side.
(d) THE MEMORY OF THE TIMER ALERTS IS FORGOTTEN (docs/step-7/reviews/m5/round-k15-review.md, "Should be corrected" 1; lib/startup/timer_alerts_wiring.dart): tests of test/startup/timer_alerts_wiring_test.dart where THE PHONE KEEPS THE ENTRY (for instance a cancel that throws, or a recording double whose cancel leaves the pending entry): after a cancel, after a show, after a cancel of all alerts, the same alert asked again is SET AGAIN (not left alone). The fault 7 of that review (the memory not forgotten) must fail each: what it printed. The same review, 2 and 4, are NOT tests: for each, write ONE test that RECORDS the behaviour of today under a name that says "present behaviour, kept for a later round (decision D108 (c))": a join whose lookup of the run is slower than its limit sets the alert again; and say in your report what each shows.
(e) THE LINE "This database has already been closed" that one run of the whole check printed among the lines of test/ui/units/units_on_data_test.dart (docs/step-7/reviews/m5/round-k13b-report.md, "Checks"): the round K13 corrected the tests that closed their database before a read of the run screen had ended (commit 538d0f6: read what it did); look for the same pattern in the tests of test/ui/units and test/ui/cells (a database closed in a tearDown while a screen still reads); correct the tests where you find it; if you find none after an honest look (say what you ran: the whole check twice, the files alone), report it as not found.
(f) WHAT THE REVIEW OF K12 LEFT (docs/step-7/reviews/m5/round-k12-review.md, "Should be corrected" 5: of decision D69 (d): K1 S3, K4 S3, K4 S4, X S1): each verified in the code of today: done here if it is a test or a comment; reported, not built, if it needs lib/, a content sheet or a device.
NOT IN THIS ROUND: any file of lib/; a content sheet; a .arb file; the manifest.`

const FIX = `You are called as the implementer of this project, for ONE SMALL ROUND, K16 (decisions D102 (d), D107 (d) and D108 (c) of docs/step-7/decisions.md: read D100 to D108).

You work in a NEW git worktree of your own, cut from main at ${args.main}. Check first "git rev-parse --show-toplevel", "git branch --show-current" and that ${args.main} is an ancestor of your HEAD. A new worktree has no packages and no generated code: tools/check.sh makes them (run it once before any change, and report its exit code; never two at the same time, and change no file while one runs). Flutter is /home/arnaud/Local_Installs/flutter/bin/flutter (not on PATH).

${NO_ADVISOR}

YOUR SCRATCH FOLDER, yours alone: ${SP}trip-k16 (create it). Never write or delete anything else under /tmp, and never write in the main checkout ${ROOT} nor in another worktree. At most ONE copy of the project in it; delete the whole copy at the end.

${SITUATION}

RULES THAT HOLD: those of the rounds before, word for word: read tools/workflows/trip-round-k5-part-2.js, the paragraph "RULES THAT HOLD" of its constant FIX (commits on your branch only, new commits, no git command that rewrites a file; COMMIT AS SOON AS A LETTER STANDS: an agent cut by the usage limit keeps only its commits; nothing from memory; the wall tests never loosened; an existing test corrected in its wrong lines only, each listed with its reason; tools/check.sh at exit 0 on your last commit with a clean tree). YOU CHANGE NO FILE OF lib/: "git diff --stat ${args.main} HEAD -- lib assets android pubspec.yaml pubspec.lock docs/content" must be empty at the end (quote it). BEFORE YOU BUILD ON A SENTENCE OF THIS BRIEF ABOUT WHAT THE CODE DOES, VERIFY IT IN THE CODE; if one is false, say it FIRST and do what the letter wants.

${SPEC}

Final report: tools/check.sh (before any change; on your last commit: last lines, exit code); your worktree, your branch, your commits; git status --short; the diff --stat above (empty); a sentence of the brief that the code proved false, FIRST; each letter (a) to (f): done (commit, tests, each fault and what it printed) or not done and why; a test that FAILS on the code of today, FIRST; existing test lines changed, each with its reason; "Decisions taken"; "What I did not do"; "Questions for Arnaud" (a diving question that no file answers, or "none"). In the structured answer, "stopped" is true ONLY if you stopped before the end on a point that needs the main session.`

const REVIEW = (fix) => `You are called as the reviewer of this project.

You read ONE SMALL ROUND, K16. ${SITUATION}

Say "do not merge yet" only if the round changes a file of lib/, weakens a test, or leaves the whole check failing; everything else goes under "Should be corrected" (later).

Commit to read: ${fix.end_commit} (branch ${fix.branch}, cut from main at ${args.main}); the round is "GIT_OPTIONAL_LOCKS=0 git diff ${args.main} ${fix.end_commit}". YOUR CHECKOUT: you are given a NEW git worktree of your own; make it a detached checkout of the commit to read: "git checkout --detach ${fix.end_commit}", then check "git rev-parse --show-toplevel" and "git rev-parse HEAD". A new checkout has no packages and no generated files: run tools/check.sh in it once, first (never two at the same time); report its last lines, its exit code, and git status --short before and after. Flutter is /home/arnaud/Local_Installs/flutter/bin/flutter (not on PATH). You commit nothing and change no file of the checkout beyond what tools/check.sh generates.

${NO_ADVISOR}

YOUR SCRATCH FOLDER, yours alone: ${SP}rv-trip-k16 (create it). Never write or delete anything else under /tmp, nothing in the main checkout ${ROOT} nor in another worktree. At most one copy of the project; delete the whole copy at the end. You start no device. NOTHING FROM MEMORY about rebreathers, cells or limits. A point of engineering or of presentation is a finding with the correction you recommend, never a question for Arnaud (decision D20).

${SPEC}

YOUR LENS: (1) NO FILE OF lib/ CHANGED ("git diff --stat ${args.main} ${fix.end_commit} -- lib assets android pubspec.yaml pubspec.lock docs/content", quoted, empty). (2) EACH LETTER (a) to (f): the test exists and PROVES its point: plant the fault that the letter names in your copy of lib/ and see the test fail; without the fault it passes; a test that could not fail is a finding. (3) Letter (d): the doubles: does "the phone keeps the entry" really hold in the test (read the double), so that the test would fail if the memory were kept? The two tests of present behaviour: do their names say so, and do they assert what the code does today without calling it right? (4) Letter (e): what the implementer looked at; run the files it names three times and count the lines "already been closed". (5) EVERY CHANGED LINE OF AN EXISTING TEST, with its reason: none weakened. (6) Four faults of your own in what the round's tests are meant to catch; for each, which test fails, or none.

Your report: tools/check.sh; your lens point by point, with the evidence; "Must be corrected before the merge"; "Should be corrected" (later); "Questions for Arnaud" (or "none"); your verdict. In the structured answer, verdict is "merge" or "do not merge yet", and report is your whole report.

THE REPORT OF THE IMPLEMENTER:
${fix.report}`

const IMPL_SCHEMA = {
  type: 'object',
  properties: {
    worktree: { type: 'string' }, branch: { type: 'string' }, end_commit: { type: 'string', description: 'the short hash (7 characters) of your last commit' },
    check_exit_code: { type: 'integer' }, lib_changed: { type: 'boolean' },
    stopped: { type: 'boolean', description: 'true ONLY if you stopped before the end on a point that needs the main session' },
    report: { type: 'string', description: 'the whole final report, in markdown' },
  },
  required: ['worktree', 'branch', 'end_commit', 'check_exit_code', 'stopped', 'report'],
}
const REVIEW_SCHEMA = {
  type: 'object',
  properties: {
    verdict: { type: 'string', enum: ['merge', 'do not merge yet'] },
    report: { type: 'string', description: 'the whole report, in markdown' },
  },
  required: ['verdict', 'report'],
}

phase('Round')
const fix = await agent(FIX, { label: 'implementer K16: the missing tests of K13 to K15', phase: 'Round', agentType: 'implementer', isolation: 'worktree', schema: IMPL_SCHEMA })
if (!fix || fix.stopped || fix.check_exit_code !== 0) return { fix, review: null }
phase('Review')
const rv = await agent(REVIEW(fix), { label: 'reviewer: the round K16', phase: 'Review', agentType: 'reviewer', isolation: 'worktree', schema: REVIEW_SCHEMA })
return { fix, review: rv }
