### Text TX338
- Key: warningLevelInfo
- Text: "Info"
  - Origin: PROPOSED
  - Origin: REQ "there are three levels, info (in blue for example), warning (in orange) and critical warning (in red)."
- Shown: Cell age lines: the word of the level info, at the start of the text of every warning of that level, in a box with the colours and the icon of that level; with the cell age lines on the home screen and the screen of a unit under the line of the cell, on the screen of a cell, and in the row of the age of the cells of a checklist (Run), and on the screen of a cell also in the lines of the dates of its age limits; also before each level on the Levels screen and in its dialog of a level, in the warnings of the rows, the timers and the worksheet of a checklist (Run, Timers, Worksheet), on the final confirmation (Closing), on a past checklist (History), and in the text of a cell age reminder (Notifications of Android)
- Arnaud:

### Text TX339
- Key: warningLevelWarning
- Text: "Warning"
  - Origin: PROPOSED
  - Origin: REQ "there are three levels, info (in blue for example), warning (in orange) and critical warning (in red)."
- Shown: Cell age lines: the word of the level warning, at the start of the text of every warning of that level, in a box with the colours and the icon of that level; with the cell age lines on the home screen and the screen of a unit under the line of the cell, on the screen of a cell, and in the row of the age of the cells of a checklist (Run), and on the screen of a cell also in the lines of the dates of its age limits; also before each level on the Levels screen and in its dialog of a level, in the warnings of the rows, the timers and the worksheet of a checklist (Run, Timers, Worksheet), on the final confirmation (Closing), on a past checklist (History), and in the text of a cell age reminder (Notifications of Android); also at the start of the warning of a solid state sensor on a model that does not officially support them (home screen, screen of a unit, screen of a cell)
- Arnaud:

### Text TX340
- Key: warningLevelCritical
- Text: "Critical warning"
  - Origin: PROPOSED
  - Origin: REQ "there are three levels, info (in blue for example), warning (in orange) and critical warning (in red)."
- Shown: Cell age lines: the word of the level critical warning, at the start of the text of every warning of that level, in a box with the colours and the icon of that level; with the cell age lines on the home screen and the screen of a unit under the line of the cell, on the screen of a cell, and in the row of the age of the cells of a checklist (Run), and on the screen of a cell also in the lines of the dates of its age limits; also before each level on the Levels screen and in its dialog of a level, in the warnings of the rows, the timers and the worksheet of a checklist (Run, Timers, Worksheet), on the final confirmation (Closing), on a past checklist (History), and in the text of a cell age reminder (Notifications of Android); also at the start of the warning of a unit with none of its cells entered (home screen, screen of a unit), of the notice of the final confirmation of a checklist that has a critical warning (Closing), and of the line of a past checklist that recorded one (History)
- Arnaud:

### Text TX341
- Key: warningLine
- Text: "{level}: {text}"
  - Origin: PROPOSED
- Shown: Cell age lines: the text of every warning box whose level is exactly its level: the word of the level, then the sentence of the warning; in the cell age lines on the home screen and the screen of a unit under the line of the cell, on the screen of a cell, and in the row of the age of the cells of a checklist (Run), and for the warning of a solid state sensor on a model that does not officially support them and of a unit with none of its cells entered; also on the Levels screen and in its dialog of a level (each level), in the warnings of the rows, the timers and the worksheet of a checklist (Run, Timers, Worksheet), on the final confirmation (Closing), on a past checklist (History), and as the text of a cell age reminder (Notifications of Android)
- Placeholder {level}: the word of the level of the warning: warningLevelInfo, warningLevelWarning or warningLevelCritical
- Placeholder {text}: the sentence of the warning: on the cell age lines, one of the sentences of the age or of the dates of a cell (cellAge*, cellManufactureDateMissing, cellInstallationDateMissing, cellWarningOther); on the other screens, the sentence of a limit, a timer, a closing line or a reminder
- Arnaud:

### Text TX342
- Key: warningAtLeastLine
- Text: "{level}, or higher: not decided yet. {text}"
  - Origin: PROPOSED
- Shown: Cell age lines: in place of warningLine when the level of a warning means at least that level, because a content sheet left a part of it open; in the cell age lines on the home screen and the screen of a unit under the line of the cell, on the screen of a cell, and in the row of the age of the cells of a checklist (Run); also in the warnings of the timers of a checklist (Timers) and as the text of a cell age reminder (Notifications of Android)
- Placeholder {level}: the word of the level of the warning: warningLevelInfo, warningLevelWarning or warningLevelCritical
- Placeholder {text}: the sentence of the warning: one of the sentences of the age or of the dates of a cell (cellAge*, cellManufactureDateMissing, cellInstallationDateMissing, cellWarningOther), the sentence of a timer, or the sentence of a cell age reminder
- Arnaud:

### Text TX343
- Key: ageMonths
- Text: "{count, plural, =1{1 month} other{{count} months}}"
  - Origin: PROPOSED
- Shown: Cell age lines: the number of an age limit counted in months, inside the sentences of the age of a cell (cellAgeNearing*, cellAgeReached*); also the age of each cell in the row of the age of the cells of a checklist (Run), and the number of a level counted in months on the Levels screen and in its dialog of a level
- Placeholder {count}: a whole number of months: the number of the age limit read from the cell types file as the settings apply it, the age of the cell counted by the rules in the row of a checklist, or the number of a level on the Levels screen
- Arnaud:

### Text TX344
- Key: ageYears
- Text: "{count, plural, =1{1 year} other{{count} years}}"
  - Origin: PROPOSED
- Shown: Cell age lines: the number of an age limit counted in years, inside the sentences of the age of a cell (cellAgeNearing*, cellAgeReached*); also the age of each cell in the row of the age of the cells of a checklist when it is counted in years (Run), and the number of a level counted in years on the Levels screen and in its dialog of a level
- Placeholder {count}: a whole number of years: the number of the age limit read from the cell types file as the settings apply it, the age of the cell counted by the rules in the row of a checklist, or the number of a level on the Levels screen
- Arnaud:

### Text TX345
- Key: cellAgeNearingInstallation
- Text: "Nearing its end of life: on {date} it reaches {limit} from its installation."
  - Origin: PROPOSED
  - Origin: REQ "We need to display a warning when the cells are nearing their end of life."
  - Origin: REQ "It applies to the three age limits (installation, manufacture, solid state)."
- Shown: Cell age lines: the sentence of the warning of the time before an age limit, after the word of its level, for a cell whose cell type the cell types file gives as galvanic and its limit counted from the installation date, when the rules give the day the limit is reached and the limit is a whole number of months or years; on the home screen and the screen of a unit under the line of the cell, on the screen of a cell, and in the row of the age of the cells of a checklist (Run)
- Placeholder {limit}: the age limit that raised the warning, read from the cell types file as the diver's settings apply it: its whole number with its unit in words (ageMonths or ageYears), followed by cellEditedLevel when the diver edited that limit
- Placeholder {date}: the day the limit is reached, from the dates of the rules, written YYYY-MM-DD
- Arnaud:

### Text TX346
- Key: cellAgeNearingInstallationNoDate
- Text: "Nearing its end of life: it nears {limit} from its installation."
  - Origin: PROPOSED
  - Origin: REQ "We need to display a warning when the cells are nearing their end of life."
  - Origin: REQ "It applies to the three age limits (installation, manufacture, solid state)."
- Shown: Cell age lines: as cellAgeNearingInstallation, when the day the limit is reached is not given by the rules (left open by the content sheet); on the home screen and the screen of a unit under the line of the cell, on the screen of a cell, and in the row of the age of the cells of a checklist (Run)
- Placeholder {limit}: the age limit that raised the warning, read from the cell types file as the diver's settings apply it: its whole number with its unit in words (ageMonths or ageYears), followed by cellEditedLevel when the diver edited that limit
- Arnaud:

### Text TX347
- Key: cellAgeNearingNoLimit
- Text: "Nearing its end of life."
  - Origin: PROPOSED
  - Origin: REQ "We need to display a warning when the cells are nearing their end of life."
- Shown: Cell age lines: the sentence of the warning of the time before an age limit, after the word of its level, for a cell whose cell type the cell types file gives as galvanic and its limit counted from the installation date, when the number of that limit is not a whole number of months or years; on the home screen and the screen of a unit under the line of the cell, on the screen of a cell, and in the row of the age of the cells of a checklist (Run)
- Arnaud:

### Text TX348
- Key: cellAgeNearingLimitInstallation
- Text: "Nearing an age limit: on {date} it reaches {limit} from its installation."
  - Origin: PROPOSED
  - Origin: REQ "We need to display a warning when the cells are nearing their end of life."
  - Origin: REQ "It applies to the three age limits (installation, manufacture, solid state)."
- Shown: Cell age lines: the sentence of the warning of the time before an age limit counted from the installation date, after the word of its level, for a cell that is not known to be galvanic (a solid state sensor, a kind that its sheet leaves open, or a line that is not given the kind), when the rules give the day the limit is reached and the limit is a whole number of months or years; on the home screen and the screen of a unit under the line of the cell, on the screen of a cell, and in the row of the age of the cells of a checklist (Run)
- Placeholder {limit}: the age limit that raised the warning, read from the cell types file as the diver's settings apply it: its whole number with its unit in words (ageMonths or ageYears), followed by cellEditedLevel when the diver edited that limit
- Placeholder {date}: the day the limit is reached, from the dates of the rules, written YYYY-MM-DD
- Arnaud:

### Text TX349
- Key: cellAgeNearingLimitManufacture
- Text: "Nearing an age limit: on {date} it reaches {limit} from its manufacture."
  - Origin: PROPOSED
  - Origin: REQ "We need to display a warning when the cells are nearing their end of life."
  - Origin: REQ "It applies to the three age limits (installation, manufacture, solid state)."
- Shown: Cell age lines: the sentence of the warning of the time before an age limit counted from the manufacture date, of any cell, after the word of its level, when the rules give the day the limit is reached and the limit is a whole number of months or years; on the home screen and the screen of a unit under the line of the cell, on the screen of a cell, and in the row of the age of the cells of a checklist (Run)
- Placeholder {limit}: the age limit that raised the warning, read from the cell types file as the diver's settings apply it: its whole number with its unit in words (ageMonths or ageYears), followed by cellEditedLevel when the diver edited that limit
- Placeholder {date}: the day the limit is reached, from the dates of the rules, written YYYY-MM-DD
- Arnaud:

### Text TX350
- Key: cellAgeNearingLimitInstallationNoDate
- Text: "Nearing an age limit: it nears {limit} from its installation."
  - Origin: PROPOSED
  - Origin: REQ "We need to display a warning when the cells are nearing their end of life."
  - Origin: REQ "It applies to the three age limits (installation, manufacture, solid state)."
- Shown: Cell age lines: as cellAgeNearingLimitInstallation, when the day the limit is reached is not given by the rules; on the home screen and the screen of a unit under the line of the cell, on the screen of a cell, and in the row of the age of the cells of a checklist (Run)
- Placeholder {limit}: the age limit that raised the warning, read from the cell types file as the diver's settings apply it: its whole number with its unit in words (ageMonths or ageYears), followed by cellEditedLevel when the diver edited that limit
- Arnaud:

### Text TX351
- Key: cellAgeNearingLimitManufactureNoDate
- Text: "Nearing an age limit: it nears {limit} from its manufacture."
  - Origin: PROPOSED
  - Origin: REQ "We need to display a warning when the cells are nearing their end of life."
  - Origin: REQ "It applies to the three age limits (installation, manufacture, solid state)."
- Shown: Cell age lines: as cellAgeNearingLimitManufacture, when the day the limit is reached is not given by the rules; on the home screen and the screen of a unit under the line of the cell, on the screen of a cell, and in the row of the age of the cells of a checklist (Run)
- Placeholder {limit}: the age limit that raised the warning, read from the cell types file as the diver's settings apply it: its whole number with its unit in words (ageMonths or ageYears), followed by cellEditedLevel when the diver edited that limit
- Arnaud:

### Text TX352
- Key: cellAgeNearingLimitNoLimit
- Text: "Nearing an age limit."
  - Origin: PROPOSED
  - Origin: REQ "We need to display a warning when the cells are nearing their end of life."
  - Origin: REQ "It applies to the three age limits (installation, manufacture, solid state)."
- Shown: Cell age lines: the sentence of the warning of the time before an age limit, after the word of its level, when the line cannot say which age limit raised it, or its number is not a whole number of months or years, and it is not the limit from the installation date of a cell known to be galvanic; on the home screen and the screen of a unit under the line of the cell, on the screen of a cell, and in the row of the age of the cells of a checklist (Run); also, as the sentence of a warning recorded by a checklist, in the rows of a checklist (Run), on the final confirmation (Closing) and on a past checklist (History), where every warning of the time before an age limit takes this sentence
- Arnaud:

### Text TX353
- Key: cellAgeReachedInstallation
- Text: "Age limit reached: {limit} from its installation."
  - Origin: PROPOSED
  - Origin: REQ "A cell past its age limit is a warning."
  - Origin: REQ "A solid state sensor past its limit is a warning."
- Shown: Cell age lines: the sentence of the warning of an age limit counted from the installation date that is reached, after the word of its level, when the limit is a whole number of months or years; on the home screen and the screen of a unit under the line of the cell, on the screen of a cell, and in the row of the age of the cells of a checklist (Run)
- Placeholder {limit}: the age limit that raised the warning, read from the cell types file as the diver's settings apply it: its whole number with its unit in words (ageMonths or ageYears), followed by cellEditedLevel when the diver edited that limit
- Arnaud:

### Text TX354
- Key: cellAgeReachedManufacture
- Text: "Age limit reached: {limit} from its manufacture."
  - Origin: PROPOSED
  - Origin: REQ "Age from the date of manufacture: a second warning at 18 months from the date of manufacture."
- Shown: Cell age lines: the sentence of the warning of an age limit counted from the manufacture date that is reached, after the word of its level, when the limit is a whole number of months or years; on the home screen and the screen of a unit under the line of the cell, on the screen of a cell, and in the row of the age of the cells of a checklist (Run)
- Placeholder {limit}: the age limit that raised the warning, read from the cell types file as the diver's settings apply it: its whole number with its unit in words (ageMonths or ageYears), followed by cellEditedLevel when the diver edited that limit
- Arnaud:

### Text TX355
- Key: cellAgeReachedNoLimit
- Text: "Age limit reached."
  - Origin: PROPOSED
  - Origin: REQ "A cell past its age limit is a warning."
- Shown: Cell age lines: the sentence of the warning of an age limit that is reached, after the word of its level, when the line cannot say which age limit raised it or its number is not a whole number of months or years; on the home screen and the screen of a unit under the line of the cell, on the screen of a cell, and in the row of the age of the cells of a checklist (Run); also, as the sentence of a warning recorded by a checklist, in the rows of a checklist (Run), on the final confirmation (Closing) and on a past checklist (History), where every warning of an age limit reached takes this sentence
- Arnaud:

### Text TX356
- Key: cellManufactureDateMissing
- Text: "Its manufacture date is missing: the warning from the manufacture date cannot be shown."
  - Origin: PROPOSED
  - Origin: REQ "When a cell has no manufacture date, the warning from the manufacture date cannot be shown: a warning tells the user that the cell is missing its manufacture date, and it stays as long as the date is empty."
- Shown: Cell age lines: the sentence of the warning of a cell without manufacture date, after the word of its level, on the home screen and the screen of a unit under the line of the cell, on the screen of a cell, and in the row of the age of the cells of a checklist (Run); also, as the sentence of a warning recorded by a checklist, in the rows of a checklist (Run), on the final confirmation (Closing) and on a past checklist (History)
- Arnaud:

### Text TX357
- Key: cellInstallationDateMissing
- Text: "Its installation date is missing."
  - Origin: PROPOSED
  - Origin: REQ "A cell without an installation date gets a warning that says so."
- Shown: Cell age lines: the sentence of the warning of a cell without installation date, after the word of its level, on the home screen and the screen of a unit under the line of the cell, on the screen of a cell, and in the row of the age of the cells of a checklist (Run); also, as the sentence of a warning recorded by a checklist, in the rows of a checklist (Run), on the final confirmation (Closing) and on a past checklist (History)
- Arnaud:

### Text TX358
- Key: cellWarningOther
- Text: "A warning about this cell."
  - Origin: PROPOSED
- Shown: Cell age lines: the sentence of a warning of a cell whose cause has no sentence of its own, after the word of its level, so that it is shown and never dropped; on the home screen and the screen of a unit under the line of the cell, on the screen of a cell, and in the row of the age of the cells of a checklist (Run)
- Arnaud:

### Text TX359
- Key: cellEditedLevel
- Text: "(edited)"
  - Origin: PROPOSED
- Shown: Cell age lines: the mark of a limit that the diver edited in the settings, in the sentences of the age of a cell: right after the number of the limit, or after the whole sentence when it shows no number; on the home screen and the screen of a unit under the line of the cell, on the screen of a cell, and in the row of the age of the cells of a checklist (Run)
- Arnaud:

### Text TX360
- Key: cellAgeCannotBeJudgedAll
- Text: "The cell types cannot be read: the age of this cell cannot be judged."
  - Origin: PROPOSED
- Shown: Cell age lines: one neutral box, with no colour of a level, in place of the warnings of the age of a cell when the cell types file as it applies now cannot be built; on the home screen and the screen of a unit under the line of the cell, on the screen of a cell, and in the row of the age of the cells of a checklist (Run)
- Arnaud:

### Text TX361
- Key: cellAgeCannotBeJudged
- Text: "Cannot be judged: {reason}"
  - Origin: PROPOSED
- Shown: Cell age lines: a neutral box, with no colour of a level, for each part of the age of a cell that cannot be judged for a reason of the rules; on the home screen and the screen of a unit under the line of the cell, on the screen of a cell, and in the row of the age of the cells of a checklist (Run); also on the screen of a cell, in the lines of the dates of its age limits, when a limit or a day cannot be judged for such a reason
- Placeholder {reason}: the reason of the rules, in words: one of the texts cannotJudgeCellTypeUnknown, cannotJudgeManufactureDateNotADate, cannotJudgeAgeLimit, cannotJudgeGeneralRule, cannotJudgeOther
- Arnaud:

### Text TX362
- Key: cannotJudgeCellTypeUnknown
- Text: "its cell type is not one this version of the application knows."
  - Origin: PROPOSED
- Shown: Cell age lines: the reason, inside cellAgeCannotBeJudged, when the cell type of the cell is not in the cell types file as it applies now; on the home screen and the screen of a unit under the line of the cell, on the screen of a cell, and in the row of the age of the cells of a checklist (Run), and on the screen of a cell in the lines of the dates of its age limits; also, as the reason of the rules, inside the lines of a checklist that say that something is not judged or not decided (Run), in the blockers and warnings of the final confirmation (Closing) and on a past checklist (History)
- Arnaud:

### Text TX363
- Key: cannotJudgeManufactureDateNotADate
- Text: "its manufacture date is not a date of the calendar."
  - Origin: PROPOSED
- Shown: Cell age lines: the reason, inside cellAgeCannotBeJudged, when the manufacture date of the cell, with the day of the month that a general rule gives it, is not a day of the calendar; on the home screen and the screen of a unit under the line of the cell, on the screen of a cell, and in the row of the age of the cells of a checklist (Run), and on the screen of a cell in the lines of the dates of its age limits; also, as the reason of the rules, inside the lines of a checklist that say that something is not judged or not decided (Run), in the blockers and warnings of the final confirmation (Closing) and on a past checklist (History)
- Arnaud:

### Text TX364
- Key: cannotJudgeAgeLimit
- Text: "an age limit of its cell type cannot be read."
  - Origin: PROPOSED
- Shown: Cell age lines: the reason, inside cellAgeCannotBeJudged, when an age limit of the cell type cannot be counted; on the home screen and the screen of a unit under the line of the cell, on the screen of a cell, and in the row of the age of the cells of a checklist (Run), and on the screen of a cell in the lines of the dates of its age limits; also, as the reason of the rules, inside the lines of a checklist that say that something is not judged or not decided (Run), in the blockers and warnings of the final confirmation (Closing) and on a past checklist (History)
- Arnaud:

### Text TX365
- Key: cannotJudgeGeneralRule
- Text: "a general rule of the cell types is missing or cannot be read."
  - Origin: PROPOSED
- Shown: Cell age lines: the reason, inside cellAgeCannotBeJudged, when a general rule of the cell types file that the age needs is missing or cannot be read; on the home screen and the screen of a unit under the line of the cell, on the screen of a cell, and in the row of the age of the cells of a checklist (Run), and on the screen of a cell in the lines of the dates of its age limits; also, as the reason of the rules, inside the lines of a checklist that say that something is not judged or not decided (Run), in the blockers and warnings of the final confirmation (Closing) and on a past checklist (History)
- Arnaud:

### Text TX366
- Key: cannotJudgeOther
- Text: "the application cannot name the reason."
  - Origin: PROPOSED
- Shown: Cell age lines: the reason, inside cellAgeCannotBeJudged, for any other reason of the rules, so that it is shown and never dropped; on the home screen and the screen of a unit under the line of the cell, on the screen of a cell, and in the row of the age of the cells of a checklist (Run), and on the screen of a cell in the lines of the dates of its age limits; also, as the reason of the rules, inside the lines of a checklist that say that something is not judged or not decided (Run), in the blockers and warnings of the final confirmation (Closing) and on a past checklist (History)
- Arnaud:

### Text TX367
- Key: cellNotDecidedYet
- Text: "Not decided yet (question {question})."
  - Origin: PROPOSED
- Shown: Cell age lines: a neutral box, with no colour of a level, for each level of the age of a cell that a draft content sheet left open; on the screen of a cell and in the row of the age of the cells of a checklist (Run), never on the home screen nor on the screen of a unit; also on the screen of a cell, in the lines of the dates of its age limits, when a limit or a day waits for a question
- Placeholder {question}: the identifier of the open question of the content sheet, as the cell types file writes it; in the cell age lines, when the entry carries a reason and no question, the reason in words (one of the cannotJudge* texts) in its place
- Arnaud:

### Text TX368
- Key: cellAgeHeader
- Text: "Today"
  - Origin: PROPOSED
- Shown: Cell age lines: the heading above the warnings of the age of a cell on the screen of a cell (Cells), for an installed cell only, and only when there is something to show
- Arnaud:
