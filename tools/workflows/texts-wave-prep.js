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
  name: 'texts-wave-prep',
  description: 'Before the drafters of the texts wave (decisions D115 (c) (4), D117 (d), D121 (d)): the tests of the tie given fixtures; the disclaimer made the text of TX1 that Arnaud kept; the header script no longer leaving out a hand-written test of a kept folder. One implementer in a worktree, one reviewer. Two agents.',
  phases: [
    { title: 'Build', detail: 'three letters, one implementer' },
    { title: 'Review', detail: 'one reviewer on the branch' },
  ],
}

// args: { main }

const ROOT = '/home/arnaud/Code/universal-ccr-checklist'
const SP = '/home/arnaud/.claude/jobs/1e84495a/tmp/'
const NO_ADVISOR = `DO NOT CALL THE "advisor" TOOL, at any moment, even if your instructions suggest it: Arnaud has asked that sub-agents never use it.`
const LONG = `LONG COMMANDS: "timeout 600 /home/arnaud/Local_Installs/flutter/bin/flutter test <file>" in the foreground; tools/check.sh takes more than the ten minutes one foreground call may last: start it ONCE as "TMPDIR=<your scratch>/tmp timeout 3000 tools/check.sh > <your scratch>/check.log 2>&1; echo exit $? >> <your scratch>/check.log" in the background (create that tmp folder first) and wait for it, CHANGING NO FILE WHILE IT RUNS; never two at the same time in your worktree (look with "ps" first). Flutter is /home/arnaud/Local_Installs/flutter/bin/flutter (not on PATH).`

const SITUATION = `THE SITUATION. The wave of the application's texts (decision D115 (c) of docs/step-7/decisions.md; its map docs/step-7/reviews/app-texts-1/map.md; Task 0: docs/step-7/reviews/app-texts-1/task-0-report.md and task-0-review.md: READ THE REVIEW'S "FIRST" and its "Should be corrected") will put every text of lib/l10n/app_en.arb on the content sheet docs/content/app-texts.md, one block per key, for Arnaud, the domain expert, to validate. Task 0 built the tie: tools/content/tests/test_app_texts_tie.py and the list tools/content/tests/app_texts_keys_without_block.txt. Three points stand before the drafters start (decisions D115 (c) (4), D117 (d), D121 (d)).`

const SPEC = `WHAT IS BUILT:
(a) THE TESTS OF THE TIE NO LONGER DEPEND ON TODAY'S STATE OF THE REAL FILES. The Task 0 review found (its "FIRST", points 1 and 2): three tests of tools/content/tests/test_app_texts_tie.py pass only because, today, the list of keys without a block is not empty and TX1 differs from its ARB text: the test of "a key without a block that is not listed", the test of "a known difference that no longer differs" and the test of "a difference that is not known". Give each a FIXTURE of its own (a small sheet and a small ARB written by the test in a temporary folder, as the other tests of tools/content/tests do), so that they hold when the assembly has emptied the list and when the known differences are none. The checks on the REAL files stay (every key of app_en.arb has exactly one block or one line of the list; every block with a Key equals its ARB text). Prove it: in a copy, write a block for every key of the list and empty the list (the reviewer did this), and make the known differences empty: the whole suite of tools/content/tests passes there.
(b) THE DISCLAIMER IS THE TEXT OF TX1. On the sheet, TX1 holds four sentences that Arnaud kept (docs/content/app-texts.md, TX1 and the question Q1: his words: "Keep all of them. I think it's enough."); the application shows only the first (the ARB key disclaimerText; lib/ui/disclaimer). Build: the English text of disclaimerText becomes the text of TX1, CHARACTER FOR CHARACTER, copied by script from between the quotes of the "Text:" line of TX1 (never retyped); its description says where it comes from and stays a draft as test/l10n asks (Arnaud has not written "ok" on TX1: check its "Arnaud:" line; do not touch that line). THE FOUR OTHER LANGUAGES: the French, Spanish, German and Polish texts of disclaimerText become DRAFT translations of the four sentences, each sentence translated faithfully and plainly, nothing added and nothing softened (this is the sentence a diver accepts before he uses the application: REQUIREMENTS.md line 11, and its section "Languages": Arnaud validates the English and the French; the other languages are reviewed by independent agents and the application says so), with the draft marks and notes that the tests of test/l10n ask of a translation made by an agent; where the existing translation of the first sentence stands, keep its words. The known difference of TX1 leaves the list of the tie test (it no longer differs), and the "Key" tie holds it from now on. THE SCREEN: the disclaimer screen shows the four sentences, readable at 100% and at the largest text size on a window of the size of a phone, with "Do not show anymore" and "Accept" reachable (a scroll if needed: the tests of lib/ui/disclaimer and test/ui/screens_room_test.dart). A DISCLAIMER WHOSE TEXT CHANGES IS SHOWN AGAIN, also to a diver who ticked "Do not show anymore" (decision D10 and his answer U9 of docs/step-7/questions-for-arnaud.md: "Yes, if the disclaimer changes it should be shown again."): find how the application remembers which text was accepted and prove with a test that a diver who accepted the OLD text (one sentence) with the box ticked sees the new disclaimer once at the next start, and not again after he accepts it.
(c) THE HEADER SCRIPT (tools/license_headers.py, decision D121 (d)): a hand-written Dart file in a kept folder (test/data/db/kept/kept_file_test.dart) is a source file and gets the header: the script leaves out of the kept folders only what is not of a covered kind (the review of that round, "git show main:docs/step-7/reviews/answers-2026-12-23/u11-review.md", its S2 and S5: READ THEM); the file gets its header by the script; a "#!" line that is not the first line of a file with a header is reported by "check" (S5). Tests in tools/tests/test_license_headers.py for both. The kept DATA files (the .sqlite and .json of test/**/kept/**) are not touched: prove it (sha256 before and after).
NOT IN THIS ROUND: any block of docs/content/app-texts.md (the drafters write them); any other text; REQUIREMENTS.md.`

const RULES = `RULES THAT HOLD: those of the rounds before: read tools/workflows/trip-round-k5-part-2.js, the paragraph "RULES THAT HOLD" of its constant FIX (new commits only, never amend, never a merge, never a push, no git command that rewrites a file; COMMIT AS SOON AS A LETTER STANDS; the seams not changed; the wall tests never loosened; an existing test corrected in its wrong lines only, never an assertion weakened, each listed with its reason; tools/check.sh at exit 0 on your last commit with a clean tree before you report). A NEW FILE OF A COVERED KIND NEEDS ITS APACHE HEADER ("python3 -I -B tools/license_headers.py write"), or the whole check fails. THE SAFETY RULE OF THE PROJECT: nothing about rebreathers, cells, thresholds or procedures from your memory; you write NO sentence of your own that a diver reads: the English is TX1, copied; the translations say what TX1 says and nothing else. You do not write docs/content/*.md, REQUIREMENTS.md, docs/step-7/questions-for-arnaud.md, docs/HANDOFF.md nor docs/step-7/decisions.md. BEFORE YOU BUILD ON A SENTENCE OF THIS BRIEF OR OF A REVIEW ABOUT WHAT THE CODE DOES, VERIFY IT IN THE CODE; if one is false, say it FIRST.`

const FIX = `You are called as the implementer of this project (Universal CCR Checklist), for ONE ROUND in your own new git worktree, cut from main at ${args.main}. Check first "git rev-parse --show-toplevel" (your worktree, not ${ROOT}), "git rev-parse --short HEAD" (${args.main}) and "git status --short" (empty): if one differs, STOP and report. Create the branch texts-wave-prep ("git checkout -b texts-wave-prep") and commit on it only. A new worktree has no packages and no generated files: run tools/check.sh once, FIRST, before any edit (it must exit 0), and change no file while it runs.

${LONG}

${NO_ADVISOR}

YOUR SCRATCH FOLDER, yours alone: ${SP}texts-prep (create it). Write nothing under /tmp, nothing in the main checkout ${ROOT}, nothing in another worktree. At most ONE copy of the project in it; delete it at the end.

${SITUATION}

${RULES}

YOUR FILES: tools/content/tests/test_app_texts_tie.py and what its fixtures need; lib/l10n/*.arb (the key disclaimerText only); lib/ui/disclaimer/** and the code that remembers which disclaimer was accepted; the tests that follow; tools/license_headers.py, tools/tests/test_license_headers.py, test/data/db/kept/kept_file_test.dart (its header only).

${SPEC}

Final report (the field "report", plain text): a sentence of this brief or of a review that the code proved false, FIRST; the first tools/check.sh and the one on your last commit (last lines, exit codes); the worktree path, the branch, your commits; "git status --short"; "GIT_OPTIONAL_LOCKS=0 git diff --stat ${args.main} HEAD" whole; each letter: done (commit, tests, the proof asked) or not done and why; for (b): the English text as it now stands and the proof it equals TX1 (a diff or a cmp), THE FOUR TRANSLATIONS WHOLE, each with the sentence it translates beside it, how the application remembers the accepted text, with file and line, and what the disclaimer screen looks like at both text sizes (what the tests assert); "FOR THE DEVICE TESTER"; "Decisions taken"; "What I did not do"; "Questions for Arnaud" (none is expected). "stopped" is true ONLY if you stopped before the end on a point that needs the main session.`

const FIX_SCHEMA = { type: 'object', properties: {
  end_commit: { type: 'string', description: 'the SHORT hash (7 characters) of the last commit' },
  branch: { type: 'string' }, worktree: { type: 'string' },
  final_check_exit: { type: 'integer' }, stopped: { type: 'boolean' }, report: { type: 'string' },
}, required: ['end_commit', 'branch', 'worktree', 'final_check_exit', 'stopped', 'report'] }

const REVIEW_SCHEMA = { type: 'object', properties: {
  verdict: { type: 'string', enum: ['merge', 'do not merge yet'] }, report: { type: 'string' },
}, required: ['verdict', 'report'] }

const REVIEW = (fix) => `You are called as the reviewer of this project. You read ONE ROUND that another agent wrote and has finished: the commits ${args.main}..${fix.end_commit} of the branch ${fix.branch}.

YOUR CHECKOUT: you are given a NEW git worktree of your own; make it a detached checkout of the commit to read: "git checkout --detach ${fix.end_commit}", then check "git rev-parse --show-toplevel" (your worktree, not ${ROOT} and not ${fix.worktree}) and "git rev-parse --short HEAD" (${fix.end_commit}). A new checkout has no packages and no generated files: run tools/check.sh in it ONCE, first; report its last lines, its exit code, and "git status --short" before and after. You commit nothing and change no file beyond what tools/check.sh generates.

${LONG}

${NO_ADVISOR}

YOUR SCRATCH FOLDER, yours alone: ${SP}rv-texts-prep (create it). Write nothing under /tmp, nothing in the main checkout nor in another worktree. At most one copy of the project in it; delete it at the end. Nothing about diving from memory. A point of engineering is a finding with the correction you recommend, never a question for Arnaud (decision D20).

${SITUATION}

WHAT THE IMPLEMENTER WAS ASKED TO BUILD:
${SPEC}

If you say "merge", this goes to main and into the next package: THE DISCLAIMER IS THE FIRST THING A DIVER READS AND ACCEPTS. Say "do not merge yet" for: an English disclaimer that is not TX1 character for character (compare by script with the "Text:" line of TX1 on the sheet); a translation that adds, drops, softens or changes the meaning of one of the four sentences (read each of the four languages sentence by sentence against the English; say what you can judge and what you cannot); a missing draft mark; a diver who accepted the old text and is NOT shown the new one, or who is shown it again after accepting it; "Accept" or the checkbox out of reach at the largest text size on a window of the size of a phone; the tie able to pass while an ARB text and its block differ; a kept data file changed (sha256 of every file of test/**/kept/** but the one Dart file, before and after); an "Arnaud:" line or any line of docs/content changed; a test weakened. Everything else goes under "Should be corrected (later)".

YOUR LENS: (1) letter (a): empty the list in your copy by writing a block for every key, make the known differences empty: the suite passes; then plant the three faults the three tests are for, on the REAL files and on the fixtures: each is caught. (2) letter (b): the comparison by script; the four translations; the memory of the accepted text by your own probes (accepted old text with and without the box; a fresh install; the text unchanged at the next start; the language of the phone changed between two starts: is the disclaimer shown again, and should it be: say what the code does and what decision D10 and his answers U9 and U14 say). (3) letter (c): the kept data untouched; the header where it must be; the "#!" case. (4) "GIT_OPTIONAL_LOCKS=0 git diff ${args.main} ${fix.end_commit}" hunk by hunk: every hunk belongs to a letter. (5) Five faults of your own: which test fails for each, or none. (6) What a device must show.

Final report (the field "report", plain text): a sentence of the brief or of the implementer's report that the code proved false, FIRST; your verdict; tools/check.sh (last lines, exit code, git status before and after); "Must be corrected before the merge"; "Should be corrected (later)"; the four translations, sentence by sentence, with your reading of each; your probes; your faults and what caught each; "FOR THE DEVICE TESTER"; "Questions for Arnaud": only a point of the FRENCH wording that changes what a sentence says, if any.

THE IMPLEMENTER'S REPORT:
${fix.report}`

phase('Build')
const fix = await agent(FIX, { label: 'prep:implementer', phase: 'Build', agentType: 'implementer', isolation: 'worktree', schema: FIX_SCHEMA })
if (!fix) return { failures: ['the implementer returned nothing'], fix: null, review: null }
log(`texts prep: implementer ended at ${fix.end_commit} (check exit ${fix.final_check_exit}, stopped ${fix.stopped})`)
if (fix.stopped || fix.final_check_exit !== 0) return { failures: ['the implementer stopped or its check failed'], fix, review: null }
phase('Review')
const review = await agent(REVIEW(fix), { label: 'prep:reviewer', phase: 'Review', agentType: 'reviewer', isolation: 'worktree', schema: REVIEW_SCHEMA })
return { failures: review ? [] : ['the reviewer returned nothing'], end_commit: fix.end_commit, branch: fix.branch, worktree: fix.worktree, verdict: review && review.verdict, fix_report: fix.report, review_report: review && review.report }