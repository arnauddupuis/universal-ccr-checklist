### Text TX258
- Key: cellChange
- Text: "Change the cell"
  - Origin: PROPOSED
  - Origin: REQ "Utility: the user need to have the ability to tell the application that it changed the O2 cells (this sets the change date to now)."
  - Origin: REQ "Cells are changed one by one: we are not supposed to change all cells at the same time."
- Shown: Cells: the title of the screen that changes the cell at a position of a unit, and the button at its bottom that records the change; the button of the screen of an installed cell, on a unit that is not archived, that opens that screen; also on Units: the button under each position of the screen of a unit that has a cell, when the unit is not archived
- Arnaud:

### Text TX259
- Key: cellMadeOn
- Text: "Made {date}"
  - Origin: PROPOSED
  - Origin: REQ "A cell records its manufacture date as well as its installation date."
  - Origin: REQ "On my cells the manufacture date is just a year and a month, with no day (for example `2026-08`)."
- Shown: Cells: on the screen of a cell, the line of its manufacture date when it was entered as a month alone; also on Units: in the lines of each cell, installed or removed, on the screen of a unit
- Placeholder {date}: the manufacture date of the cell as it was entered, a year and a month, written YYYY-MM
- Arnaud:

### Text TX260
- Key: cellMadeUnknown
- Text: "Manufacture date not entered"
  - Origin: PROPOSED
- Shown: Cells: on the screen of a cell, in place of its manufacture date when none is entered; also on Units: in the lines of each cell, installed or removed, on the screen of a unit
- Arnaud:

### Text TX261
- Key: cellInstalledOn
- Text: "Installed {date}"
  - Origin: PROPOSED
  - Origin: REQ "A cell records its manufacture date as well as its installation date."
  - Origin: REQ "**Dates:** YYYY-MM-DD."
- Shown: Cells: on the screen of a cell, the line of its installation date; on the change of a cell, under each cell in place; also on Units: in the lines of each cell, installed or removed, on the screen of a unit
- Placeholder {date}: the installation date of the cell, written YYYY-MM-DD
- Arnaud:

### Text TX262
- Key: cellInstalledUnknown
- Text: "Installation date not entered"
  - Origin: PROPOSED
- Shown: Cells: on the screen of a cell, in place of its installation date when none is entered; on the change of a cell, under a cell in place that has none; also on Units: in the lines of each cell, installed or removed, on the screen of a unit
- Arnaud:

### Text TX263
- Key: cellRemovedOn
- Text: "Removed {date}"
  - Origin: PROPOSED
  - Origin: REQ "**Dates:** YYYY-MM-DD."
- Shown: Cells: on the screen of a cell that has a removal date, the line of that date; also on Units: in the lines of each removed cell, under the heading of the removed cells of the screen of a unit
- Placeholder {date}: the removal date of the cell, written YYYY-MM-DD
- Arnaud:

### Text TX264
- Key: cellTitle
- Text: "Cell"
  - Origin: PROPOSED
- Shown: Cells: the title of the screen of a cell, opened from the line of a cell on the screen of a unit
- Arnaud:

### Text TX265
- Key: cellNewTitle
- Text: "New cell"
  - Origin: PROPOSED
- Shown: Cells: the title of the form that enters a new cell at a position of a unit
- Arnaud:

### Text TX266
- Key: cellReadFailed
- Text: "This cell could not be read."
  - Origin: PROPOSED
- Shown: Cells: in place of the content of the screen of a cell, of the form of a corrected cell, and of the removal of a cell or the correction of its removal date, when the cell could not be read; a button under it tries again
- Arnaud:

### Text TX267
- Key: cellOfUnit
- Text: "Unit: {name}"
  - Origin: PROPOSED
- Shown: Cells: on the screen of a cell, under its position and type; at the top of the form of a new or corrected cell, of the change of a cell, and of the removal of a cell or the correction of its removal date
- Placeholder {name}: the name that the diver gave the unit of the cell
- Arnaud:

### Text TX268
- Key: cellKindGalvanic
- Text: "Galvanic cell"
  - Origin: PROPOSED
  - Origin: REQ "Some cells are galvanic, others are solid state sensors."
- Shown: Cells: the kind of a cell type that the cell types file gives as galvanic: under the name of the type on the screen of a cell, and under each cell type offered on the form of a cell and on the change of a cell; not shown when the name of the type is the same words
- Arnaud:

### Text TX269
- Key: cellKindSolidState
- Text: "Solid state sensor"
  - Origin: PROPOSED
  - Origin: REQ "Some cells are galvanic, others are solid state sensors."
- Shown: Cells: the kind of a cell type that the cell types file gives as a solid state sensor: under the name of the type on the screen of a cell, and under each cell type offered on the form of a cell and on the change of a cell; not shown when the name of the type is the same words
- Arnaud:

### Text TX270
- Key: cellKindNotDecided
- Text: "Kind not decided yet"
  - Origin: PROPOSED
- Shown: Cells: in place of the kind of a cell type whose content sheet leaves its kind open: under the name of the type on the screen of a cell, and under each cell type offered on the form of a cell and on the change of a cell
- Arnaud:

### Text TX271
- Key: cellArchivedUnitNotice
- Text: "Its unit is archived: no cell is entered, changed, removed or deleted on it. The dates of its cells can be corrected."
  - Origin: PROPOSED
- Shown: Cells: a neutral notice near the top of the screen of a cell, of the form of a new or corrected cell, of the change of a cell, and of the removal of a cell or the correction of its removal date, when the unit of the cell is archived
- Arnaud:

### Text TX272
- Key: cellRemovedNotice
- Text: "This cell was removed on {date}: it is no longer in the unit."
  - Origin: PROPOSED
  - Origin: REQ "**Dates:** YYYY-MM-DD."
- Shown: Cells: a neutral notice near the top of the screen of a removed cell
- Placeholder {date}: the removal date of the cell, written YYYY-MM-DD
- Arnaud:

### Text TX273
- Key: cellDatesHeader
- Text: "Age limits"
  - Origin: PROPOSED
  - Origin: REQ "It applies to the three age limits (installation, manufacture, solid state)."
- Shown: Cells: on the screen of an installed cell, the heading above the days of its age limits, when the rules give at least one age limit or the reason why none is dated, and when those days cannot be read
- Arnaud:

### Text TX274
- Key: cellDatesFromInstallation
- Text: "Counted from the installation date"
  - Origin: PROPOSED
  - Origin: REQ "It applies to the three age limits (installation, manufacture, solid state)."
  - Origin: REQ "The date of installation drives the end of life: most divers count from when the bag is opened."
  - Origin: REQ "People are talking about 15 years, that is ridiculous: we start with a 5 year limit, counted from the date of installation."
- Shown: Cells: on the screen of an installed cell, under the heading of the age limits, the heading of an age limit that the cell types file counts from the installation date, when its number was not edited by the diver
- Arnaud:

### Text TX275
- Key: cellDatesFromManufacture
- Text: "Counted from the manufacture date"
  - Origin: PROPOSED
  - Origin: REQ "It applies to the three age limits (installation, manufacture, solid state)."
  - Origin: REQ "Age from the date of manufacture: a second warning at 18 months from the date of manufacture."
- Shown: Cells: on the screen of an installed cell, under the heading of the age limits, the heading of an age limit that the cell types file counts from the manufacture date, when its number was not edited by the diver
- Arnaud:

### Text TX276
- Key: cellDatesFrom
- Text: "{level} from {date}"
  - Origin: PROPOSED
- Shown: Cells: on the screen of an installed cell, under the heading of an age limit, one line for each warning of that limit whose level and first day the rules give: the day on which the time before the limit starts, and the day on which the limit is reached
- Placeholder {level}: the word of the level of that warning, as the rules give it: the text of warningLevelInfo, warningLevelWarning or warningLevelCritical
- Placeholder {date}: the first day of that warning, written YYYY-MM-DD
- Arnaud:

### Text TX277
- Key: cellDatesAtLeastFrom
- Text: "{level}, or higher: not decided yet, from {date}"
  - Origin: PROPOSED
- Shown: Cells: on the screen of an installed cell, under the heading of an age limit, in place of the line of a warning whose level may be higher under a question of the content sheet that is still open
- Placeholder {level}: the word of the level of that warning, as the rules give it: the text of warningLevelInfo, warningLevelWarning or warningLevelCritical; the lowest level that the open questions leave
- Placeholder {date}: the first day of that warning, written YYYY-MM-DD
- Arnaud:

### Text TX278
- Key: cellDatesDayNotDecided
- Text: "{level}: the day is not decided yet."
  - Origin: PROPOSED
- Shown: Cells: on the screen of an installed cell, under the heading of an age limit, in place of the line of a warning whose first day is not decided because a question of the content sheet that is still open moves it
- Placeholder {level}: the word of the level of that warning, as the rules give it: the text of warningLevelInfo, warningLevelWarning or warningLevelCritical
- Arnaud:

### Text TX279
- Key: cellDatesLevelNotDecided
- Text: "From {date}: the level is not decided yet."
  - Origin: PROPOSED
- Shown: Cells: on the screen of an installed cell, under the heading of an age limit, in place of the line of a warning whose first day is given and whose level cannot be told
- Placeholder {date}: the first day of that warning, written YYYY-MM-DD
- Arnaud:

### Text TX280
- Key: cellDatesNoDay
- Text: "No date that the application can write reaches this limit."
  - Origin: PROPOSED
- Shown: Cells: on the screen of an installed cell, under the heading of an age limit, in place of its lines, or of the line of one of its warnings, when the day is after 9999-12-31, the last date that the application writes
- Arnaud:

### Text TX281
- Key: cellDatesUntil
- Text: "{level} until {date}"
  - Origin: PROPOSED
- Shown: Cells: on the screen of an installed cell, under the heading of an age limit, the line of a limit on the low side: its level is reached from the start of the age until the day given; the description of the key says that no shipped file has such a limit
- Placeholder {level}: the word of the level of that warning, as the rules give it: the text of warningLevelInfo, warningLevelWarning or warningLevelCritical
- Placeholder {date}: the limit date of that limit, written YYYY-MM-DD
- Arnaud:

### Text TX282
- Key: cellDatesEveryDay
- Text: "{level} on every day"
  - Origin: PROPOSED
- Shown: Cells: on the screen of an installed cell, under the heading of an age limit, the line of a limit on the low side whose day is after the last date that the application writes: its level is reached on every day
- Placeholder {level}: the word of the level of that warning, as the rules give it: the text of warningLevelInfo, warningLevelWarning or warningLevelCritical
- Arnaud:

### Text TX283
- Key: cellDatesNoInstallation
- Text: "No installation date: nothing to count from."
  - Origin: PROPOSED
- Shown: Cells: on the screen of an installed cell, under the heading of an age limit counted from the installation date, its line when the cell has no installation date
- Arnaud:

### Text TX284
- Key: cellDatesNoManufacture
- Text: "No manufacture date: nothing to count from."
  - Origin: PROPOSED
  - Origin: REQ "When a cell has no manufacture date, the warning from the manufacture date cannot be shown: a warning tells the user that the cell is missing its manufacture date, and it stays as long as the date is empty."
- Shown: Cells: on the screen of an installed cell, under the heading of an age limit counted from the manufacture date, its line when the cell has no manufacture date
- Arnaud:

### Text TX285
- Key: cellDatesNotRead
- Text: "The dates of the age limits cannot be read."
  - Origin: PROPOSED
- Shown: Cells: on the screen of an installed cell, under the heading of the age limits, in place of their days when the cell types file as it applies now cannot be built
- Arnaud:

### Text TX286
- Key: cellCorrect
- Text: "Correct the cell"
  - Origin: PROPOSED
- Shown: Cells: the button of the screen of a cell that opens its correction, for every cell, also on an archived unit; and the title of that form
- Arnaud:

### Text TX287
- Key: cellRemove
- Text: "Remove the cell"
  - Origin: PROPOSED
- Shown: Cells: the button of the screen of an installed cell, on a unit that is not archived, that opens its removal with no cell in its place; the title of that screen; and the button at its bottom that records the removal
- Arnaud:

### Text TX288
- Key: cellCorrectRemoval
- Text: "Correct the removal date"
  - Origin: PROPOSED
- Shown: Cells: the button of the screen of a removed cell that opens the correction of its removal date, also on an archived unit; and the title of that screen
- Arnaud:

### Text TX289
- Key: cellNotRemoved
- Text: "Put the cell back as installed"
  - Origin: PROPOSED
- Shown: Cells: the button of the screen of a removed cell, on a unit that is not archived, that puts it back as installed by clearing its removal date; and the button of the question asked before, that clears it
- Arnaud:

### Text TX290
- Key: cellNotRemovedQuestion
- Text: "Put this cell back as installed?"
  - Origin: PROPOSED
- Shown: Cells: the title of the question asked when the diver touches the button that puts a removed cell back as installed
- Arnaud:

### Text TX291
- Key: cellNotRemovedText
- Text: "Its removal date is cleared."
  - Origin: PROPOSED
- Shown: Cells: the text of that question, under its title
- Arnaud:

### Text TX292
- Key: cellNotRemovedKeep
- Text: "Keep it removed"
  - Origin: PROPOSED
- Shown: Cells: the button of that question that keeps the removal date, above the button that clears it; neither is the default one
- Arnaud:

### Text TX293
- Key: cellDelete
- Text: "Delete the cell"
  - Origin: PROPOSED
- Shown: Cells: the button at the bottom of the screen of a cell, on a unit that is not archived, that asks to delete the cell; and the button of the question asked before, that deletes it
- Arnaud:

### Text TX294
- Key: cellDeleteOnlyMistake
- Text: "Only for a cell entered by mistake. A cell that was in the unit is removed, not deleted."
  - Origin: PROPOSED
- Shown: Cells: the line above the button that deletes a cell, at the bottom of the screen of a cell, on a unit that is not archived
- Arnaud:

### Text TX295
- Key: cellDeleteQuestion
- Text: "Delete this cell?"
  - Origin: PROPOSED
- Shown: Cells: the title of the question asked when the diver touches the button that deletes a cell
- Arnaud:

### Text TX296
- Key: cellDeleteIrreversible
- Text: "The cell and its dates are deleted. This cannot be undone."
  - Origin: PROPOSED
- Shown: Cells: the text of that question, under its title
- Arnaud:

### Text TX297
- Key: cellDeleteKeep
- Text: "Keep the cell"
  - Origin: PROPOSED
- Shown: Cells: the button of that question that keeps the cell, above the button that deletes it; neither is the default one
- Arnaud:

### Text TX298
- Key: cellPositionLine
- Text: "Position {position}"
  - Origin: PROPOSED
  - Origin: REQ "The cells are entered in the order of the dive computer."
- Shown: Cells: on the form of a new cell, the line of its position, given by the unit and not chosen; the same line on the correction of a cell of an archived unit; on the correction of a cell of a unit that is not archived, each position offered in the choice of the position
- Placeholder {position}: the number of a position of the unit, from 1: for a new cell its own position, in the choice every position of the unit and the position of the cell
- Arnaud:

### Text TX299
- Key: cellPositionLabel
- Text: "Position"
  - Origin: PROPOSED
- Shown: Cells: on the correction of a cell of a unit that is not archived, the heading above the choice of the position, and the name of that choice for a screen reader
- Arnaud:

### Text TX300
- Key: cellTypeLabel
- Text: "Cell type"
  - Origin: PROPOSED
  - Origin: REQ "The rules live in the **cell type**."
- Shown: Cells: on the form of a new or corrected cell, the heading above the cell types offered, or above the type of the cell when it cannot be changed (a cell of an archived unit), and the name of the choice of the type for a screen reader
- Arnaud:

### Text TX301
- Key: cellNoTypeOffered
- Text: "No cell type is offered."
  - Origin: PROPOSED
- Shown: Cells: on the form of a new cell and on the change of a cell, in place of the cell types when the installed application offers none
- Arnaud:

### Text TX302
- Key: cellChooseType
- Text: "Choose a cell type."
  - Origin: PROPOSED
- Shown: Cells: on the form of a new or corrected cell and on the change of a cell, under the cell types, once the diver has touched the button that saves with no type chosen
- Arnaud:

### Text TX303
- Key: cellManufactureLabel
- Text: "Manufacture date, optional"
  - Origin: PROPOSED
  - Origin: REQ "A cell records its manufacture date as well as its installation date."
  - Origin: REQ "When a cell has no manufacture date, the warning from the manufacture date cannot be shown: a warning tells the user that the cell is missing its manufacture date, and it stays as long as the date is empty."
- Shown: Cells: on the form of a new or corrected cell, the heading above the field of the manufacture date; a screen reader reads it as the name of the field and of its calendar button
- Arnaud:

### Text TX304
- Key: cellManufactureHint
- Text: "YYYY-MM or YYYY-MM-DD"
  - Origin: PROPOSED
  - Origin: REQ "On my cells the manufacture date is just a year and a month, with no day (for example `2026-08`)."
  - Origin: REQ "**Dates:** YYYY-MM-DD."
- Shown: Cells: the hint inside the field of a manufacture date, on the form of a new or corrected cell and on the change of a cell; a screen reader reads it after the name of the field
- Arnaud:

### Text TX305
- Key: cellInstallationLabel
- Text: "Installation date, optional"
  - Origin: PROPOSED
  - Origin: REQ "A cell records its manufacture date as well as its installation date."
  - Origin: REQ "A cell without an installation date gets a warning that says so."
  - Origin: REQ "If no information are available, the user need to be able to input an approximate date for the last change date."
- Shown: Cells: on the form of a new or corrected cell, the heading above the field of the installation date, empty for a new cell; a screen reader reads it as the name of the field and of its calendar button
- Arnaud:

### Text TX306
- Key: cellDateHint
- Text: "YYYY-MM-DD"
  - Origin: REQ "**Dates:** YYYY-MM-DD."
- Shown: Cells: under the heading of each date field of the cells that takes a whole date (the installation date, the date of a change, the removal date), the line that gives the form of the date; a screen reader reads it after the name of the field
- Arnaud:

### Text TX307
- Key: cellDateFieldLabel
- Text: "Date"
  - Origin: PROPOSED
- Shown: Cells: the label and the hint inside each date field of the cells that takes a whole date, under the heading that names the date and the line that gives its form
- Arnaud:

### Text TX308
- Key: cellDateCalendar
- Text: "Open the calendar: {name}"
  - Origin: PROPOSED
- Shown: Cells: what a screen reader reads for the calendar button of each date field of the cells; not drawn
- Placeholder {name}: the heading of the field of that button: the text of cellManufactureLabel, cellInstallationLabel, cellChangeDateLabel, cellRemovalLabel or cellNewManufactureLabel
- Arnaud:

### Text TX309
- Key: cellDateErrorEmpty
- Text: "Write a date."
  - Origin: PROPOSED
- Shown: Cells: under the field of the date of a change and under the field of a removal date when it is left empty; the fields of the manufacture date and of the installation date may be empty
- Arnaud:

### Text TX310
- Key: cellDateErrorShape
- Text: "Write the date as YYYY-MM-DD."
  - Origin: PROPOSED
  - Origin: REQ "**Dates:** YYYY-MM-DD."
- Shown: Cells: under a date field of the cells that takes a whole date (the installation date, the date of a change, the removal date) when its text is not written as a whole date
- Arnaud:

### Text TX311
- Key: cellDateErrorYear
- Text: "This year cannot be written."
  - Origin: PROPOSED
- Shown: Cells: under a date field of the cells, the manufacture date included, when the year typed is 0000
- Arnaud:

### Text TX312
- Key: cellDateErrorMonth
- Text: "The month is from 01 to 12."
  - Origin: PROPOSED
- Shown: Cells: under a date field of the cells, the manufacture date included, when the month typed is not a month
- Arnaud:

### Text TX313
- Key: cellDateErrorDay
- Text: "This day does not exist in that month."
  - Origin: PROPOSED
- Shown: Cells: under a date field of the cells, the manufacture date included, when the day typed does not exist in its month
- Arnaud:

### Text TX314
- Key: cellDateErrorBefore
- Text: "This date is before {date}."
  - Origin: PROPOSED
- Shown: Cells: under the field of a removal date when the date is before the installation date of the cell, and under the field of the date of a change when the date is before the latest installation date of the cells in place
- Placeholder {date}: the earliest date that the field accepts, written YYYY-MM-DD: the installation date of the cell for a removal date, the latest installation date of the cells in place for the date of a change
- Arnaud:

### Text TX315
- Key: cellDateErrorAfterToday
- Text: "This date is after today."
  - Origin: PROPOSED
- Shown: Cells: under a date field of the cells, the manufacture date included, when the date is after today; for a manufacture date written as a month alone, when that month is after the present month
- Arnaud:

### Text TX316
- Key: cellManufactureErrorShape
- Text: "Write the date as YYYY-MM or YYYY-MM-DD."
  - Origin: PROPOSED
  - Origin: REQ "On my cells the manufacture date is just a year and a month, with no day (for example `2026-08`)."
- Shown: Cells: under the field of a manufacture date, on the form of a new or corrected cell and on the change of a cell, when its text is neither a year and a month nor a whole date
- Arnaud:

### Text TX317
- Key: cellManufactureAfterInstallation
- Text: "The manufacture date is after the installation date."
  - Origin: PROPOSED
- Shown: Cells: under the field of the manufacture date, on the form of a new or corrected cell, once the diver has touched the button that saves while the manufacture date is after the installation date typed; the cell is not saved
- Arnaud:

### Text TX318
- Key: cellManufactureAfterChange
- Text: "The manufacture date is after the date of the change."
  - Origin: PROPOSED
- Shown: Cells: under the field of the manufacture date of the new cell, on the change of a cell, once the diver has touched the button that records the change while that date is after the date of the change; the change is not recorded
- Arnaud:

### Text TX319
- Key: cellSave
- Text: "Save the cell"
  - Origin: PROPOSED
- Shown: Cells: the button at the bottom of the form of a new or corrected cell that saves it
- Arnaud:

### Text TX320
- Key: cellRecordedBefore
- Text: "{count, plural, =1{1 recorded checklist holds values of this cell dated before {date}.} other{{count} recorded checklists hold values of this cell dated before {date}.}}"
  - Origin: PROPOSED
- Shown: Cells: the title of the question asked when the diver saves the correction of a cell whose installation date changed, when recorded checklists hold values of the cell dated before the new date; not asked when there are none
- Placeholder {count}: the number of recorded checklists that hold values of the cell dated before the new installation date, read from the database; never 0
- Placeholder {date}: the new installation date, written YYYY-MM-DD
- Arnaud:

### Text TX321
- Key: cellRecordsUnchanged
- Text: "They are not changed."
  - Origin: PROPOSED
- Shown: Cells: the text of that question, under its title
- Arnaud:

### Text TX322
- Key: cellSaveNewDate
- Text: "Save the new date"
  - Origin: PROPOSED
- Shown: Cells: the button of that question that saves the corrected installation date, under the button that goes back to the form (the key unitFormStay); neither is the default one
- Arnaud:

### Text TX323
- Key: cellInPlace
- Text: "Cell in place"
  - Origin: PROPOSED
- Shown: Cells: on the change of a cell, the heading above the cell in place at the position, with its position, its type and its installation date
- Arnaud:

### Text TX324
- Key: cellChangeExplanation
- Text: "The cell in place is recorded as removed on this date, and the new cell as installed on the same date."
  - Origin: PROPOSED
  - Origin: REQ "Cells are changed one by one: we are not supposed to change all cells at the same time."
  - Origin: REQ "Utility: the user need to have the ability to tell the application that it changed the O2 cells (this sets the change date to now)."
- Shown: Cells: on the change of a cell, under the cell in place and above the field of the date of the change
- Arnaud:

### Text TX325
- Key: cellChangeDateLabel
- Text: "Date of the change"
  - Origin: PROPOSED
  - Origin: REQ "Utility: the user need to have the ability to tell the application that it changed the O2 cells (this sets the change date to now)."
  - Origin: REQ "If no information are available, the user need to be able to input an approximate date for the last change date."
- Shown: Cells: on the change of a cell, the heading above the field of the date of the change, which holds today until the diver types another day; a screen reader reads it as the name of the field and of its calendar button
- Arnaud:

### Text TX326
- Key: cellNewTypeLabel
- Text: "Type of the new cell"
  - Origin: PROPOSED
- Shown: Cells: on the change of a cell, the heading above the cell types offered for the new cell, and the name of that choice for a screen reader; the type of the cell in place is chosen at first when one cell is in place and its type is offered
- Arnaud:

### Text TX327
- Key: cellNewManufactureLabel
- Text: "Manufacture date of the new cell, optional"
  - Origin: PROPOSED
  - Origin: REQ "A cell records its manufacture date as well as its installation date."
- Shown: Cells: on the change of a cell, the heading above the field of the manufacture date of the new cell; a screen reader reads it as the name of the field and of its calendar button
- Arnaud:

### Text TX328
- Key: cellChangeNoCell
- Text: "No cell is entered at this position: enter it from the screen of the unit."
  - Origin: PROPOSED
- Shown: Cells: on the change of a cell, a neutral notice in place of the form when no cell is installed at the position, on a unit that is not archived; no button opens the change at such a position
- Arnaud:

### Text TX329
- Key: cellRemovalLabel
- Text: "Removal date"
  - Origin: PROPOSED
- Shown: Cells: on the removal of a cell and on the correction of its removal date, the heading above the field of the removal date, which holds today for an installed cell; a screen reader reads it as the name of the field and of its calendar button
- Arnaud:

### Text TX330
- Key: cellRemoveExplanation
- Text: "The cell is recorded as removed on this date, and no cell takes its place. To put a new cell in, change the cell instead."
  - Origin: PROPOSED
- Shown: Cells: on the removal of an installed cell, above the field of the removal date; not on the correction of a removal date
- Arnaud:

### Text TX331
- Key: cellSaveRemovalDate
- Text: "Save the removal date"
  - Origin: PROPOSED
- Shown: Cells: the button at the bottom of the correction of the removal date of a removed cell, that saves it
- Arnaud:

### Text TX332
- Key: cellDateFieldSpoken
- Text: "{name}, {form}"
  - Origin: PROPOSED
- Shown: Cells: what a screen reader reads for each date field of the cells: the name of the field, then the form of its date; not drawn
- Placeholder {name}: the heading of the field: the text of cellManufactureLabel, cellInstallationLabel, cellChangeDateLabel, cellRemovalLabel or cellNewManufactureLabel
- Placeholder {form}: the form of its date: the text of cellDateHint for a whole date, of cellManufactureHint for a manufacture date
- Arnaud:

### Text TX333
- Key: cellMadeOnDay
- Text: "Made {date}"
  - Origin: PROPOSED
  - Origin: REQ "A cell records its manufacture date as well as its installation date."
  - Origin: REQ "On my cells the manufacture date is just a year and a month, with no day (for example `2026-08`)."
- Shown: Cells: on the screen of a cell, the line of its manufacture date when it was entered with its day; also on Units: in the lines of each cell, installed or removed, on the screen of a unit
- Placeholder {date}: the manufacture date of the cell as it was entered, with its day, written YYYY-MM-DD
- Arnaud:

### Text TX334
- Key: cellDatesFromInstallationEdited
- Text: "Counted from the installation date (limit edited by you)"
  - Origin: PROPOSED
  - Origin: REQ "It applies to the three age limits (installation, manufacture, solid state)."
  - Origin: REQ "They are a configuration option that the user can edit, with 3 limiting factors:"
- Shown: Cells: on the screen of an installed cell, under the heading of the age limits, the heading of an age limit that the cell types file counts from the installation date, when the diver edited its number in the settings
- Arnaud:

### Text TX335
- Key: cellDatesFromManufactureEdited
- Text: "Counted from the manufacture date (limit edited by you)"
  - Origin: PROPOSED
  - Origin: REQ "It applies to the three age limits (installation, manufacture, solid state)."
  - Origin: REQ "They are a configuration option that the user can edit, with 3 limiting factors:"
- Shown: Cells: on the screen of an installed cell, under the heading of the age limits, the heading of an age limit that the cell types file counts from the manufacture date, when the diver edited its number in the settings
- Arnaud:

### Text TX336
- Key: cellChangeAt
- Text: "Change cell {position}"
  - Origin: PROPOSED
- Shown: Cells: what a screen reader reads for the button that changes the cell, under each position of the screen of a unit (Units) that has a cell, when the unit is not archived; not drawn
- Placeholder {position}: the number of the position under which the button stands, from 1
- Arnaud:

### Text TX337
- Key: cellSolidStateNotSupported
- Text: "A solid state sensor on this model: the only CCR model on our list that officially supports solid state sensors is the Halcyon Symbios."
  - Origin: PROPOSED
  - Origin: REQ "The only CCR model on our list that officially supports solid state sensors is the Halcyon Symbios."
  - Origin: ANSWER GENERAL R9
- Shown: Cells: in a box of the level warning, after the word of that level, where a solid state sensor is entered on a unit whose model does not officially support solid state sensors, which no shipped model does today: on the form of a new or corrected cell and on the change of a cell when such a type is chosen, and on the screen of an installed cell; also on Units, under the line of such a cell on the screen of a unit, and on Home, under the line of such a cell in the card of its unit. It blocks nothing and nothing of it is recorded in a run
- Arnaud:
