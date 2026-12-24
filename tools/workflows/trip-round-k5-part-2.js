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
  name: 'trip-round-k5-part-2',
  description: 'The trip build, the correction round after the look on a device, second part: one implementer continues in the worktree of the round with what the pictures showed (decision D73 (b) to (f)), one reviewer reads the whole branch, then one device-tester builds the new package from the reviewed commit and photographs the corrected screens. Three agents on Opus 5.5, one after the other.',
  phases: [
    { title: 'Screens', detail: 'the jump to a missing step, a new run at its top, the words under a value, the line of the second column, the skipped steps' },
    { title: 'Review', detail: 'one reviewer on the whole branch of the round' },
    { title: 'Package', detail: 'the new release package, built from the reviewed commit, installed, and its corrected screens photographed' },
  ],
}

// args: { main, base, worktree, branch, commit }

const ROOT = '/home/arnaud/Code/universal-ccr-checklist'
const SP = '/tmp/claude-1000/s/999080772659/scratchpad/'
const M5 = 'docs/step-7/reviews/m5/'
const NO_ADVISOR = `DO NOT CALL THE "advisor" TOOL, at any moment, even if your instructions suggest it: it runs on another model and Arnaud has asked that sub-agents never use it. Decide by yourself and report.`

const SITUATION = `THE SITUATION. Arnaud, the domain expert and the only user so far, leaves on a dive trip on Sunday 2026-12-13 and will run the Sidewinder checklist in this application on his own phone, a Pixel 8a on Android 16 (a screen about 412 dp wide). Milestones M5, M6 and M7 are on main (decisions D61 to D73 of docs/step-7/decisions.md). A first release package was WITHDRAWN: a look on a device showed that the linearity worksheet could not be used on a phone (decision D72; docs/step-7/trip-device-look-200-percent.md). A correction round, K5, runs on the branch ${args.branch} (worktree ${args.worktree}): its first implementer redrew the worksheet cell by cell, kept the lists above the navigation bar of Android, kept the text of the big button inside its shape, and added a test of every screen that fails when a text is squeezed into a column (${M5}round-k5-report.md; its pictures docs/step-7/trip-device-run/k5-worksheet-*.png). Meanwhile a device-tester photographed EVERY screen of a whole Sidewinder run on the withdrawn package (docs/step-7/trip-device-pictures.md; its index and fifteen pictures in docs/step-7/trip-device-run/pictures-f6c707e/: your Read tool shows a picture), and decision D73 says what those pictures add to this round.`

const FIX = `You are called as the implementer of this project, for THE SECOND PART OF THE CORRECTION ROUND K5 of the trip build: what the pictures of a whole run on a device showed (decision D73 (b) to (f) of docs/step-7/decisions.md: read D72 and D73 whole; D73 is your specification, the letters below repeat it).

WHERE YOU WORK. You are NOT given a new worktree. Work in the worktree of the round: ${args.worktree} (branch ${args.branch}, at ${args.commit}: the six commits of the first implementer and a merge of main, a clean tree; tools/check.sh passed on its last commit). Start every Bash call with "cd ${args.worktree} &&"; check first "git rev-parse --show-toplevel", "git branch --show-current", "git status --short" (empty) and "git rev-parse --short HEAD" (${args.commit}). The packages and the generated code are there. Flutter is /home/arnaud/Local_Installs/flutter/bin/flutter (not on PATH).

${NO_ADVISOR}

YOUR SCRATCH FOLDER, yours alone: ${SP}trip-k5b (create it). Never write or delete anything else under /tmp, and never write in the main checkout ${ROOT} nor in another worktree. At most ONE copy of the project in it; delete its build and .dart_tool folders at the end.

${SITUATION}

RULES THAT HOLD. You commit on this branch only (new commits; never amend, never a merge, never a push, and no git command that rewrites a file: to undo an edit of yours, edit the file back); COMMIT AS SOON AS A LETTER STANDS: a usage limit of the account may cut you, and only what is committed is kept. NOTHING FROM MEMORY: no limit, level, duration or sentence about rebreathers or cells comes from you; a sentence of yours that a diver reads says only what REQUIREMENTS.md or a decision says, quoted in its description; test data that is not from a source is INVENTED and named so. Arnaud has asked for fewer questions (decision D20): a point of presentation is a decision you take and list under "Decisions taken"; "Questions for Arnaud" is "none" unless a diving question that no file answers comes up. THE SEAMS are not changed in signature or meaning (lib/data/repositories/runs_repository.dart, run_view.dart, lib/ui/run/run_row_parts.dart, lib/ui/common/timer_alerts.dart, the route arguments, the constructors of CompleteButton and RunClosingMenu); the wall tests and the checks of the repository are never loosened; no file of lib/ui imports lib/rules/timer_model.dart. A text that a diver reads is a draft in the FIVE files of lib/l10n: a new key after the last key of its prefix, with the draft mark and, in de, es and pl, the note that the translation is to be reviewed, as test/l10n (translation_drafts_test) asks; a corrected existing text is changed in the five files and keeps its description, with what changed and why; a sentence is ONE text with its placeholders. An existing test that your change makes wrong is corrected in its wrong lines only, never an assertion weakened, each listed with its reason. A test that opens the run screen on a real database waits with settleOnData(tester, until: runScreenRead) (test/startup/start_up_data_test.dart). The new test of every screen (test/ui/screens_room_test.dart: no text squeezed, every field wide enough) must pass on what you add. tools/check.sh must exit 0 on your last commit, with a clean tree, before you report.

READ FIRST, in the worktree: decisions D72 and D73; ${M5}round-k5-report.md (what the first implementer built, and its seam addition); docs/step-7/trip-device-pictures.md, "WHAT LOOKS WRONG" (points 3, 5, 7, 8, 9) and the pictures it names that are in docs/step-7/trip-device-run/pictures-f6c707e/ (18-run-top.png, 38-run-step7-failed.png, 70-closing-final-1.png, 72-closing-final-3.png, 73-closing-goto-step9.png); the code each letter names.

YOUR FILES: lib/ui/run/** (the run screen, its view model, its rows, its fields, its places; the parts only for letter (e)), lib/navigation/routes/run_routes.dart, lib/ui/run_closing/** (the final confirmation), the five files of lib/l10n, and the tests of test/ui/run/**, test/ui/run_closing/**, test/navigation/** that follow; integration_test/outcomes_test.dart ONLY if a letter changes what it reads (say each line).

WHAT YOU BUILD (decision D73):
(b) A TOUCH ON WHAT STOPS THE COMPLETION LEADS TO ITS STEP. On the device, on the final confirmation, the card "Step 9 ... Missing: Mixtures." brought the run back at step 34, the end of the list and the row last changed, not at step 9 (picture 73-closing-goto-step9.png; the report, point 3). RunRoutes.openRun(context, runId, focusStepKey: ...) finds the screen of the run already in the navigator, removes what is above it and asks it to bring the row into view (lib/navigation/routes/run_routes.dart, ShownRunScreens.bringBack; lib/ui/run/run_screen.dart). FIRST REPRODUCE IT in a widget test on the REAL shipped Sidewinder list (test/ui/run/real_sidewinder_reads.dart gives its views; a surface of 412 x 915) with the real routes: a run whose last changed row is near the end, the confirmation pushed over it, the touch on the card of an early step: which row is in view after the frames settle; say what you found to be the cause (the place where the run was left applied after the row asked; a scroll asked while the screen is still under the route that is being removed; a row not yet laid out; something else: prove it by the test, do not guess). THEN correct it: the row asked wins over the place where the run was left, is in view when the screen is shown again (its box whole on the screen, above the navigation bar), and gets the focus of a screen reader if that is how the screen already marks a row brought into view. The test: from the confirmation, for a blocker of an EARLY step, of a step in the MIDDLE (after the first worksheet) and of the LAST step: that row's box is on the screen; with the fault put back, it fails.
(c) A NEW RUN OPENS AT ITS TOP. Today the screen opens at the row last changed, else at the first step not answered: for a run that was just started, that is step 1, and the header above it (the diver, the date and the time, the location, the buddy, the planned depth...) is out of view with nothing that says it is there (picture 18-run-top.png). A run in which NOTHING was answered or typed yet opens at its very top; once a step is answered or a value typed, the rule of today holds (REQUIREMENTS.md line 169: "it reopens where it was left"; CHK-26, CHK-27: their tests stay true: say what each proves now). Tests: a new run: the first header field is on the screen; a run with one answer: as today.
(d) A VALUE OF AN OPTIONAL STEP THAT IS NOT PASSED IS NOT CALLED "REQUIRED". Under the field of a required value of a step whose tick is KNOWN optional and whose state is not "passed" (not answered, failed, skipped), the screen says that the value is required once the step is ticked, in place of "Required" (REQUIREMENTS.md line 84: "A mandatory value of an optional step is needed only when the step is ticked."; picture 38-run-step7-failed.png shows "Failed (optional step)" with "Required" under its empty field). "Required" alone stays for a value of a mandatory step, of a step whose tick is not decided, of a header row, of a worksheet row whose step is mandatory, and of an optional step that IS passed. A new text (one sentence; its description quotes line 84), in the plain field and in the bare field of the worksheet alike (find the ONE place that chooses the words). Tests: each case above; what a screen reader hears follows.
(e) THE LINE UNDER A COLUMN WHOSE DISPLAY IS NOT DECIDED SPEAKS TO A DIVER. Today: "Column / .21: how it is shown is not decided yet (question cell-types.Q3)." (the text of the parts and its twin in the fallback of the run screen: find both keys). It becomes one sentence that says that this version of the application does not show the value of that column yet, with the heading of the column as its placeholder and NO identifier of a question (the question stays in the description of the key, for us). The dash per cell stays (decision D61 (i)). The tests that read the old words follow; one test that no text drawn on the run screen of the shipped Sidewinder list contains "cell-types." or "(question".
(f) WHILE SOMETHING STOPS THE COMPLETION, THE FINAL CONFIRMATION DOES NOT SAY "NONE" UNDER THE SKIPPED STEPS. The view gives the optional steps that a completion would record as skipped only when nothing stops the completion (RunView.skippedAtCompletion is empty while there are blockers): so, while there are blockers, the section lists the steps that the diver marked as skipped (if any), and in place of the sentence about the optional steps left unanswered and of "None." it says that the optional steps left unanswered will be listed here once nothing stops the completion (a new text); with no blocker it is as today. Tests: both states, with and without a step marked skipped.
THEN LOOK AT YOUR OWN WORK: as the first implementer did (its report, "The pictures, and what I saw": a test in the scratch folder that pumps the screen on the real shipped list on 412 x 915 with the Roboto of the Flutter SDK and writes PNG pictures), make pictures of: a new run at its top; the row of a failed optional step with its value; the final confirmation with a blocker and its skipped section; the run brought back at the step of a blocker. LOOK at them with your Read tool, and commit the four best into docs/step-7/trip-device-run/ as k5-screens-<what>.png.
FAULTS (in a copy; each must make a test fail; say what each printed): the place where the run was left applied over the row asked; a new run opened at step 1; "Required" under a value of an optional step not passed; the identifier of the question back in the line; "None." under the skipped steps while a blocker exists.

Final report: tools/check.sh (on the branch as you found it; on your last commit: last lines, exit code); your commits; git status --short; a seam that you changed, FIRST (none is expected); each letter (b) to (f): the cause you proved (for (b)), done (commit, tests, the fault and what it printed) or not done and why; the pictures and what you saw in them; existing tests you corrected, each with its reason; the new or changed texts in the five languages; "FOR THE DEVICE TESTER": what to photograph on a device to see each correction, step by step; "Decisions taken"; "What I did not do"; "Questions for Arnaud" (or "none"). In the structured answer, worktree and branch are those above; "stopped" is true ONLY if you stopped before the end on a point that needs the main session.`

const REVIEW = (fix) => `You are called as the reviewer of this project.

You read THE WHOLE BRANCH OF THE CORRECTION ROUND K5 of the trip build, by two implementers one after the other. ${SITUATION}

If you say "merge", this commit becomes the package that Arnaud installs on his phone for his trip: there is no other round. Say "do not merge yet" only for what makes a diver see or record something wrong, lose what he typed, or be unable to use a screen; everything else goes under "Should be corrected" (after the trip).

Commit to read: ${fix.end_commit} (branch ${args.branch}); the round is "GIT_OPTIONAL_LOCKS=0 git diff ${args.base} ${fix.end_commit} -- lib test integration_test" (main at ${args.main} is merged in: the documents of main are not yours to read). YOUR CHECKOUT: you are given a NEW git worktree of your own; make it a detached checkout of the commit to read: "git checkout --detach ${fix.end_commit}", then check "git rev-parse --show-toplevel" and "git rev-parse HEAD". A new checkout has no packages and no generated files: run tools/check.sh in it once, first; report its last lines, its exit code, and git status --short before and after. Flutter is /home/arnaud/Local_Installs/flutter/bin/flutter (not on PATH). You commit nothing and change no file of the checkout beyond what tools/check.sh generates.

${NO_ADVISOR}

YOUR SCRATCH FOLDER, yours alone: ${SP}rv-trip-k5 (create it). Never write or delete anything else under /tmp, nothing in the main checkout ${ROOT} nor in another worktree. At most one copy of the project; delete its build and .dart_tool folders at the end. You start no device. NOTHING FROM MEMORY about rebreathers, cells or limits. A point of engineering or of presentation is a finding with the correction you recommend, never a question for Arnaud (decision D20).

READ: decisions D72 and D73 (the specification: D72 (b) to (e), D73 (b) to (f)); ${M5}round-k5-report.md (the first implementer; trust none of its claims) and the report of the second, at the end of this brief (the same); docs/step-7/trip-device-look-200-percent.md and docs/step-7/trip-device-pictures.md ("WHAT LOOKS WRONG"); the pictures docs/step-7/trip-device-run/worksheet-100-percent.png (before), k5-worksheet-*.png and k5-screens-*.png (after: LOOK at each with your Read tool and say what you see: a value that cannot be read, a text squeezed or cut, a control out of reach, a line that says something false).

YOUR LENS:
(1) THE WORKSHEET AS A DIVER USES IT, by pictures of your own (the method of the reports: a test in your scratch copy that pumps the run screen on the REAL shipped Sidewinder list, test/ui/run/real_sidewinder_reads.dart, on 412 x 915 and on 360 x 640, at 100% and 200%, with the Roboto of the Flutter SDK, and writes PNG pictures; LOOK at them): the row of the readings in air and the row of the readings in oxygen, empty, while a value is typed, with every reading typed, with a reading that raises a critical warning; a record of a completed run; in each: every typed value visible in its field with its unit; every warning and info readable at full width and under the right cell; the computed linearity where the view gives it; nothing drawn twice; which column takes input at which row (the readings in air at one row, in oxygen at the other: never both); what is typed goes to the right cell (type three different values in the three cells in another order and read the saves on the fake: the step, the column, the cell). (2) THE VALUES ARE UNTOUCHED: the round changes how things are laid out, never what is shown or saved: search the diff for any change of a number, of a comparison, of a rounding or of a format of a value, of what a save sends, of which judgement is drawn; the linearity is still cut and never rounded by the part. (3) EACH LETTER of D72 (b) to (e) and D73 (b) to (f): done as the decision says; a test fails without it (plant the fault the letter names in your copy); for D73 (b), reproduce the jump from the final confirmation to an early, a middle and the last step on the real list, and say whether the cause that the implementer names is the one you find. (4) THE NEW TEST OF EVERY SCREEN (test/ui/screens_room_test.dart with test/ui/text_room.dart): can it fail (put a text into a 40 px column in a copy of one screen that is not the worksheet); does it skip anything silently (a case that is not run, a font not found); what it costs in time inside tools/check.sh. (5) WHAT A SCREEN READER HEARS on a worksheet line and on the changed words (print the semantics tree with its empty nodes: the method of docs/step-7/reviews/m4/wave-3-correction-review-hi-a11y.md): the step, the cell and the column for each field; a value read once; the changed "required" words. (6) NOTHING ELSE CHANGED: every hunk of the diff belongs to a letter; the seam addition of the first implementer (RunNumberFieldRequest.form, with a default) breaks nothing; no assertion weakened (every changed line of an existing test, with its reason); the integration test of the outcomes still drives the application through the screens (its changed lines, each). (7) Ten faults of your own across the round; for each, which test fails, or none.

Your report: tools/check.sh; your lens point by point, with the evidence and what you saw in each picture; "Must be corrected before the merge"; "Should be corrected" (after the trip); "FOR THE DEVICE TESTER"; "Questions for Arnaud" (or "none"); your verdict. In the structured answer, verdict is "merge" or "do not merge yet", and report is your whole report.

THE REPORT OF THE SECOND IMPLEMENTER:
${fix.report}`

const PACKAGE = (fix, rv) => `You are called as the device-tester of this project.

${SITUATION}

The round is finished and reviewed: the commit ${fix.end_commit} of the branch ${args.branch} becomes the package that Arnaud installs. YOUR TASK: BUILD THE NEW RELEASE PACKAGE FROM THAT COMMIT, INSTALL IT ON A CLOUD DEVICE, AND PHOTOGRAPH THE CORRECTED SCREENS, so that the main session can look at each picture before the package is given. You run no test and correct nothing; you NEVER connect to a phone.

THE CHECKOUT TO BUILD, AS IT IS: ${args.worktree} (the worktree of the round; its implementer has finished; tools/check.sh passed on ${fix.end_commit} in it: its generated files are the right ones). Start every Bash call with "cd ${args.worktree} &&"; check first "git rev-parse --short HEAD" (${fix.end_commit}) and "git status --short" (empty): if either differs, STOP and report. You change no file of it (what a build writes under build/, .dart_tool/ and android/ local files is not a change; "git status --short" must be empty at the end). Flutter is /home/arnaud/Local_Installs/flutter/bin/flutter (not on PATH); the Android SDK is /home/arnaud/Android/Sdk (adb in platform-tools, aapt2 and apksigner in build-tools/<version>/).

${NO_ADVISOR}

THE DEVICE. Genymotion Cloud through the genymotion skill (gmsaas is on PATH): Android 16, "gmsaas instances start dba512d7-021a-4f18-8fe5-38d4548dbcfb trip-dt-package-2 --max-run-duration 120", then "gmsaas instances adbconnect <uuid>". ONE instance, named trip-dt-package-2. An instance named "demo-android-16" may be listed: IT IS NOT OURS: never touch it. First "adb shell wm dismiss-keyguard" and "adb shell svc power stayon true". ALWAYS STOP THE INSTANCE YOU STARTED, also if something fails or you give up, then "gmsaas instances list", quoted in your report. If you are about to run out of time, stop the instance FIRST.

YOUR SCRATCH FOLDER, yours alone: ${SP}dt-trip-package-2 (create it): one log per command, the pictures named NN-what.png in the order taken, and index.md UPDATED AFTER EACH PICTURE (its file, what it shows, anything that looks wrong: LOOK at each picture with your Read tool before you write its line). Helpers that parse a uiautomator dump and tap a text were left by earlier testers in ${SP}dt-trip-package/ and ${SP}dt-trip-pictures/ (ui.py, dump.sh and others): read them and copy what helps. Nothing else is written under /tmp. Every value you type is INVENTED and you say so (take the readings that integration_test/outcomes_test.dart names as its fixtures; where a picture needs a warning, type ONE reading outside the range that the note under the row prints).

WHAT TO DO:
1. BEFORE THE BUILD (decision D70 (a)): generate the checklist files again into your scratch folder ("python3 -I -B tools/content/generate.py folder docs/content <scratch>/gen", the arguments of tools/check.sh) and "cmp" each with the file of the same name in assets/checklists/: if one differs, STOP: no build.
2. THE BUILD: "flutter build apk --release". Report the exit code, the last lines, the size and the sha256 of build/app/outputs/flutter-apk/app-release.apk; "aapt2 dump badging" (the application identifier, the version, minSdk 34, targetSdk 36, the label "CCR Checklist"); "aapt2 dump permissions": EVERY permission, quoted: the same list as the first package (docs/step-7/trip-release-package.md: RECEIVE_BOOT_COMPLETED, SCHEDULE_EXACT_ALARM, VIBRATE, POST_NOTIFICATIONS and the private receiver permission of androidx.core) and NO android.permission.INTERNET: any difference is said FIRST; "apksigner verify --print-certs" (the debug key of this machine, as before). Copy the package to ${SP}dt-trip-package-2/universal-ccr-checklist-trip-${fix.end_commit}.apk and say its sha256 again.
3. ON THE DEVICE, at the normal text size: install it, start it, accept the disclaimer, add a unit of the Sidewinder model (an invented name), enter its three galvanic cells (an invented installation date a few weeks before today; a manufacture date on ONE of them), start the "Predive Checklist" from the screen of the unit (Metric). THE PICTURES, each looked at:
 (a) the run as it opens (decision D73 (c): its very top, with the header fields in view);
 (b) THE WORKSHEET at the readings in air: with nothing typed; while the first reading is typed; with the three readings typed and the focus elsewhere (the value of each visible in its field, the infos and warnings at full width): scroll through the whole worksheet, one picture per screenful; type ONE reading in air above the range that the note under the row prints, so that its warning shows;
 (c) a step with a value and its unit; an OPTIONAL step marked failed through the menu of its row, with a required value left empty (decision D73 (d): the words under the field);
 (d) one timed step before its start and while it runs;
 (e) the worksheet at the readings in oxygen with the three readings typed: the linearity of each cell, and the lines under the worksheet (decision D73 (e): the line about the column that is not shown says no code of a question);
 (f) the end of the list: the big button whole above the navigation bar of Android (decision D72 (d), (e));
 (g) the final confirmation while something stops the completion (leave ONE early step unanswered on purpose): its top, the card of what stops it, the section of the skipped steps (decision D73 (f)), its end with its buttons above the navigation bar; THEN TOUCH THE CARD: the picture of where the run comes back (decision D73 (b): at THAT step, its box on the screen: say which step is at the top of the screen);
 (h) answer that step, the big button again, the confirmation with nothing that stops it, the second touch, the screen after the completion;
 (i) "Past checklists": the list, then the record of the checklist: its head, and its worksheets (each typed reading shown as a value, the warnings at full width), to its end above the navigation bar.
4. AT 200% ("adb shell settings put system font_scale 2.0", read back; back to 1.0 at the end, read back): a new run at its top, the worksheet at the readings in air with one reading typed and the focus moved to the next cell, the end of the list with the big button; cancel that run from the menu of the bar.
5. Stop the instance.

YOUR REPORT (it is saved as a document of the project): points 1 and 2 with their commands, exit codes and quoted output (the package: path of the copy, size, sha256, signer; the permissions); the INDEX of the pictures whole; for EACH letter of point 3 and for point 4: what the screen shows, with the texts quoted, and one word: right, or wrong (what); "WHAT STILL LOOKS WRONG, IN THE ORDER A DIVER WOULD MIND"; what you could not do and why (this device draws no on-screen keyboard: say so); the instance stopped, with the output of "gmsaas instances list"; "git status --short" of the checkout at the end; "Questions for Arnaud": none expected.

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
    check_exit_code: { type: 'integer' },
    report: { type: 'string', description: 'the whole report, in markdown' },
  },
  required: ['verdict', 'report'],
}

phase('Screens')
const fix = await agent(FIX, { label: 'implementer K5, second part: what the pictures showed (D73 (b) to (f))', phase: 'Screens', agentType: 'implementer', schema: IMPL_SCHEMA })
if (!fix || fix.stopped || fix.check_exit_code !== 0) return { fix, review: null, pkg: null }
phase('Review')
const rv = await agent(REVIEW(fix), { label: 'reviewer: the whole correction round K5 (the worksheet on a phone and the screens)', phase: 'Review', agentType: 'reviewer', isolation: 'worktree', schema: REVIEW_SCHEMA })
if (!rv || rv.verdict !== 'merge') return { fix, review: rv, pkg: null }
phase('Package')
const pkg = await agent(PACKAGE(fix, rv), { label: 'device-tester: the new package built from the reviewed commit, its corrected screens photographed', phase: 'Package', agentType: 'device-tester' })
return { fix, review: rv, pkg }
