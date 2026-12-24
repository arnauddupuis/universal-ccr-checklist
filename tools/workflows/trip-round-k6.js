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
  name: 'trip-round-k6',
  description: 'The trip build while Arnaud tests it: a small round on what a diver meets on the phone (the list that jumps when a menu closes, "Required" under a filled field, the repeated percent sign, a word after an abort and a cancel, a line that says the phone will alert, the icon of the application, a screen reader on an empty cell of the worksheet). One implementer, one reviewer, then one device-tester that builds the package and photographs each point. Three agents on Opus 5.5, one after the other.',
  phases: [
    { title: 'Round', detail: 'seven small points of the screens, each with its test' },
    { title: 'Review', detail: 'one reviewer on the branch' },
    { title: 'Package', detail: 'the new release package, installed, each point photographed' },
  ],
}

// args: { main }

const ROOT = '/home/arnaud/Code/universal-ccr-checklist'
const SP = '/tmp/claude-1000/s/999080772659/scratchpad/'
const M5 = 'docs/step-7/reviews/m5/'
const NO_ADVISOR = `DO NOT CALL THE "advisor" TOOL, at any moment, even if your instructions suggest it: it runs on another model and Arnaud has asked that sub-agents never use it. Decide by yourself and report.`

const SITUATION = `THE SITUATION. Arnaud, the domain expert and the only user so far, is on a dive trip and TESTS the application on his own phone, a Pixel 8a on Android 16 (a screen about 412 dp wide): the Sidewinder checklist, from its start to its record. He wrote on 2026-12-09: "congratulations, it is a very good first build", then "You can fix and continue". Milestones M5, M6 and M7 are on main (decisions D61 to D76 of docs/step-7/decisions.md; the whole check passes). The screens were photographed on a device and looked at (decisions D72 to D74; docs/step-7/trip-device-pictures.md; docs/step-7/trip-release-package-2.md): what follows is the list of small things that a diver meets on the phone and that those looks left for later. Decision D76 is the specification of this round.`

const FIX = `You are called as the implementer of this project, for ONE SMALL ROUND, K6, on the screens of the trip build: seven small points that a diver meets on the phone (decision D76 (a) to (g) of docs/step-7/decisions.md: read it whole; the letters below repeat it).

You work in a NEW git worktree of your own, cut from main at ${args.main}. Check first "git rev-parse --show-toplevel", "git branch --show-current" and that ${args.main} is an ancestor of your HEAD. A new worktree has no packages and no generated code: tools/check.sh makes them (run it once before any change, and report its exit code). Flutter is /home/arnaud/Local_Installs/flutter/bin/flutter (not on PATH).

${NO_ADVISOR}

YOUR SCRATCH FOLDER, yours alone: ${SP}trip-k6 (create it). Never write or delete anything else under /tmp, and never write in the main checkout ${ROOT} nor in another worktree. At most ONE copy of the project in it; delete its build and .dart_tool folders at the end.

${SITUATION}

RULES THAT HOLD: those of the round before, word for word: read tools/workflows/trip-round-k5-part-2.js, the paragraph "RULES THAT HOLD" of its constant FIX (commits on your branch only, new commits, no git command that rewrites a file; COMMIT AS SOON AS A LETTER STANDS; nothing from memory: a sentence of yours that a diver reads says only what REQUIREMENTS.md or a decision says, quoted in its description; the seams; the wall tests; the texts in the FIVE files of lib/l10n with the draft mark and, in de, es and pl, the note that the translation is to be reviewed; an existing test corrected in its wrong lines only, each listed with its reason; a test that opens the run screen on a real database waits with settleOnData(tester, until: runScreenRead); test/ui/screens_room_test.dart must pass on what you add; tools/check.sh at exit 0 on your last commit with a clean tree). You change no content sheet, no file of docs/content, no rule, no value that a run records.

YOUR FILES: lib/ui/run/** (the screen, its rows, its fields, the parts), lib/ui/run_closing/**, lib/ui/home/** and lib/ui/units/unit_screen.dart for letter (d) only, the five files of lib/l10n, android/app/src/main/res/** and android/app/src/main/AndroidManifest.xml for letter (f) only (the lines of tools/check.sh that pin the manifest must still pass unchanged: you add no permission), and the tests of test/ui/** and test/navigation/** that follow; integration_test/outcomes_test.dart ONLY if a letter changes what it reads (say each line).

WHAT YOU BUILD (decision D76):
(a) A MENU THAT CLOSES NO LONGER MOVES THE LIST. On the device, when the sheet of the other answers of a row (the three dots of a step) or the menu of the bar opens and closes while a field of the run screen still has the focus, the list scrolls back to that field, 400 px or more away (docs/step-7/trip-release-package-2.md, "WHAT STILL LOOKS WRONG", 1). The cause is known from the round before (${M5}round-k5-part-2-report.md, letter (b)): a text field that takes the focus back brings itself into view. So: when the run screen opens a sheet, a menu or a dialog (the other answers of a row, the menu of the bar and its dialogs, the date and time pickers, the big button and what it opens), the field that has the focus lets it go FIRST (what it holds is already saved at each change: say where in the code that is true, and keep the test that proves it). Tests on the real shipped Sidewinder list (test/ui/run/real_sidewinder_reads.dart, 412 x 915): a field far up the list has the focus, the list is scrolled to a step far below, the sheet of that step is opened and closed: the list has not moved; the same for the menu of the bar. With the fault (no unfocus) it fails.
(b) "REQUIRED" IS SAID ONLY WHILE THE VALUE IS MISSING. Today "Required" (and "Required only when the step is ticked") stays under a field that holds a value (pictures docs/step-7/trip-device-run/pictures-f6f3943/08-ws-air-typed-1.png and 16-ws-oxygen-typed-2.png). Under a field that holds a value (a number, a text; a text that is not yet a number is NOT a value: it keeps its own line "not a number yet", which already says that it counts as missing) the line of the requirement is not drawn and not read by a screen reader; "Optional" follows the same rule. It comes back when the field is emptied. The ONE place that chooses these words (requirementText in lib/ui/run/run_fields.dart, as the round before left it) decides it for the plain field, the text field and the bare field of the worksheet alike. Tests: each kind of field, empty and filled, drawn and heard.
(c) A LINE OF THE WORKSHEET DOES NOT REPEAT THE SIGN OF ITS UNIT. In the worksheet drawn cell by cell, the line of the linearity reads "%: 95.55%": the heading of the column is the sign of its own unit. When the heading of a column, trimmed, is exactly the symbol of the unit of its value, the value is drawn without that symbol ("%: 95.55"); every other line keeps its unit ("MV: 10.9 mV"); what a screen reader hears keeps the unit once. The same rule in the table of a wide screen is NOT needed (its heading row already shows the unit once: say what it shows). Tests on the shipped list.
(d) A WORD AFTER AN ABORT AND AFTER A CANCEL. After an abort the screen of the unit appears, and after a cancel the home screen, with nothing that says what just happened (docs/step-7/trip-device-pictures.md, point 11). The screen that follows shows ONE line, in the neutral style, that goes away by itself or at the next touch (the application's way of a short notice: read how the screens of M4 say that a save was done, lib/ui/common and the screen of a unit; if there is none, a SnackBar of the shared scaffold): after an abort: that the checklist was aborted and is kept in the history (REQUIREMENTS.md line 173: "An aborted checklist is kept in the history and is immutable like a completed one."); after a cancel: that the checklist was cancelled and that nothing of it was recorded (line 168: "a cancelled checklist is not recorded"). Two new texts whose descriptions quote those lines; nothing is said after a completion (it has its own screen). A screen reader hears the line once. Tests: each outcome, the line on the right screen; and the integration test of the outcomes still passes.
(e) A LINE THAT SAYS THE PHONE WILL ALERT. On a timed step, when the phone CAN alert (the status of the timer alerts is "alerts when locked"), nothing is said today: the grey box that says when the phone will NOT alert simply goes away (docs/step-7/trip-device-pictures.md, point 10). Add, in that state, one short line in the same place and the neutral style: the phone alerts at the end of the timer, also when it is locked or the application is in the background (REQUIREMENTS.md line 92: "The phone also alerts when the application is in the background or the phone is locked."; one new text whose description quotes it). Not shown in a record, nor for a timer that the application cannot run. Tests: the four states of the status, in the part of the timed step.
(f) THE ICON OF THE APPLICATION. The launcher icon is the default one of Flutter. Give the application an icon of its own WITHOUT any new package and without changing pubspec.lock: an Android adaptive icon made of two vector drawables under android/app/src/main/res (mipmap-anydpi-v26/ic_launcher.xml with a background colour and a foreground vector, and a monochrome layer for themed icons): the drawing is PLAIN and says "a checklist": a square box with a tick in it, light on the dark colour of the application's dark theme (read lib/theme for the two colours; no text, no diving symbol, nothing that imitates the mark of a manufacturer). The manifest keeps android:icon="@mipmap/ic_launcher" (the application's minSdk is 34: the density PNG files of the default icon are no longer needed: remove them only if the release build then still passes; say what you did). The notifications keep the icon they have. Build the debug APK once ("flutter build apk --debug") to prove the resources compile, and say how you looked at the icon (render the vectors to a PNG in your scratch folder if a tool on this machine can, and LOOK at it with your Read tool; if none can, say so: the device-tester photographs the launcher).
(g) A SCREEN READER HEARS AN EMPTY CELL OF THE WORKSHEET (${M5}round-k5-review.md, "Should" 1 and 3: a regression of the round before, for a screen reader only): in the worksheet drawn cell by cell, an empty column of a cell ("/ .21", "Actual", "%" before their values exist) puts its spoken label on a box with no height, which Flutter drops from the semantics tree; and each "heading: value" line is two or three nodes. Each line "heading: value" becomes ONE node that says the cell, the column and the value, or that nothing is entered yet, once; the test reads the semantics TREE (find.bySemanticsLabel under ensureSemantics), not a property of a widget.
THEN LOOK AT YOUR OWN WORK, as the rounds before did (a test in your scratch folder that pumps the screens on the real shipped list on 412 x 915 with the Roboto of the Flutter SDK and writes PNG pictures: ${M5}round-k5-report.md says how): the worksheet with values typed (no "Required", "%: 95.55"), a timed step when the phone will alert, the screen of the unit after an abort and the home screen after a cancel with their line; LOOK at them with your Read tool and commit the four best into docs/step-7/trip-device-run/ as k6-<what>.png.
FAULTS (in a copy; each must make a test fail; say what each printed): no unfocus before a sheet; "Required" under a filled field; the percent sign repeated; no line after an abort; the line after a cancel shown after an abort; the line of the alert shown when exact alarms are refused; an empty cell with no node in the semantics tree.

Final report: tools/check.sh (before any change; on your last commit: last lines, exit code); your worktree, your branch, your commits; git status --short; a seam that you changed, FIRST (none is expected); each letter (a) to (g): done (commit, tests, the fault and what it printed) or not done and why; the pictures and what you saw in them; existing tests you corrected, each with its reason; the new or changed texts in the five languages; "FOR THE DEVICE TESTER": what to photograph on a device to see each letter, step by step; "Decisions taken"; "What I did not do"; "Questions for Arnaud" (a diving question that no file answers, or "none"). In the structured answer, "stopped" is true ONLY if you stopped before the end on a point that needs the main session.`

const REVIEW = (fix) => `You are called as the reviewer of this project.

You read ONE SMALL ROUND, K6, on the screens of the trip build. ${SITUATION}

If you say "merge", this commit becomes the next package that Arnaud installs on his phone during his trip. Say "do not merge yet" only for what makes a diver see or record something wrong, lose what he typed, or be unable to use a screen; everything else goes under "Should be corrected" (later).

Commit to read: ${fix.end_commit} (branch ${fix.branch}, cut from main at ${args.main}); the round is "GIT_OPTIONAL_LOCKS=0 git diff ${args.main} ${fix.end_commit}". YOUR CHECKOUT: you are given a NEW git worktree of your own; make it a detached checkout of the commit to read: "git checkout --detach ${fix.end_commit}", then check "git rev-parse --show-toplevel" and "git rev-parse HEAD". A new checkout has no packages and no generated files: run tools/check.sh in it once, first; report its last lines, its exit code, and git status --short before and after. Flutter is /home/arnaud/Local_Installs/flutter/bin/flutter (not on PATH). You commit nothing and change no file of the checkout beyond what tools/check.sh generates.

${NO_ADVISOR}

YOUR SCRATCH FOLDER, yours alone: ${SP}rv-trip-k6 (create it). Never write or delete anything else under /tmp, nothing in the main checkout ${ROOT} nor in another worktree. At most one copy of the project; delete its build and .dart_tool folders at the end. You start no device. NOTHING FROM MEMORY about rebreathers, cells or limits. A point of engineering or of presentation is a finding with the correction you recommend, never a question for Arnaud (decision D20).

READ: decision D76 (the specification, letters (a) to (g)); the report of the implementer, at the end of this brief (trust none of its claims); the pictures docs/step-7/trip-device-run/k6-*.png (LOOK at each with your Read tool and say what you see).

YOUR LENS: (1) EACH LETTER of D76: done as the decision says; a test fails without it (plant the fault the letter names in your copy). (2) NOTHING A RUN RECORDS OR JUDGES CHANGED: search the diff for any change of what a save sends, of a number, a comparison, a rounding, of which judgement is drawn or when (letter (b) hides a WORD, never a judgement, a "missing" mark of the completion, nor the line "not a number yet"; letter (c) drops a SIGN that is drawn twice, never a digit). (3) LETTER (a) BY YOUR OWN PROBE on the real shipped list (test/ui/run/real_sidewinder_reads.dart, 412 x 915): type in a field, scroll far away, open and close the sheet of a step, the menu of the bar, the date picker: the list does not move, and what was typed is saved (read the saves on the fake); the field that had the focus no longer has it, and typing again needs a touch on it: nothing typed is lost in between (type, open the sheet at once with the write still held: the write lands). (4) LETTER (f): the resources compile in a release build ("flutter build apk --release" in your checkout: exit code; you install it nowhere); the manifest lines that tools/check.sh pins are unchanged; no new package, pubspec.lock unchanged; look at the vectors (render them if a tool on this machine can, else read the path data and say what it draws). (5) WHAT A SCREEN READER HEARS after (b), (d), (e) and (g): print the semantics tree with its empty nodes on a worksheet row empty and filled, on a timed step, and on the screen after an abort (the method of docs/step-7/reviews/m4/wave-3-correction-review-hi-a11y.md): each line once, nothing dropped. (6) THE TEXTS: each new sentence says no more than the line of REQUIREMENTS.md that its description quotes (quote both); the five languages hold it, with their marks. (7) NOTHING ELSE CHANGED: every hunk belongs to a letter; no assertion weakened (every changed line of an existing test, with its reason); the integration test of the outcomes still drives the application through the screens. (8) Eight faults of your own; for each, which test fails, or none.

Your report: tools/check.sh; your lens point by point, with the evidence and what you saw in each picture; "Must be corrected before the merge"; "Should be corrected" (later); "FOR THE DEVICE TESTER"; "Questions for Arnaud" (or "none"); your verdict. In the structured answer, verdict is "merge" or "do not merge yet", and report is your whole report.

THE REPORT OF THE IMPLEMENTER:
${fix.report}`

const PACKAGE = (fix, rv) => `You are called as the device-tester of this project.

${SITUATION}

A small round, K6, is finished and reviewed: the commit ${fix.end_commit} of the branch ${fix.branch} becomes the next package that Arnaud installs. YOUR TASK: BUILD THE RELEASE PACKAGE FROM THAT COMMIT, INSTALL IT ON A CLOUD DEVICE, AND PHOTOGRAPH EACH POINT OF THE ROUND, so that the main session can look at each picture before the package is given. You run no test and correct nothing; you NEVER connect to a phone.

THE CHECKOUT TO BUILD, AS IT IS: ${fix.worktree} (the worktree of the round; its implementer has finished; tools/check.sh passed on ${fix.end_commit} in it: its generated files are the right ones). Start every Bash call with "cd ${fix.worktree} &&"; check first "git rev-parse --short HEAD" (${fix.end_commit}) and "git status --short" (empty): if either differs, STOP and report. You change no file of it. Flutter is /home/arnaud/Local_Installs/flutter/bin/flutter (not on PATH); the Android SDK is /home/arnaud/Android/Sdk (adb in platform-tools, aapt2 and apksigner in build-tools/<version>/).

${NO_ADVISOR}

THE DEVICE. Genymotion Cloud through the genymotion skill (gmsaas is on PATH): Android 16, "gmsaas instances start dba512d7-021a-4f18-8fe5-38d4548dbcfb trip-dt-package-4 --max-run-duration 120", then "gmsaas instances adbconnect <uuid>". ONE instance, named trip-dt-package-4. An instance named "demo-android-16" may be listed: IT IS NOT OURS: never touch it. First "adb shell wm dismiss-keyguard" and "adb shell svc power stayon true". ALWAYS STOP THE INSTANCE YOU STARTED, also if something fails or you give up, then "gmsaas instances list", quoted in your report.

YOUR SCRATCH FOLDER, yours alone: ${SP}dt-trip-package-4 (create it): one log per command, the pictures named NN-what.png, and index.md updated after each picture (LOOK at each picture with your Read tool before you write its line). Helpers that parse a uiautomator dump and tap a text were left by earlier testers in ${SP}dt-trip-package-2/ and ${SP}dt-trip-package-3/: read them and copy what helps. Nothing else is written under /tmp. Every value you type is INVENTED and you say so (the readings that integration_test/outcomes_test.dart names as its fixtures).

WHAT TO DO:
1. BEFORE THE BUILD (decision D70 (a)): generate the checklist files again into your scratch folder ("python3 -I -B tools/content/generate.py folder docs/content <scratch>/gen") and "cmp" each with the file of the same name in assets/checklists/: if one differs, STOP: no build.
2. THE BUILD: "flutter build apk --release". The exit code, the last lines, the size and the sha256 of build/app/outputs/flutter-apk/app-release.apk; "aapt2 dump badging" (identifier, version, minSdk, targetSdk, label, the icon it names); "aapt2 dump permissions": every permission, quoted: the same list as docs/step-7/trip-release-package-3.md and NO android.permission.INTERNET: any difference is said FIRST; "apksigner verify --print-certs" (the same certificate digest as in that document). Copy the package to ${SP}dt-trip-package-4/universal-ccr-checklist-trip-${fix.end_commit}.apk and say its sha256 again.
3. ON THE DEVICE, at the normal text size: install it. THE PICTURES, each looked at:
 (f) THE ICON: the launcher (the home screen of Android or its list of applications, with the icon of "CCR Checklist"), and the application's entry in the settings of Android ("adb shell am start -a android.settings.APPLICATION_DETAILS_SETTINGS -d package:io.github.arnauddupuis.universalccrchecklist"): say what the icon shows;
 then start the application, accept the disclaimer, add a unit of the Sidewinder model (an invented name), enter its three galvanic cells (an invented installation date a few weeks before today), start the "Predive Checklist" from the screen of the unit (Metric);
 (b), (c) THE WORKSHEET at the readings in air with the three readings typed and the focus elsewhere: no "Required" under a filled field, "Required" under an empty one (leave ONE empty for the picture, then fill it); later, at the readings in oxygen, the line of the linearity of each cell (the percent sign once);
 (a) THE LIST AND A MENU: type in the header field of the location, at the top; scroll down to a step far below (the steps numbered around 20); open the three dots of that step and close the sheet without choosing (the back key): a picture before and a picture after: the same rows at the same place; the same with the menu of the bar;
 (e) A TIMED STEP: before any permission, the box that says the phone will not alert; then allow the notifications through the button of that box (the dialog of Android) and the exact alarms ("adb shell appops set io.github.arnauddupuis.universalccrchecklist SCHEDULE_EXACT_ALARM allow", then leave the application and come back so that it reads its status again): the line that says the phone WILL alert;
 (d) THE ABORT AND THE CANCEL: abort this run from the menu of the bar, with an invented reason: the screen that follows with its line (take the picture at once, and one a few seconds later); start a new run from the home screen, cancel it from the menu of the bar: the screen that follows with its line.
4. AT 200% ("adb shell settings put system font_scale 2.0", read back; back to 1.0 at the end, read back): a run at the worksheet in air with one reading typed; a timed step with its line; cancel that run.
5. Stop the instance.

YOUR REPORT (it is saved as a document of the project): points 1 and 2 with their commands, exit codes and quoted output (the package: path of the copy, size, sha256, signer; the permissions); the INDEX of the pictures whole; for EACH letter (a) to (f): what the screen shows, with the texts quoted, and one word: right, or wrong (what); "WHAT STILL LOOKS WRONG, IN THE ORDER A DIVER WOULD MIND"; what you could not do and why (this device draws no on-screen keyboard: say so; letter (g) needs a screen reader: not asked of you); the instance stopped, with the output of "gmsaas instances list"; "git status --short" of the checkout at the end; "Questions for Arnaud": none expected.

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
const fix = await agent(FIX, { label: 'implementer K6: seven small points of the screens', phase: 'Round', agentType: 'implementer', isolation: 'worktree', schema: IMPL_SCHEMA })
if (!fix || fix.stopped || fix.check_exit_code !== 0) return { fix, review: null, pkg: null }
phase('Review')
const rv = await agent(REVIEW(fix), { label: 'reviewer: the round K6', phase: 'Review', agentType: 'reviewer', isolation: 'worktree', schema: REVIEW_SCHEMA })
if (!rv || rv.verdict !== 'merge') return { fix, review: rv, pkg: null }
phase('Package')
const pkg = await agent(PACKAGE(fix, rv), { label: 'device-tester: the package of the round K6, each point photographed', phase: 'Package', agentType: 'device-tester' })
return { fix, review: rv, pkg }
