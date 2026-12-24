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
  name: 'trip-round-k21b',
  description: 'Round K21b, what the review of K21 kept that can lose an alert or tell a diver something false (decision D127): after a closing whose saves partly failed, only the timers stopped before their end lose their alert, and the dialog says what happened. One implementer in a worktree, one reviewer. Two agents.',
  phases: [
    { title: 'Round', detail: 'three letters' },
    { title: 'Review', detail: 'one reviewer on the branch' },
  ],
}

// args: { main }

const ROOT = '/home/arnaud/Code/universal-ccr-checklist'
const SP = '/home/arnaud/.claude/jobs/1e84495a/tmp/'
const NO_ADVISOR = `DO NOT CALL THE "advisor" TOOL, at any moment, even if your instructions suggest it: Arnaud has asked that sub-agents never use it.`
const LONG = `LONG COMMANDS: "timeout 600 /home/arnaud/Local_Installs/flutter/bin/flutter test <file>" in the foreground; tools/check.sh takes more than the ten minutes one foreground call may last: start it ONCE as "TMPDIR=<your scratch>/tmp timeout 3000 tools/check.sh > <your scratch>/check.log 2>&1; echo exit $? >> <your scratch>/check.log" in the background (create that tmp folder first) and wait for it, CHANGING NO FILE WHILE IT RUNS; never two at the same time in your worktree (look with "ps" first). Flutter is /home/arnaud/Local_Installs/flutter/bin/flutter (not on PATH).`

const SITUATION = `THE SITUATION. Arnaud, the domain expert and the only user so far, runs the application on his phone (Android 16). THE ALERT AT THE END OF A TIMED TEST IS WHAT A DIVER RELIES ON (REQUIREMENTS.md line 92, FIELD-44). The round K21 (docs/step-7/reviews/m5/round-k21-report.md and round-k21-review.md: READ BOTH WHOLE, the review's "FIRST" and its "Should be corrected", S1 to S4) made a closing whose saves partly fail (the abort confirmation and the big button: one save of a running timer fails after others succeeded) take off the alerts of the timers it stopped. Its review said "merge" and kept three points that can still lose an alert or tell a diver something false; this round corrects them. The sheet of the application's texts, docs/content/app-texts.md, holds one block per text (docs/content/FORMAT.md, "The two parts"; decisions D115 (c), D123 of docs/step-7/decisions.md): A TEXT OF THE APPLICATION AND ITS BLOCK CHANGE IN THE SAME COMMIT (tools/content/tests/test_app_texts_tie.py), and a new text gets a new block at the end of "## Interface texts" with the next number.`

const SPEC = `WHAT IS BUILT (FIRST verify each point of the review in the code, with file and line):
(a) THE REVIEW'S S1: after a partial failure, the alert is taken off ONLY for a timer that the closing stopped BEFORE ITS END (the time held it wrote is below the duration of its row). A timer that had reached its end, or that was kept going, keeps its alert and its notification: the rule of K18 and D108 (c) (docs/step-7/cell-reminders.md, section 7: a timer that ended keeps its alert; a notification in the shade is never taken out). Tests on the real database with a controlled clock: three timers, one stopped before its end, one just past its end whose end is not yet written, one kept going, and the save of a fourth failing: one cancel, for the first only; the notification of the second, if it has rung, stays in the shade; nothing rings twice.
(b) THE REVIEW'S S2 AND S3, WHAT THE DIALOG SAYS: in the partial case the text shown today (TX611, "The timers could not be saved, so nothing was closed. Try again.") does not say that a timer WAS stopped, and after a partial failure a later failure of the same dialog says "Nothing changed" (TX607), which is false. Build: the partial case has A TEXT OF ITS OWN, which says only what happened: the checklist is not closed; the timers whose time could be saved are stopped; at least one timer could not be saved and still runs; try again. It is a DRAFT in the five ARB files (a new key after the last key of its prefix, with the draft marks and, in de, es and pl, the note that the translation is to be reviewed), with its new block on the sheet (the next number after the last block of "## Interface texts"; origin PROPOSED, with the REQ sentence that asks for it if one exists; its "Shown" line; an empty "Arnaud:" line), "Last numbers" and the reading copy updated; TX611 stays for the case where NO save succeeded (then its sentence is true: verify) and its "Shown" line on the sheet is made true; once timers were stopped by an earlier touch of the same dialog, a later failure never says "Nothing changed": it says the text that is true (the new one, or TX686 if no timer runs any more: decide from what each says, state why). Nothing else of the sheet changes; never an "Arnaud:" or "History:" line.
(c) THE REVIEW'S S4: the test it asks for.
NOT IN THIS ROUND: anything else; the record of an aborted checklist (FU11 is with Arnaud); REQUIREMENTS.md.`

const RULES = `RULES THAT HOLD: those of the rounds before: read tools/workflows/trip-round-k5-part-2.js, the paragraph "RULES THAT HOLD" of its constant FIX (new commits only, never amend, never a merge, never a push, no git command that rewrites a file; COMMIT AS SOON AS A LETTER STANDS; the seams not changed in meaning; the wall tests never loosened; an existing test corrected in its wrong lines only, never an assertion weakened, each listed with its reason; tools/check.sh at exit 0 on your last commit with a clean tree before you report). A new file of a covered kind needs its Apache header ("python3 -I -B tools/license_headers.py write"). EVERYTHING K14 TO K21 HOLD STAYS. Nothing about rebreathers, cells or procedures from your memory; the new text says only what the code does and promises nothing; nothing about Android from memory. THIS ROUND ONLY: you may edit docs/content/app-texts.md for letter (b) and nothing else of it. A point of engineering is a decision you take and list (decision D20).`

const FIX = `You are called as the implementer of this project (Universal CCR Checklist), for ONE SMALL ROUND, K21b, in your own new git worktree, cut from main at ${args.main}. Check first "git rev-parse --show-toplevel" (your worktree, not ${ROOT}), "git rev-parse --short HEAD" (${args.main}) and "git status --short" (empty): if one differs, STOP and report. Create the branch trip-k21b ("git checkout -b trip-k21b") and commit on it only. A new worktree has no packages and no generated files: run tools/check.sh once, FIRST, before any edit (it must exit 0), and change no file while it runs.

${LONG}

${NO_ADVISOR}

YOUR SCRATCH FOLDER, yours alone: ${SP}trip-k21b (create it). Write nothing under /tmp, nothing in the main checkout ${ROOT}, nothing in another worktree. At most ONE copy of the project in it; delete it at the end.

${SITUATION}

${RULES}

YOUR FILES: lib/ui/run_closing/**, lib/ui/run/run_join.dart, lib/ui/common/** for the seam if it must carry more; lib/l10n/*.arb (the one new key); docs/content/app-texts.md (the new block; the "Shown" line of TX611) and its reading copy; the tests of the letters; docs/step-7/cell-reminders.md.

${SPEC}

Plant four faults in a copy and report which test fails for each (the alert of a timer past its end taken off; the alert of a timer stopped before its end left; "Nothing changed" said after an earlier touch stopped a timer; the new text shown when no save succeeded).

Final report (the field "report", plain text): a sentence of this brief or of the review that the code proved false, FIRST; the first tools/check.sh and the one on your last commit (last lines, exit codes); the worktree path, the branch, your commits; "git status --short"; "GIT_OPTIONAL_LOCKS=0 git diff --stat ${args.main} HEAD" whole; each letter: done (commit, tests, faults and what they printed) or not done and why; THE NEW TEXT: its key, its TX number, its English, the fact of the code that each of its sentences states (file and line), its four translations, its block as written; which text the dialog and the big button show in each case (no save succeeded; some succeeded; a later failure; the retry that succeeds); "FOR THE DEVICE TESTER"; "Decisions taken"; "What I did not do"; "Questions for Arnaud" (none is expected). "stopped" is true ONLY if you stopped before the end on a point that needs the main session.`

const FIX_SCHEMA = { type: 'object', properties: {
  end_commit: { type: 'string', description: 'the SHORT hash (7 characters) of the last commit' },
  branch: { type: 'string' }, worktree: { type: 'string' },
  final_check_exit: { type: 'integer' }, stopped: { type: 'boolean' },
  new_text: { type: 'string', description: 'TX number, key and the English of the new text' }, report: { type: 'string' },
}, required: ['end_commit', 'branch', 'worktree', 'final_check_exit', 'stopped', 'new_text', 'report'] }

const REVIEW_SCHEMA = { type: 'object', properties: {
  verdict: { type: 'string', enum: ['merge', 'do not merge yet'] }, report: { type: 'string' },
}, required: ['verdict', 'report'] }

const REVIEW = (fix) => `You are called as the reviewer of this project. You read ONE SMALL ROUND, K21b, that another agent wrote and has finished: the commits ${args.main}..${fix.end_commit} of the branch ${fix.branch}.

YOUR CHECKOUT: you are given a NEW git worktree of your own; make it a detached checkout of the commit to read: "git checkout --detach ${fix.end_commit}", then check "git rev-parse --show-toplevel" (your worktree, not ${ROOT} and not ${fix.worktree}) and "git rev-parse --short HEAD" (${fix.end_commit}). A new checkout has no packages and no generated files: run tools/check.sh in it ONCE, first; report its last lines, its exit code, and "git status --short" before and after. You commit nothing and change no file beyond what tools/check.sh generates.

${LONG}

${NO_ADVISOR}

YOUR SCRATCH FOLDER, yours alone: ${SP}rv-trip-k21b (create it). Write nothing under /tmp, nothing in the main checkout nor in another worktree. At most one copy of the project in it (your probe tests inside that copy, written with the file tools); delete it at the end. Nothing about Android or diving from memory. A point of engineering is a finding with the correction you recommend, never a question for Arnaud (decision D20).

${SITUATION}

WHAT THE IMPLEMENTER WAS ASKED TO BUILD:
${SPEC}

If you say "merge", this goes to main, into the next package, and onto the sheet that Arnaud reads. Say "do not merge yet" for: any path of a closing where an alert is taken off for a timer that reached its end or was kept going, or left for a timer stopped before its end, or where a rung notification leaves the shade, or an end rings twice (your own probes on the real database: the saves failing in each position among three and four timers; a timer exactly at its end; the closing retried; "Back to the checklist"); the dialog or the button saying something false in any of: no save succeeded, some succeeded, a later failure of another kind, the retry (read the new text sentence by sentence against the code: it must say LESS, never more); a translation that does not say what its English says; a block of the sheet changed that the round does not name, or an "Arnaud:" or "History:" line changed; the tie or the draft-mark test weakened; a test of an earlier round weakened. Everything else goes under "Should be corrected (later)", and ONLY what could lose an alert or tell a diver something false: this is meant to be the last round on the timers before Arnaud's answers.

Final report (the field "report", plain text): a sentence of the brief or of the implementer's report that the code proved false, FIRST; your verdict; tools/check.sh (last lines, exit code, git status before and after); "Must be corrected before the merge"; "Should be corrected (later)"; your probes, case by case; four faults of your own and what caught each; the new text with your reading; "FOR THE DEVICE TESTER"; "Questions for Arnaud": none is expected.

THE IMPLEMENTER'S REPORT:
${fix.report}`

phase('Round')
const fix = await agent(FIX, { label: 'k21b:implementer', phase: 'Round', agentType: 'implementer', isolation: 'worktree', schema: FIX_SCHEMA })
if (!fix) return { failures: ['the implementer returned nothing'], fix: null, review: null }
log(`K21b: implementer ended at ${fix.end_commit} (check exit ${fix.final_check_exit}, stopped ${fix.stopped})`)
if (fix.stopped || fix.final_check_exit !== 0) return { failures: ['the implementer stopped or its check failed'], fix, review: null }
phase('Review')
const review = await agent(REVIEW(fix), { label: 'k21b:reviewer', phase: 'Review', agentType: 'reviewer', isolation: 'worktree', schema: REVIEW_SCHEMA })
return { failures: review ? [] : ['the reviewer returned nothing'], end_commit: fix.end_commit, branch: fix.branch, worktree: fix.worktree, new_text: fix.new_text, verdict: review && review.verdict, fix_report: fix.report, review_report: review && review.report }