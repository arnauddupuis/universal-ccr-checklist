# Pictures of the run k19-device (package 177dc6a, versionCode 1163), 2026-12-24 UTC
Device: Genymotion Cloud Android 16, 570x1230 px, 220 dpi. 100% = font_scale 1.0; 200% = font_scale 2.0 (Android's largest step). FR = per-app language fr-FR (`cmd locale set-app-locales`). Every typed value is INVENTED.
File | screen | state | language | text size | anything that looks wrong

## Fresh install, the settings choices (point 2)
- f00-fresh-disclaimer-en-100.png | disclaimer | fresh install, first start | EN | 100% | nothing
- s01-settings-sound-only-chosen-en-100.png | Settings, End of a timer | "Sound only" chosen | EN | 100% | nothing
- s02-settings-vibration-only-chosen-en-100.png | same | "Vibration only" chosen | EN | 100% | nothing

## What Android changed (point 3)
- s03-vibonly-baseline-noline-en-100.png | Settings | Vibration only in force, channel untouched | EN | 100% | no line (as expected)
- s04-android-channel-vibonly-before-en-100.png | Android's page "Timer alerts, vibration only" | as created: Default, Pop on screen on, Sound None | EN | 100% | Android screen; no Vibration switch (no vibrator)
- s05-android-channel-vibonly-silent-en-100.png | same | "Silent" touched | EN | 100% | Android screen
- s06-android-channel-vibonly-default-en-100.png | same | then "Default": Pop on screen off, Sound "Default notification sound" | EN | 100% | Android screen
- s07-vibonly-soundgiven-lowered-en-100-01, -02.png | Settings | vib-only: importance 3 + sound | EN | 100% | the two lines (sound given; importance lowered) in one grey box; nothing cut
- s08-vibonly-soundgiven-lowered-en-200-01 … -05.png | Settings | same | EN | 200% | box on 3 screens of scroll; nothing cut, no overlap
- s09-vibonly-soundgiven-lowered-fr-200-01 … -04.png | Réglages | same | FR | 200% | nothing cut
- s10-vibonly-soundgiven-lowered-fr-100-01, -02.png | Réglages | same | FR | 100% | -01 ends with the box cut by the screen edge (scroll position, -02 shows it whole); nothing else
- s11-soundonly-baseline-noline-en-100.png | Settings | Sound only in force, channel untouched | EN | 100% | no line
- s12-android-channel-soundonly-silent-en-100.png | Android's page "Timer alerts, sound only" | "Silent" | EN | 100% | Android screen
- s13-android-channel-soundonly-default-en-100.png | same | then "Default" (Pop on screen off) | EN | 100% | Android screen
- s14-soundonly-lowered-en-100.png | Settings | sound-only: importance 3 | EN | 100% | only the importance line; nothing cut
- s15-soundonly-lowered-en-200-01 … -04.png | Settings | same | EN | 200% | nothing cut
- s16-sav-baseline-noline-en-100.png | Settings | Sound and vibration in force, untouched | EN | 100% | no line
- s17-android-channel-timerend-silent-en-100.png | Android's page "Timer alerts" | "Silent" alone | EN | 100% | Android screen
- s18-sav-silent-sound-lowered-en-100.png | Settings | timer-end importance 2 | EN | 100% | the sound line ("turned off the sound") and the importance line; nothing cut
- s19-android-channel-timerend-restored-en-100.png | Android's page "Timer alerts" | Default + Pop on screen on (importance 4) | EN | 100% | Android screen
- s20-android-channel-soundonly-restored-en-100.png | Android's page "sound only" | Pop on screen on (importance 4) | EN | 100% | Android screen
- s21-android-sound-picker-none-en-100.png | Android's sound picker of "vibration only" | None selected | EN | 100% | Android screen
- s22-android-channel-vibonly-restored-en-100.png | Android's page "vibration only" | importance 4, Sound None | EN | 100% | Android screen
- s23-restored-noline-sound-and-vibration / -sound-only / -vibration-only-en-100.png | Settings | after the restore, each choice | EN | 100% | no line for any choice

## The refusal to delete a cell (point 4)
- c01-cell1-correct-date-en-100.png | Correct the cell, cell 1 | installation date 2025-10-01 typed (INVENTED) | EN | 100% | the keyboard's bar covers the bottom of "Save the cell" (keyboard shown; not the app)
- c02-cell1-screen-old-date-en-100.png | screen of cell 1 | saved: "Warning: Age limit reached: 12 months from its installation." | EN | 100% | nothing
- c03-run-step3-age-en-100.png | new run, step 3 | "Cell 1: 14 months, installed on 2025-10-01" + warning | EN | 100% | nothing
- c04-abort-dialog-en-100.png | Abort this checklist? | reason "Invented reason K19 abort before any reading", no millivolts | EN | 100% | nothing
- c05-history-list-en-100.png | Past checklists | "2026-12-24 06:14 / Aborted / Do not dive / 1 warning recorded" | EN | 100% | nothing
- r01-cell1-before-delete-en-100.png | screen of cell 1, end | before Delete | EN | 100% | nothing
- r02-delete-confirm-dialog-en-100.png | "Delete this cell?" | | EN | 100% | the dialog promises a deletion that is then refused (seen before, package 17 f12)
- r03-refusal-after-confirm-1-en-100.png | screen of cell 1 | right after the 1st confirm, no scroll | EN | 100% | refusal box IN VIEW, whole, above the navigation bar
- r04-scrolled-refusal-hidden-en-100.png | same | scrolled: box hidden, "Delete the cell" at the bottom | EN | 100% | nothing
- r05-refusal-after-confirm-2-en-100.png | same | right after the 2nd confirm | EN | 100% | refusal IN VIEW again, button visible
- r11-cell1-before-delete-en-200.png | screen of cell 1, end | before Delete | EN | 200% | nothing
- r12-delete-confirm-dialog-en-200.png | "Delete this cell?" | | EN | 200% | nothing cut
- r13-refusal-after-confirm-1-en-200.png | screen of cell 1 | right after the 1st confirm | EN | 200% | refusal box IN VIEW, whole (5 lines), above the navigation bar
- r14-scrolled-refusal-hidden-en-200.png | same | scrolled: box hidden, button at the bottom | EN | 200% | nothing
- r15-refusal-after-confirm-2-en-200.png | same | right after the 2nd confirm | EN | 200% | refusal IN VIEW again, button visible
- r21-remove-date-refused-en-100.png | Remove the cell | removal date 2025-01-01 (INVENTED, before the installation) | EN | 100% | "This date is before 2025-10-01." under the field; a field check, not the outcome box

## The package he has, then the new one (point 5)
- u00-old-disclaimer-en-100.png | disclaimer | e231f67 fresh | EN | 100% | nothing
- u01-old-run-step26-en-100.png | run, step 26 | e231f67 | EN | 100% | nothing
- u02-old-run-before-update-en-100.png | run, step 26 after its end | e231f67, before the update | EN | 100% | nothing
- u03-new-disclaimer-after-update-en-100.png | disclaimer | new package after `install -r` | EN | 100% | nothing
- u04-new-after-accept-en-100.png | run screen | the run kept (0/34, 06:21) | EN | 100% | nothing
- u05-new-home-after-update-en-100.png | home | "Checklist in progress … Invented-K19-Unit-Old", unit and cells | EN | 100% | nothing
- u06-new-settings-default-choice-en-100.png | Settings | "Sound and vibration" checked, no line | EN | 100% | nothing
