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
  name: 'texts-wave-corrections',
  description: 'What the two domain-checkers found on the assembled sheet of the application\'s texts, corrected before Arnaud reads it (decision D123): five texts that claim what the code does not do or what no source gives, a few false "Shown" lines, the translation notice on the disclaimer. One implementer in a worktree, one reviewer. Two agents.',
  phases: [
    { title: 'Correct', detail: 'texts, their blocks on the sheet, one notice' },
    { title: 'Review', detail: 'one reviewer on the branch' },
  ],
}

// args: { main }

const ROOT = '/home/arnaud/Code/universal-ccr-checklist'
const SP = '/home/arnaud/.claude/jobs/1e84495a/tmp/'
const DIR = 'docs/step-7/reviews/app-texts-1/'
const NO_ADVISOR = `DO NOT CALL THE "advisor" TOOL, at any moment, even if your instructions suggest it: Arnaud has asked that sub-agents never use it.`
const LONG = `LONG COMMANDS: "timeout 600 /home/arnaud/Local_Installs/flutter/bin/flutter test <file>" in the foreground; tools/check.sh takes more than the ten minutes one foreground call may last: start it ONCE as "TMPDIR=<your scratch>/tmp timeout 3000 tools/check.sh > <your scratch>/check.log 2>&1; echo exit $? >> <your scratch>/check.log" in the background (create that tmp folder first) and wait for it, CHANGING NO FILE WHILE IT RUNS; never two at the same time in your worktree (look with "ps" first). Flutter is /home/arnaud/Local_Installs/flutter/bin/flutter (not on PATH).`

const SITUATION = `THE SITUATION. The sheet docs/content/app-texts.md now holds every text of the application, one block per key of lib/l10n/app_en.arb (TX1 to TX685; the part "## Interface texts" from TX20; decisions D115 (c) and D122 of docs/step-7/decisions.md; the form: docs/content/FORMAT.md, "The two parts"). A test (tools/content/tests/test_app_texts_tie.py) fails when the English text of a key and the Text of its block differ, and when a key has no block: FROM NOW ON A TEXT OF THE APPLICATION AND ITS BLOCK CHANGE IN THE SAME COMMIT. Arnaud, the domain expert, will read the sheet block by block and write "ok" or his words; no block of the new part carries an answer of his yet. BEFORE HE READS IT, two domain-checkers read every block: ${DIR}domain-check-outcome.md and ${DIR}domain-check-measured.md (READ BOTH WHOLE). This round corrects what they found that is a fault of a text or of the code, and nothing else. What they found that is a known deferral (cells created for a past checklist; extra decimals: his follow-ups FU1 and FU9 of docs/step-7/questions-for-arnaud.md) or a question for him (a checklist that cannot be judged or read cannot be completed) is NOT touched.`

const SPEC = `WHAT IS CORRECTED (each: FIRST verify the checker's finding in the code, with file and line; if it is false, say so and change nothing for it):
(a) TX607, closingNotSaved, "Could not be saved. Nothing changed.": in the abort confirmation opened from the menu of the run screen, the running timers are stopped and their alerts taken off BEFORE the abort is written; when that write fails, "Nothing changed" is false (the checker's item 1). Correct it SO THAT THE DIVER IS TOLD THE TRUTH, by the smallest change that keeps every rule of the timers (docs/step-7/cell-reminders.md; decisions D107 to D112, D116, D119: an end of a timer is never lost without the diver knowing): EITHER the alerts are taken off only after the abort is written, as the cancel path already does (the checker says that path is clean: follow it; a timer whose time held was saved before a failed abort: say what the diver finds when he goes back to the checklist), OR, where a timer was stopped before the failure, the dialog says so with a text of its own. Choose, state why, and test every case (no timer running; one running; the write failing; the write failing then succeeding at a second attempt: one record, the time held once).
(b) TX663, timerAlertChannelDescription, promises an alert "also when the phone is locked or the application is in the background", with no condition, while the application sets nothing when notifications or exact alarms are refused (its item 3). The description of a channel is what Android shows in its own settings: it says what the channel is FOR, not what the phone will do. Reword it, and the descriptions of the two other timer channels if they promise the same, to a plain description with no promise; verify from the plugin's source and docs/step-7/k14-research.md, with file and line, that the name and the description of an existing channel CAN be updated by the application (if the source says they cannot, do not change the channel "timer-end" that his phone holds: report).
(c) TX643, historyRecordUnreadable, lists what an unreadable record shows and leaves out what the screen also shows (its item 6: the unit; the reason of an abort): make the sentence and the screen agree (the sentence follows the screen).
(d) TX122, settingsRemindersSettingsFailed, gives a path in Android's settings ("under Apps, then CCR Checklist, then Notifications") that no file of the repository sources and that no device run saw (its item 7): the text no longer names a path it cannot source; it says where the setting is in words that hold on any phone (the notification settings of Android for this application).
(e) TX541, timerReachNotAvailable, "this version shows the end on this screen only", is also shown when the read of the phone's permissions FAILED, in a version that does alert (its item 8): that case gets its own state and its own text, which says only what the application knows (it could not read whether the phone will alert at the end; the end is shown on this screen), or the existing text is made true for both cases: choose the smaller, state why.
(f) THE BLOCKS OF THE SHEET FOLLOW, in the same commit as each text: the Text line of a changed key is copied BY SCRIPT from app_en.arb; its "Shown" and "Placeholder" lines are made true; a NEW key gets a NEW block at the end of "## Interface texts" with the next number (TX686, …), in the form of the others, origin PROPOSED with the REQ sentence that asks for it when one exists; "Last numbers" follows; the reading copy docs/step-7/views/app-texts.view.md is regenerated. ALSO, with no change of any text: the "Shown" and "Placeholder" lines that the checkers found false or incomplete (TX547 and TX550: the delay is the diver's setting in whole hours when he set one, else the general rule, and no offer when he turned it off; TX541; TX559 and TX560: the number shown is the value already cut to 2 decimals). YOU CHANGE NOTHING ELSE OF THE SHEET: no other block, never an "Arnaud:" or "History:" line, nothing of TX1 to TX19 nor of the questions. The five ARB files change together (a changed English text gets its four draft translations changed to say the same, with their draft marks).
(g) THE TRANSLATION NOTICE ON THE DISCLAIMER (decision D122 (e)): in Spanish, German and Polish the disclaimer screen itself shows the notice that the translation was not checked by a human diver (the existing text of the home screen: reuse its key; REQUIREMENTS.md, "Languages": quote the sentence), above the four sentences, at 100% and at the largest text size with "Accept" reachable; not in English, not in French. Its "Shown" line on the sheet says so.
(h) Small, from the review of the preparation ("git show main:${DIR}prep-review.md", S1, S2, S5): the class comment of the disclaimer no longer calls U9 undecided; the test whose name says "the whole text" fails on a text cut with an ellipsis; the comment of the About screen.
NOT IN THIS ROUND: any other wording (he validates wordings himself); TX124 and TX134 (true of the application's own choices and conditions; his to read); the texts of the deferred features (TX466, TX502, TX567, TX505, TX195); the completion of a checklist that cannot be judged (asked of him); REQUIREMENTS.md.`

const RULES = `RULES THAT HOLD: those of the rounds before: read tools/workflows/trip-round-k5-part-2.js, the paragraph "RULES THAT HOLD" of its constant FIX (new commits only, never amend, never a merge, never a push, no git command that rewrites a file; COMMIT AS SOON AS A LETTER STANDS; the seams not changed; the wall tests never loosened; an existing test corrected in its wrong lines only, never an assertion weakened, each listed with its reason; tools/check.sh at exit 0 on your last commit with a clean tree before you report). A new file of a covered kind needs its Apache header ("python3 -I -B tools/license_headers.py write"). THE SAFETY RULE OF THE PROJECT: nothing about rebreathers, cells, thresholds or procedures from your memory; a text you reword says LESS, never more: it states only what the code does and what a source gives, and it promises nothing; NOTHING ABOUT ANDROID FROM MEMORY (the plugin's source in ~/.pub-cache, docs/step-7/k14-research.md, docs/step-7/cell-reminders.md, the device reports, with file and line; else "not sourced"). THIS ROUND ONLY: you may edit docs/content/app-texts.md, for letter (f) and nothing else. You do not write REQUIREMENTS.md, docs/step-7/questions-for-arnaud.md, docs/HANDOFF.md nor docs/step-7/decisions.md. A point of presentation or engineering that this brief leaves open is a decision you take and list (decision D20).`

const FIX = `You are called as the implementer of this project (Universal CCR Checklist), for ONE ROUND in your own new git worktree, cut from main at ${args.main}. Check first "git rev-parse --show-toplevel" (your worktree, not ${ROOT}), "git rev-parse --short HEAD" (${args.main}) and "git status --short" (empty): if one differs, STOP and report. Create the branch texts-wave-corrections ("git checkout -b texts-wave-corrections") and commit on it only. A new worktree has no packages and no generated files: run tools/check.sh once, FIRST, before any edit (it must exit 0), and change no file while it runs.

${LONG}

${NO_ADVISOR}

YOUR SCRATCH FOLDER, yours alone: ${SP}texts-corr (create it). Write nothing under /tmp, nothing in the main checkout ${ROOT}, nothing in another worktree. At most ONE copy of the project in it; delete it at the end.

${SITUATION}

${RULES}

${SPEC}

Final report (the field "report", plain text): a finding of a checker or a sentence of this brief that the code proved false, FIRST; the first tools/check.sh and the one on your last commit (last lines, exit codes); the worktree path, the branch, your commits; "git status --short"; "GIT_OPTIONAL_LOCKS=0 git diff --stat ${args.main} HEAD" whole; each letter: done (commit, tests) or not done and why; FOR EACH CHANGED OR NEW TEXT: its TX number, its key, the English BEFORE and AFTER, and the fact of the code, with file and line, that the new words state; the four translations of each; "GIT_OPTIONAL_LOCKS=0 git diff ${args.main} HEAD -- docs/content/app-texts.md | grep -c '^[-+]- Arnaud:'" (expected: only the added empty lines of new blocks); "FOR THE DEVICE TESTER"; "Decisions taken"; "What I did not do"; "Questions for Arnaud" (none is expected). "stopped" is true ONLY if you stopped before the end on a point that needs the main session.`

