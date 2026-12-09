
# Round K8: implementer report (decision D80, letters (a) to (h))

All eight letters are done and committed. `tools/check.sh` exits 0 on my last commit, 1fe9196, and the tree is clean.

Two results need your attention first:
- **(e):** in the usual case on a phone, the line "Android did not allow the notifications" will no longer show at all. The reason is under (e).
- **(f):** the button now matches the other screens. Its outline does not yet grow with very large text, and neither do the others.

## Seams changed
None.
- `run_view.dart`, `cell_reminders.dart`, `runs_repository.dart`, `run_row_parts.dart` and `timer_alerts.dart` are untouched.
- The route arguments and the constructors of `CompleteButton` and `RunClosingMenu` are unchanged.
- The constructor of `ClosingButton` is also unchanged; only its inside changed, for (h).
- `CalendarDateField` (lib/widgets) gets one optional callback and nothing else, as letter (c) allowed.

## tools/check.sh
- **Before any change** (2723b7f, new worktree): `All tests passed!`, `PASS`, exit 0. My first edit of worksheet_part.dart was saved while its unit tests were still running.
- **After the letters** (682acce): exit 0.
- **On my last commit** (1fe9196): exit 0. Its last lines:
```
01:49 +10: .../integration_test/timer_background_test.dart: (tearDownAll)
01:49 +10: All tests passed!
PASS
EXIT=0
```
- The check also ran the integration tests on the Linux target, and they passed.

## Worktree, branch, commits
- Worktree: /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_48d015a2-ad0-1
- Branch: worktree-wf_48d015a2-ad0-1, cut from 2723b7f (`git merge-base --is-ancestor 2723b7f HEAD` exits 0).
- `git status --short`: empty.

| Commit | What |
|---|---|
| 0be2383 | (a) |
| 9b8a1a7 | (b), and the "go on" test of (g) |
| 5225eb1 | (c) |
| d9fe764 | (d), (e), (f), and the settings test of (g) |
| b86dfd9 | (g): the icon test and the run-screen test |
| 682acce | (h) |
| bc2e234 | the (f) test now measures the drawn outline |
| 1fe9196 | the four pictures |

## (a) The list no longer moves when a worksheet field takes or loses the focus: done (0be2383)
The view can tell the two kinds apart without changing a seam. A new public function `aboutTheCell(RunJudgementView)` in lib/ui/run/parts/worksheet_part.dart sorts each judgement. Its switches name every case, with no default, so a new cause forces a choice.

**Drawn whether or not the field has the focus (about the cell):**
- `RunWarningAt` and `RunWarningAtLeast` whose cause is one of:
  - `WarningCause.cellAge`
  - `cellAgeNearing`
  - `cellInstallationDateMissing`
  - `cellManufactureDateMissing`
- `RunNotJudged` whose reason is one of:
  - `NotJudgedReason.cellNotInInput`
  - `cellTypesDiffer`
  - `cellTypeUnknown`
  - `manufactureDateNotADate`

These are the reasons only the cell part of the rules gives: `_judgeCells` in lib/rules/judge_run.dart, lib/rules/cell_age.dart. `cellTypeUnknown` also comes from `_levelChecks` for a value about a cell whose type is unknown; that is still about the cell.

**Still waiting while the field has the focus (rule R3.18):** every other cause and reason, and every `WaitsFor`.
- That includes the "not judged" entries of an age level left open, or of a unit that differs. cell_age.dart gives them `what` = an age level id and a reason that value limits also give (`unitsDiffer`, `notWholeCalendarCount`, `ageNotABound`, `generalRuleForm`). The view cannot tell those from a limit of the value, so they wait as before.

**Where they are drawn.** `_judgements` now draws what is about the cell first, then what is about the values, so the cell's box never moves when a value box appears. This order applies in both layouts (table and cell by cell) and also in read-only records.

**Tests:** test/ui/run/worksheet_focus_real_test.dart, on the real shipped Sidewinder list, 412 x 915 with a bar of 48, at 100% and 200%:
- The real view puts `cellManufactureDateMissing` on the slot of cell 1 in R11. The fixture's cells have no manufacture date.
- Focus the field of cell 1, type, then leave: the info stays once, its rect is unchanged, and every cell block keeps its top. Requirement CELL-25 (line 135) is quoted.
- State `stoppedShort`, R42, cell 3: the reading in oxygen that the rules judge (INVENTED fixture). Its two critical boxes are hidden while the field has the focus, including after typing, and come back under the info once the focus leaves. The info never moves.
- A unit test covers `aboutTheCell` for every cause and every reason.

**Fault F1** (the info hidden while focused): `Expected: exactly one matching candidate / Actual: Found 0 widgets` at 100% and 200%.

**Fault F2** (the value's warning shown while focused): `Found 3 widgets with type "NoticeBox" ... is too many`.

**For the device tester.** The rules put the info of a cell on the first value stored about it, so a cell with no stored reading shows no info (picture 43, cell 2). This means:
- Typing the first digit of the first reading of a cell makes its info appear once, while typing.
- Emptying that field makes it go.
- Neither touching nor leaving the field moves anything any more.

## (b) The line after an abort or a cancel floats: done (9b8a1a7)
- `showClosingNotice` now draws a floating SnackBar, with a margin of 16 each side and 16 above the navigation bar (`closingNoticeMargin`). That is the 16 side margin of the buttons and boxes of the screens.
- Its padding is inside a `GestureDetector`, so a touch anywhere on the line hides it.
- It still goes by itself. A screen reader still hears it once; the touch is excluded from semantics, and Android's own dismiss gesture still works.
- Tests in closing_notices_test.dart, after an abort and after a cancel:
  - the line is floating;
  - it is 16 from each side and above the bar plus 16;
  - it is heard once;
  - a touch near its edge removes it.
- **Fault F3** (not floating): `Expected: SnackBarBehavior.floating / Actual: <null>` (2 tests).

## (c) The focus is released when the calendar opens, not on a drag: done (5225eb1)
- `CalendarDateField` gets `onCalendarOpening`, called first in `_openCalendar`.
- `RunDateTime` passes `releaseFieldFocus` there. The `Listener` and its `_dateFocus` node are gone.
- A new test in focus_release_real_test.dart, on the real list:
  - the notes have the focus and the list is at its top;
  - a drag of -300 that starts on the date text scrolls the list, and the notes keep the focus;
  - the same for a drag that starts on the calendar button;
  - a touch on the button opens the picker and releases the focus.
- **Fault F4** (the Listener put back): `Expected: same instance as FocusNode#2799c / Actual: FocusScopeNode...`.

## (d) One wording for the reminders: done (d9fe764)
- `settingsRemindersText` is changed in the five files. Each description keeps its draft mark; de, es and pl keep the note that the translation is to be reviewed; each now ends with what changed and why. The English description quotes REQUIREMENTS.md line 179 and round-k7-review "Should" 3.
- Tests in settings_reminders_test.dart:
  - in each language, the paragraph starts with the notice's first clause and ends with its last clause, and names Android;
  - the English says "can notify you" and "on the home screen and in the checklist", and not "sends";
  - the settings show that paragraph.
- CHK-19 (line 179, "The warning is shown on the home screen, during the checklist and as a notification.") is quoted.
- **Fault F5** (" and in the checklist" removed): `Expected: a string ending with 'without them, the warnings stay on the home screen and in the checklist.'`

The texts now read:

| Language | Text |
|---|---|
| en | "The application can notify you when a cell nears one of its age limits, if the phone allows its notifications. Notifications are turned on or off in the settings of Android; without them, the warnings stay on the home screen and in the checklist." |
| fr | "L'application peut vous avertir par une notification quand une cellule approche d'une de ses limites d'âge, si le téléphone autorise ses notifications. Les notifications s'activent ou se désactivent dans les réglages d'Android ; sans elles, les avertissements restent sur l'écran d'accueil et dans la check-list." |
| de | "Die Anwendung kann Sie mit einer Benachrichtigung warnen, wenn sich eine Zelle einer ihrer Altersgrenzen nähert, sofern das Telefon ihre Benachrichtigungen erlaubt. Benachrichtigungen werden in den Einstellungen von Android ein- oder ausgeschaltet; ohne sie bleiben die Warnungen auf dem Startbildschirm und in der Checkliste." |
| es | "La aplicación puede avisarle con una notificación cuando una célula se acerca a uno de sus límites de edad, si el teléfono permite sus notificaciones. Las notificaciones se activan o desactivan en los ajustes de Android; sin ellas, los avisos siguen en la pantalla de inicio y en la lista de comprobación." |
| pl | "Aplikacja może powiadomić Cię, gdy ogniwo zbliża się do jednego ze swoich limitów wieku, jeśli telefon zezwala na jej powiadomienia. Powiadomienia włącza się i wyłącza w ustawieniach Androida; bez nich ostrzeżenia pozostają na ekranie głównym i na liście kontrolnej." |

`settingsRemindersRefused` keeps its words. Its English description gains a sentence that says when it is now shown.

## (e) "Android did not allow" only after a refusal: done, with a real limit (d9fe764)
**How a pass that ended is known.** `CellReminders.status` "changes, and tells its listeners, only when a pass ends with a status that differs from the last one". So `ReminderPermissionAsks.ask` listens to the status during the call:
- A status told during the call means a pass ended. `askedNotPermitted` is then true when the status after the call is "not permitted".
- A status of "permitted" after the call clears it.
- If nothing is told, `askedNotPermitted` keeps what it said before the call.

**The limit.** A pass that ends with the same status as before (not permitted, the same number of reminders waiting) tells no one, and the interface offers no other sign. It cannot be told apart from a request that failed. As the letter says, nothing is shown in that case. On a phone that is the usual case: the button only shows while the status is "not permitted", and a refusal leaves it the same. So in practice the refused line will rarely, if ever, show. After a refusal the diver sees "Notifications are not allowed.", the button, and the row to the settings of Android.

**The notice of a unit is still hidden after any ask that left them not allowed** (decision D59 (f)), through a separate private flag. Its behaviour is unchanged.

**While Android's dialog is up,** the line that was shown stays: `!asks.asking` is removed from the condition.

**Tests:**
- reminder_permission_asks_test:
  - a failed request says nothing;
  - a pass told during the call says "not permitted";
  - a later failed request keeps it;
  - "permitted" clears it;
  - during a second ask it stays.
- settings_reminders_test:
  - a failed request: no line, and the state line and the button stay;
  - during a second ask the line stays, with the same rect, and the row under it does not move.
- **Fault F6** (set whatever happened): `Expected: false / Actual: <true>` twice; `Found 1 widget with key 'remindersRefused'` in the settings test and the notice test.
- **Fault F7** (hidden while asking): `Found 0 widgets with key 'remindersRefused'`.

## (f) The outlined button of the settings: done (d9fe764; its test corrected in bc2e234)
- The button now takes the style of `WideButton` in lib/ui/units/units_parts.dart: `minimumSize` = (the whole width, `FieldSizes.minimumTouchTarget` = 48).
- Test, at 100% and 200%, measuring the drawn outline (the `Material` inside the button):
  - at least 48 high;
  - at least 8 taller than its text;
  - 16 from each edge;
  - the same height as a `WideButton` with the same words.
- **Fault F13** (style removed): `Expected: >= 48 / Actual: <40.0>` at 100% and 200%.
- **Limit:** in Roboto at 200% the outline is 48 for a text 40 high. It does not truly grow with the text beyond that, and neither does `WideButton`. A larger text would fill it again.

## (g) The missing tests: all four done, each fails on its fault
1. **No "aborted" line after "go on" for a run closed or gone meanwhile** (9b8a1a7). Three cases in closing_notices_test: already completed, already aborted, gone. **Fault F8** (`if (_aborted)` removed): `Found 1 widget with key 'closingNotice'` in each of the three.
2. **Leaving the settings while the settings of Android open** (d9fe764). The fake `_HeldSettings` holds the answer; the test goes back with `pageBack`, then completes it and checks `takeException()` is null. **Fault F9** (`if (mounted)` removed): `setState() called after dispose(): _RemindersSectionState`.
3. **The small icon, tied together** (b86dfd9): test/platform/notifications/notification_icon_test.dart.
   - `PluginNotifications.icon` names a drawable;
   - res/raw/keep.xml has `tools:keep` containing it;
   - drawable/ic_notification.xml exists, is a vector with paths, has no `fillColor`, and exactly one stroke colour. Comments are stripped first.
   - **Fault F10a** (keep.xml back to `@mipmap/ic_launcher`): `Expected: contains '@drawable/ic_notification'`.
   - **Fault F10b** (a `fillColor` added): `Expected: not contains 'fillColor'`.
4. **The one permission, on the run screen itself** (b86dfd9): test/startup/reminder_permission_test.dart.
   - A started application on the shipped files, with the fake phone. A Sidewinder unit with one cell per position of the model, a run started, the run screen opened with `settleOnData(until: runScreenRead)`.
   - The timer line (`timerReach`) says `timerReachNotificationsRefused`.
   - Then allow from the notice of the unit, and open the run again: that text is gone, and it says `timerReachAlertsWhenLocked`.
   - **Fault F11** (`timerAlerts.refresh()` removed from start_up.dart): the new test fails (`Expected: not 'The phone will not sound…'`), and so does the existing D78 (e) test.

## (h) The 24 px at the end of the list: cause found and corrected (682acce)
**Cause, measured in a probe test** (real list, 412 x 915, no field ever focused):

| Moment | List position | Max scroll | Big button |
|---|---|---|---|
| Before | 16929 | 16929 | 691 to 835 (144 high) |
| Confirmation on top | 16905 | 16905 | 715 to 835 (120 high) |
| After pop | 16905 | 16929 | 144 high again |

- `CompleteButton._touched` keeps `_working = true` until `openConfirmation` returns, after the pop.
- `ClosingButton` then shows the spinner and "Working…" in place of the question. That is shorter: at 100% the button falls to its minimum of 120, from 144.
- The list gets shorter, its end position is clamped to the new end, and it does not move back when the question returns.

**Correction**, in `ClosingButton` (lib/ui/run_closing/closing_texts.dart):
- The words and the busy row sit in an `IndexedStack`, so the button always takes the larger height. Only the one shown is drawn, found by finders and read by a screen reader.
- The spinner is built only while busy, so `pumpAndSettle` still settles.

**Test** (focus_release_real_test.dart), at 100% and 200%: at the very end of the list, the button keeps its height while the confirmation is on top, and the position and the button's rect are identical after back. The comment of the older big-button test, which said the end moved by 24 px, is corrected.

**Fault F12** (the old busy label): `Expected: <144.0> / Actual: <120.0>` at 100%; `Expected: <600.0> / Actual: <120.0>` at 200%, where the move was much larger than 24 px.

## Pictures
Made by test/k8_pictures_test.dart in my scratch copy, with `--update-goldens`, on the real shipped list, 412 x 915 with a bar of 48, in the Roboto and Material Icons of the SDK. I looked at each.
- **Worksheet in air, R11, cell 1, 100% and 200%, without and with focus:**
  - The blue "Info: Its manufacture date is missing: the warning from the manufacture date cannot be shown." is at the same place in both.
  - Cell 2 starts at the same place.
  - Only the field's border darkens with the focus.
  - At 200% the info wraps on six lines and nothing is cut.
- **Unit screen after an abort, 100% and 200%:**
  - The dark line floats about 16 above the bar, 16 from each edge.
  - At 200% its text is on three lines.
  - The fake data has no unit, so the screen behind says "This unit no longer exists".
  - The test renderer draws the elevation shadow as a black edge.
- **Settings, reminders, 200%:**
  - The new paragraph ends with "…on the home screen and in the checklist."
  - Then "Notifications are not allowed." and the outlined "Allow notifications" button, full width and 48 high, with its text inside a small margin.
  - Then the row to the settings of Android.
  - After a refusal told by a pass, the refused line sits under the button.

Committed into docs/step-7/trip-device-run/ (1fe9196):
- k8-worksheet-air-200-no-focus.png
- k8-worksheet-air-200-focus.png
- k8-unit-after-abort-200.png
- k8-settings-reminders-200.png

## Existing tests I corrected
- **test/ui/common/reminder_permission_asks_test.dart**, "an ask that leaves the status not permitted…": `askedNotPermitted` is now expected false. No pass is told in that test, and (e) no longer counts that as a refusal. `noticeHidden` stays true.
- **test/ui/settings/settings_reminders_test.dart**, "after an ask that left the notifications not allowed…" and "what a screen reader hears…": the setup now makes a pass end with a differing "not permitted" status (`_aPassSaysNotPermitted`). That is what a known refusal now needs. The assertions are unchanged.
- **test/ui/units/reminder_permission_notice_test.dart**, "after an ask that left the notifications not allowed…": the settings now show no refused line (`findsNothing`), since nothing told that Android refused, and the button is still there. The description is reworded. The checks that the notice is hidden are unchanged.
- **test/ui/run/focus_release_real_test.dart**, big-button test: only its comment about the 24 px, which is now false.

## For the device tester
1. **(a)** Start a run on a Sidewinder unit whose cells have no manufacture date. In the worksheet in air, type a reading for cell 1 and leave the field: the blue info appears under cell 1. Touch the field of cell 1 again and photograph. Leave it and photograph. The info and "Cell 2" must be at the same place in both, at 100% and at 200%.
2. **(a)** At R42, type a reading in oxygen far below the others: its orange or red boxes appear only after leaving the field, under the blue info, and the info does not move.
3. **(b)** Abort a run from the menu. Photograph the unit screen at once: the dark line floats above the navigation bar with a margin, and the bottom button is reachable. Touch the line: it goes. Do the same with a cancel on the home screen.
4. **(c)** Type in the notes at the end of the list, scroll to the top, then start a drag on the date field: the keyboard stays. Touch the calendar button: the keyboard closes and the picker opens.
5. **(d)** In the settings, photograph the paragraph in each language.
6. **(e)** With notifications off, touch "Allow notifications" in the settings and refuse. Photograph. Per (e), the refused line will most likely not show. While Android's dialog is up, the section must not jump.
7. **(f)** At 200%, photograph the outlined "Allow notifications" button in the settings next to a "Past checklists" button of a unit.
8. **(g)** Allow notifications from the notice of a unit, then open a run on a timed step: the timer says the phone will alert, not that notifications are refused.
9. **(h)** Scroll to the very end of a run, touch the big button, then go back: photograph before and after. The end of the list must be at the same place, at 100% and at 200%.

## Decisions taken
- The info about a cell is drawn before the boxes about the values in each worksheet line, so it never moves when a value box appears. This order applies everywhere the worksheet is drawn.
- Ambiguous "not judged" entries of the age, that the view cannot tell from those of a limit, keep waiting.
- The floating line uses a margin of 16, 8, 16, 16. A touch anywhere on it dismisses it, and the touch is excluded from semantics.
- (e): a status told during the call counts as a pass that ended. Nothing told keeps the earlier answer. The notice of a unit is still hidden after any ask left not permitted.
- (h): the fix is in `ClosingButton` (keep its height), not in `CompleteButton`. Resetting `_working` earlier would still move the list during the frames where the busy row shows.

## What I did not do
- No device, no Android build, no release build.
- The time limit of a write; the unused PNG files of the old icon.
- No rule, no content sheet, no database change, nothing a run records.
- integration_test/outcomes_test.dart is untouched: no letter changes what it reads.
- No change is needed in shared files.
- Scratch (/tmp/claude-1000/s/999080772659/scratchpad/trip-k8) holds:
  - the copy, without .dart_tool or build;
  - the picture test and the pictures;
  - faults.py with faults.log and faults-f4.log (F4 re-run after a syntax fix to the planted fault);
  - the three check logs.

## Questions for Arnaud
None.
