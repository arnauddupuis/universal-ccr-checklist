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
  name: 'trip-round-k12',
  description: 'Tests only, no package (decision D97): the hole of the guard that only the About screen reads the version of a list ("aVersion" and "conVersion" were taken out of a name as other words); a test of the wait after a failed write of the end of a timer; a comment; the About test that asserts a draft; what the review of G2 left open outside its files. No file of lib/ changes. One implementer, one reviewer. Two agents on Opus 5.5, one after the other.',
  phases: [
    { title: 'Round', detail: 'the guard of the version, the missing tests' },
    { title: 'Review', detail: 'one reviewer on the branch' },
  ],
}

// args: { main }   main: the commit of main the round is cut from

const ROOT = '/home/arnaud/Code/universal-ccr-checklist'
const SP = '/tmp/claude-1000/s/999080772659/scratchpad/'
const NO_ADVISOR = `DO NOT CALL THE "advisor" TOOL, at any moment, even if your instructions suggest it: it runs on another model and Arnaud has asked that sub-agents never use it. Decide by yourself and report.`

const SITUATION = `THE SITUATION. Arnaud, the domain expert and the only user so far, is on a dive trip and tests the application on his phone. The round K11 (decisions D95 and D96 of docs/step-7/decisions.md; docs/step-7/reviews/m5/round-k11-report.md and round-k11-review.md) is on main and in the package he was given. Its review left three points for later, and the review of task G (docs/step-7/reviews/m5/wave-2-review-g2.md) a few more: this round, K12, does them. IT CHANGES TESTS AND COMMENTS ONLY: no file of lib/ (so nothing a diver sees or records changes, and no package is built). Decision D97 is its list: READ IT WHOLE.`

const SPEC = `WHAT IS DONE (decision D97, letters (a) to (e)):
(a) THE GUARD OF THE VERSION (test/ui/about/version_only_on_about_test.dart: namesAVersion, _otherWords, _notAListVersion). Today the other words are taken out with the case ignored, so "aVersion" is taken out of dataVersion, schemaVersion, metaVersion, formulaVersion and "conVersion" out of iconVersion: those names are no longer flagged (round-k11-review.md, "Should be corrected" 1: verify it). THE CONTRACT NOW (it replaces D95 (c)): a name is flagged when it still holds "version", in any case, once the other words are taken out; an other word ("conversion", "aversion", with its plural) is taken out ONLY WHERE IT IS A WORD OF THE NAME: all in small letters and not right after a letter; with its capital letter ("Conversion", "Aversions"); or all in capitals and not right after a letter. FLAGGED, name by name in the unit test: version, listVersion, versionOf, ListVersions, LIST_VERSION, VERSION, versioned, versionedAt, listversion, docVersioning, conversionVersion, CONVERSION_VERSION, aversionVersions, dataVersion, schemaVersion, metaVersion, formulaVersion, iconVersion, currentSchemaVersion, DATAVERSION, dataversion, unitconversion (flagged for nothing: the safe side; say so in the test). NOT FLAGGED: conversion, Conversion, conversions, Conversions, unitConversion, unitConversionOf, conversionOf, toConversions, CONVERSION, UNIT_CONVERSION, unit_conversion, aversion, Aversions, AVERSION. If two of these names cannot both hold under one honest pattern, say which and why FIRST, and keep the side that flags too much. THEN RUN THE GUARD ON lib/: every name it newly flags that is not the version of a list goes into _notAListVersion with its reason in a comment (list each in your report; a name that IS the version of a list read outside the About screen is a finding: report it, do not hide it). The comment of namesAVersion says the contract. FAULTS (each must fail the unit test; quote what it printed): the pattern of today (case ignored); the other words taken out anywhere.
(b) THE WAIT AFTER A FAILED WRITE OF THE END (test/ui/run/parts/timer_no_press_test.dart; round-k11-review.md, "Should be corrected" 2): on the fake, the save of the END of R35 fails (failures[FakeRunWrite.saveTimer], as the review says: verify the name); "Run again" is drawn; a press inside the second (TimedStepPart.noPressAfterChange) writes nothing and schedules nothing; after it the test starts again. THE FAULT (plant it in a scratch copy of lib/, never in your worktree: no button counted at the first place after a failed end, so no wait) must fail the test: quote what it printed. If today's code fails the test without the fault, STOP on that letter and report it FIRST: that would be a defect of lib/, which this round does not correct.
(c) THE COMMENT of the test "stopped exactly at the end" (test/ui/run/parts/timed_step_part_test.dart): it says that since decision D95 (a) this state is reached only by a clock that moves back (a clock moved back ends the wait), never by touches alone.
(d) THE ABOUT TEST (test/ui/about/about_screen_test.dart, near "the shipped files are drafts"; wave-2-review-g2.md, S6): it no longer asserts that the shipped list is a draft; the gap is measured from the line above the version, whichever it is (the draft notice today, another line the day the sheet is sealed); show that the test still fails on the fault of the review of G2 (the kind line at top: 6) and say what it printed.
(e) "STILL OPEN, OUTSIDE THE FILES OF G2" (wave-2-review-g2.md, the last point of "Should be corrected"; decisions D62 (g) and D69 (d); docs/step-7/reviews/m5/wave-2-report-g1.md and wave-2-report-g2.md say what each task found of them): the two items of D62 (g) in integration_test/cell_notification_test.dart; the title of the LIN-22 test (test/rules/lin22_printed_limits_test.dart, about lines 72 to 74); the "hidden"-alone case of timed_step_part_test; the other items of D69 (d). Make your own table: each point, where it stands in the code TODAY (several were done since), then: done here (a test or a comment), or already done (the proof), or NOT DONE because it needs a file of lib/ or a device (reported, not built).
NOT IN THIS ROUND: any file of lib/; a content sheet; a .arb file; S3 of the review of G2; the two doc texts of D94 (c).`

const FIX = `You are called as the implementer of this project, for ONE SMALL ROUND, K12 (decision D97 of docs/step-7/decisions.md: read it whole, with D95 and D96).

You work in a NEW git worktree of your own, cut from main at ${args.main}. Check first "git rev-parse --show-toplevel", "git branch --show-current" and that ${args.main} is an ancestor of your HEAD. A new worktree has no packages and no generated code: tools/check.sh makes them (run it once before any change, and report its exit code; never two at the same time, and change no file while one runs). Flutter is /home/arnaud/Local_Installs/flutter/bin/flutter (not on PATH).

${NO_ADVISOR}

YOUR SCRATCH FOLDER, yours alone: ${SP}trip-k12 (create it). Never write or delete anything else under /tmp, and never write in the main checkout ${ROOT} nor in another worktree. At most ONE copy of the project in it; delete the whole copy at the end.

${SITUATION}

RULES THAT HOLD: those of the rounds before, word for word: read tools/workflows/trip-round-k5-part-2.js, the paragraph "RULES THAT HOLD" of its constant FIX (commits on your branch only, new commits, no git command that rewrites a file; COMMIT AS SOON AS A LETTER STANDS: an agent cut by the usage limit keeps only its commits; nothing from memory; the wall tests never loosened; an existing test corrected in its wrong lines only, each listed with its reason; tools/check.sh at exit 0 on your last commit with a clean tree). YOU CHANGE NO FILE OF lib/: "git diff --stat ${args.main} HEAD -- lib assets android pubspec.yaml pubspec.lock docs/content" must be empty at the end (quote it). BEFORE YOU BUILD ON A SENTENCE OF THIS BRIEF ABOUT WHAT THE CODE DOES, VERIFY IT IN THE CODE; if one is false, say it FIRST and do what the letter wants.

${SPEC}

Final report: tools/check.sh (before any change; on your last commit: last lines, exit code); your worktree, your branch, your commits; git status --short; the diff --stat above (empty); a sentence of the brief that the code proved false, FIRST; each letter (a) to (e): done (commit, tests, each fault and what it printed) or not done and why; for (a): the pattern, and every name of lib/ newly flagged with what was done of it; for (e): your table; existing test lines changed, each with its reason; "Decisions taken"; "What I did not do"; "Questions for Arnaud" (a diving question that no file answers, or "none"). In the structured answer, "stopped" is true ONLY if you stopped before the end on a point that needs the main session.`

const REVIEW = (fix) => `You are called as the reviewer of this project.

You read ONE SMALL ROUND, K12. ${SITUATION}

Say "do not merge yet" only if the round changes a file of lib/, weakens a test, or leaves the whole check failing; everything else goes under "Should be corrected" (later).

Commit to read: ${fix.end_commit} (branch ${fix.branch}, cut from main at ${args.main}); the round is "GIT_OPTIONAL_LOCKS=0 git diff ${args.main} ${fix.end_commit}". YOUR CHECKOUT: you are given a NEW git worktree of your own; make it a detached checkout of the commit to read: "git checkout --detach ${fix.end_commit}", then check "git rev-parse --show-toplevel" and "git rev-parse HEAD". A new checkout has no packages and no generated files: run tools/check.sh in it once, first (never two at the same time); report its last lines, its exit code, and git status --short before and after. Flutter is /home/arnaud/Local_Installs/flutter/bin/flutter (not on PATH). You commit nothing and change no file of the checkout beyond what tools/check.sh generates.

${NO_ADVISOR}

YOUR SCRATCH FOLDER, yours alone: ${SP}rv-trip-k12 (create it). Never write or delete anything else under /tmp, nothing in the main checkout ${ROOT} nor in another worktree. At most one copy of the project; delete the whole copy at the end. You start no device. NOTHING FROM MEMORY about rebreathers, cells or limits. A point of engineering or of presentation is a finding with the correction you recommend, never a question for Arnaud (decision D20).

${SPEC}

YOUR LENS: (1) NO FILE OF lib/ CHANGED ("git diff --stat ${args.main} ${fix.end_commit} -- lib assets android pubspec.yaml pubspec.lock docs/content", quoted, empty). (2) LETTER (a): the contract name by name, with twenty names of your own (camel case, capitals, small letters, plurals, both words in one name); the same pattern tried outside Dart (for instance in Python) on the two lists; the guard run on lib/: what it flags; every name added to the exceptions: is it truly not the version of a list (read where it is declared and where it is read)? The two faults of the letter planted: which test fails. (3) LETTER (b): the fault planted in your copy of lib/: the test fails; without it, it passes; the test presses inside the second and after it. (4) LETTERS (c) and (d): done; the About test still fails on the fault of the review of G2. (5) LETTER (e): the table of the implementer, each point verified in the code; nothing called "done" that is not. (6) EVERY CHANGED LINE OF AN EXISTING TEST, with its reason: none weakened. (7) Four faults of your own in what the round's tests are meant to catch; for each, which test fails, or none.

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
const fix = await agent(FIX, { label: 'implementer K12: the guard of the version; the missing tests', phase: 'Round', agentType: 'implementer', isolation: 'worktree', schema: IMPL_SCHEMA })
if (!fix || fix.stopped || fix.check_exit_code !== 0) return { fix, review: null }
phase('Review')
const rv = await agent(REVIEW(fix), { label: 'reviewer: the round K12', phase: 'Review', agentType: 'reviewer', isolation: 'worktree', schema: REVIEW_SCHEMA })
return { fix, review: rv }
