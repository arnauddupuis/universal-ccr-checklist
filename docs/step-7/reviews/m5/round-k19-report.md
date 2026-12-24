# Round K19: report of the implementer

Saved by the main session on 2026-12-23 from the result of the run wf_ffb42d0c-e62, whole. Branch trip-k19, 1969b0f..48f6fb0, check exit 0; letter (b) built: False; ARB keys added: settingsTimerEndSoundGiven, settingsTimerEndImportanceLowered.

---

Round K19 is done for (a), (c) and (d). (b) cannot be built through the plugin as it is, so I built nothing there; the facts and the options are below. The full check exits 0 on my last commit, 48f6fb0, and the tree is clean.

FIRST: A SENTENCE OF THE BRIEF THAT THE CODE PROVED FALSE
1. Letter (d) says "when the one read of the kept choice FAILS or TIMES OUT ... the failure is logged once, as today". This assumes the timer alerts see a failure. In the code they never did.
   - lib/startup/start_up.dart line 200 gave the alerts `phoneSettings.timerEndChoice`.
   - That method (lib/data/settings/settings_repository.dart lines 201-209) turns a failure or a timeout into the VALUE soundAndVibration and logs it itself.
   - So the wiring's onError branch never ran in the application. The alerts took the failure for an ANSWER and moved every adopted alert to timer-end.
   - Building what the letter asks needed one line outside my listed files: lib/startup/start_up.dart now passes `phoneSettings.keptTimerEndChoice`, which already existed and returns null on a failure, a timeout or an unknown word. The failure is still logged once, by the settings.
   - start_up.dart is none of the shared files of the plan. A source test now holds that line (see fault 8).
2. The other sentences I built on were verified true in the code or the plugin's source:
   - the vibration-only channel has no audio attributes;
   - the settings screen read only the half of the channel the choice asks for;
   - the plugin lets the application read the importance, the sound and the vibration of a channel;
   - the refusal is drawn below the button.

TOOLS/CHECK.SH
- First run, on 1969b0f before any edit: the unit tests ended "06:38 +8395 ~1: All tests passed!" and "test report: 272 suites, 1 skipped test(s), 1 allowed"; coverage 97.12%; the integration tests "02:48 +10: All tests passed!"; then "PASS" and "exit 0".
  - Rule broken: about 27 seconds into its test step I wrote an addition to lib/ui/cells/cell_parts.dart (a new class used nowhere yet). I put the file back about a minute later and changed nothing more until the check ended. Format and analysis had already run on the original files.
- Last run, on 48f6fb0 with a clean tree: "06:31 +8472 ~1: All tests passed!", "test report: 275 suites, 1 skipped test(s), 1 allowed", coverage "20317 of 20921 lines = 97.11%", integration "02:07 +10: All tests passed!", then "PASS" and "exit 0". It ran with TMPDIR pointed at my scratch folder.
- Also under /tmp: the first check (started as the brief worded it) and one manual run of the content tests wrote their own temporary folders there, before I set TMPDIR. Run again with TMPDIR: "Ran 477 tests ... OK".
- Other test commands, each run with `timeout 600 flutter test`:
  - test/ui/cells/refusal_in_view_test.dart: "+28: All tests passed!"
  - test/ui/cells and test/ui/units: "+314: All tests passed!"
  - test/ui/settings, test/startup/timer_end_choice_wiring_test.dart, test/data/settings, test/l10n: "+248: All tests passed!"
  - test/startup, test/ui/settings, test/ui/run/run_join_alert_left_test.dart: "+364: All tests passed!"
  - test/startup/timer_end_choice_failed_read_test.dart: "+35: All tests passed!"

WORKTREE, BRANCH, COMMITS
- Worktree: /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_ffb42d0c-e62-1, branch trip-k19, started from 1969b0f.
- Commits: f885e0f (a); d89c1a4 (b), comments and document only; 09e21a1 (c); 4d68eab (d); 48f6fb0 (d), the source test.
- `git status --short`: empty.

GIT_OPTIONAL_LOCKS=0 git diff --stat 1969b0f HEAD
 docs/step-7/cell-reminders.md                      |   5 +-
 docs/step-7/shell-settings.md                      |   4 +-
 lib/data/settings/timer_end_choice.dart            |  50 ++-
 lib/l10n/app_de.arb                                |   8 +
 lib/l10n/app_en.arb                                |   8 +
 lib/l10n/app_es.arb                                |   8 +
 lib/l10n/app_fr.arb                                |   8 +
 lib/l10n/app_pl.arb                                |   8 +
 .../notifications/plugin_notifications.dart        |  11 +-
 lib/startup/start_up.dart                          |   4 +-
 lib/startup/timer_alerts_wiring.dart               | 117 ++++--
 lib/ui/cells/cell_form_screen.dart                 |   2 +-
 lib/ui/cells/cell_parts.dart                       |  59 +++
 lib/ui/cells/cell_screen.dart                      |   7 +-
 lib/ui/cells/change_cell_screen.dart               |   2 +-
 lib/ui/cells/remove_cell_screen.dart               |   2 +-
 lib/ui/settings/settings_screen.dart               |  28 +-
 .../startup/timer_end_choice_failed_read_test.dart | 453 +++++++++++++++++++++
 test/startup/timer_end_choice_wiring_test.dart     |  24 +-
 test/ui/cells/refusal_in_view_test.dart            | 313 ++++++++++++++
 .../ui/settings/settings_android_changes_test.dart | 271 ++++++++++++
 test/ui/settings/settings_phone_sections_test.dart |   6 +-
 .../content/tests/app_texts_keys_without_block.txt |   2 +
 23 files changed, 1337 insertions(+), 63 deletions(-)

(A) THE REFUSAL IS SEEN: DONE (f885e0f)
- How the other screens do it: the unit, levels and run screens bring a part into view with `Scrollable.ensureVisible` after a frame (lib/ui/units/unit_screen.dart:636, lib/ui/levels/levels_screen.dart:103, lib/ui/run/run_screen.dart:622 and 772), at once, with no animation.
- What I built: `SeenOutcomeNotice` in lib/ui/cells/cell_parts.dart. It wraps the shared `OutcomeNotice`, and each time a new sentence appears it brings the box into view after the frame, scrolling only as far as its bottom needs (keepVisibleAtEnd).
- A screen reader already heard these outcomes before this round: `OutcomeNotice` is a live region (lib/ui/units/units_parts.dart:353-354), as for the other refusals. The test now checks that too.
- No wording changed.
- Which outcomes were affected: all five of the screens of the cells are drawn below their button, and none was brought into view before. Each was seen only when the list happened to be short enough. Now all are:
  - on the screen of a cell: the deletion (refused, or failed) and the put-back;
  - the removal (and the correction of a removal date);
  - the change of a cell;
  - the form of a cell (new or corrected).
- Test: test/ui/cells/refusal_in_view_test.dart, 28 cases, on 360x640 (the size of the screen tests) and 412x915 (the phone of the device runs), at 100% and 200%, in Roboto (loadRoboto of test/ui/screens_room_test.dart).
  - Each case puts the button at the very bottom of the visible list, confirms, and checks that the box is whole inside the visible list and announced (label plus isLiveRegion).
  - The deletion cases require the button at the bottom at every size. At 100%, the other screens' lists can be shorter than the phone, so there the button only goes as low as the list allows.

(B) THE VIBRATION-ONLY CHANNEL WITH THE ALARM USAGE: NOT BUILT. It cannot be done through the plugin as it is.
Facts, flutter_local_notifications 23.0.4, FlutterLocalNotificationsPlugin.java:
- `setupNotificationChannel`, lines 1382-1437: `if (playSound)` builds `AudioAttributes` with `audioAttributesUsage` (default USAGE_NOTIFICATION) and calls `setSound(uri, audioAttributes)`, the uri coming from `retrieveSoundResourceUri` (lines 1439-1454: the default notification sound, a raw resource, or a Uri) (lines 1394-1404). Otherwise it calls `setSound(null, null)` (lines 1405-1406).
- Nothing else in the plugin sets audio attributes. The notification side only calls `builder.setSound(uri)` or `setSound(null)` (lines 1054-1066).
- Why the device run read no attributes: our vibration-only channel passes playSound false (lib/platform/notifications/plugin_notifications.dart, the alarm branch). docs/step-7/k14-research.md line 147 says the same: the usage reaches the channel only through `setSound(uri, audioAttributes)` at lines 1395-1406.
- So a channel with NO sound and USAGE_ALARM cannot be created through the plugin as it is.
- Reading back (`getMappedNotificationChannel`, lines 2478-2483): the plugin reports a null audio attributes as USAGE_NOTIFICATION.
What the three channels are created with now (unchanged): `timer-end`, `timer-end-sound-only` and `timer-end-vibration-only`.
| Channel | Importance | Sound | Vibration | Usage |
|---|---|---|---|---|
| `timer-end` | high | yes | yes | ALARM |
| `timer-end-sound-only` | high | yes | no | ALARM |
| `timer-end-vibration-only` | high | none | yes | no audio attributes; the device read its vibration as usage NOTIFICATION |
What I did for (b):
- The ids stay. The comment in lib/startup/timer_alerts_wiring.dart gives the reason: no package given to a diver held them (e231f67 has only timer-end; 4ee1902 ran on cloud devices only).
- docs/step-7/cell-reminders.md, section 7, now says: from the first package given to a diver with these channels, a change of what a channel is created with needs a NEW id; timer-end is never changed.
- The comment in plugin_notifications.dart now states the plugin facts.
Options for the main session, with their cost:
1. Leave it as it is. No cost now. What usage NOTIFICATION means for that vibration on his phone (silent mode, Do Not Disturb, strength) is NOT SOURCED: only his phone can show it.
2. playSound true with a SILENT raw audio file and USAGE_ALARM. This is possible through the plugin, but the channel would then "have a sound":
   - Android's screens would show one;
   - the settings screen's reading of the sound would have to change;
   - what Android does with that sound (audio focus, Do Not Disturb) is NOT SOURCED;
   - it needs a new asset and a device run.
3. Create the channel from native code in android/app, outside the plugin. What Android does with `setSound(null, attributes)` is NOT SOURCED. It means native code that the simulated side does not test, plus a device run.
4. Patch or fork the plugin: excluded by the brief; a maintenance cost.
Whichever is chosen must come before the first package with this channel is given to him.

(C) THE SETTINGS SCREEN SAYS EVERY STATE: DONE (09e21a1)
- What the plugin gives, from `getMappedNotificationChannel` (FlutterLocalNotificationsPlugin.java 23.0.4):
  - the importance (line 2439);
  - the sound (`playSound` false when there is no sound, lines 2440-2445);
  - the vibration (`shouldVibrate()`, line 2474).
- The fake already gives exactly these three, so I did not grow it.
- `TimerEndSilence` (lib/data/settings/timer_end_choice.dart) gains `soundGiven` and `importanceLowered`. `StartedTimerAlerts.silenceIn` sets:
  - soundGiven: the choice asks for no sound, the channel has one, and its importance is the default or above (below the default Android plays no sound: uiux.md line 1031, k14-research.md line 119);
  - importanceLowered: the importance is below the one the channel is created with, high (F6.29: HIGH "Makes a sound and appears on screen").
- The screen shows one sentence per true state in the same grey box, one under the other: sound off, vibration off, or both (one sentence, as before); then the sound given; then the importance lowered.
- New test: test/ui/settings/settings_android_changes_test.dart, through the real StartedTimerAlerts over the fake, at 100% and 200%:
  - each state alone, and two together (the device state: sound given plus importance lowered; vibration off plus importance lowered);
  - the line goes when the channel is set back;
  - unit cases of silenceIn.
- Existing test lines corrected, assertions not weakened:
  - test/startup/timer_end_choice_wiring_test.dart: the states at importance low, default and min (two in each of two tests) now also expect `importanceLowered: true`, because those states do lower the importance below high.
  - test/ui/settings/settings_phone_sections_test.dart: the importance-low case now expects the "both" sentence plus the lowered sentence, and its case name says so.
ARB KEYS ADDED, drafts in the five files with their draft marks, each also listed in tools/content/tests/app_texts_keys_without_block.txt:
- settingsTimerEndSoundGiven: "The settings of Android have given a sound to these alerts, which were chosen as vibration only. It is changed in the notification settings of Android."
- settingsTimerEndImportanceLowered: "The settings of Android have lowered the importance of these alerts below the level at which Android shows them over the screen. It is changed in the notification settings of Android."

(D) A READ THAT FAILS NO LONGER MOVES AN ADOPTED ALERT: DONE (4d68eab, 48f6fb0)
- What changed in timer_alerts_wiring.dart:
  - The reader is now `Future<TimerEndChoice?>`, and a null or a throw counts as a FAILED read.
  - On a failure, the default stays in force for NEW alerts and nothing is moved. `_followTheChoiceKnown` is no longer called.
  - A new guard, `_keptChannelsStay`, keeps the join leaving an adopted alert on its kept channel while the choice is not known, and, after a failure, for the whole process until the screen gives a choice.
  - When the read answers, the code path is the same as before. `timerEndInForce` still says soundAndVibration after a failure, as before.
- New test: test/startup/timer_end_choice_failed_read_test.dart, 35 tests, through the real wiring with SettingsRepository.keptTimerEndChoice. The cases cover:
  - kept vibrationOnly and soundOnly;
  - swipe and force-stop;
  - a read that fails and one that times out;
  - the alert far ahead (3 min) and 12 s ahead.
  What they hold:
  - no cancel and no schedule reach the phone at the join, when the read ends, or at a later join;
  - one warning;
  - the alert rings once on its kept channel;
  - a NEW alert goes on timer-end;
  - a later choice on the screen moves the adopted alert with no cancel.
- The two guards of S2 each get a test.
- The source test of start_up.dart (48f6fb0).
- Every K14-K18 and settings-track test passes unchanged; the only corrected lines are those listed under (c).

FAULTS PLANTED, in one scratch copy (deleted at the end)
1. The outcome never brought into view: 25 of 28 refusal_in_view cases failed, for example "the box Rect.fromLTRB(0.0, 876.0, 412.0, 958.0) is not inside the visible list" (412x915: the device finding). The 3 cases that passed are the short lists at 412x915 100% (put back, removal, new cell).
2. The vibration-only channel without the alarm usage: not planted, because (b) was not built.
3. The sound given not said: 4 cases of settings_android_changes_test failed (the sound given alone, and the device state, at 100% and 200%).
4. The lowered importance not said: 6 cases of settings_android_changes_test failed, plus the corrected case of settings_phone_sections_test.
5. The failed read treated as the default and followed: 32 tests of timer_end_choice_failed_read_test failed, for example "Expected: empty  Actual: ['cancel 2000100001', 'scheduleExact 2000100001']".
6. The exemption applied also once the choice is known (S2, F1): the S2 "once the choice is KNOWN" test failed ("Expected: ['cancel 2000100001', 'scheduleExact 2000100001'] Actual: []").
7. The id check of the exemption removed (S2, F4): the S2 "same channel id named in another language" test failed (same message).
8. start_up.dart given timerEndChoice again: no test caught it at first (1064 tests passed). I then added the source test, which fails with "Expected: an object with length of <1> Actual: _AllMatchesIterable:[]".

NOT SOURCED
- What usage NOTIFICATION means for the vibration of timer-end-vibration-only on his phone.
- What Android does with a channel of the alarm category that has no sound, or no vibration.
- The vibration of a channel below the default importance.
- Whether a channel of importance "none" is shown.
- Whether his phone's own channel screen also gives importance 3 and a sound after "Silent" then "Default".
- What a TalkBack live region off the screen does: now moot, the box is brought into view.

FOR THE DEVICE TESTER
1. The refusal in view: a cell that a recorded checklist points to, then "Delete the cell", then confirm. The refusal must appear in view above the navigation bar with no scroll, at 100% and at the largest font. The same for a refused removal, change and save.
2. On a FRESH install, post one alert on each choice, then run `dumpsys notification` for the three channels. Expected: the same as package 18, because nothing about their creation changed (the vibration-only channel still has `mAudioAttributes=null`).
3. The settings screen with each choice in force:
   - "Silent" then "Default" on the vibration-only channel: the sound-given line and the lowered-importance line;
   - the same on the sound-only channel: the lowered line only;
   - Silent alone: the sound line (or the vibration line) plus the lowered line;
   - set back to the original: no line.
4. A failed read cannot be forced without root.
5. Only his phone can show:
   - the vibration line and the "both" line (the cloud device has no vibrator);
   - what the NOTIFICATION usage changes for vibration only;
   - his phone's own result for case 3.

DECISIONS TAKEN
- (a) on all four screens of the cells; keepVisibleAtEnd so the button stays in view when there is room; no animation; the tests in Roboto.
- (c) the sound given counts only at the default importance or above; lowered means below high (the importance of creation); one grey box with one sentence per line, "both" kept as one sentence; the wording of the two drafts.
- (d) an unknown kept word counts as a failed read (keptTimerEndChoice is null for it too); after a failure, `timerEndInForce` still says soundAndVibration (the settings screen is unchanged); the source test pins the start-up line.

WHAT I DID NOT DO
- Built nothing for (b), and did not patch the plugin.
- Did not add a state for "Android gave a vibration to sound only" (not asked).
- After a failed read, the settings screen still shows "Sound and vibration" while an adopted alert stays on its kept channel (as before this round).
- No device, no Android build.
- Shared files: one line of lib/startup/start_up.dart, explained in point 1 at the top.

QUESTIONS FOR ARNAUD
- None.
