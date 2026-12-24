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
  name: 'u11-notice-headers-readme',
  description: 'His answer U11 (the copyright notice on an About screen and in a NOTICE file, from 2026, the Apache header in every source file) and the proper README he asked for. Alone, while no other branch is out: it touches every source file. One implementer in a worktree, one reviewer. Two agents.',
  phases: [
    { title: 'Build', detail: 'NOTICE, About, headers by script, README' },
    { title: 'Review', detail: 'one reviewer on the branch' },
  ],
}

// args: { main }

const ROOT = '/home/arnaud/Code/universal-ccr-checklist'
const SP = '/home/arnaud/.claude/jobs/1e84495a/tmp/'
const QF = 'docs/step-7/questions-for-arnaud.md'
const NO_ADVISOR = `DO NOT CALL THE "advisor" TOOL, at any moment, even if your instructions suggest it: Arnaud has asked that sub-agents never use it.`
const LONG = `LONG COMMANDS: "timeout 600 /home/arnaud/Local_Installs/flutter/bin/flutter test <file>" in the foreground; tools/check.sh takes more than the ten minutes one foreground call may last: start it ONCE as "TMPDIR=<your scratch>/tmp timeout 3000 tools/check.sh > <your scratch>/check.log 2>&1; echo exit $? >> <your scratch>/check.log" in the background (create that tmp folder first) and wait for it, CHANGING NO FILE WHILE IT RUNS; never two at the same time in your worktree (look with "ps" first). Flutter is /home/arnaud/Local_Installs/flutter/bin/flutter (not on PATH).`

const SITUATION = `THE SITUATION. Arnaud Dupuis is the author and the copyright owner of this project (REQUIREMENTS.md: "The copyright owner is Arnaud Dupuis."; the licence is Apache 2.0: the file LICENSE). On 2026-12-23 he answered the question U11 of ${QF} ("The copyright notice. REQUIREMENTS.md says \\"The copyright owner is Arnaud Dupuis.\\" Where must the notice appear (the \\"About\\" screen, a NOTICE file, both), with which year, and does every source file get the Apache header?"): his words: "both, starting 2026, yes for the Apache header". The same day he wrote in the chat: "At some point we should also probably write a proper README". The map of his answer is ${ROOT}/docs/step-7/reviews/answers-2026-12-23/map-interface-start-build.md (the section U11 and "For the main session to decide", point 1: READ THEM); decision D117 (c) of docs/step-7/decisions.md names this round. The repository is public on GitHub. THE RULE: an answer covers exactly its question, with his words as typed, and nothing wider.`

const SPEC = `WHAT IS BUILT (the choices marked "decided" are the main session's, on points of engineering and presentation that his answer leaves open; he can overrule each):
(a) THE NOTICE FILE: a file NOTICE at the root, in the form Apache 2.0 gives a NOTICE file (LICENSE, section 4 (d): read it): the name of the application as REQUIREMENTS.md gives it, and the line "Copyright 2026 Arnaud Dupuis" (decided: the year his words give, "starting 2026"; how a later year is written is decided when it comes). Nothing else: no claim about third parties that you have not verified (if the licences of the packages the application ships REQUIRE a line in NOTICE, list them in your report with the source: do not write them from memory).
(b) THE "ABOUT" SCREEN: his answer names "the About screen". FIRST find what exists (lib/ui/about: what it shows today and from where it is reached; REQUIREMENTS.md on an "About" tab or screen: quote the lines). Build the SMALLEST thing that puts the notice where a diver can read it under the word "About": if an About screen of the application exists, a line there; if only the "About" of a checklist exists, an entry "About" at the end of the settings screen that opens one small screen with: the name of the application, its version (the version name of the package, read the way the application can read it without a new dependency; if it cannot, leave the version out and say so), "Copyright 2026 Arnaud Dupuis", "Licensed under the Apache License, Version 2.0", and the sentence of REQUIREMENTS.md that the application "does not replace the manufacturer's procedures or proper rebreather training" ONLY if the existing texts already hold it as a text (reuse the key; add no new sentence about diving). Its texts are drafts in the FIVE ARB files with their draft marks (the name of the owner and the name of the licence are not translated), each new key ALSO in tools/content/tests/app_texts_keys_without_block.txt (read its header). Tests as for the other screens (every state, 100% and 200% text size, test/ui/screens_room_test.dart). The copyright line in the application comes from ONE constant, tested equal to the line of NOTICE.
(c) THE APACHE HEADER IN EVERY SOURCE FILE, BY A SCRIPT that is kept in tools/ (decided: tools/license_headers.py, with its tests in the style of the other tools; it has two modes: "check" lists the files of the covered kinds that lack the header and exits 1 if any; "write" adds it; it never touches a file that has it). THE HEADER is the notice of the appendix of LICENSE (lines 190 to 202), whole, with "Copyright 2026 Arnaud Dupuis", in the comment form of each language, at the top of the file (after a "#!" line; after an encoding line; before "library"/"import"/"package" lines). COVERED (decided): Dart written by hand (lib/, test/, integration_test/, tools/ if any), Python (tools/), shell scripts (tools/, .claude/ skills are NOT covered), Kotlin and Gradle files of android/ written for this project, lib/data/db/schema.drift, the workflow scripts tools/workflows/*.js. NOT COVERED: generated files (*.g.dart, the l10n output, assets/checklists/, drift_schemas/, anything a tool writes: find each kind and name it), the kept files (test/**/kept/**), the ARB files, JSON, XML and YAML files, the Linux runner files, docs/, input_data/ (NEVER touched), LICENSE, NOTICE, README.md, CLAUDE.md, REQUIREMENTS.md, third-party files. tools/check.sh runs the "check" mode and fails on a file without its header; say in its comment that it proves the part of PLAT-29 that U11 answers (find PLAT-29 in docs/step-7/requirements-reading.json and what tools/check.sh line 48 holds today; keep that line true). A HEADER SHIFTS EVERY LINE NUMBER OF A FILE: (1) no test or check may depend on a line number of a source file: find those that do and make them depend on the content; (2) the comments and documents that cite "file:line" are NOT rewritten in this round (they are dated records); say in your report how many such citations of lib/ exist in docs/ so that the main session knows. Do it in THREE commits so that it can be read: the script with its tests; the headers (one commit, mechanical: "git diff --stat" shows only added header lines: prove it with a count: for every changed file the diff is exactly the header and at most one blank line); what the check needs.
(d) THE README, a proper one, in place of the 11 lines of today (keep the line that tools/check.sh line 48 holds: "Copyright Arnaud Dupuis" must still be found; read that line of check.sh first). For a reader who arrives on the GitHub page: what the project is and for whom (from REQUIREMENTS.md, in its words: quote, do not embellish); ITS STATE, plainly: in development; no version is released; the checklists and the texts are DRAFTS until Arnaud validates them, and the application says so on its screens; one unit is drafted today (name it from the repository, with the file); "The application does not replace the manufacturer's procedures or proper rebreather training." (REQUIREMENTS.md: quote the sentence exactly); what the application does today, feature by feature, ONLY what the code and the decisions show (run a checklist of the drafted unit, timers, the linearity worksheet, cells and their age warnings, history, the settings: each with one line; nothing promised that is not built; what is planned goes under "Planned" with a pointer to the plan, docs/step-5/plan.md); how the project is organised (REQUIREMENTS.md is the source of truth; docs/content/ holds the content sheets and docs/content/FORMAT.md their format; docs/step-7/decisions.md; tools/check.sh is the one command that says whether the code passes); how to build and check on a developer's machine (the Flutter version the project pins: find where; "tools/check.sh"; Android first; that a fresh checkout must run tools/check.sh before an analysis, a test or a build, and why: the generated checklist files); the languages and their state (REQUIREMENTS.md, "Languages": who validates what); privacy as REQUIREMENTS.md and the manifest show it (no INTERNET permission: verify in the manifest and say where it is checked); the licence and the copyright, with NOTICE. NO sentence about rebreathers, cells, limits or procedures that is not a quotation of REQUIREMENTS.md with its place; no badge, no screenshot, no promise, no e-mail address, no personal detail beyond the name of the copyright owner; plain words; headings a reader can scan.
NOT IN THIS ROUND: a sentence for REQUIREMENTS.md (W16 waits for his yes); the content sheets; any behaviour of the application beyond the About entry.`

const RULES = `RULES THAT HOLD: those of the rounds before: read tools/workflows/trip-round-k5-part-2.js, the paragraph "RULES THAT HOLD" of its constant FIX (new commits only, never amend, never a merge, never a push, no git command that rewrites a file; COMMIT AS SOON AS A LETTER STANDS; the seams not changed; the wall tests never loosened; an existing test corrected in its wrong lines only, never an assertion weakened, each listed with its reason; a text that a diver reads is a draft in the five ARB files with its draft marks; tools/check.sh at exit 0 on your last commit with a clean tree before you report). THE SAFETY RULE OF THE PROJECT: nothing about rebreathers, O2 cells, thresholds or procedures comes from your memory: a quotation of REQUIREMENTS.md with its line, or nothing. input_data/ is never modified. A point of presentation or engineering that this brief leaves open is a decision you take and list under "Decisions taken" (decision D20). BEFORE YOU BUILD ON A SENTENCE OF THIS BRIEF OR OF THE MAP ABOUT WHAT THE REPOSITORY HOLDS, VERIFY IT; if one is false, say it FIRST and build what the letter wants.`

const FIX = `You are called as the implementer of this project (Universal CCR Checklist), for ONE ROUND in your own new git worktree, cut from main at ${args.main}. Check first "git rev-parse --show-toplevel" (your worktree, not ${ROOT}), "git rev-parse --short HEAD" (${args.main}) and "git status --short" (empty): if one differs, STOP and report. Create the branch u11-notice-headers-readme ("git checkout -b u11-notice-headers-readme") and commit on it only. A new worktree has no packages and no generated files: run tools/check.sh once, FIRST, before any edit (it must exit 0), and change no file while it runs.

${LONG}

${NO_ADVISOR}

YOUR SCRATCH FOLDER, yours alone: ${SP}u11 (create it). Write nothing under /tmp, nothing in the main checkout ${ROOT}, nothing in another worktree. At most ONE copy of the project in it; delete it at the end.

${SITUATION}

${RULES}

YOUR FILES: NOTICE, README.md, tools/license_headers.py and its tests, tools/check.sh, every file the script covers (the header only), lib/ui/about/** and lib/ui/settings/** and what the About entry needs (routes, one constant), lib/l10n/*.arb, tools/content/tests/app_texts_keys_without_block.txt, the tests that follow.

${SPEC}

Final report (the field "report", plain text): a sentence of this brief or of the map that the repository proved false, FIRST; the first tools/check.sh and the one on your last commit (last lines, exit codes); the worktree path, the branch, your commits; "git status --short"; "GIT_OPTIONAL_LOCKS=0 git diff --stat ${args.main} HEAD | tail -3"; each letter: done (commit, tests) or not done and why; for (c): the number of files that got the header by kind, the kinds left out with one example each, the proof that the header commit adds nothing but headers, the tests or checks that depended on a line number and what you did, the count of "file:line" citations of lib/ in docs/; for (b): what existed, what you built, every ARB key added with its English text; for (a): what NOTICE holds and what the licences of the shipped packages ask (with the source), or "not verified"; README.md WHOLE, as you wrote it; "Decisions taken"; "What I did not do"; "Questions for Arnaud" (none is expected). "stopped" is true ONLY if you stopped before the end on a point that needs the main session.`

const FIX_SCHEMA = { type: 'object', properties: {
  end_commit: { type: 'string', description: 'the SHORT hash (7 characters) of the last commit' },
  branch: { type: 'string' }, worktree: { type: 'string' },
  final_check_exit: { type: 'integer' }, stopped: { type: 'boolean' },
  arb_keys_added: { type: 'array', items: { type: 'string' } }, report: { type: 'string' },
}, required: ['end_commit', 'branch', 'worktree', 'final_check_exit', 'stopped', 'arb_keys_added', 'report'] }

const REVIEW_SCHEMA = { type: 'object', properties: {
  verdict: { type: 'string', enum: ['merge', 'do not merge yet'] }, report: { type: 'string' },
}, required: ['verdict', 'report'] }

const REVIEW = (fix) => `You are called as the reviewer of this project. You read ONE ROUND that another agent wrote and has finished: the commits ${args.main}..${fix.end_commit} of the branch ${fix.branch}.

YOUR CHECKOUT: you are given a NEW git worktree of your own; make it a detached checkout of the commit to read: "git checkout --detach ${fix.end_commit}", then check "git rev-parse --show-toplevel" (your worktree, not ${ROOT} and not ${fix.worktree}) and "git rev-parse --short HEAD" (${fix.end_commit}). A new checkout has no packages and no generated files: run tools/check.sh in it ONCE, first; report its last lines, its exit code, and "git status --short" before and after. You commit nothing and change no file beyond what tools/check.sh generates.

${LONG}

${NO_ADVISOR}

YOUR SCRATCH FOLDER, yours alone: ${SP}rv-u11 (create it). Write nothing under /tmp, nothing in the main checkout nor in another worktree. At most one copy of the project in it; delete it at the end. Nothing about diving from memory. A point of engineering is a finding with the correction you recommend, never a question for Arnaud (decision D20).

${SITUATION}

WHAT THE IMPLEMENTER WAS ASKED TO BUILD:
${SPEC}

If you say "merge", this goes to main, and README.md and NOTICE are what anyone reads on the public page of the project. Say "do not merge yet" for: a sentence of README.md, NOTICE or the About screen about rebreathers, cells, limits or procedures that is not a quotation of REQUIREMENTS.md (check each quotation character for character, with its line); a feature the README says the application has and that the code does not show (check each line of its feature list against lib/ and the decisions); a promise, a date or a claim of safety; an e-mail address or a personal detail; a header on a file that must not carry one (generated, kept, third-party, input_data) or missing on a covered one (run the script's check mode yourself, and your own independent listing of the covered kinds: compare); a file whose diff in the header commit is anything but the header (prove it by your own script over "git show <the header commit>"); a kept file or a generated checklist file changed (sha256 before and after); the application behaving differently anywhere but the About entry; input_data/ touched; a test weakened. Everything else goes under "Should be corrected (later)".

YOUR LENS: (1) README.md read as a stranger and as Arnaud: every claim against its source; what a reader would wrongly conclude (that the application is ready to dive with: the state must be the first thing he learns). (2) NOTICE against LICENSE section 4 (d) and against the packages the application ships (pubspec.lock; the licences in ~/.pub-cache: does any REQUIRE an attribution in NOTICE? with the file read, or "not verified"). (3) The header: its text against LICENSE lines 190 to 202, character for character, in each comment form; a Dart file with a "library" directive or a doc comment at its top; a shell script with "#!"; a Python file with an encoding line; idempotence (run "write" twice). (4) The About entry: reached, read at 100% and 200%, the five languages, the constant equal to NOTICE. (5) tools/check.sh: a covered file without header makes it fail (plant one); PLAT-29 still proven. (6) Five faults of your own: which test or check fails for each, or none.

Final report (the field "report", plain text): a sentence of the brief or of the implementer's report that the repository proved false, FIRST; your verdict; tools/check.sh (last lines, exit code, git status before and after); "Must be corrected before the merge"; "Should be corrected (later)"; README.md claim by claim; your faults and what caught each; "Questions for Arnaud": none is expected.

THE IMPLEMENTER'S REPORT:
${fix.report}`

phase('Build')
const fix = await agent(FIX, { label: 'u11:implementer', phase: 'Build', agentType: 'implementer', isolation: 'worktree', schema: FIX_SCHEMA })
if (!fix) return { failures: ['the implementer returned nothing'], fix: null, review: null }
log(`U11: implementer ended at ${fix.end_commit} (check exit ${fix.final_check_exit}, stopped ${fix.stopped})`)
if (fix.stopped || fix.final_check_exit !== 0) return { failures: ['the implementer stopped or its check failed'], fix, review: null }
phase('Review')
const review = await agent(REVIEW(fix), { label: 'u11:reviewer', phase: 'Review', agentType: 'reviewer', isolation: 'worktree', schema: REVIEW_SCHEMA })
return { failures: review ? [] : ['the reviewer returned nothing'], end_commit: fix.end_commit, branch: fix.branch, worktree: fix.worktree, arb_keys_added: fix.arb_keys_added, verdict: review && review.verdict, fix_report: fix.report, review_report: review && review.report }