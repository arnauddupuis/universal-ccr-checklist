### Text TX572
- Key: closingMenu
- Text: "Abort or cancel this checklist"
  - Origin: PROPOSED
  - Origin: REQ "The diver can abort at any moment."
  - Origin: REQ "Cancelling asks for a confirmation and is possible at any moment before the checklist is completed."
- Shown: Closing: the tooltip of the menu button in the bar of the run screen, offered only while the checklist is in progress; a screen reader reads it as the name of the button, and a long press shows it; the menu holds the abort control (TX14) and the cancel (closingCancelAction)
- Arnaud:

### Text TX573
- Key: closingCancelAction
- Text: "Cancel the checklist"
  - Origin: PROPOSED
  - Origin: REQ "It can simply be cancelled, for example when it was started by mistake: a cancelled checklist is not recorded, and so it is not in the statistics."
- Shown: Closing: the second item of the menu of the bar of the run screen (closingMenu), under the abort control (TX14), while the checklist is in progress; a touch opens the confirmation of a cancel (closingCancelTitle)
- Arnaud:

### Text TX574
- Key: closingCancelTitle
- Text: "Cancel this checklist?"
  - Origin: PROPOSED
  - Origin: REQ "Cancelling asks for a confirmation and is possible at any moment before the checklist is completed."
- Shown: Closing: the title of the confirmation of a cancel, a dialog opened from the menu of the bar of the run screen; a touch outside the dialog does nothing
- Arnaud:

### Text TX575
- Key: closingCancelLine
- Text: "It is deleted and is not recorded."
  - Origin: PROPOSED
  - Origin: REQ "a cancelled checklist is not recorded, and so it is not in the statistics."
- Shown: Closing: the line under the title of the confirmation of a cancel (closingCancelTitle), above its two buttons, until the cancel ends
- Arnaud:

### Text TX576
- Key: closingCancelConfirm
- Text: "Cancel the checklist"
  - Origin: PROPOSED
  - Origin: REQ "Cancelling asks for a confirmation and is possible at any moment before the checklist is completed."
- Shown: Closing: the first, prominent button of the confirmation of a cancel; a touch cancels the checklist, takes off the alerts of its timers and goes to the home screen, which then shows closingCancelledNotice
- Arnaud:

### Text TX577
- Key: closingCancelBack
- Text: "Back to the checklist"
  - Origin: PROPOSED
  - Origin: REQ "Cancelling asks for a confirmation and is possible at any moment before the checklist is completed."
- Shown: Closing: the second button of the confirmation of a cancel, under closingCancelConfirm; a touch closes the dialog and goes back to the checklist, nothing cancelled
- Arnaud:

### Text TX578
- Key: closingConfirmTitle
- Text: "Final confirmation"
  - Origin: PROPOSED
  - Origin: REQ "A first touch on it opens the final confirmation; a second touch marks the checklist as completed."
- Shown: Closing: the title in the bar of the final confirmation, the screen opened by the first touch on the big button at the end of the run screen (TX4)
- Arnaud:

### Text TX579
- Key: closingLoading
- Text: "Reading the checklist…"
  - Origin: PROPOSED
- Shown: Closing: with a progress circle while the final confirmation, or the screen after a completion, reads the checklist for the first time
- Arnaud:

### Text TX580
- Key: closingReadFailed
- Text: "The checklist could not be read."
  - Origin: PROPOSED
- Shown: Closing: when the final confirmation or the screen after a completion could not read the checklist, with a button that tries again; also on the run screen, under the big button (TX4), when its touch could not read the checklist or could not make it ready for the final confirmation; and as a short line at the bottom of the run screen when a touch on the menu of the bar (closingMenu) could not read the checklist
- Arnaud:

### Text TX581
- Key: closingGone
- Text: "This checklist no longer exists: it was cancelled."
  - Origin: PROPOSED
- Shown: Closing: when the checklist no longer exists: on the final confirmation, with the button closingGoHome; on the screen after a completion, with the button closingDone; in the confirmation of an abort when the checklist was gone at the moment of the abort, and in the confirmation of a cancel when the cancel ended while another screen was on top of it, each with the button closingGoHome; and as a short line at the bottom of the run screen when a touch on the menu of the bar (closingMenu) finds the checklist gone
- Arnaud:

### Text TX582
- Key: closingGoHome
- Text: "Go to the home screen"
  - Origin: PROPOSED
- Shown: Closing: the button that goes to the home screen under closingGone: on the final confirmation, in the confirmation of an abort, and in the confirmation of a cancel
- Arnaud:

### Text TX583
- Key: closingGoToUnit
- Text: "Go to the unit"
  - Origin: PROPOSED
- Shown: Closing: the button that goes to the screen of the unit once the checklist is closed: on the final confirmation and in the confirmation of a cancel, under closingAlreadyClosed; in the confirmation of an abort, under closingAborted, closingAbortedReasonNotKept or closingAlreadyClosed, when the abort could not go to the screen of the unit at once
- Arnaud:

### Text TX584
- Key: closingCompletedOutcome
- Text: "Completed"
  - Origin: PROPOSED
- Shown: Closing: never alone; it is the outcome put into closingAlreadyClosed when the checklist was completed meanwhile
- Arnaud:

### Text TX585
- Key: closingAlreadyClosed
- Text: "This checklist is already closed: {outcome}."
  - Origin: PROPOSED
- Shown: Closing: when the checklist was closed meanwhile: on the final confirmation, and in the confirmation of an abort or of a cancel at the moment of the write, each with the button closingGoToUnit; and as a short line at the bottom of the run screen when a touch on the menu of the bar (closingMenu) finds the checklist closed
- Placeholder {outcome}: the name of the outcome of the closed checklist: the text of closingCompletedOutcome for a completed one, the text of closingAbortedOutcome (TX7) for an aborted one; the code gives closingNotCompleted for a checklist in progress, a case its callers do not reach
- Arnaud:

### Text TX586
- Key: closingUnitLine
- Text: "Unit: {unit}"
  - Origin: PROPOSED
- Shown: Closing: at the top of the final confirmation of a checklist in progress, under the title of its list
- Placeholder {unit}: the name of the unit of the checklist, as the checklist holds it
- Arnaud:

### Text TX587
- Key: closingHasCritical
- Text: "This checklist has a critical warning."
  - Origin: PROPOSED
  - Origin: REQ "When a checklist has a critical warning, the final confirmation says so and offers "Aborted / Do not dive" first."
- Shown: Closing: on the final confirmation, under the line of the unit (closingUnitLine), in a box with the icon and the colours of the critical level, after the word of that level (warningLevelCritical, through warningLine), only when the completion would record a critical warning
- Arnaud:

### Text TX588
- Key: closingBlockersHeading
- Text: "What stops the completion"
  - Origin: PROPOSED
  - Origin: REQ "If a field is marked mandatory, a value is needed to move forward: a checklist cannot be completed while a mandatory value is missing."
  - Origin: REQ "a checklist can be completed with a step left unanswered if and only if that step is marked optional."
- Shown: Closing: on the final confirmation, the heading of the list of what stops the completion, only while something stops it; each item names its step (closingStepLine) and what is missing, and a touch on it opens the checklist at that step
- Arnaud:

### Text TX589
- Key: closingBlockersSentence
- Text: "The checklist cannot be completed until these are answered."
  - Origin: PROPOSED
  - Origin: REQ "If a field is marked mandatory, a value is needed to move forward: a checklist cannot be completed while a mandatory value is missing."
  - Origin: REQ "a checklist can be completed with a step left unanswered if and only if that step is marked optional."
- Shown: Closing: on the final confirmation, near the end, in place of the big button (TX4), while something stops the completion; the button closingAbortedOutcome (TX7) stays under it
- Arnaud:

### Text TX590
- Key: closingStepLine
- Text: "Step {number}: {text}"
  - Origin: PROPOSED
- Shown: Closing: a step that has a number, named on the closing screens: in an item of what stops the completion (closingBlockersHeading), above the boxes of the warnings and of the items not judged of a step, and in the lists of the failed and of the skipped steps of the final confirmation; also in the dialog of the running timers (closingTimersRunningTitle), one line per step whose timer runs; a row with no number is named by its text alone
- Placeholder {number}: the number of the step, as the run screen shows it beside the row
- Placeholder {text}: the text of the step as the run screen shows it, in the language of the list, with the values typed in its blanks
- Arnaud:

### Text TX591
- Key: closingBlockerNotAnswered
- Text: "Not answered: this step is not optional."
  - Origin: PROPOSED
  - Origin: REQ "a checklist can be completed with a step left unanswered if and only if that step is marked optional."
- Shown: Closing: on the final confirmation, in an item of what stops the completion (closingBlockersHeading), under the name of its step, for a step that is not optional and is neither passed nor failed
- Arnaud:

### Text TX592
- Key: closingBlockerSkipped
- Text: "Skipped, but this step is not optional."
  - Origin: PROPOSED
  - Origin: REQ "A step that is not optional cannot be skipped."
- Shown: Closing: on the final confirmation, in an item of what stops the completion (closingBlockersHeading), under the name of its step, for a step that is not optional and is marked as skipped
- Arnaud:

### Text TX593
- Key: closingBlockerMissing
- Text: "Missing: {value}."
  - Origin: PROPOSED
  - Origin: REQ "If a field is marked mandatory, a value is needed to move forward: a checklist cannot be completed while a mandatory value is missing."
- Shown: Closing: on the final confirmation, in an item of what stops the completion (closingBlockersHeading), under the name of its step, for a required value of a passed step that is missing and belongs to no one cell, when the value or its column has a label; a number still being typed counts as missing
- Placeholder {value}: the label of the missing value, or of its worksheet column, in the language of the list; for a label that its content sheet has not decided, the text of runNotDecidedYet with its question
- Arnaud:

### Text TX594
- Key: closingBlockerMissingCell
- Text: "Missing: cell {position}, {value}."
  - Origin: PROPOSED
  - Origin: REQ "If a field is marked mandatory, a value is needed to move forward: a checklist cannot be completed while a mandatory value is missing."
- Shown: Closing: on the final confirmation, in an item of what stops the completion (closingBlockersHeading), under the name of its step, for a required value of one cell that is missing on a passed step, when the value or its column has a label; a number still being typed counts as missing
- Placeholder {position}: the position of the cell, a whole number
- Placeholder {value}: the label of the missing value, or of its worksheet column, in the language of the list; for a label that its content sheet has not decided, the text of runNotDecidedYet with its question
- Arnaud:

### Text TX595
- Key: closingBlockerMissingCellNoLabel
- Text: "Missing: the value of cell {position}."
  - Origin: PROPOSED
  - Origin: REQ "If a field is marked mandatory, a value is needed to move forward: a checklist cannot be completed while a mandatory value is missing."
- Shown: Closing: on the final confirmation, in an item of what stops the completion (closingBlockersHeading), under the name of its step, for a required value of one cell that is missing on a passed step, when the value and its column have no label
- Placeholder {position}: the position of the cell, a whole number
- Arnaud:

### Text TX596
- Key: closingBlockerMissingNoLabel
- Text: "Missing: the value of this step."
  - Origin: PROPOSED
  - Origin: REQ "If a field is marked mandatory, a value is needed to move forward: a checklist cannot be completed while a mandatory value is missing."
- Shown: Closing: on the final confirmation, in an item of what stops the completion (closingBlockersHeading), under the name of its step, for a required value of a passed step that is missing and belongs to no one cell, when the value and its column have no label
- Arnaud:

### Text TX597
- Key: closingBlockerNotDecided
- Text: "{why} It stops the completion until it is decided."
  - Origin: PROPOSED
- Shown: Closing: on the final confirmation, in an item of what stops the completion (closingBlockersHeading), under the name of its step, for an item whose tick or requirement its content sheet has not decided
- Placeholder {why}: the text of runNotDecidedYet with the question of the content sheet that the item waits for; with the key of the step in place of the question when the item gives none
- Arnaud:

### Text TX598
- Key: closingWarningsHeading
- Text: "Warnings that will be recorded"
  - Origin: PROPOSED
  - Origin: ANSWER Q24
  - Origin: ANSWER P12
- Shown: Closing: on the final confirmation, the heading of the warnings that the completion would record, each in a box with the word, the icon and the colours of its level, under the name of its step or closingWholeChecklist; closingNone under it when there is none
- Arnaud:

### Text TX599
- Key: closingFailedHeading
- Text: "Failed steps"
  - Origin: PROPOSED
  - Origin: REQ "a step that failed gets a "failed" mark, which is recorded."
  - Origin: ANSWER Q24
  - Origin: ANSWER P12
- Shown: Closing: on the final confirmation, the heading of the list of the steps marked as failed, each named by closingStepLine; closingNone under it when there is none
- Arnaud:

### Text TX600
- Key: closingSkippedHeading
- Text: "Skipped steps"
  - Origin: PROPOSED
  - Origin: REQ "An optional step left unanswered when the checklist is completed is recorded as skipped."
  - Origin: ANSWER Q24
  - Origin: ANSWER P12
- Shown: Closing: on the final confirmation, the heading of the skipped steps: the steps marked as skipped and, once nothing stops the completion, the optional steps left unanswered that the completion would record as skipped, each named by closingStepLine
- Arnaud:

### Text TX601
- Key: closingSkippedNote
- Text: "An optional step left unanswered is recorded as skipped."
  - Origin: PROPOSED
  - Origin: REQ "An optional step left unanswered when the checklist is completed is recorded as skipped."
  - Origin: ANSWER P12
- Shown: Closing: on the final confirmation, the first line under closingSkippedHeading, once nothing stops the completion; while something stops it, closingSkippedOnceUnblocked is shown in its place
- Arnaud:

### Text TX602
- Key: closingNone
- Text: "None."
  - Origin: PROPOSED
- Shown: Closing: on the final confirmation, under closingWarningsHeading or closingFailedHeading when its list is empty, and under closingSkippedNote when no step would be recorded as skipped
- Arnaud:

### Text TX603
- Key: closingWholeChecklist
- Text: "The whole checklist"
  - Origin: PROPOSED
- Shown: Closing: on the final confirmation, above the box of a warning (closingWarningsHeading) or of an item not judged (closingNotJudgedHeading) that is about the checklist as a whole and not about one step
- Arnaud:

### Text TX604
- Key: closingAtCell
- Text: "Cell {position}: {text}"
  - Origin: PROPOSED
- Shown: Closing: on the final confirmation, the words of the box of a warning (closingWarningsHeading) or of an item not judged (closingNotJudgedHeading) that is about one cell, under the name of its step
- Placeholder {position}: the position of the cell that the warning or the item is about, a whole number
- Placeholder {text}: the words of the warning or of the item not judged, as the run screen words that box
- Arnaud:

### Text TX605
- Key: closingNoChangeAfter
- Text: "Once completed, it can no longer be changed."
  - Origin: PROPOSED
  - Origin: REQ "Once a checklist is marked completed it is immutable: it can be neither modified nor deleted (in the first version at least)."
- Shown: Closing: on the final confirmation of a checklist in progress, under its lists and above its buttons, always
- Arnaud:

### Text TX606
- Key: closingWorking
- Text: "Saving…"
  - Origin: PROPOSED
- Shown: Closing: with a turning circle, in place of the words of a button whose action runs: the big button of the run screen (TX4) while the timers are stopped before the final confirmation; the big button of the final confirmation while the completion is written; the button TX18 while the abort is written; closingCancelConfirm while the cancel is written
- Arnaud:

### Text TX607
- Key: closingNotSaved
- Text: "Could not be saved. Nothing changed."
  - Origin: PROPOSED
- Shown: Closing: a line in neutral colours, in place, when a write could not be saved: in the confirmation of an abort (also when the run screen failed before the abort for another reason than the save of the timers), in the confirmation of a cancel, and on the final confirmation when the completion could not be saved; nothing is tried again by itself
- Arnaud:

### Text TX608
- Key: closingRefused
- Text: "Not completed: something stops the completion. Nothing was saved."
  - Origin: PROPOSED
  - Origin: REQ "If a field is marked mandatory, a value is needed to move forward: a checklist cannot be completed while a mandatory value is missing."
- Shown: Closing: on the final confirmation, under closingBlockersHeading, after a second touch on the big button was refused because something stops the completion; gone at the next read of the checklist
- Arnaud:

### Text TX609
- Key: closingNotJudged
- Text: "This checklist cannot be completed: it could not be judged. You can abort it."
  - Origin: PROPOSED
- Shown: Closing: on the final confirmation, in a box with no level under closingNoChangeAfter, after a second touch on the big button when the rules could not judge the checklist; the big button is then replaced by the button closingAbortedOutcome (TX7); gone at the next read of the checklist
- Arnaud:

### Text TX610
- Key: closingUnreadable
- Text: "This checklist cannot be read, so it cannot be completed. You can abort it."
  - Origin: PROPOSED
- Shown: Closing: on the final confirmation of a checklist in progress that cannot be read, alone with one button, closingAbortedOutcome (TX7), which opens the confirmation of an abort
- Arnaud:

### Text TX611
- Key: closingTimersNotSaved
- Text: "The timers could not be saved, so nothing was closed. Try again."
  - Origin: PROPOSED
- Shown: Closing: a line in neutral colours, in place, when the time held of a timer still running could not be saved before a closing: under the big button of the run screen (TX4), and in the confirmation of an abort opened from the menu of the bar of the run screen; nothing is opened or written
- Arnaud:

### Text TX612
- Key: closingTimersRunningTitle
- Text: "A timer is running"
  - Origin: PROPOSED
  - Origin: REQ "A timed test stopped before its duration is recorded and is a warning; this includes the pre-breathe."
- Shown: Closing: the title of a dialog shown by the first touch on the big button of the run screen (TX4) when the timer of a step was started and still runs; a touch outside the dialog does nothing
- Arnaud:

### Text TX613
- Key: closingTimersRunningLine
- Text: "A test stopped before its duration is recorded as stopped."
  - Origin: PROPOSED
  - Origin: REQ "A timed test stopped before its duration is recorded and is a warning; this includes the pre-breathe."
- Shown: Closing: in the dialog of the running timers (closingTimersRunningTitle), under the lines that name each step whose timer runs (closingStepLine), above its two buttons
- Arnaud:

### Text TX614
- Key: closingTimersStop
- Text: "Stop the timer and continue"
  - Origin: PROPOSED
- Shown: Closing: the first, prominent button of the dialog of the running timers (closingTimersRunningTitle); a touch stops every timer still running, saves its time held and opens the final confirmation
- Arnaud:

### Text TX615
- Key: closingTimersBack
- Text: "Back to the checklist"
  - Origin: PROPOSED
- Shown: Closing: the second button of the dialog of the running timers (closingTimersRunningTitle); a touch closes the dialog and leaves the checklist with its timers running
- Arnaud:

### Text TX616
- Key: closingAborted
- Text: "The checklist is aborted."
  - Origin: PROPOSED
- Shown: Closing: in the confirmation of an abort, once the abort is kept, when another screen was put on top of the dialog meanwhile, with the button closingGoToUnit; when nothing is on top, the screen of the unit is shown at once with closingAbortedNotice
- Arnaud:

### Text TX617
- Key: closingAbortedReasonNotKept
- Text: "The checklist is aborted. The reason could not be saved."
  - Origin: PROPOSED
  - Origin: REQ "a reason can be given (optional)"
- Shown: Closing: in the confirmation of an abort, once the abort is kept, when a reason was typed in the field of TX17 and could not be stored, with the button closingGoToUnit
- Arnaud:

### Text TX618
- Key: closingCompletedTitle
- Text: "Checklist completed"
  - Origin: PROPOSED
- Shown: Closing: the title in the bar of the screen after a completion, opened by the second touch on the big button of the final confirmation; that screen shows the two closing lines (TX5, TX6), the reminder lists that follow the completed list, and closingDone
- Arnaud:

### Text TX619
- Key: closingNotCompleted
- Text: "This checklist is not completed."
  - Origin: PROPOSED
  - Origin: REQ "The two lines above are not shown after an abort."
- Shown: Closing: on the screen after a completion, in place of the two closing lines (TX5, TX6), when the checklist it reads is not completed, with the button closingDone; the code also gives it as the outcome of a checklist in progress in closingAlreadyClosed, a case its callers do not reach
- Arnaud:

### Text TX620
- Key: closingDone
- Text: "Done"
  - Origin: PROPOSED
- Shown: Closing: the last button of the screen after a completion, under the two closing lines (TX5, TX6) and the reminder lists; also under closingGone and closingNotCompleted on that screen; a touch goes to the screen of the unit, or to the home screen when the unit is not known
- Arnaud:

### Text TX621
- Key: closingNotJudgedHeading
- Text: "Not judged, not recorded"
  - Origin: PROPOSED
- Shown: Closing: on the final confirmation, under the warnings that will be recorded (closingWarningsHeading), the heading of the items that the rules could not judge, each in a box with no level and the question it waits for; shown only when there is such an item
- Arnaud:

### Text TX622
- Key: closingBlockerHint
- Text: "Opens this step in the checklist"
  - Origin: PROPOSED
- Shown: Closing: never drawn; a screen reader reads it as the hint of an item of what stops the completion on the final confirmation (closingBlockersHeading), whose touch opens the checklist at its step
- Arnaud:

### Text TX623
- Key: closingSkippedOnceUnblocked
- Text: "The optional steps left unanswered will be listed here once nothing stops the completion."
  - Origin: PROPOSED
  - Origin: REQ "An optional step left unanswered when the checklist is completed is recorded as skipped."
- Shown: Closing: on the final confirmation, under closingSkippedHeading, while something stops the completion, in place of closingSkippedNote and closingNone; the steps marked as skipped are listed under it
- Arnaud:

### Text TX624
- Key: closingAbortedNotice
- Text: "The checklist is aborted and is kept in the past checklists."
  - Origin: PROPOSED
  - Origin: REQ "An aborted checklist is kept in the history and is immutable like a completed one."
- Shown: Closing: a short line at the bottom of the screen of the unit, shown after an abort, whether it was asked from the menu of the bar of the run screen or from the final confirmation; it goes away by itself after a few seconds, or at a touch
- Arnaud:

### Text TX625
- Key: closingCancelledNotice
- Text: "The checklist is cancelled and is not recorded."
  - Origin: PROPOSED
  - Origin: REQ "a cancelled checklist is not recorded, and so it is not in the statistics."
- Shown: Closing: a short line at the bottom of the home screen, shown after a cancel; it goes away by itself after a few seconds, or at a touch
- Arnaud:
