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
  name: 'trip-round-k19-correction',
  description: 'Round K19 continued in its worktree after "do not merge yet": a refusal that comes a second time with the same words is brought into view too. One implementer in the existing worktree, one reviewer. Two agents.',
  phases: [
    { title: 'Correct', detail: 'the box brought into view at the end of every write' },
    { title: 'Review', detail: 'one reviewer on the branch' },
  ],
}

// args: { worktree, branch, tip, base }

const ROOT = '/home/arnaud/Code/universal-ccr-checklist'
const SP = '/home/arnaud/.claude/jobs/1e84495a/tmp/'
const NO_ADVISOR = `DO NOT CALL THE "advisor" TOOL, at any moment, even if your instructions suggest it: Arnaud has asked that sub-agents never use it.`
const LONG = `LONG COMMANDS: "timeout 600 /home/arnaud/Local_Installs/flutter/bin/flutter test <file>" in the foreground; tools/check.sh takes more than the ten minutes one foreground call may last: start it ONCE as "TMPDIR=<your scratch>/tmp timeout 3000 tools/check.sh > <your scratch>/check.log 2>&1; echo exit $? >> <your scratch>/check.log" in the background (create that tmp folder first) and wait for it, CHANGING NO FILE WHILE IT RUNS; never two at the same time in the worktree (look with "ps" first). Flutter is /home/arnaud/Local_Installs/flutter/bin/flutter (not on PATH).`

const SITUATION = `THE SITUATION. The round K19 (its brief: the constant SPEC of ${ROOT}/tools/workflows/trip-round-k19.js; its report and its review are on main: "git show main:docs/step-7/reviews/m5/round-k19-report.md" and "git show main:docs/step-7/reviews/m5/round-k19-review.md": READ THE REVIEW WHOLE) is on the branch ${args.branch} (commits ${args.base}..${args.tip}). Its letter (a) brings into view the refusal that the screens of a cell draw below their button (the deletion of a cell that a recorded checklist points to, the removal, the change, the form). The review's verdict is "do not merge yet" for ONE point, M1: a refusal that comes a SECOND time with the same words is not brought into view when the write ends inside one frame, because the box scrolls only when its text differs from the text of the build before. It also lists points to correct later (S1 to S7).`

const SPEC = `WHAT IS CORRECTED:
(a) M1: the box is brought into view AT THE END OF EVERY WRITE that gives an outcome, also when the words are the same as before (the review gives the correction: compare the outcome by identity, or a sequence number from the view model; verify in the code which fits the four view models: the screen of a cell, the removal, the change, the form; say what you built). TESTS in test/ui/cells/refusal_in_view_test.dart, for EACH of the four screens, at both window sizes and both text sizes of that file: a refusal; the button scrolled back to the bottom so that the box is hidden; the same action again with the fake answering AT ONCE (inside one frame) and again with a held write; the box inside the visible part and announced.
(b) The review's S1: one test (after a failed read of the kept choice followed by a choice given on the settings screen, an alert still held on another choice's channel far ahead is set again at the join, as the review describes).
(c) The review's S6: the citation of the plugin's lines made exact.
NOT IN THIS ROUND: S2 to S5 and S7 (the main session keeps them); anything else.`

const FIX = `You are called as the implementer of this project (Universal CCR Checklist), to CONTINUE ONE ROUND in the worktree where it was built, after its review said "do not merge yet" for one point.

YOU WORK IN AN EXISTING GIT WORKTREE, not in a new one and not in the folder you are started in: ${args.worktree}, on its branch ${args.branch}, whose tip is ${args.tip} (tools/check.sh passed there on that commit: its packages and generated files are in place). START EVERY Bash CALL WITH "cd ${args.worktree} &&" and give every file tool an absolute path under that folder. Check first "git rev-parse --show-toplevel" (that path), "git branch --show-current" (${args.branch}), "git rev-parse --short HEAD" (${args.tip}) and "git status --short" (empty): if one differs, or if a command is refused because of the folder, STOP and report exactly what was printed. New commits on that branch only (never amend, merge or push). main has moved on with documents: do not merge it.

${LONG}

${NO_ADVISOR}

YOUR SCRATCH FOLDER, yours alone: ${SP}trip-k19-b (create it). Write nothing under /tmp, nothing in the main checkout ${ROOT}, nothing in another worktree. At most ONE copy of the project in it; delete it at the end.

${SITUATION}

The rules of the rounds before hold (tools/workflows/trip-round-k5-part-2.js, the paragraph "RULES THAT HOLD" of its constant FIX): an existing test corrected in its wrong lines only, never an assertion weakened; the wall tests never loosened; no wording changes; tools/check.sh at exit 0 on your last commit with a clean tree before you report. Nothing about Android or diving from memory. BEFORE YOU BUILD ON A SENTENCE OF THIS BRIEF OR OF THE REVIEW ABOUT WHAT THE CODE DOES, VERIFY IT IN THE CODE; if one is false, say it FIRST.

YOUR FILES: lib/ui/cells/**, lib/ui/units/units_parts.dart only if the shared notice must carry the identity (say why), the tests of the round, lib/platform/notifications/plugin_notifications.dart for the one citation, test/startup/** for letter (b).

${SPEC}
Plant two faults (the box scrolled only when the text differs; the scroll before the frame is laid out) and report which test fails for each.

Final report (the field "report", plain text): a sentence of this brief or of the review that the code proved false, FIRST; tools/check.sh on your last commit (last lines, exit code); your commits; "git status --short"; "GIT_OPTIONAL_LOCKS=0 git diff --stat ${args.tip} HEAD" whole; each letter: done (commit, tests, faults and what they printed) or not done and why; "Decisions taken"; "What I did not do"; "Questions for Arnaud": none is expected. "stopped" is true ONLY if you stopped before the end on a point that needs the main session.`

