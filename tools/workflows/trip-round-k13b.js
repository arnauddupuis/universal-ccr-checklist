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
  name: 'trip-round-k13b',
  description: 'The round K13 continued in its worktree (decision D101): the row of the cell ages of a checklist says the same words as the home screen ("Nearing its end of life" for a galvanic cell from its installation date, "Nearing an age limit" otherwise): the line of a run learns the kind of its cell from the frozen cell types of the run. One implementer in the worktree of K13; then one reviewer and one domain-checker together; then one device-tester that builds the package, installs it over the package Arnaud has and photographs the warnings of a cell. Four agents on Opus 5.5.',
  phases: [
    { title: 'Round', detail: 'the kind of the cell on the line of a run; the words of a checklist' },
    { title: 'Review', detail: 'one reviewer and one domain-checker on the branch' },
    { title: 'Package', detail: 'the new release package, installed over his, the warnings of a cell photographed' },
  ],
}

// args: { main, k13, worktree, branch, before, has }   main: the commit of main the round K13 was cut from; k13: the last commit of K13; worktree, branch: those of K13, where this round continues; before: the document of the package before; has: the path of the package Arnaud has

const ROOT = '/home/arnaud/Code/universal-ccr-checklist'
const SP = '/tmp/claude-1000/s/999080772659/scratchpad/'
const M5 = 'docs/step-7/reviews/m5/'
const PKG = 'io.github.arnauddupuis.universalccrchecklist'
const NO_ADVISOR = `DO NOT CALL THE "advisor" TOOL, at any moment, even if your instructions suggest it: it runs on another model and Arnaud has asked that sub-agents never use it. Decide by yourself and report.`

const SITUATION = `THE SITUATION. Arnaud, the domain expert and the only user so far, is on a dive trip and tests the application on his own phone, a Pixel 8a on Android 16: the Sidewinder checklist, with galvanic cells. He has the package ${args.has}. The round K13 (decision D100 (c) of docs/step-7/decisions.md; its brief: the constant SPEC of tools/workflows/trip-round-k13.js; its report ${M5}round-k13-report.md, its review ${M5}round-k13-review.md: "merge", its domain check ${M5}round-k13-domain.md: ONE difference) changed the words of a cell that nears an age limit: "Nearing its end of life" is kept only for a GALVANIC cell and its limit from the INSTALLATION date, the other limits say "Nearing an age limit". It is on the branch ${args.branch} (commits ${args.main}..${args.k13}), NOT on main, and no package holds it. THE DIFFERENCE: in a CHECKLIST the row of the cell ages (lib/ui/run/run_rows.dart, about line 1222) draws the same widget, CellAgeWarnings, from RunEntryCellAge (lib/data/repositories/run_view.dart, a seam), which carries no kind of cell: so a checklist says "Nearing an age limit" for EVERY cell, while the home screen says "Nearing its end of life" for the same galvanic cell on the same day; and REQUIREMENTS.md line 179 names the checklist: "The warning is shown on the home screen, during the checklist and as a notification." Decision D101 (READ IT WHOLE) decides the correction: this round, K13b, in the same worktree.`

const SPEC = `WHAT IS BUILT (decision D101, letters (a) to (c)):
(a) THE LINE OF A RUN LEARNS THE KIND OF ITS CELL. RunEntryCellAge (lib/data/repositories/run_view.dart) GAINS one field, the kind of the cell of that position (the same type and the same meaning as the kind that the home screen, the screen of a unit and the screen of a cell hand to CellAgeWarnings since K13: decided, left open by the sheet, or not known), with its doc comment. It is READ WHERE THE JUDGEMENT OF THE AGE OF THAT ENTRY IS READ: from the FROZEN cell types of the run and the cell that the run gives that position at its date (follow how "judged" is built: the same file, the same cell), never from the cell types or the cells of today. The row of a checklist in progress hands it to the widget (lib/ui/run/run_rows.dart). THE RESULT: in a checklist in progress the row of the cell ages reads, for each cell, EXACTLY the line that the home screen reads for that cell on the date of the run: "Nearing its end of life: …" for a galvanic cell and its limit from installation, "Nearing an age limit: …" for the other limits. THIS IS AN ADDED FIELD OF A SEAM, allowed by decision D101 and by nothing else: no other signature or meaning of a seam changes; if a wall test lists the fields of that class, it gains the field, with this reason. NOTHING THAT A RUN STORES, RECORDS OR HASHES CHANGES: lib/data/db/** and what the closing writes are untouched ("GIT_OPTIONAL_LOCKS=0 git diff ${args.k13} HEAD -- lib/data/db" is empty: quote it); the kept files of closed runs still verify (which tests). In a RECORD the entry behaves as before (its judgement is not drawn again): say what the field holds there and that no line of a record changes by it. TESTS: test/ui/cells/cell_age_words_on_data_test.dart (the test of K13 on a real database with three cells, in the five languages) now expects, ON THE RUN SCREEN of a started checklist, "end of life" for the galvanic cell from its installation and the neutral words for the two others, the same lines as on the home screen (compare the two screens line by line in the test); a test of the repository: the kind of each entry against the frozen cell types (a galvanic cell, a solid state sensor, a cell whose kind the file leaves open, a position with no cell). FAULTS (each must fail a test; quote what it printed): the kind not handed to the widget by the run row; the kind always "galvanic"; the kind read from the cells of TODAY where the cell of the position was changed after the run started to a cell of another kind (build that case: the run keeps the cell of its date).
(b) THE BARE SENTENCE OF A WARNING OF A RUN STAYS NEUTRAL (lib/ui/run/run_texts.dart, warningSentence, the cause of a cell that nears a limit: "Nearing an age limit." since K13): no change of code; ONE TEST holds it (round-k13-review.md, "Should be corrected" 2): in each of the five languages the sentence equals the text of the key cellAgeNearingLimitNoLimit and does not hold the "end of life" words of that language (take them from the key cellAgeNearingNoLimit, do not type them). The fault 6 of that review (the old key) must now fail.
(c) THE TEST OF THE SCREEN OF A UNIT FINDS ITS BOXES BY THE POSITION OF THE CELL (round-k13-review.md, "Should be corrected" 3), not through the kind that the widget was given: a kind not handed to the widget then fails on the WORDS.
NOT IN THIS ROUND: anything else: the texts of K13 do not change; no new key; the notification; a record's stored content; a rule; a level.`

const FIX = `You are called as the implementer of this project, to CONTINUE ONE SMALL ROUND in the worktree where it was built: K13b (decision D101 of docs/step-7/decisions.md: read D100 and D101 whole).

YOU WORK IN AN EXISTING GIT WORKTREE, not in a new one and not in the folder you are started in: ${args.worktree}, on its branch ${args.branch}, whose tip is ${args.k13} (the round K13, by another implementer, which has finished: tools/check.sh passed there on that commit, so its packages and generated files are in place). START EVERY Bash CALL WITH "cd ${args.worktree} &&" and give every file tool an absolute path under ${args.worktree}. Check first "git rev-parse --show-toplevel" (that path), "git branch --show-current" (${args.branch}), "git rev-parse --short HEAD" (${args.k13}) and "git status --short" (empty): if one differs, STOP and report. You commit on that branch only, new commits. Flutter is /home/arnaud/Local_Installs/flutter/bin/flutter (not on PATH).

${NO_ADVISOR}

YOUR SCRATCH FOLDER, yours alone: ${SP}trip-k13b (create it). Never write or delete anything else under /tmp, and never write in the main checkout ${ROOT} nor in another worktree. At most ONE copy of the project in it (for the faults); delete the whole copy at the end.

${SITUATION}

RULES THAT HOLD: those of the rounds before, word for word: read tools/workflows/trip-round-k5-part-2.js, the paragraph "RULES THAT HOLD" of its constant FIX (new commits, no git command that rewrites a file; COMMIT AS SOON AS A LETTER STANDS; nothing from memory; the wall tests never loosened; an existing test corrected in its wrong lines only, each listed with its reason; test/ui/screens_room_test.dart must pass; tools/check.sh at exit 0 on your last commit with a clean tree: never two at the same time, and change no file while one runs). You change no content sheet, no rule, no level, no text, no value that a run records. BEFORE YOU BUILD ON A SENTENCE OF THIS BRIEF ABOUT WHAT THE CODE DOES, VERIFY IT IN THE CODE; if one is false, say it FIRST and build what the letter wants.

YOUR FILES: lib/data/repositories/run_view.dart (the one added field) and the place of lib/data/repositories/** that builds RunEntryCellAge; lib/ui/run/run_rows.dart (the one argument); the tests the letters name and those that follow (each changed line listed with its reason). If a letter needs another file of lib/, say which and why FIRST in your report.

${SPEC}

THEN LOOK AT YOUR OWN WORK (a test in your scratch folder that pumps the real run screen on 412 x 915 with the Roboto of the Flutter SDK and writes PNG pictures: ${M5}round-k5-report.md says how): the row of the cell ages of a checklist in progress on a unit with the three cells of the test of K13 (a galvanic cell inside the month before its limit from installation; a galvanic cell inside the month before its limit from manufacture; a solid state sensor inside the month before its limit), at 100% and at 200%. LOOK at each with your Read tool and commit them into docs/step-7/trip-device-run/ as k13b-run-ages-100.png and k13b-run-ages-200.png.

Final report: tools/check.sh on your last commit (last lines, exit code); your commits; git status --short; "GIT_OPTIONAL_LOCKS=0 git diff --stat ${args.k13} HEAD" whole; the diff of lib/data/db (empty); a sentence of the brief that the code proved false, FIRST; each letter (a) to (c): done (commit, tests, each fault and what it printed) or not done and why; for (a): where the kind is read, what it is in a record, which wall test changed; the pictures and what you saw in them; existing tests you corrected, each with its reason; "FOR THE DEVICE TESTER"; "Decisions taken"; "What I did not do"; "Questions for Arnaud" (a diving question that no file answers, or "none"). In the structured answer, end_commit is the SHORT hash (7 characters) of your last commit, and "stopped" is true ONLY if you stopped before the end on a point that needs the main session.`

const REVIEW = (fix) => `You are called as the reviewer of this project.

You read ONE SMALL ROUND, K13b, the continuation of K13. ${SITUATION}

If you say "merge", the commit ${fix.end_commit} becomes the next package that Arnaud installs on his phone during his trip: it holds K13 (already reviewed: "merge") and K13b. Say "do not merge yet" only for what makes a diver see or record something wrong, lose what he typed, or be unable to use a screen; everything else goes under "Should be corrected" (later).

Commit to read: ${fix.end_commit} (branch ${args.branch}); K13b is "GIT_OPTIONAL_LOCKS=0 git diff ${args.k13} ${fix.end_commit}" (the whole round is "git diff ${args.main} ${fix.end_commit}"). YOUR CHECKOUT: you are given a NEW git worktree of your own; make it a detached checkout of the commit to read: "git checkout --detach ${fix.end_commit}", then check "git rev-parse --show-toplevel" and "git rev-parse HEAD". A new checkout has no packages and no generated files: run tools/check.sh in it once, first (never two at the same time); report its last lines, its exit code, and git status --short before and after. Flutter is /home/arnaud/Local_Installs/flutter/bin/flutter (not on PATH). You commit nothing and change no file of the checkout beyond what tools/check.sh generates.

${NO_ADVISOR}

YOUR SCRATCH FOLDER, yours alone: ${SP}rv-trip-k13b (create it). Never write or delete anything else under /tmp, nothing in the main checkout ${ROOT} nor in another worktree. At most one copy of the project; delete the whole copy at the end. You start no device. NOTHING FROM MEMORY about rebreathers, cells or limits. A point of engineering or of presentation is a finding with the correction you recommend, never a question for Arnaud (decision D20).

${SPEC}

YOUR LENS: (1) EACH LETTER (a) to (c): done as decision D101 says; a test fails without it (plant the faults the letters name in your copy). (2) THE CHECKLIST AND THE HOME SCREEN SAY THE SAME, by your own probe on a real database seeded with the shipped files: a unit whose cells near each limit (a galvanic cell from installation; from manufacture; both at once; a solid state sensor; a cell with no date; a limit edited by the diver), a checklist started: the lines of the home screen and of the row of the cell ages of the run, side by side, at 100% and 200%, in English and in one other language: equal for each cell; then THE RUN KEEPS ITS OWN CELLS AND ITS FROZEN CELL TYPES: after the start, a cell changed to another kind, a cell corrected, a level edited: what the row of the run reads, and whether that is right by what "judged" already did before this round. (3) NOTHING STORED MOVED: "git diff ${args.k13} ${fix.end_commit} -- lib/data/db" empty; the canonical form of the hash untouched; the kept files of closed runs of schema versions 1 and 2 verify; a run closed BEFORE this round reads the same in its record (which lines of a record could the new field touch? none is expected: prove it); a run in progress stored by the package he has opens. (4) THE SEAM: only the one field added; every reader of RunEntryCellAge still compiles and means the same; the fake repositories of the tests give the field honestly (not a constant that hides a fault). (5) NOTHING ELSE CHANGED: every hunk belongs to a letter; no text; no .arb file; every changed line of an existing test with its reason; none weakened. (6) Five faults of your own in what K13b changed; for each, which test fails, or none.

Your report: tools/check.sh; your lens point by point, with the evidence and what you saw in the pictures docs/step-7/trip-device-run/k13b-*.png (LOOK at each); "Must be corrected before the merge"; "Should be corrected" (later); "FOR THE DEVICE TESTER"; "Questions for Arnaud" (or "none"); your verdict. In the structured answer, verdict is "merge" or "do not merge yet", and report is your whole report.

THE REPORT OF THE IMPLEMENTER (trust none of its claims):
${fix.report}`

const DOMAIN = (fix) => `You are called as the domain-checker of this project.

${SITUATION}

The round K13b is built: commit ${fix.end_commit} (branch ${args.branch}). You read that commit ("git show ${fix.end_commit}:<path>", or a detached checkout of it in the worktree you are given if your rules allow one: say which you did). You change no file and run no build of the application.

${NO_ADVISOR}

YOUR SCRATCH FOLDER, yours alone: ${SP}dc-trip-k13b (create it). Never write or delete anything else under /tmp, nothing in the main checkout ${ROOT} nor in another worktree. You start no device.

YOUR TASK. Your own report of K13, ${M5}round-k13-domain.md, found ONE difference, X1 (a checklist never says "end of life"). Decision D101 of docs/step-7/decisions.md decides it. NOTHING FROM MEMORY: a status is given against a quoted sentence of REQUIREMENTS.md or a decision. (1) IS X1 CLOSED? For each limit of each cell type of the generated cell types file (generate it into your scratch folder: "python3 -I -B tools/content/generate.py folder docs/content <scratch>/gen"), the words a diver reads when the limit is neared, in a table: cell type, limit, counted from; the words on the home screen; the words of the row of the cell ages of a checklist in progress (follow the code from lib/data/repositories/** where RunEntryCellAge is built to lib/ui/run/run_rows.dart and lib/widgets/cell_age/**; a probe test in a copy under your scratch folder if you need to run it: at most one copy, deleted at the end); equal or not. (2) THE BARE SENTENCE of a warning of a run and of a record ("Nearing an age limit."): D101 (b) keeps it neutral: is that true of every limit it can stand for (it says less than its source for one of them: say which, and that the decision records it)? (3) NOTHING ELSE MOVED IN THE WORDS: "GIT_OPTIONAL_LOCKS=0 git diff ${args.k13} ${fix.end_commit} -- lib/l10n docs/content" (empty is expected); the texts of K13 that you checked are the same.

YOUR REPORT, in markdown: the tables; "Differences" (each: where, what a diver reads, what the source says; a point that a decision records is NOT a difference); "Questions for Arnaud" (or "none"). In the structured answer: differences (their number), report (your whole report).

THE REPORT OF THE IMPLEMENTER (trust none of its claims):
${fix.report}`

const PACKAGE = (fix, rv, dc) => `You are called as the device-tester of this project.

${SITUATION}

The rounds K13 and K13b are finished and reviewed: the commit ${fix.end_commit} of the branch ${args.branch} becomes the next package that Arnaud installs. What a diver sees of it: the line of a cell that nears an age limit says "Nearing its end of life" only for a galvanic cell and its installation date, and "Nearing an age limit" for the other limits, ON THE HOME SCREEN, THE SCREEN OF A UNIT, THE SCREEN OF A CELL AND THE ROW OF THE CELL AGES OF A CHECKLIST (decisions D100 (c) and D101 of docs/step-7/decisions.md). YOUR TASK: BUILD THE RELEASE PACKAGE FROM THAT COMMIT, INSTALL IT ON A CLOUD DEVICE OVER THE PACKAGE HE HAS, AND PHOTOGRAPH THE POINTS BELOW, so that the main session can look at each picture before the package is given. You run no test and correct nothing; you NEVER connect to a phone. Every value you type is INVENTED and you say so; you state nothing about what a real cell reads.

THE CHECKOUT TO BUILD, AS IT IS: ${args.worktree} (the worktree of the round; its implementer has finished; tools/check.sh passed on ${fix.end_commit} in it: its generated files are the right ones). Start every Bash call with "cd ${args.worktree} &&"; check first "git rev-parse --short HEAD" (${fix.end_commit}) and "git status --short" (empty): if either differs, STOP and report. You change no file of it. Flutter is /home/arnaud/Local_Installs/flutter/bin/flutter (not on PATH); the Android SDK is /home/arnaud/Android/Sdk (adb in platform-tools, aapt2 and apksigner in build-tools/<version>/).

${NO_ADVISOR}

THE DEVICE. Genymotion Cloud through the genymotion skill (gmsaas is on PATH): Android 16, "gmsaas instances start dba512d7-021a-4f18-8fe5-38d4548dbcfb trip-dt-package-12 --max-run-duration 90", then "gmsaas instances adbconnect <uuid>". ONE instance, named trip-dt-package-12. An instance named "demo-android-16" may be listed: IT IS NOT OURS: never touch it. First "adb shell wm dismiss-keyguard" and "adb shell svc power stayon true". ALWAYS STOP THE INSTANCE YOU STARTED, also if something fails or you give up, then "gmsaas instances list", quoted in your report.

YOUR SCRATCH FOLDER, yours alone: ${SP}dt-trip-package-12 (create it): one log per command, the pictures named NN-what.png, and index.md updated after each picture (LOOK at each picture with your Read tool before you write its line). The tester of the package before left its helpers and its notes in ${SP}dt-trip-package-11/ (if they are still there): read them and copy what helps (you change nothing there); READ ${args.before} (its report: how it made a unit, its cells and a run in the old package, and installed over). Nothing else is written under /tmp.

THE THREE CELLS (INVENTED dates, counted so that each cell is INSIDE THE MONTH BEFORE one limit today; the review of K13, ${M5}round-k13-review.md, section "For the device tester", gives dates for 2026-12-10: check them against "adb shell date" and against the limits that the application shows on the screen of a cell, "Age limits"; state no limit from memory): cell 1, a galvanic cell that nears its limit from the INSTALLATION date only; cell 2, a galvanic cell that nears its limit from the MANUFACTURE date only; cell 3, a solid state sensor that nears its limit from the installation date, if the form offers that kind (if not, say so and enter a galvanic cell with no date).

WHAT TO DO:
1. BEFORE THE BUILD (decision D70 (a)): generate the checklist files again into your scratch folder ("python3 -I -B tools/content/generate.py folder docs/content <scratch>/gen") and "cmp" each with the file of the same name in assets/checklists/: if one differs, STOP: no build.
2. THE BUILD: "flutter build apk --release". The exit code, the last lines, the size and the sha256 of build/app/outputs/flutter-apk/app-release.apk; "aapt2 dump badging" (identifier, version, minSdk, targetSdk, label); "aapt2 dump permissions": every permission, quoted: the same list as ${args.before} and NO android.permission.INTERNET: any difference is said FIRST; "apksigner verify --print-certs" (the same certificate digest as in that document). Copy the package to ${SP}dt-trip-package-12/universal-ccr-checklist-trip-${fix.end_commit}.apk and say its sha256 again.
3. FIRST THE PACKAGE HE HAS, THEN THE NEW ONE OVER IT: install ${args.has} (a file of the main checkout: you read it, you change nothing there; say its sha256: e966f2a510bde7ca735885939dbeacd660f4029aa674f4880909ee760c79ea57 is expected); in it: the disclaimer; a unit of the Sidewinder model (an invented name); the three cells above; a picture of the home screen, of the screen of the unit and of the screen of each cell IN THE OLD PACKAGE (every such line reads "Nearing its end of life: …" there), each line quoted; the "Predive Checklist" started (Metric), an invented location, a picture of its row of the cell ages (the lines quoted), left in progress (the home key). THEN "adb install -r" of the NEW package (quote "Success"; if Android refuses, SAY IT FIRST): the unit, its cells and the run in progress are still there.
4. THE WORDS, IN THE NEW PACKAGE (a picture of each, each line quoted whole from "uiautomator dump"): the home screen; the screen of the unit; the screen of each cell; THE RUN IN PROGRESS, its row of the cell ages (the run started in the old package), and the same row in a SECOND checklist started in the new package after the first is cancelled or aborted (say which you did): everywhere cell 1 reads "…Nearing its end of life: on <date> it reaches <limit> from its installation."; cell 2 reads "…Nearing an age limit: on <date> it reaches <limit> from its manufacture."; cell 3 (a solid state sensor) reads "…Nearing an age limit: on <date> it reaches <limit> from its installation.". Each: right, or wrong (what). THE HOME SCREEN AND THE ROW OF THE RUN SAY THE SAME LINE FOR EACH CELL: say it, or what differs. The level word before it (Info), the date and the limit are the same as in the old package (compare with your pictures of point 3). Where a checklist shows a bare warning of a cell beside a value (the worksheet of the millivolts, the final confirmation), it reads "Nearing an age limit." for the three cells: quote one if you meet it; do not complete a whole run for it.
5. AT 200% ("adb shell settings put system font_scale 2.0", read back; back to 1.0 at the end, read back): the home screen, the screen of the unit and the row of the cell ages of the run: the lines whole, nothing cut. THEN IN FRENCH at 100% (the language in the settings of the application; back to the setting before at the end): the same three lines on the screen of the unit and in the run, quoted.
6. THE DRAFT NOTICE (a test of K13 now holds it; you look at it): on the screen of a cell change and on the form of a cell (new, corrected): "Draft, not validated: do not use it for a dive" is shown (a picture of each).
7. A TIMER STILL ALERTS: in the run in progress, the notifications allowed from a timed step and "adb shell appops set ${PKG} SCHEDULE_EXACT_ALARM allow" (leave the application and come back), the timer of the shortest timed step started, the home key, its end: the notification in the shade (a picture) and "adb shell dumpsys notification --noredact | grep -A 12 ${PKG}" quoted. IF NO NOTIFICATION IS POSTED, SAY IT FIRST.
8. Stop the instance.

YOUR REPORT (it is saved as a document of the project by the main session, so write it whole in your final answer, in markdown): "Results to read first"; the checkout; points 1 and 2 with their commands, exit codes and quoted output (the package: path of the copy, size, sha256, signer; the permissions); point 3 (the dates you entered and why; the install over: quoted; what was kept); the INDEX of the pictures whole; for EACH point of 4 to 7: what the screen shows, with the texts quoted, and one word: right, or wrong (what); "WHAT STILL LOOKS WRONG, IN THE ORDER A DIVER WOULD MIND"; what you could not do and why (this device draws no on-screen keyboard: say so); the instance stopped, with the output of "gmsaas instances list"; "git status --short" of the checkout at the end; "Questions for Arnaud": none expected.

WHAT THE REVIEWER OF K13b SAID (for your information):
${rv.report}

WHAT THE DOMAIN-CHECKER SAID (for your information):
${dc ? dc.report : 'its report is missing'}`

const IMPL_SCHEMA = {
  type: 'object',
  properties: {
    end_commit: { type: 'string', description: 'the SHORT hash (7 characters) of your last commit' },
    check_exit_code: { type: 'integer' },
    stopped: { type: 'boolean', description: 'true ONLY if you stopped before the end on a point that needs the main session' },
    report: { type: 'string', description: 'the whole final report, in markdown' },
  },
  required: ['end_commit', 'check_exit_code', 'stopped', 'report'],
}
const REVIEW_SCHEMA = {
  type: 'object',
  properties: {
    verdict: { type: 'string', enum: ['merge', 'do not merge yet'] },
    report: { type: 'string', description: 'the whole report, in markdown' },
  },
  required: ['verdict', 'report'],
}
const DOMAIN_SCHEMA = {
  type: 'object',
  properties: {
    differences: { type: 'integer' },
    report: { type: 'string', description: 'the whole report, in markdown' },
  },
  required: ['differences', 'report'],
}

phase('Round')
const fix = await agent(FIX, { label: 'implementer K13b: the kind of the cell on the line of a run, in the worktree of K13', phase: 'Round', agentType: 'implementer', schema: IMPL_SCHEMA })
if (!fix || fix.stopped || fix.check_exit_code !== 0) return { fix, review: null, domain: null, pkg: null }
phase('Review')
const [rv, dc] = await parallel([
  () => agent(REVIEW(fix), { label: 'reviewer: the round K13b', phase: 'Review', agentType: 'reviewer', isolation: 'worktree', schema: REVIEW_SCHEMA }),
  () => agent(DOMAIN(fix), { label: 'domain-checker: the words of a checklist and of the home screen, K13b', phase: 'Review', agentType: 'domain-checker', isolation: 'worktree', schema: DOMAIN_SCHEMA }),
])
if (!rv || rv.verdict !== 'merge' || !dc || dc.differences !== 0) return { fix, review: rv, domain: dc, pkg: null }
phase('Package')
const pkg = await agent(PACKAGE(fix, rv, dc), { label: 'device-tester: the package of the rounds K13 and K13b, installed over his', phase: 'Package', agentType: 'device-tester' })
return { fix, review: rv, domain: dc, pkg }
