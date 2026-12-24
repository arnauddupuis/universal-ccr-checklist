# Texts wave, the assembly: domain:outcome

Saved by the main session on 2026-12-24 from the result of the run wf_d5db4eeb-38a, whole. serious: 10. blocks_read: 267.

---

WHAT I CHECKED
Detached checkout of 4f6e962 (git rev-parse --short HEAD = 4f6e962). Sheet: docs/content/app-texts.md.
- Read whole: every block of fragments 01-04 (TX20-TX140, 121 blocks) and 13-16 (TX572-TX685, 114 blocks).
- Fragments 10 and 11: the blocks that say what is recorded, what stops a completion or what the phone will do (32 blocks): TX401-404, 412, 440, 442, 456-460, 462, 466-468, 502, 505, 507, 508, 518, 533-535, 537, 541-543, 546, 547.
- 267 blocks in all. Sources: REQUIREMENTS.md (whole), D115 and D122 of decisions.md, FORMAT.md (the two parts, Text block, origins), questions-for-arnaud.md (R10, R17, R18, U11), plan.md P11/P12/P29, cell-types.md GR3, database.md, cell-reminders.md, and the code under lib/.

Script: `timeout 300 python3 -I -B tools/content/sheet.py check docs/content/app-texts.md`. Exit 0. Only 6 "info: check 17" lines (Q2, Q3, Q4, Q11, Q14, Q24: a quoted sentence is no longer in REQUIREMENTS.md, kept as a record). No error.

1. TEXTS THAT CLAIM WHAT NO SOURCE GIVES, OR THAT THE CODE CONTRADICTS (most serious first)

1) TX607 closingNotSaved: "Could not be saved. Nothing changed." — the code contradicts it.
- It is shown in the abort confirmation opened from the menu of the run screen (lib/ui/run_closing/abort_dialog.dart, _abort).
- Before the abort is written, `beforeClosing` stops every running timer and saves its time held (lib/ui/run/run_join.dart 173-202). Then `cancelTimerAlerts` takes the phone's timer alerts off (abort_dialog.dart, just after the `before` block).
- If the abort write then fails, the dialog says "Nothing changed", but the timer is stopped and the phone will no longer alert at its end. The diver who touches "Back to the checklist" finds the timer stopped.
- The cancel path is clean: alerts are taken off only after success (cancel_dialog.dart 94-105).
- The final-confirmation path is clean: timers are stopped before the confirmation opens, behind the dialog of TX612-TX615.

2) TX609 closingNotJudged, TX610 closingUnreadable, TX401 runUnreadableInProgress: the text says the checklist "cannot be completed".
- That is what the code does (confirmation_screen.dart: canComplete is false when notJudged; RunUnreadable offers only the abort).
- REQUIREMENTS.md line 174 says "The application still never blocks: the diver can complete the checklist."
- The only sources for blocking are decisions of the main session: D36 (2) ("A completion in the same case is refused"), D63 (c), D65 (b). No answer of Arnaud backs it. Drafter T8 raised the same point. In the question list.

3) TX663 timerAlertChannelDescription: "An alert at the end of the timer of a checklist step, also when the phone is locked or the application is in the background." — an unconditional promise.
- The code sets nothing when notifications or exact alarms are refused (timer_alerts_wiring.dart 43: "NOTHING is scheduled ... never an inexact alarm"; scheduleEnd returns notScheduled, lines 781-850).
- TX542 and TX543 say so on the run screen; this description does not.
- REQUIREMENTS.md line 92 asks for the behaviour, but the code does not guarantee it.

4) TX124 settingsTimerEndText: "The sound and the vibration cannot both be turned off."
- True of the application's three choices (R17: "both cannot be OFF at the same time").
- Not true of the phone: the settings of Android can turn both off. The code reads that case and shows TX130 settingsTimerEndSilencedBoth (timer_alerts_wiring.dart 577-590, settings_screen.dart 909-910).

5) TX134 settingsRedoText: "A checklist in progress that is opened again after this delay with no change offers to redo the positive check."
- It leaves out the conditions in the code and in REQUIREMENTS.md line 169 ("on every checklist that has a positive check").
- The offer is made only when the list has a positive-check row that applies to the unit, and only when the rule GR3 of the run's cell types is usable (lib/rules/redo_offer.dart positiveCheckRowsOf, redoOfferAt; database_runs_repository.dart 1163-1180).

6) TX643 historyRecordUnreadable: "only its outcome, its date, the warnings recorded and the check of its fingerprint are shown."
- RecordHead(readable: false) also shows the unit and, on an aborted run, the abort reason (record_screen.dart 420-460).
- The block's own Shown line names the unit.

7) TX122 settingsRemindersSettingsFailed: the Android path "under Apps, then CCR Checklist, then Notifications" has no source in the repository.
- Its ARB description and drafter T2 say "Apps" was not seen on a device.

8) TX541 timerReachNotAvailable: "this version shows the end on this screen only".
- The code also gives this state when reading the phone's permissions fails, in a version that does alert (timer_alerts_wiring.dart 663-668: reach = notAvailable).
- A later schedule reads the permissions again, so the phone may in fact alert. The claim is wrong in that case, though on the safe side.

2. ORIGINS THAT DO NOT HOLD
None false.
- Every REQ origin of my blocks is a sentence of REQUIREMENTS.md that gives or asks for the text.
- TX123's REQ quote keeps the "**" of the Markdown at line 92; the text "End of a timer" is inside it.
- Weak but acceptable: TX619 cites "The two lines above are not shown after an abort." for a line shown in place of the closing lines. TX27 and TX28 cite the sentence on pre-entry lists for the words Checklist and Reminder.
- ANSWER origins checked and holding: Q6 b, Q8, Q21, Q22 a, Q24, P12 (plan.md line 236), GENERAL R10 ("critical"), R17, R18 (a "up to 24h" matches redoOfferLargestHours = 24; b "Yes"), U11 ("both, starting 2026").

3. SHOWN AND PLACEHOLDER LINES THAT ARE FALSE
- TX547 redoOffer: the Shown line ("the delay of the general rule GR3") and Placeholder {delay} ("the delay of GR3 read from the cell types file frozen with the checklist") are wrong when the diver has set a delay. The offer then uses the diver's whole hours (run_view.dart 290-300; database_runs_repository.dart 1177 withDiversDelay; R18). When the diver chose Off, no offer is made.
- TX541: the Shown line ("when this build alerts through nothing of the phone") leaves out the failed read of the permissions (timer_alerts_wiring.dart 667).
- No other false Shown or Placeholder line found among those I opened in the code.

4. DRAFTERS' ITEMS ON MY BLOCKS
- TX45 (T1): stands. The code refuses unless each position holds exactly one cell at the date (D61 (a)). REQUIREMENTS.md line 170 asks for cells to be created on demand for a past date; already open as R2/FU1. At a start the date is today, so the text is true of the code.
- TX22 (T1): stands, not a false claim for the diver's own data. Per its ARB description and seeding.md, seeding may only delete unused parts of a shipped model.
- TX48 (T1): stands (home_screen.dart 794; the drafter's reading of the runs repository, not re-proved).
- TX82 (T1): stands. The sheet holds U+00A0 between "Version" and "2.0", as the ARB does.
- TX81 (T1): stands. PROPOSED only; no REQUIREMENTS.md sentence asks for it.
- TX24 (T1): stands. It is shown when view.models is empty (home_screen.dart 227-231), so "No checklist is installed" means "none shipped".
- TX100 (T2): resolved, the text is true. phone_settings_view_model.dart 103-106 says a timer-end choice not kept stays applied until the application closes. The class comment at line 44 ("until the screen closes") is stale code, not the text.
- TX105 (T2): stands. Numbers and units (bar, feet, pounds (lb), PO2 in bar) match REQUIREMENTS.md line 37; "In this version" and the shortening are wording.
- TX115 (T2): the text is right; only its ARB description quotes the old line 179.
- TX122 (T2): stands, in list 1.
- TX128-TX132 (T2): hold against the code (silenceIn reads the channel state; nothing is said when it cannot be read).
- TX136 (T2): holds. GR3 Value is 6 h (cell-types.md 175, REQ line 169); GR3 has no Arnaud ok.
- TX466 (T6): the text is true of the code (D61 (k)) and conflicts with REQUIREMENTS.md line 170. A known deferral (R2/FU1). The same goes for TX502.
- TX537 (T7): holds. The level comes from the rules, and the text claims no level.
- TX663 (T5): stands, in list 1.
- TX668, TX669 (T5): hold.
- TX609, TX610 (T8): stand, in list 1.
- TX613 (T8): not false. A stopped timer's time held is recorded. It does not say the stop is a warning (REQUIREMENTS.md line 92), and claims nothing against it.
- TX612, TX614 (T8): singular wording only (D20). The touch stops every timer (complete_button.dart, beforeClosing).
- TX644 (T8): the text is not wrong; the stale comment is in record_screen.dart.
- TX584/TX631 and TX577/TX615 (T8): no claim; PROPOSED is correct (Q18 covers the abort only).

5. HOW MUCH I VERIFIED
- 267 blocks read whole.
- About 116 Shown lines verified in the code:
  - Closing: 46 of 54 (menu, cancel, abort, running timers, final confirmation, completed screen, blocker texts).
  - Android notifications: all 16.
  - Home: 14.
  - Settings: 12.
  - History: 14.
  - Reminder lists: 4.
  - Run and timers: 10.
- Not opened in the code: About tab rows, TX56 (the dialog saves then starts), TX641 (opened over once), TX92, TX670 and TX678 (while a run is in progress).

6. HIS EXISTING BLOCKS
I compared TX1-TX19 and Q1-Q27 by script with `git show 52f52bc:docs/content/app-texts.md`. They are identical, character for character, Key lines included. The only change in that part is the head line "Last numbers: TX19 Q27" → "TX685 Q27".

The scratch folder has been deleted. No file was changed.

Questions for Arnaud: see the structured list (TX609, TX610, TX401).

## Questions for Arnaud (as returned)

- TX609, TX610, TX401: REQUIREMENTS.md line 174 says "The application still never blocks: the diver can complete the checklist." Today, a checklist that the application cannot judge or cannot read can only be aborted or cancelled, not completed. That comes from decisions D36 (2), D63 (c) and D65 (b) of the main session, not from you. In that case, may the diver still complete the checklist (with no warnings recorded), or is abort or cancel the only way out?