const FIX_SCHEMA = { type: 'object', properties: {
  end_commit: { type: 'string', description: 'the SHORT hash (7 characters) of the last commit of the branch' },
  final_check_exit: { type: 'integer' }, stopped: { type: 'boolean' }, report: { type: 'string' },
}, required: ['end_commit', 'final_check_exit', 'stopped', 'report'] }

const REVIEW_SCHEMA = { type: 'object', properties: {
  verdict: { type: 'string', enum: ['merge', 'do not merge yet'] }, report: { type: 'string' },
}, required: ['verdict', 'report'] }

const REVIEW = (fix) => `You are called as the reviewer of this project. You read the CONTINUATION of the round K19: the commits ${args.tip}..${fix.end_commit} of the branch ${args.branch} (the whole round is ${args.base}..${fix.end_commit}; its first part was reviewed: "git show main:docs/step-7/reviews/m5/round-k19-review.md", "do not merge yet" for M1).

YOUR CHECKOUT: you are given a NEW git worktree of your own; make it a detached checkout of the commit to read: "git checkout --detach ${fix.end_commit}", then check "git rev-parse --show-toplevel" (your worktree, not ${ROOT} and not ${args.worktree}) and "git rev-parse --short HEAD" (${fix.end_commit}). A new checkout has no packages and no generated files: run tools/check.sh in it ONCE, first; report its last lines, its exit code, and "git status --short" before and after. You commit nothing and change no file beyond what tools/check.sh generates.

${LONG}

${NO_ADVISOR}

YOUR SCRATCH FOLDER, yours alone: ${SP}rv-trip-k19-b (create it). Write nothing under /tmp, nothing in the main checkout nor in another worktree. At most one copy of the project in it (your probe tests inside that copy, written with the file tools); delete it at the end. Nothing about Android or diving from memory. A point of engineering is a finding with the correction you recommend, never a question for Arnaud (decision D20).

${SITUATION}

WHAT THE CONTINUATION WAS ASKED:
${SPEC}

If you say "merge", the whole round goes to main and into the package that Arnaud installs next. Say "do not merge yet" for: a refusal or a failure of one of the four screens of a cell that can still appear outside the screen after the diver's touch (first time, second time with the same words, a refusal then a failure, a fast and a slow write; at both window sizes and both text sizes); a scroll that hides the button the diver has just touched or jumps while he types; anything of the first part that the first review accepted and that this continuation broke (run the first review's probes of letters (c) and (d) again if the diff touches their files); a test weakened. Everything else goes under "Should be corrected (later)".

YOUR LENS: (1) the probe of the first review, again, on each of the four screens; (2) a refusal, then a success, then the same refusal; (3) the box when the screen is rebuilt for another reason (the data changes under it): no jump; (4) "GIT_OPTIONAL_LOCKS=0 git diff ${args.tip} ${fix.end_commit}" hunk by hunk: every hunk belongs to a letter; (5) four faults of your own: which test fails for each, or none; (6) what a device must show.

Final report (the field "report", plain text): a sentence of the brief or of the implementer's report that the code proved false, FIRST; your verdict; tools/check.sh (last lines, exit code, git status before and after); "Must be corrected before the merge"; "Should be corrected (later)"; your probes; your faults and what caught each; "FOR THE DEVICE TESTER"; "Questions for Arnaud": none is expected.

THE IMPLEMENTER'S REPORT:
${fix.report}`

phase('Correct')
const fix = await agent(FIX, { label: 'k19b:implementer', phase: 'Correct', agentType: 'implementer', schema: FIX_SCHEMA })
if (!fix) return { failures: ['the implementer returned nothing'], fix: null, review: null }
log(`K19b: ended at ${fix.end_commit} (check exit ${fix.final_check_exit}, stopped ${fix.stopped})`)
if (fix.stopped || fix.final_check_exit !== 0) return { failures: ['the implementer stopped or its check failed'], fix, review: null }
phase('Review')
const review = await agent(REVIEW(fix), { label: 'k19b:reviewer', phase: 'Review', agentType: 'reviewer', isolation: 'worktree', schema: REVIEW_SCHEMA })
return { failures: review ? [] : ['the reviewer returned nothing'], end_commit: fix.end_commit, verdict: review && review.verdict, fix_report: fix.report, review_report: review && review.report }