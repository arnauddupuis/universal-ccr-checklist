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
  name: 'm4-wave-4-j-last-round',
  description: 'Milestone M4, wave 4, task J: one small round after its three reviews (decision D62), by one implementer back in the worktree of the task, then one reviewer on the result. On Opus 5.5.',
  phases: [
    { title: 'Correct', detail: 'the days of the wiring test from the rules in every time zone; the change signal followed from the start; the texts of a reminder' },
    { title: 'Review', detail: 'one reviewer runs the probes of the first reviews again' },
  ],
}

// args: { j: the head of J's branch at the launch (main merged), main: the commit of main }

const ROOT = '/home/arnaud/Code/universal-ccr-checklist'
const WT = ROOT + '/.claude/worktrees/wf_3625871a-59a-1'
const SP = '/tmp/claude-1000/s/999080772659/scratchpad/'
const M4 = ROOT + '/docs/step-7/reviews/m4/'
const NO_ADVISOR = `DO NOT CALL THE "advisor" TOOL, at any moment, even if your instructions suggest it: it runs on another model and Arnaud has asked that sub-agents never use it. Decide by yourself and report.`

const FIX = `You are called as the implementer of this project, for ONE SMALL ROUND on task J of the last wave of milestone M4 (the cell reminders wired into the application). Two implementers wrote the task; two reviewers say "merge" and a domain-checker says "do not merge yet" for one test. The main session decided what this round takes (decision D62, given below point by point: it is not in your worktree). You do what is numbered, and nothing else: four implementers of the next milestones are cut from main tomorrow morning and build on this.

WHERE YOU WORK. You are NOT given a new worktree. Work in the worktree of the task: ${WT} (branch worktree-wf_3625871a-59a-1, at ${args.j}, a clean tree; main at ${args.main} is an ancestor of it). No other agent works in it: if a commit or an edit that is not yours appears while you work, stop and report. YOUR SHELL MAY START IN ANOTHER FOLDER: go into that worktree first, and check "git rev-parse --show-toplevel", "git branch --show-current" and "git status --short" before any change. New commits only: never amend, never a merge, never a push, and no git command that rewrites a file. Flutter is /home/arnaud/Local_Installs/flutter/bin/flutter (not on PATH).

${NO_ADVISOR}

YOUR SCRATCH FOLDER: ${SP}m4w4-j (it holds the logs and fault scripts of the two implementers before you). Never write or delete anything else under /tmp, and never write in the main checkout ${ROOT} nor in another worktree. At most one copy of the project in your scratch folder; delete its build and .dart_tool folders at the end.

READ FIRST, in the MAIN checkout, read only (not committed yet): ${M4}wave-4-review-j-domain.md, ${M4}wave-4-review-j-wiring.md and ${M4}wave-4-review-j-gate.md (each finding has its evidence and the correction its reviewer recommends). In your worktree: the brief of the task, tools/workflows/m4-wave-4-j-and-sidewinder-tests.js (the constant J_HEAD: its rules hold: nothing about cells, limits or dates from memory; every expected day is computed by the rules, never typed; a text a diver reads is a draft in the FIVE files of lib/l10n with the draft mark; the wall test is never loosened; an existing test that your change breaks is corrected in the lines that your change makes wrong only), and decision D59 of docs/step-7/decisions.md.

THE POINTS (decision D62):
1. (D62 (a); the domain-checker's "must") test/startup/cell_reminders_wiring_test.dart, the test whose cell is "shown" (about lines 504 to 518): its date comes from a day offset of another cell, not from the rules, and the test fails on a machine whose time zone is UTC or Europe/Paris. Every expected day of that file comes from the rules (ageLimitDates on the cell types as they apply now), computed the way the rules count months; then RUN the tests of test/startup, test/reminders and test/ui/common under at least five time zones (the environment variable TZ: America/Los_Angeles, UTC, Europe/Paris, Pacific/Auckland, Asia/Kolkata) and report each result; whatever else fails in a zone is yours to understand: a test that types a time, or the CODE (a reminder is set for 09:00 local time on its day: is the day right in every zone, across a change of daylight saving time?): a defect of the code is corrected with a test, in your files; a defect of lib/reminders is NOT yours: stop on it and report with the evidence. If the whole check can run the suite in a second zone cheaply, say how in your report; do not change tools/check.sh.
2. (D62 (b); the wiring review, point 2 and "Should" 1; the gate review, S4) The wiring follows the change signal of the database from BEFORE its first pass, and also when a pass fails: a cell written while the first pass runs (after its reads) gets its pass; a write after a first pass that failed gets its pass. Two tests, each with the reviewer's sequence (a held pass; a phone that fails once); the faults "follow only after the first pass" and "follow only after a pass that succeeded" each fail one. docs/step-7/cell-reminders.md, section 5, says what is true: when the signal is followed, and that a signal that closes is not logged (or log it: choose, and make the sentence true).
3. (D62 (c); the domain-checker's "Should" 1 to 6) The texts of a reminder, in the five files, all drafts: the TITLE says that the cell nears AN AGE LIMIT ("{unit}: cell {position} nears an age limit" in English), no longer "its end of life" (the words must hold for a limit counted from the installation date, from the manufacture date, and for a solid state sensor); the mark of an edited limit says that THE LIMIT was edited by the diver (in French the participle must not be readable as "the cell was modified"; look at how the existing key of the screens says it, "limit edited by you", and say the same thing); French and Spanish: the future ("atteindra", "alcanzará"); Polish: a sentence does not start with a bare date ("Dnia 2027-12-07 ..."); German: "ab dem Einbau" / "ab der Herstellung" in place of "seit"; Spanish: "contado desde su instalación". The date stays written YYYY-MM-DD. The tests of the texts follow (test/startup/cell_reminder_texts_test.dart and whatever quotes them); a sentence stays ONE text with its placeholders.
4. (D62 (g), the two that cost one line) The comments that still name "the probe of the integration test" as a user of the keys of 2,000,000,000 and above, in YOUR files (lib/platform/notifications/notifications.dart; docs/step-7/database.md), and the stale doc comment of lib/ui/common/diver_deletions.dart ("Today the implementation calls the repository… Wave 4 gives in its place"): say what is true now.
5. Nothing that was right may move: the faults of the two reviews that failed a test still fail (run again the ones that concern the wiring and the texts, or say which you ran).
NOT IN THIS ROUND (they go to task K, to the timer alerts or to Thursday; do not do them): the members of the interface for "Not now" and for a refusal; a dispatcher of the touches; a test that stop() waits; the gate test on the fake.

tools/check.sh must exit 0 on your last commit, with a clean tree, before you report.

Final report (short): tools/check.sh (last lines, exit code); the line of "python3 -I tools/gate.py M4"; the commit you started from and each commit you made; git status --short; each numbered point: done (commit, test, what the fault or the run printed) or not done and why; the table of the time zones (zone, tests run, result); every text that changed, in the five languages, before and after; "Decisions taken"; "What I did not do"; "Questions for Arnaud" (a diving question only, or "none"). In the structured answer, "stopped" is true ONLY if you stopped before the end on a point that needs the main session.`

const REVIEW = (fix) => `You are called as the reviewer of this project.

Milestone: M4, "Units, cells, settings". You read ONE SMALL ROUND on task J of its last wave (the cell reminders wired into the application): three agents reviewed the task (two "merge"; a domain-checker "do not merge yet" for one test that fails outside one time zone), the main session decided what a small round takes (decision D62, its points are quoted below), one implementer did it. You say, for each point, whether it is closed, and what the round broke. If your verdict is "merge", task J goes to main tonight, and four implementers of the next milestones build on it tomorrow morning.

Commit to read: ${fix.end_commit} (branch worktree-wf_3625871a-59a-1); the round is "GIT_OPTIONAL_LOCKS=0 git diff ${args.j} ${fix.end_commit}"; the whole task is "git diff ${args.main} ${fix.end_commit}". YOUR CHECKOUT: you are given a NEW git worktree of your own; make it a detached checkout of the commit to read: "git checkout --detach ${fix.end_commit}", then check "git rev-parse --show-toplevel" and "git rev-parse HEAD". A new checkout has no packages and no generated files: run tools/check.sh in it once, first; report its last lines, its exit code, and git status --short before and after. Flutter is /home/arnaud/Local_Installs/flutter/bin/flutter (not on PATH). You commit nothing.

${NO_ADVISOR}

YOUR SCRATCH FOLDER, yours alone: ${SP}rl-j (create it). Never write or delete anything else under /tmp, nothing in the main checkout ${ROOT} nor in another worktree. At most one copy of the project; delete its build and .dart_tool folders at the end. You start no device.

READ, in the MAIN checkout, read only: ${M4}wave-4-review-j-domain.md, ${M4}wave-4-review-j-wiring.md, ${M4}wave-4-review-j-gate.md (the reviews the round answers; the probes of the two reviewers are under ${SP}rv-j-wiring and ${SP}rv-j-gate, read only: run again the ones that proved a finding of this round). Nothing from memory: nothing about cells, limits or dates is taken from what you know. Arnaud has asked for fewer questions (decision D20): a point of engineering or of presentation is a finding with the correction you recommend, never a question for him.

THE POINTS OF THE ROUND (decision D62), and what to look at for each:
(a) Every expected day of test/startup/cell_reminders_wiring_test.dart comes from the rules. Run test/startup, test/reminders and test/ui/common under SEVEN time zones of your choice (set TZ; among them UTC, Europe/Paris, America/Los_Angeles, one zone east of UTC+12, one with a half-hour offset, one in the southern hemisphere): each passes. Then the question behind the test: is the DAY of a reminder right in every zone? By a probe of your own on the scheduler through the wiring, with the clock set near midnight on each side, on the day a daylight saving change happens, and on the last day of a month of 30, 31, 28 and 29 days: the reminder is set for 09:00 local time on the day that the rules give, never a day early or late; where the code is wrong, that is a "must", with the case.
(b) The change signal is followed from before the first pass and when a pass fails: the two sequences of the wiring review (a cell written while the first pass runs; a write after a pass that failed) each bring a pass; nothing is followed twice (two subscriptions would run two passes per change: count them); stop() still ends the following; the document says what the code does.
(c) The texts of a reminder: the title says "nears an age limit" (no "end of life" left in the five files for a reminder: search); the mark of an edited limit says that the limit was edited; each of the five languages has the same placeholders and the same statement, still marked as drafts; print the title and the text of each case (a limit from the installation date, from the manufacture date; a day not decided; "at least"; an edited limit) in the five languages and read them: is each true and clear on a locked phone. Do not judge the style of a language you cannot judge: say so.
(d) The comments of point 4 say what is true; no behaviour changed with them.
Then: ten faults of your own in the lines the round changed (which test fails, or none); and whether anything of the round touches a file that tomorrow's tasks own (lib/app.dart, lib/startup/start_up.dart, lib/navigation/app_navigation.dart, lib/platform/notifications): list the lines, so that the main session can tell their implementers.

Your report: tools/check.sh; the line of "python3 -I tools/gate.py M4"; for each point, "closed" or "not closed" with the evidence; the table of the time zones; then "Must be corrected before the merge", "Should be corrected, can come later" (say where), "Remarks"; "Questions for Arnaud" (or "none"); one line: your verdict, "merge" or "do not merge yet". Keep it short.

THE REPORT OF THE IMPLEMENTER (trust none of its claims):
${fix.report}`

const SCHEMA = {
  type: 'object',
  properties: {
    end_commit: { type: 'string' },
    check_exit_code: { type: 'integer' },
    stopped: { type: 'boolean', description: 'true ONLY if you stopped before the end on a point that needs the main session' },
    stopped_on: { type: 'string' },
    report: { type: 'string', description: 'the whole final report, in markdown' },
  },
  required: ['end_commit', 'check_exit_code', 'stopped', 'report'],
}

phase('Correct')
const fix = await agent(FIX, { label: 'implementer J (small round): the days from the rules, the signal followed from the start, the texts', phase: 'Correct', agentType: 'implementer', schema: SCHEMA })
if (!fix || fix.stopped || fix.check_exit_code !== 0) return { fix, review: null }

phase('Review')
const review = await agent(REVIEW(fix), { label: 'reviewer: J after its small round, in seven time zones', phase: 'Review', agentType: 'reviewer', isolation: 'worktree' })
return { fix, review }