const FIX_SCHEMA = { type: 'object', properties: {
  end_commit: { type: 'string', description: 'the SHORT hash (7 characters) of the last commit' },
  branch: { type: 'string' }, worktree: { type: 'string' },
  final_check_exit: { type: 'integer' }, stopped: { type: 'boolean' },
  texts_changed: { type: 'array', items: { type: 'string' }, description: 'one line per changed or new text: TX, key, before => after' },
  report: { type: 'string' },
}, required: ['end_commit', 'branch', 'worktree', 'final_check_exit', 'stopped', 'texts_changed', 'report'] }

const REVIEW_SCHEMA = { type: 'object', properties: {
  verdict: { type: 'string', enum: ['merge', 'do not merge yet'] }, report: { type: 'string' },
}, required: ['verdict', 'report'] }

const REVIEW = (fix) => `You are called as the reviewer of this project. You read ONE ROUND that another agent wrote and has finished: the commits ${args.main}..${fix.end_commit} of the branch ${fix.branch}.

YOUR CHECKOUT: you are given a NEW git worktree of your own; make it a detached checkout of the commit to read: "git checkout --detach ${fix.end_commit}", then check "git rev-parse --show-toplevel" (your worktree, not ${ROOT} and not ${fix.worktree}) and "git rev-parse --short HEAD" (${fix.end_commit}). A new checkout has no packages and no generated files: run tools/check.sh in it ONCE, first; report its last lines, its exit code, and "git status --short" before and after. You commit nothing and change no file beyond what tools/check.sh generates.

${LONG}

${NO_ADVISOR}

YOUR SCRATCH FOLDER, yours alone: ${SP}rv-texts-corr (create it). Write nothing under /tmp, nothing in the main checkout nor in another worktree. At most one copy of the project in it (your probe tests inside that copy, written with the file tools); delete it at the end. Nothing about Android or diving from memory. A point of engineering is a finding with the correction you recommend, never a question for Arnaud (decision D20).

${SITUATION}

WHAT THE IMPLEMENTER WAS ASKED TO CORRECT:
${SPEC}

If you say "merge", this goes to main, into the next package, and onto the sheet that Arnaud reads. Say "do not merge yet" for: a reworded text that says MORE than the code does or than a source gives, or that still promises what the application cannot guarantee (read each changed text against the code yourself); a translation that does not say what its English says; letter (a): any path where an end of a timer is lost, rings twice, or where the diver is told something false after a failed abort (your own probes: no timer; one running; two running; the write failing once and then succeeding; the diver going back to the checklist after the failure: what he sees and what the phone will do); a channel that exists on his phone (timer-end) changed in a way the plugin's source does not allow; a block of the sheet changed that the round does not name, or an "Arnaud:" or "History:" line changed (read "GIT_OPTIONAL_LOCKS=0 git diff ${args.main} ${fix.end_commit} -- docs/content/app-texts.md" line by line); the generated app-texts.json not byte for byte what it was at ${args.main}; a kept file changed; a test weakened. Everything else goes under "Should be corrected (later)".

YOUR LENS: (1) each letter against the checker's finding and against the code; (2) letter (a) by your probes; (3) letter (g): the notice in Spanish, German and Polish only, "Accept" reachable at the largest text size on a window of the size of a phone; (4) the sheet: the tie passes; every changed block's Shown and Placeholder lines are true (open the code); (5) five faults of your own: which test fails for each, or none; (6) what a device must show.

Final report (the field "report", plain text): a sentence of the brief or of the implementer's report that the code proved false, FIRST; your verdict; tools/check.sh (last lines, exit code, git status before and after); "Must be corrected before the merge"; "Should be corrected (later)"; each changed text with your reading; your probes; your faults and what caught each; "FOR THE DEVICE TESTER"; "Questions for Arnaud": none is expected.

THE IMPLEMENTER'S REPORT:
${fix.report}`

phase('Correct')
const fix = await agent(FIX, { label: 'corr:implementer', phase: 'Correct', agentType: 'implementer', isolation: 'worktree', schema: FIX_SCHEMA })
if (!fix) return { failures: ['the implementer returned nothing'], fix: null, review: null }
log(`texts corrections: implementer ended at ${fix.end_commit} (check exit ${fix.final_check_exit}, stopped ${fix.stopped})`)
if (fix.stopped || fix.final_check_exit !== 0) return { failures: ['the implementer stopped or its check failed'], fix, review: null }
phase('Review')
const review = await agent(REVIEW(fix), { label: 'corr:reviewer', phase: 'Review', agentType: 'reviewer', isolation: 'worktree', schema: REVIEW_SCHEMA })
return { failures: review ? [] : ['the reviewer returned nothing'], end_commit: fix.end_commit, branch: fix.branch, worktree: fix.worktree, texts_changed: fix.texts_changed, verdict: review && review.verdict, fix_report: fix.report, review_report: review && review.report }