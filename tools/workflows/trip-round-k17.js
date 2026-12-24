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
  name: 'trip-round-k17',
  description: 'Two things for one later package (decisions D108 (c) and D92 (c)): the alert of a timer that comes late when the application was NOT RUNNING and is opened less than five seconds before the end; and a version code that grows with each package, so that Android refuses an older package over a newer one. One implementer, one reviewer, then one device-tester that builds the package with the new build script, installs it over the package before and times the cases. Three agents on Opus 5.5.',
  phases: [
    { title: 'Round', detail: 'a correct pending alert left alone in a new process; the growing version code' },
    { title: 'Review', detail: 'one reviewer on the branch' },
    { title: 'Package', detail: 'the package built by the script, an older one refused over it, the late cases timed' },
  ],
}

// args: { main, has }   main: the commit of main the round is cut from; has: the path of the package before (the one Arnaud was given last)

const ROOT = '/home/arnaud/Code/universal-ccr-checklist'
const SP = '/tmp/claude-1000/s/999080772659/scratchpad/'
const M5 = 'docs/step-7/reviews/m5/'
const PKG = 'io.github.arnauddupuis.universalccrchecklist'
const NO_ADVISOR = `DO NOT CALL THE "advisor" TOOL, at any moment, even if your instructions suggest it: it runs on another model and Arnaud has asked that sub-agents never use it. Decide by yourself and report.`

const SITUATION = `THE SITUATION. Arnaud, the domain expert and the only user so far, is on a dive trip and uses the application on his phone (Android 16) before his dives. The alert at the end of a timed test is a NOTIFICATION set as an exact alarm, and nothing else sounds or vibrates (REQUIREMENTS.md line 92). The package he was given last (${args.has}; the code of main) holds the corrections of today (decisions D102 (c) to D109 of docs/step-7/decisions.md: READ D107 to D109). TWO THINGS ARE LEFT FOR ONE LATER PACKAGE, this round, K17. (1) THE LATE ALERT OF A NEW PROCESS (decision D108 (c); docs/step-7/trip-release-package-14.md, point 5, P5d and P5e: READ THEM): when the application was NOT RUNNING (swiped away, killed, force-stopped) and is opened less than five seconds before a timer ends, the alert comes up to five seconds late (3.9 s when opened 2 s before the end): the tester saw that after a force-stop the two alarms (the notification and the summary of its group) were ALREADY PENDING AT THE RIGHT MOMENT once the application had started and BEFORE the join of the run ran, and that the join then cancelled and set them again; this Android delays an alarm set less than five seconds ahead by five seconds ("min_futurity=+5s0ms"). The round K15 leaves alone an alert that THIS PROCESS set (a memory per process: lib/startup/timer_alerts_wiring.dart), so a new process still sets it again. (2) EVERY PACKAGE HAS versionCode 1 (pubspec.yaml: "version: 1.0.0+1"), so Android accepts an OLDER package over a newer one (decision D92 (c)); since the round K14 the payload of a pending notification carries more than before, and an older package run over a newer one would read what it does not know.`

const SPEC = `WHAT IS BUILT:
(a) FIND FIRST, in the code, with files and lines: WHAT SETS THE ALARMS OF A RUNNING TIMER AT THE START OF A NEW PROCESS, before the join of the run (the device saw them pending while the disclaimer was still shown: trip-release-package-14.md, P5e): the start of the platform layer (lib/platform/notifications/plugin_notifications.dart: what "start" and its tidy schedule), the start-up (lib/startup/**), the plugin itself (~/.pub-cache/hosted/pub.dev/flutter_local_notifications-23.0.4/: does anything reschedule its stored entries when the application starts, or only its boot receiver?). Say whether it ALWAYS happens (after a force-stop, where the plugin keeps its entries and Android has dropped the alarms; after a swipe from the recents, where the alarms are still there; after a kill by Android), and what exactly is pending afterwards (the child, its summary, at which moments, exact or not).
(b) A CORRECT PENDING ALERT IS LEFT ALONE IN A NEW PROCESS TOO, IF AND ONLY IF the phone is KNOWN to hold its alarm: the rule of K15 needs a proof that the alarm is really there (after a force-stop the plugin still lists an entry whose alarm is gone: docs/step-7/cell-reminders.md, section 4): so the alert asked by the join is left alone in a new process ONLY for what THIS process has itself set or set again at its start (letter (a)): if the start of the process sets the alarms of the pending entries again, it tells the wiring what it set (the key, the content, the moment), and the wiring remembers it as it remembers its own schedules; the join then finds the same content and the same moment and sets nothing. If the start does NOT set them in every case, say so FIRST and build the smallest thing that cannot lose an alert: never leave alone an alert whose alarm this process has not set. The interface Notifications may gain what it needs to say what a start set again (say it and why); the callers of the reminders are not touched. NOTHING ABOUT ANDROID FROM MEMORY (docs/step-7/k14-research.md, the device reports, the reviews of K14 to K15, the source of the plugin on this machine: with the file and line; what none says is "not sourced" and goes to the device tester).
   TESTS (a controlled clock; the real wiring on the fake notifications; a "restarted phone" of the fake as the tests of K15 use it): a timer running, the process ends, the phone keeps the alarm; a new process starts 30 s, 3 s and 0.5 s before the end and the join runs: NO cancel and NO new schedule reach the phone after the start has done its own; the alert fires once at its moment. The same after a force-stop (the phone lost the alarms and kept the entries): the alert is set again by the start, once, and the join adds nothing. A new process whose start set nothing for that key (the entry is gone): the join sets it. "Run again", the language changed, the exact alarms taken away: set again as today. FAULTS (each must fail a test; quote what it printed): the join always sets again in a new process (today's code); an alert left alone that the process never set (the force-stop case with no alarm); the content not compared.
(c) THE TWO BEHAVIOURS THAT THE ROUND K16 RECORDED (test/startup/timer_alerts_wiring_test.dart, the two tests named "present behaviour, kept for a later round (decision D108 (c))"; docs/step-7/reviews/m5/round-k15-review.md, "Should be corrected" 2 and 4): (c1) a join whose lookup of the run is slower than its limit: the alert is NOT set again for that alone: when the lookup fails, the content is compared with what was remembered (the words of what it opens are those of the alert already pending), and the alert already pending is left; (c2) a request to set an alert that runs AFTER that alert has rung and its entry is gone: it must NOT cancel the key (the cancel takes the notification just posted out of the shade and cuts its sound): when the moment asked is not in the future, nothing is cancelled and nothing is scheduled, and the answer is the one of a moment that has passed. Turn those two tests into tests of the new behaviour, with the fault of each.
(d) A VERSION CODE THAT GROWS WITH EACH PACKAGE (decision D92 (c)). A script, tools/build-trip-package.sh, builds the release package of the commit it is run on: it refuses a tree that is not clean (git status --short not empty) and a checkout where the generated checklist files differ from the generator's (decision D70 (a): generate into a temporary folder and compare with assets/checklists/, as the device-testers did by hand: docs/step-7/trip-release-package-14.md, point 1); it gives the package a version code that is LARGER for a later commit of main than for an earlier one and never 1 (for instance the number of commits that are ancestors of HEAD: "git rev-list --count HEAD"; say what you chose, why it grows along main, and what happens for two commits with the same number on two branches), through the build number of "flutter build apk --release" (the version name stays the one of pubspec.yaml); it prints the version code, the size and the sha256 of the package, and copies it beside itself under the name universal-ccr-checklist-trip-<short commit>.apk in the folder given as its argument. It changes no tracked file. Its own test (tools/…/tests or a shell test that tools/check.sh runs: follow how tools/check.sh tests the other tools): the refusals (a dirty tree, a differing generated file), and the version code computed for two commits. pubspec.yaml is NOT changed (the version code comes from the script; a build made without the script still says 1: say so in the script's header and in docs/step-7/gates.md or where the packages are described).
NOT IN THIS ROUND: the groups and their summaries (K14); a text; a permission; the manifest beyond what the version code needs (nothing is expected).`

const FIX = `You are called as the implementer of this project, for ONE ROUND, K17 (decisions D108 (c) and D92 (c) of docs/step-7/decisions.md: read D103 to D109).

You work in a NEW git worktree of your own, cut from main at ${args.main}. Check first "git rev-parse --show-toplevel", "git branch --show-current" and that ${args.main} is an ancestor of your HEAD. A new worktree has no packages and no generated code: tools/check.sh makes them (run it once before any change, and report its exit code; never two at the same time, and change no file while one runs). Flutter is /home/arnaud/Local_Installs/flutter/bin/flutter (not on PATH).

${NO_ADVISOR}

YOUR SCRATCH FOLDER, yours alone: ${SP}trip-k17 (create it). Never write or delete anything else under /tmp, and never write in the main checkout ${ROOT} nor in another worktree. At most ONE copy of the project in it; delete the whole copy at the end.

${SITUATION}

RULES THAT HOLD: those of the rounds before, word for word: read tools/workflows/trip-round-k5-part-2.js, the paragraph "RULES THAT HOLD" of its constant FIX (commits on your branch only, new commits, no git command that rewrites a file; COMMIT AS SOON AS A LETTER STANDS; THE SEAMS are not changed in signature or meaning; the wall tests never loosened; an existing test corrected in its wrong lines only, each listed with its reason; tools/check.sh at exit 0 on your last commit with a clean tree). You change no content sheet, no rule, no text, no value that a run records. BEFORE YOU BUILD ON A SENTENCE OF THIS BRIEF ABOUT WHAT THE CODE DOES, VERIFY IT IN THE CODE; if one is false, say it FIRST and build what the letter wants.

YOUR FILES: lib/startup/timer_alerts_wiring.dart; lib/platform/notifications/**; the start-up file that wires them, if letter (b) asks for it (say why FIRST); tools/build-trip-package.sh and its test, and the line of tools/check.sh that runs that test; the tests that the letters name and those that follow (each changed line listed with its reason); docs/step-7/cell-reminders.md, docs/step-7/gates.md or the doc comments, where they would now say something false.

${SPEC}

Final report: tools/check.sh (before any change; on your last commit: last lines, exit code); your worktree, your branch, your commits; git status --short; "GIT_OPTIONAL_LOCKS=0 git diff --stat ${args.main} HEAD" whole; a sentence of the brief that the code proved false, FIRST; letter (a): what sets the alarms at the start of a process, with files and lines, and in which cases; letters (b), (c) and (d): done (commit, tests, each fault and what it printed) or not done and why; for (d): the version code of your last commit and how it is computed; "NOT SOURCED"; "FOR THE DEVICE TESTER"; "Decisions taken"; "What I did not do"; "Questions for Arnaud": none is expected. In the structured answer, end_commit is the SHORT hash (7 characters) of your last commit, and "stopped" is true ONLY if you stopped before the end on a point that needs the main session.`

const REVIEW = (fix) => `You are called as the reviewer of this project.

You read ONE ROUND, K17. ${SITUATION}

If you say "merge", this commit becomes the next package that Arnaud installs during his trip. THE ALERT OF A TIMER IS WHAT A DIVER RELIES ON: say "do not merge yet" for anything that could make an end of a timer NOT alert, alert twice, alert for a moment that is no longer the end (an old alarm kept after "Run again", after a stop, after the closing of a run), or keep an alert that should have been set again (the exact alarms given back, a killed process); everything else goes under "Should be corrected" (later).

Commit to read: ${fix.end_commit} (branch ${fix.branch}, cut from main at ${args.main}); the round is "GIT_OPTIONAL_LOCKS=0 git diff ${args.main} ${fix.end_commit}". YOUR CHECKOUT: you are given a NEW git worktree of your own; make it a detached checkout of the commit to read: "git checkout --detach ${fix.end_commit}", then check "git rev-parse --show-toplevel" and "git rev-parse HEAD". A new checkout has no packages and no generated files: run tools/check.sh in it once, first (never two at the same time); report its last lines, its exit code, and git status --short before and after. Flutter is /home/arnaud/Local_Installs/flutter/bin/flutter (not on PATH). You commit nothing and change no file of the checkout beyond what tools/check.sh generates.

${NO_ADVISOR}

YOUR SCRATCH FOLDER, yours alone: ${SP}rv-trip-k17 (create it). Never write or delete anything else under /tmp, nothing in the main checkout ${ROOT} nor in another worktree. At most one copy of the project; delete the whole copy at the end. You start no device. NOTHING ABOUT ANDROID FROM MEMORY (the sources named in the letters; what none says goes to the device tester). A point of engineering is a finding with the correction you recommend, never a question for Arnaud (decision D20).

${SPEC}

YOUR LENS: (1) LETTER (a): is what the implementer says of the start of a process true (follow it yourself, in the layer, the start-up and the source of the plugin)? In which cases does a new process NOT set the alarms again? (2) LETTER (b), EVERY CASE, by your own probes with a controlled clock through the real wiring on the fake notifications: a new process on a phone that kept the alarm; on a phone that lost it and kept the entry (a force-stop); on a phone that lost both; with two timers pending; with the entry of another moment ("Run again" in the process before); with the exact alarms refused at the start and allowed later; with the language changed between the two processes: for each, the calls that reach the phone at the start and at the join, what is pending afterwards, then the end: ONE alert, at the right moment, with the right words. THE QUESTION THAT DECIDES: can an alert now be LEFT ALONE while the phone holds no alarm for it (a missed end), or stay pending for a moment that is no longer the end? (3) LETTER (c): (c1) can an alert now open the wrong run or keep old words because the lookup failed? (c2) a request whose moment has passed: nothing cancelled; is there a case where a cancel WAS needed there (an old alarm still pending for a moment in the past: can that exist)? (4) LETTER (d): run the script in your checkout (it must build; say its output), on a dirty tree and with a changed generated file (it must refuse); the version code for your commit and for its parent; what a build made WITHOUT the script says; nothing tracked changed by it. (5) THE ROUNDS K14 TO K16 ARE UNTOUCHED in what they hold (their tests pass unchanged, or each changed line with its reason: the two tests of present behaviour are meant to change). (6) NOTHING ELSE CHANGED: every hunk belongs to a letter. (7) Six faults of your own in what the round changed; for each, which test fails, or none.

Your report: tools/check.sh; your lens point by point, with the evidence; "Must be corrected before the merge"; "Should be corrected" (later); "FOR THE DEVICE TESTER"; "Questions for Arnaud" (or "none"); your verdict. In the structured answer, verdict is "merge" or "do not merge yet", and report is your whole report.

THE REPORT OF THE IMPLEMENTER:
${fix.report}`

const PACKAGE = (fix, rv) => `You are called as the device-tester of this project.

${SITUATION}

The round K17 is finished and reviewed: the commit ${fix.end_commit} of the branch ${fix.branch}. YOUR TASK: BUILD THE RELEASE PACKAGE WITH THE NEW SCRIPT, INSTALL IT OVER THE PACKAGE BEFORE ON A CLOUD DEVICE, SHOW THAT ANDROID REFUSES AN OLDER PACKAGE OVER IT, AND TIME THE CASES BELOW. You measure and report; you change no code; you NEVER connect to a phone. Every value you type is INVENTED and you say so. This device has no sound you can hear and no vibrator: everything is read from Android's own records.

THE CHECKOUT TO BUILD, AS IT IS: ${fix.worktree} (the worktree of the round; its implementer has finished; tools/check.sh passed on ${fix.end_commit} in it). Start every Bash call that touches it with "cd ${fix.worktree} &&"; check first "git rev-parse --short HEAD" (${fix.end_commit}) and "git status --short" (empty): if either differs, STOP and report. You change no tracked file of it. Flutter is /home/arnaud/Local_Installs/flutter/bin/flutter (not on PATH; put its bin folder on PATH for the script if the script asks for it); the Android SDK is /home/arnaud/Android/Sdk.

${NO_ADVISOR}

THE DEVICE. Genymotion Cloud through the genymotion skill (gmsaas is on PATH): Android 16, "gmsaas instances start dba512d7-021a-4f18-8fe5-38d4548dbcfb k17-verify --max-run-duration 120", then "gmsaas instances adbconnect <uuid>". ONE instance, named k17-verify. An instance named "demo-android-16" may be listed: IT IS NOT OURS: never touch it. First "adb shell wm dismiss-keyguard" and "adb shell svc power stayon true". ALWAYS STOP THE INSTANCE YOU STARTED, also if something fails or you give up, then "gmsaas instances list", quoted in your report.

YOUR SCRATCH FOLDER, yours alone: ${SP}k17-verify (create it): one log per command, the pictures, and results.md UPDATED AFTER EVERY RUN. YOUR METHOD IS THE ONE OF THE RUNS BEFORE: READ ${ROOT}/docs/step-7/trip-release-package-14.md whole (how it timed a return to the front and an opening after a force-stop against the end of a timer; the "Removal history" of "dumpsys alarm"; its signs) and ${ROOT}/docs/step-7/trip-release-package-13.md; the scratch folders of those testers still hold their helpers and capture scripts: ${SP}k15-verify/ and ${SP}k14-verify/ (read, copy what helps, change nothing there). Nothing else is written under /tmp.

WHAT TO DO (results.md after each):
1. THE BUILD, BY THE SCRIPT: "tools/build-trip-package.sh <your scratch folder>" (read its header first): its whole output, its exit code; the package it copied: its name, size, sha256; "aapt2 dump badging": THE VERSION CODE (it must be the one the script printed, and larger than 1), the version name, minSdk, targetSdk, label; "aapt2 dump permissions": the same list as ${ROOT}/docs/step-7/trip-release-package-14.md and NO android.permission.INTERNET: any difference is said FIRST; "apksigner verify --print-certs" (the same digest). "git status --short" after the script: empty.
2. THE PACKAGE BEFORE, THEN THE NEW ONE OVER IT: install ${args.has} (sha256 0cd1020a813b4f07bea4e138b8f599d5fa6d8b84c59d4a5a04593f221cc3539c expected; versionCode 1); the disclaimer; a unit of the Sidewinder model (an invented name) with three galvanic cells and no date; a second unit with ONE galvanic cell installed today (its reminder is pending months ahead); a checklist started (Metric), an invented location; notifications allowed and "adb shell appops set ${PKG} SCHEDULE_EXACT_ALARM allow" (leave and come back). THE FAULT, ONCE, IN THE PACKAGE BEFORE: step 26 running, "adb shell am force-stop ${PKG}", the application opened 2 s before the end and the disclaimer accepted at once: the delay of the post after the end (expected: about 4 s late), with the "Removal history" lines. THEN "adb install -r" of the NEW package (quote "Success"): the units, the cells, the run and the pending reminder ("dumpsys alarm") are kept. THEN THE OLDER PACKAGE OVER THE NEW ONE: "adb install -r ${args.has}": Android must REFUSE it: quote its answer whole (a version downgrade); the new package is still installed, with its data ("dumpsys package ${PKG} | grep versionCode", the run still there).
3. THE LATE CASE OF A NEW PROCESS, IN THE NEW PACKAGE: (a) step 26 running, force-stop, the application opened and the disclaimer accepted so that the join runs at 20 s, 4 s, 3 s, 2 s, 1 s before the end (say the offsets you got): for each: the time of the post against the moment of the end (EXPECTED: within 0.3 s), the "Removal history" after the opening (which alarms were cancelled and set, when), the signs (its own group, no SILENT, the keys name it, an ALARM vibration, a player); (b) the same with the application SWIPED AWAY from the recents (pidof empty, the alarms still pending) and opened 3 s, 2 s, 1 s before the end. Any late or MISSING end: SAY IT FIRST, with its times. (c) the application opened AFTER the end (force-stopped during the timer, opened 5 s after its moment): is the alert shown at all (a force-stop drops the alarm: what does a diver get: the notification posted by the start, late, or nothing but "Time reached" on the screen): report what you see, it is the known limit of a force-stop.
4. THE RETURN TO THE FRONT (the case of K15) STILL ON TIME: three returns at 1.0, 0.7 and 0.4 s before the end: the post within 0.3 s, no alarm cancelled.
5. THE REAL SEQUENCE ONCE MORE, in front: steps 26, 31, 34, each notification left in the shade: each ALERTED (the signs). And after the last: step 31's notification is still in the shade when a join runs right after its end (bring the application to the front 1 s after an end: the notification just posted stays, its player runs its length).
6. Stop the instance.

YOUR REPORT (it is saved as a document of the project by the main session, so write it whole in your final answer, in markdown): "Results to read first"; the checkout; point 1 (the script's output; the package: path of the copy, size, sha256, version code, signer, permissions); point 2 (the fault seen in the package before; the install over; THE REFUSAL of the older package, quoted); ONE TABLE for points 3 and 4 (the case, the offset, the moment of the end, the time of the post, the delay, what was cancelled and set, the signs, the verdict: ON TIME, LATE or MISSING); point 5 with its records and one word each; "WHAT STILL LOOKS WRONG, IN THE ORDER A DIVER WOULD MIND"; what you could not do and why; the instance stopped, with the output of "gmsaas instances list"; "git status --short" of the checkout at the end; "Questions for Arnaud": none expected.

WHAT THE REVIEWER OF THE ROUND SAID (for your information):
${rv.report}

THE REPORT OF THE IMPLEMENTER:
${fix.report}`

const IMPL_SCHEMA = {
  type: 'object',
  properties: {
    worktree: { type: 'string' }, branch: { type: 'string' }, end_commit: { type: 'string', description: 'the SHORT hash (7 characters) of your last commit' },
    check_exit_code: { type: 'integer' },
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
const fix = await agent(FIX, { label: 'implementer K17: the alert of a new process; a version code that grows', phase: 'Round', agentType: 'implementer', isolation: 'worktree', schema: IMPL_SCHEMA })
if (!fix || fix.stopped || fix.check_exit_code !== 0) return { fix, review: null, pkg: null }
phase('Review')
const rv = await agent(REVIEW(fix), { label: 'reviewer: the round K17', phase: 'Review', agentType: 'reviewer', isolation: 'worktree', schema: REVIEW_SCHEMA })
if (!rv || rv.verdict !== 'merge') return { fix, review: rv, pkg: null }
phase('Package')
const pkg = await agent(PACKAGE(fix, rv), { label: 'device-tester: the package of the round K17, built by the script', phase: 'Package', agentType: 'device-tester' })
return { fix, review: rv, pkg }
