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
  name: 'trip-round-k14',
  description: 'The end of a timer that Android 16 silences when another notification of the application is in the shade (decisions D102 (c) and D103): every notification of the application is posted in a group of its own kind with the summary of that group, so that Android never puts it in its automatic group, which flags its members silent. One implementer, one reviewer; the device run and the package follow in the main session, when the device probe has ended. Two agents on Opus 5.5.',
  phases: [
    { title: 'Round', detail: 'the groups and their summaries in the platform layer of the notifications' },
    { title: 'Review', detail: 'one reviewer on the branch' },
  ],
}

// args: { main }   main: the commit of main the round is cut from

const ROOT = '/home/arnaud/Code/universal-ccr-checklist'
const SP = '/tmp/claude-1000/s/999080772659/scratchpad/'
const NO_ADVISOR = `DO NOT CALL THE "advisor" TOOL, at any moment, even if your instructions suggest it: it runs on another model and Arnaud has asked that sub-agents never use it. Decide by yourself and report.`

const SITUATION = `THE SITUATION. Arnaud, the domain expert and the only user so far, is on a dive trip and uses the application on his phone (a Pixel 8a, Android 16) before his dives: the Sidewinder checklist, whose three timed tests end with an alert. THE ALERT IS A NOTIFICATION, and nothing else sounds or vibrates (REQUIREMENTS.md line 92: "End of a timer: the application shows it, vibrates and plays a sound… The phone also alerts when the application is in the background or the phone is locked."). A device run found that ANDROID 16 SILENCED THE END OF A TIMER when three cell reminders of the application were in the shade (docs/step-7/trip-release-package-12.md, section 7; the dumps: docs/step-7/trip-device-run/k14-evidence-package-12/). A research agent read the source of Android 16 and of the notifications plugin: docs/step-7/k14-research.md (READ IT WHOLE: it is the source of every sentence below about Android; its claims carry files and lines). Decision D103 of docs/step-7/decisions.md (READ IT WHOLE) says the mechanism and decides the correction: this round, K14. In short: Android 16 puts the notifications of an application that have NO GROUP OF THEIR OWN into an automatic group as soon as there are two of them (or once its automatic summary exists), and in the first release of Android 16 it flags every member SILENT before the sound and the vibration are decided: the second notification of the application is silent. A notification that the application posts IN A GROUP OF ITS OWN, WITH A SUMMARY, never takes that path.`

const SPEC = `WHAT IS BUILT (decision D103 (b) and (d)):
(a) EVERY NOTIFICATION OF THE APPLICATION IS POSTED IN A GROUP OF ITS OWN KIND, WITH THE SUMMARY OF THAT GROUP. One group per channel of the application (today: the ends of the timers, lib/startup/timer_alerts_wiring.dart; the cell reminders, lib/reminders/cell_reminder_facts.dart: verify that there is no third). The CHILD (the notification as it is today) gains the group key of its channel and keeps the group alert behaviour "all": it sounds and vibrates exactly as before; NOTHING ELSE of it changes (the channel, its importance, the category alarm, the alarm usage, the sound, the vibration, the texts, the key, the moment, the touch that opens the application). The SUMMARY of a group: the same channel, the same group key, set as the group summary, the group alert behaviour "children" (so that it never sounds nor vibrates and takes no alert from a child: k14-research.md, section 2, the order of the checks, and section 3), auto-cancel, its title the name of its channel (no new text; if a summary must carry a text that no existing key gives, say which and why FIRST), a key of its own in the range kept for the notifications that are not rows of the database (NotificationKey.othersMinimum and above: choose two keys that can never meet a key of a timer, keyBase + slot, nor a row; say them and why; a test holds that).
(b) WHERE: in the platform layer, lib/platform/notifications (plugin_notifications.dart with the plugin flutter_local_notifications 23.0.4: AndroidNotificationDetails.groupKey, setAsGroupSummary, groupAlertBehavior; its Android side applies the alert behaviour only with a group key: FlutterLocalNotificationsPlugin.java lines 1015 to 1030 in ~/.pub-cache/hosted/pub.dev/flutter_local_notifications-23.0.4/). THE CALLERS AND THE MEANING OF OUR INTERFACE (lib/platform/notifications/notifications.dart: Notifications) DO NOT CHANGE: the timer alerts and the scheduler of the cell reminders post, schedule, cancel and read as today. So, inside the layer: "show" posts the summary of the group, then the child; "schedule" and "scheduleExact" schedule the summary of the group for the same moment as the child, by the same way of scheduling (and the outcome returned stays that of the child); "cancel" of a child also removes the summary of its group, pending and shown, WHEN NO OTHER CHILD of that group is pending or shown; "cancelAll" removes the summaries too; "pending()" and "active()" NEVER LIST A SUMMARY (their callers count and compare what they read: the scheduler of the reminders, the device tests); at "start", a summary that has no child pending or shown is removed (the diver swiped the child away; a notification fired and was dismissed). Say for each of these what you built and what the plugin gives for it. If two notifications scheduled for the same instant can be delivered in either order, say what happens in each order by the source (k14-research.md, section 1: a child without its summary, a summary without children, are looked at three seconds after the post). lib/platform/notifications/fake_notifications.dart follows honestly: it records, for every posting and scheduling, the group and whether it is a summary, hides the summaries from pending() and active() as the real one does, and lets a test read them by another door.
(c) TESTS. The details handed to the plugin must be testable without a phone (today _details is a private static of PluginNotifications and the plugin is made inside it: open the least door that lets a test read what would be handed over, for a child and for a summary of each channel; say what you opened): a child of each channel: the group key of its channel, alert behaviour all, everything else equal, field by field, to what it was before this round (pin the fields of today in the test BEFORE you change the code, then see the test still pass); a summary: summary true, behaviour children, the same channel and group; two channels never share a group key; a summary key never equals a timer key (every slot) nor a row key. On the fake, through the interface: show posts a summary and a child; schedule and scheduleExact schedule both for the same moment; cancel of the last child removes the summary, cancel of one child of two keeps it; cancelAll removes all; pending() and active() list no summary; start removes a summary with no child. The existing tests of the reminders, of the timer alerts and the integration tests that run on Linux pass UNCHANGED, or each changed line is listed with its reason (a test that counted the notifications of the fake may now see the summaries by the new door only). FAULTS (each must fail a test; quote what it printed): the child posted with no group key; the child with the behaviour "summary"; the summary with the behaviour "all"; the summary listed by pending(); the summary left after the cancel of its last child.
(d) FOR THE DEVICE (you start none): at the top of integration_test/timer_background_test.dart, in its header only, a short procedure "the end of a timer with another notification of the application in the shade" for the device-tester: the state (an earlier timer notification left in the shade; then three cell reminders in the shade), the action (the end of a timer), and the signs to read in "adb shell dumpsys notification --noredact" (the record of the timer notification: flags without SILENT; its groupKey is the group of the application, not "g:Aggregate_…"; mSoundNotificationKey and mVibrateNotificationKey name it), in "adb shell dumpsys vibrator_manager" (an entry of the alarm usage at that time), five seconds later (still its own group), and after the child is swiped away (what is left of the application in the shade: no lone summary once the application has started again). And in docs/step-7/gates.md, row M6, one sentence that the device line is also run with another notification of the application in the shade (decision D103 (d)).
NOT IN THIS ROUND: a full-screen intent; a foreground service; a permission; the manifest; a channel's importance or sound; the cooldown of Android; a text of a notification; anything of lib/ outside lib/platform/notifications (if you need one line elsewhere, say which and why FIRST).`

const FIX = `You are called as the implementer of this project, for ONE ROUND, K14 (decision D103 of docs/step-7/decisions.md: read D102 (c) and D103 whole, then docs/step-7/k14-research.md whole).

You work in a NEW git worktree of your own, cut from main at ${args.main}. Check first "git rev-parse --show-toplevel", "git branch --show-current" and that ${args.main} is an ancestor of your HEAD. A new worktree has no packages and no generated code: tools/check.sh makes them (run it once before any change, and report its exit code; never two at the same time, and change no file while one runs). Flutter is /home/arnaud/Local_Installs/flutter/bin/flutter (not on PATH).

${NO_ADVISOR}

YOUR SCRATCH FOLDER, yours alone: ${SP}trip-k14 (create it). Never write or delete anything else under /tmp, and never write in the main checkout ${ROOT} nor in another worktree. At most ONE copy of the project in it; delete the whole copy at the end.

${SITUATION}

RULES THAT HOLD: those of the rounds before, word for word: read tools/workflows/trip-round-k5-part-2.js, the paragraph "RULES THAT HOLD" of its constant FIX (commits on your branch only, new commits, no git command that rewrites a file; COMMIT AS SOON AS A LETTER STANDS: an agent cut by the usage limit keeps only its commits; the wall tests never loosened; an existing test corrected in its wrong lines only, each listed with its reason; tools/check.sh at exit 0 on your last commit with a clean tree). NOTHING ABOUT ANDROID FROM MEMORY: a sentence about what Android or the plugin does is taken from docs/step-7/k14-research.md or from the source of the plugin on this machine, with the file and line; where neither says, write "not sourced" and build the side that the device can check. BEFORE YOU BUILD ON A SENTENCE OF THIS BRIEF ABOUT WHAT THE CODE DOES, VERIFY IT IN THE CODE; if one is false, say it FIRST and build what the letter wants.

YOUR FILES: lib/platform/notifications/** ; test/platform/notifications/** and the tests that follow (each changed line listed with its reason); the header of integration_test/timer_background_test.dart; one sentence of docs/step-7/gates.md; docs/step-7/cell-reminders.md or the doc comments that describe the layer, where they would now say something false.

${SPEC}

Final report: tools/check.sh (before any change; on your last commit: last lines, exit code); your worktree, your branch, your commits; git status --short; "GIT_OPTIONAL_LOCKS=0 git diff --stat ${args.main} HEAD" whole; a sentence of the brief that the code or the research proved false, FIRST; each letter (a) to (d): done (commit, tests, each fault and what it printed) or not done and why; for (a) and (b): the two group keys, the two summary keys, the exact details of a child and of a summary for each channel, what happens at show, schedule, scheduleExact, cancel, cancelAll, pending, active, start, and in which order two notifications of one instant may arrive with what follows from each; "NOT SOURCED" (every sentence about Android or the plugin that you could not source, and what the device must check for it); "FOR THE DEVICE TESTER"; "Decisions taken"; "What I did not do"; "Questions for Arnaud": none is expected (this round has no diving content). In the structured answer, end_commit is the SHORT hash (7 characters) of your last commit, and "stopped" is true ONLY if you stopped before the end on a point that needs the main session.`

const REVIEW = (fix) => `You are called as the reviewer of this project.

You read ONE ROUND, K14. ${SITUATION}

If you say "merge", this commit goes to a device run and then becomes the next package that Arnaud installs during his trip. THE ALERT OF A TIMER IS WHAT A DIVER RELIES ON: say "do not merge yet" for anything that could make an end of a timer or a cell reminder NOT be posted, be posted twice, be posted without its sound and vibration where it had them, or leave the scheduler of the reminders or the timer alerts counting a notification that is not theirs; everything else goes under "Should be corrected" (later).

Commit to read: ${fix.end_commit} (branch ${fix.branch}, cut from main at ${args.main}); the round is "GIT_OPTIONAL_LOCKS=0 git diff ${args.main} ${fix.end_commit}". YOUR CHECKOUT: you are given a NEW git worktree of your own; make it a detached checkout of the commit to read: "git checkout --detach ${fix.end_commit}", then check "git rev-parse --show-toplevel" and "git rev-parse HEAD". A new checkout has no packages and no generated files: run tools/check.sh in it once, first (never two at the same time); report its last lines, its exit code, and git status --short before and after. Flutter is /home/arnaud/Local_Installs/flutter/bin/flutter (not on PATH). You commit nothing and change no file of the checkout beyond what tools/check.sh generates.

${NO_ADVISOR}

YOUR SCRATCH FOLDER, yours alone: ${SP}rv-trip-k14 (create it). Never write or delete anything else under /tmp, nothing in the main checkout ${ROOT} nor in another worktree. At most one copy of the project; delete the whole copy at the end. You start no device. NOTHING ABOUT ANDROID FROM MEMORY: a claim about Android or the plugin is checked against docs/step-7/k14-research.md (its files and lines) or the source of the plugin in ~/.pub-cache/hosted/pub.dev/flutter_local_notifications-23.0.4/ ; what neither says is "not sourced" and goes to the device tester. A point of engineering is a finding with the correction you recommend, never a question for Arnaud (decision D20).

${SPEC}

READ: decisions D102 (c) and D103; docs/step-7/k14-research.md; the report of the implementer, at the end of this brief (trust none of its claims).

YOUR LENS: (1) EACH LETTER (a) to (d): done as decision D103 says; a test fails without it (plant the faults the letter names in your copy). (2) THE CHILD IS THE NOTIFICATION OF BEFORE, PLUS ITS GROUP: field by field, what was handed to the plugin at ${args.main} and what is handed now, for each channel, by show, by schedule and by scheduleExact (read the Dart of the plugin: which fields of AndroidNotificationDetails reach the Android side and how; the group alert behaviour of the child is "all"); the summary: never able to sound (its alert behaviour; and what if the plugin dropped it: is it applied only with a group key, as the research says, and is a group key always there?). (3) EVERY PATH OF THE LAYER, by your own probes on the fake and by reading the real one: a timer started and ended in front (show); in the background (scheduleExact fired by the plugin while the application is dead: who posts the summary then?); a timer stopped before its end (both unscheduled?); two timers pending at once (one summary scheduled twice under one key: for which moment? what if the first child is cancelled and the second stays?); "Run again" (the same key again); a cell reminder scheduled for a day months ahead and its summary; the scheduler of the reminders after a restart of the phone (it reads pending(): no summary there; does the plugin reschedule the summary after a boot as it does a child?); cancelAll at the closing of a run (decision: the closing calls it): are the summaries and the reminders of the cells touched as before? the start of the application with a lone summary in the shade. For each: what is posted, scheduled, cancelled, and whether a diver could miss an alert or see a notification that says nothing. (4) THE KEYS: the two summary keys against every key the application can make (rows from 1 up; timers keyBase + slot for every slot; the tests' own). (5) THE ORDER OF TWO NOTIFICATIONS OF ONE INSTANT, by the research: the child first, the summary first: does either order lose the alert of the child (the limit of one alert per second per package: which of the two is counted)? Say what is sourced and what the device must check. (6) NOTHING ELSE CHANGED: every hunk belongs to a letter; no manifest; no permission; no text; every changed line of an existing test, with its reason; none weakened; the integration tests on Linux prove what they proved. (7) Six faults of your own in what the round changed; for each, which test fails, or none.

Your report: tools/check.sh; your lens point by point, with the evidence; "Must be corrected before the merge"; "Should be corrected" (later); "FOR THE DEVICE TESTER" (every claim that only a device can settle, as a state, an action and a sign to read); "Questions for Arnaud" (or "none"); your verdict. In the structured answer, verdict is "merge" or "do not merge yet", and report is your whole report.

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
const fix = await agent(FIX, { label: 'implementer K14: every notification in a group of its kind, with its summary', phase: 'Round', agentType: 'implementer', isolation: 'worktree', schema: IMPL_SCHEMA })
if (!fix || fix.stopped || fix.check_exit_code !== 0) return { fix, review: null }
phase('Review')
const rv = await agent(REVIEW(fix), { label: 'reviewer: the round K14', phase: 'Review', agentType: 'reviewer', isolation: 'worktree', schema: REVIEW_SCHEMA })
return { fix, review: rv }
