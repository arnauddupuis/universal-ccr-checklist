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
  name: 'trip-round-k21b-correction',
  description: 'Round K21b continued in its worktree after "do not merge yet": the text TX687 says less (no claim that a timer is still running), in the five languages and on the sheet. One implementer in the existing worktree, one reviewer. Two agents.',
  phases: [
    { title: 'Correct', detail: 'TX687 says less; one test' },
    { title: 'Review', detail: 'one reviewer on the branch' },
  ],
}

// args: { worktree, branch, tip, base }

const ROOT = '/home/arnaud/Code/universal-ccr-checklist'
const SP = '/home/arnaud/.claude/jobs/1e84495a/tmp/'
const NO_ADVISOR = `DO NOT CALL THE "advisor" TOOL, at any moment, even if your instructions suggest it: Arnaud has asked that sub-agents never use it.`
const LONG = `LONG COMMANDS: "timeout 600 /home/arnaud/Local_Installs/flutter/bin/flutter test <file>" in the foreground; tools/check.sh takes more than the ten minutes one foreground call may last: start it ONCE as "TMPDIR=<your scratch>/tmp timeout 3000 tools/check.sh > <your scratch>/check.log 2>&1; echo exit $? >> <your scratch>/check.log" in the background (create that tmp folder first) and wait for it, CHANGING NO FILE WHILE IT RUNS; never two at the same time in the worktree (look with "ps" first). A test of test/ui/run/sub_steps_test.dart is known to hang once in a while in a whole check (ten minutes, then every later test of that file) and passes alone: if the check times out there, run it once more and report both runs. Flutter is /home/arnaud/Local_Installs/flutter/bin/flutter (not on PATH).`

const SITUATION = `THE SITUATION. The round K21b (its brief: the constant SPEC of ${ROOT}/tools/workflows/trip-round-k21b.js; its report and its review are on main: "git show main:docs/step-7/reviews/m5/round-k21b-report.md" and "git show main:docs/step-7/reviews/m5/round-k21b-review.md": READ THE REVIEW WHOLE) is on the branch ${args.branch} (commits ${args.base}..${args.tip}). It gives a closing of a checklist whose saves of the running timers partly failed a text of its own, TX687 (the ARB key closingTimersPartlySaved; its block on the sheet docs/content/app-texts.md). The review's verdict is "do not merge yet" for ONE point, M1: the text says "At least one timer could not be saved and is still running", and the code does not know that it still runs (a timer whose save failed may have passed its end). A TEXT OF THE APPLICATION AND ITS BLOCK ON THE SHEET CHANGE IN THE SAME COMMIT (tools/content/tests/test_app_texts_tie.py). Arnaud, the domain expert, will read that text on the sheet and validate it: it must say only what the code knows.`

const SPEC = `WHAT IS CORRECTED:
(a) M1: THE TEXT SAYS LESS. The English of closingTimersPartlySaved becomes: "The checklist is not closed. The timers whose time could be saved are stopped. At least one timer could not be saved. Try again." (the review's wording: verify each of its sentences against the code, with file and line; if one is not true in a case, say so FIRST and propose the shorter true sentence instead of building). The four translations lose the same words and nothing else, and keep their draft marks; the block TX687 of docs/content/app-texts.md takes the new Text BY SCRIPT from app_en.arb in the same commit; its "Shown" line is made true as the review says ("its time held is not changed" where it said that the timer whose save failed has no time held); the reading copy docs/step-7/views/app-texts.view.md is regenerated. Nothing else of the sheet changes; never an "Arnaud:" or "History:" line.
(b) THE TEST THE REVIEW ASKS FOR (its probe UP5): one row's saves fail, that timer passes its end before the closing, another timer is saved: the text shown, and the row still shows its end.
(c) Of the review's "Should be corrected", ONLY a point that can lose an alert or tell a diver something false: say for each point whether it can, with the case, and correct those; list the others, untouched.
NOT IN THIS ROUND: anything else.`

const FIX = `You are called as the implementer of this project (Universal CCR Checklist), to CONTINUE ONE ROUND in the worktree where it was built, after its review said "do not merge yet" for one point.

YOU WORK IN AN EXISTING GIT WORKTREE, not in a new one and not in the folder you are started in: ${args.worktree}, on its branch ${args.branch}, whose tip is ${args.tip} (tools/check.sh passed there on that commit: its packages and generated files are in place). START EVERY Bash CALL WITH "cd ${args.worktree} &&" and give every file tool an absolute path under that folder. Check first "git rev-parse --show-toplevel" (that path), "git branch --show-current" (${args.branch}), "git rev-parse --short HEAD" (${args.tip}) and "git status --short" (empty): if one differs, or if a command is refused because of the folder, STOP and report exactly what was printed. New commits on that branch only (never amend, merge or push). main has moved on with documents: do not merge it.

${LONG}

${NO_ADVISOR}

YOUR SCRATCH FOLDER, yours alone: ${SP}trip-k21b-b (create it). Write nothing under /tmp, nothing in the main checkout ${ROOT}, nothing in another worktree. At most ONE copy of the project in it; delete it at the end.

${SITUATION}

The rules of the rounds before hold (tools/workflows/trip-round-k5-part-2.js, the paragraph "RULES THAT HOLD" of its constant FIX): an existing test corrected in its wrong lines only, never an assertion weakened; the wall tests never loosened; tools/check.sh at exit 0 on your last commit with a clean tree before you report. Nothing about rebreathers, cells or procedures from your memory; the text says only what the code does and promises nothing. A new file of a covered kind needs its Apache header ("python3 -I -B tools/license_headers.py write").

YOUR FILES: lib/l10n/*.arb (the one key), docs/content/app-texts.md (the block TX687 only) and its reading copy, the tests of the round, and the files of lib/ui/run_closing and lib/ui/run/run_join.dart only if letter (c) needs them.

${SPEC}

Final report (the field "report", plain text): a sentence of this brief or of the review that the code proved false, FIRST; tools/check.sh on your last commit (last lines, exit code; any hang); your commits; "git status --short"; "GIT_OPTIONAL_LOCKS=0 git diff --stat ${args.tip} HEAD" whole; the text in the five languages, before and after; "GIT_OPTIONAL_LOCKS=0 git diff ${args.tip} HEAD -- docs/content/app-texts.md" whole; each point of the review's "Should be corrected": can it lose an alert or tell something false, and what you did; "Decisions taken"; "What I did not do"; "Questions for Arnaud": none is expected. "stopped" is true ONLY if you stopped before the end on a point that needs the main session.`

const FIX_SCHEMA = { type: 'object', properties: {
  end_commit: { type: 'string', description: 'the SHORT hash (7 characters) of the last commit of the branch' },
  final_check_exit: { type: 'integer' }, stopped: { type: 'boolean' },
  text_en: { type: 'string', description: 'the English of closingTimersPartlySaved as it now stands' }, report: { type: 'string' },
}, required: ['end_commit', 'final_check_exit', 'stopped', 'text_en', 'report'] }

const REVIEW_SCHEMA = { type: 'object', properties: {
  verdict: { type: 'string', enum: ['merge', 'do not merge yet'] }, report: { type: 'string' },
}, required: ['verdict', 'report'] }

const REVIEW = (fix) => `You are called as the reviewer of this project. You read the CONTINUATION of the round K21b: the commits ${args.tip}..${fix.end_commit} of the branch ${args.branch} (the whole round is ${args.base}..${fix.end_commit}; its first part was reviewed: "git show main:docs/step-7/reviews/m5/round-k21b-review.md", "do not merge yet" for M1).

YOUR CHECKOUT: you are given a NEW git worktree of your own; make it a detached checkout of the commit to read: "git checkout --detach ${fix.end_commit}", then check "git rev-parse --show-toplevel" (your worktree, not ${ROOT} and not ${args.worktree}) and "git rev-parse --short HEAD" (${fix.end_commit}). A new checkout has no packages and no generated files: run tools/check.sh in it ONCE, first; report its last lines, its exit code, and "git status --short" before and after. You commit nothing and change no file beyond what tools/check.sh generates.

${LONG}

${NO_ADVISOR}

YOUR SCRATCH FOLDER, yours alone: ${SP}rv-trip-k21b-b (create it). Write nothing under /tmp, nothing in the main checkout nor in another worktree. At most one copy of the project in it; delete it at the end. Nothing about Android or diving from memory. A point of engineering is a finding with the correction you recommend, never a question for Arnaud (decision D20).

${SITUATION}

WHAT THE CONTINUATION WAS ASKED:
${SPEC}

If you say "merge", the whole round goes to main, into the next package, and onto the sheet that Arnaud reads. Say "do not merge yet" for: a sentence of TX687 that is not true in some case of the code (read each sentence against every path that shows it: the abort confirmation and the big button; some saves succeeded; a later failure; a timer whose save failed and that passed its end; a timer kept going); a translation that says more or other than its English; the block TX687 not equal to the ARB text, or another block changed, or an "Arnaud:" or "History:" line changed ("GIT_OPTIONAL_LOCKS=0 git diff ${args.tip} ${fix.end_commit} -- docs/content/app-texts.md" line by line); anything of the first part that its review accepted and that this continuation broke; a test weakened. Everything else goes under "Should be corrected (later)", and ONLY what could lose an alert or tell a diver something false: this is the last round on the timers before Arnaud's answers.

Final report (the field "report", plain text): a sentence of the brief or of the implementer's report that the code proved false, FIRST; your verdict; tools/check.sh (last lines, exit code, git status before and after); "Must be corrected before the merge"; "Should be corrected (later)"; the text, sentence by sentence, with the path that makes each true; three faults of your own and what caught each; "Questions for Arnaud": none is expected.

THE IMPLEMENTER'S REPORT:
${fix.report}`

phase('Correct')
const fix = await agent(FIX, { label: 'k21b2:implementer', phase: 'Correct', agentType: 'implementer', schema: FIX_SCHEMA })
if (!fix) return { failures: ['the implementer returned nothing'], fix: null, review: null }
log(`K21b continued: ended at ${fix.end_commit} (check exit ${fix.final_check_exit}, stopped ${fix.stopped})`)
if (fix.stopped || fix.final_check_exit !== 0) return { failures: ['the implementer stopped or its check failed'], fix, review: null }
phase('Review')
const review = await agent(REVIEW(fix), { label: 'k21b2:reviewer', phase: 'Review', agentType: 'reviewer', isolation: 'worktree', schema: REVIEW_SCHEMA })
return { failures: review ? [] : ['the reviewer returned nothing'], end_commit: fix.end_commit, text_en: fix.text_en, verdict: review && review.verdict, fix_report: fix.report, review_report: review && review.report }