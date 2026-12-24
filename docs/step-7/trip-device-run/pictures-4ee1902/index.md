# Index of the pictures (answers-device-a, package 4ee1902, versionCode 1142)
Device: Genymotion Cloud Android 16, 570x1230 px at 220 dpi (about 414 dp wide). All typed values are INVENTED.
Columns: file | screen | state | language | text size | remark (one line, what looks wrong, or "nothing")

## Installs
- 00-old-disclaimer.png | disclaimer | old package e231f67, first start | EN | 100% | nothing
- 01-old-run-before-update.png | run screen | old package, run with location typed, 3/34, before the update | EN | 100% | nothing
- 02-new-disclaimer-after-update.png | disclaimer | new package, first opening after `install -r` | EN | 100% | nothing
- 03-new-after-accept.png | run screen, step 4 worksheet | new package, run kept (3/34, 10.3/10.6 kept) | EN | 100% | "/ .21" still shows "—" in this run started under the old package (no values)
- 04-new-home-after-update.png | home | new package: "Checklist in progress", the unit and its cells | EN | 100% | nothing

## (a) Settings
- a01-settings-en-100-01.png | settings, top: name, units, default unit, theme, start of Metric/Imperial | default state | EN | 100% | nothing
- a01-settings-en-100-02.png | settings: theme, Metric/Imperial note, language list | default | EN | 100% | nothing
- a01-settings-en-100-03.png | settings: languages, "Levels of the cell types", cell age reminders | default | EN | 100% | nothing
- a01-settings-en-100-04.png | settings: notifications allowed, "End of a timer" (Sound and vibration chosen), start of "Offer to redo the positive check" | default | EN | 100% | nothing
- a01-settings-en-100-05.png | settings, end: End of a timer, Offer to redo: field "Delay" = "Default (6 h)" with a drop-down arrow | default (nothing set) | EN | 100% | the delay is a drop-down list, not a typed field
- a02-delay-menu-en-100-01.png | settings, delay drop-down open, top | Default (6 h), 1 h ... 16 h | EN | 100% | nothing
- a02-delay-menu-en-100-02.png | settings, delay drop-down open, scrolled | 9 h ... 24 h, "Off: the offer never appears" | EN | 100% | nothing; no value other than these can be chosen (no typed value)
- a03-delay-24h-en-100.png | settings, end | delay 24 h | EN | 100% | nothing
- a04-delay-off-en-100.png | settings, end | delay "Off: the offer never appears" | EN | 100% | nothing
- a05-delay-1h-en-100.png | settings, end | delay 1 h | EN | 100% | nothing
- a06-timer-sound-only-en-100.png | settings, end | End of a timer: "Sound only" chosen | EN | 100% | nothing
- a07-timer-vibration-only-en-100.png | settings, end | "Vibration only" chosen | EN | 100% | nothing
- a08-timer-sound-and-vibration-en-100.png | settings, end | "Sound and vibration" chosen again | EN | 100% | nothing
- a09-android-channel-timer-end-01.png, -02.png | Android's settings of the channel "Timer alerts" (timer-end), created by the first end of a timer (step 26, 60 s) | importance 4, sound on | EN | 100% | Android shows Default/Silent, Pop on screen, Sound, dot, Override DND: NO vibration switch on this device (it has no vibrator)
- a10-android-sound-picker.png | Android's sound picker of the channel | "Default alarm sound" checked | EN | 100% | nothing (Android screen)
- a11-silenced-sound-en-100.png | settings, End of a timer | channel timer-end with sound None in Android (dumpsys: mSound=null, importance 4); choice "Sound and vibration" | EN | 100% | grey box "The settings of Android have turned off the sound of these alerts. It is changed in the notification settings of Android." shown; nothing cut
- a12-silenced-other-choice-sound-only-en-100.png | settings | same Android state, choice "Sound only" (its channel timer-end-sound-only does not exist yet) | EN | 100% | the line is NOT shown for this choice (its own channel cannot be read before its first alert, as the ARB description says)
- a13-android-channel-silent.png | Android's channel page | importance set to "Silent" (dumpsys mImportance=2), sound still None | EN | 100% | Android screen
- a14-silenced-silent-and-no-sound-en-100.png | settings | channel Silent + no sound; choice "Sound and vibration" | EN | 100% | the same "sound" line (not a separate one for the importance)
- a15-silenced-restored-line-gone-en-100.png | settings | channel restored (importance 4, sound content://settings/system/notification_sound, vibration on, as created) | EN | 100% | the line is gone
- a20-settings-en-200-01.png ... -07.png | settings, whole, top to end (7 screenfuls) | default state, delay 1 h, Sound and vibration | EN | 200% | nothing cut; the radio buttons and icons stay small while the text grows
- a21-delay-menu-en-200.png | delay drop-down open | Default (6 h) to 15 h visible | EN | 200% | nothing
- a22-silenced-sound-en-200.png | settings, End of a timer | channel timer-end sound None | EN | 200% | grey box on 6 lines, readable, nothing cut

## (c) A unit with none of its cells entered
- c01-unitB-nocell-en-100-01.png, -02.png | screen of unit "Invented-Answers-Unit-B" (Sidewinder), no cell entered | a run is in progress on unit A | EN | 100% | red "Critical warning: None of the cells of this unit is entered." above "Enter cell 1/2/3"; no "Start" button here because the run on unit A is in progress (the screen says so); nothing cut
- c02-unitB-nocell-en-200-01.png ... -03.png | same | same | EN | 200% | nothing cut; the warning icon stays small
- c03-home-nocell-en-200-01.png ... -05.png | home: the card of unit A (3 cells with infos) then the card of unit B | unit B with no cell | EN | 200% | unit B's card: Draft banner + red "Critical warning: None of the cells of this unit is entered."; nothing cut
- c04-home-nocell-en-100-01.png ... -03.png | home | same | EN | 100% | same, nothing cut

## (b) The cells (galvanic form, no warning; on unit B, position 1)
- b01-form-galvanic-new-en-100-01.png | form "New cell", unit B, position 1 | "Galvanic cell" chosen, no date | EN | 100% | no warning (as expected); nothing cut
- b02-form-galvanic-new-en-200-01.png, -02.png | same | same | EN | 200% | no warning; the hint "YYYY-MM or YYYY-MM-DD" wraps, "DD" alone on a second line; nothing else

## (c) continued: unit B with ONE cell entered (as before the round: pictures, no judgement)
- c05-unitB-onecell-en-100-01.png, -02.png | screen of unit B | cell 1 galvanic, no dates; cells 2 and 3 not entered | EN | 100% | no critical warning any more; cell 1 with its two infos; "Cell 2: not entered", "Cell 3: not entered" with "Enter the cell"; nothing cut
- c06-unitB-onecell-en-200-01.png ... -04.png | same | same | EN | 200% | nothing cut
- c07-home-onecell-en-200-01.png, -02.png | home, from unit B's card down (unit A's card is above, as in c03) | same | EN | 200% | unit B's card: Draft, cell 1 with its two infos, "Cell 2: not entered", "Cell 3: not entered"; the first picture starts with the card's name half under the bar (scroll position), the name is whole in c03/c08
- c08-home-onecell-en-100-01.png | home, unit B's card to the end | same | EN | 100% | nothing

## (b) The cells: a solid state sensor on unit B (Sidewinder), position 2
- b03-form-solid-new-en-100-01.png, -02.png | form "New cell", position 2 | "Solid state sensor" chosen, BEFORE saving | EN | 100% | orange "Warning: A solid state sensor on this model: the only CCR model on our list that officially supports solid state sensors is the Halcyon Symbios." under the type; nothing cut
- b04-form-solid-new-en-200-01.png, -02.png | same | same | EN | 200% | warning on 7 lines, readable; hint "YYYY-MM or YYYY-MM-DD" wraps "DD" to a second line
- b05-unitB-solid-en-100-01.png ... -03.png | screen of unit B after saving | cell 1 galvanic, cell 2 solid state, cell 3 not entered | EN | 100% | cell 2 shows its two infos and the orange solid-state warning, then "Change the cell"; nothing cut
- b06-unitB-solid-en-200-01.png ... -05.png | same | same | EN | 200% | nothing cut
- b07-cell2-solid-screen-en-100-01.png, -02.png | screen of cell 2 "Cell 2 · Solid state sensor" | saved | EN | 100% | the warning sits under the dates; "Counted from the manufacture date: Not decided yet (question cell-types.Q2)." is shown to the diver (a developer note, not of this round)
- b08-cell2-solid-screen-en-200-01.png ... -04.png | same | same | EN | 200% | nothing cut; same developer note
- b09-form-solid-saved-correct-en-100-01.png, -02.png | form "Correct the cell" of cell 2, AFTER saving | solid state kept, the warning shown again | EN | 100% | nothing
- b10-form-solid-saved-correct-en-200-01.png ... -03.png | same | same | EN | 200% | nothing cut; hint wraps "DD"
- b11-form-correct-galvanic-en-100-01.png, -02.png | form "Correct the cell" of cell 2 | "Galvanic cell" chosen (NOT saved) | EN | 100% | the warning is gone (as expected)
- b12-form-correct-galvanic-en-200-01.png, -02.png | same | same | EN | 200% | no warning; nothing cut

## (d) The editor of the levels (Settings > Levels of the cell types > "Cell levels")
- d01-levels-en-100-01.png ... -03.png | "Cell levels", whole | as shipped: galvanic millivolts in air Info below 10 mV, Warning below 9.5 mV, Critical below 9 mV | EN | 100% | nothing cut; "Not decided yet: this level cannot be changed." on the solid state age from manufacture (not of this round)
- d02-level-dialog-en-100.png | dialog "Millivolts in air", Warning below 9.5 mV | number 9.5 | EN | 100% | nothing
- d03-level-refused-en-100.png | same dialog | 8.5 typed (INVENTED, below the critical 9 mV shown on the screen), Save touched | EN | 100% | REFUSED: the dialog stays open with a grey box "With this number, the levels of this reading would be out of order."; nothing cut
- d04-level-refused-en-200.png | same | same | EN | 200% | readable; the dialog's title row and the screen behind are drawn at 200%; nothing cut
- d05-level-equal-typed-en-100.png | same dialog | 9 typed (EQUAL to the critical level 9 mV) | EN | 100% | no message before Save
- d06-level-equal-accepted-en-100.png | "Cell levels" | after Save with 9: ACCEPTED, "Warning: below 9 mV", "Changed by you", "Shipped value: 9.5 mV", "Back to the shipped value" | EN | 100% | nothing
- d07-levels-equal-en-200-01.png ... -05.png | "Cell levels", whole | warning at 9 mV (changed by me) | EN | 200% | nothing cut
- d08-level-set-back-en-100.png | "Cell levels" | after "Back to the shipped value": Warning below 9.5 mV again (no confirmation asked) | EN | 100% | nothing

## (e) The worksheet, in a run started under the NEW package (unit A, Metric); the run started under the old package was cancelled first
- e01-ws-air-en-100-1.png ... -4.png | run, step 4 and the linearity worksheet | air mV typed 10.3 / 10.6 / 10.9 (INVENTED) | EN | 100% | "/ .21: 49.04 mV", "50.47 mV", "51.90 mV": 2 decimals (10.3/0.21 = 49.047..., cut); step 4 reads "4. Turn on computer, note millivolts and fill in column 1 of Linearity Worksheet"; "Actual:" and "%:" empty with no mark; nothing cut
- e02-ws-air-en-200-0-step4-text.png | step 4's text and the top of the worksheet | same | EN | 200% | step text in a column about 140 dp wide, 6 lines; nothing cut
- e02-ws-air-en-200-1.png ... -7.png | the worksheet to step 7 | same | EN | 200% | "/ .21:" values readable ("49.04 mV" ...), nothing cut
- e03-ws-oxygen-empty-en-100-1.png ... -4.png | step 30 and its worksheet, nothing typed in oxygen | air mV shown as "MV: 10.3 mV", "/ .21: 49.04 mV" under each Actual field | EN | 100% | step 30 reads "30. Open mouthpiece slightly, flush with oxygen. Monitor cells for smooth, even increases. Calibrate if necessary. Fill column 3 of Linearity worksheet"; "%:" empty; nothing cut
- e04-ws-oxygen-typed-en-100-1.png ... -4.png | step 30 worksheet | oxygen mV typed 47.2 / 48.4 / 49.6 (INVENTED) | EN | 100% | "/ .21: 49.04 / 50.47 / 51.90 mV", "%: 96.23 / 95.88 / 95.55" (the % shown without a % sign after the number); nothing cut
- e05-ws-oxygen-typed-en-200-1.png ... -9.png | step 30 worksheet to step 33 | same | EN | 200% | readable, nothing cut; the first picture starts at "mouthpiece" (the first line "30. Open" is just above, seen at 100% in e04)
- extra/e05x-ws-step4-after-oxygen-en-200-1.png ... -8.png | step 4's worksheet after the oxygen readings, to step 10 (taken by mistake on the way) | same | EN | 200% | step 4's worksheet now also shows "Actual: 49.6 mV" and "%: 95.55"; nothing cut
- e11-ws-air-fr-100-1.png ... -4.png | step 4 and its worksheet | phone in French; air and oxygen mV typed | FR | 100% | "/ .21 : 49,04 mV", "50,47", "51,90" (2 decimals, decimal comma); the typed fields keep "10.3" with a point while the computed lines use a comma ("Actual : 47,2 mV") in the same row; the checklist's own texts stay in English (as shipped); nothing cut
- e12-ws-oxygen-typed-fr-100-1.png ... -4.png | step 30 and its worksheet | same | FR | 100% | same decimal point/comma mix ("47.2" in the field, "49,04 mV" under it); nothing cut

## (a) Settings in French (phone language set to Français (France) in Android's settings)
- a31-settings-fr-100-01.png ... -05.png | "Réglages", whole | channel sound None (line shown), delay 1 h | FR | 100% | the line "Les réglages d'Android ont coupé le son de ces alertes. Il se change dans les réglages des notifications d'Android." shown; nothing cut
- a32-timer-sound-only-fr-100.png | Fin d'un minuteur | "Son seul" chosen | FR | 100% | no line for this choice (its channel does not exist)
- a33-timer-vibration-only-fr-100.png | same | "Vibration seule" chosen | FR | 100% | no line (its channel does not exist)
- a34-timer-sound-and-vibration-silenced-fr-100.png | same | "Son et vibration", channel timer-end sound None | FR | 100% | the line comes back; nothing cut
- a35-delay-menu-fr-100-01.png, -02.png | Délai drop-down | "Par défaut (6 h)", 1 h ... 24 h, "Désactivée : la proposition n'apparaît jamais" | FR | 100% | nothing
- a36-android-channel-fr.png | Android's page of the channel | phone in French | FR | 100% | the channel's name and description stay in English ("Timer alerts", "An alert at the end of the timer...": Android keeps the text given when the channel was created, under English)
- a37-silenced-restored-line-gone-fr-100.png | Réglages, Fin d'un minuteur | channel sound set again (Android: "Son par défaut de l'alarme") | FR | 100% | the line is gone

## (b) The cells in French
- b21-unitB-solid-fr-100-01.png ... -03.png | "Recycleur" (unit B) | cell 2 solid state saved | FR | 100% | orange "Avertissement : Un capteur à état solide sur ce modèle : ..." under cell 2; the cell type names stay in English in the row titles ("Cellule 2 · Solid state sensor", "Cellule 1 · Galvanic cell"); nothing cut
- b22-cell2-solid-screen-fr-100-01.png, -02.png | "Cellule" (cell 2) | saved | FR | 100% | title "Cellule 2 · Solid state sensor" with "Capteur à état solide" under it; warning shown; "Pas encore décidé (question cell-types.Q2)." shown (developer note, not of this round)
- b23-form-solid-saved-correct-fr-100-01.png, -02.png | "Corriger la cellule" | solid state (saved) | FR | 100% | each type shows its English name with the French name under it ("Galvanic cell / Cellule galvanique"); warning shown; nothing cut
- b24-form-correct-galvanic-fr-100-01.png, -02.png | same | galvanic chosen, not saved | FR | 100% | no warning
- b25-form-solid-new-fr-100-01.png, -02.png | "Nouvelle cellule", position 3 | solid state chosen, BEFORE saving (then left without saving) | FR | 100% | warning shown; nothing cut
- b26-form-galvanic-new-fr-100-01.png | same | galvanic chosen | FR | 100% | no warning

## (c) in French: a third unit "Invented-Answers-Unit-C" created with the phone in French
- c21-unitC-nocell-fr-100-01.png, -02.png | "Recycleur" (unit C) | no cell entered | FR | 100% | red "Avertissement critique : Aucune cellule de ce recycleur n'est saisie."; nothing cut
- c22-home-nocell-fr-100-1.png, -2.png | home, cards of unit B and unit C | unit C with no cell | FR | 100% | unit C's card with the red critical warning; nothing cut
- c23-unitC-onecell-fr-100-01.png, -02.png | "Recycleur" (unit C) | ONE galvanic cell entered (as before the round) | FR | 100% | no critical warning; cell 1 with two infos; "Cellule 2 : non saisie", "Cellule 3 : non saisie"; nothing cut
- c24-home-onecell-fr-100-1.png, -2.png | home, unit C's card | same | FR | 100% | nothing cut

## (d) in French
- d21-levels-fr-100-01.png ... -03.png | "Niveaux des cellules", whole | as shipped | FR | 100% | the cell type headings stay in English ("Galvanic cell", "Solid state sensor"); nothing cut
- d22-level-dialog-fr-100.png | dialog "Millivolts dans l'air" | 9,5 | FR | 100% | nothing
- d23-level-refused-fr-100.png | same | 8,5 typed (INVENTED, below the critical 9 mV), "Enregistrer" touched | FR | 100% | REFUSED: "Avec ce nombre, les niveaux de cette mesure ne seraient plus dans l'ordre."; nothing cut
- d24-level-equal-accepted-fr-100.png | "Niveaux des cellules" | 9 typed (equal to the critical level): ACCEPTED, "Changé par vous", "Valeur fournie : 9,5 mV", "Revenir à la valeur fournie" | FR | 100% | nothing
- d25-level-set-back-fr-100.png | same | after "Revenir à la valeur fournie": 9,5 mV again | FR | 100% | nothing

## (f) An abort before any reading (unit A; cell 1's installation date corrected to 2025-10-01, INVENTED, about 14 months before 2026-12-24)
- f01-cell1-correct-date-en-100.png | "Correct the cell", cell 1 of unit A | installation date 2025-10-01 typed | EN | 100% | nothing
- f02-cell1-screen-old-date-en-100-01.png, -02.png | screen of cell 1 | saved: "Installed 2025-10-01", "Warning: Age limit reached: 12 months from its installation.", "Info from 2026-09-01 / Warning from 2026-10-01" | EN | 100% | nothing cut
- f03-run-step3-age-en-100-1.png, -2.png | new run, step 3 "Check age of sensors" | "Cell 1: 14 months, installed on 2025-10-01" + orange "Warning: Age limit reached: 12 months from its installation." + info (manufacture date missing); cells 2 and 3: "no installation date, so its age cannot be counted." + two infos | EN | 100% | nothing cut
- f04-abort-dialog-en-100.png | "Abort this checklist?" | reason typed "Invented reason: abort before any reading" (INVENTED); no millivolts typed | EN | 100% | nothing
- f05-after-abort-en-100.png | screen of unit A after the abort | | EN | 100% | no message confirms the abort (as in earlier runs)
- f06-history-list-en-100.png | "Past checklists" of unit A | one entry "2026-12-24 01:59 / Predive Checklist / Aborted / Do not dive / 1 warning recorded" | EN | 100% | nothing
- f07-record-aborted-en-100-01.png ... -15.png | the record of the aborted checklist, whole (to "Free notes: nothing entered") | | EN | 100% | step 3: "Cell 1: 14 months, installed on 2025-10-01" with orange "Warning: Age limit reached." (shorter than the run's "...12 months from its installation."); cells 2 and 3 only "no installation date, so its age cannot be counted." (no warning, no info); then the note "These installation dates and ages are computed from the cells as they are recorded today: they are not stored with this checklist."; worksheets empty ("MV:", "/ .21:", "Actual:", "%:" with nothing); nothing cut
- f08-delete-cell2-dialog-en-100.png | screen of cell 2 (no installation date, never read in a run) | "Delete this cell?" "The cell and its dates are deleted. This cannot be undone." | EN | 100% | nothing
- f09-after-delete-cell2-en-100.png | screen of unit A | after "Delete the cell": "Cell 2: not entered" with "Enter cell 2": ALLOWED | EN | 100% | nothing
- f10-unitA-after-delete-cell2-en-100-01.png, -02.png | screen of unit A, whole | cell 1 (old date, warning), cell 2 not entered, cell 3 | EN | 100% | at the end "A checklist is recorded on this unit: it can be archived, not deleted."; nothing cut
- f11-cell1-screen-after-abort-en-100-01.png, -02.png | screen of cell 1 | before trying to delete | EN | 100% | nothing
- f12-delete-cell1-answer-en-100.png | screen of cell 1 | "Delete the cell" touched: the SAME confirmation dialog "Delete this cell? The cell and its dates are deleted. This cannot be undone." is shown first | EN | 100% | the dialog promises a deletion that is then refused
- f13-delete-cell1-after-confirm-en-100.png | screen of cell 1 | after "Delete the cell" in the dialog: the cell is still there | EN | 100% | the answer is drawn BELOW the "Delete the cell" button, outside the visible screen (its box starts at y 1142, the navigation bar at 1164): nothing visible changes until one scrolls
- f14-delete-cell1-refusal-scrolled-en-100.png | same, scrolled | grey box "Values of recorded checklists point to this cell: it cannot be deleted. Remove it instead." | EN | 100% | nothing cut once scrolled
- extra/x-unitA-run-in-progress-fr-100-01.png ... -03.png | screen of unit A with the run in progress (taken by mistake while going to the settings) | | FR | 100% | nothing
