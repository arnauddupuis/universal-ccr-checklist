# Texts wave, the corrections: report of the implementer

Saved by the main session on 2026-12-24 from the result of the run wf_1eb3e0db-e51, whole. Branch texts-wave-corrections, c6f94c6..532eaf1, check exit 0.

## Texts changed or new

- TX686 (new), closingNotSavedTimersStopped, (none) => "Could not be saved: the checklist is not aborted. The timers that were running are stopped, and their time is saved."
- TX663, timerAlertChannelDescription, "An alert at the end of the timer of a checklist step, also when the phone is locked or the application is in the background." => "The alerts at the end of the timer of a checklist step."
- TX643, historyRecordUnreadable, "This record cannot be fully read: only its outcome, its date, the warnings recorded and the check of its fingerprint are shown." => "This record cannot be fully read: only its outcome, the reason given for an abort, its date and time, its unit and the warnings recorded are shown, with a notice when its fingerprint does not match or cannot be checked."
- TX122, settingsRemindersSettingsFailed, "The settings of Android could not be opened; they are found in the settings of the phone, under Apps, then CCR Checklist, then Notifications." => "The notification settings of Android for this application could not be opened; they are found in the settings of the phone."
- TX541, timerReachNotAvailable, "The phone will not sound, vibrate or alert at the end of a timer: this version shows the end on this screen only." => "The application does not know whether the phone will sound, vibrate or alert at the end of a timer; the end is shown on this screen."
- TX607, closingNotSaved, text unchanged; only its Shown line and its English ARB description changed (it is now said only when no timer was stopped)
- TX547, TX550, TX559, TX560: texts unchanged; only their Shown and Placeholder lines changed (letter (f))

---

FIRST: WHAT THE CODE PROVED FALSE, OR COULD NOT BE DONE AS WRITTEN
1. Letter (g), "Its Shown line on the sheet says so", cannot be done within the rules of this brief. The key that the brief tells me to reuse, translationNotice, is TX9, and the disclaimer is TX1. Both are in TX1 to TX19, and letter (f) says "nothing of TX1 to TX19". TX9's Shown line also carries his answers Q8 and Q21. I did not change it. The main session has to decide: either it rewrites TX9's Shown line itself, or it allows me to. The words to add: "also on the disclaimer, above its text, in Spanish, German and Polish, with no button (decision D122 (e))".
2. Letter (b): whether the app can update an existing channel. The plugin's source says the application as built cannot update the name or description of a channel that already exists:
   - notification_details.dart line 144: channelAction defaults to createIfNotExists.
   - FlutterLocalNotificationsPlugin.java 23.0.4, lines 510 to 529: canCreateNotificationChannel creates the channel only when it is null; it updates an existing one only with the action Update. No code in lib/ sets that action or calls createNotificationChannel.
   - The device run agrees: docs/step-7/trip-release-package-17.md, a36: "name and description stay in English".
   The plugin could pass the update to Android (action Update, or createNotificationChannel at Java lines 2282-2286, then setupNotificationChannel at 1382-1435). What Android then does with the fields of an existing channel is not in the plugin's source, so it is not sourced. So I did not touch the channel "timer-end" on his phone: no code updates it. The new description reaches only a channel created from now on. The Shown line of TX663 says that an existing channel keeps its earlier words.
3. The checkers' items I corrected were all true in the code. I checked each one before changing anything:
   - item 1: abort_dialog.dart, the cancelTimerAlerts call right after the before block;
   - item 3: timer_alerts_wiring.dart, _read and scheduleEnd;
   - item 6: record_screen.dart lines 292-315 and 410-480: RecordHead with readable false shows the unit (line 458) and the abort reason (lines 437-451); RecordHashNotice shows nothing when the fingerprint matches (line 501);
   - item 7: the ARB description itself said "Apps" was never seen;
   - item 8: timer_alerts_wiring.dart: notAvailable at lines 396-398 (the start value) and at line 667 (a failed read);
   - TX547 and TX550: database_runs_repository.dart _positiveChecks and redo_offer.dart withDiversDelay (line 189);
   - TX559 and TX560: worksheet_table.dart _shown, and the "Shown: 2 decimals, cut" lines of cell-types.md WP2 and WP4.
   The checker's wording for item 6 was also incomplete: the screen shows the fingerprint check only when it does not match or cannot be checked. The new sentence says so.

TOOLS/CHECK.SH
- First run, on c6f94c6, before any edit: exit 0. Last lines: "06:44 +8578 ~1: All tests passed!", "02:49 +10: All tests passed!", "PASS", "exit 0".
- A run in the middle, on 532eaf1: FAILED, in test/ui/run/sub_steps_test.dart.
  - "TimeoutException after 0:10:00 ... Test timed out after 10 minutes" in settleOnData (test/startup/start_up_data_test.dart:88). Then "Reentrant call to runAsync() denied" for the tests after it in that file.
  - The script hit its 3000 s timeout and wrote no exit line.
  - Load average was about 1.2.
  - That file alone at 532eaf1: "00:19 +8: All tests passed!".
  - None of my commits touches its code. I could not prove the cause. It looks like an intermittent hang of the database's real-time waits; the reviewer should know.
- Last run, on 532eaf1 with a clean tree, run again unchanged: exit 0. Last lines: "06:41 +8616 ~1: All tests passed!", integration tests on Linux "02:06 +10: All tests passed!", "PASS", "exit 0". Unittest counts: 21, 485, 18 and 9 tests, all OK.

WORKTREE, BRANCH, COMMITS
- Worktree /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_1eb3e0db-e51-1, branch texts-wave-corrections, started from c6f94c6.
- Commits:
  - c02e54d (a)
  - 0558de0 (b)
  - eed93c4 (c)
  - 26796b1 (d)
  - f77bb63 (e)
  - 8e896fc (f)
  - 075df25 (g, with S2)
  - 532eaf1 (h, S1 and S5)
- git status --short: empty.

GIT_OPTIONAL_LOCKS=0 git diff --stat c6f94c6 HEAD:
 docs/content/app-texts.md | 37 ++++----
 docs/step-7/views/app-texts.view.md | 19 ++--
 lib/l10n/app_de.arb | 12 ++-
 lib/l10n/app_en.arb | 22 +++--
 lib/l10n/app_es.arb | 12 ++-
 lib/l10n/app_fr.arb | 12 ++-
 lib/l10n/app_pl.arb | 12 ++-
 lib/ui/about/application_about_screen.dart | 12 +--
 lib/ui/common/translation_notice.dart | 5 +-
 lib/ui/disclaimer/disclaimer_screen.dart | 22 +++++
 lib/ui/disclaimer/disclaimer_view_model.dart | 5 +-
 lib/ui/run_closing/abort_dialog.dart | 68 +++++++++++++--
 test/completion/outcomes_test.dart | 124 +++++++++++++++++++++++++++
 test/history/record_test.dart | 39 +++++++++
 test/l10n/texts_wave_corrections_test.dart | 75 ++++++++++++++++
 test/ui/disclaimer/disclaimer_test.dart | 88 +++++++++++++++++++
 test/ui/run_closing/abort_cancel_test.dart | 104 +++++++++++++++++++++-
 17 files changed, 601 insertions(+), 67 deletions(-)

EACH LETTER
(a) Done, c02e54d.
- I chose a mix of the two options, and why: the brief's first option alone would leave the alert of a timer that beforeClosing had stopped pending. It would ring at the end for a timer shown as stopped, and the diver's own Stop cancels the alert (timed_step_part.dart line 493), as CompleteButton does (step 3 of its doc). The timers are stopped either way, so "Nothing changed" is false either way. So:
  - With no timer running, nothing is touched before the abort is written. The alerts go after a successful abort, as on the cancel path, and TX607 is now true.
  - With a running timer (read just before, with runningTimerRows of complete_button.dart), beforeClosing stops it. Its alerts go at once, and a failed abort says TX686. TX686 is kept at every later failure of the same dialog.
  - A read that fails before the stop counts as "a timer ran". TX686 is then vacuously true, never false.
  - A failure of beforeClosing itself (before any stop) keeps TX607.
- Tests in test/ui/run_closing/abort_cancel_test.dart (fake repository):
  - no timer: the alerts go only after the abort is written (writes held);
  - one timer running: TX686, cancelAll once, TX686 again at a second failure, written at the third touch;
  - the read fails: TX686;
  - beforeClosing fails: TX607, nothing written, no alert taken off;
  - the existing failed-write test now also asserts no cancelAll and no saveTimer.
- Tests in test/completion/outcomes_test.dart (real database):
  - no timer: TX607, the run still in progress, no time held saved, no cancelAll;
  - FIELD-45 (REQ line 92: "The time a test was really held is recorded."): one timer, the abort fails: TX686, the run still in progress, the record has its time held, heldSaves == [(R35, held)]. "Back to the checklist" leads to the run screen. The second attempt is written: the run is aborted with the same record, heldSaves still holds one entry, and the last alert call is cancelAll.
- Fault checked: the old order (alerts taken off before the abort) together with TX607 made 4 tests of abort_cancel_test fail.
- Existing test corrected: only the NAME of "TX18: beforeClosing first, then the alerts taken off, then the abort" now says "then the abort ..., then the alerts taken off". Its assertions are unchanged and still pass.

(b) Done, 0558de0. TX663 now says what the channel is for, like the two other channel descriptions. Those two promise nothing (they say "when the settings of the application ask for the sound only" / "the vibration only") and are unchanged. Test: test/l10n/texts_wave_corrections_test.dart (no language back to the old wording, old wordings copied from c6f94c6 by a script). See FIRST, 2.

(c) Done, eed93c4. The sentence follows the screen. Test in record_test.dart, aborted and completed: RecordHead of an unreadable record reads [outcome, (abort reason), date and time, unit], and no fingerprint notice when the fingerprint matches.

(d) Done, 26796b1. No path is named any more.

(e) Done, f77bb63. I made the one text true for every case. A state of its own would add a value to the enum TimerAlertReach in lib/ui/common/timer_alerts.dart, a seam that must not change. That is the smaller change.

(f) Done:
- Each text change's blocks went in the same commit: Text lines copied by script from app_en.arb; Shown lines of TX607, TX663, TX643 and TX541; new block TX686 (origin PROPOSED, since no REQ sentence asks for it); "Last numbers: TX686 Q27"; the reading copy regenerated at each commit.
- 8e896fc: the Shown and Placeholder lines of TX547, TX550, TX559 and TX560. No text changed.
- sheet.py check: exit 0, only the six old info lines of check 17. The content suite: "Ran 485 tests ... OK".
- grep -c '^[-+]- Arnaud:' on the sheet diff: 1, the empty "- Arnaud:" of the new block TX686.

(g) Done in code and tests, 075df25:
- In es, de and pl the disclaimer shows translationNotice above the text, in info colours, with no button. It shows in no other language.
- Tests in five languages at 100% and 200% on a 360x640 phone:
  - the notice is above the text and on the screen when it opens;
  - the whole text is not cut;
  - "Accept" is reached whole and opens the home screen.
- The screens_test and screens_room_test disclaimer cases still pass.
- Faults checked: notice removed, and text cut to maxLines 3 with an ellipsis: both fail.
- Not done: the Shown line (FIRST, 1).

(h) Done:
- S2 is in 075df25. The "whole text" test now asserts that the RenderParagraph has no maxLines, overflow clip and didExceedMaxLines false, and that the Text has no maxLines or overflow. It failed on the injected cut.
- S1 and S5 in 532eaf1: the class doc of DisclaimerViewModel cites D10 and U9 (questions-for-arnaud.md line 161); the About screen comment now says "text of the disclaimer, its four statements".

CHANGED OR NEW TEXTS (fact of the code; four translations)
- TX686 closingNotSavedTimersStopped (new). The code: abort_dialog.dart _abort (before() stopped a running timer, then cancelTimerAlerts, then the abort fails) and _notSaved.
  - fr "N'a pas pu être enregistré : la checklist n'est pas abandonnée. Les minuteurs qui tournaient sont arrêtés, et leur temps est enregistré."
  - es "No se pudo guardar: la lista de comprobación no está abortada. Los temporizadores que estaban en marcha están detenidos, y su tiempo está guardado."
  - de "Konnte nicht gespeichert werden: Die Checkliste ist nicht abgebrochen. Die Timer, die liefen, sind angehalten, und ihre Zeit ist gespeichert."
  - pl "Nie udało się zapisać: lista kontrolna nie została przerwana. Minutniki, które działały, są zatrzymane, a ich czas jest zapisany."
- TX663 timerAlertChannelDescription. The code: timer_alerts_wiring.dart _channelIn, the channel timer-end.
  - fr "Les alertes à la fin du minuteur d'une étape d'une liste de contrôle."
  - es "Las alertas al final del temporizador de un paso de una lista de comprobación."
  - de "Die Alarme am Ende des Timers eines Schritts einer Checkliste."
  - pl "Alerty na końcu minutnika kroku listy kontrolnej."
- TX643 historyRecordUnreadable. The code: record_screen.dart lines 292-315 (_unreadable), 437-458 (abort reason, date, unit), 500-512 (RecordHashNotice).
  - fr "Cet enregistrement ne peut pas être lu en entier : seuls son issue, la raison donnée pour une interruption, sa date et son heure, son appareil et les avertissements enregistrés sont affichés, avec un avis quand son empreinte ne correspond pas ou ne peut pas être vérifiée."
  - es "Este registro no se puede leer por completo: solo se muestran su resultado, el motivo indicado para abortar, su fecha y hora, su equipo y las advertencias registradas, con un aviso cuando su huella no coincide o no se puede comprobar."
  - de "Diese Aufzeichnung kann nicht vollständig gelesen werden: Nur ihr Ergebnis, der angegebene Grund für einen Abbruch, ihr Datum und ihre Uhrzeit, ihr Gerät und die aufgezeichneten Warnungen werden angezeigt, mit einem Hinweis, wenn ihr Fingerabdruck nicht übereinstimmt oder nicht geprüft werden kann."
  - pl "Tego zapisu nie można w pełni odczytać: pokazano tylko jego wynik, podany powód przerwania, datę i godzinę, urządzenie i zapisane ostrzeżenia, z informacją, gdy jego odcisk się nie zgadza lub nie można go sprawdzić."
- TX122 settingsRemindersSettingsFailed. The code: settings_screen.dart _openSettings opens the notification settings of the application (the row settingsRemindersOpenSettings, "Notification settings of Android").
  - fr "Les réglages des notifications d'Android pour cette application n'ont pas pu être ouverts ; ils se trouvent dans les paramètres du téléphone."
  - es "No se pudieron abrir los ajustes de notificaciones de Android para esta aplicación; se encuentran en los ajustes del teléfono."
  - de "Die Einstellungen der Benachrichtigungen von Android für diese Anwendung konnten nicht geöffnet werden; sie befinden sich in den Einstellungen des Telefons."
  - pl "Nie udało się otworzyć ustawień powiadomień Androida dla tej aplikacji; znajdują się w ustawieniach telefonu."
- TX541 timerReachNotAvailable. The code: the reach is notAvailable at the start (timer_alerts_wiring.dart 396-398), after a failed read (667) and in NoTimerAlerts; the timed part shows the end on the screen.
  - fr "L'application ne sait pas si le téléphone sonnera, vibrera ou alertera à la fin d'un minuteur ; la fin est montrée sur cet écran."
  - es "La aplicación no sabe si el teléfono sonará, vibrará o avisará al final de un temporizador; el final se muestra en esta pantalla."
  - de "Die Anwendung weiß nicht, ob das Telefon am Ende eines Timers klingeln, vibrieren oder alarmieren wird; das Ende wird auf diesem Bildschirm gezeigt."
  - pl "Aplikacja nie wie, czy telefon zadzwoni, zawibruje lub zaalarmuje na końcu minutnika; koniec jest pokazywany na tym ekranie."
- Draft marks: every English description begins "Draft, not validated by Arnaud: new wording." and says what changed and why. The de, es and pl descriptions carry the "to be reviewed by independent agents" note; the test/l10n tests pass.

FOR THE DEVICE TESTER
1. TX686: start a Sidewinder checklist and start a timed step's timer. Opening the menu and then "Abort / Do not dive" stops it. A failed write cannot be made on a device, so on a device you can only check that a normal abort still lands on the unit screen with its notice, and that no timer alert rings afterwards.
2. TX663: on a NEW install (or with the timer-end channel not yet created), let one timer end. Open the notification settings of Android for the application, open the channel "Timer alerts" and photograph its description. A phone that already holds the channel keeps the old words. Expected, and that is the point to record.
3. TX643: no way on a device.
4. TX122: shown only when the settings fail to open; not reproducible on purpose.
5. TX541: shown only before the first read of the permissions answers, or when that read fails. It may flash at the opening of the run screen: worth a picture if it is seen.
6. Disclaimer: clear the data (or a new install), set the phone to Spanish, German and Polish, at 100% and the largest text size. Photograph the disclaimer: the blue notice above the four sentences, then scroll to "Accept". In English and French: no notice.

DECISIONS TAKEN (D20)
- (a): the mix of the two options, as above.
- (a): a failed pre-read counts as a timer that ran.
- (a): TX686 is sticky for the dialog.
- (a): the wording.
- (b): no code updates the existing channel.
- (e): one text for every case, not a new state.
- (g): the notice follows the language shown (the phone's or the one chosen), has no hide button and has its own key Key('disclaimerTranslationNotice').
- A new guard test file, test/l10n/texts_wave_corrections_test.dart.
- The new key sits after closingCancelledNotice, the last key with the prefix "closing".

WHAT I DID NOT DO
- TX9's Shown line (FIRST, 1).
- The doc comment of TimerAlertReach.notAvailable in the seam lib/ui/common/timer_alerts.dart still says "the screen says that the phone will not alert". That is stale now, but the file is a seam. The change needed: say that the screen says the application does not know what the phone will do.
- The ARB description of timerAlertChannelName still says the name is "Given in the language the application shows". That does not hold for an existing channel (a36). It is not in this round's letters.
- When beforeClosing fails with RunTimersNotSaved after some saves succeeded, some timers may already be stopped and their alerts are not taken off. This is pre-existing and its text, TX closingTimersNotSaved, is not in scope.
- The name of a test in disclaimer_view_model_test.dart still says "present behaviour, not decided: question U9". S1 named only the class comment.
- TX561's Placeholder line has the same words as the old lines of TX559 and TX560. Not listed, so not changed.
- TX124, TX134, TX609, TX610, TX401, the deferred texts, REQUIREMENTS.md, decisions, HANDOFF and questions: untouched.
- No device was started and no Android build was run.
- The python unittest run of the content suite I started early wrote temporary files under /tmp; they were removed by the tests. After that, TMPDIR pointed to the scratch folder.

QUESTIONS FOR ARNAUD
None. FIRST, 1 is for the main session.
