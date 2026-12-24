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
  name: 'trip-round-k10',
  description: 'Wave 1 on the device: two things looked wrong (decision D88): after "Not now" at the top of a checklist an empty band of a quarter of the screen stays above the first field, and the button "Go to the positive check" looks like a disabled button. A small round: the box of the offer leaves no band when it goes by its own buttons; its two buttons take the look of the buttons of the other information box; three tests that the review of the correction found missing. One implementer, one reviewer, then one device-tester that builds the package, installs it over the package Arnaud has and photographs each point. Three agents on Opus 5.5, one after the other.',
  phases: [
    { title: 'Round', detail: 'the box of the offer: no band after its own buttons, its buttons, three tests' },
    { title: 'Review', detail: 'one reviewer on the branch' },
    { title: 'Package', detail: 'the new release package, installed over his, each point photographed' },
  ],
}

// args: { main, before, has }   main: the commit of main the round is cut from; before: the document of the package before (docs/step-7/trip-release-package-8.md); has: the path of the package Arnaud has

const ROOT = '/home/arnaud/Code/universal-ccr-checklist'
const SP = '/tmp/claude-1000/s/999080772659/scratchpad/'
const M4 = 'docs/step-7/reviews/m4/'
const M5 = 'docs/step-7/reviews/m5/'
const PKG = 'io.github.arnauddupuis.universalccrchecklist'
const NO_ADVISOR = `DO NOT CALL THE "advisor" TOOL, at any moment, even if your instructions suggest it: it runs on another model and Arnaud has asked that sub-agents never use it. Decide by yourself and report.`

const SITUATION = `THE SITUATION. Arnaud, the domain expert and the only user so far, is on a dive trip and TESTS the application on his own phone, a Pixel 8a on Android 16 (a screen about 412 dp wide): the Sidewinder checklist. He has the package ${args.has} (built before the wave below). Since then wave 1 of what milestones M5 and M7 still owed is on main (decisions D86 and D87 of docs/step-7/decisions.md; reports docs/step-7/reviews/m5/wave-1b-*.md): a sub-step that has a tick can be ticked; THE OFFER TO REDO THE POSITIVE CHECK when a checklist is opened again 6 hours or more after its last change (REQUIREMENTS.md line 169; a box above the list of the run: one sentence, "Go to the positive check", "Not now"; lib/ui/run/redo_offer_box.dart, lib/ui/run/run_screen.dart, lib/rules/redo_offer.dart); the "About" screen of a list. Its package was built and photographed on a device (docs/step-7/trip-release-package-8.md; pictures docs/step-7/trip-device-run/pictures-560796d/): the install over his package, the timer notification, the About screen and the offer all work; TWO THINGS LOOK WRONG and hold that package (decision D88). This round corrects them.`

const SPEC = `WHAT IS BUILT (decision D88, letters (a) to (c)):
(a) THE BOX LEAVES NO EMPTY BAND WHEN IT GOES BY ITS OWN BUTTONS. The correction round of the wave made the list keep its place whenever the box goes; where the place cannot be kept by scrolling (the list is at its top) it leaves an empty band of the height of the box at the top of the list, taken back as the diver scrolls (lib/ui/run/run_screen.dart: _dropOffer, _keepPlaceWithoutTheOffer, the band "runOfferBand": read them and docs/step-7/reviews/m5/wave-1b-correction-report-b.md, point (1)). That band is right when the box goes WHILE THE DIVER WORKS IN THE LIST (the focus leaves a field he typed in; a tick; a timer started): what he touches must not move. It is WRONG after "Not now" (and after "Go to the positive check"): there the diver touched THE BOX, not a row, and on the device the top of the checklist is left with a blank quarter of the screen between the counter and the first field (LOOK at docs/step-7/trip-device-run/pictures-560796d/33-B-b-after-notnow.png, and at 32-B-a-box.png for the box before). THE RULE NOW: when the box goes by one of its two buttons, no band is left: at the top of the list the rows move up into the room of the box (the list at its top, the first field right under the counter, as when no offer was made: picture 31 of docs/step-7/trip-release-package-8.md describes it: "'0 / 34', then 'Diver:' directly"); in the middle of the list the place is kept by scrolling exactly as today (what is under the box does not move); "Go to the positive check" then brings its row into view as today. When the box goes because of what the diver did IN THE LIST, nothing changes: the place kept, the band where scrolling cannot give it. Tests on the real shipped Sidewinder list (test/ui/run/real_sidewinder_reads.dart, 412 x 915, at 100% and 200%, a controlled clock past the delay): "Not now" with the list at its top: no band (the key runOfferBand finds nothing or has no height), the first header field at the place it has when no offer is made (compare with a screen opened under the delay, to the pixel); "Not now" with the list scrolled far down: the rows on the screen at the same place before and after, to the pixel; "Go" from the top: no band, the row of the positive check brought into view; the cases of the list (typing at the top then the focus leaves; a tick at the top; a timer) unchanged: their tests still pass unchanged. FAULTS: the band left after "Not now" at the top; the rows moved after "Not now" in the middle of the list.
(b) THE TWO BUTTONS OF THE BOX LOOK LIKE THE BUTTONS OF THE OTHER INFORMATION BOX. On the device "Go to the positive check" is a grey pill on the blue box (FilledButton.tonal in lib/ui/run/redo_offer_box.dart; picture 32-B-a-box.png): it reads as a button that cannot be touched. The notice that asks for the notifications on the screen of a unit (lib/ui/units/unit_screen.dart, ReminderPermissionNotice: "Allow notifications", "Not now": docs/step-7/trip-device-run/pictures-8f15eed/08-a-notice-three-cells.png) draws its two actions as text buttons of the box: the box of the offer takes THE SAME look for its two buttons (one look for the actions of an information box; share the code if a small shared widget is the honest way, in lib/ui/common, without changing what the notice of a unit draws: its tests pass unchanged); the contrast and the size of the touch targets as the guideline tests of the run screen ask (test/ui/run/run_screen_guidelines_test.dart: 7:1, 64 dp: say what holds for these two buttons and which test proves it); at 200% each button whole, one under the other if they do not fit side by side.
(c) THE TESTS THAT THE REVIEW OF THE CORRECTION FOUND MISSING (docs/step-7/reviews/m5/wave-1b-correction-review-b.md, "Should be corrected" 1, 3, 4, 5): the return to the front that makes no offer keeps the place (measured to the pixel); _typedIn is cleared when a new offer is shown (a diver who typed with the box shown, left the application past the delay with the field focused and came back: the new box does not go at the next loss of focus without being answered: build the test, then the one-line correction); test/ui/run/run_opens_at_top_test.dart and test/completion/outcomes_test.dart no longer depend on the clock of the machine for the box (their views get a last change at the instant of their clock, as the helper changedAt of test/ui/run/real_sidewinder_reads.dart does elsewhere; if the route gives the screen the clock of the phone, say how the test controls it); the comparison of the place in the worksheet-far-down test compares the height too.
NOT IN THIS ROUND: anything else of the wave; a rule; a text (the sentence of the box and the words of its buttons do not change); a seam; what a run records.`

const FIX = `You are called as the implementer of this project, for ONE SMALL ROUND, K10, on the box of the offer to redo the positive check (decision D88 of docs/step-7/decisions.md: read it whole; the letters below repeat it).

You work in a NEW git worktree of your own, cut from main at ${args.main}. Check first "git rev-parse --show-toplevel", "git branch --show-current" and that ${args.main} is an ancestor of your HEAD. A new worktree has no packages and no generated code: tools/check.sh makes them (run it once before any change, and report its exit code; never two at the same time, and change no file while one runs). Flutter is /home/arnaud/Local_Installs/flutter/bin/flutter (not on PATH).

${NO_ADVISOR}

YOUR SCRATCH FOLDER, yours alone: ${SP}trip-k10 (create it). Never write or delete anything else under /tmp, and never write in the main checkout ${ROOT} nor in another worktree. At most ONE copy of the project in it; delete its build and .dart_tool folders at the end.

${SITUATION}

RULES THAT HOLD: those of the rounds before, word for word: read tools/workflows/trip-round-k5-part-2.js, the paragraph "RULES THAT HOLD" of its constant FIX (commits on your branch only, new commits, no git command that rewrites a file; COMMIT AS SOON AS A LETTER STANDS; nothing from memory; THE SEAMS are not changed in signature or meaning; the wall tests never loosened; an existing test corrected in its wrong lines only, each listed with its reason; a test that opens the run screen on a real database waits with settleOnData(tester, until: runScreenRead); test/ui/screens_room_test.dart must pass; tools/check.sh at exit 0 on your last commit with a clean tree). You change no content sheet, no rule, no text, no value that a run records. BEFORE YOU BUILD ON A SENTENCE OF THIS BRIEF ABOUT WHAT THE CODE DOES, VERIFY IT IN THE CODE; if one is false, say it FIRST and build what the letter wants.

READ FIRST: decisions D86 (b), D87 (b), D88; docs/step-7/reviews/m5/wave-1b-report-b.md, wave-1b-correction-report-b.md, wave-1b-correction-review-b.md; docs/step-7/trip-release-package-8.md, point 7 and "WHAT STILL LOOKS WRONG"; the pictures named in the letters (LOOK at them with your Read tool).

YOUR FILES: lib/ui/run/run_screen.dart, lib/ui/run/redo_offer_box.dart, a small shared widget in lib/ui/common ONLY if letter (b) needs it (then lib/ui/units/unit_screen.dart for the one place that uses it); the tests of test/ui/run/**, test/ui/units/**, test/completion/outcomes_test.dart and test/ui/screen_cases/run_cases.dart that follow.

${SPEC}

THEN LOOK AT YOUR OWN WORK (a test in your scratch folder that pumps the run screen on the real shipped list on 412 x 915 with the Roboto of the Flutter SDK and writes PNG pictures: docs/step-7/reviews/m5/round-k5-report.md says how): the box with its two buttons at 100% and at 200%; the top of the run after "Not now" at 100% (no band); the top of the run after the focus left a field typed in with the box shown (the band, as before). LOOK at each with your Read tool and commit them into docs/step-7/trip-device-run/ as k10-box-100.png, k10-box-200.png, k10-after-not-now-top.png, k10-after-typing-top.png.

Final report: tools/check.sh (before any change; on your last commit: last lines, exit code); your worktree, your branch, your commits; git status --short; a seam that you changed, FIRST (none is expected); a sentence of the brief that the code proved false, FIRST; each letter (a) to (c): done (commit, tests, the fault and what it printed) or not done and why; the pictures and what you saw in them; existing tests you corrected, each with its reason; "FOR THE DEVICE TESTER"; "Decisions taken"; "What I did not do"; "Questions for Arnaud" (a diving question that no file answers, or "none"). In the structured answer, "stopped" is true ONLY if you stopped before the end on a point that needs the main session.`

const REVIEW = (fix) => `You are called as the reviewer of this project.

You read ONE SMALL ROUND, K10, on the box of the offer to redo the positive check. ${SITUATION}

If you say "merge", this commit becomes the next package that Arnaud installs on his phone during his trip. Say "do not merge yet" only for what makes a diver see or record something wrong, lose what he typed, or be unable to use a screen; everything else goes under "Should be corrected" (later).

Commit to read: ${fix.end_commit} (branch ${fix.branch}, cut from main at ${args.main}); the round is "GIT_OPTIONAL_LOCKS=0 git diff ${args.main} ${fix.end_commit}". YOUR CHECKOUT: you are given a NEW git worktree of your own; make it a detached checkout of the commit to read: "git checkout --detach ${fix.end_commit}", then check "git rev-parse --show-toplevel" and "git rev-parse HEAD". A new checkout has no packages and no generated files: run tools/check.sh in it once, first (never two at the same time); report its last lines, its exit code, and git status --short before and after. Flutter is /home/arnaud/Local_Installs/flutter/bin/flutter (not on PATH). You commit nothing and change no file of the checkout beyond what tools/check.sh generates.

${NO_ADVISOR}

YOUR SCRATCH FOLDER, yours alone: ${SP}rv-trip-k10 (create it). Never write or delete anything else under /tmp, nothing in the main checkout ${ROOT} nor in another worktree. At most one copy of the project; delete its build and .dart_tool folders at the end. You start no device. NOTHING FROM MEMORY about rebreathers, cells or limits. A point of engineering or of presentation is a finding with the correction you recommend, never a question for Arnaud (decision D20).

${SPEC}

READ: decision D88; the report of the implementer, at the end of this brief (trust none of its claims); the pictures docs/step-7/trip-device-run/k10-*.png (LOOK at each with your Read tool and say what you see).

YOUR LENS: (1) EACH LETTER of D88: done as the decision says; a test fails without it (plant the fault the letter names in your copy). (2) EVERY WAY THE BOX GOES, by your own probes on the real shipped Sidewinder list (test/ui/run/real_sidewinder_reads.dart, 412 x 915, at 100% and 200%, a controlled clock past the delay), with the list at its top, a little below its top (less than the height of the box) and far down: "Not now"; "Go to the positive check"; a tick; a timer started; a value typed in a field, then the focus leaving it; the return to the front that makes no offer: for each, the bounds of what the diver touched and of the first row on the screen, before and after, and whether a band is left: none after the two buttons of the box; nothing that the diver touches in the list moves. (3) THE OFFER STILL CHANGES NOTHING: no write from the opening of the screen to each button (read the saves on the fake). (4) LETTER (b): the notice of a unit draws the same as before (its tests unchanged; compare a picture or the tree); the two buttons of the box: contrast and touch targets against what the guideline tests of the run screen ask, in the four themes; at 200% in the five languages (the screen case). (5) NOTHING ELSE CHANGED: every hunk belongs to a letter; no seam; no text; no assertion weakened (every changed line of an existing test, with its reason). (6) Six faults of your own; for each, which test fails, or none.

Your report: tools/check.sh; your lens point by point, with the evidence and what you saw in each picture; "Must be corrected before the merge"; "Should be corrected" (later); "FOR THE DEVICE TESTER"; "Questions for Arnaud" (or "none"); your verdict. In the structured answer, verdict is "merge" or "do not merge yet", and report is your whole report.

THE REPORT OF THE IMPLEMENTER:
${fix.report}`

const PACKAGE = (fix, rv) => `You are called as the device-tester of this project.

${SITUATION}

A small round, K10, is finished and reviewed: the commit ${fix.end_commit} of the branch ${fix.branch} becomes the next package that Arnaud installs. YOUR TASK: BUILD THE RELEASE PACKAGE FROM THAT COMMIT, INSTALL IT ON A CLOUD DEVICE OVER THE PACKAGE HE HAS, AND PHOTOGRAPH THE POINTS BELOW, so that the main session can look at each picture before the package is given. You run no test and correct nothing; you NEVER connect to a phone. Every value you type is INVENTED and you say so; you state nothing about what a real cell reads.

THE CHECKOUT TO BUILD, AS IT IS: ${fix.worktree} (the worktree of the round; its implementer has finished; tools/check.sh passed on ${fix.end_commit} in it: its generated files are the right ones). Start every Bash call with "cd ${fix.worktree} &&"; check first "git rev-parse --short HEAD" (${fix.end_commit}) and "git status --short" (empty): if either differs, STOP and report. You change no file of it. Flutter is /home/arnaud/Local_Installs/flutter/bin/flutter (not on PATH); the Android SDK is /home/arnaud/Android/Sdk (adb in platform-tools, aapt2 and apksigner in build-tools/<version>/).

${NO_ADVISOR}

THE DEVICE. Genymotion Cloud through the genymotion skill (gmsaas is on PATH): Android 16, "gmsaas instances start dba512d7-021a-4f18-8fe5-38d4548dbcfb trip-dt-package-9 --max-run-duration 120", then "gmsaas instances adbconnect <uuid>". ONE instance, named trip-dt-package-9. An instance named "demo-android-16" may be listed: IT IS NOT OURS: never touch it. First "adb shell wm dismiss-keyguard" and "adb shell svc power stayon true". ALWAYS STOP THE INSTANCE YOU STARTED, also if something fails or you give up, then "gmsaas instances list", quoted in your report.

YOUR SCRATCH FOLDER, yours alone: ${SP}dt-trip-package-9 (create it): one log per command, the pictures named NN-what.png, and index.md updated after each picture (LOOK at each picture with your Read tool before you write its line). The tester of the package before left its helpers and its notes in ${SP}dt-trip-package-8/ (if they are still there): read them and copy what helps; READ ${args.before} (its report: how it installed over his package, how it set the clock forward: "adb shell cmd alarm set-time <ms>" after "settings put global auto_time 0"; "adb root" is refused on this device). Nothing else is written under /tmp.

WHAT TO DO:
1. BEFORE THE BUILD (decision D70 (a)): generate the checklist files again into your scratch folder ("python3 -I -B tools/content/generate.py folder docs/content <scratch>/gen") and "cmp" each with the file of the same name in assets/checklists/: if one differs, STOP: no build.
2. THE BUILD: "flutter build apk --release". The exit code, the last lines, the size and the sha256 of build/app/outputs/flutter-apk/app-release.apk; "aapt2 dump badging" (identifier, version, minSdk, targetSdk, label); "aapt2 dump permissions": every permission, quoted: the same list as ${args.before} and NO android.permission.INTERNET: any difference is said FIRST; "apksigner verify --print-certs" (the same certificate digest as in that document). Copy the package to ${SP}dt-trip-package-9/universal-ccr-checklist-trip-${fix.end_commit}.apk and say its sha256 again.
3. FIRST THE PACKAGE HE HAS, THEN THE NEW ONE OVER IT: install ${args.has} (a file of the main checkout: you read it, you change nothing there; say its sha256); in it: the disclaimer, a unit of the Sidewinder model (an invented name), its three galvanic cells with no manufacture date (an invented installation date a few weeks before today), the "Predive Checklist" started from the screen of the unit (Metric), an invented location and the three readings in air (10.3, 10.6, 10.9: the fixtures of integration_test/outcomes_test.dart), the notifications allowed from a timed step and the exact alarms ("adb shell appops set ${PKG} SCHEDULE_EXACT_ALARM allow", then leave the application and come back); the run left in progress (the home key). THEN "adb install -r" of the NEW package (quote "Success"; if Android refuses, SAY IT FIRST): the unit, its cells and the run in progress with its location and readings are still there (pictures; POST_NOTIFICATIONS still granted, quoted).
4. A TIMER STILL ALERTS (BEFORE any change of the clock): start the timer of the shortest timed step, the home key, wait for its end: the notification in the shade (a picture) and "adb shell dumpsys notification --noredact | grep -A 12 ${PKG}" quoted. IF NO NOTIFICATION IS POSTED, SAY IT FIRST. Once more with the screen asleep ("Run again", KEYCODE_SLEEP at once, the end plus ten seconds, the same dumpsys, then KEYCODE_WAKEUP and "wm dismiss-keyguard").
5. THE BOX OF THE OFFER (the clock of the device set forward by seven hours each time it is needed, the home key before, back through the launcher with the run shown; a change of the checklist or an answer to the box means the clock must go forward again AND, after an answer, the run screen must be left by the back key and opened again): (a) the box at the top of the run: a picture: its sentence and its two buttons, quoted; say how the two buttons LOOK (text buttons of the box, as on the notice of a unit: docs/step-7/trip-device-run/pictures-8f15eed/08-a-notice-three-cells.png; or a grey pill, as in docs/step-7/trip-device-run/pictures-560796d/32-B-a-box.png: LOOK at both first). (b) "NOT NOW" WITH THE LIST AT ITS TOP: a picture before and after, and the bounds of the first header field ("Diver:") before and after: AFTER it, the first field is right under the counter "0 / 34", at the place it has when no box is shown (the package before left an empty band of about 280 px there: docs/step-7/trip-device-run/pictures-560796d/33-B-b-after-notnow.png). IF A BAND IS STILL THERE, SAY IT FIRST. (c) open the run again (the box is back), scroll far down to a step in the middle of the list, "NOT NOW": the rows on the screen at the same place before and after (the bounds). (d) the box again; "GO TO THE POSITIVE CHECK" from the top of the list: the row of the positive check with its timer button in view (the bounds), no band at the top when you scroll back up; nothing changed (the counter, the state of that step). (e) the box again; at the top, touch the field of the location and type a letter: the box stays and the field does not move; then open and close the menu of the bar (the focus leaves the field): the box goes, the field at the same place (a band may be left above: say its height: here it is wanted); scroll a little: what happens to the band. (f) the box again; a tick of the first step with the list at its top: the row of the tick at the same place.
6. AT 200% ("adb shell settings put system font_scale 2.0", read back; back to 1.0 at the end, read back): the box (a picture: its two buttons whole, side by side or one under the other); "Not now" at the top: no band (a picture); the box again and "Go": the timer button of the positive check on the screen or how far below.
7. Put the clock back ("adb shell settings put global auto_time 1", "adb shell date" quoted) and stop the instance.

YOUR REPORT (it is saved as a document of the project by the main session, so write it whole in your final answer, in markdown): the checkout; points 1 and 2 with their commands, exit codes and quoted output (the package: path of the copy, size, sha256, signer; the permissions); point 3 (the install over: quoted; what was kept); the INDEX of the pictures whole; for EACH point of 4 to 6: what the screen shows, with the texts quoted, the bounds where they are asked, and one word: right, or wrong (what); "WHAT STILL LOOKS WRONG, IN THE ORDER A DIVER WOULD MIND"; what you could not do and why (this device draws no on-screen keyboard: say so); the instance stopped, with the output of "gmsaas instances list"; "git status --short" of the checkout at the end; "Questions for Arnaud": none expected.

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
const fix = await agent(FIX, { label: 'implementer K10: the box of the offer leaves no band after its own buttons; its buttons', phase: 'Round', agentType: 'implementer', isolation: 'worktree', schema: IMPL_SCHEMA })
if (!fix || fix.stopped || fix.check_exit_code !== 0) return { fix, review: null, pkg: null }
phase('Review')
const rv = await agent(REVIEW(fix), { label: 'reviewer: the round K10', phase: 'Review', agentType: 'reviewer', isolation: 'worktree', schema: REVIEW_SCHEMA })
if (!rv || rv.verdict !== 'merge') return { fix, review: rv, pkg: null }
phase('Package')
const pkg = await agent(PACKAGE(fix, rv), { label: 'device-tester: the package of the round K10, installed over his, each point photographed', phase: 'Package', agentType: 'device-tester' })
return { fix, review: rv, pkg }
