### Text TX23
- Key: homeLoading
- Text: "Opening the checklists…"
  - Origin: PROPOSED
- Shown: Home: under a spinner, in place of the home screen while its first read runs, at start.
- Arnaud:

### Text TX24
- Key: homeEmpty
- Text: "No checklist is installed."
  - Origin: PROPOSED
- Shown: Home: under the heading homeChecklistsHeader when the application ships no model, so that no model and no list is listed there.
- Arnaud:

### Text TX25
- Key: homeNameNotDecided
- Text: "Name not decided yet"
  - Origin: PROPOSED
- Shown: Home: in place of the name of a model that its content sheet leaves undecided: as the heading of the model among the checklists of the application, and on the card of a unit of that model. Also in place of a name left undecided on other screens: the name of a model in the list of units of the settings, on the archived units, on the screen of a unit and in the creation of a unit; the name of a cell type on the card of a unit, on the screen of a unit, on the cell screens and as the name of a group of the levels screen; the name of a hardware option on the screen of a unit, in its correction and in the creation of a unit.
- Arnaud:

### Text TX26
- Key: homeTitleNotDecided
- Text: "Title not decided yet"
  - Origin: PROPOSED
- Shown: Home: in place of the title of a list that its content sheet leaves undecided: on the row of the list among the checklists of the application, in the start buttons (runStartList, runStartListOn) and in the lines of the checklist in progress (runStartInProgress, runStartInProgressHere, runStartInProgressElsewhere, runStartRefusedInProgress). Also the title of the About tab of such a list, the title of such a reminder list on its screen, and the label of its button on the screen of a unit.
- Arnaud:

### Text TX27
- Key: homeKindChecklist
- Text: "Checklist"
  - Origin: PROPOSED
  - Origin: REQ "All the pre-entry lists (O2ptima Preflight, rEvo pre-jump check, JJ 9.2, FX CCR pre-jump drill) are shown as a reminder too, not as checklists to run just before entering the water, in the first version."
- Shown: Home: under the title of a list among the checklists of the application, when that list is a checklist that is run; the screen reader reads it after the title. Also on the About tab of the list, under its title.
- Arnaud:

### Text TX28
- Key: homeKindReminder
- Text: "Reminder"
  - Origin: PROPOSED
  - Origin: REQ "All the pre-entry lists (O2ptima Preflight, rEvo pre-jump check, JJ 9.2, FX CCR pre-jump drill) are shown as a reminder too, not as checklists to run just before entering the water, in the first version."
- Shown: Home: under the title of a list among the checklists of the application, when that list is a reminder list; the screen reader reads it after the title. Also on the About tab of the list, under its title.
- Arnaud:

### Text TX29
- Key: homeKindNotDecided
- Text: "Checklist or reminder: not decided yet"
  - Origin: PROPOSED
- Shown: Home: under the title of a list among the checklists of the application, when its content sheet leaves undecided whether it is a checklist or a reminder; the screen reader reads it after the title. Also on the About tab of the list, under its title.
- Arnaud:

### Text TX30
- Key: homeOpenSettings
- Text: "Settings"
  - Origin: PROPOSED
  - Origin: REQ "Settings with the user's name, its owned CCR units and default one (if only one unit is owned it is the default one), the possibility to select dark/light/system mode, the units (Metric / Imperial) and the language."
- Shown: Home: the tooltip of the button with a gear icon in the bar of the home screen, also what the screen reader reads for it; a touch opens the settings.
- Arnaud:

### Text TX31
- Key: homeTitle
- Text: "CCR Checklist"
  - Origin: REQ "The name under the icon is "CCR Checklist"."
- Shown: Home: the title in the bar of the home screen, the name under the icon (REQUIREMENTS.md, line 33; decision D53 (g)).
- Arnaud:

### Text TX32
- Key: homeUnitsHeader
- Text: "Your units"
  - Origin: PROPOSED
- Shown: Home: the heading above the units of the diver, under the checklist in progress and the notice on translations when they are shown.
- Arnaud:

### Text TX33
- Key: homeNoUnit
- Text: "No unit yet."
  - Origin: PROPOSED
- Shown: Home: under homeUnitsHeader when the diver has no unit that is not archived; the button homeAddUnit follows.
- Arnaud:

### Text TX34
- Key: homeAddUnit
- Text: "Add a unit"
  - Origin: PROPOSED
- Shown: Home: the button under the units that opens the creation of a unit, filled when the diver has no unit and outlined otherwise. Also the title in the bar of the screen that creates a unit.
- Arnaud:

### Text TX35
- Key: runStartHeader
- Text: "Checklists"
  - Origin: PROPOSED
- Shown: Home: not on the home screen itself: on the screen of a unit, the heading of the section of its checklists, above the buttons that start or continue a checklist and the button runStartPastChecklists.
- Arnaud:

### Text TX36
- Key: runStartList
- Text: "Start {title}"
  - Origin: PROPOSED
  - Origin: REQ "start a checklist process (process can be started for any units defined, but uses the `default` one by default)"
- Shown: Home: a button for each list that can be started on the default unit, under the card of the default unit, while no checklist is in progress; a touch starts the checklist on that unit and opens it at once. Also on the screen of a unit, one button for each list that can be started on that unit, while no checklist is in progress. While the start runs, the button shows runStartStarting.
- Placeholder {title}: the title of the list, from the shipped file of the list, in the language of the application; homeTitleNotDecided when its sheet leaves the title undecided
- Arnaud:

### Text TX37
- Key: runStartListOn
- Text: "Start {title} on {unit}"
  - Origin: PROPOSED
- Shown: Home: not drawn: what the screen reader reads for a button runStartList, on the home screen and on the screen of a unit.
- Placeholder {title}: the title of the list, from the shipped file of the list, in the language of the application; homeTitleNotDecided when its sheet leaves the title undecided
- Placeholder {unit}: the name that the diver gave the unit on which the button starts the checklist
- Arnaud:

### Text TX38
- Key: runStartStarting
- Text: "Starting…"
  - Origin: PROPOSED
- Shown: Home: in place of the label of a button runStartList while its start runs, beside an hourglass icon; the button then takes no touch. On the home screen and on the screen of a unit.
- Arnaud:

### Text TX39
- Key: runStartInProgress
- Text: "Checklist in progress: {title}, {unit}, {date}"
  - Origin: PROPOSED
  - Origin: REQ "One checklist at a time: a diver should be focused on the current checklist, so there is never more than one checklist in progress."
- Shown: Home: at the top of the home screen while a checklist is in progress, above the button runStartContinue; no start button is shown then.
- Placeholder {title}: the title of the list of the checklist in progress, from the copy of the list kept with that checklist; runTitle when that copy cannot be read, homeTitleNotDecided when its sheet leaves the title undecided
- Placeholder {unit}: the name that the diver gave the unit of the checklist in progress
- Placeholder {date}: the date of the checklist in progress, as YYYY-MM-DD
- Arnaud:

### Text TX40
- Key: runStartContinue
- Text: "Continue the checklist"
  - Origin: PROPOSED
  - Origin: REQ "When a checklist is reopened after a long pause, the earlier ticks stay as they are, and it reopens where it was left."
- Shown: Home: the button under runStartInProgress at the top of the home screen; a touch opens the checklist in progress where it was left. Also on the screen of the unit of the checklist in progress, under runStartInProgressHere.
- Arnaud:

### Text TX41
- Key: runStartInProgressHere
- Text: "A checklist is in progress on this unit: {title}, {date}."
  - Origin: PROPOSED
  - Origin: REQ "One checklist at a time: a diver should be focused on the current checklist, so there is never more than one checklist in progress."
- Shown: Home: not on the home screen: on the screen of the unit on which a checklist is in progress, in the section of its checklists, in place of the start buttons, above runStartContinue.
- Placeholder {title}: the title of the list of the checklist in progress, from the copy of the list kept with that checklist; runTitle when that copy cannot be read, homeTitleNotDecided when its sheet leaves the title undecided
- Placeholder {date}: the date of the checklist in progress, as YYYY-MM-DD
- Arnaud:

### Text TX42
- Key: runStartInProgressElsewhere
- Text: "A checklist is in progress on {unit}: {title}, {date}. It must be completed, aborted or cancelled before another one starts."
  - Origin: PROPOSED
  - Origin: REQ "A checklist in progress must be completed, aborted or cancelled before another one is started."
- Shown: Home: not on the home screen: on the screen of a unit while a checklist is in progress on another unit, in the section of its checklists, in place of the start buttons, above runStartOpenInProgress.
- Placeholder {unit}: the name that the diver gave the unit of the checklist in progress
- Placeholder {title}: the title of the list of the checklist in progress, from the copy of the list kept with that checklist; runTitle when that copy cannot be read, homeTitleNotDecided when its sheet leaves the title undecided
- Placeholder {date}: the date of the checklist in progress, as YYYY-MM-DD
- Arnaud:

### Text TX43
- Key: runStartOpenInProgress
- Text: "Open the checklist in progress"
  - Origin: PROPOSED
- Shown: Home: a button under runStartRefusedInProgress, when a start was refused because a checklist is in progress, on the home screen and on the screen of a unit; also on the screen of a unit under runStartInProgressElsewhere. A touch opens the checklist in progress.
- Arnaud:

### Text TX44
- Key: runStartRefusedInProgress
- Text: "The checklist did not start: a checklist is in progress on {unit}: {title}, {date}. It must be completed, aborted or cancelled before another one starts."
  - Origin: PROPOSED
  - Origin: REQ "A checklist in progress must be completed, aborted or cancelled before another one is started."
- Shown: Home: in a box under the button runStartList whose start was refused, on the home screen (under the default unit) and on the screen of a unit; nothing was written; said when the start is refused because a checklist is in progress, above the button runStartOpenInProgress.
- Placeholder {unit}: the name that the diver gave the unit of the checklist in progress
- Placeholder {title}: the title of the list of the checklist in progress, from the copy of the list kept with that checklist; runTitle when that copy cannot be read, homeTitleNotDecided when its sheet leaves the title undecided
- Placeholder {date}: the date of the checklist in progress, as YYYY-MM-DD
- Arnaud:

### Text TX45
- Key: runStartRefusedCells
- Text: "The checklist did not start: on {date}, {positions}. A checklist starts only when each cell position of the unit holds exactly one cell installed on the date of the checklist: enter or correct the cells first."
  - Origin: PROPOSED
- Shown: Home: in a box under the button runStartList whose start was refused, on the home screen (under the default unit) and on the screen of a unit; nothing was written; said when the start is refused for the cells of the unit (decision D61 (a)), above the button runStartOpenUnit on the home screen and above the button runStartShowCells on the screen of a unit.
- Placeholder {date}: the date for which the refused checklist was asked, as YYYY-MM-DD
- Placeholder {positions}: one text for each position that the refusal names, in order (runStartCellNone, runStartCellSeveral or runStartCellOther), joined by a comma and a space
- Arnaud:

### Text TX46
- Key: runStartCellNone
- Text: "position {position} has no cell installed"
  - Origin: PROPOSED
- Shown: Home: inside runStartRefusedCells, for a position where no cell is installed on the date of the checklist; on the home screen and on the screen of a unit.
- Placeholder {position}: the number of the cell position that the refusal names, from 1
- Arnaud:

### Text TX47
- Key: runStartCellSeveral
- Text: "position {position} has {count, plural, other{{count} cells}} installed"
  - Origin: PROPOSED
- Shown: Home: inside runStartRefusedCells, for a position where several cells are installed on the date of the checklist; on the home screen and on the screen of a unit.
- Placeholder {position}: the number of the cell position that the refusal names, from 1
- Placeholder {count}: the number of cells that the refusal names at that position, installed there on the date of the checklist
- Arnaud:

### Text TX48
- Key: runStartCellOther
- Text: "position {position} holds another cell than the one its values point to"
  - Origin: PROPOSED
- Shown: Home: inside runStartRefusedCells, for a position whose one cell is not the cell that values of the checklist point to; the runs repository gives that case only when the checklist already has values about cells, and a start has none, so the code that shows it under a start button is not expected to be reached.
- Placeholder {position}: the number of the cell position that the refusal names, from 1
- Arnaud:

### Text TX49
- Key: runStartOpenUnit
- Text: "Open the unit"
  - Origin: PROPOSED
- Shown: Home: a button under runStartRefusedCells on the home screen; a touch opens the screen of the unit, where its cells are entered or corrected.
- Arnaud:

### Text TX50
- Key: runStartShowCells
- Text: "Show the cells"
  - Origin: PROPOSED
- Shown: Home: not on the home screen: on the screen of a unit, a button under runStartRefusedCells; a touch moves the screen to the cells of the unit, by position.
- Arnaud:

### Text TX51
- Key: runStartRefusedArchived
- Text: "The checklist did not start: this unit is archived."
  - Origin: PROPOSED
- Shown: Home: in a box under the button runStartList whose start was refused, on the home screen (under the default unit) and on the screen of a unit; nothing was written; said when the start is refused because the unit is archived.
- Arnaud:

### Text TX52
- Key: runStartRefusedRetired
- Text: "The checklist did not start: this version of the application no longer ships it."
  - Origin: PROPOSED
- Shown: Home: in a box under the button runStartList whose start was refused, on the home screen (under the default unit) and on the screen of a unit; nothing was written; said when the start is refused because the installed application no longer ships the list.
- Arnaud:

### Text TX53
- Key: runStartRefusedGone
- Text: "The checklist did not start: this unit or this checklist no longer exists."
  - Origin: PROPOSED
- Shown: Home: in a box under the button runStartList whose start was refused, on the home screen (under the default unit) and on the screen of a unit; nothing was written; said when the start is refused because the unit or the list no longer exists.
- Arnaud:

### Text TX54
- Key: runStartNone
- Text: "No checklist can be started on this unit."
  - Origin: PROPOSED
- Shown: Home: not on the home screen: on the screen of a unit, in the section of its checklists, when no list can be started on the unit and no checklist is in progress.
- Arnaud:

### Text TX55
- Key: runStartReadFailed
- Text: "The checklists of this unit could not be read."
  - Origin: PROPOSED
- Shown: Home: not on the home screen: on the screen of a unit, in a box in place of the section of its checklists when they could not be read, or when the data could not be opened; the button commonTryAgain follows.
- Arnaud:

### Text TX56
- Key: runStartUnitsWhy
- Text: "Before the first checklist, choose Metric or Imperial: depths and weights are typed and shown in the units of this setting. It can be changed later in the settings."
  - Origin: PROPOSED
  - Origin: REQ "a setting, Metric or Imperial."
  - Origin: REQ "the Imperial setting only changes depths to feet and weights to pounds (lb)."
- Shown: Home: in the dialog titled settingsMeasurementHeader, above its two buttons settingsMetric and settingsImperial, when a start button runStartList is touched on the home screen or on the screen of a unit while Metric or Imperial is not chosen yet (decision D65 (f)); the choice is saved, then the checklist starts; leaving the dialog starts nothing.
- Arnaud:

### Text TX57
- Key: runStartPastChecklists
- Text: "Past checklists"
  - Origin: PROPOSED
  - Origin: REQ "List past checklists: each element of the list is clickable and shows a read-only representation of the checklist."
- Shown: Home: not on the home screen: on the screen of a unit, the last button of the section of its checklists; a touch opens the list of the past checklists of the unit.
- Arnaud:

### Text TX58
- Key: homeDefaultUnit
- Text: "Default unit"
  - Origin: PROPOSED
  - Origin: REQ "its owned CCR units and default one (if only one unit is owned it is the default one)"
- Shown: Home: on the card of the default unit, under its name and its model; the screen reader reads it with the card. Also in the list of units of the settings, under the default unit.
- Arnaud:

### Text TX59
- Key: homeOpenUnit
- Text: "Open the unit"
  - Origin: PROPOSED
- Shown: Home: not drawn: what the screen reader says that a touch on the card of a unit does (it opens the screen of the unit). Also on each unit of the screen of the archived units.
- Arnaud:

### Text TX60
- Key: homeModelNotReadable
- Text: "Model cannot be read"
  - Origin: PROPOSED
- Shown: Home: on the card of a unit, in place of the name of its model, when the installed application can no longer read that model (decision D43 (t)). Also in the list of units of the settings, on the archived units and on the screen of the unit.
- Arnaud:

### Text TX61
- Key: homeCellLine
- Text: "Cell {position} · {type}"
  - Origin: PROPOSED
- Shown: Home: on the card of a unit, the line of a cell that has a warning to show, above its warnings; the screen reader reads it with the card. Also the row of each installed cell on the screen of a unit, the heading of the screen of a cell, and the line of the cell on the screens that change and remove a cell.
- Placeholder {position}: the number of the cell position, from 1
- Placeholder {type}: the name of the cell type of the cell, from the shipped cell types; homeCellTypeNotShipped when the application no longer ships that type, homeNameNotDecided when its sheet leaves the name undecided
- Arnaud:

### Text TX62
- Key: homeCellNotEntered
- Text: "Cell {position}: not entered"
  - Origin: PROPOSED
- Shown: Home: on the card of a unit, a neutral line for each position where no cell is entered, when at least one other position of the unit holds a cell (a unit with none of its cells entered shows homeCellsNotEntered in place of these lines). Also on the screen of a unit, above the button that enters the cell of that position, under the same condition; on an archived unit for each empty position.
- Placeholder {position}: the number of the cell position, from 1
- Arnaud:

### Text TX63
- Key: homeCellTypeNotShipped
- Text: "Cell type no longer shipped"
  - Origin: PROPOSED
- Shown: Home: inside homeCellLine on the card of a unit, in place of the name of a cell type that the installed application no longer ships. Also on the screen of a unit, on the cell screens, and as the name of a group of the levels screen.
- Arnaud:

### Text TX64
- Key: homeChecklistsHeader
- Text: "Checklists of the application"
  - Origin: PROPOSED
- Shown: Home: the heading under the units and the button homeAddUnit, above the models and the lists that the application ships, each list row opening its About tab.
- Arnaud:

### Text TX65
- Key: homeReadFailed
- Text: "Your units could not be read."
  - Origin: PROPOSED
- Shown: Home: in place of the home screen when the data opened but could not be read, with the button commonTryAgain.
- Arnaud:

### Text TX66
- Key: homeCellsNotEntered
- Text: "None of the cells of this unit is entered."
  - Origin: PROPOSED
  - Origin: ANSWER GENERAL R10
- Shown: Home: on the card of a unit that has none of its cells entered: the sentence of a critical warning, in a red box, after the word of its level (warningLine), in place of the lines of its positions. Also on the screen of that unit, under the heading of its cells. Not on an archived unit, and not on a unit with only some of its cells entered (follow-up FU3). It blocks nothing and nothing of it is recorded.
- Arnaud:

### Text TX67
- Key: translationNoticeHide
- Text: "Hide this notice"
  - Origin: PROPOSED
  - Origin: ANSWER Q8
  - Origin: ANSWER Q21
- Shown: Home: the button of the notice on translations (translationNotice, TX9), at the top of the home screen when the application follows the language of the phone into Spanish, German or Polish; once touched, the notice never comes back, also after a change of language (decision D40 (m)).
- Arnaud:
