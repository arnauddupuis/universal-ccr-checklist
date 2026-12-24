### Text TX654
- Key: reminderChannelName
- Text: "Cell age reminders"
  - Origin: PROPOSED
  - Origin: REQ "The warning is shown on the home screen, during the checklist and as a notification."
- Shown: Notifications of Android: the name of the channel of the cell age reminders, in the notification settings of Android for the application, given in the language the application shows at each pass of the reminders
- Arnaud:

### Text TX655
- Key: reminderChannelDescription
- Text: "A notification when an O2 cell nears one of its age limits."
  - Origin: PROPOSED
  - Origin: REQ "We need to display a warning when the cells are nearing their end of life."
  - Origin: REQ "The warning is shown on the home screen, during the checklist and as a notification."
- Shown: Notifications of Android: the description of the channel of the cell age reminders, in the notification settings of Android for the application, given in the language the application shows at each pass of the reminders
- Arnaud:

### Text TX656
- Key: reminderTitle
- Text: "{unit}: cell {position} nears an age limit"
  - Origin: PROPOSED
  - Origin: REQ "The warning is shown on the home screen, during the checklist and as a notification."
  - Origin: REQ "The notification is sent once per cell and per limit, when the month before the limit starts."
  - Origin: REQ "It applies to the three age limits (installation, manufacture, solid state)."
- Shown: Notifications of Android: the title of a cell age reminder, a notification of the phone for one installed cell of a unit that is not archived, set once per cell and per age limit for 09:00 local time on the day its time before the limit starts, or posted at once when that moment has passed and the limit is not reached yet; nothing is posted once the limit is reached, nor while the phone does not permit the notifications of the application; touching it opens the screen of the unit; one title for every age limit
- Placeholder {unit}: the name of the unit in which the cell is installed
- Placeholder {position}: the position of the cell in the unit, in the order of the dive computer
- Arnaud:

### Text TX657
- Key: reminderNearingInstallation
- Text: "On {date} it reaches its age limit from its installation."
  - Origin: PROPOSED
  - Origin: REQ "The warning is shown on the home screen, during the checklist and as a notification."
  - Origin: REQ "It applies to the three age limits (installation, manufacture, solid state)."
- Shown: Notifications of Android: the sentence of the text of a cell age reminder, after the word of its level (warningLine or warningAtLeastLine), for an age limit counted from the installation date, when the rules give the day the limit is reached; the number of the limit is not given; an age that is not counted from the manufacture date, a solid state sensor included, is counted from the installation date; the reminder is a notification of the phone for one installed cell of a unit that is not archived, set once per cell and per age limit for 09:00 local time on the day its time before the limit starts, or posted at once when that moment has passed and the limit is not reached yet; nothing is posted once the limit is reached, nor while the phone does not permit the notifications of the application; touching it opens the screen of the unit
- Placeholder {date}: the day the limit is reached, from the dates of the rules, written YYYY-MM-DD
- Arnaud:

### Text TX658
- Key: reminderNearingManufacture
- Text: "On {date} it reaches its age limit from its manufacture."
  - Origin: PROPOSED
  - Origin: REQ "The warning is shown on the home screen, during the checklist and as a notification."
  - Origin: REQ "It applies to the three age limits (installation, manufacture, solid state)."
- Shown: Notifications of Android: the sentence of the text of a cell age reminder, after the word of its level (warningLine or warningAtLeastLine), for an age limit counted from the manufacture date, when the rules give the day the limit is reached; the number of the limit is not given; the reminder is a notification of the phone for one installed cell of a unit that is not archived, set once per cell and per age limit for 09:00 local time on the day its time before the limit starts, or posted at once when that moment has passed and the limit is not reached yet; nothing is posted once the limit is reached, nor while the phone does not permit the notifications of the application; touching it opens the screen of the unit
- Placeholder {date}: the day the limit is reached, from the dates of the rules, written YYYY-MM-DD
- Arnaud:

### Text TX659
- Key: reminderNearingInstallationNoDate
- Text: "It nears its age limit from its installation."
  - Origin: PROPOSED
  - Origin: REQ "The warning is shown on the home screen, during the checklist and as a notification."
  - Origin: REQ "It applies to the three age limits (installation, manufacture, solid state)."
- Shown: Notifications of Android: the sentence of the text of a cell age reminder, after the word of its level (warningLine or warningAtLeastLine), for an age limit counted from the installation date, when the day the limit is reached is not given by the rules (left open by the content sheet); the number of the limit is not given; an age that is not counted from the manufacture date, a solid state sensor included, is counted from the installation date; the reminder is a notification of the phone for one installed cell of a unit that is not archived, set once per cell and per age limit for 09:00 local time on the day its time before the limit starts, or posted at once when that moment has passed and the limit is not reached yet; nothing is posted once the limit is reached, nor while the phone does not permit the notifications of the application; touching it opens the screen of the unit
- Arnaud:

### Text TX660
- Key: reminderNearingManufactureNoDate
- Text: "It nears its age limit from its manufacture."
  - Origin: PROPOSED
  - Origin: REQ "The warning is shown on the home screen, during the checklist and as a notification."
  - Origin: REQ "It applies to the three age limits (installation, manufacture, solid state)."
- Shown: Notifications of Android: the sentence of the text of a cell age reminder, after the word of its level (warningLine or warningAtLeastLine), for an age limit counted from the manufacture date, when the day the limit is reached is not given by the rules (left open by the content sheet); the number of the limit is not given; the reminder is a notification of the phone for one installed cell of a unit that is not archived, set once per cell and per age limit for 09:00 local time on the day its time before the limit starts, or posted at once when that moment has passed and the limit is not reached yet; nothing is posted once the limit is reached, nor while the phone does not permit the notifications of the application; touching it opens the screen of the unit
- Arnaud:

### Text TX661
- Key: reminderEditedLine
- Text: "{text} (limit edited by you)"
  - Origin: PROPOSED
- Shown: Notifications of Android: the sentence of the text of a cell age reminder, with its mark, when the diver edited the number of that age limit in the settings; then put after the word of its level (warningLine or warningAtLeastLine)
- Placeholder {text}: the sentence of the reminder: one of reminderNearingInstallation, reminderNearingManufacture, reminderNearingInstallationNoDate, reminderNearingManufactureNoDate
- Arnaud:

### Text TX662
- Key: timerAlertChannelName
- Text: "Timer alerts"
  - Origin: PROPOSED
  - Origin: REQ "The phone also alerts when the application is in the background or the phone is locked."
- Shown: Notifications of Android: the name of the channel of the alerts of the end of a timer, in the notification settings of Android for the application, given in the language the application shows; the channel of the choice of the sound and the vibration, the default of the settings of the application
- Arnaud:

### Text TX663
- Key: timerAlertChannelDescription
- Text: "An alert at the end of the timer of a checklist step, also when the phone is locked or the application is in the background."
  - Origin: PROPOSED
  - Origin: REQ "the application shows it, vibrates and plays a sound; this behaviour can be modified in the settings."
  - Origin: REQ "The phone also alerts when the application is in the background or the phone is locked."
- Shown: Notifications of Android: the description of the channel of the alerts of the end of a timer, in the notification settings of Android for the application, given in the language the application shows; the channel of the choice of the sound and the vibration, the default of the settings of the application
- Arnaud:

### Text TX664
- Key: timerAlertChannelSoundOnlyName
- Text: "Timer alerts, sound only"
  - Origin: PROPOSED
  - Origin: REQ "the application shows it, vibrates and plays a sound; this behaviour can be modified in the settings."
  - Origin: ANSWER GENERAL R17
- Shown: Notifications of Android: the name of the channel of the alerts of the end of a timer, in the notification settings of Android for the application, given in the language the application shows; the channel used when the settings of the application ask for the sound only
- Arnaud:

### Text TX665
- Key: timerAlertChannelSoundOnlyDescription
- Text: "The alerts at the end of the timer of a checklist step, when the settings of the application ask for the sound only."
  - Origin: PROPOSED
  - Origin: REQ "the application shows it, vibrates and plays a sound; this behaviour can be modified in the settings."
  - Origin: ANSWER GENERAL R17
- Shown: Notifications of Android: the description of the channel of the alerts of the end of a timer, in the notification settings of Android for the application, given in the language the application shows; the channel used when the settings of the application ask for the sound only
- Arnaud:

### Text TX666
- Key: timerAlertChannelVibrationOnlyName
- Text: "Timer alerts, vibration only"
  - Origin: PROPOSED
  - Origin: REQ "the application shows it, vibrates and plays a sound; this behaviour can be modified in the settings."
  - Origin: ANSWER GENERAL R17
- Shown: Notifications of Android: the name of the channel of the alerts of the end of a timer, in the notification settings of Android for the application, given in the language the application shows; the channel used when the settings of the application ask for the vibration only
- Arnaud:

### Text TX667
- Key: timerAlertChannelVibrationOnlyDescription
- Text: "The alerts at the end of the timer of a checklist step, when the settings of the application ask for the vibration only."
  - Origin: PROPOSED
  - Origin: REQ "the application shows it, vibrates and plays a sound; this behaviour can be modified in the settings."
  - Origin: ANSWER GENERAL R17
- Shown: Notifications of Android: the description of the channel of the alerts of the end of a timer, in the notification settings of Android for the application, given in the language the application shows; the channel used when the settings of the application ask for the vibration only
- Arnaud:

### Text TX668
- Key: timerEndTitle
- Text: "End of a timer"
  - Origin: PROPOSED
  - Origin: REQ "the application shows it, vibrates and plays a sound; this behaviour can be modified in the settings."
  - Origin: REQ "The phone also alerts when the application is in the background or the phone is locked."
- Shown: Notifications of Android: the title of the alert of the phone at the end of the timer of a numbered step of a checklist: set with the phone when the timer starts, by the part of the timed step and again by the Run screen when it opens or comes back to the front, and posted at the end of the timer, also when the application is in the background or the phone is locked, on the channel of the choice of the settings of the application; nothing is set when the phone does not permit the notifications or the alarms at an exact time; not written as a line of the Run screen
- Arnaud:

### Text TX669
- Key: timerEndBody
- Text: "Step {number}: {duration} reached."
  - Origin: PROPOSED
  - Origin: REQ "the application shows it, vibrates and plays a sound; this behaviour can be modified in the settings."
  - Origin: REQ "The phone also alerts when the application is in the background or the phone is locked."
- Shown: Notifications of Android: the text of the alert of the phone at the end of the timer of a numbered step of a checklist: set with the phone when the timer starts, by the part of the timed step and again by the Run screen when it opens or comes back to the front, and posted at the end of the timer, also when the application is in the background or the phone is locked, on the channel of the choice of the settings of the application; nothing is set when the phone does not permit the notifications or the alarms at an exact time; not written as a line of the Run screen
- Placeholder {number}: the number of the row of the timed step, as the checklist numbers its rows
- Placeholder {duration}: the duration of the timer of the step, in words (its number and its unit, as the checklist gives them)
- Arnaud:
