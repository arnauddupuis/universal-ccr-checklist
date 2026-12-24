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
  name: 'trip-round-k9b',
  description: 'The round K9, continued (decision D84): its implementer stopped on a point for the main session (the order of the view leaves the info of a cell above the critical warnings of a reading in oxygen); a second implementer in the same worktree draws the boxes of a line by level, the most serious first; then the reviewer on the whole round and the device-tester. The round: the boxes of a line of the worksheet; what cannot be judged for an unknown cell type waits like a value; two tests that the review of K8 found missing. One implementer, one reviewer, then one device-tester that builds the package and photographs a critical warning of the linearity. Three agents on Opus 5.5, one after the other.',
  phases: [
    { title: 'Round', detail: 'the order of the boxes, with its tests' },
    { title: 'Review', detail: 'one reviewer on the branch' },
    { title: 'Package', detail: 'the new release package, installed, the worksheet photographed' },
  ],
}

// args: { main, before, worktree, branch, commit, first_report }   the worktree and the branch of the round K9, the commit its first implementer stopped on, the path of its report   main: the commit of main the round is cut from; before: the document of the package before (docs/step-7/trip-release-package-6.md)

const ROOT = '/home/arnaud/Code/universal-ccr-checklist'
const SP = '/tmp/claude-1000/s/999080772659/scratchpad/'
const M4 = 'docs/step-7/reviews/m4/'
const M5 = 'docs/step-7/reviews/m5/'
const PKG = 'io.github.arnauddupuis.universalccrchecklist'
const NO_ADVISOR = `DO NOT CALL THE "advisor" TOOL, at any moment, even if your instructions suggest it: it runs on another model and Arnaud has asked that sub-agents never use it. Decide by yourself and report.`

const SITUATION = `THE SITUATION. Arnaud, the domain expert and the only user so far, is on a dive trip and TESTS the application on his own phone, a Pixel 8a on Android 16 (a screen about 412 dp wide): the Sidewinder checklist, from its start to its record. He wrote on 2026-12-09: "congratulations, it is a very good first build", then "You can fix and continue". Milestones M4 to M7 are on main; three rounds of this morning, K6, K7 and K8, gave him three packages (decisions D76 to D82 of docs/step-7/decisions.md). The round K8 changed which boxes of a line of the worksheet wait while its field has the focus (D80 (a): what is said about the CELL stays; the judgement of the VALUE being typed still waits), and with it the ORDER of the boxes. Decision D83 is the specification of this round.`

const SPEC = `WHAT IS BUILT (decision D83, letters (a) to (d)):
(a) THE MOST SERIOUS FIRST (decision D84, which replaces letter (a) of D83 and is on main, NOT in the worktree of the round: this letter is its whole content). In a line of the worksheet drawn cell by cell (lib/ui/run/parts/worksheet_part.dart, _judgements), the boxes of ALL the slots of the line are drawn BY LEVEL: the critical warnings first, then the warnings, then the infos, then the neutral boxes (what is not judged, what waits for something); a warning "at least" its level counts at that level; the order of the levels is the order of WarningLevel, as docs/step-7/rules.md says ("the order of the levels is the order of WarningLevel (index), never a number"): read which end is the most serious in the code, do not suppose it; WITHIN a level, the order the view gives (the slots in the order of the columns, then the judgements of a slot in their order): the sort is stable. In a run and in a record. WHY: the first implementer of K9 built D83 (a) as written (the order of the view) and showed that it leaves, in the line of a reading in oxygen, the blue info of a missing manufacture date ABOVE the critical warnings of the reading and of its linearity (REQUIREMENTS.md line 124: "I wouldn't dive with a number below 75%: it is a critical warning."): the info sits on the slot of the reading in air, which comes first in the line, the critical warnings on the slot of the reading in oxygen; it was so since the round K5 (the picture docs/step-7/trip-device-run/k5-worksheet-R42-100-warnings.png). A diver must meet the most serious box first. WHAT DOES NOT CHANGE: which boxes wait while a field has the focus (D80 (a); letter (b) below): a judgement that is not about the cell, on the slot of a field that has the focus, is left out until the focus leaves; the others are drawn, by level. So when the diver leaves a field whose value raises a critical warning, it appears at the top of the boxes of the line and what is under it moves down: wanted.
(b) WHAT CANNOT BE JUDGED FOR AN UNKNOWN CELL TYPE WAITS LIKE A VALUE. aboutTheCell counts NotJudgedReason.cellTypeUnknown as about the cell; the rules also give that reason on the slot of a VALUE, where it can depend on the number typed (a zero in air when no level exists for that quantity: lib/rules/judge_run.dart, _levelChecks; round-k8-review.md, "Should" 1). The view cannot tell the two apart: cellTypeUnknown goes to the side that waits (the cautious side, as the reviewer says of the age reasons that a value limit can also give). No shipped list has such a cell type.
(c) THE TEST THAT WAS MISSING (round-k8-review.md, "Should" 2): a widget test that puts a judgement of a VALUE (cause valueLimit; built by hand: INVENTED, named so) on the slot of the field of cell 1 in air, on the real shipped Sidewinder list or on the smallest view that draws the worksheet part: hidden while the field has the focus, also after a text is typed; shown when the focus leaves; and, with a box about the cell on the same slot, the box of the value is drawn ABOVE it. Its expectation is written out, never taken from aboutTheCell.
(d) THE PICTURE OF THE SETTINGS AT 200% (docs/step-7/trip-device-run/k8-settings-reminders-200.png shows no line after an ask: "Should" 5): made again with the line of decision D81 ("Notifications are still not allowed; they are turned on in the notification settings of Android."), under the same name.
NOT IN THIS ROUND: the floating line over the last button of a screen; the info of a cell that appears only with its first reading (it is the view that places it on the first value: a change of the repository, later); anything a run records or judges; a rule; a content sheet; a seam; a text.`

const CONT = `You are called as the implementer of this project, to CONTINUE the round K9. Its first implementer did letters (a) to (d) of decision D83 and STOPPED on a point for the main session (tools/check.sh at exit 0 on ${args.commit}): the order that D83 (a) asked for, the order of the view, leaves the info of a cell above the critical warnings of a reading in oxygen. Its report is ${ROOT}/${args.first_report} (a file of the main checkout: read it there, whole, first; write nothing there). The main session has decided: letter (a) below (decision D84).

WHERE YOU WORK. You are NOT given a new worktree: you work in the worktree of the round, ${args.worktree} (branch ${args.branch}, at ${args.commit}, cut from main at ${args.main}). Start every Bash call with "cd ${args.worktree} &&"; check first "git rev-parse --show-toplevel", "git branch --show-current", "git rev-parse --short HEAD" (${args.commit}) and "git status --short" (empty): if one differs, STOP and report. The packages and the generated code are there. Flutter is /home/arnaud/Local_Installs/flutter/bin/flutter (not on PATH). Never run two tools/check.sh at the same time.

${NO_ADVISOR}

YOUR SCRATCH FOLDER: ${SP}trip-k9 (the first implementer's: its probe, its picture test, its faults script; make a new copy of the project when you need one, at most one). Never write or delete anything else under /tmp, and never write in the main checkout ${ROOT} nor in another worktree. Delete the build and .dart_tool folders of your copy at the end.

${SITUATION}

RULES THAT HOLD: those of the round (the constant FIX of tools/workflows/trip-round-k9.js in the worktree, "RULES THAT HOLD"): commits on this branch only, new commits; nothing from memory; no seam changed; an existing test corrected in its wrong lines only, each listed with its reason; tools/check.sh at exit 0 on your last commit with a clean tree. You change no rule, no content sheet, no text, no value that a run records; only lib/ui/run/parts/worksheet_part.dart and the tests of test/ui/run/** that follow, and the pictures.

${SPEC}

WHAT YOU DO. (1) _judgements of worksheet_part.dart: letter (a) above; its comments say what is now true and cite D84. (2) THE TESTS: on the real shipped Sidewinder list (test/ui/run/real_sidewinder_reads.dart, the state that the first implementer used: read its probe), the line of cell 3 in oxygen: the two critical boxes, then the info, in a run (the focus elsewhere) and in a record; with the focus in its field: the info alone; the line of a cell in air whose reading raises a critical warning: the critical box above the info; and a line built by hand (INVENTED judgements, named so) that carries, in a mixed order over two slots, a warning, an info, two critical warnings, an "at least" warning and a box that is not judged: drawn critical, critical (in the order of the view), then the warnings (the "at least" at its level, in the order of the view), the info, the neutral box last. The tests of the first implementer that pin the order of the view (test/ui/run/parts/worksheet_judgement_order_test.dart, and the comment of worksheet_focus_real_test.dart) are corrected in their wrong lines only, each listed with its reason. (3) THE PICTURES: docs/step-7/trip-device-run/k9-worksheet-oxygen-info-above-critical.png is removed in a new commit (it shows the order that no longer exists) and k9-worksheet-critical-above-info.png is made (the same line: the two red boxes above the blue one); k9-worksheet-typing.png and k9-worksheet-air-critical-above-info.png made again if they changed; LOOK at each with your Read tool. (4) FAULTS, in a copy, each seen to fail: the order of the view again; the least serious first; a sort that is not stable (two boxes of one level exchanged); a neutral box before an info; a judgement of a value shown while its field has the focus. (5) tools/check.sh at exit 0 on your last commit, clean tree.

Final report (short): tools/check.sh (last lines, exit code); your commits; git status --short; what you changed; which end of WarningLevel is the most serious, with the line of the code; each test and each fault with what it printed; existing tests you corrected, each with its reason; the pictures and what you saw in them; "FOR THE DEVICE TESTER"; "Questions for Arnaud": none expected. In the structured answer, worktree and branch are those above, end_commit is your last commit, and "stopped" is true ONLY if you stopped before the end on a point that needs the main session.`

const FIX = `You are called as the implementer of this project, for ONE VERY SMALL ROUND, K9, on the worksheet of the run screen (decision D83 of docs/step-7/decisions.md: read it whole; the letters below repeat it).

You work in a NEW git worktree of your own, cut from main at ${args.main}. Check first "git rev-parse --show-toplevel", "git branch --show-current" and that ${args.main} is an ancestor of your HEAD. A new worktree has no packages and no generated code: tools/check.sh makes them (run it once before any change, and report its exit code). Flutter is /home/arnaud/Local_Installs/flutter/bin/flutter (not on PATH).

${NO_ADVISOR}

YOUR SCRATCH FOLDER, yours alone: ${SP}trip-k9 (create it). Never write or delete anything else under /tmp, and never write in the main checkout ${ROOT} nor in another worktree. At most ONE copy of the project in it; delete its build and .dart_tool folders at the end.

${SITUATION}

RULES THAT HOLD: those of the rounds before, word for word: read tools/workflows/trip-round-k5-part-2.js, the paragraph "RULES THAT HOLD" of its constant FIX (commits on your branch only, new commits, no git command that rewrites a file; COMMIT AS SOON AS A LETTER STANDS; nothing from memory; THE SEAMS are not changed in signature or meaning; the wall tests never loosened; an existing test corrected in its wrong lines only, each listed with its reason; a test that opens the run screen on a real database waits with settleOnData(tester, until: runScreenRead); test/ui/screens_room_test.dart must pass; tools/check.sh at exit 0 on your last commit with a clean tree). You change no content sheet, no rule, no value that a run records, no text.

READ FIRST: decisions D80, D82, D83; ${M5}round-k8-report.md, letter (a); ${M5}round-k8-review.md, point (2) and "Should be corrected" 1 to 3; lib/ui/run/parts/worksheet_part.dart (aboutTheCell, _judgements) and its tests (test/ui/run/worksheet_focus_real_test.dart and the unit table of aboutTheCell).

YOUR FILES: lib/ui/run/parts/worksheet_part.dart and the tests of test/ui/run/** that follow; docs/step-7/trip-device-run/k8-settings-reminders-200.png for letter (d) (a test of yours in the scratch folder makes it: ${M5}round-k5-report.md says how).

${SPEC}

THEN LOOK AT YOUR OWN WORK: a picture, made by a test in your scratch folder on the real shipped list at 412 x 915 with the Roboto of the Flutter SDK, of the line of a cell of the worksheet in oxygen that carries BOTH a critical warning of its linearity (INVENTED readings that give a linearity under 75%: say them and the number the application shows) and the info of a missing manufacture date, the focus elsewhere: the red box above the blue one; and the same line with the focus in its field after a new reading is typed: what is shown. LOOK at them with your Read tool and commit them into docs/step-7/trip-device-run/ as k9-worksheet-critical-above-info.png and k9-worksheet-typing.png.
FAULTS (in a copy; each must make a test fail; say what each printed): the boxes about the cell drawn first again; a judgement of a value shown while its field has the focus; cellTypeUnknown counted as about the cell; the info of the cell hidden while its field has the focus (the fault of K8, still caught).

Final report: tools/check.sh (before any change; on your last commit: last lines, exit code); your worktree, your branch, your commits; git status --short; a seam that you changed, FIRST (none is expected); each letter (a) to (d): done (commit, tests, the fault and what it printed) or not done and why; the pictures and what you saw in them; existing tests you corrected, each with its reason; "FOR THE DEVICE TESTER"; "Decisions taken"; "What I did not do"; "Questions for Arnaud" (a diving question that no file answers, or "none"). In the structured answer, "stopped" is true ONLY if you stopped before the end on a point that needs the main session.`

const REVIEW = (fix) => `You are called as the reviewer of this project.

You read ONE VERY SMALL ROUND, K9, on the worksheet of the run screen. ${SITUATION}

If you say "merge", this commit becomes the next package that Arnaud installs on his phone during his trip. Say "do not merge yet" only for what makes a diver see or record something wrong, lose what he typed, or be unable to use a screen; everything else goes under "Should be corrected" (later).

Commit to read: ${fix.end_commit} (branch ${fix.branch}, cut from main at ${args.main}); the round is "GIT_OPTIONAL_LOCKS=0 git diff ${args.main} ${fix.end_commit}". YOUR CHECKOUT: you are given a NEW git worktree of your own; make it a detached checkout of the commit to read: "git checkout --detach ${fix.end_commit}", then check "git rev-parse --show-toplevel" and "git rev-parse HEAD". A new checkout has no packages and no generated files: run tools/check.sh in it once, first; report its last lines, its exit code, and git status --short before and after. Flutter is /home/arnaud/Local_Installs/flutter/bin/flutter (not on PATH). You commit nothing and change no file of the checkout beyond what tools/check.sh generates.

${NO_ADVISOR}

YOUR SCRATCH FOLDER, yours alone: ${SP}rv-trip-k9 (create it). Never write or delete anything else under /tmp, nothing in the main checkout ${ROOT} nor in another worktree. At most one copy of the project; delete its build and .dart_tool folders at the end. You start no device. NOTHING FROM MEMORY about rebreathers, cells or limits. A point of engineering or of presentation is a finding with the correction you recommend, never a question for Arnaud (decision D20).

${SPEC}

READ: decisions D80, D82, D83 (its letter (a) is REPLACED by letter (a) above, decision D84, which is not in your checkout); the TWO reports named at the end of this brief (trust none of their claims); the pictures docs/step-7/trip-device-run/k9-*.png and k8-settings-reminders-200.png (LOOK at each with your Read tool and say what you see).

YOUR LENS: (1) EACH LETTER of D83: done as the decision says; a test fails without it (plant the fault the letter names in your copy). (2) THE ORDER, by your own probe on the real shipped Sidewinder list (test/ui/run/real_sidewinder_reads.dart, 412 x 915): for a line of the worksheet in air and one in oxygen, in a run and in a record, print the judgements of the slots as the view gives them (slot, level, cause) and the boxes as the screen draws them, top to bottom: the boxes are those judgements BY LEVEL, the most serious first, and in the order of the view within a level; nothing missing, nothing twice; the end of WarningLevel that the code takes as the most serious IS the critical one (read the enum and what REQUIREMENTS.md, "Warning levels", says: quote both); a neutral box never comes before a box of a level; with the focus in the field of the line: exactly the judgements that are not about the cell on THAT slot are left out, the others at their place. (3) NOTHING THAT JUDGES A TYPED VALUE IS DRAWN EARLIER THAN BEFORE K8, and what K8 gained is kept: the info of a cell does not go when its field takes the focus, and nothing moves at the focus alone (the bounds of the rows before and after). (4) NOTHING A RUN RECORDS OR JUDGES CHANGED, and nothing else: every hunk belongs to a letter; no seam; no text; no assertion weakened (every changed line of an existing test, with its reason). (5) Six faults of your own; for each, which test fails, or none.

Your report: tools/check.sh; your lens point by point, with the evidence and what you saw in each picture; "Must be corrected before the merge"; "Should be corrected" (later); "FOR THE DEVICE TESTER"; "Questions for Arnaud" (or "none"); your verdict. In the structured answer, verdict is "merge" or "do not merge yet", and report is your whole report.

THE REPORT OF THE IMPLEMENTER:
${fix.report}`

const PACKAGE = (fix, rv) => `You are called as the device-tester of this project.

${SITUATION}

A very small round, K9, is finished and reviewed: the commit ${fix.end_commit} of the branch ${fix.branch} becomes the next package that Arnaud installs. YOUR TASK: BUILD THE RELEASE PACKAGE FROM THAT COMMIT, INSTALL IT ON A CLOUD DEVICE, AND PHOTOGRAPH THE POINTS BELOW, so that the main session can look at each picture before the package is given. You run no test and correct nothing; you NEVER connect to a phone.

THE CHECKOUT TO BUILD, AS IT IS: ${fix.worktree} (the worktree of the round; its implementer has finished; tools/check.sh passed on ${fix.end_commit} in it: its generated files are the right ones). Start every Bash call with "cd ${fix.worktree} &&"; check first "git rev-parse --short HEAD" (${fix.end_commit}) and "git status --short" (empty): if either differs, STOP and report. You change no file of it. Flutter is /home/arnaud/Local_Installs/flutter/bin/flutter (not on PATH); the Android SDK is /home/arnaud/Android/Sdk (adb in platform-tools, aapt2 and apksigner in build-tools/<version>/).

${NO_ADVISOR}

THE DEVICE. Genymotion Cloud through the genymotion skill (gmsaas is on PATH): Android 16, "gmsaas instances start dba512d7-021a-4f18-8fe5-38d4548dbcfb trip-dt-package-7 --max-run-duration 90", then "gmsaas instances adbconnect <uuid>". ONE instance, named trip-dt-package-7. An instance named "demo-android-16" may be listed: IT IS NOT OURS: never touch it. First "adb shell wm dismiss-keyguard" and "adb shell svc power stayon true". ALWAYS STOP THE INSTANCE YOU STARTED, also if something fails or you give up, then "gmsaas instances list", quoted in your report.

YOUR SCRATCH FOLDER, yours alone: ${SP}dt-trip-package-7 (create it): one log per command, the pictures named NN-what.png, and index.md updated after each picture (LOOK at each picture with your Read tool before you write its line). Helpers that parse a uiautomator dump and tap a text were left by earlier testers in ${SP}dt-trip-package-5/ and ${SP}dt-trip-package-6/ (if they are still there): read them and copy what helps. Nothing else is written under /tmp. Every value you type is INVENTED and you say so.

WHAT TO DO:
1. BEFORE THE BUILD (decision D70 (a)): generate the checklist files again into your scratch folder ("python3 -I -B tools/content/generate.py folder docs/content <scratch>/gen") and "cmp" each with the file of the same name in assets/checklists/: if one differs, STOP: no build.
2. THE BUILD: "flutter build apk --release". The exit code, the last lines, the size and the sha256 of build/app/outputs/flutter-apk/app-release.apk; "aapt2 dump badging" (identifier, version, minSdk, targetSdk, label); "aapt2 dump permissions": every permission, quoted: the same list as ${args.before} and NO android.permission.INTERNET: any difference is said FIRST; "apksigner verify --print-certs" (the same certificate digest as in that document). Copy the package to ${SP}dt-trip-package-7/universal-ccr-checklist-trip-${fix.end_commit}.apk and say its sha256 again.
3. ON THE DEVICE, at the normal text size, a new installation: the disclaimer, a unit of the Sidewinder model (an invented name), its three galvanic cells with NO manufacture date (an invented installation date a few weeks before today), the "Predive Checklist" started from the screen of the unit (Metric). Each picture looked at:
 THE WORKSHEET IN AIR: type the three readings in air (INVENTED: 10.3, 10.6, 10.9, the fixtures of integration_test/outcomes_test.dart); with the focus in the field of cell 2: the info of cell 1 and of cell 2 are there (a picture); move the focus to another field: the same rows at the same place (the bounds).
 THE WORKSHEET IN OXYGEN, A LINEARITY UNDER 75%: go to the step of the readings in oxygen; in cell 1 type an INVENTED reading that gives a linearity far under 75% (for the reading 10.3 in air, 30.0: the application computes the number: quote what it shows; you state nothing about what a real cell reads); WHILE THE FIELD STILL HAS THE FOCUS: a picture: NO warning of the value is shown, the info of the cell is there; then touch the field of cell 2: a picture of the line of cell 1: the CRITICAL boxes (of the reading and of its linearity: their words quoted) are drawn ABOVE the blue info of the missing manufacture date (decision D84: IF THE INFO IS ABOVE THEM, SAY IT FIRST IN YOUR REPORT); say the order of every box of that line, top to bottom, with the bounds. Type the fixtures 48.4 and 49.6 in cells 2 and 3 and leave: their lines (no critical box; the order).
 THE RECORD: abort this run from the menu of the bar, with an invented reason (an aborted checklist is kept in the history: REQUIREMENTS.md line 173); open its record from "Past checklists" on the screen of the unit: the line of cell 1 in the worksheet in oxygen: the same order (the critical box above the info): a picture.
 A TIMER STILL ALERTS (it is asked at every package): in a new run, allow the notifications from a timed step and the exact alarms ("adb shell appops set ${PKG} SCHEDULE_EXACT_ALARM allow", then leave the application and come back), start the timer of the shortest timed step, press the home key and wait for its end: the notification in the shade (a picture) and "adb shell dumpsys notification --noredact | grep -A 12 ${PKG}" quoted. IF NO NOTIFICATION IS POSTED, SAY IT FIRST. Cancel that run.
4. AT 200% ("adb shell settings put system font_scale 2.0", read back; back to 1.0 at the end, read back): the record of the aborted run, the line of cell 1 in oxygen: the critical box above the info, nothing cut.
5. Stop the instance.

YOUR REPORT (it is saved as a document of the project): points 1 and 2 with their commands, exit codes and quoted output (the package: path of the copy, size, sha256, signer; the permissions); the INDEX of the pictures whole; for EACH point of 3 and 4: what the screen shows, with the texts quoted, the bounds where they are asked, and one word: right, or wrong (what); "WHAT STILL LOOKS WRONG, IN THE ORDER A DIVER WOULD MIND"; what you could not do and why (this device draws no on-screen keyboard: say so); the instance stopped, with the output of "gmsaas instances list"; "git status --short" of the checkout at the end; "Questions for Arnaud": none expected.

WHAT THE REVIEWER OF THE ROUND SAID (for your information):
${rv.report}`

const IMPL_SCHEMA = {
  type: 'object',
  properties: {
    worktree: { type: 'string' }, branch: { type: 'string' }, end_commit: { type: 'string' },
    check_exit_code: { type: 'integer' }, seam_changed: { type: 'boolean' },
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
const cont = await agent(CONT, { label: 'implementer K9, continued: the boxes of a line by level (decision D84)', phase: 'Round', agentType: 'implementer', schema: IMPL_SCHEMA })
if (!cont || cont.stopped || cont.check_exit_code !== 0) return { fix: cont, review: null, pkg: null }
const fix = { worktree: args.worktree, branch: args.branch, end_commit: cont.end_commit, report: `THE REPORT OF THE FIRST IMPLEMENTER (letters (a) to (d) of D83; its letter (a) is replaced by the second) is not in your checkout: it is the file ${ROOT}/${args.first_report} of the main checkout: READ IT THERE, whole (you write nothing there).\n\nTHE SECOND IMPLEMENTER (letter (a) as decision D84 gives it):\n${cont.report}` }
phase('Review')
const rv = await agent(REVIEW(fix), { label: 'reviewer: the round K9 with its second part', phase: 'Review', agentType: 'reviewer', isolation: 'worktree', schema: REVIEW_SCHEMA })
if (!rv || rv.verdict !== 'merge') return { fix, review: rv, pkg: null }
phase('Package')
const pkg = await agent(PACKAGE(fix, rv), { label: 'device-tester: the package of the round K9, the worksheet photographed', phase: 'Package', agentType: 'device-tester' })
return { fix, review: rv, pkg }
