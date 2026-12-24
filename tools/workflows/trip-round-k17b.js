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
  name: 'trip-round-k17b',
  description: 'The round K17 continued in its worktree (decision D111): at its start the layer of the notifications sets again only the exact alarms that are more than a margin ahead; a nearer one is not touched nor adopted, so that an alarm still pending rings on time. One implementer in the worktree of K17, one reviewer, then one device-tester on the three cases that decide. Three agents on Opus 5.5.',
  phases: [
    { title: 'Round', detail: 'the margin at the start of a process' },
    { title: 'Review', detail: 'one reviewer on the branch' },
    { title: 'Package', detail: 'the package built by the script, the three cases timed' },
  ],
}

// args: { main, k17, worktree, branch, has }   main: the commit of main K17 was cut from; k17: the last commit of K17; worktree, branch: those of K17, where this round continues; has: the package Arnaud was given last

const ROOT = '/home/arnaud/Code/universal-ccr-checklist'
const SP = '/tmp/claude-1000/s/999080772659/scratchpad/'
const M5 = 'docs/step-7/reviews/m5/'
const PKG = 'io.github.arnauddupuis.universalccrchecklist'
const NO_ADVISOR = `DO NOT CALL THE "advisor" TOOL, at any moment, even if your instructions suggest it: it runs on another model and Arnaud has asked that sub-agents never use it. Decide by yourself and report.`

const SITUATION = `THE SITUATION. Arnaud, the domain expert and the only user so far, is on a dive trip and uses the application on his phone (Android 16) before his dives. The alert at the end of a timed test is a NOTIFICATION set as an exact alarm, and nothing else sounds or vibrates (REQUIREMENTS.md line 92). The round K17 (decision D110 of docs/step-7/decisions.md; its brief: the constant SPEC of tools/workflows/trip-round-k17.js; its report ${M5}round-k17-report.md, its review ${M5}round-k17-review.md, "merge"; its device run docs/step-7/trip-release-package-15.md: READ ITS "Results to read first") is on the branch ${args.branch} (commits ${args.main}..${args.k17}), NOT on main. Its device run showed that the join no longer cancels anything, that the version code works, BUT that an alarm set less than five seconds ahead is delayed by Android whoever sets it ("min_futurity=+5s0ms" on the cloud device), and that ONE CASE BECAME WORSE: the application swiped away from the recents, opened two seconds before an end and left on the disclaimer: its alarm was still pending at the right moment and would have rung on time; the start of the layer, as K17 built it (PluginNotifications: the exact alarms set again at the start, "setAgainAtStart"), set it again and it came 3.4 s late. Decision D111 (READ IT WHOLE) decides the correction: this round, K17b, in the same worktree.`

const SPEC = `WHAT IS BUILT (decision D111 (a)):
(a) AT ITS START THE LAYER SETS AGAIN ONLY THE EXACT ENTRIES WHOSE MOMENT IS FURTHER AHEAD THAN A MARGIN. One named constant, TEN SECONDS, with its comment (decision D111 (a): twice the minimum delay that Android gave an alarm on the cloud device, "min_futurity=+5s0ms", docs/step-7/trip-release-package-15.md; that delay is not known on his phone). An entry whose moment is NOT further ahead than the margin (nearer, at now, or in the past) is NOT set again and is NOT listed among what the start set: the wiring does not adopt it, and the join does for it exactly what it did before K17 (it finds nothing remembered and sets the alert as today). The summary of a group follows the same rule by its own moment. Everything else of K17 is unchanged (the entries further ahead are set again and adopted; letters (c) and (d) of K17). The clock is the one the layer is given. TESTS (the fake and the simulated Android side of test/platform/notifications/notifications_test.dart; the real wiring in test/startup/timer_alerts_wiring_test.dart; a controlled clock): a new process started 30 s before the end: the alarm set again at the start, adopted, the join sets nothing (as K17); a new process started 9 s, 3 s and 0.5 s before the end ON A PHONE THAT KEPT THE ALARM: NOTHING reaches the phone at the start for that key and its summary; with no join (the application left on the disclaimer) the alert rings ONCE AT ITS MOMENT; with a join, the join sets it (the behaviour before K17: say what reaches the phone); a new process started 3 s before the end ON A PHONE THAT LOST THE ALARM (a force-stop): the start sets nothing, the join sets it; an entry whose moment has passed at the start: not set again at the start. The tests of K17 that said the start sets again an alarm 3 s and 0.5 s ahead change, each with its reason (decision D111). FAULTS (each must fail a test; quote what it printed): no margin (K17's code); the margin applied to the adoption only (the near alarm still set again); the near entry adopted without being set (an alert left alone that this process never set).
(b) THE TEST NAMES SAY THE LIMIT OF THE FAKE (the review of K17, "Should be corrected" 2): a test that says an alert "rings at its moment" on the fake says that the fake knows no minimum delay of Android.
(c) THE DOCUMENTS: docs/step-7/cell-reminders.md (the section K17 wrote on the start of a process) says the margin and the known limit (a new process opened in the last seconds before an end: the alert comes, up to five seconds late); the header of tools/build-trip-package.sh says that a build made with Gradle directly would take the last version code the script wrote (the review, 6), and docs/step-7/gates.md (or where K17 described the script) says that a package is built only from main or from the tip of a round that is then merged (the review, 5).
NOT IN THIS ROUND: the application posting an alert itself without an alarm (kept for after the trip); anything else of K17; a text; a permission.`

const FIX = `You are called as the implementer of this project, to CONTINUE ONE ROUND in the worktree where it was built: K17b (decision D111 of docs/step-7/decisions.md: read D110 and D111 whole).

YOU WORK IN AN EXISTING GIT WORKTREE, not in a new one and not in the folder you are started in: ${args.worktree}, on its branch ${args.branch}, whose tip is ${args.k17} (the round K17, by another implementer, which has finished: tools/check.sh passed there on that commit, so its packages and generated files are in place; a device-tester built a package there: build/ and .dart_tool/ are ignored by git). START EVERY Bash CALL WITH "cd ${args.worktree} &&" and give every file tool an absolute path under ${args.worktree}. Check first "git rev-parse --show-toplevel" (that path), "git branch --show-current" (${args.branch}), "git rev-parse --short HEAD" (${args.k17}) and "git status --short" (empty): if one differs, STOP and report. main has moved on since ${args.main} with documents only: read the decisions and the reports with "git show main:<path>". You commit on that branch only, new commits. Flutter is /home/arnaud/Local_Installs/flutter/bin/flutter (not on PATH).

${NO_ADVISOR}

YOUR SCRATCH FOLDER, yours alone: ${SP}trip-k17b (create it). Never write or delete anything else under /tmp, and never write in the main checkout ${ROOT} nor in another worktree. At most ONE copy of the project in it (for the faults); delete the whole copy at the end.

${SITUATION}

RULES THAT HOLD: those of the rounds before, word for word: read tools/workflows/trip-round-k5-part-2.js, the paragraph "RULES THAT HOLD" of its constant FIX (new commits, no git command that rewrites a file; COMMIT AS SOON AS A LETTER STANDS; the wall tests never loosened; an existing test corrected in its wrong lines only, each listed with its reason; tools/check.sh at exit 0 on your last commit with a clean tree: never two at the same time, and change no file while one runs). NOTHING ABOUT ANDROID FROM MEMORY (docs/step-7/k14-research.md, the device reports docs/step-7/trip-release-package-13.md to -15.md, the reviews, the source of the plugin on this machine, with the file and line; what none says is "not sourced"). BEFORE YOU BUILD ON A SENTENCE OF THIS BRIEF ABOUT WHAT THE CODE DOES, VERIFY IT IN THE CODE; if one is false, say it FIRST and build what the letter wants.

YOUR FILES: lib/platform/notifications/**; lib/startup/timer_alerts_wiring.dart only if the adoption asks for it (say why); the tests the letters name and those that follow (each changed line listed with its reason); docs/step-7/cell-reminders.md, docs/step-7/gates.md, the header of tools/build-trip-package.sh.

${SPEC}

Final report: tools/check.sh on your last commit (last lines, exit code); your commits; git status --short; "GIT_OPTIONAL_LOCKS=0 git diff --stat ${args.k17} HEAD" whole; a sentence of the brief that the code proved false, FIRST; each letter (a) to (c): done (commit, tests, each fault and what it printed) or not done and why; for (a): what reaches the phone at the start and at the join in each of the cases of the letter; "NOT SOURCED"; "FOR THE DEVICE TESTER"; "Decisions taken"; "What I did not do"; "Questions for Arnaud": none is expected. In the structured answer, end_commit is the SHORT hash (7 characters) of your last commit, and "stopped" is true ONLY if you stopped before the end on a point that needs the main session.`

const REVIEW = (fix) => `You are called as the reviewer of this project.

You read ONE SMALL ROUND, K17b, on top of K17 (already reviewed: ${M5}round-k17-review.md, "merge"). ${SITUATION}

If you say "merge", the commit ${fix.end_commit} becomes a package that Arnaud will install during his trip. THE ALERT OF A TIMER IS WHAT A DIVER RELIES ON: say "do not merge yet" for anything that could make an end of a timer NOT alert, alert twice, or alert for a moment that is no longer the end; everything else goes under "Should be corrected" (later).

Commit to read: ${fix.end_commit} (branch ${args.branch}); K17b is "GIT_OPTIONAL_LOCKS=0 git diff ${args.k17} ${fix.end_commit}"; the whole round is "git diff ${args.main} ${fix.end_commit}". YOUR CHECKOUT: you are given a NEW git worktree of your own; make it a detached checkout of the commit to read: "git checkout --detach ${fix.end_commit}", then check "git rev-parse --show-toplevel" and "git rev-parse HEAD". A new checkout has no packages and no generated files: run tools/check.sh in it once, first (never two at the same time); report its last lines, its exit code, and git status --short before and after. Flutter is /home/arnaud/Local_Installs/flutter/bin/flutter (not on PATH). You commit nothing and change no file of the checkout beyond what tools/check.sh generates.

${NO_ADVISOR}

YOUR SCRATCH FOLDER, yours alone: ${SP}rv-trip-k17b (create it). Never write or delete anything else under /tmp, nothing in the main checkout ${ROOT} nor in another worktree. At most one copy of the project; delete the whole copy at the end. You start no device. NOTHING ABOUT ANDROID FROM MEMORY. A point of engineering is a finding with the correction you recommend, never a question for Arnaud (decision D20).

${SPEC}

YOUR LENS: (1) LETTER (a), EVERY CASE, by your own probes with a controlled clock through the real wiring on the fake notifications and on the simulated Android side: a new process started 30 s, 11 s, 10 s, 9 s, 3 s, 0.5 s before the end, at the end and after it; on a phone that kept the alarm, on one that lost it and kept the entry, on one that lost both; with and without a join; with two timers pending, one near and one far; a cell reminder pending months ahead (it is not exact: untouched?): for each: the calls that reach the phone at the start and at the join, what is pending afterwards, then the end: ONE alert. THE QUESTION THAT DECIDES: is an alert ever left alone while the phone holds no alarm for it, and is an alarm that was still pending at its right moment ever set again inside the margin? (2) The three faults of the letter, planted. (3) NOTHING OF K17 (c) AND (d) MOVED; the rounds K14 to K16 hold (their tests unchanged, or each changed line with its reason). (4) Letters (b) and (c): done, true. (5) NOTHING ELSE CHANGED: every hunk belongs to a letter. (6) Four faults of your own; for each, which test fails, or none.

Your report: tools/check.sh; your lens point by point, with the evidence; "Must be corrected before the merge"; "Should be corrected" (later); "FOR THE DEVICE TESTER"; "Questions for Arnaud" (or "none"); your verdict. In the structured answer, verdict is "merge" or "do not merge yet", and report is your whole report.

THE REPORT OF THE IMPLEMENTER OF K17b (trust none of its claims):
${fix.report}`

const PACKAGE = (fix, rv) => `You are called as the device-tester of this project.

${SITUATION}

The round K17b is finished and reviewed: the commit ${fix.end_commit} of the branch ${args.branch}. YOUR TASK: BUILD THE RELEASE PACKAGE WITH THE SCRIPT, INSTALL IT OVER THE PACKAGE BEFORE ON A CLOUD DEVICE, AND TIME THE CASES THAT DECIDE. You measure and report; you change no code; you NEVER connect to a phone. Every value you type is INVENTED and you say so. This device has no sound you can hear and no vibrator: everything is read from Android's own records.

THE CHECKOUT TO BUILD, AS IT IS: ${args.worktree} (the worktree of the round; its implementer has finished; tools/check.sh passed on ${fix.end_commit} in it). Start every Bash call that touches it with "cd ${args.worktree} &&"; check first "git rev-parse --short HEAD" (${fix.end_commit}) and "git status --short" (empty): if either differs, STOP and report. You change no tracked file of it. Flutter is /home/arnaud/Local_Installs/flutter/bin/flutter (not on PATH; put its bin folder on PATH for the script if it asks for it); the Android SDK is /home/arnaud/Android/Sdk.

${NO_ADVISOR}

THE DEVICE. Genymotion Cloud through the genymotion skill (gmsaas is on PATH): Android 16, "gmsaas instances start dba512d7-021a-4f18-8fe5-38d4548dbcfb k17b-verify --max-run-duration 120", then "gmsaas instances adbconnect <uuid>". ONE instance, named k17b-verify. An instance named "demo-android-16" may be listed: IT IS NOT OURS: never touch it. First "adb shell wm dismiss-keyguard" and "adb shell svc power stayon true". ALWAYS STOP THE INSTANCE YOU STARTED, also if something fails or you give up, then "gmsaas instances list", quoted in your report.

YOUR SCRATCH FOLDER, yours alone: ${SP}k17b-verify (create it): one log per command, and results.md UPDATED AFTER EVERY RUN. YOUR METHOD IS THE ONE OF THE RUN BEFORE: READ ${ROOT}/docs/step-7/trip-release-package-15.md whole (how it timed an opening after a force-stop and after a swipe against the end of a timer, with and without "Accept"; the "Removal history" and the alarm ids of "dumpsys alarm"; its signs); the scratch folder of that tester still holds its helpers (np.sh, vcase.sh, seq.sh) and capture scripts: ${SP}k17-verify/ (read, copy what helps, change nothing there). Nothing else is written under /tmp.

WHAT TO DO (results.md after each):
1. THE BUILD, BY THE SCRIPT: "tools/build-trip-package.sh <your scratch folder>": its whole output, its exit code; the package: its name, size, sha256; "aapt2 dump badging": the version code (the one the script printed; larger than 1039, the code of the package of K17), the version name; "aapt2 dump permissions": the same list as ${ROOT}/docs/step-7/trip-release-package-15.md and NO android.permission.INTERNET; "apksigner verify --print-certs" (the same digest). "git status --short" after the script: empty.
2. THE PACKAGE BEFORE, THEN THE NEW ONE OVER IT: install ${args.has} (sha256 0cd1020a813b4f07bea4e138b8f599d5fa6d8b84c59d4a5a04593f221cc3539c expected); the disclaimer; a unit of the Sidewinder model (an invented name) with three galvanic cells and no date; a checklist started (Metric), an invented location; notifications allowed and "adb shell appops set ${PKG} SCHEDULE_EXACT_ALARM allow" (leave and come back). THEN "adb install -r" of the NEW package (quote "Success"): the unit and the run are kept. THEN THE OLDER PACKAGE OVER IT: Android must REFUSE it (quote its answer).
3. THE CASES THAT DECIDE, each twice (step 26 running; say every offset you got; for each: the time of the post against the moment of the end, the alarm ids before the opening, after the opening and after "Accept", the "Removal history", the signs of an alert): (S-D) THE APPLICATION SWIPED AWAY from the recents (pidof empty, the alarms still pending), opened 2 s before the end and LEFT ON THE DISCLAIMER until after the end: EXPECTED: ON TIME (within 0.3 s), the SAME alarm ids before and after the opening (nothing set again at the start); (S-A) swiped away, opened 2 s before the end and "Accept" touched at once: report the delay (the join sets it as before K17: late is the known limit; MISSING would be a fault); (L-20/2) swiped away, opened 20 s before the end, "Accept" touched 2 s before the end: EXPECTED: ON TIME (the start set it again and the join left it alone); (F-2) "adb shell am force-stop ${PKG}", opened 2 s before the end, "Accept" at once: late is the known limit (say by how much), MISSING would be a fault; (F-20) force-stop, opened 20 s before the end, "Accept" at once: EXPECTED: ON TIME. Anything MISSING, or S-D or L-20/2 or F-20 late: SAY IT FIRST.
4. THE RETURN TO THE FRONT (the case of K15) STILL ON TIME: two returns at 0.8 and 0.4 s before the end: the post within 0.3 s, no alarm cancelled.
5. THE REAL SEQUENCE ONCE MORE, in front: steps 26, 31, 34, each notification left in the shade: each ALERTED (the signs).
6. Stop the instance.

YOUR REPORT (it is saved as a document of the project by the main session, so write it whole in your final answer, in markdown): "Results to read first"; the checkout; point 1 (the script's output; the package: path of the copy, size, sha256, version code, signer, permissions); point 2 (the install over; the refusal of the older package, quoted); ONE TABLE for points 3 and 4 (the case, the offsets, the moment of the end, the time of the post, the delay, the alarm ids before and after, what was cancelled and set, the verdict: ON TIME, LATE or MISSING, and whether that is what was expected); point 5 with its records and one word each; "WHAT STILL LOOKS WRONG, IN THE ORDER A DIVER WOULD MIND"; what you could not do and why; the instance stopped, with the output of "gmsaas instances list"; "git status --short" of the checkout at the end; "Questions for Arnaud": none expected.

WHAT THE REVIEWER OF THE ROUND SAID (for your information):
${rv.report}

THE REPORT OF THE IMPLEMENTER:
${fix.report}`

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

phase('Round')
const fix = await agent(FIX, { label: 'implementer K17b: the margin at the start of a process', phase: 'Round', agentType: 'implementer', schema: IMPL_SCHEMA })
if (!fix || fix.stopped || fix.check_exit_code !== 0) return { fix, review: null, pkg: null }
phase('Review')
const rv = await agent(REVIEW(fix), { label: 'reviewer: the round K17b', phase: 'Review', agentType: 'reviewer', isolation: 'worktree', schema: REVIEW_SCHEMA })
if (!rv || rv.verdict !== 'merge') return { fix, review: rv, pkg: null }
phase('Package')
const pkg = await agent(PACKAGE(fix, rv), { label: 'device-tester: the package of the rounds K17 and K17b, the cases that decide', phase: 'Package', agentType: 'device-tester' })
return { fix, review: rv, pkg }
