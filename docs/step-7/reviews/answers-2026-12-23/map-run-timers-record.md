<!-- Saved by the main session on 2026-12-23 from the result of a read-only mapper of the run wf_d48481fa-6e6, whole. It is a map, not a decision: the check of its readings is check-of-the-readings.md, and decision D117 says what is built from it. -->

# Map of Arnaud's answers of 2026-12-23: the run, the timers, the record

Read-only. No file changed, no scratch folder created. The advisor tool was not called (docs/HANDOFF.md, lines 37 and 146). Checked on `main` at `35a9914`. No flutter command and no `tools/check.sh` were run; only `python3 -I tools/gate.py M5|M6|M7`, which writes nothing.

Gates today: M5 has 1 requirement not proven (CHK-32), M6 has 1 (FIELD-43), M7 has 1 (CHK-47). `tools/gates-done.txt` holds M0, M2, M3, M4.

Line numbers of the questions are those of `docs/step-7/questions-for-arnaud.md`. All ten answers are in `git diff ac7e9c8 3043f2b`.

---

## R15. "Keep going" after a long absence, and the time held

**1. The question (line 27).** "When a timer is left running, the application is left for a long time, and "keep going" is chosen on the way back, the whole time since the start is recorded as the time held. Is that the time a test was really held?"

**2. His words (line 29).** "Yes it is " (with a space at the end).

**3. Verdict: SETTLES.**
- Narrowest true reading: in that one case (timer left running, application left for a long time, "keep going" chosen on the way back), the whole time since the start, as recorded today, is "the time a test was really held".
- Not covered:
  - whether "keep going" should still be offered after a long absence (not asked);
  - what is recorded when "keep going" is not chosen (the duration: decision D61 (h), decisions.md line 69);
  - the case where the application was killed while keeping going (the record keeps the duration: `test/timers/settle_test.dart`, lines 86 to 99).

**4. What stands today.**
- REQUIREMENTS.md line 92: "The time a test was really held is recorded." (FIELD-45, milestone M6, proven.)
- Decision D65 (o) (decisions.md line 73) filed the point and decided nothing. His answer AGREES with what the code does.
- The review that raised it: `docs/step-7/reviews/m5/wave-2-review-p.md`, line 111.
- Code, `lib/rules/timer_model.dart`:
  - `timerPhase` (line 308): with the choice held and a time held equal to the duration, the timer reads as keeping going, counted from the start;
  - `chooseKeepGoing` (line 374): allowed once the end is reached, written or not;
  - `stopTimer` (line 424): a stop while keeping going records the time since the start.
- Tests that hold it, in pieces:
  - `test/timers/keep_going_test.dart`, lines 57 to 94: chosen 2 s after the end, before the end is written; a stop and the closing record the time since the start;
  - `test/timers/settle_test.dart`, lines 86 to 99: an end already written, then kept going, reads as the time since the start;
  - the same file, lines 165 to 200: the closing of such a timer records the time since the start.
- No single test runs the whole case of the question (end written while away, "keep going" chosen long after, then a stop).

**5. What changes: NOTHING in the application; it already does this.**
- (a) REQUIREMENTS.md: nothing needed. If the main session wants the case written at line 92, a sentence from the question and his yes: "When a timer is left running, the application is left for a long time and "keep going" is chosen on the way back, the whole time since the start is the time held."
- (b) Sheets: none.
- (c) Documents: decisions.md closes D65 (o), first half.
- (d) Code: none.
- (e) Tests, recommended: one row in the table of `test/timers/keep_going_test.dart` that runs the whole case and names R15, so the reviewer of the gate of M6 finds it by name.
- (f) It closes the point "with R15" of the gate review of M6. FIELD-45 is already proven.

**6. Size: small** (one test). Same file as nobody else.

---

## R16. An abort before any reading, and the age of a cell

**1. The question (line 31).** "A checklist aborted before any reading is typed records no warning for the age of a cell, though the screen showed that warning at the first row of the readings. Should the record of such an abort carry it?"

**2. His words (line 33).** "Yes it should carry it"

**3. Verdict: SETTLES.**
- Narrowest true reading: the record of a checklist aborted before any reading is typed carries the warning for the age of a cell that the screen showed.
- Not covered:
  - an abort after some readings, for the cells that have none yet;
  - the two infos of a missing date and the info of the month before a limit, which the same judgement gives and the same row shows;
  - a unit whose list has no row that shows the age;
  - whether the closing stores the dates of its cells (decision D68 (c)).

**4. What stands today.**
- Which warning: the age of a cell. Row R10 of the Sidewinder, "Check age of sensors", value V5 "cell age from installation, months, filled by the application, per cell" (`docs/content/sidewinder.md`, lines 311 to 329).
- The rule that leaves it out of the record:
  - rules.md, R7, line 718: "For each cell that a value of the run is about";
  - rules.md, 2.4.1, line 215: "A warning about a cell always has a value: the rules judge only the cells that a value of the run points to (decision A)";
  - decision D38 (A), decisions.md line 46.
- Nothing is stored for V5, so before any reading no value points to a cell (`lib/data/repositories/run_view.dart`, lines 921 to 928 and 957 to 958).
- Code: `lib/rules/judge_run.dart`, `_judgeCells`, line 1198, loops on the first value of each cell only.
- Recorded where: the table `recorded_warnings` (`lib/data/db/schema.drift`, lines 361 to 391). It has no column for a cell: the cell is known only through `answer_value_id`.
- An abort records its warnings as a completion does (rules.md, 2.8, lines 350 to 353).
- Decision D65 (o) filed the point "with the gate of M7" and decided nothing. Review: `docs/step-7/reviews/m5/wave-2-review-r-judgement.md`, line 100.
- His answer OVERRULES present behaviour, and decision A of D38 on this point.
- Gate of M7: no requirement number is held by R16 (CHK-47 is held by the question after Q15). It is a point that the reviewer of that gate must find settled.

**5. What changes.**
- (a) REQUIREMENTS.md, line 173 (the abort). Proposed sentence, waiting for his yes: "A checklist aborted before any reading is typed still records the warning for the age of a cell that the screen showed."
- (b) Sheets: none.
- (c) Documents:
  - rules.md: R7 "The rule", 2.4.1, and new rows in the table of R7;
  - `docs/step-7/database.md` if what a closing stores changes;
  - decisions.md closes D65 (o), second half.
- (d) Code, two ways (see "For the main session to decide"):
  - without a schema version: `lib/rules/run_input.dart`, `lib/rules/judge_run.dart`, `lib/data/repositories/run_closer.dart` (`judgementInputOf`, line 215), the closing transaction of the layer, `lib/data/repositories/database_runs_repository.dart` for the record;
  - with schema version 3: also `lib/data/db/schema.drift`, the migration, the kept files, the hash.
- (e) Tests:
  - `test/rules/r07_cell_age_test.dart` (new rows);
  - `test/data/repositories/run_closer_test.dart` and `closing_record_test.dart`: a run aborted with no reading, on the real Sidewinder file, records the age warning; the hash is verified after reopening;
  - a test of the record screen that shows it.
- (f) It settles the second point of D65 (o) for the gate review of M7.

**6. Size: medium** without a schema version; **large** with schema version 3.
Same files as: R18 (`database_runs_repository.dart`), R2 and R14 (the closing and the cells of a past checklist; another map), F9 and F19 (rules.md).

---

## R17. What "can be modified" covers at the end of a timer

**1. The question (line 35).** "Which of the three can a diver turn off: the sound, the vibration, both, also what the screen shows? And is it enough that the application's settings open the settings of Android for its timer alerts, where the sound and the vibration are changed, or do you want switches inside the application?"

**2. His words (line 37).** "either the sound or the vibrations, both cannot be OFF at the same time (but they can be ON at the same time)."

**3. Verdict: PARTLY.**
- Answered: the first half, for the sound and the vibration. The diver may turn off the sound, or the vibration; never both; both may be on.
- Not answered by his words:
  - "also what the screen shows?": he names two of the three and says nothing of the screen;
  - the whole second half (Android's settings, or switches inside the application).
- Narrowest true reading: the diver can turn off either the sound or the vibration at the end of a timer, never both at once.
- Must not be built on: a switch for what the screen shows; any word of his on where the switches live.
- Neither open part needs a question for him:
  - the screen: line 92 already says "the application shows it"; no switch is built for it, and the proposed sentence shows him that;
  - the second half is engineering, and his own rule decides it (below).

**Can "both cannot be OFF" be held through Android's settings alone? No.**
- The application cannot change the sound or the vibration of a channel once it exists:
  - `docs/step-5/research/uiux.md`, line 1031 (R6.15): "it is fixed at creation and the app cannot change it afterwards";
  - the plugin, `flutter_local_notifications-23.0.4/lib/src/platform_specifics/android/notification_details.dart`, lines 204 to 207 and 220 to 225: "tied to the specified channel and cannot be changed after the channel has been created for the first time";
  - `lib/platform/notifications/notifications.dart`, lines 147 to 151.
- The user can always change a channel in Android: `docs/step-7/k14-research.md`, line 119 ("the user can always customize the channel's importance level").
- So a rule between two switches of Android cannot be enforced by the application. Only a choice inside the application can hold it.
- Even then, Android's own settings stay open to the diver and can still silence the channel. The application cannot prevent it. It could read it: the plugin reports the importance, the sound and the vibration of each channel (`FlutterLocalNotificationsPlugin.java`, lines 2431 to 2480, `enableVibration` at 2474). Nothing in `lib/` calls it today.
- Not sourced:
  - what Android 16's channel screen lets a user switch (sound and vibration separately): no device report shows that screen;
  - whether a channel created with no sound still vibrates, and one with no vibration still sounds, with the alarm usage;
  - what the plugin's "Update" action (same Java file, lines 510 to 529) changes on an existing channel.

**4. What stands today.**
- REQUIREMENTS.md line 92: "End of a timer: the application shows it, vibrates and plays a sound; this behaviour can be modified in the settings."
- FIELD-43 (`docs/step-5/requirements-coverage.md`, line 211): NOT PROVEN, the one open requirement of M6.
- Decision D86 (d) (decisions.md line 94): the settings wait for this answer; "the map of M6 read three switches, the new map two; narrowing his sentence is his to say".
  - `docs/step-7/reviews/m5/map-m6.md`, line 183: three switches. His answer OVERRULES it.
  - `docs/step-7/reviews/m5/after-trip-map.md`, lines 79 to 83: two switches, "silent when both switches are off". His answer AGREES on the two, OVERRULES "both off".
- Decision D61 (h) (line 69): one channel, fixed before the first install on his phone.
- The channel: `timer-end` (`lib/startup/timer_alerts_wiring.dart`, line 135); high importance, alarm usage, sound and vibration on (`lib/platform/notifications/plugin_notifications.dart`, lines 339 to 372; `docs/step-7/cell-reminders.md`, line 192).
- One group and one summary key per channel id: `lib/platform/notifications/notification_groups.dart`, lines 78 to 84; cell-reminders.md, lines 199 to 200.
- Settings: no key is reserved (`lib/data/settings/settings_store.dart`, lines 15 to 19). The settings screen only opens Android's notification settings of the application (`lib/ui/settings/settings_screen.dart`, lines 655 to 677; the plugin opens the application's page, not a channel's: Java lines 2540 to 2551).
- A fact he gave on 2026-12-11 (decision D114, line 122): the alert makes "sound in an emulator, vibration on my phone", "depending on the setting" of each device.

**5. What changes.**
- (a) REQUIREMENTS.md line 92. Proposed sentence, waiting for his yes: "End of a timer: the application shows it, vibrates and plays a sound. In the settings the diver can turn off either the sound or the vibration; both cannot be off at the same time (both can be on)."
- (b) Sheets: the new texts of the setting and the names of the new channels go to `docs/content/app-texts.md` through the wave of the texts (decision D115 (c), point 8).
- (c) Documents: cell-reminders.md section 7 ("The channel") and section 8 (the groups); gates.md, line of M6 (a device case per choice); decisions.md closes D86 (d).
- (d) Code:
  - `lib/data/settings/settings_store.dart` and the settings repository: one key with three values (sound and vibration; sound only; vibration only), so "both off" cannot be stored;
  - `lib/ui/settings/settings_screen.dart`, `settings_view_model.dart`: one choice among three;
  - `lib/platform/notifications/notifications.dart`, `plugin_notifications.dart`, `fake_notifications.dart`: one channel per choice, since a channel is fixed at creation; `timer-end` stays the channel of "both on", so his phone keeps what it has;
  - `lib/platform/notifications/notification_groups.dart`: the timers keep one group whatever the channel;
  - `lib/startup/timer_alerts_wiring.dart`: reads the choice at each schedule, and schedules a pending alert again when the choice changes;
  - the five ARB files.
- (e) Tests: `test/platform/notifications/notifications_test.dart`, `notification_groups_test.dart`, `test/startup/timer_alerts_wiring_test.dart`, the tests of the settings screen and store; a device case in `integration_test/timer_background_test.dart`. The cloud device has no vibrator (`docs/step-7/trip-release-package-13.md`, line 3): the vibration-only choice can only be proven on his phone.
- (f) It proves FIELD-43, the last open requirement of M6.

**6. Size: medium**, plus a device run and a check on his phone.
Same files as: R18 (the settings store, screen and view model, the ARB files), the wave of the texts (ARB files, `app-texts.md`), any round on the timer alerts (D112 (c)).

---

## R18. The delay of the offer to redo the positive check, as a setting

**1. The question (line 39).** "(a) Is there a largest delay that a diver may set? (b) May he turn the offer off altogether?"

**2. His words (line 41).** "a) Yes (up to 24h). b) Yes (it's his/her responsibility)"

**3. Verdict: SETTLES.**
- Narrowest true reading: (a) there is a largest delay a diver may set, and it is 24 hours; (b) the diver may turn the offer off altogether.
- "up to 24h" bounds the top of the delay only.
- Not covered: the smallest delay; the steps of the choice (whole hours or finer); what a list with no positive check shows; anything about the default, which stays 6 hours.

**4. What stands today.**
- REQUIREMENTS.md line 169: "The offer appears after 6 hours by default (or else we might bug the cave divers, who often have a long walk to their dive site), on every checklist that has a positive check."
- The plan: P27, "The delay before the offer to redo the positive check (6 hours) is a setting." (`docs/step-5/plan.md`, line 251); P29, counted "from the last change made in the checklist" (line 253).
- Where the 6 hours live: general rule GR3 of `docs/content/cell-types.md`, lines 172 to 178 ("Value: 6 h"; origins REQ line 169, ANSWER A12 c, ANSWER P29). Its `Arnaud:` line is empty.
- Code: `lib/rules/redo_offer.dart` reads GR3 from the file, never a number of the code (lines 14 to 18, 37); the run view and `database_runs_repository.dart` build the offer; `lib/ui/run/redo_offer_box.dart` shows it.
- Tests: `test/rules/redo_offer_test.dart` (CHK-29 at line 114), `test/ui/run/redo_offer_test.dart` (line 328). CHK-28, CHK-29, CHK-30 are proven (M7).
- Decision D91 (h) (decisions.md line 99) kept the setting out until this answer. His answer AGREES with P27 and adds the two bounds.
- No setting key exists (`settings_store.dart`, lines 15 to 19).

**5. What changes.**
- (a) REQUIREMENTS.md line 169. Proposed sentence, waiting for his yes: "The delay is a setting: the diver can set it up to 24 hours, and can turn the offer off altogether (it is his or her responsibility)."
- (b) Sheets:
  - GR3 keeps "6 h" (the default);
  - the 24 hours are a domain number: recommended as a new general rule of `cell-types.md` with the origin `ANSWER GENERAL R18` (FORMAT.md, lines 62 to 75; the label `**R18.` and its answered `Arnaud:` line exist);
  - the texts of the setting go to `app-texts.md` through the wave of the texts.
- (c) Documents: `docs/step-7/shell-settings.md`; decisions.md closes D91 (h).
- (d) Code:
  - `settings_store.dart` and the settings repository: a key for the delay and the state "off";
  - `settings_screen.dart`, `settings_view_model.dart`;
  - where the offer is built (`database_runs_repository.dart`, the run view): the diver's delay when set, else GR3; no offer when off;
  - `redo_offer.dart` stays pure and takes the delay in effect;
  - the five ARB files.
- (e) Tests: the rule (default, a set delay, 24 h accepted, above 24 h refused, off); the widget tests of the offer and of the settings; CHK-29 keeps its test of the default.
- (f) No requirement of a gate is unproven because of it; it delivers the setting of P27.

**6. Size: medium.**
Same files as: R17 (settings store, screen, view model, ARB files), F19 and F14 (`cell-types.md`), R16 (`database_runs_repository.dart`), the wave of the texts.

---

## R6. An empty mandatory value

**1. The question (line 300).** "On the Sidewinder the millivolts in air are still empty. Can the diver tick the steps after them and fill the millivolts later? (The checklist cannot be completed without them: that part is decided.)"

**2. His words (line 302).** "yes"

**3. Verdict: SETTLES.**
- Narrowest true reading: while the millivolts in air are still empty, the diver can tick the steps after them and fill the millivolts later.
- Not covered: anything about the completion (already decided, line 84); a step whose tick or requirement the sheet has not decided (decision D61 (g)).

**4. What stands today.**
- REQUIREMENTS.md line 84: "If a field is marked mandatory, a value is needed to move forward: a checklist cannot be completed while a mandatory value is missing."
- `docs/step-7/requirements-findings.md`, lines 108 to 117 (gap G2; its row at line 439 says "Partly answered").
- Decision D61 (g) (decisions.md line 69): "ticking a later step is never blocked"; `docs/step-7/reviews/m5/trip-build-plan.md`, line 360. His answer AGREES.
- Code: `lib/data/repositories/runs_repository.dart`, lines 172 to 174: saving the state of a step "never refuses a later step for an earlier one".
- The completion without the value is refused: FIELD-30, proven (`test/completion/completion_check_test.dart`).
- No test names "a later step ticked while an earlier required value is empty".

**5. What changes: NOTHING in the application; it already does this.**
- (a) REQUIREMENTS.md line 84: "a value is needed to move forward" can be read the other way. Proposed sentence, waiting for his yes: "While a mandatory value is empty, the diver can tick the steps after it and fill the value later."
- (b) Sheets: none.
- (c) Documents: requirements-findings.md, row G2 (line 439), settled by R6.
- (d) Code: none.
- (e) Tests, recommended: one test on the real Sidewinder file (millivolts in air empty, a later step ticked and saved, the millivolts filled after), named R6.
- (f) No requirement waits for it.

**6. Size: small.** REQUIREMENTS.md is shared with every label that proposes a sentence (one writer, one round).

---

## R5. "So it is decided case by case"

**1. The question (line 296).** "REQUIREMENTS.md, on durations that are a maximum, ends with "so it is decided case by case". Your answer of 2026-12-02 stopped before these words; they were added when it was recorded. Keep them, or strike them?"

**2. His words (line 298).** "keep them"

**3. Verdict: SETTLES.**
- Narrowest true reading: the words "so it is decided case by case" stay in REQUIREMENTS.md.
- Not covered: how any one case is decided.

**4. What stands today.** REQUIREMENTS.md line 103 holds the words (FIELD-25, requirements-coverage.md line 365). requirements-findings.md, lines 98 to 106, and its row D5 (line 435) say "Open". No decision touched it. No code depends on it.

**5. What changes: NOTHING.** REQUIREMENTS.md keeps line 103 as it is. Only requirements-findings.md, row D5: settled by R5, "keep them".

**6. Size: none** (one line of a document).

---

## R3. Imperial and depths inside a text

**1. The question (line 272).** "With the Imperial setting, a reminder says "a bubble check before 3 m". Is it shown in feet, or as printed?"

**2. His words (line 274).** "in feet"

**3. Verdict: SETTLES** the question asked.
- Narrowest true reading: with the Imperial setting, the depth of that reminder is shown in feet, not as printed.
- Not covered, and it must not be invented: **the figure in feet.** No file of the repository gives feet for "3 m", nor for the JJ's "within the first 6 metres of descending" (`docs/step-1/templates/jj-ccr.md`, line 363), nor for the depths of `docs/step-3/report.md`, line 92. Whether the figure is exact or a round number, and which, is not said anywhere.

**4. What stands today.**
- REQUIREMENTS.md line 37: "the Imperial setting only changes depths to feet and weights to pounds (lb)". Line 217 holds "a bubble check before 3 m" (FX CCR). His answer AGREES with line 37.
- requirements-findings.md, lines 75 to 84: "The answer decides the format of texts in M2: one text, or a text with an Imperial variant."
- The format: a unit that follows the setting exists on a typed number only (`docs/content/FORMAT.md`, lines 556 and 572). A text has one form.
- No shipped sheet has a depth inside a text: the Sidewinder asks the planned depth as a typed number (`docs/content/sidewinder.md`, line 217). So nothing on his phone is wrong today.
- No decision on depths inside a text.

**5. What changes.**
- (a) REQUIREMENTS.md line 37, optional, waiting for his yes: "With the Imperial setting, a depth written inside a text (for example the reminder "a bubble check before 3 m") is shown in feet."
- (b) Sheets: none today. Each future sheet with a depth in a text (FX CCR, JJ, rEvo) carries a question for the figure in feet, in the batch of that unit.
- (c) Documents: `docs/content/FORMAT.md` and `docs/step-7/checklist-format.md` when the format grows; requirements-findings.md, R3 answered.
- (d) Code, not now: a text with an Imperial form (the format only grows, decision D31): the sheet tools, the generator, the decoder, the screen that picks the form by the setting.
- (e) Tests: with that growth.
- (f) Milestone MC, for the units whose lists print a depth.

**6. Size: nothing now; medium** when the first such sheet is drafted. It touches the format files, which no other label of this map touches.

---

## U3. Numbers typed with something around them

**1. The question (line 91).** "The diver types " 10.2" with a space, or "52 mV" with the unit. Should the application accept it silently and keep 10.2 and 52, or refuse it and show a message? Today it refuses. (A second decimal mark, letters inside the number and thousands separators are always refused.)"

**2. His words (line 93).** "Refuse and show a message. The exception is the correclty formatted number with 2 decimal, we should just silently drop the extra decimal and accept the value."

**3. Verdict: SETTLES** the question asked; his second sentence is about something else and stays open.
- Narrowest true reading: a number typed with a space or a unit around it is refused and a message is shown.
- His second sentence, word by word:
  - "the correclty formatted number": a number with nothing wrong in its form;
  - "with 2 decimal ... the extra decimal": a number that has more decimals than two;
  - "silently drop the extra decimal and accept the value": no message, the extra is dropped, the value is kept.
- It was not asked: the question is about a space and a unit, and its list of what is "always refused" does not name extra decimals. By the rule of reading, it is kept as a fact he gave and decides nothing yet (decision D46 (h): additional remarks decide nothing).
- What it leaves unsaid:
  - one extra decimal, or any number of them;
  - "drop" as cut, never rounded;
  - a field that takes fewer than two decimals;
  - the editor of the levels.
- It would overrule default P3 of the plan, "stored exactly as typed" (plan.md line 227), and decision D21 (decisions.md line 29). The handoff asks that such an overrule be named and confirmed (HANDOFF.md line 252).

**4. What stands today.**
- REQUIREMENTS.md has no sentence on how a typed number is read.
- Decision D14 (line 22): a space or a unit is refused until U3 is answered. His first sentence AGREES. It overrules research rule R3.15 (`docs/step-5/research/uiux.md`, line 498), which dropped them silently.
- Code: `lib/core/numbers/typed_decimal_parser.dart`:
  - a space or a unit is an invalid character (lines 97 to 106, 149 to 153);
  - more decimals than allowed is refused, `tooManyDecimals` (lines 169 to 173).
- The run field (`lib/ui/run/run_fields.dart`, lines 352 to 370):
  - a space or a unit: text kept as typed, message "Not a number yet: kept as typed, and counted as missing." (`lib/l10n/app_en.arb`, line 2973);
  - a third decimal: text kept, message "Too many decimals: ..." (line 3308), counted as missing.
- The editor of the levels refuses extra decimals too (`lib/ui/levels/level_dialog.dart`, lines 111 to 126; ARB line 1269).
- The largest number of decimals: 2, or the `maxDecimals` of the value in the file (`run_fields.dart`, lines 27 and 352; `docs/step-7/checklist-format.md`, lines 49 and 377).
- Tests: `test/core/numbers/typed_decimal_parser_test.dart` (lines 94, 132 to 144, 187), `test/core/numbers/research_cases_test.dart` (gate of M0, done), `test/ui/run/run_fields_round_test.dart`, lines 249 to 330.

**5. What changes.**
- For the question asked: NOTHING in the code; it already refuses with a message.
- (a) REQUIREMENTS.md, a new sentence in "Fields", waiting for his yes: "A number typed with something around it (a space, as in " 10.2", or a unit, as in "52 mV") is refused and a message is shown."
- The exception: one confirmation, in "Questions for Arnaud". Only after his yes:
  - (d) Code: `typed_decimal_parser.dart` (extra decimals of a well-formed number are cut and the value accepted); `run_fields.dart` (stores the cut number; shows the stored number when the field is left); `level_dialog.dart` if the main session applies it there; the ARB keys `runTooManyDecimals` and `levelsNumberTooManyDecimals` leave the five languages;
  - (e) Tests: the three files above, rewritten for the new rule;
  - (c) Documents: decisions.md (D14 closed; D21 and P3 changed); the comment of the parser (lines 102 to 106).
- (b) Sheets: `app-texts.md`, when the two messages leave.
- (f) The gate of M0 is done: `python3 -I tools/gate.py M0` must stay green after the parser changes.

**6. Size: small**, after his yes. Same files as: the wave of the texts (ARB files); any round on the run fields.

---

## F19. Decimals of computed values

**1. The question (line 322).** "The linearity is shown with 2 decimals, cut. With how many decimals, cut or rounded, are the other values that the application computes shown, for example the "/ .21" column of the worksheet?"

**2. His words (line 324).** "same => 2 decimals cut"

**3. Verdict: SETTLES.**
- Narrowest true reading: the other values that the application computes, the "/ .21" column included, are shown as the linearity is: 2 decimals, cut.
- Not covered:
  - which value enters the next computation, the exact one or the one shown (rules.md, open point O1, line 1269);
  - whether a limit on such a value judges it as shown or exact (open point O15).

**4. What stands today.**
- REQUIREMENTS.md line 121: "The coefficient is shown as a percentage with 2 decimals (more is useless)."; line 124: "cut, not rounded". Nothing on the other computed values.
- Against question Q3 of `docs/content/cell-types.md` (lines 268 to 274): it asks "With how many decimals, cut or rounded, is the theoretical value in O2 shown?", is about WP2, and has "Waits for: F19". The "/ .21" column is column C2 of the Sidewinder worksheet, part WP2 (`docs/content/sidewinder.md`, lines 133 to 138). F19 is the same question, asked for every unit: his answer settles Q3.
- The sheet: WP2, "Shown: ? (Q3)" (`cell-types.md`, line 121).
- How a sheet takes it (FORMAT.md, lines 62 to 75): the row is written with the value and the origin `ANSWER GENERAL F19`; Q3 then counts as answered with its `Arnaud:` line empty.
- Decision D61 (i) (decisions.md line 69): the second column shows a dash per cell and one line. His answer ENDS that.
- Code: a computed value that is not the linearity is already "shown at the decimals of its sheet, cut" (`lib/rules/worksheet_table.dart`, lines 442 to 465). No change of `lib/` is expected.
- Tests that hold the undecided state: `test/rules/shipped_levels_test.dart`, line 583; `test/ui/run/parts/worksheet_part_test.dart`, lines 305 and 333; `test/ui/run/run_no_question_ids_test.dart`.
- With "cut", open point O1 keeps its reading: the exact theoretical value never gives a higher linearity than the cut one (rules.md line 1269).

**5. What changes.**
- (a) REQUIREMENTS.md, after line 121. Proposed sentence, waiting for his yes: "The other values that the application computes, for example the "/ .21" column of the worksheet, are shown the same way: 2 decimals, cut."
- (b) Sheets: `cell-types.md`, block WP2, line 121: "Shown: 2 decimals, cut" with the origin `ANSWER GENERAL F19`. No `Arnaud:` line is written for it.
- (c) Documents:
  - the reading copy `docs/step-7/views/cell-types.view.md` (line 84), in the same commit;
  - rules.md: the row `? (Q3)` of section 8 (line 1292), O1 and O4 (lines 1269, 1272);
  - decisions.md closes D61 (i).
- (d) Code: the generated `assets/checklists/cell-types.json`, written by the tools. Kept files do not move (`test/data/format/kept/`).
- (e) Tests: the three above now expect the theoretical value at 2 decimals, cut, on the real file; one case whose third decimal would round up.
- (f) Q3 no longer blocks the seal of the cell types sheet (MC). LIN-07 stays proven.

**6. Size: small.**
Same files as: R18 and F14 (`cell-types.md`), R16 and F9 (rules.md).

---

## F9. An undecided row in a test build

**1. The question (line 314).** "On a draft unit, a row still has a question (a limit or a duration not decided). What does the test build show for that row: the step without that limit, or nothing until it is decided?"

**2. His words (line 316).** "the test without the limit"

**3. Verdict: SETTLES.**
- Narrowest true reading: in a test build, such a row is shown, without the limit that is not decided. His word is "test" where the question said "step".
- Not covered: a row whose tick or whose requirement is not decided (it stops a completion: decision D61 (g)); what a public release shows (no undecided part ships: `docs/step-7/checklist-format.md`, line 77).

**4. What stands today.**
- `docs/step-7/checklist-format.md`, lines 75 and 805: "question F9 ... is open".
- rules.md, R5 (lines 616 to 650) and decision D38 (C): an undecided limit or duration "is never judged with a default"; the row stays.
- Decisions D36 (1) and D37: a limit decided in part is judged only where every answer gives the same result. Finer than his words, not against them.
- Code: an undecided duration offers no timer and says so (`lib/rules/timer_model.dart`, lines 102 to 104; ARB line 3209, "Duration not decided yet"); an undecided limit raises nothing and is said as not judged.
- Tests: `test/rules/r05_undecided_test.dart` (rows R5.9 to R5.11); `test/ui/run/run_fields_test.dart`, line 725; `test/ui/run/parts/timed_step_part_test.dart`, lines 1273 and 1409.
- His answer AGREES with what is built. No shipped list has such a row today: only LV8 and WP2 of the cell types sheet are undecided (`cell-types.md`, lines 93 and 121).

**5. What changes: NOTHING in the application; it already does this.**
- (a) REQUIREMENTS.md: nothing needed (a behaviour of test builds).
- (b) Sheets: none.
- (c) Documents: checklist-format.md, lines 75 and 805 (F9 answered, with his words); rules.md, O6 (line 1274).
- (d), (e) Code and tests: none.
- (f) Nothing waits for it.

**6. Size: none** (two documents). rules.md is shared with R16 and F19.

---

## Table

| Label | Verdict | Changes code | Changes REQUIREMENTS.md | Size | Files |
|---|---|---|---|---|---|
| R15 | SETTLES | no (one test) | no (optional sentence) | small | `test/timers/keep_going_test.dart` |
| R16 | SETTLES | yes | yes, proposed (line 173) | medium, large with schema 3 | `lib/rules/judge_run.dart`, `run_input.dart`, `run_closer.dart`, `database_runs_repository.dart`, rules.md |
| R17 | PARTLY | yes | yes, proposed (line 92) | medium, plus device and his phone | settings store and screen, `lib/platform/notifications/*`, `timer_alerts_wiring.dart`, ARB |
| R18 | SETTLES | yes | yes, proposed (line 169) | medium | settings store and screen, `database_runs_repository.dart`, `cell-types.md`, ARB |
| R6 | SETTLES | no (one test) | yes, proposed (line 84) | small | one test |
| R5 | SETTLES | no | no | none | requirements-findings.md |
| R3 | SETTLES | later (format growth) | optional (line 37) | none now, medium later | FORMAT.md, checklist-format.md, the format code |
| U3 | SETTLES; second sentence open | only after his yes | yes, proposed | small | `typed_decimal_parser.dart`, `run_fields.dart`, `level_dialog.dart`, ARB |
| F19 | SETTLES | generated file and tests | yes, proposed (after line 121) | small | `cell-types.md`, its view, the generated file, three tests, rules.md |
| F9 | SETTLES | no | no | none | checklist-format.md, rules.md |

## Cut into rounds (one writer per file)

- **REQUIREMENTS.md:** one round, after his yes to the sentences (R16, R17, R18, R6, U3, F19; R3 and R15 optional). Sheets and tests quote its lines character for character.
- **Settings:** R17 and R18 share the store, the screen, the view model and the ARB files. One round, or R18 then R17.
- **`cell-types.md`:** F19 and R18 (a general rule for the 24 hours) with F14 of the other map: one writer.
- **rules.md:** R16, F19, F9: one writer, or in sequence.
- **`database_runs_repository.dart`:** R16 and R18, and R2 with R14.
- **ARB files and `app-texts.md`:** R17, R18 and U3 add or remove keys; the handoff asks that these rounds come before the drafters of the texts get their key lists.
- **Free at any time:** R15 and R6 (one test each), R5 and F9 (documents).

## For the main session to decide

1. **R17, where the choice lives.** Recommended: inside the application, one choice among three (sound and vibration; sound only; vibration only). "Both off" is then impossible by construction. Android's settings alone cannot hold his rule.
2. **R17, one channel per choice.** Recommended: keep `timer-end` as "both on"; add one channel for sound only and one for vibration only; the timers stay in one group. A device run must show that each new channel does what its name says; the vibration only on his phone.
3. **R17, Android silenced.** The diver can still silence the channel in Android. Recommended: the application reads the channel state and says so on the settings screen. It never claims a rule it cannot hold.
4. **R17, the screen.** Recommended: no switch for what the screen shows; he named none.
5. **R18, the smallest delay and the steps.** His words bound the top only. Recommended: whole hours, from 1 to 24, plus "off". Hours are the unit of line 169 and of his "24h".
6. **R18, where 24 lives.** Recommended: a new general rule of `cell-types.md` with the origin `ANSWER GENERAL R18`, not a number in the code.
7. **R18, which delay a run uses.** Recommended: the diver's setting as it is when the run is reopened; GR3 when nothing is set.
8. **R16, how the record names the cell.** Two ways:
   - without a schema version: at the closing, the age value of the row (V5 of R10) gets one stored value per cell, with no number, and the warning points to it. The planner of that round must check that an abort before R10 is answered has an answer row to point to;
   - with schema version 3: the closing stores the cells of the run with their dates, which decision D68 (c) already keeps "with the gate of M7".
   - Recommended: decide both together. If schema version 3 is opened for D68 (c), R16 goes in it; otherwise the first way.
9. **R16, how wide.** His words cover an abort before any reading. Recommended: one rule for every cell whose age the row showed and that has no value at the closing, with the same four causes that a cell with a value gets. It is a matter of recording, not of diving content.
10. **R15 and R6.** Recommended: one named test each.
11. **U3, the editor of the levels.** If he confirms the exception, recommended: one rule for every number field.
12. **U3, what the field shows.** Recommended: when the field is left, it shows the number that was kept (10.23), with no message.
13. **F9.** Recommended: no sentence in REQUIREMENTS.md; the two documents say F9 is answered.

## Questions for Arnaud

One, and it is a yes or a no:

- **U3.** You added: a correctly formatted number with extra decimals is accepted, and the extra is dropped without a message. Example: the field takes 2 decimals and you type 10.2399. The application keeps 10.23 (cut, not rounded) and shows no message. Is that right?

Not asked now:

- **R3, the figure in feet.** It belongs to the batch of each unit whose list prints a depth (FX CCR, JJ, rEvo). No such sheet exists yet.
- **R17:** nothing. The second half of the question is engineering.
- **R16, R18, R15, R6, R5, F19, F9:** nothing.

The proposed sentences for REQUIREMENTS.md (R16, R17, R18, R6, U3, F19; R3 and R15 optional) each wait for his yes, by the label the main session gives them.

### Critical Files for Implementation

- /home/arnaud/Code/universal-ccr-checklist/lib/rules/judge_run.dart
- /home/arnaud/Code/universal-ccr-checklist/lib/platform/notifications/plugin_notifications.dart
- /home/arnaud/Code/universal-ccr-checklist/lib/data/settings/settings_store.dart
- /home/arnaud/Code/universal-ccr-checklist/lib/core/numbers/typed_decimal_parser.dart
- /home/arnaud/Code/universal-ccr-checklist/docs/content/cell-types.md
