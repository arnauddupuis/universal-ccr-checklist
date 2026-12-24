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
  name: 'trip-round-k19',
  description: 'Round K19, what the device run of 2026-12-23 found before the package goes to Arnaud: the refusal to delete a cell brought into view; the vibration-only channel given the usage of an alarm; the settings screen saying every state in which Android changed the chosen channel; a failed read of the kept choice no longer moving adopted alerts. One implementer in a worktree, one reviewer. Two agents.',
  phases: [
    { title: 'Round', detail: 'four letters, one implementer' },
    { title: 'Review', detail: 'one reviewer on the branch' },
  ],
}

// args: { main }

const ROOT = '/home/arnaud/Code/universal-ccr-checklist'
const SP = '/home/arnaud/.claude/jobs/1e84495a/tmp/'
const RV = 'docs/step-7/reviews/answers-2026-12-23/'
const NO_ADVISOR = `DO NOT CALL THE "advisor" TOOL, at any moment, even if your instructions suggest it: Arnaud has asked that sub-agents never use it.`

const SITUATION = `THE SITUATION. Arnaud, the domain expert and the only user so far, has the package e231f67 on his phone (a Pixel 8a, Android 16). On 2026-12-23 six rounds were merged on main (decisions D116 and D118 of docs/step-7/decisions.md: READ BOTH ROWS WHOLE) and a package was built from them and run on a cloud device: docs/step-7/trip-release-package-17.md (every changed screen photographed: READ its "Results to read first") and docs/step-7/trip-release-package-18.md (the alerts of the timers timed: READ its "Results to read first" and its "NOT SOURCED"). Nothing was missing, twice or on a wrong channel. THAT PACKAGE IS NOT GIVEN TO HIM: the run found the four points of this round, and two of them concern a notification channel, WHICH ANDROID NEVER LETS AN APPLICATION CHANGE ONCE IT EXISTS on a phone (docs/step-7/k14-research.md, docs/step-7/cell-reminders.md): no phone but the cloud devices has the two new channels yet, so they can still be made right before he gets them. THE ALERT AT THE END OF A TIMER IS WHAT A DIVER RELIES ON (REQUIREMENTS.md line 92, FIELD-44): the rounds K14 to K18 and the settings track made it ring once, at its moment, on the channel of the diver's choice (sound and vibration, sound only, vibration only: his answer R17: "either the sound or the vibrations, both cannot be OFF at the same time (but they can be ON at the same time).").`

const SPEC = `WHAT IS BUILT:
(a) THE REFUSAL TO DELETE A CELL IS SEEN. On the screen of a cell, "Delete the cell" on a cell that values of recorded checklists point to answers with a refusal ("Values of recorded checklists point to this cell: it cannot be deleted. Remove it instead."), drawn BELOW the button, outside the screen: after the diver confirms, nothing visible changes (trip-release-package-17.md, result 4; the pictures docs/step-7/trip-device-run/pictures-4ee1902/f13-… and f14-…). Build: the refusal is brought into view when it appears (by the means the other screens of the application use for a message that appears after a touch: find them and follow them), at 100% and at the largest text size, and a reader of the screen hears it (as the other refusals do: find how). The same for every other refusal or failure of that screen that is drawn at the same place (removal, correction, change: check each; say which were already seen and which were not). No wording changes. A widget test on a window of the size of a phone (the size the screen tests use: test/ui/screens_room_test.dart and the tests of lib/ui/cells) holds that after the touch the refusal is inside the visible part of the screen.
(b) THE VIBRATION-ONLY CHANNEL HAS THE USAGE OF AN ALARM. The device run read (trip-release-package-18.md, result 5): the channel "timer-end-vibration-only" has no audio attributes and its vibration entries read "usage: NOTIFICATION", while "timer-end" and "timer-end-sound-only" read USAGE_ALARM. FIRST FIND AND STATE, with file and line of the plugin's source (flutter_local_notifications 23.0.4 in ~/.pub-cache, its Java side: how a channel is created, when it sets the sound and the audio attributes, what it does when playSound is false) and of docs/step-7/k14-research.md: why that channel got no attributes, and whether a channel with NO sound can be created with the alarm usage through the plugin as it is. IF IT CAN: build it, with a test on the simulated Android side that reads what the channel is created with (the three channels: each its sound, its vibration, its usage). IF IT CANNOT through the plugin: do NOT patch the plugin and do NOT invent a way from memory: say exactly what the source allows, build nothing for this letter, and report the options with their cost (the main session decides). EITHER WAY: the id of a channel whose creation changes must CHANGE too if any phone could already hold the old one: no phone of a diver holds "timer-end-vibration-only" or "timer-end-sound-only" (they were never in a package he was given: e231f67 has only "timer-end"), so THE IDS STAY; say so in a comment with this reason, and say in docs/step-7/cell-reminders.md that from the first package given with these channels on, a change of what a channel is created with needs a new id. "timer-end" is NOT touched: it exists on his phone.
(c) THE SETTINGS SCREEN SAYS EVERY STATE IN WHICH ANDROID CHANGED THE CHOSEN CHANNEL. Today the screen reads, for the channel of the choice in force, only the half the choice asks for (the sound for "sound only", the vibration for "vibration only", both for the default). The device run showed (result 6): on Android's own screen of a channel, "Silent" then "Default" leaves the channel at a LOWER importance (3 instead of 4: the alert no longer comes up on the screen) and gives the vibration-only channel a SOUND; the settings screen of the application says nothing in those states. Build: for the channel of the choice in force, when it exists, the screen says, in the grey line it already has for a silenced alert, each of these that is true, from what the plugin lets the application read (find what it gives: importance, sound, vibration; with file and line): Android has turned off its sound (as today); its vibration (as today); Android has given a sound to an alert chosen as vibration only; Android has lowered the importance of these alerts so that they no longer come up on the screen. One sentence per state, as drafts in the five ARB files (the texts say only what the application read from Android, and where it is changed: "in the notification settings of Android", as the existing line says; no claim about what the phone will do); each new key ALSO in tools/content/tests/app_texts_keys_without_block.txt (read its header). The application still never claims that an alert will sound or vibrate. Tests: each state alone and two together, at 100% and at the largest text size, on the fake notifications (grow the fake by what the plugin really gives, no more).
(d) A READ OF THE KEPT CHOICE THAT FAILS NO LONGER MOVES AN ADOPTED ALERT (the last review of the settings track, "git show main:${RV}round-1c-settings-review.md", its S1 and S2: READ THEM). In a new process, when the one read of the kept choice FAILS or TIMES OUT, the alerts that the start set again stay on the channel they were kept on (they are not set again on the default channel), and they stay left alone at the join as they are while the choice is not known; a NEW alert asked in that process goes on the default channel (REQUIREMENTS.md line 92), as today, and the failure is logged once, as today. When the read ANSWERS (any value), nothing changes from today. The two guards that the review found without a test each get one (its S2: once the choice is known, a held alert on another choice's channel far ahead is set again at the join; while the choice is not known, the same channel id named in another language is set again). Tests through the real wiring with the fake notifications restarted and force-stopped, a kept choice "vibration only" and "sound only", a read that fails and a read that times out, far ahead and 12 s ahead: no schedule and no cancel reaches the phone for the adopted alert, and it rings once on the channel it was kept on. EVERYTHING of K14 to K18 and of the settings track holds: their tests unchanged, or each changed line listed with its reason.
NOT IN THIS ROUND: the application posting an alert itself (D112 (c)); the margin; a French name for a channel created under English; anything of the cells but letter (a); REQUIREMENTS.md; the content sheets.`

const RULES = `RULES THAT HOLD: those of the rounds before, word for word: read tools/workflows/trip-round-k5-part-2.js, the paragraph "RULES THAT HOLD" of its constant FIX (new commits only, never amend, never a merge, never a push, no git command that rewrites a file; COMMIT AS SOON AS A LETTER STANDS; the seams not changed; the wall tests never loosened; an existing test corrected in its wrong lines only, never an assertion weakened, each listed with its reason; a text that a diver reads is a draft in the FIVE files of lib/l10n with its draft marks; the test of every screen, test/ui/screens_room_test.dart, must pass on what you add; tools/check.sh at exit 0 on your last commit with a clean tree before you report). THE SAFETY RULE OF THE PROJECT: nothing about rebreathers, cells, thresholds or procedures from your memory. NOTHING ABOUT ANDROID FROM MEMORY: docs/step-7/k14-research.md, docs/step-7/cell-reminders.md, the device reports, the plugins' source in ~/.pub-cache, each with file and line; what none says is "not sourced", and nothing is built on it. A point of presentation or engineering is a decision you take and list under "Decisions taken" (decision D20). BEFORE YOU BUILD ON A SENTENCE OF THIS BRIEF OR OF A REPORT ABOUT WHAT THE CODE DOES, VERIFY IT IN THE CODE; if one is false, say it FIRST and build what the letter wants.`

const LONG = `LONG COMMANDS: "timeout 600 /home/arnaud/Local_Installs/flutter/bin/flutter test <file>" in the foreground; tools/check.sh takes more than the ten minutes one foreground call may last: start it ONCE as "timeout 3000 tools/check.sh > <your scratch>/check.log 2>&1; echo exit $? >> <your scratch>/check.log" in the background and wait for it, changing no file while it runs; never two at the same time in your worktree (look with "ps" first). Flutter is /home/arnaud/Local_Installs/flutter/bin/flutter (not on PATH).`

const FIX = `You are called as the implementer of this project (Universal CCR Checklist), for ONE ROUND, K19, in your own new git worktree, cut from main at ${args.main}. Check first "git rev-parse --show-toplevel" (your worktree, not ${ROOT}), "git rev-parse --short HEAD" (${args.main}) and "git status --short" (empty): if one differs, STOP and report. Create the branch trip-k19 ("git checkout -b trip-k19") and commit on it only. A new worktree has no packages and no generated files: run tools/check.sh once, FIRST, before any edit (it must exit 0).

${LONG}

${NO_ADVISOR}

YOUR SCRATCH FOLDER, yours alone: ${SP}trip-k19 (create it). Write nothing under /tmp, nothing in the main checkout ${ROOT}, nothing in another worktree. At most ONE copy of the project in it (for the faults you plant); delete the whole copy at the end.

${SITUATION}

${RULES}

YOUR FILES: lib/ui/cells/** (letter (a)); lib/platform/notifications/** and lib/startup/timer_alerts_wiring.dart (letters (b), (c), (d)); lib/data/settings/**, lib/ui/settings/** (letter (c)); lib/l10n/*.arb and tools/content/tests/app_texts_keys_without_block.txt (letter (c)); the tests that follow; docs/step-7/cell-reminders.md, docs/step-7/shell-settings.md.

${SPEC}

Plant at least five faults in a copy and report which test fails for each (the refusal left outside the screen; the vibration-only channel created without the alarm usage, if (b) was built; a sound on the vibration-only channel not said; a lowered importance not said; an adopted alert set again on the default channel after a failed read).

Final report (the field "report", plain text): a sentence of this brief or of a report that the code or the plugin's source proved false, FIRST; the first tools/check.sh and the one on your last commit (last lines, exit codes); the worktree path, the branch, your commits; "git status --short"; "GIT_OPTIONAL_LOCKS=0 git diff --stat ${args.main} HEAD" whole; each letter: done (commit, tests, each fault and what it printed) or not done and why; for (b): the facts of the plugin's source with file and line, and what the three channels are created with now; every ARB key you added with its English text; "NOT SOURCED"; "FOR THE DEVICE TESTER" (what a device must show: the refusal in view; "dumpsys notification" for the three channels on a FRESH install; the new lines of the settings screen in each state; and what only his phone can show); "Decisions taken"; "What I did not do"; "Questions for Arnaud": none is expected. "stopped" is true ONLY if you stopped before the end on a point that needs the main session.`

const FIX_SCHEMA = { type: 'object', properties: {
  end_commit: { type: 'string', description: 'the SHORT hash (7 characters) of the last commit' },
  branch: { type: 'string' }, worktree: { type: 'string' },
  final_check_exit: { type: 'integer' }, stopped: { type: 'boolean' },
  letter_b_built: { type: 'boolean' }, arb_keys_added: { type: 'array', items: { type: 'string' } },
  report: { type: 'string' },
}, required: ['end_commit', 'branch', 'worktree', 'final_check_exit', 'stopped', 'letter_b_built', 'arb_keys_added', 'report'] }

const REVIEW_SCHEMA = { type: 'object', properties: {
  verdict: { type: 'string', enum: ['merge', 'do not merge yet'] }, report: { type: 'string' },
}, required: ['verdict', 'report'] }

const REVIEW = (fix) => `You are called as the reviewer of this project. You read ONE ROUND, K19, that another agent wrote and has finished: the commits ${args.main}..${fix.end_commit} of the branch ${fix.branch}.

YOUR CHECKOUT: you are given a NEW git worktree of your own; make it a detached checkout of the commit to read: "git checkout --detach ${fix.end_commit}", then check "git rev-parse --show-toplevel" (your worktree, not ${ROOT} and not ${fix.worktree}) and "git rev-parse --short HEAD" (${fix.end_commit}). A new checkout has no packages and no generated files: run tools/check.sh in it ONCE, first; report its last lines, its exit code, and "git status --short" before and after. You commit nothing and change no file beyond what tools/check.sh generates.

${LONG}

${NO_ADVISOR}

YOUR SCRATCH FOLDER, yours alone: ${SP}rv-trip-k19 (create it). Write nothing under /tmp, nothing in the main checkout nor in another worktree. At most one copy of the project in it (write your probe tests inside that copy, with the file tools); delete it at the end. You start no device. Nothing about Android or diving from memory: a file and a line, or "not sourced". A point of engineering is a finding with the correction you recommend, never a question for Arnaud (decision D20).

${SITUATION}

WHAT THE IMPLEMENTER WAS ASKED TO BUILD:
${SPEC}

If you say "merge", this goes to main and into the package that Arnaud installs next; the two new notification channels are then created on his phone AS THIS ROUND MAKES THEM, and Android never lets the application change them afterwards. Say "do not merge yet" for: a channel created with something the plugin's source does not show (read the Java side yourself: the creation of a channel, the sound, the audio attributes, playSound false; with file and line); the channel "timer-end" changed in any way; anything that could make an end of a timer NOT alert, alert twice, alert at a moment that is no longer the end, alert on a channel other than the one in force, or take a rung alert out of the shade; any input or output on the path of an alert; a sentence of the settings screen that claims what the phone will do, or says a state the application did not read; a refusal still outside the screen at 100% or at the largest text size; a test of an earlier round weakened. Everything else goes under "Should be corrected (later)".

YOUR LENS: (1) letter (b): the plugin's source against what the code asks of it, for each of the three channels; what a phone that already holds "timer-end" keeps. (2) letter (d) by your own probes with a controlled clock through the real wiring, the fake restarted and force-stopped: each kept choice; the read failing, timing out, answering late; alerts far ahead, 12 s and 3 s ahead; a timer stopped and started again in the process before (another moment: it must be set at its new end); a stale alert of a stopped timer (K18: still cancelled at the join); a NEW alert asked after the failed read (the default channel). For each: the calls that reach the phone, what is pending and where, then the end: ONE alert at its moment. (3) letter (c): each state alone and together; what the screen says when the channel does not exist yet; that it reads the channel of the choice IN FORCE. (4) letter (a): the refusal in view on a window of the size of a phone at both text sizes, and the other messages of that screen. (5) every new text in the five ARB files against what the application really read, the draft marks, the keys in tools/content/tests/app_texts_keys_without_block.txt. (6) "GIT_OPTIONAL_LOCKS=0 git diff ${args.main} ${fix.end_commit} -- test integration_test" hunk by hunk: no assertion weakened; every hunk of the whole diff belongs to a letter. (7) Six faults of your own planted in your copy: which test fails for each, or none. (8) What a device must show, and what only his phone can show.

Final report (the field "report", plain text): a sentence of the brief or of the implementer's report that the code or the plugin's source proved false, FIRST; your verdict; tools/check.sh (last lines, exit code, git status before and after); "Must be corrected before the merge"; "Should be corrected (later)"; your probes, case by case; your faults and what caught each; "NOT SOURCED"; "FOR THE DEVICE TESTER"; "Questions for Arnaud": none is expected.

THE IMPLEMENTER'S REPORT:
${fix.report}`

phase('Round')
const fix = await agent(FIX, { label: 'k19:implementer', phase: 'Round', agentType: 'implementer', isolation: 'worktree', schema: FIX_SCHEMA })
if (!fix) return { failures: ['the implementer returned nothing'], fix: null, review: null }
log(`K19: implementer ended at ${fix.end_commit} (check exit ${fix.final_check_exit}, stopped ${fix.stopped}, letter (b) built ${fix.letter_b_built})`)
if (fix.final_check_exit !== 0) return { failures: ['the check of the implementer failed'], fix, review: null }
phase('Review')
const review = await agent(REVIEW(fix), { label: 'k19:reviewer', phase: 'Review', agentType: 'reviewer', isolation: 'worktree', schema: REVIEW_SCHEMA })
return { failures: review ? [] : ['the reviewer returned nothing'], end_commit: fix.end_commit, branch: fix.branch, worktree: fix.worktree, stopped: fix.stopped, letter_b_built: fix.letter_b_built, arb_keys_added: fix.arb_keys_added, verdict: review && review.verdict, fix_report: fix.report, review_report: review && review.report }