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
  name: 'trip-round-k8b',
  description: 'The round K8, continued (decision D81): its implementer has ended; before its review, one correction of its letter (e) by a second implementer in the same worktree (the line of the settings after an ask that left the notifications not allowed is shown again, in words that are true whether Android refused or the request failed); then the reviewer on the whole round and the device-tester. The round: the list no longer moves when a field of the worksheet takes or loses the focus; the line after an abort or a cancel no longer covers the bottom of the screen; the focus released on the touch of the calendar only; one wording for the reminders in the settings; the line "Android did not allow" only after a refusal; the tests that the reviews found missing. One implementer, one reviewer, then one device-tester that builds the package and photographs each point. Three agents on Opus 5.5, one after the other.',
  phases: [
    { title: 'Round', detail: 'eight small points, each with its test' },
    { title: 'Review', detail: 'one reviewer on the branch' },
    { title: 'Package', detail: 'the new release package, installed, each point photographed' },
  ],
}

// args: { main, before, worktree, branch, commit, first_report }   the worktree and the branch of the round K8, the commit its first implementer ended on, the path of its report   main: the commit of main the round is cut from; before: the document of the package before (docs/step-7/trip-release-package-5.md)

const ROOT = '/home/arnaud/Code/universal-ccr-checklist'
const SP = '/tmp/claude-1000/s/999080772659/scratchpad/'
const M4 = 'docs/step-7/reviews/m4/'
const M5 = 'docs/step-7/reviews/m5/'
const PKG = 'io.github.arnauddupuis.universalccrchecklist'
const NO_ADVISOR = `DO NOT CALL THE "advisor" TOOL, at any moment, even if your instructions suggest it: it runs on another model and Arnaud has asked that sub-agents never use it. Decide by yourself and report.`

const SITUATION = `THE SITUATION. Arnaud, the domain expert and the only user so far, is on a dive trip and TESTS the application on his own phone, a Pixel 8a on Android 16 (a screen about 412 dp wide): the Sidewinder checklist, from its start to its record. He wrote on 2026-12-09: "congratulations, it is a very good first build", then "You can fix and continue". Milestones M4 to M7 are on main (decisions D40 to D79 of docs/step-7/decisions.md; the whole check passes); the rounds K6 and K7 of this morning gave him two packages (decisions D76 to D79). This round, K8, takes the small things that the device and the reviews of those two rounds left (D77 (c), (d); D79 (e)). Decision D80 is its specification.`

const SPEC = `WHAT IS BUILT (decision D80, letters (a) to (h)):
(a) THE LIST NO LONGER MOVES WHEN A FIELD OF THE WORKSHEET TAKES OR LOSES THE FOCUS. In the worksheet drawn cell by cell (lib/ui/run/parts/worksheet_part.dart: _judgements, _focused), EVERY judgement of the slot of a field waits while that field has the focus. Among them is what the application says about the CELL itself, which does not depend on what is typed: on the device, the info "Its manufacture date is missing: the warning from the manufacture date cannot be shown." of cell 1 goes away when the diver touches the field of cell 1 and comes back when he leaves it, and the list under it moves each time (333 px at 200%: docs/step-7/trip-release-package-4.md, pictures 43, 46, 47 of docs/step-7/trip-device-run/pictures-d16346a/). The rule that stays (rule R3.18 of docs/step-5/research/uiux.md: "A range check runs when the field loses focus or the keyboard's \"done\" key is pressed, not at each keystroke."; lib/ui/run/run_fields.dart and worksheet_part.dart cite it): the judgement of the VALUE BEING TYPED waits for the end of the typing (a reading half typed must never show a warning). That the boxes about the cell wait too was not asked by that rule: the round K5 made every box of the slot follow the focus (${M5}round-k5-report.md: "its own boxes wait until it loses the focus, as the field did before (rule R3.18)"). What changes: a judgement whose cause is the cell and not the value of this field (the age of the cell, its dates, what cannot be shown about them: read JudgedWarning and its cause in lib/data/repositories/run_view.dart and lib/rules; say exactly which causes you count on which side, with the code) is drawn whether or not the field has the focus, at the same place, once. If the view cannot tell the two apart without a change of a seam (run_view.dart is a seam), DO NOT change the seam: say so FIRST and leave the letter. Tests on the real shipped Sidewinder list (test/ui/run/real_sidewinder_reads.dart, 412 x 915): a unit whose cells have no manufacture date; the field of a cell of the worksheet in air takes the focus: the info of that cell is still there and the rows below have not moved; a value typed that would be judged (INVENTED, named so) shows its judgement only once the focus leaves, as before.
(b) THE LINE AFTER AN ABORT OR A CANCEL NO LONGER COVERS THE BOTTOM OF THE SCREEN (showClosingNotice, lib/ui/run_closing/closing_texts.dart; pictures 34 and 37 of pictures-d16346a: the dark bar sits over the last button of the screen for about four seconds and takes the touches). It is drawn floating, above the navigation bar, with a margin, at the width of the content; a touch on it sends it away; it still goes by itself and is still heard once.
(c) THE FOCUS IS RELEASED ON THE TOUCH OF THE CALENDAR, NOT ON A DRAG. Since K6 a pointer-down anywhere on the date field of the header releases the focus of another field (the Listener of lib/ui/run/run_rows.dart): a scroll that starts there closes the keyboard of the field the diver was in (${M5}round-k6-review.md, "Should" 3). Release it when the calendar opens (the touch of its button), by a hook of the date field of lib/widgets (an optional callback, nothing else of that widget changes); a drag that starts on the date field releases nothing.
(d) ONE WORDING FOR THE REMINDERS. The paragraph of the settings (settingsRemindersText) says "The application sends a notification when a cell nears one of its age limits. Notifications are turned on or off in the settings of Android; without them, the warnings stay on the home screen."; the notice of a unit (K7) says "The application can notify you when a cell nears one of its age limits, if the phone allows its notifications; without them, the warnings stay on the home screen and in the checklist." (REQUIREMENTS.md line 179: "The warning is shown on the home screen, during the checklist and as a notification."). The paragraph takes the words of the notice for its first part ("can notify … if the phone allows its notifications") and "on the home screen and in the checklist", and keeps that notifications are turned on or off in the settings of Android; in the FIVE languages; its description says what changed and why.
(e) "ANDROID DID NOT ALLOW" ONLY AFTER A REFUSAL (${M5}round-k7-review.md, "Should" 4). ReminderPermissionAsks.ask (lib/ui/common/reminder_permission_asks.dart) sets askedNotPermitted also when the request itself failed (no pass ran): the settings then say "Android did not allow the notifications" of a request that never reached Android. It is set only when a pass that ended after the call reports "not permitted" (say how you know that a pass ended: the interface CellReminders is NOT changed; if it cannot be known without changing it, show nothing in that case and say so). Also: while Android's dialog is up, the line that was shown stays (today it is hidden while asking and the section jumps: docs/step-7/trip-release-package-5.md, "WHAT STILL LOOKS WRONG", 2).
(f) THE OUTLINED BUTTON OF THE SETTINGS AT 200% (the same document, 3; picture 48 of docs/step-7/trip-device-run/pictures-8f15eed/): its outline grows with its text, as the buttons of the other screens do (read how lib/ui/units/units_parts.dart sizes its buttons).
(g) THE TESTS THAT THE REVIEWS FOUND MISSING, each seen to fail on its fault: no line "aborted" after "go on" when the run was closed or gone meanwhile (round-k6-review.md, "Should" 1); leaving the settings while the settings of Android open raises nothing (round-k7-review.md, "Should" 1); ONE test that ties the small icon of the notifications together: android/app/src/main/res/raw/keep.xml keeps the resource that PluginNotifications.icon names, android/app/src/main/res/drawable/ic_notification.xml exists, has no fill and one stroke colour ("Should" 2); the other way of the one permission proven on the run screen itself: in a started application, a run on a timed step no longer shows the box "notifications are not allowed" once they were allowed from the notice of a unit ("Should" 5).
(h) THE 24 PX AT THE END OF THE LIST. Back from the final confirmation, the end of the list of the run moves by 24 px, also when no field ever had the focus (${M5}round-k6-report.md, letter (a), "Observed"). Find the cause and say it with the code; correct it if the correction is a few lines of lib/ui/run or lib/ui/run_closing, with a test; if it is not, say what it would take and change nothing.
NOT IN THIS ROUND: the time limit of a write (decision D58 (d)): after the trip (D80); the unused PNG files of the old icon; anything a run records or judges; a rule; a content sheet; the database; a seam.`

const D81 = `DECISION D81 (it is on main, NOT in the worktree of the round: this paragraph is its whole content). The first implementer of K8 did letter (e) as the brief asked ("if it cannot be known without changing the interface, show nothing in that case"), and found that it cannot be known: a pass that ends with the same status tells no listener, so a refusal, which leaves the status "not permitted" as it was, cannot be told from a request that failed. The result: after a refusal the settings show NO line, in the usual case on a phone; the diver sees "Notifications are not allowed." and a button that, after two refusals, opens nothing (Android shows its dialog no more: docs/step-7/trip-release-package-5.md, "THE REFUSAL"), with nothing that says where to turn them on. That is worse than the package he has. LETTER (e) IS CHANGED TO THIS: the line is shown after ANY ask from the application, during this process, that left the status "not permitted" (the same condition that hides the notice of a unit: the private flag of ReminderPermissionAsks that noticeHidden reads), and ITS WORDS ARE TRUE IN BOTH CASES: it no longer says that Android refused. English: "Notifications are still not allowed; they are turned on in the notification settings of Android." (the key settingsRemindersRefused keeps its name; its text changes in the FIVE languages, each keeping its marks; its description says what changed and why, and no longer says that Android refused). It stays while Android's dialog is up (as the first implementer built it) and goes when the status says "permitted". Nothing else of the round changes.`

const CONT = `You are called as the implementer of this project, to CONTINUE the round K8 with ONE correction. Its first implementer has ended (eight letters, tools/check.sh at exit 0 on ${args.commit}); nobody has reviewed it yet. Its report is ${ROOT}/${args.first_report} (a file of the main checkout: read it there, write nothing there): read its letter (e) and its "Decisions taken" first.

WHERE YOU WORK. You are NOT given a new worktree: you work in the worktree of the round, ${args.worktree} (branch ${args.branch}, at ${args.commit}, cut from main at ${args.main}). Start every Bash call with "cd ${args.worktree} &&"; check first "git rev-parse --show-toplevel", "git branch --show-current", "git rev-parse --short HEAD" (${args.commit}) and "git status --short" (empty): if one differs, STOP and report. The packages and the generated code are there. Flutter is /home/arnaud/Local_Installs/flutter/bin/flutter (not on PATH).

${NO_ADVISOR}

YOUR SCRATCH FOLDER: ${SP}trip-k8 (the first implementer's: its logs and its tools; if it holds a copy of the project, delete that copy and make a new one when you need one). Never write or delete anything else under /tmp, and never write in the main checkout ${ROOT} nor in another worktree. Delete the build and .dart_tool folders of your copy at the end.

${SITUATION}

RULES THAT HOLD: those of the round (tools/workflows/trip-round-k8.js in the worktree, the constant FIX, "RULES THAT HOLD"): commits on this branch only, new commits, no git command that rewrites a file; nothing from memory; no seam changed (lib/ui/common/cell_reminders.dart is one); the texts in the FIVE files of lib/l10n with their marks; an existing test corrected in its wrong lines only, each listed with its reason; tools/check.sh at exit 0 on your last commit with a clean tree.

${D81}

WHAT YOU DO. (1) lib/ui/common/reminder_permission_asks.dart and lib/ui/settings/settings_screen.dart: the line of the settings follows the condition above (one flag for the notice and for the line, or two that cannot differ: say which and why); the comments say what is now true. (2) The text in the five files. (3) The tests of test/ui/common/reminder_permission_asks_test.dart, test/ui/settings/settings_reminders_test.dart and test/ui/units/reminder_permission_notice_test.dart follow: after a refusal that leaves the status as it was (NO status told during the call: the usual case on a phone) the line IS shown; after a request that failed it is shown too, and its words do not say that Android refused; after "permitted" it is gone; while a second ask runs it stays at the same place; a new start (a new object) shows none. The screen cases (test/ui/screen_cases/settings_cases.dart) show the line at 200% in the five languages if they do not yet. (4) FAULTS, in a copy, each seen to fail: the line not shown after a refusal that told no status; the line hidden while asking; the old words "did not allow" back in English. (5) tools/check.sh at exit 0 on your last commit, clean tree.

Final report (short): tools/check.sh (last lines, exit code); your commits; git status --short; what you changed, file by file; the text in the five languages; each fault and what it printed; existing tests you corrected, each with its reason; "FOR THE DEVICE TESTER": what the settings show after one refusal, with the words; "Questions for Arnaud": none expected. In the structured answer, worktree and branch are those above, end_commit is your last commit, and "stopped" is true ONLY if you stopped before the end on a point that needs the main session.`

const D81_NOTE = `decision D81, which changes letter (e) of D80 and is NOT in your checkout (it is on main): its whole content is: ${D81}`

const FIX = `You are called as the implementer of this project, for ONE SMALL ROUND, K8, on the screens of the trip build: eight small points that the device and the reviews of the two rounds before left (decision D80 of docs/step-7/decisions.md: read it whole; the letters below repeat it).

You work in a NEW git worktree of your own, cut from main at ${args.main}. Check first "git rev-parse --show-toplevel", "git branch --show-current" and that ${args.main} is an ancestor of your HEAD. A new worktree has no packages and no generated code: tools/check.sh makes them (run it once before any change, and report its exit code). Flutter is /home/arnaud/Local_Installs/flutter/bin/flutter (not on PATH).

${NO_ADVISOR}

YOUR SCRATCH FOLDER, yours alone: ${SP}trip-k8 (create it). Never write or delete anything else under /tmp, and never write in the main checkout ${ROOT} nor in another worktree. At most ONE copy of the project in it; delete its build and .dart_tool folders at the end.

${SITUATION}

RULES THAT HOLD: those of the rounds before, word for word: read tools/workflows/trip-round-k5-part-2.js, the paragraph "RULES THAT HOLD" of its constant FIX (commits on your branch only, new commits, no git command that rewrites a file; COMMIT AS SOON AS A LETTER STANDS: a usage limit of the account may cut you; nothing from memory: a sentence of yours that a diver reads says only what REQUIREMENTS.md or a decision says, quoted in its description; THE SEAMS are not changed in signature or meaning, and lib/ui/common/cell_reminders.dart is one of them; the wall tests never loosened; the texts in the FIVE files of lib/l10n with the draft mark and, in de, es and pl, the note that the translation is to be reviewed; an existing test corrected in its wrong lines only, each listed with its reason; a test that opens the run screen on a real database waits with settleOnData(tester, until: runScreenRead); test/ui/screens_room_test.dart must pass on what you add; tools/check.sh at exit 0 on your last commit with a clean tree). You change no content sheet, no file of docs/content, no rule, no value that a run records, and NOT WHEN the judgement of a typed value is drawn.

READ FIRST: decisions D74 (b), D76, D77, D78, D79, D80; rule R3.18 of docs/step-5/research/uiux.md; ${M5}round-k6-report.md, round-k6-review.md, round-k7-report.md, round-k7-review.md; docs/step-7/trip-release-package-4.md and -5.md, "WHAT STILL LOOKS WRONG"; the pictures named in the letters (LOOK at them with your Read tool).

YOUR FILES: lib/ui/run/** and lib/ui/run_closing/** (letters (a), (b), (c), (h)), the date field of lib/widgets for the hook of letter (c) only, lib/ui/settings/settings_screen.dart and lib/ui/common/reminder_permission_asks.dart (letters (d), (e), (f)), the five files of lib/l10n, and the tests of test/ui/**, test/navigation/**, test/startup/** and test/platform/** that follow; integration_test/outcomes_test.dart ONLY if a letter changes what it reads (say each line).

${SPEC}

THEN LOOK AT YOUR OWN WORK, as the rounds before did (a test in your scratch folder that pumps the screens on the real shipped list on 412 x 915 with the Roboto of the Flutter SDK and writes PNG pictures: ${M5}round-k5-report.md says how): the worksheet in air with the focus in the field of cell 1 and with no focus (the same rows at the same place), at 100% and 200%; the screen of the unit after an abort with its floating line; the section of the settings at 200%. LOOK at them with your Read tool and commit the four best into docs/step-7/trip-device-run/ as k8-<what>.png.
FAULTS (in a copy; each must make a test fail; say what each printed): the info of the cell hidden while its field has the focus; the judgement of a typed value shown while the field still has the focus; the line after an abort not floating; a drag on the date field releases the focus; the paragraph of the settings without "in the checklist"; the refused line shown after a request that failed; the refused line hidden while asking; the four faults of letter (g).

Final report: tools/check.sh (before any change; on your last commit: last lines, exit code); your worktree, your branch, your commits; git status --short; a seam that you changed, FIRST (none is expected); each letter (a) to (h): done (commit, tests, the fault and what it printed) or not done and why; for (a): exactly which judgements now stay while the field has the focus and which still wait, with the code; the pictures and what you saw in them; existing tests you corrected, each with its reason; the changed texts in the five languages; "FOR THE DEVICE TESTER": what to photograph on a device to see each letter, step by step; "Decisions taken"; "What I did not do"; "Questions for Arnaud" (a diving question that no file answers, or "none"). In the structured answer, "stopped" is true ONLY if you stopped before the end on a point that needs the main session.`

const REVIEW = (fix) => `You are called as the reviewer of this project.

You read ONE SMALL ROUND, K8, on the screens of the trip build. ${SITUATION}

If you say "merge", this commit becomes the next package that Arnaud installs on his phone during his trip. Say "do not merge yet" only for what makes a diver see or record something wrong, lose what he typed, or be unable to use a screen; everything else goes under "Should be corrected" (later).

Commit to read: ${fix.end_commit} (branch ${fix.branch}, cut from main at ${args.main}); the round is "GIT_OPTIONAL_LOCKS=0 git diff ${args.main} ${fix.end_commit}". YOUR CHECKOUT: you are given a NEW git worktree of your own; make it a detached checkout of the commit to read: "git checkout --detach ${fix.end_commit}", then check "git rev-parse --show-toplevel" and "git rev-parse HEAD". A new checkout has no packages and no generated files: run tools/check.sh in it once, first; report its last lines, its exit code, and git status --short before and after. Flutter is /home/arnaud/Local_Installs/flutter/bin/flutter (not on PATH). You commit nothing and change no file of the checkout beyond what tools/check.sh generates.

${NO_ADVISOR}

YOUR SCRATCH FOLDER, yours alone: ${SP}rv-trip-k8 (create it). Never write or delete anything else under /tmp, nothing in the main checkout ${ROOT} nor in another worktree. At most one copy of the project; delete its build and .dart_tool folders at the end. You start no device. NOTHING FROM MEMORY about rebreathers, cells or limits. A point of engineering or of presentation is a finding with the correction you recommend, never a question for Arnaud (decision D20).

${SPEC}

READ: decision D80; ${D81_NOTE} the TWO reports at the end of this brief (trust none of their claims); the pictures docs/step-7/trip-device-run/k8-*.png (LOOK at each with your Read tool and say what you see).

YOUR LENS: (1) EACH LETTER of D80: done as the decision says; a test fails without it (plant the fault the letter names in your copy). (2) LETTER (a) IS THE ONE THAT CAN HURT: NOTHING THAT JUDGES A TYPED VALUE IS DRAWN EARLIER THAN BEFORE. List every kind of judgement that a slot of the worksheet can carry (read the rules and the repository that place them: lib/rules, lib/data/repositories), and for each say on which side the round puts it (stays with the focus, or waits) and why that is right: a judgement that depends in any way on the value of the field that has the focus (its range, the linearity, a comparison of cells, a missing value) must still wait; one that depends only on the cell (its age, its dates) may stay. Probe it on the real shipped Sidewinder list (test/ui/run/real_sidewinder_reads.dart, 412 x 915), in air and in oxygen: type a reading that raises a warning (INVENTED, named so) and keep the focus: no warning of the value; leave the field: it comes; a cell with no manufacture date: its info never moves. And in a record (read only): unchanged. (3) NOTHING A RUN RECORDS OR JUDGES CHANGED: search the diff for any change of what a save sends, of a number, a comparison, a rounding, of which judgement exists. (4) LETTER (b): the line is heard once by a screen reader, goes by itself, a touch sends it away, and it covers no button at 100% and 200% (your own picture or the bounds). (5) LETTER (c): the calendar opens with the focus released; a drag from the date field keeps the focus of the other field; what was typed is saved in both cases. (6) LETTERS (d) to (f): the paragraph says no more than REQUIREMENTS.md line 179 and what is true of Android (quote both), in the five languages with their marks; the line after an ask, AS D81 CHANGED IT, in each case (allowed; refused with no status told during the call, the usual case on a phone: SHOWN; the request failed: shown, and its words do not say that Android refused; while a second ask runs: it stays; a new start: none), by your own probe with a fake CellReminders; the button at 200% in the five languages (the screen cases). (7) NOTHING ELSE CHANGED: every hunk belongs to a letter; no seam changed (lib/ui/common/cell_reminders.dart, run_view.dart, runs_repository.dart, run_row_parts.dart, timer_alerts.dart); no assertion weakened (every changed line of an existing test, with its reason); the integration test of the outcomes still drives the application through the screens. (8) Eight faults of your own; for each, which test fails, or none.

Your report: tools/check.sh; your lens point by point, with the evidence and what you saw in each picture; "Must be corrected before the merge"; "Should be corrected" (later); "FOR THE DEVICE TESTER"; "Questions for Arnaud" (or "none"); your verdict. In the structured answer, verdict is "merge" or "do not merge yet", and report is your whole report.

THE REPORT OF THE IMPLEMENTER:
${fix.report}`

const PACKAGE = (fix, rv) => `You are called as the device-tester of this project.

${SITUATION}

A small round, K8, is finished and reviewed: the commit ${fix.end_commit} of the branch ${fix.branch} becomes the next package that Arnaud installs. YOUR TASK: BUILD THE RELEASE PACKAGE FROM THAT COMMIT, INSTALL IT ON A CLOUD DEVICE, AND PHOTOGRAPH EACH POINT OF THE ROUND, so that the main session can look at each picture before the package is given. You run no test and correct nothing; you NEVER connect to a phone.

THE CHECKOUT TO BUILD, AS IT IS: ${fix.worktree} (the worktree of the round; its implementer has finished; tools/check.sh passed on ${fix.end_commit} in it: its generated files are the right ones). Start every Bash call with "cd ${fix.worktree} &&"; check first "git rev-parse --short HEAD" (${fix.end_commit}) and "git status --short" (empty): if either differs, STOP and report. You change no file of it. Flutter is /home/arnaud/Local_Installs/flutter/bin/flutter (not on PATH); the Android SDK is /home/arnaud/Android/Sdk (adb in platform-tools, aapt2 and apksigner in build-tools/<version>/).

${NO_ADVISOR}

THE DEVICE. Genymotion Cloud through the genymotion skill (gmsaas is on PATH): Android 16, "gmsaas instances start dba512d7-021a-4f18-8fe5-38d4548dbcfb trip-dt-package-6 --max-run-duration 120", then "gmsaas instances adbconnect <uuid>". ONE instance, named trip-dt-package-6. An instance named "demo-android-16" may be listed: IT IS NOT OURS: never touch it. First "adb shell wm dismiss-keyguard" and "adb shell svc power stayon true". ALWAYS STOP THE INSTANCE YOU STARTED, also if something fails or you give up, then "gmsaas instances list", quoted in your report.

YOUR SCRATCH FOLDER, yours alone: ${SP}dt-trip-package-6 (create it): one log per command, the pictures named NN-what.png, and index.md updated after each picture (LOOK at each picture with your Read tool before you write its line). Helpers that parse a uiautomator dump and tap a text were left by earlier testers in ${SP}dt-trip-package-4/ and ${SP}dt-trip-package-5/ (if they are still there): read them and copy what helps. Nothing else is written under /tmp. Every value you type is INVENTED and you say so (the readings that integration_test/outcomes_test.dart names as its fixtures).

WHAT TO DO:
1. BEFORE THE BUILD (decision D70 (a)): generate the checklist files again into your scratch folder ("python3 -I -B tools/content/generate.py folder docs/content <scratch>/gen") and "cmp" each with the file of the same name in assets/checklists/: if one differs, STOP: no build.
2. THE BUILD: "flutter build apk --release". The exit code, the last lines, the size and the sha256 of build/app/outputs/flutter-apk/app-release.apk; "aapt2 dump badging" (identifier, version, minSdk, targetSdk, label, the icon it names); "aapt2 dump permissions": every permission, quoted: the same list as ${args.before} and NO android.permission.INTERNET: any difference is said FIRST; "apksigner verify --print-certs" (the same certificate digest as in that document). Copy the package to ${SP}dt-trip-package-6/universal-ccr-checklist-trip-${fix.end_commit}.apk and say its sha256 again.
3. ON THE DEVICE, at the normal text size, a new installation: the disclaimer, a unit of the Sidewinder model (an invented name), its three galvanic cells with NO manufacture date (an invented installation date a few weeks before today), the "Predive Checklist" started from the screen of the unit (Metric). Each picture looked at:
 (a) THE WORKSHEET AND THE FOCUS: at the readings in air, with no field focused: a picture, and the bounds of the rows (the uiautomator dump); touch the field of cell 1: a picture and the bounds: the info of cell 1 ("Its manufacture date is missing…") is STILL THERE and the rows below are at the same place; type a reading (INVENTED): the same; touch the field of cell 2: the same; then, with the focus in a field of the worksheet, open and close the menu of the bar: the list has not moved (before, after). A reading that would be judged: only if the fixtures of integration_test/outcomes_test.dart name one; else say that none was typed.
 (b) THE LINE AFTER AN ABORT AND AFTER A CANCEL: abort the run from the menu of the bar (an invented reason): the screen of the unit at once (the line floats above the navigation bar: which button is under it, if any) and five seconds later; a new run from the home screen, cancelled: the home screen at once; a third time, touch the line: it goes at once.
 (c) THE CALENDAR: in a run, type in the location of the header, then touch the calendar of the date: the picker opens (a picture), cancel it: the list has not moved. (A drag on the date field with a keyboard up cannot be seen on this device, which draws no keyboard: say so.)
 (d), (e), (f) THE SETTINGS: the section "Cell age reminders" before any permission (its paragraph, quoted whole); touch "Allow notifications" and REFUSE ONCE: after it: the state line, the button, the line "Notifications are still not allowed; they are turned on in the notification settings of Android." (decision D81: IF THAT LINE IS NOT THERE AFTER THE REFUSAL, SAY IT FIRST IN YOUR REPORT), the row (a picture, and the bounds of the row); touch the button AGAIN: with Android's second dialog up, a picture of what is behind it: that line is STILL THERE and the row has not moved (the bounds); then ALLOW in that dialog (never refuse twice: Android would then show nothing more, and the timer below could not be allowed): the state line says allowed, the button and the refused line are gone.
 A TIMER STILL ALERTS (it is asked at every package): the notifications are allowed by the step before (read "adb shell dumpsys package ${PKG}" for POST_NOTIFICATIONS: granted=true, quoted); allow the exact alarms ("adb shell appops set ${PKG} SCHEDULE_EXACT_ALARM allow", then leave the application and come back), start the timer of the shortest timed step, press the home key and wait for its end: the notification in the shade (a picture) and "adb shell dumpsys notification --noredact | grep -A 12 ${PKG}" quoted. IF NO NOTIFICATION IS POSTED, SAY IT FIRST.
4. AT 200% ("adb shell settings put system font_scale 2.0", read back; back to 1.0 at the end, read back): (a) again at the readings in air: no focus, the focus in cell 1, then the menu of the bar opened and closed: the bounds of the same row each time; the line after a cancel; then, with the notifications NOT allowed again ("adb shell pm clear ${PKG}": say that it erases the unit; the disclaimer again; no unit is needed for the settings), the section of the settings with its outlined button "Allow notifications" (its text inside its outline with room above and below).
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
const cont = await agent(CONT, { label: 'implementer K8, continued: the line of the settings after an ask (decision D81)', phase: 'Round', agentType: 'implementer', schema: IMPL_SCHEMA })
if (!cont || cont.stopped || cont.check_exit_code !== 0) return { fix: cont, review: null, pkg: null }
const fix = { worktree: args.worktree, branch: args.branch, end_commit: cont.end_commit, report: `THE REPORT OF THE FIRST IMPLEMENTER (the eight letters; its letter (e) is changed by the second) is not in your checkout: it is the file ${ROOT}/${args.first_report} of the main checkout: READ IT THERE, whole (you write nothing there).\n\nTHE SECOND IMPLEMENTER (the correction of letter (e), decision D81):\n${cont.report}` }
phase('Review')
const rv = await agent(REVIEW(fix), { label: 'reviewer: the round K8 with its correction', phase: 'Review', agentType: 'reviewer', isolation: 'worktree', schema: REVIEW_SCHEMA })
if (!rv || rv.verdict !== 'merge') return { fix, review: rv, pkg: null }
phase('Package')
const pkg = await agent(PACKAGE(fix, rv), { label: 'device-tester: the package of the round K8, each point photographed', phase: 'Package', agentType: 'device-tester' })
return { fix, review: rv, pkg }
