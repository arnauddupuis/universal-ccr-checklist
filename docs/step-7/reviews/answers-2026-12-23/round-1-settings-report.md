# Answers of 2026-12-23, round 1: build:settings

Saved by the main session on 2026-12-23 from the result of the run wf_56b4d465-14e, whole. branch: answers-t1-settings. end_commit: 6ca1c05. final_check_exit: 0. stopped: False. arb_keys_added: ['timerAlertChannelSoundOnlyName', 'timerAlertChannelSoundOnlyDescription', 'timerAlertChannelVibrationOnlyName', 'timerAlertChannelVibrationOnlyDescription', 'settingsTimerEndHeader', 'settingsTimerEndText', 'settingsTimerEndBoth', 'settingsTimerEndSoundOnly', 'settingsTimerEndVibrationOnly', 'settingsTimerEndSilencedSound', 'settingsTimerEndSilencedVibration', 'settingsTimerEndSilencedBoth', 'settingsRedoHeader', 'settingsRedoText', 'settingsRedoLabel', 'settingsRedoDefault', 'settingsRedoDefaultNotKnown', 'settingsRedoOff', 'settingsRedoNotKept'].

---

FIRST: WHAT THE CODE OR THE FILES SHOWED AGAINST THE BRIEF, THE MAP OR A RULE
1. tools/content/tests/app_texts_keys_without_block.txt says in its own header: "a later key of app_en.arb gets its block in the round that adds it, never a line here". That contradicts the brief and decision D117 (d): "EVERY ROUND THAT ADDS AN ARB KEY ADDS IT TO THAT FILE". I followed the brief and D117 (d), and I added my 19 keys to the list. I did not touch the header: a check's file is not mine to reword. The main session should make the header match D117 (d).
2. On the schema: the settings of the phone are not in the database. They are kept with the shell's settings (SettingKey in lib/data/settings/settings_store.dart, over shared_preferences). The comment on SettingKey already reserved this place for "what the end of a timer does, the delay of the offer" (decisions D41 (e), D43 (f)). Two keys were added, timer.end and run.redoOfferDelay. Schema version 2 is untouched and version 3 was not needed.
3. Map R18, section 4 says "the run view and database_runs_repository.dart build the offer". In the code, the repository builds the rows of the positive check (RunView.positiveChecks), and the run screen computes the offer from them (redoOfferAt in lib/ui/run/run_screen.dart:319). I built in the repository part, as the brief says.
4. "Find what stands" (D86): the settings screen has a section "Cell age reminders" that ends with the row "Notification settings of Android" (_RemindersSection). It has nothing on the end of a timer. The two new sections come right after it, and nothing was removed.
Every other premise I checked held: timer-end at timer_alerts_wiring.dart:135; high importance, alarm usage, playSound and enableVibration true (plugin_notifications.dart); one group and one summary key per channel (notification_groups.dart:78-86); the GR3 rule read by lib/rules/redo_offer.dart.

FIRST tools/check.sh (on 98d5492, before any edit): exit=0. Last lines: "16:24 +7990 ~1: All tests passed!", coverage step, then the Linux integration tests "03:04 +10: All tests passed!" and "PASS".

tools/check.sh ON MY LAST COMMIT 6ca1c05 (clean tree): exit=0. Last lines: "07:09 +8090 ~1: All tests passed!"; "test report: 264 suites, 1 skipped test(s), 1 allowed"; "coverage: 20043 of 20646 lines = 97.08% (minimum 85%)"; integration tests on the Linux target "02:15 +10: All tests passed!"; "PASS". The machine limits a foreground Bash call to 600 s, so the second run went in the background with "timeout 3000". I changed no file while it ran.

WORKTREE, BRANCH, COMMITS
Worktree: /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_56b4d465-14e-1. Branch: answers-t1-settings, started from 98d5492.
Commits:
- 12a7816 the code of R17 and R18
- afa8d40 tests of the values, the store and the rule
- b7820ef wiring tests
- ab5e2ee repository tests
- 3f4a742 view model and screen tests
- a708232 screen case, and the list of the delays made not dense (fix found by screens_test)
- 1ee13d4 settingsRedoNotKept, and the two documents
- 6ca1c05 each channel takes its sound and vibration from the choice (fix found by a planted fault)
git status --short: empty.

GIT_OPTIONAL_LOCKS=0 git diff --stat 98d5492 HEAD:
 docs/step-7/cell-reminders.md | 6 +-
 docs/step-7/shell-settings.md | 10 +-
 lib/data/repositories/database_runs_repository.dart | 56 +-
 lib/data/settings/redo_offer_setting.dart | 131 +++++
 lib/data/settings/settings_repository.dart | 61 +++
 lib/data/settings/settings_store.dart | 26 +-
 lib/data/settings/timer_end_choice.dart | 114 +++++
 lib/l10n/app_de.arb | 76 +++
 lib/l10n/app_en.arb | 81 +++
 lib/l10n/app_es.arb | 76 +++
 lib/l10n/app_fr.arb | 76 +++
 lib/l10n/app_pl.arb | 76 +++
 lib/platform/notifications/fake_notifications.dart | 77 ++-
 lib/platform/notifications/notification_groups.dart | 20 +-
 lib/platform/notifications/notifications.dart | 103 +++-
 lib/platform/notifications/plugin_notifications.dart | 45 +-
 lib/rules/redo_offer.dart | 28 +
 lib/startup/application_data.dart | 17 +-
 lib/startup/start_up.dart | 10 +
 lib/startup/timer_alerts_wiring.dart | 291 ++++++++++-
 lib/ui/settings/phone_settings_view_model.dart | 172 +++++++
 lib/ui/settings/settings_screen.dart | 260 +++++++++-
 test/data/repositories/runs_repository_redo_setting_test.dart | 123 +++++
 test/data/settings/phone_settings_test.dart | 279 ++++++++++
 test/data/settings/settings_store_test.dart | 3 +
 test/rules/redo_offer_diver_delay_test.dart | 130 +++++
 test/startup/timer_end_choice_wiring_test.dart | 563 +++++++++++++++++++++
 test/ui/screen_cases/all_cases.dart | 1 +
 test/ui/screen_cases/screen_case.dart | 7 +
 test/ui/screen_cases/settings_cases.dart | 135 ++++-
 test/ui/settings/phone_settings_view_model_test.dart | 253 +++++++++
 test/ui/settings/settings_phone_sections_test.dart | 471 +++++++++++++++++
 test/ui/settings/settings_reminders_test.dart | 17 +
 test/ui/settings/settings_screen_test.dart | 12 +
 tools/content/tests/app_texts_keys_without_block.txt | 19 +
 35 files changed, 3756 insertions(+), 69 deletions(-)

(a) R17, THE END OF A TIMER: DONE (12a7816; tests b7820ef, afa8d40, 3f4a742, a708232; fix 6ca1c05).
- The choice is TimerEndChoice, three values and no fourth: soundAndVibration is the default (absent in the store, REQUIREMENTS.md line 92), soundOnly, vibrationOnly. An assert holds that sound or vibration is true. It is kept under settings.timer.end. A word the app does not know, a wrong type, a failure or a timeout reads as the default, with a warning.
- One channel per choice:
  - timer-end, unchanged field for field;
  - timer-end-sound-only: enableVibration false;
  - timer-end-vibration-only: playSound false.
  All three have high importance, alarm usage and the alarm category. The sound and vibration of each come from the choice (6ca1c05).
- The three channels share ONE group, ccr-group:timer-end, and its summary key. They do it through the new field NotificationChannel.groupId, which the payload carries only when it is set, so a payload from before decodes unchanged.
- An alert takes the channel of the choice in force when it is set. scheduleEnd and showNow read it each time: the choice the screen gave in this process, else the kept one.
- A change of the choice (StartedTimerAlerts.followTimerEndChoice, called by the screen after the write) sets every alert this process holds again, under its key and at its moment, on the new channel, with no cancel, so the plugin replaces it. Three cases are left as they are:
  - an alert not more than setAgainAtStartMargin (10 s) from its end keeps its channel, and the join leaves it alone, so the K17b rule (D111 (a)) holds;
  - when exact alarms are refused, the old alert stays on its old channel;
  - an alert this process does not hold is reset by the join at its next request.
- The screen reads the state of the channel in force through a new interface beside Notifications, NotificationChannelStates.channelState. Plugin and Fake implement it; the plugin calls getNotificationChannels, which gives importance, playSound and enableVibration (FlutterLocalNotificationsPlugin.java 23.0.4, lines 2412-2480). The screen says the sound is off when the choice asks for sound and the channel has no sound or an importance below the default ("LOW makes no sound", docs/step-5/research/uiux.md line 1031; k14-research.md line 119). It says the vibration is off when the channel no longer vibrates. It says nothing when the channel cannot be read: before its first alert the channel does not exist (createNotification, lines 276-282). The state is read when the screen opens, after each choice, and at each return to the front.
- No switch for what the screen shows. The section sits after the reminders section, whose row to Android's settings stays.
- Every test of K15 to K18 and of D107 to D112 and D116 is unchanged and passes.
Faults planted in one scratch copy, now deleted:
- F1, both off reachable (vibrationOnly set to sound false and vibration false, assert removed): 4 tests failed.
  - phone_settings_test "three choices and no fourth..." printed "Expected: Set:[(true, true),(true, false),(false, true)]".
  - timer_end_choice_wiring_test "vibrationOnly kept in the settings: the alert is set on timer-end-vibration-only, sound false, vibration true...".
  - "a channel created by a choice keeps what it was created with...".
  - "only the parts a choice asks for..." printed "Expected: TimerEndSilence(soundOff: false, vibrationOff: true) Actual: ...vibrationOff: false".
  - On the first planting only 2 failed: the channel hard-coded its flags. That led to fix 6ca1c05.
- F2, the choice ignored when the alert is set (_readTheChoice removed from scheduleEnd and showNow): 5 wiring tests failed. Among them: "soundOnly kept in the settings ... sound true, vibration false", "vibrationOnly kept ...", "a read of the choice that fails...", "the names of a channel follow the language of the title", "a channel created by a choice keeps what it was created with".
- F5, no reset on a change (the loop of followTimerEndChoice skips every alert): 3 failed. "an alert far from its end is set again under its key ... it rings ONCE", "the join that asks again ... leaves it alone", "two alerts, one far and one near...".

(b) R18, THE OFFER TO REDO THE POSITIVE CHECK: DONE (12a7816; tests afa8d40, ab5e2ee, 3f4a742).
- RedoOfferSetting has three forms:
  - RedoOfferNotSet: absent in the store; the run's own GR3 decides, as before;
  - RedoOfferOff: stored as "off";
  - RedoOfferAfterHours: whole hours from redoOfferSmallestHours = 1 to redoOfferLargestHours = 24. ofHours refuses anything outside. The stored form is digits with no zero in front, and "25" reads as not set, with a warning.
- The 24 is one named constant whose comment cites questions-for-arnaud.md line 41, R18 (a). The 1 hour and the whole hours are commented as a choice of the main session (D117 (b)), not his words.
- It is kept under settings.run.redoOfferDelay. DatabaseRunsRepository has an optional reader (redoOfferSetting) that it calls at each read of a run in progress:
  - nothing set: the rows as today, so a decimal or absent GR3 behaves as today;
  - hours: withDiversDelay (lib/rules/redo_offer.dart; pure, no number in it) puts the diver's delay in hours, with the run's GR3 rule beside it;
  - off: no rows of the positive check, so the offer never appears.
- The screen list holds "Default (6 h)", the GR3 of the file as it applies now (or "Default" when it cannot be read), then 1 h to 24 h, then "Off".
Faults planted:
- F3, a delay above 24 accepted (ofHours allowed 25): 2 failed. phone_settings_test "R18 (a) ... a delay above 24 hours, and one under 1 hour, are never made, nor read back", and "...a delay above 24 hours kept by anything else ... read as nothing set".
- F4, "off" still offering (RedoOfferOff gave the rows): 2 failed. runs_repository_redo_setting_test "R18 ... off, the offer never appears, however long after the last change", and "a run uses the setting as it is when it is opened again".

THE TESTS OF BOTH:
- store and values: test/data/settings/phone_settings_test.dart;
- the pure rule: test/rules/redo_offer_diver_delay_test.dart;
- the real repository at 1 h, 6 h, 24 h, off and nothing set, on the shipped files: test/data/repositories/runs_repository_redo_setting_test.dart;
- the view model: test/ui/settings/phone_settings_view_model_test.dart;
- the screen, every state, at 100% and 200% on a small phone: test/ui/settings/settings_phone_sections_test.dart;
- the wiring through FakeNotifications and the simulated Android side (each choice on its channel, plugin details, payload, a change with alerts pending, one ring per end): test/startup/timer_end_choice_wiring_test.dart;
- a new case in test/ui/screen_cases/settings_cases.dart, so screens_room_test and screens_test try both sections, with the Android line and both "not kept" lines, in 5 languages at 100% and 200%. screens_test found that "Default (6 h)" was cut in height at 200%; fixed in a708232 by making the list not dense.
FIELD-43 is named beside its sentence in the wiring, store, view model and screen tests.

EXISTING TESTS CORRECTED, wrong lines only, no assertion weakened:
1. test/data/settings/settings_store_test.dart: two lines added to the pinned map of storage names, for the two new keys.
2. test/ui/settings/settings_screen_test.dart, _readFromTheTheme: 9 expected lines added at the end. The reading order now goes on into the two new sections.
3. test/ui/settings/settings_reminders_test.dart: the labels after the reminders heading are extended with the same sections (a new helper, _readAfterTheReminders). The check still runs to the end of the screen.
4. test/ui/screen_cases/screen_case.dart and all_cases.dart: one optional field, timerAlerts, passed to startApp. No assertion changed.

ARB KEYS ADDED (5 files, each after the last key of its prefix, draft mark, the review note in de/es/pl; all 19 added to app_texts_keys_without_block.txt). English text, then the source of its words:
- timerAlertChannelSoundOnlyName "Timer alerts, sound only" (R17; uiux R6.15)
- timerAlertChannelSoundOnlyDescription "The alerts at the end of the timer of a checklist step, when the settings of the application ask for the sound only." (L92, R17)
- timerAlertChannelVibrationOnlyName "Timer alerts, vibration only" (R17)
- timerAlertChannelVibrationOnlyDescription "...ask for the vibration only." (L92, R17)
- settingsTimerEndHeader "End of a timer" (L92)
- settingsTimerEndText "What the application asks the phone to do at the end of a timer. The sound and the vibration cannot both be turned off." (L92, R17)
- settingsTimerEndBoth "Sound and vibration" (L92)
- settingsTimerEndSoundOnly "Sound only" (R17)
- settingsTimerEndVibrationOnly "Vibration only" (R17)
- settingsTimerEndSilencedSound "The settings of Android have turned off the sound of these alerts. It is changed in the notification settings of Android." (D117 (b); plugin source; uiux 1031)
- settingsTimerEndSilencedVibration, the same for "the vibration"
- settingsTimerEndSilencedBoth, the same for "the sound and the vibration"
- settingsRedoHeader "Offer to redo the positive check" (L169)
- settingsRedoText "A checklist in progress that is opened again after this delay with no change offers to redo the positive check." (L169, P29)
- settingsRedoLabel "Delay" (R18)
- settingsRedoDefault "Default ({delay})" (L169, GR3)
- settingsRedoDefaultNotKnown "Default"
- settingsRedoOff "Off: the offer never appears" (R18 (b))
- settingsRedoNotKept "This delay could not be kept: the checklists still use the one kept before." (engineering: the runs read what is kept)

NOT SOURCED:
- what Android does with a channel of the alarm category that has no sound (does it still vibrate) or no vibration (does it still sound);
- what a channel below the default importance does with its vibration;
- whether a channel of importance "none" is shown at all;
- what Android 16's screen of a channel lets the diver switch;
- that Android groups notifications of three channels under one group key. I read it only from the form of the key it groups by, "<user>|<pkg>|g:<key>" with no channel in it (k14-research.md, "What the sources say", 1).

FOR THE DEVICE TESTER (a package that carries this round must show these):
1. Each choice set in the settings, then a timer run to its end, locked and in the background:
   - "Sound and vibration": as today, on timer-end;
   - "Sound only": sounds and does not vibrate;
   - "Vibration only": vibrates and does not sound (only on Arnaud's phone: the cloud device has no vibrator, trip-release-package-13.md).
   Record the channel id in the dumps.
2. Ends on two different channels left in the shade: they sit in the one group ccr-group:timer-end with one summary, no automatic group, no SILENT flag.
3. An alert pending 1 min ahead, then the choice changed: it rings ONCE, at its moment, on the new channel.
4. A choice changed less than 10 s before an end: the alert rings on time, on the old channel.
5. A phone that had package e231f67, updated: timer-end is unchanged.
6. In Android's settings, the sound or the vibration of the channel in force turned off, then back to the app: the settings screen shows the line; turned on again, then back: the line goes.
7. The offer at a delay set to 1 h, with nothing set (6 h), and with "Off".

DECISIONS TAKEN:
- Settings kept in shared_preferences, not the database.
- New interface TimerEndChoiceFollower, placed in lib/data/settings so that lib/startup does not import a screen file (D116 S5). The screen reaches it as `case final TimerEndChoiceFollower` on the provided TimerAlerts, the StaleTimerAlerts pattern.
- NotificationChannelStates is a separate interface, so the 4 existing test doubles of Notifications are untouched.
- A changed choice resets held alerts with no cancel, keeps alerts near their end on their channel, and never loses an alert.
- A choice the screen gave wins for the process, even when it could not be kept.
- Off = no rows of the positive check in the run view.
- The diver's delay stands in for GR3 when the file has GR3 in any form; a file with no GR3 at all gives no offer, as today. Another reading of the brief's sentence is possible (a decimal GR3 gives no offer even with a delay set); the shipped GR3 is 6 h, so the two readings differ only for an invented file.
- The default entry is named with the current GR3.
- The list is a dropdown, not dense.
- The paragraph comes before the three choices.
- The not-kept line of a delay uses the new key settingsRedoNotKept, because "Applied now" would not be true for runs.

WHAT I DID NOT DO / CHANGES NEEDED ELSEWHERE:
- I edited two files outside my list, both unlisted as anyone's:
  - lib/startup/start_up.dart: one SettingsRepository whose two readers go to DatabaseApplicationData and StartedTimerAlerts;
  - lib/startup/application_data.dart: an optional redoOfferSetting passed to DatabaseRunsRepository.
  Without them the settings could not reach the runs or the alerts.
- run_view.dart is a seam and I did not touch it. The comment on positiveChecks should gain: "with the delay the diver set, when set; empty when the diver turned the offer off".
- I did not write: the content sheets, REQUIREMENTS.md, decisions.md (D86 (d), D91 (h)), gates.md (the device case of M6), or the header of app_texts_keys_without_block.txt (point 1 at the top).
- No device was started and no Android build was run.
- Not built: D112 (c), R16.

QUESTIONS FOR ARNAUD: none.
