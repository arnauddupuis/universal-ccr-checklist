### Text TX626
- Key: historyTitle
- Text: "Past checklists"
  - Origin: PROPOSED
- Shown: History: the title in the bar of the list of the past checklists of a unit, opened from the screen of the unit
- Arnaud:

### Text TX627
- Key: historyLoading
- Text: "Reading the past checklists…"
  - Origin: PROPOSED
- Shown: History: with a progress circle while the list of the past checklists of a unit is read for the first time
- Arnaud:

### Text TX628
- Key: historyReadFailed
- Text: "The past checklists could not be read."
  - Origin: PROPOSED
- Shown: History: when the list of the past checklists of a unit could not be read, with a button that tries again
- Arnaud:

### Text TX629
- Key: historyUnitGone
- Text: "This unit no longer exists."
  - Origin: PROPOSED
- Shown: History: in place of the list of the past checklists when its unit no longer exists; nothing to try again
- Arnaud:

### Text TX630
- Key: historyEmpty
- Text: "No checklist recorded on this unit."
  - Origin: PROPOSED
- Shown: History: in the list of the past checklists of a unit that has none, under the draft notice (TX8) when that notice is shown
- Arnaud:

### Text TX631
- Key: historyOutcomeCompleted
- Text: "Completed"
  - Origin: PROPOSED
- Shown: History: the outcome of a completed checklist, on its row of the list of the past checklists, and at the top of its record with an icon
- Arnaud:

### Text TX632
- Key: historyOutcomeAborted
- Text: "Aborted / Do not dive"
  - Origin: REQ "A checklist can also end with an "Aborted / Do not dive" outcome."
  - Origin: ANSWER Q6
  - Origin: ANSWER Q22
- Shown: History: the outcome of an aborted checklist, on its row of the list of the past checklists, and at the top of its record with an icon; the same words as TX7
- Arnaud:

### Text TX633
- Key: historyOutcomeInProgress
- Text: "In progress"
  - Origin: PROPOSED
- Shown: History: the outcome of the checklist in progress, on its row of the list of the past checklists; a touch on that row opens the checklist itself, never a record
- Arnaud:

### Text TX634
- Key: historyWarningsRecorded
- Text: "{count, plural, =0{No warning recorded} =1{1 warning recorded} other{{count} warnings recorded}}"
  - Origin: PROPOSED
- Shown: History: on the row of a closed checklist in the list of the past checklists, under its outcome, when its closing recorded no critical warning; never on the checklist in progress
- Placeholder {count}: the number of warnings that the closing of that checklist recorded, of every level, one per recorded warning
- Arnaud:

### Text TX635
- Key: historyCriticalRecorded
- Text: "{level}: recorded on this checklist."
  - Origin: PROPOSED
- Shown: History: on the row of a closed checklist in the list of the past checklists, under its outcome, in a box with the icon and the colours of the critical level, when its closing recorded a critical warning; in place of historyWarningsRecorded
- Placeholder {level}: the word of the critical level, the text of warningLevelCritical
- Arnaud:

### Text TX636
- Key: historyListUnreadable
- Text: "The list of this checklist cannot be read"
  - Origin: PROPOSED
- Shown: History: on a row of the list of the past checklists, in place of the title of its list, when the checklist's own copy of its list cannot be read
- Arnaud:

### Text TX637
- Key: historyRecordTitle
- Text: "Past checklist"
  - Origin: PROPOSED
- Shown: History: the title in the bar of the record of a past checklist while the record is read, when it could not be read, and when the title of its list cannot be read
- Arnaud:

### Text TX638
- Key: historyRecordLoading
- Text: "Opening the past checklist…"
  - Origin: PROPOSED
- Shown: History: with a progress circle while the record of a past checklist is read for the first time
- Arnaud:

### Text TX639
- Key: historyRecordReadFailed
- Text: "The past checklist could not be read."
  - Origin: PROPOSED
- Shown: History: when the record of a past checklist could not be read, with a button that tries again
- Arnaud:

### Text TX640
- Key: historyRecordGone
- Text: "This checklist no longer exists."
  - Origin: PROPOSED
- Shown: History: in place of the record of a past checklist that no longer exists; nothing to try again
- Arnaud:

### Text TX641
- Key: historyRecordInProgress
- Text: "This checklist is still in progress: it has no record yet."
  - Origin: PROPOSED
- Shown: History: on the screen of a record asked for a checklist still in progress, above historyOpenRun; the run screen is opened over it once, and the diver reads this line on the way back
- Arnaud:

### Text TX642
- Key: historyOpenRun
- Text: "Open the checklist"
  - Origin: PROPOSED
- Shown: History: the button under historyRecordInProgress; a touch opens the checklist in progress
- Arnaud:

### Text TX643
- Key: historyRecordUnreadable
- Text: "This record cannot be fully read: only its outcome, its date, the warnings recorded and the check of its fingerprint are shown."
  - Origin: PROPOSED
- Shown: History: in a box with no level on the record of a past checklist whose own frozen copies cannot be read, under its outcome, its date and its unit; under it only the check of the fingerprint and the warnings recorded
- Arnaud:

### Text TX644
- Key: historyHashDiffers
- Text: "This record no longer matches the fingerprint stored when it was closed."
  - Origin: PROPOSED
- Shown: History: in a box in the colours of the warning level, near the top of the record of a past checklist, when the record does not match the fingerprint stored at its closing; the rest of the record is still shown; also on a record that cannot be fully read
- Arnaud:

### Text TX645
- Key: historyHashNotChecked
- Text: "The fingerprint of this record could not be checked."
  - Origin: PROPOSED
- Shown: History: in a box with no level, near the top of the record of a past checklist, when its fingerprint cannot be checked; also on a record that cannot be fully read; nothing is shown when the fingerprint matches
- Arnaud:

### Text TX646
- Key: historyNotJudgedAtAbort
- Text: "This checklist could not be judged when it was aborted."
  - Origin: PROPOSED
- Shown: History: on the record of an aborted checklist, the words of the box of the warning that its closing recorded because the rules could not judge the checklist, after the word of the level it was recorded with (through warningLine), or inside runWarningAtLeast when that level may be higher
- Arnaud:

### Text TX647
- Key: historyAbortReason
- Text: "Reason given for the abort: {reason}"
  - Origin: PROPOSED
  - Origin: REQ "a reason can be given (optional)"
- Shown: History: at the top of the record of an aborted checklist, under its outcome, when a reason was kept
- Placeholder {reason}: the reason of the abort, as the diver typed it in the field of TX17
- Arnaud:

### Text TX648
- Key: historyNoAbortReason
- Text: "No reason was given for the abort."
  - Origin: PROPOSED
  - Origin: REQ "a reason can be given (optional)"
- Shown: History: at the top of the record of an aborted checklist, under its outcome, when no reason was kept
- Arnaud:

### Text TX649
- Key: historyDateLabel
- Text: "Date and time"
  - Origin: PROPOSED
- Shown: History: at the top of the record of a past checklist, the label of its date and its time (through runLabelledValue), unless a header row of its list shows the date; also on a record that cannot be fully read
- Arnaud:

### Text TX650
- Key: historyUnitLabel
- Text: "Unit"
  - Origin: PROPOSED
- Shown: History: at the top of the record of a past checklist, the label of its unit (through runLabelledValue), always; also on a record that cannot be fully read
- Arnaud:

### Text TX651
- Key: historyDiverLabel
- Text: "Diver"
  - Origin: PROPOSED
- Shown: History: at the top of the record of a past checklist whose rows can be read, the label of the name of the diver (through runLabelledValue), unless a header row of its list shows it
- Arnaud:

### Text TX652
- Key: historyLocationLabel
- Text: "Dive location"
  - Origin: PROPOSED
  - Origin: REQ "**Optional common fields:** "Dive Location" and "Dive Buddy" are optional fields that any checklist can have."
- Shown: History: at the top of the record of a past checklist whose rows can be read, the label of the dive location (through runLabelledValue), unless a header row of its list shows it
- Arnaud:

### Text TX653
- Key: historyBuddyLabel
- Text: "Dive buddy"
  - Origin: PROPOSED
  - Origin: REQ "**Optional common fields:** "Dive Location" and "Dive Buddy" are optional fields that any checklist can have."
- Shown: History: at the top of the record of a past checklist whose rows can be read, the label of the dive buddy (through runLabelledValue), unless a header row of its list shows it
- Arnaud:
