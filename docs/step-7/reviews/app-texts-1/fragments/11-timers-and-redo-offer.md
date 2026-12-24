### Text TX510
- Key: timerStart
- Text: "Start timer"
  - Origin: PROPOSED
  - Origin: REQ "They are in scope: the application shows the duration of the test and offers a button to run a timer if the user wants to."
- Shown: Timers: the label of the button that starts the timer of a timed step, on the run screen while the checklist is in progress, before the timer was started; the button is drawn first, right under the duration
- Arnaud:

### Text TX511
- Key: timerStartOf
- Text: "Start the timer of step {number}"
  - Origin: PROPOSED
  - Origin: REQ "They are in scope: the application shows the duration of the test and offers a button to run a timer if the user wants to."
- Shown: Timers: not drawn; what a screen reader reads for the button of TX510, when the row has a number (a row with no number gets the words of TX510)
- Placeholder {number}: the number that the diver reads beside the row of the timed step: its place among the steps and reminders of the list, from 1
- Arnaud:

### Text TX512
- Key: timerStop
- Text: "Stop"
  - Origin: PROPOSED
- Shown: Timers: the label of the button that stops a running timer, on the run screen while the checklist is in progress, while the timer runs or keeps going after its end, in the place of the button of TX510
- Arnaud:

### Text TX513
- Key: timerStopOf
- Text: "Stop the timer of step {number}"
  - Origin: PROPOSED
- Shown: Timers: not drawn; what a screen reader reads for the button of TX512, when the row has a number (a row with no number gets the words of TX512)
- Placeholder {number}: the number that the diver reads beside the row of the timed step: its place among the steps and reminders of the list, from 1
- Arnaud:

### Text TX514
- Key: timerKeepGoing
- Text: "Keep going"
  - Origin: PROPOSED
  - Origin: REQ "Where a duration is a maximum, the possibility to keep going is not offered."
- Shown: Timers: the label of a button shown once the end of a timer is recorded, on the run screen while the checklist is in progress, only when the duration of the step offers to keep going (never on a maximum); beside the button of TX516
- Arnaud:

### Text TX515
- Key: timerKeepGoingOf
- Text: "Keep going with the timer of step {number}"
  - Origin: PROPOSED
  - Origin: REQ "Where a duration is a maximum, the possibility to keep going is not offered."
- Shown: Timers: not drawn; what a screen reader reads for the button of TX514, when the row has a number (a row with no number gets the words of TX514)
- Placeholder {number}: the number that the diver reads beside the row of the timed step: its place among the steps and reminders of the list, from 1
- Arnaud:

### Text TX516
- Key: timerRunAgain
- Text: "Run again"
  - Origin: PROPOSED
- Shown: Timers: the label of the button that starts the timer again, on the run screen while the checklist is in progress, after the end of the timer, after a stop, and when the write of the end failed
- Arnaud:

### Text TX517
- Key: timerRunAgainOf
- Text: "Run the timer of step {number} again"
  - Origin: PROPOSED
- Shown: Timers: not drawn; what a screen reader reads for the button of TX516, when the row has a number (a row with no number gets the words of TX516)
- Placeholder {number}: the number that the diver reads beside the row of the timed step: its place among the steps and reminders of the list, from 1
- Arnaud:

### Text TX518
- Key: timerSaving
- Text: "Saving…"
  - Origin: PROPOSED
- Shown: Timers: in the place of the label of a button of the timer (TX510, TX512, TX514 or TX516), and read by a screen reader, while the write of that button runs; the button takes no touch then
- Arnaud:

### Text TX519
- Key: timerSeconds
- Text: "{number} s"
  - Origin: PROPOSED
  - Origin: REQ "They are in scope: the application shows the duration of the test and offers a button to run a timer if the user wants to."
- Shown: Timers: the duration of a timed step whose checklist file gives it in seconds, inside the duration line (TX521, TX522) and the time held (TX533); also on the run screen inside the offer to redo the positive check (TX547) when the delay is in seconds; also on Settings, in the default choice of the delay of that offer; also in the notification of Android at the end of a timer
- Placeholder {number}: the number of seconds as the frozen checklist file gives it (for the offer, the number of the delay of its general rule in the cell types file), with all its decimals, never rounded, and the decimal mark of the phone's region
- Arnaud:

### Text TX520
- Key: timerMinutes
- Text: "{number} min"
  - Origin: PROPOSED
  - Origin: REQ "They are in scope: the application shows the duration of the test and offers a button to run a timer if the user wants to."
- Shown: Timers: the duration of a timed step whose checklist file gives it in minutes, inside the duration line (TX521, TX522) and the time held (TX533); also on the run screen inside the offer to redo the positive check (TX547) when the delay is in minutes; also on Settings, in the default choice of the delay of that offer; also in the notification of Android at the end of a timer
- Placeholder {number}: the number of minutes as the frozen checklist file gives it (for the offer, the number of the delay of its general rule in the cell types file), with all its decimals, never rounded, and the decimal mark of the phone's region
- Arnaud:

### Text TX521
- Key: timerDurationMinimum
- Text: "Duration: {duration}, minimum."
  - Origin: PROPOSED
  - Origin: REQ "They are in scope: the application shows the duration of the test and offers a button to run a timer if the user wants to."
- Shown: Timers: the first line of the timer of a timed step whose duration is a minimum, always shown: on the run screen, in a checklist in progress or closed, and in a record of History
- Placeholder {duration}: the duration of the timed step as its frozen checklist file gives it, its number with its unit, in the words of TX519 or TX520
- Arnaud:

### Text TX522
- Key: timerDurationMaximum
- Text: "Duration: {duration}, maximum."
  - Origin: PROPOSED
  - Origin: REQ "They are in scope: the application shows the duration of the test and offers a button to run a timer if the user wants to."
  - Origin: REQ "Where a duration is a maximum, the possibility to keep going is not offered."
- Shown: Timers: the first line of the timer of a timed step whose duration is a maximum, always shown: on the run screen, in a checklist in progress or closed, and in a record of History
- Placeholder {duration}: the duration of the timed step as its frozen checklist file gives it, its number with its unit, in the words of TX519 or TX520
- Arnaud:

### Text TX523
- Key: timerDurationDefault
- Text: "This is the default duration."
  - Origin: PROPOSED
- Shown: Timers: under the duration line (TX521 or TX522), when the duration of the step comes from a general rule of the cell types file and not from its row; on the run screen and in a record of History
- Arnaud:

### Text TX524
- Key: timerKeepGoingNotDecided
- Text: "Whether the timer may keep going is not decided yet (question {question})."
  - Origin: PROPOSED
- Shown: Timers: a neutral box under the duration line, when the content sheet has not decided whether the timer of the step may keep going; no button of TX514 is offered then; on the run screen and in a record of History
- Placeholder {question}: the identifier of the question of the content sheet that the value waits for, as the frozen checklist file writes it
- Arnaud:

### Text TX525
- Key: timerNotDecided
- Text: "The duration is not decided yet (question {question}): no timer can be run."
  - Origin: PROPOSED
- Shown: Timers: a neutral box in the place of the timer, when the duration of the step (or its role) waits for a question of its content sheet; no button is drawn; on the run screen and in a record of History
- Placeholder {question}: the identifier of the question of the content sheet that the value waits for, as the frozen checklist file writes it
- Arnaud:

### Text TX526
- Key: timerCannotBeRead
- Text: "The duration cannot be read: no timer can be run."
  - Origin: PROPOSED
- Shown: Timers: a neutral box in the place of the timer, when the duration of the step cannot be read for a reason that is not a question; no button is drawn; on the run screen and in a record of History
- Arnaud:

### Text TX527
- Key: timerNotSupportedRoles
- Text: "This version cannot time this step: it has several roles."
  - Origin: PROPOSED
- Shown: Timers: a neutral box in the place of the timer, when the row of the timed step has several roles, which this version cannot time; no button is drawn; on the run screen and in a record of History
- Arnaud:

### Text TX528
- Key: timerNotSupportedPrecision
- Text: "This version cannot time this step: its duration is not a whole number of milliseconds."
  - Origin: PROPOSED
- Shown: Timers: a neutral box in the place of the timer, when the duration of the step is not a whole number of milliseconds; no button is drawn; on the run screen and in a record of History
- Arnaud:

### Text TX529
- Key: timerNotSupportedTooLong
- Text: "This version cannot time this step: its duration is too long."
  - Origin: PROPOSED
- Shown: Timers: a neutral box in the place of the timer, when the duration of the step is too long for this version; no button is drawn; on the run screen and in a record of History
- Arnaud:

### Text TX530
- Key: timerLeft
- Text: "{time} left"
  - Origin: PROPOSED
- Shown: Timers: in large letters under the button of TX512, on the run screen while the checklist is in progress and the timer runs, above a bar that fills
- Placeholder {time}: the time left before the end of the timer, as minutes and seconds, m:ss, or hours, minutes and seconds, h:mm:ss, from one hour, rounded up to the whole second so that it never reads zero while time remains
- Arnaud:

### Text TX531
- Key: timerKeepingGoing
- Text: "Keeping going: {time}"
  - Origin: PROPOSED
- Shown: Timers: in large letters under the button of TX512, on the run screen while the checklist is in progress and the timer keeps going after its end (the diver touched the button of TX514)
- Placeholder {time}: the time since the start of the timer, as minutes and seconds, m:ss, or hours, minutes and seconds, h:mm:ss, from one hour, cut to the whole second
- Arnaud:

### Text TX532
- Key: timerReached
- Text: "Time reached: {time}."
  - Origin: PROPOSED
  - Origin: REQ "**End of a timer:** the application shows it, vibrates and plays a sound; this behaviour can be modified in the settings."
- Shown: Timers: under the buttons, on the run screen while the checklist is in progress, once the timer reached its end; read by a screen reader as it appears
- Placeholder {time}: the duration of the timer, as minutes and seconds, m:ss, or hours, minutes and seconds, h:mm:ss, from one hour
- Arnaud:

### Text TX533
- Key: timerHeldOf
- Text: "Held {held} of {duration}."
  - Origin: PROPOSED
  - Origin: REQ "The time a test was really held is recorded."
- Shown: Timers: the time held of a stopped timer: on the run screen while the checklist is in progress, under the button of TX516 and read by a screen reader as it appears; and as what is stored, in a closed checklist on the run screen and in a record of History
- Placeholder {held}: the time held as recorded, as minutes and seconds, m:ss, or hours, minutes and seconds, h:mm:ss, from one hour, cut to the whole second, never rounded up
- Placeholder {duration}: the duration of the timed step as its frozen checklist file gives it, its number with its unit, in the words of TX519 or TX520
- Arnaud:

### Text TX534
- Key: timerNotRun
- Text: "The timer was not run."
  - Origin: PROPOSED
- Shown: Timers: in a closed checklist on the run screen and in a record of History, under the duration line, when the timer of the step was never started
- Arnaud:

### Text TX535
- Key: timerNoTimeHeld
- Text: "No time held was recorded."
  - Origin: PROPOSED
- Shown: Timers: in a closed checklist on the run screen and in a record of History, under the duration line, when the timer of the step was started and no time held is stored
- Arnaud:

### Text TX536
- Key: timerClockMovedBack
- Text: "The clock of the phone went back before the start of the timer: the time shown may be wrong."
  - Origin: PROPOSED
- Shown: Timers: a neutral box under the bar of a running timer, on the run screen while the checklist is in progress, when the clock of the phone is before the start of the timer; the time elapsed is then counted as zero
- Arnaud:

### Text TX537
- Key: timerStoppedEarly
- Text: "The test was stopped before its duration."
  - Origin: PROPOSED
  - Origin: REQ "A timed test stopped before its duration is recorded and is a warning; this includes the pre-breathe."
- Shown: Timers: in a box under the timer, after the word of its level, joined to it by the line warningLine (or warningAtLeastLine for a warning at least that level), in the colours of that level, when a timed test was stopped before its duration; the level comes from the rules; on the run screen and in a record of History
- Arnaud:

### Text TX538
- Key: timerWarningOther
- Text: "A warning about this timer."
  - Origin: PROPOSED
- Shown: Timers: in a box under the timer, after the word of its level, joined to it by the line warningLine (or warningAtLeastLine for a warning at least that level), in the colours of that level, when the rules place on a timer a warning whose cause is not the time held; on the run screen and in a record of History
- Arnaud:

### Text TX539
- Key: timerNotJudgedQuestion
- Text: "The time held is not judged: not decided yet (question {question})."
  - Origin: PROPOSED
- Shown: Timers: a neutral box under the timer, when the time held cannot be judged because the rules wait for a question of the content sheet; on the run screen and in a record of History
- Placeholder {question}: the identifier of the question of the content sheet that the value waits for, as the frozen checklist file writes it
- Arnaud:

### Text TX540
- Key: timerNotJudged
- Text: "The time held cannot be judged."
  - Origin: PROPOSED
- Shown: Timers: a neutral box under the timer, when the time held cannot be judged for a reason that is not a question; on the run screen and in a record of History
- Arnaud:

### Text TX541
- Key: timerReachNotAvailable
- Text: "The phone will not sound, vibrate or alert at the end of a timer: this version shows the end on this screen only."
  - Origin: PROPOSED
  - Origin: REQ "The phone also alerts when the application is in the background or the phone is locked."
- Shown: Timers: a neutral box at the bottom of the timer of a timed step, on the run screen while the checklist is in progress, when this build alerts through nothing of the phone; never in a closed checklist or a record
- Arnaud:

### Text TX542
- Key: timerReachNotificationsRefused
- Text: "The phone will not sound, vibrate or alert at the end of a timer, also when it is locked or the application is in the background: notifications are not allowed."
  - Origin: PROPOSED
  - Origin: REQ "The phone also alerts when the application is in the background or the phone is locked."
- Shown: Timers: a neutral box at the bottom of the timer of a timed step, on the run screen while the checklist is in progress, when the diver has not allowed the notifications; with the button of TX544; never in a closed checklist or a record
- Arnaud:

### Text TX543
- Key: timerReachExactAlarmsRefused
- Text: "The phone will not alert at the end of a timer when it is locked or the application is in the background: alarms at an exact time are not allowed."
  - Origin: PROPOSED
  - Origin: REQ "The phone also alerts when the application is in the background or the phone is locked."
- Shown: Timers: a neutral box at the bottom of the timer of a timed step, on the run screen while the checklist is in progress, when the alarms at an exact time are not allowed; with the button of TX545; never in a closed checklist or a record
- Arnaud:

### Text TX544
- Key: timerAllowNotifications
- Text: "Allow notifications"
  - Origin: PROPOSED
- Shown: Timers: the button inside the box of TX542; it asks the phone for the permission of notifications
- Arnaud:

### Text TX545
- Key: timerAllowExactAlarms
- Text: "Allow exact alarms"
  - Origin: PROPOSED
- Shown: Timers: the button inside the box of TX543; it opens the screen of the phone where alarms at an exact time are allowed
- Arnaud:

### Text TX546
- Key: timerReachAlertsWhenLocked
- Text: "The phone will alert at the end of a timer, also when it is locked or the application is in the background."
  - Origin: PROPOSED
  - Origin: REQ "The phone also alerts when the application is in the background or the phone is locked."
- Shown: Timers: a plain line at the bottom of the timer of a timed step, in the place of TX541, TX542 and TX543, on the run screen while the checklist is in progress, when the phone allows the notifications and the alarms at an exact time; never in a closed checklist or a record
- Arnaud:

### Text TX547
- Key: redoOffer
- Text: "This checklist was last changed {delay} ago or more. The earlier ticks stay as they are. The positive check can be done again."
  - Origin: PROPOSED
  - Origin: REQ "When a checklist is reopened after a long pause, the earlier ticks stay as they are, and it reopens where it was left."
  - Origin: REQ "We can offer to redo the positive check (the negative one is going to be false, because the unit is still full of oxygen)."
  - Origin: REQ "The offer appears after 6 hours by default (or else we might bug the cave divers, who often have a long walk to their dive site), on every checklist that has a positive check."
- Shown: Timers: the sentence of the box of the offer to redo the positive check, in the colours of an info, at the top of the run screen above the list, read by a screen reader as it appears; shown when the run screen opens on a checklist in progress, or the application comes back to the front with it, and the last change made in the checklist is the delay of the general rule GR3 of the cell types file ago or more; it goes at either of its buttons (TX548, TX549) and at a change made in the checklist
- Placeholder {delay}: the delay of the general rule GR3 read from the cell types file frozen with the checklist, its number with its unit, in the words of TX519, TX520 or TX550
- Arnaud:

### Text TX548
- Key: redoGoToCheck
- Text: "Go to the positive check"
  - Origin: PROPOSED
  - Origin: REQ "We can offer to redo the positive check (the negative one is going to be false, because the unit is still full of oxygen)."
- Shown: Timers: the first button of the box of TX547, at the top of the run screen; it brings the first row of the positive check into view, makes the box go until the run screen is opened again, and changes nothing in the checklist
- Arnaud:

### Text TX549
- Key: redoNotNow
- Text: "Not now"
  - Origin: PROPOSED
- Shown: Timers: the second button of the box of TX547, at the top of the run screen; it makes the box go until the run screen is opened again, and changes nothing in the checklist
- Arnaud:

### Text TX550
- Key: redoHours
- Text: "{number} h"
  - Origin: PROPOSED
  - Origin: REQ "The offer appears after 6 hours by default (or else we might bug the cave divers, who often have a long walk to their dive site), on every checklist that has a positive check."
- Shown: Timers: inside the sentence of TX547, when the delay of the general rule GR3 of the cell types file is in hours; also on Settings, as each choice in whole hours of the delay of the offer to redo the positive check, and in its default choice when that delay is in hours
- Placeholder {number}: in the offer, and in the default choice on Settings, the number of hours of the general rule GR3 as the cell types file gives it, with all its decimals, never rounded, and the decimal mark of the phone's region; in the other choices on Settings, a whole number of hours of that choice
- Arnaud:
