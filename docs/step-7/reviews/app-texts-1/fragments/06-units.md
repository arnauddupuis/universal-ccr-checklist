### Text TX203
- Key: reminderPermissionText
- Text: "The application can notify you when a cell nears one of its age limits, if the phone allows its notifications; without them, the warnings stay on the home screen and in the checklist."
  - Origin: PROPOSED
  - Origin: REQ "We need to display a warning when the cells are nearing their end of life. The warning is shown on the home screen, during the checklist and as a notification."
- Shown: Units: the sentence of the notice of the permission of the notifications, on the screen of a unit that is not archived, above the heading of the cells (TX232); shown while the reminders of the age of the cells wait for the permission of the phone, and only until the diver touches the button of TX205 (then hidden on every unit until the next start of the application) or has been asked once during this start with no permission given; it goes by itself once the phone allows the notifications; with the buttons of TX204 and TX205
- Arnaud:

### Text TX204
- Key: reminderPermissionAllow
- Text: "Allow notifications"
  - Origin: PROPOSED
- Shown: Units: the first button of the notice of TX203, on the screen of a unit; a touch opens the dialog of the phone that asks for the permission of the notifications; the same words as TX544 (timerAllowNotifications), under a key of its own
- Arnaud:

### Text TX205
- Key: reminderPermissionNotNow
- Text: "Not now"
  - Origin: PROPOSED
- Shown: Units: the second button of the notice of TX203, on the screen of a unit; a touch hides the notice on every unit until the next start of the application and never opens the dialog of the phone
- Arnaud:

### Text TX206
- Key: reminderPermissionAsking
- Text: "Asking the phone…"
  - Origin: PROPOSED
- Shown: Units: in place of the words of the button of TX204, on the notice of TX203, from the touch until the phone has answered; both buttons of the notice are disabled meanwhile
- Arnaud:

### Text TX207
- Key: unitTitle
- Text: "Unit"
  - Origin: PROPOSED
- Shown: Units: the title at the top of the screen of a unit, opened from the home screen or from the list of the archived units
- Arnaud:

### Text TX208
- Key: unitLoading
- Text: "Loading…"
  - Origin: PROPOSED
- Shown: Units: under a spinner, while a screen reads its data for the first time: the screen of a unit, the creation of a unit, the correction of a unit and the list of the archived units; also on the screens of the cells (Cells): the screen of a cell, the form of a new or corrected cell, the change of a cell and the removal of a cell
- Arnaud:

### Text TX209
- Key: unitFormLeaveQuestion
- Text: "Leave without saving?"
  - Origin: PROPOSED
- Shown: Units: the title of the question asked when the diver goes back from a form that holds input not saved: the creation and the correction of a unit; also the forms of the cells (Cells): a new or corrected cell, the change of a cell, the removal of a cell; with the buttons of TX211 and TX210; not asked while a save runs
- Arnaud:

### Text TX210
- Key: unitFormLeave
- Text: "Leave without saving"
  - Origin: PROPOSED
- Shown: Units: the second button of the question of TX209, 24 dp below the first; a touch leaves the form, and what was typed is lost; also in the forms of the cells (Cells)
- Arnaud:

### Text TX211
- Key: unitFormStay
- Text: "Back to the form"
  - Origin: PROPOSED
- Shown: Units: the first button of the question of TX209; a touch, a touch outside the question or back keeps the form open; also in the forms of the cells (Cells), and on the form of a cell as the button that goes back to the form from the question of TX320 (cellRecordedBefore), asked before a corrected installation date is saved
- Arnaud:

### Text TX212
- Key: unitModelLabel
- Text: "Model"
  - Origin: PROPOSED
- Shown: Units: the heading above the list of the models, on the creation of a unit (the screen titled by TX34, homeAddUnit); also read by the screen reader as the name of that group of choices
- Arnaud:

### Text TX213
- Key: unitNoModel
- Text: "No model is installed."
  - Origin: PROPOSED
- Shown: Units: under the heading of TX212, on the creation of a unit, when the installed application ships no model
- Arnaud:

### Text TX214
- Key: unitModelsReadFailed
- Text: "The models could not be read."
  - Origin: PROPOSED
- Shown: Units: in place of the creation of a unit, when the models could not be read; with the button of TX369 (commonTryAgain) that reads them again
- Arnaud:

### Text TX215
- Key: unitCellsNotDecided
- Text: "Its number of cells is not decided yet: no unit of it can be created."
  - Origin: PROPOSED
- Shown: Units: on the creation of a unit, under the name of a model whose content sheet leaves its numbers of cells undecided; that model is listed without a choice and cannot be chosen
- Arnaud:

### Text TX216
- Key: unitNameLabel
- Text: "Name"
  - Origin: PROPOSED
- Shown: Units: the label of the field of the name of the unit, on the creation of a unit and on its correction
- Arnaud:

### Text TX217
- Key: unitCellCountLabel
- Text: "Number of cells"
  - Origin: PROPOSED
  - Origin: REQ "The user chooses 3 or 4 cells when creating the unit, and with 4 the checklist shows a fourth millivolt blank."
- Shown: Units: the heading of the number of cells, on the creation of a unit once a model is chosen, and on the correction of a unit that is not archived; also read by the screen reader as the name of that group of choices when the model allows more than one number
- Arnaud:

### Text TX218
- Key: unitCellCount
- Text: "{count, plural, =1{1 cell} other{{count} cells}}"
  - Origin: PROPOSED
  - Origin: REQ "The user chooses 3 or 4 cells when creating the unit, and with 4 the checklist shows a fourth millivolt blank."
- Shown: Units: on the screen of a unit, a line under its model; on the creation of a unit once a model is chosen and on the correction of a unit that is not archived: one choice per number of cells that the model allows, or one plain line when it allows only one
- Placeholder {count}: the number of cells of the unit on its screen; on the creation and the correction, each number of cells that the model allows, read from the shipped model
- Arnaud:

### Text TX219
- Key: unitOptionsLabel
- Text: "Hardware options"
  - Origin: PROPOSED
  - Origin: REQ "some items only apply when the unit is equipped with specific hardware"
- Shown: Units: the heading of the hardware options, on the creation of a unit once a model with hardware options is chosen, and on the correction of a unit that is not archived and whose model has hardware options
- Arnaud:

### Text TX220
- Key: unitOptionFitted
- Text: "Fitted"
  - Origin: PROPOSED
  - Origin: REQ "some items only apply when the unit is equipped with specific hardware"
- Shown: Units: the first of the two choices under the name of each hardware option, on the creation and the correction of a unit; the screen reader reads TX254 (unitOptionFittedOf) in its place
- Arnaud:

### Text TX221
- Key: unitOptionNotFitted
- Text: "Not fitted"
  - Origin: PROPOSED
  - Origin: REQ "some items only apply when the unit is equipped with specific hardware"
- Shown: Units: the second of the two choices under the name of each hardware option, on the creation and the correction of a unit; the screen reader reads TX255 (unitOptionNotFittedOf) in its place
- Arnaud:

### Text TX222
- Key: unitOptionNameUnknown
- Text: "Option without a name ({key})"
  - Origin: PROPOSED
- Shown: Units: in place of the name of a hardware option that no model file names now: in the line of TX231 on the screen of a unit, and above the choices of TX220 and TX221 on the creation and the correction of a unit
- Placeholder {key}: the identifier of the hardware option in the model file, as the unit stored it
- Arnaud:

### Text TX223
- Key: unitChooseModel
- Text: "Choose a model."
  - Origin: PROPOSED
- Shown: Units: under the list of the models, on the creation of a unit, after a touch on the button of TX226 with no model chosen
- Arnaud:

### Text TX224
- Key: unitChooseCount
- Text: "Choose a number of cells."
  - Origin: PROPOSED
  - Origin: REQ "The user chooses 3 or 4 cells when creating the unit, and with 4 the checklist shows a fourth millivolt blank."
- Shown: Units: under the choices of the number of cells, on the creation of a unit, after a touch on the button of TX226 with a model chosen and no number of cells chosen
- Arnaud:

### Text TX225
- Key: unitChooseOption
- Text: "Choose fitted or not fitted."
  - Origin: PROPOSED
- Shown: Units: under the choices of a hardware option, on the creation of a unit, after a touch on the button of TX226 while that option has no answer
- Arnaud:

### Text TX226
- Key: unitCreate
- Text: "Create the unit"
  - Origin: PROPOSED
- Shown: Units: the main button at the end of the creation of a unit; a touch creates the unit, and its screen then takes the place of the form; TX256 in its place while the write runs
- Arnaud:

### Text TX227
- Key: unitReadFailed
- Text: "This unit could not be read."
  - Origin: PROPOSED
- Shown: Units: in place of the screen of a unit, or of its correction, when the unit could not be read; with the button of TX369 (commonTryAgain); also on the screens of the cells (Cells): the form of a new cell and the change of a cell, when their unit could not be read
- Arnaud:

### Text TX228
- Key: unitModelRetired
- Text: "This model is no longer shipped by the application."
  - Origin: PROPOSED
- Shown: Units: a notice on the screen of a unit whose model the installed application no longer ships, under the lines of its name, model, number of cells and options
- Arnaud:

### Text TX229
- Key: unitArchivedNotice
- Text: "Archived on {date}: it is not on the home screen, and its history stays."
  - Origin: PROPOSED
- Shown: Units: a notice on the screen of an archived unit, under the lines of its name, model, number of cells and options
- Placeholder {date}: the day the unit was archived, written YYYY-MM-DD (REQUIREMENTS.md, line 39)
- Arnaud:

### Text TX230
- Key: unitInProgressNotice
- Text: "A checklist is in progress on this unit. Until it is completed, aborted or cancelled, its cells, its number of cells and its options cannot be changed, and the unit cannot be archived or deleted."
  - Origin: PROPOSED
- Shown: Units: a neutral notice on the screen of a unit while a checklist is in progress on that unit, under the lines of its name, model, number of cells and options
- Arnaud:

### Text TX231
- Key: unitOptionsLine
- Text: "Hardware options: {names}"
  - Origin: PROPOSED
  - Origin: REQ "some items only apply when the unit is equipped with specific hardware"
- Shown: Units: on the screen of a unit, a line under its number of cells; not shown when the unit is equipped with no hardware option
- Placeholder {names}: the names of the hardware options the unit is equipped with, separated by a comma and a space; each is the name in the model file in the language of the application, TX25 (homeNameNotDecided) when its sheet leaves it open, or TX222 when no model file names it now
- Arnaud:

### Text TX232
- Key: unitCellsHeader
- Text: "Cells"
  - Origin: PROPOSED
- Shown: Units: the heading of the cells of the unit, by position, on the screen of a unit, under its checklists and its reminder lists
- Arnaud:

### Text TX233
- Key: unitEnterCell
- Text: "Enter the cell"
  - Origin: PROPOSED
- Shown: Units: the button under a position with no cell, on the screen of a unit that is not archived and has some of its cells entered; a touch opens the form of a new cell at that position; the screen reader reads TX253 in its place
- Arnaud:

### Text TX234
- Key: unitOpenCell
- Text: "Open the cell"
  - Origin: PROPOSED
- Shown: Units: not drawn: read by the screen reader as what a touch on the row of a cell does, on the screen of a unit, for its installed and its removed cells
- Arnaud:

### Text TX235
- Key: unitPositionSeveralCells
- Text: "Several cells are installed at this position. Remove the ones that are no longer in the unit."
  - Origin: PROPOSED
- Shown: Units: a neutral notice on the screen of a unit, under a position that holds more than one installed cell
- Arnaud:

### Text TX236
- Key: unitPositionBeyondCount
- Text: "This position is beyond the number of cells of the unit."
  - Origin: PROPOSED
- Shown: Units: a neutral notice on the screen of a unit, under a cell installed at a position above the number of cells of the unit
- Arnaud:

### Text TX237
- Key: unitRemovedHeader
- Text: "Removed cells"
  - Origin: PROPOSED
- Shown: Units: the heading of the cells removed from the unit, on the screen of a unit, under its positions; not shown when no cell was removed
- Arnaud:

### Text TX238
- Key: unitCorrect
- Text: "Correct the unit"
  - Origin: PROPOSED
- Shown: Units: the first button of the actions at the end of the screen of a unit, which opens its correction; also the title of that correction
- Arnaud:

### Text TX239
- Key: unitArchive
- Text: "Archive the unit"
  - Origin: PROPOSED
- Shown: Units: a button of the actions at the end of the screen of a unit that is not archived, under the button of TX238; a touch archives the unit at once, with no question; TX256 in its place while the write runs
- Arnaud:

### Text TX240
- Key: unitUnarchive
- Text: "Bring the unit back"
  - Origin: PROPOSED
- Shown: Units: a button of the actions at the end of the screen of an archived unit, in place of the button of TX239; a touch brings the unit back to the home screen; TX256 in its place while the write runs
- Arnaud:

### Text TX241
- Key: unitDelete
- Text: "Delete the unit"
  - Origin: PROPOSED
- Shown: Units: the last button of the screen of a unit, set apart from the other actions, shown only when no checklist is recorded on the unit; a touch asks the question of TX243 first; also the second button of that question, 24 dp below the first, which deletes the unit; TX257 in its place while the deletion runs
- Arnaud:

### Text TX242
- Key: unitDeleteNotOffered
- Text: "A checklist is recorded on this unit: it can be archived, not deleted."
  - Origin: PROPOSED
- Shown: Units: at the end of the screen of a unit on which a checklist is recorded, in place of the button of TX241
- Arnaud:

### Text TX243
- Key: unitDeleteQuestion
- Text: "Delete this unit?"
  - Origin: PROPOSED
- Shown: Units: the title of the question asked after a touch on the button of TX241, on the screen of a unit; with the text of TX244 and the buttons of TX245 and TX241
- Arnaud:

### Text TX244
- Key: unitDeleteIrreversible
- Text: "{name} and its cells are deleted. This cannot be undone."
  - Origin: PROPOSED
- Shown: Units: the text of the question of TX243, before a unit is deleted
- Placeholder {name}: the name the diver gave the unit
- Arnaud:

### Text TX245
- Key: unitDeleteKeep
- Text: "Keep the unit"
  - Origin: PROPOSED
- Shown: Units: the first button of the question of TX243; a touch, a touch outside the question or back keeps the unit
- Arnaud:

### Text TX246
- Key: unitArchivedTitle
- Text: "Archived units"
  - Origin: PROPOSED
- Shown: Units: the title at the top of the list of the archived units, opened from the settings by the row of TX92 (settingsArchivedUnits)
- Arnaud:

### Text TX247
- Key: unitNoArchived
- Text: "No unit is archived."
  - Origin: PROPOSED
- Shown: Units: on the list of the archived units, when no unit is archived
- Arnaud:

### Text TX248
- Key: unitArchivedOn
- Text: "Archived on {date}"
  - Origin: PROPOSED
- Shown: Units: on the list of the archived units, on the row of each unit, under the name of its model
- Placeholder {date}: the day the unit was archived, written YYYY-MM-DD (REQUIREMENTS.md, line 39)
- Arnaud:

### Text TX249
- Key: unitArchivedReadFailed
- Text: "The archived units could not be read."
  - Origin: PROPOSED
- Shown: Units: in place of the list of the archived units, when it could not be read; with the button of TX369 (commonTryAgain)
- Arnaud:

### Text TX250
- Key: unitSave
- Text: "Save the unit"
  - Origin: PROPOSED
- Shown: Units: the main button at the end of the correction of a unit; a touch saves the correction and goes back to the screen of the unit; TX256 in its place while the write runs
- Arnaud:

### Text TX251
- Key: unitEditArchivedNotice
- Text: "This unit is archived: only its name can be corrected."
  - Origin: PROPOSED
- Shown: Units: a notice at the top of the correction of an archived unit, above the field of its name; that correction shows no number of cells and no hardware options
- Arnaud:

### Text TX252
- Key: unitCountBelowCell
- Text: "A cell is installed at a position beyond this number of cells: remove it first."
  - Origin: PROPOSED
- Shown: Units: under the button of TX250, on the correction of a unit, when the save is refused because a cell is installed at a position above the new number of cells; shown there in place of TX376 (refusalCellBeyondCount)
- Arnaud:

### Text TX253
- Key: unitEnterCellAt
- Text: "Enter cell {position}"
  - Origin: PROPOSED
- Shown: Units: read by the screen reader for the button of TX233 under each position with no cell, on the screen of a unit that is not archived; drawn as the words of that button only on a unit with none of its cells entered, where the critical warning of TX66 (homeCellsNotEntered) stands in place of the lines of the positions
- Placeholder {position}: the number of the position of the unit that has no cell
- Arnaud:

### Text TX254
- Key: unitOptionFittedOf
- Text: "{option}: fitted"
  - Origin: PROPOSED
- Shown: Units: not drawn: read by the screen reader for the choice of TX220 of each hardware option, on the creation and the correction of a unit
- Placeholder {option}: the name of the hardware option: its name in the model file in the language of the application, TX25 (homeNameNotDecided) when its sheet leaves it open, or TX222 when no model file names it now
- Arnaud:

### Text TX255
- Key: unitOptionNotFittedOf
- Text: "{option}: not fitted"
  - Origin: PROPOSED
- Shown: Units: not drawn: read by the screen reader for the choice of TX221 of each hardware option, on the creation and the correction of a unit
- Placeholder {option}: the name of the hardware option: its name in the model file in the language of the application, TX25 (homeNameNotDecided) when its sheet leaves it open, or TX222 when no model file names it now
- Arnaud:

### Text TX256
- Key: unitSaving
- Text: "Saving…"
  - Origin: PROPOSED
- Shown: Units: beside an hourglass, in place of the words of a button while its write runs, the button disabled: the buttons of TX226, TX250, TX239 and TX240; also on the screens of the cells (Cells): the save of a new or corrected cell, the change of a cell, the removal of a cell, and the button that puts a removed cell back
- Arnaud:

### Text TX257
- Key: unitDeleting
- Text: "Deleting…"
  - Origin: PROPOSED
- Shown: Units: beside an hourglass, in place of the words of the button of TX241 while the deletion of the unit runs, the button disabled; also on the screen of a cell (Cells), in place of the button of TX293 (cellDelete) while the deletion of the cell runs
- Arnaud:
