### Text TX83
- Key: settingsTitle
- Text: "Settings"
  - Origin: PROPOSED
  - Origin: REQ "Settings with the user's name, its owned CCR units and default one (if only one unit is owned it is the default one), the possibility to select dark/light/system mode, the units (Metric / Imperial) and the language."
- Shown: Settings: the title in the bar at the top of the settings screen, opened from the settings button of the bar of the home screen (homeOpenSettings) and from the button runOpenSettings of a field of a run
- Arnaud:

### Text TX84
- Key: settingsLoading
- Text: "Opening your settings…"
  - Origin: PROPOSED
- Shown: Settings: at the top of the screen, beside a turning wheel, while the name, the units and Metric or Imperial are being read; the theme and the language are shown under it at once
- Arnaud:

### Text TX85
- Key: settingsReadFailed
- Text: "Your settings could not be read."
  - Origin: PROPOSED
- Shown: Settings: at the top of the screen, in a box with the button commonTryAgain, in place of the name, the units and Metric or Imperial when they could not be read or were gone; the theme and the language stay shown and usable; when the data of the diver cannot be opened at all, the box holds dataFailureText instead, without that button
- Arnaud:

### Text TX86
- Key: settingsNameHeader
- Text: "Your name"
  - Origin: PROPOSED
  - Origin: REQ "Settings with the user's name, its owned CCR units and default one (if only one unit is owned it is the default one), the possibility to select dark/light/system mode, the units (Metric / Imperial) and the language."
- Shown: Settings: the heading of the first section, above the field of the diver's name, once the settings are read
- Arnaud:

### Text TX87
- Key: settingsNameLabel
- Text: "Name"
  - Origin: PROPOSED
  - Origin: REQ "Settings with the user's name, its owned CCR units and default one (if only one unit is owned it is the default one), the possibility to select dark/light/system mode, the units (Metric / Imperial) and the language."
- Shown: Settings: the label of the field of the diver's name; the name is saved at each change
- Arnaud:

### Text TX88
- Key: settingsNameOptional
- Text: "Optional"
  - Origin: PROPOSED
- Shown: Settings: the helper line under the field of the diver's name
- Arnaud:

### Text TX89
- Key: settingsUnitsHeader
- Text: "Your units"
  - Origin: PROPOSED
  - Origin: REQ "Settings with the user's name, its owned CCR units and default one (if only one unit is owned it is the default one), the possibility to select dark/light/system mode, the units (Metric / Imperial) and the language."
- Shown: Settings: the heading of the section of the diver's units, after the name, once the settings are read
- Arnaud:

### Text TX90
- Key: settingsNoUnit
- Text: "No unit yet."
  - Origin: PROPOSED
- Shown: Settings: in the section of the units, when the diver has no unit that may be chosen as the default one (the units that are not archived)
- Arnaud:

### Text TX91
- Key: settingsAddUnit
- Text: "Add a unit"
  - Origin: PROPOSED
- Shown: Settings: the button under the list of the units, which opens the creation of a unit; always shown in that section
- Arnaud:

### Text TX92
- Key: settingsArchivedUnits
- Text: "Archived units ({count})"
  - Origin: PROPOSED
- Shown: Settings: the row under the button settingsAddUnit that opens the list of the archived units; shown only when one unit or more is archived
- Placeholder {count}: the number of the diver's archived units
- Arnaud:

### Text TX93
- Key: settingsDefaultHeader
- Text: "Default unit"
  - Origin: PROPOSED
  - Origin: REQ "Settings with the user's name, its owned CCR units and default one (if only one unit is owned it is the default one), the possibility to select dark/light/system mode, the units (Metric / Imperial) and the language."
- Shown: Settings: the small heading of the choice of the default unit, in the section of the units, when the diver has one unit or more that is not archived; with two units or more, also what a screen reader reads as the label of the group of choices
- Arnaud:

### Text TX94
- Key: settingsDefaultOnly
- Text: "{name} is your only unit, so it is the default one."
  - Origin: PROPOSED
  - Origin: REQ "Settings with the user's name, its owned CCR units and default one (if only one unit is owned it is the default one), the possibility to select dark/light/system mode, the units (Metric / Imperial) and the language."
- Shown: Settings: under the heading settingsDefaultHeader, in place of a choice, when the diver has exactly one unit that is not archived
- Placeholder {name}: the name that the diver gave that one unit
- Arnaud:

### Text TX95
- Key: settingsDefaultNoneChosen
- Text: "None chosen: the unit created first is the default one."
  - Origin: PROPOSED
- Shown: Settings: under the choices of the default unit, when the diver has two units or more that are not archived and has chosen none of them as the default one, or the chosen one is archived or deleted
- Arnaud:

### Text TX96
- Key: settingsThemeHeader
- Text: "Theme"
  - Origin: PROPOSED
  - Origin: REQ "Settings with the user's name, its owned CCR units and default one (if only one unit is owned it is the default one), the possibility to select dark/light/system mode, the units (Metric / Imperial) and the language."
- Shown: Settings: the heading of the section of the theme, after the units; also what a screen reader reads as the label of the group of its three choices; shown also while the other settings are read or cannot be
- Arnaud:

### Text TX97
- Key: settingsThemePhone
- Text: "Same as the phone"
  - Origin: PROPOSED
  - Origin: REQ "Settings with the user's name, its owned CCR units and default one (if only one unit is owned it is the default one), the possibility to select dark/light/system mode, the units (Metric / Imperial) and the language."
- Shown: Settings: the first of the three choices of the theme, the one in force when the diver has chosen none
- Arnaud:

### Text TX98
- Key: settingsThemeLight
- Text: "Light"
  - Origin: PROPOSED
  - Origin: REQ "Settings with the user's name, its owned CCR units and default one (if only one unit is owned it is the default one), the possibility to select dark/light/system mode, the units (Metric / Imperial) and the language."
- Shown: Settings: the second of the three choices of the theme
- Arnaud:

### Text TX99
- Key: settingsThemeDark
- Text: "Dark"
  - Origin: PROPOSED
  - Origin: REQ "Settings with the user's name, its owned CCR units and default one (if only one unit is owned it is the default one), the possibility to select dark/light/system mode, the units (Metric / Imperial) and the language."
- Shown: Settings: the third of the three choices of the theme
- Arnaud:

### Text TX100
- Key: settingsNotKept
- Text: "Applied now, but it could not be kept: it will be lost when the application closes."
  - Origin: PROPOSED
- Shown: Settings: in a box under the choices of the theme, under the choices of the language, or under the choices of the end of a timer, when the choice just touched could not be written; the choice stays applied
- Arnaud:

### Text TX101
- Key: settingsMeasurementHeader
- Text: "Metric or Imperial"
  - Origin: REQ "a setting, Metric or Imperial."
- Shown: Settings: the heading of the section Metric or Imperial, after the theme, once the settings are read; also what a screen reader reads as the label of its two choices. Also on Home and on the screen of a unit: the title of the dialog that a touch on a Start button opens before a checklist starts, while Metric or Imperial is not chosen (lib/ui/settings/start_system_choice.dart)
- Arnaud:

### Text TX102
- Key: settingsMetric
- Text: "Metric"
  - Origin: REQ "a setting, Metric or Imperial."
- Shown: Settings: the first of the two choices of the section settingsMeasurementHeader. Also on Home and on the screen of a unit: the first of the two buttons of the dialog asked before a checklist starts while Metric or Imperial is not chosen
- Arnaud:

### Text TX103
- Key: settingsImperial
- Text: "Imperial"
  - Origin: REQ "a setting, Metric or Imperial."
- Shown: Settings: the second of the two choices of the section settingsMeasurementHeader. Also on Home and on the screen of a unit: the second of the two buttons of the dialog asked before a checklist starts while Metric or Imperial is not chosen
- Arnaud:

### Text TX104
- Key: settingsMeasurementNotChosen
- Text: "Not chosen yet."
  - Origin: PROPOSED
- Shown: Settings: under the two choices of the section settingsMeasurementHeader, while the diver has chosen neither; neither choice is then shown selected
- Arnaud:

### Text TX105
- Key: settingsMeasurementNote
- Text: "In this version every pressure is typed and shown in bar, also in Imperial: the Imperial setting only changes depths to feet and weights to pounds (lb). PO2 is always in bar."
  - Origin: PROPOSED
  - Origin: REQ "In the first version every pressure is typed and shown in bar, also in Imperial: the Imperial setting only changes depths to feet and weights to pounds (lb). PO2 is always in bar, even for people using imperial units."
- Shown: Settings: under the two choices of the section settingsMeasurementHeader, always, whatever the choice
- Arnaud:

### Text TX106
- Key: settingsLanguageHeader
- Text: "Language"
  - Origin: PROPOSED
  - Origin: REQ "Settings with the user's name, its owned CCR units and default one (if only one unit is owned it is the default one), the possibility to select dark/light/system mode, the units (Metric / Imperial) and the language."
- Shown: Settings: the heading of the section of the language, after Metric or Imperial; also what a screen reader reads as the label of the group of its choices; shown also while the other settings are read or cannot be
- Arnaud:

### Text TX107
- Key: settingsLanguagePhone
- Text: "Same as the phone ({language})"
  - Origin: PROPOSED
  - Origin: REQ "The application follows the language of the phone."
- Shown: Settings: the first of the six choices of the language, the one that follows the phone; the name in it changes when the phone changes its language
- Placeholder {language}: the name of the language that the application takes from the phone, one of the five names of the keys settingsLanguageEnglish to settingsLanguagePolish; English when the phone is in none of the four other languages
- Arnaud:

### Text TX108
- Key: settingsLanguageEnglish
- Text: "English"
  - Origin: PROPOSED
  - Origin: REQ "English by default, with translations for French, Spanish, German and Polish."
- Shown: Settings: the choice of English among the choices of the language; also the name of the language inside settingsLanguagePhone when the application takes English from the phone
- Arnaud:

### Text TX109
- Key: settingsLanguageFrench
- Text: "Français"
  - Origin: PROPOSED
  - Origin: REQ "English by default, with translations for French, Spanish, German and Polish."
- Shown: Settings: the choice of French among the choices of the language; also the name of the language inside settingsLanguagePhone when the phone is in French
- Arnaud:

### Text TX110
- Key: settingsLanguageSpanish
- Text: "Español"
  - Origin: PROPOSED
  - Origin: REQ "English by default, with translations for French, Spanish, German and Polish."
- Shown: Settings: the choice of Spanish among the choices of the language, followed by the line translationNotice in Spanish; also the name of the language inside settingsLanguagePhone when the phone is in Spanish
- Arnaud:

### Text TX111
- Key: settingsLanguageGerman
- Text: "Deutsch"
  - Origin: PROPOSED
  - Origin: REQ "English by default, with translations for French, Spanish, German and Polish."
- Shown: Settings: the choice of German among the choices of the language, followed by the line translationNotice in German; also the name of the language inside settingsLanguagePhone when the phone is in German
- Arnaud:

### Text TX112
- Key: settingsLanguagePolish
- Text: "Polski"
  - Origin: PROPOSED
  - Origin: REQ "English by default, with translations for French, Spanish, German and Polish."
- Shown: Settings: the choice of Polish among the choices of the language, followed by the line translationNotice in Polish; also the name of the language inside settingsLanguagePhone when the phone is in Polish
- Arnaud:

### Text TX113
- Key: settingsLevelsLink
- Text: "Levels of the cell types"
  - Origin: PROPOSED
  - Origin: REQ "They are a configuration option that the user can edit, with 3 limiting factors:"
- Shown: Settings: the row after the section of the language that opens the Levels screen; always shown
- Arnaud:

### Text TX114
- Key: settingsRemindersHeader
- Text: "Cell age reminders"
  - Origin: PROPOSED
  - Origin: REQ "We need to display a warning when the cells are nearing their end of life. The warning is shown on the home screen, during the checklist and as a notification."
- Shown: Settings: the heading of the section on the reminders of the age of the cells, after the row settingsLevelsLink; always shown
- Arnaud:

### Text TX115
- Key: settingsRemindersText
- Text: "The application can notify you when a cell nears one of its age limits, if the phone allows its notifications. Notifications are turned on or off in the settings of Android; without them, the warnings stay on the home screen and in the checklist."
  - Origin: PROPOSED
  - Origin: REQ "We need to display a warning when the cells are nearing their end of life. The warning is shown on the home screen, during the checklist and as a notification."
- Shown: Settings: the paragraph under the heading settingsRemindersHeader, always shown
- Arnaud:

### Text TX116
- Key: settingsRemindersAllowed
- Text: "Notifications are allowed."
  - Origin: PROPOSED
- Shown: Settings: the line of state of the section on the reminders, under its paragraph, when the phone allows the notifications of the application; no line of state is shown while the permission is not known
- Arnaud:

### Text TX117
- Key: settingsRemindersNotAllowed
- Text: "Notifications are not allowed."
  - Origin: PROPOSED
- Shown: Settings: the line of state of the section on the reminders, under its paragraph, when the phone does not allow the notifications of the application
- Arnaud:

### Text TX118
- Key: settingsRemindersAllow
- Text: "Allow notifications"
  - Origin: PROPOSED
- Shown: Settings: the button of the section on the reminders, under the line of state, while the notifications are not allowed; a touch asks the phone through its own dialog
- Arnaud:

### Text TX119
- Key: settingsRemindersAsking
- Text: "Asking the phone…"
  - Origin: PROPOSED
- Shown: Settings: on the same button as settingsRemindersAllow, in place of its words, while the phone is being asked; the button is disabled until the phone answers
- Arnaud:

### Text TX120
- Key: settingsRemindersRefused
- Text: "Notifications are still not allowed; they are turned on in the notification settings of Android."
  - Origin: PROPOSED
- Shown: Settings: under the button settingsRemindersAllow, while the notifications are not allowed and the application has asked the phone during this run of the application; it stays while a new ask runs and goes when the phone allows them
- Arnaud:

### Text TX121
- Key: settingsRemindersOpenSettings
- Text: "Notification settings of Android"
  - Origin: PROPOSED
- Shown: Settings: the row of the section on the reminders that opens the notification settings of the application in the settings of Android; always shown
- Arnaud:

### Text TX122
- Key: settingsRemindersSettingsFailed
- Text: "The settings of Android could not be opened; they are found in the settings of the phone, under Apps, then CCR Checklist, then Notifications."
  - Origin: PROPOSED
- Shown: Settings: in a box under the row settingsRemindersOpenSettings, when the last touch on that row opened nothing
- Arnaud:

### Text TX123
- Key: settingsTimerEndHeader
- Text: "End of a timer"
  - Origin: REQ "End of a timer:** the application shows it, vibrates and plays a sound; this behaviour can be modified in the settings."
- Shown: Settings: the heading of the section on what the phone does at the end of a timer, after the section on the reminders; also what a screen reader reads as the label of the group of its three choices
- Arnaud:

### Text TX124
- Key: settingsTimerEndText
- Text: "What the application asks the phone to do at the end of a timer. The sound and the vibration cannot both be turned off."
  - Origin: PROPOSED
  - Origin: REQ "End of a timer:** the application shows it, vibrates and plays a sound; this behaviour can be modified in the settings."
  - Origin: ANSWER GENERAL R17
- Shown: Settings: the paragraph under the heading settingsTimerEndHeader, above its three choices, always shown
- Arnaud:

### Text TX125
- Key: settingsTimerEndBoth
- Text: "Sound and vibration"
  - Origin: PROPOSED
  - Origin: REQ "End of a timer:** the application shows it, vibrates and plays a sound; this behaviour can be modified in the settings."
  - Origin: ANSWER GENERAL R17
- Shown: Settings: the first of the three choices of the end of a timer, the one in force when the diver has chosen none
- Arnaud:

### Text TX126
- Key: settingsTimerEndSoundOnly
- Text: "Sound only"
  - Origin: PROPOSED
  - Origin: REQ "End of a timer:** the application shows it, vibrates and plays a sound; this behaviour can be modified in the settings."
  - Origin: ANSWER GENERAL R17
- Shown: Settings: the second of the three choices of the end of a timer
- Arnaud:

### Text TX127
- Key: settingsTimerEndVibrationOnly
- Text: "Vibration only"
  - Origin: PROPOSED
  - Origin: REQ "End of a timer:** the application shows it, vibrates and plays a sound; this behaviour can be modified in the settings."
  - Origin: ANSWER GENERAL R17
- Shown: Settings: the third of the three choices of the end of a timer
- Arnaud:

### Text TX128
- Key: settingsTimerEndSilencedSound
- Text: "The settings of Android have turned off the sound of these alerts. It is changed in the notification settings of Android."
  - Origin: PROPOSED
- Shown: Settings: in a box under the three choices of the end of a timer, when the application reads from Android that the alerts of the choice in force have their sound turned off and their vibration not; read again each time the application comes back to the front; nothing is said when Android cannot be read
- Arnaud:

### Text TX129
- Key: settingsTimerEndSilencedVibration
- Text: "The settings of Android have turned off the vibration of these alerts. It is changed in the notification settings of Android."
  - Origin: PROPOSED
- Shown: Settings: in a box under the three choices of the end of a timer, when the application reads from Android that the alerts of the choice in force have their vibration turned off and their sound not; read again each time the application comes back to the front
- Arnaud:

### Text TX130
- Key: settingsTimerEndSilencedBoth
- Text: "The settings of Android have turned off the sound and the vibration of these alerts. They are changed in the notification settings of Android."
  - Origin: PROPOSED
- Shown: Settings: in a box under the three choices of the end of a timer, in place of settingsTimerEndSilencedSound and settingsTimerEndSilencedVibration, when the application reads from Android that the alerts of the choice in force have both their sound and their vibration turned off; read again each time the application comes back to the front
- Arnaud:

### Text TX131
- Key: settingsTimerEndSoundGiven
- Text: "The settings of Android have given a sound to these alerts, which were chosen as vibration only. It is changed in the notification settings of Android."
  - Origin: PROPOSED
- Shown: Settings: in the same box under the three choices of the end of a timer, on a line of its own, when the application reads from Android that a sound was given to the alerts of the choice vibration only, the choice in force; read again each time the application comes back to the front
- Arnaud:

### Text TX132
- Key: settingsTimerEndImportanceLowered
- Text: "The settings of Android have lowered the importance of these alerts below the level at which Android shows them over the screen. It is changed in the notification settings of Android."
  - Origin: PROPOSED
- Shown: Settings: in the same box under the three choices of the end of a timer, on a line of its own, when the application reads from Android that the importance of the alerts of the choice in force was lowered; read again each time the application comes back to the front
- Arnaud:

### Text TX133
- Key: settingsRedoHeader
- Text: "Offer to redo the positive check"
  - Origin: PROPOSED
  - Origin: REQ "We can offer to redo the positive check (the negative one is going to be false, because the unit is still full of oxygen). The offer appears after 6 hours by default (or else we might bug the cave divers, who often have a long walk to their dive site), on every checklist that has a positive check."
- Shown: Settings: the heading of the section on the delay of the offer to redo the positive check, after the section on the end of a timer
- Arnaud:

### Text TX134
- Key: settingsRedoText
- Text: "A checklist in progress that is opened again after this delay with no change offers to redo the positive check."
  - Origin: PROPOSED
  - Origin: REQ "We can offer to redo the positive check (the negative one is going to be false, because the unit is still full of oxygen). The offer appears after 6 hours by default (or else we might bug the cave divers, who often have a long walk to their dive site), on every checklist that has a positive check."
- Shown: Settings: the paragraph under the heading settingsRedoHeader, above the list of the delays, always shown
- Arnaud:

### Text TX135
- Key: settingsRedoLabel
- Text: "Delay"
  - Origin: PROPOSED
  - Origin: REQ "We can offer to redo the positive check (the negative one is going to be false, because the unit is still full of oxygen). The offer appears after 6 hours by default (or else we might bug the cave divers, who often have a long walk to their dive site), on every checklist that has a positive check."
  - Origin: ANSWER GENERAL R18
- Shown: Settings: the label of the list of the delays of the offer to redo the positive check; the list holds the default, each whole hour (named by the key redoHours) and off
- Arnaud:

### Text TX136
- Key: settingsRedoDefault
- Text: "Default ({delay})"
  - Origin: PROPOSED
  - Origin: REQ "We can offer to redo the positive check (the negative one is going to be false, because the unit is still full of oxygen). The offer appears after 6 hours by default (or else we might bug the cave divers, who often have a long walk to their dive site), on every checklist that has a positive check."
- Shown: Settings: the first entry of the list of the delays, the one in force when the diver has set none, when the delay of the general rule GR3 of the cell types file can be read now
- Placeholder {delay}: the delay of the general rule GR3 of the cell types file as it applies now: its number with the decimal mark of the phone and all its decimals, and its unit in words (by the key redoHours, timerMinutes or timerSeconds, as the file gives the unit)
- Arnaud:

### Text TX137
- Key: settingsRedoDefaultNotKnown
- Text: "Default"
  - Origin: PROPOSED
- Shown: Settings: the first entry of the list of the delays, in place of settingsRedoDefault, when the delay of the general rule GR3 cannot be read now
- Arnaud:

### Text TX138
- Key: settingsRedoOff
- Text: "Off: the offer never appears"
  - Origin: PROPOSED
  - Origin: ANSWER GENERAL R18
- Shown: Settings: the last entry of the list of the delays of the offer to redo the positive check
- Arnaud:

### Text TX139
- Key: settingsRedoNotKept
- Text: "This delay could not be kept: the checklists still use the one kept before."
  - Origin: PROPOSED
- Shown: Settings: in a box under the list of the delays, when the delay just chosen could not be written; the list shows the choice until the screen is closed
- Arnaud:

### Text TX140
- Key: settingsAboutLink
- Text: "About"
  - Origin: PROPOSED
  - Origin: ANSWER GENERAL U11
- Shown: Settings: the last row of the screen, which opens the About screen of the application; always shown
- Arnaud:
