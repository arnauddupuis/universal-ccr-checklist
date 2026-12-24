### Text TX670
- Key: reminderListScreenTitle
- Text: "Reminder list"
  - Origin: PROPOSED
  - Origin: REQ "It is shown after the checklist is completed, and it can be shown at any time from the unit."
- Shown: Reminder lists: the title in the bar of the screen of one reminder list, opened from its row on the screen of a unit (reminderListsHeader), at any time, also while a checklist is in progress
- Arnaud:

### Text TX671
- Key: reminderListLoading
- Text: "Opening the reminder list…"
  - Origin: PROPOSED
- Shown: Reminder lists: with a progress circle while the screen of a reminder list reads it
- Arnaud:

### Text TX672
- Key: reminderListReadFailed
- Text: "This reminder list could not be read."
  - Origin: PROPOSED
- Shown: Reminder lists: when the screen of a reminder list could not read it, with a button that tries again
- Arnaud:

### Text TX673
- Key: reminderListGone
- Text: "This reminder list can no longer be shown: the application no longer has it, or its unit was deleted."
  - Origin: PROPOSED
- Shown: Reminder lists: alone on the screen of a reminder list that the installed application no longer has, or whose unit was deleted
- Arnaud:

### Text TX674
- Key: reminderListSectionNotDecided
- Text: "Section title not decided yet"
  - Origin: PROPOSED
- Shown: Reminder lists: in place of the title of a section of a reminder list that its content sheet leaves undecided; on the screen of a reminder list and, under the closing lines, on the screen after a completion
- Arnaud:

### Text TX675
- Key: reminderListTextNotDecided
- Text: "Text not decided yet"
  - Origin: PROPOSED
- Shown: Reminder lists: in place of a part of the text of a row of a reminder list, or of an application text shown with that row, that its content sheet leaves undecided; on the screen of a reminder list and, under the closing lines, on the screen after a completion
- Arnaud:

### Text TX676
- Key: reminderListNumbered
- Text: "{number}. {text}"
  - Origin: PROPOSED
  - Origin: REQ "A reminder list is text only in the first version: it has no ticks and nothing is recorded for it."
- Shown: Reminder lists: a row of kind reminder that has a number, on the screen of a reminder list and, under the closing lines, on the screen after a completion; a row with no number, or of another kind, is shown by its text alone
- Placeholder {number}: the number of the row, as the run screen numbers the rows of a list
- Placeholder {text}: the text of the row in the language of the list, its parts one after the other, with reminderListTextNotDecided for a part not decided
- Arnaud:

### Text TX677
- Key: reminderListAppliesNotDecided
- Text: "Whether this line applies to this unit is not decided yet."
  - Origin: PROPOSED
- Shown: Reminder lists: in a box with no level under a row of a reminder list whose hardware its content sheet leaves undecided, the row itself being shown; on the screen of a reminder list and, under the closing lines, on the screen after a completion
- Arnaud:

### Text TX678
- Key: reminderListsHeader
- Text: "Reminder lists"
  - Origin: PROPOSED
  - Origin: REQ "It is shown after the checklist is completed, and it can be shown at any time from the unit."
- Shown: Reminder lists: on the screen of a unit, under its checklists, the heading of the rows that open its reminder lists, one row per list by its title; not shown while they are read, nor when its model has none
- Arnaud:

### Text TX679
- Key: reminderListsReadFailed
- Text: "The reminder lists could not be read."
  - Origin: PROPOSED
- Shown: Reminder lists: in a box with no level, with the button commonTryAgain under it, on the screen of a unit when its reminder lists could not be read, and on the screen after a completion when the reminder lists that follow the completed list could not be read
- Arnaud:

### Text TX680
- Key: reminderListTimerHeader
- Text: "Timer"
  - Origin: PROPOSED
  - Origin: REQ "A timer is offered with the reminders, as a general tool: the diver can start it from the reminder screen, it is not tied to a step and nothing is recorded."
- Shown: Reminder lists: the heading of the timer, under the reminder list on its screen, and under the reminder lists on the screen after a completion when a reminder list follows the completed list
- Arnaud:

### Text TX681
- Key: reminderListTimerNote
- Text: "This timer is not tied to a step, and nothing of it is recorded."
  - Origin: PROPOSED
  - Origin: REQ "A timer is offered with the reminders, as a general tool: the diver can start it from the reminder screen, it is not tied to a step and nothing is recorded."
- Shown: Reminder lists: under reminderListTimerHeader, wherever the timer is shown
- Arnaud:

### Text TX682
- Key: reminderListTimerStart
- Text: "Start"
  - Origin: PROPOSED
  - Origin: REQ "A timer is offered with the reminders, as a general tool: the diver can start it from the reminder screen, it is not tied to a step and nothing is recorded."
- Shown: Reminder lists: the button of the timer before a start and after a reset; a touch starts counting up from zero
- Arnaud:

### Text TX683
- Key: reminderListTimerStop
- Text: "Stop"
  - Origin: PROPOSED
  - Origin: REQ "A timer is offered with the reminders, as a general tool: the diver can start it from the reminder screen, it is not tied to a step and nothing is recorded."
- Shown: Reminder lists: the button of the timer while it runs, at the place of reminderListTimerStart; a touch stops it and keeps the time shown
- Arnaud:

### Text TX684
- Key: reminderListTimerReset
- Text: "Reset"
  - Origin: PROPOSED
  - Origin: REQ "A timer is offered with the reminders, as a general tool: the diver can start it from the reminder screen, it is not tied to a step and nothing is recorded."
- Shown: Reminder lists: the button of the timer after a stop, on the line under the place of reminderListTimerStop, at the other side; a touch puts the time back to zero
- Arnaud:

### Text TX685
- Key: reminderListTimerElapsed
- Text: "{time} elapsed"
  - Origin: PROPOSED
  - Origin: REQ "A timer is offered with the reminders, as a general tool: the diver can start it from the reminder screen, it is not tied to a step and nothing is recorded."
- Shown: Reminder lists: the time of the timer, large, under reminderListTimerNote, wherever the timer is shown
- Placeholder {time}: the time since the touch on reminderListTimerStart, from the clock of the phone, in whole seconds, written minutes and seconds (m:ss), or hours, minutes and seconds (h:mm:ss) from one hour; at a stop, the time at the stop; 0:00 before a start
- Arnaud:
