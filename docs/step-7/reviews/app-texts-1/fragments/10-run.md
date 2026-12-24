### Text TX395
- Key: runTitle
- Text: "Checklist"
  - Origin: PROPOSED
- Shown: Run: the title in the bar of the screen of a checklist when the frozen copy of its list gives no known title (it cannot be read, or the sheet has not decided it); also on Home and Units, as the title of the list in the lines about a checklist in progress, and on Closing, as the title of the final confirmation, when that copy has no title
- Arnaud:

### Text TX396
- Key: runUnitsSettingNotChosen
- Text: "Choose Metric or Imperial in the settings before you enter this value."
  - Origin: PROPOSED
- Shown: Run: under the number field of a depth or a weight of a checklist in progress while the Metric or Imperial setting is not chosen, in place of its unit, above the button runOpenSettings; also, after a number typed for such a value, in the sentence of its row that shows that number, on Run, on History and in the step lines of the final confirmation on Closing; on a closed checklist and on History, the field itself shows the number with no unit
- Arnaud:

### Text TX397
- Key: runOpenSettings
- Text: "Open the settings"
  - Origin: PROPOSED
- Shown: Run: the button under the number field of a depth or a weight of a checklist in progress while the Metric or Imperial setting is not chosen; it opens Settings
- Arnaud:

### Text TX398
- Key: runLoading
- Text: "Opening the checklist…"
  - Origin: PROPOSED
- Shown: Run: with a spinner, while the screen of a checklist reads it for the first time
- Arnaud:

### Text TX399
- Key: runReadFailed
- Text: "The checklist could not be read."
  - Origin: PROPOSED
- Shown: Run: in place of the list when a read of the checklist failed, with the button commonTryAgain
- Arnaud:

### Text TX400
- Key: runGone
- Text: "This checklist no longer exists."
  - Origin: PROPOSED
- Shown: Run: in place of the list when the checklist of the screen no longer exists (it was cancelled, or never existed)
- Arnaud:

### Text TX401
- Key: runUnreadableInProgress
- Text: "This checklist cannot be read: nothing of it can be shown, and it cannot be completed."
  - Origin: PROPOSED
- Shown: Run: in place of the list when the screen cannot read the checklist and the checklist is in progress
- Arnaud:

### Text TX402
- Key: runUnreadableClosed
- Text: "This checklist cannot be read: nothing of it can be shown."
  - Origin: PROPOSED
- Shown: Run: in place of the list when the screen cannot read the checklist and the checklist is completed or aborted
- Arnaud:

### Text TX403
- Key: runClosedCompleted
- Text: "This checklist is completed: it can no longer be changed."
  - Origin: PROPOSED
  - Origin: REQ "Once a checklist is marked completed it is immutable: it can be neither modified nor deleted (in the first version at least)."
- Shown: Run: the first line of the list when the checklist that the screen shows is completed; its controls then take no touch
- Arnaud:

### Text TX404
- Key: runClosedAborted
- Text: "This checklist was aborted: it can no longer be changed."
  - Origin: PROPOSED
  - Origin: REQ "An aborted checklist is kept in the history and is immutable like a completed one."
- Shown: Run: the first line of the list when the checklist that the screen shows is aborted; its controls then take no touch
- Arnaud:

### Text TX405
- Key: runProgress
- Text: "{done} / {total}"
  - Origin: PROPOSED
- Shown: Run: under the bar, at the end of its line, on every checklist the screen shows, in progress or closed
- Placeholder {done}: the number of steps of the checklist that are answered (passed, failed or skipped), as digits
- Placeholder {total}: the number of steps of the checklist, among the rows that apply to the unit (a reminder and a note have no tick and are not counted), as digits
- Arnaud:

### Text TX406
- Key: runProgressSpoken
- Text: "{done} of {total} steps answered"
  - Origin: PROPOSED
- Shown: Run: what a screen reader reads for the progress under the bar (runProgress), in place of it
- Placeholder {done}: the number of steps of the checklist that are answered (passed, failed or skipped)
- Placeholder {total}: the number of steps of the checklist, among the rows that apply to the unit
- Arnaud:

### Text TX407
- Key: runNumbered
- Text: "{number}. {text}"
  - Origin: PROPOSED
- Shown: Run: the text of a row that has a number (a step, a note, a sub-step with no tick of its own), beside the box of a step; also on History, in the rows of the record of a past checklist, which the same row widget draws read-only
- Placeholder {number}: the number of the row as the list gives it
- Placeholder {text}: the text of the row from the frozen copy of its list, every printed part after the other, each blank replaced by the value typed for it (a number in the unit of its field, a text as typed, a duration in hours and minutes), or by a blank of underscores when nothing is typed
- Arnaud:

### Text TX408
- Key: runReminder
- Text: "Reminder: {text}"
  - Origin: PROPOSED
  - Origin: REQ "A reminder that is one step inside a checklist, such as the FX CCR pre-jump drill, is shown in place, without a tick."
- Shown: Run: the text of a reminder row that has no number, after the icon of a reminder, with no box; also on History, in the rows of the record of a past checklist, which the same row widget draws read-only
- Placeholder {text}: the text of the row from the frozen copy of its list, every printed part after the other, each blank replaced by the value typed for it (a number in the unit of its field, a text as typed, a duration in hours and minutes), or by a blank of underscores when nothing is typed
- Arnaud:

### Text TX409
- Key: runReminderNumbered
- Text: "{number}. Reminder: {text}"
  - Origin: PROPOSED
  - Origin: REQ "A reminder that is one step inside a checklist, such as the FX CCR pre-jump drill, is shown in place, without a tick."
- Shown: Run: the text of a reminder row that has a number, after the icon of a reminder, with no box; also on History, in the rows of the record of a past checklist, which the same row widget draws read-only
- Placeholder {number}: the number of the row as the list gives it
- Placeholder {text}: the text of the row from the frozen copy of its list, every printed part after the other, each blank replaced by the value typed for it (a number in the unit of its field, a text as typed, a duration in hours and minutes), or by a blank of underscores when nothing is typed
- Arnaud:

### Text TX410
- Key: runBoxPass
- Text: "Step {number}, {text}, {state}: touch to mark it passed"
  - Origin: PROPOSED
  - Origin: REQ "The diver marks a step as passed in one touch, on the box of the row; "failed" and "skipped / not applicable" are behind a second, separate control on the same row."
- Shown: Run: what a screen reader reads for the box of a step, or of a sub-step with a tick of its own, of a checklist in progress, when the step is not passed and no save of it runs; a touch on the box marks it passed; not on a closed checklist nor on History, where runBoxReadOnly is read
- Placeholder {number}: the number of the step as the row shows it; for a sub-step, which has no number of its own, the number of the step it is shown under
- Placeholder {text}: the text of the row from the frozen copy of its list, every printed part after the other, each blank replaced by the value typed for it (a number in the unit of its field, a text as typed, a duration in hours and minutes), or by a blank of underscores when nothing is typed
- Placeholder {state}: the state of the step in words (runStateNotAnswered, runStatePassed, runStateFailed or runStateSkipped), inside runStepStateOptional when the tick of the step is known to be optional
- Arnaud:

### Text TX411
- Key: runBoxClear
- Text: "Step {number}, {text}, {state}: touch to clear it"
  - Origin: PROPOSED
- Shown: Run: what a screen reader reads for the box of a passed step, or sub-step with a tick of its own, of a checklist in progress, when no save of it runs; a touch on the box clears it; not on a closed checklist nor on History
- Placeholder {number}: the number of the step as the row shows it; for a sub-step, which has no number of its own, the number of the step it is shown under
- Placeholder {text}: the text of the row from the frozen copy of its list, every printed part after the other, each blank replaced by the value typed for it (a number in the unit of its field, a text as typed, a duration in hours and minutes), or by a blank of underscores when nothing is typed
- Placeholder {state}: the state of the step in words (runStateNotAnswered, runStatePassed, runStateFailed or runStateSkipped), inside runStepStateOptional when the tick of the step is known to be optional
- Arnaud:

### Text TX412
- Key: runBoxSaving
- Text: "Step {number}: saving…"
  - Origin: PROPOSED
- Shown: Run: what a screen reader reads for the box of a step of a checklist in progress while the answer given to it is being saved (the box then shows a spinner)
- Placeholder {number}: the number of the step as the row shows it; for a sub-step, which has no number of its own, the number of the step it is shown under
- Arnaud:

### Text TX413
- Key: runOtherAnswers
- Text: "Other answers for step {number}"
  - Origin: PROPOSED
  - Origin: REQ "The diver marks a step as passed in one touch, on the box of the row; "failed" and "skipped / not applicable" are behind a second, separate control on the same row."
- Shown: Run: the tooltip of the second control at the end of the row of a step that has a number, on a checklist in progress, which a screen reader also reads; the control opens the sheet of the other answers of the step; not on a closed checklist nor on History
- Placeholder {number}: the number of the step
- Arnaud:

### Text TX414
- Key: runOtherAnswersTitle
- Text: "Step {number}"
  - Origin: PROPOSED
- Shown: Run: the title of the sheet that the second control of a step opens, on a checklist in progress; for a sub-step, the text of the sub-step is shown under it
- Placeholder {number}: the number of the step as the row shows it; for a sub-step, which has no number of its own, the number of the step it is shown under
- Arnaud:

### Text TX415
- Key: runAnswerFailed
- Text: "Failed"
  - Origin: PROPOSED
  - Origin: REQ "a step that failed gets a "failed" mark, which is recorded."
  - Origin: REQ "A sentence always starts with a capital letter, in the whole application."
- Shown: Run: in the sheet of the other answers of a step, the choice that marks the step failed; always offered there
- Arnaud:

### Text TX416
- Key: runAnswerSkipped
- Text: "Skipped / not applicable"
  - Origin: PROPOSED
  - Origin: REQ "A step can also be "skipped / not applicable", a state of its own, distinct from done."
  - Origin: REQ "A sentence always starts with a capital letter, in the whole application."
- Shown: Run: in the sheet of the other answers of a step, the choice that marks the step skipped; offered only on a step that may be skipped
- Arnaud:

### Text TX417
- Key: runAnswerClear
- Text: "Clear the answer"
  - Origin: PROPOSED
- Shown: Run: in the sheet of the other answers of a step, the choice that clears its answer; offered only when the step is answered
- Arnaud:

### Text TX418
- Key: runStateNotAnswered
- Text: "Not answered"
  - Origin: PROPOSED
- Shown: Run: in bold under the text of a step that is not answered, and inside what a screen reader reads for its box; also on History, in the rows of the record of a past checklist, which the same row widget draws read-only
- Arnaud:

### Text TX419
- Key: runStatePassed
- Text: "Passed"
  - Origin: PROPOSED
- Shown: Run: in bold under the text of a passed step, and inside what a screen reader reads for its box; also on History, in the rows of the record of a past checklist, which the same row widget draws read-only
- Arnaud:

### Text TX420
- Key: runStateFailed
- Text: "Failed"
  - Origin: PROPOSED
  - Origin: REQ "a step that failed gets a "failed" mark, which is recorded."
  - Origin: REQ "A sentence always starts with a capital letter, in the whole application."
- Shown: Run: in bold under the text of a failed step, and inside what a screen reader reads for its box; also on History, in the rows of the record of a past checklist, which the same row widget draws read-only
- Arnaud:

### Text TX421
- Key: runStateSkipped
- Text: "Skipped / not applicable"
  - Origin: PROPOSED
  - Origin: REQ "A step can also be "skipped / not applicable", a state of its own, distinct from done."
  - Origin: REQ "A sentence always starts with a capital letter, in the whole application."
- Shown: Run: in bold under the text of a skipped step, and inside what a screen reader reads for its box; also on History, in the rows of the record of a past checklist, which the same row widget draws read-only
- Arnaud:

### Text TX422
- Key: runStepStateOptional
- Text: "{state} (optional step)"
  - Origin: PROPOSED
  - Origin: REQ "a checklist can be completed with a step left unanswered if and only if that step is marked optional."
- Shown: Run: in bold under the text of a step whose tick is known to be optional, in place of the state alone, and inside what a screen reader reads for its box; also on History, in the rows of the record of a past checklist, which the same row widget draws read-only
- Placeholder {state}: the state of the step in words: runStateNotAnswered, runStatePassed, runStateFailed or runStateSkipped
- Arnaud:

### Text TX423
- Key: runTickNotDecided
- Text: "Whether this step may be left unanswered is not decided yet (question {question})."
  - Origin: PROPOSED
- Shown: Run: a neutral line under a step whose tick (mandatory or optional) its content sheet has not decided; also on History, in the rows of the record of a past checklist, which the same row widget draws read-only
- Placeholder {question}: the identifier of the question that the content sheet leaves open, as the checklist file of the run writes it (docs/step-7/checklist-format.md)
- Arnaud:

### Text TX424
- Key: runKindNotDecided
- Text: "What this row is, is not decided yet (question {question}): nothing can be entered here."
  - Origin: PROPOSED
- Shown: Run: a neutral line under the text of a row whose kind its content sheet has not decided; also on History, in the rows of the record of a past checklist, which the same row widget draws read-only
- Placeholder {question}: the identifier of the question that the content sheet leaves open, as the checklist file of the run writes it (docs/step-7/checklist-format.md)
- Arnaud:

### Text TX425
- Key: runAppliesNotDecided
- Text: "Whether this row applies to the unit is not decided yet (question {question}): it is shown."
  - Origin: PROPOSED
- Shown: Run: a neutral line under a row whose hardware its content sheet has not decided; also on History, in the rows of the record of a past checklist, which the same row widget draws read-only
- Placeholder {question}: the identifier of the question that the content sheet leaves open, as the checklist file of the run writes it (docs/step-7/checklist-format.md); when the run view gives a reason in place of a question (whyText in lib/ui/run/run_texts.dart), that reason in words, one of the texts of the reasons of the rules
- Arnaud:

### Text TX426
- Key: runValuesNotDecided
- Text: "Whether this row has values to enter is not decided yet (question {question})."
  - Origin: PROPOSED
- Shown: Run: a neutral line under a row whose values its content sheet has not decided; also on History, in the rows of the record of a past checklist, which the same row widget draws read-only
- Placeholder {question}: the identifier of the question that the content sheet leaves open, as the checklist file of the run writes it (docs/step-7/checklist-format.md); when the run view gives a reason in place of a question (whyText in lib/ui/run/run_texts.dart), that reason in words, one of the texts of the reasons of the rules
- Arnaud:

### Text TX427
- Key: runSectionTitleNotDecided
- Text: "The title of this section is not decided yet (question {question})."
  - Origin: PROPOSED
- Shown: Run: a neutral line in place of the title of a section that its content sheet has not decided; also on History, in the record of a past checklist
- Placeholder {question}: the identifier of the question that the content sheet leaves open, as the checklist file of the run writes it (docs/step-7/checklist-format.md)
- Arnaud:

### Text TX428
- Key: runNotDecidedYet
- Text: "Not decided yet (question {question})."
  - Origin: PROPOSED
- Shown: Run: in place of a text of the list that its content sheet has not decided (the text of a row, an option, the label of a value or of a column of a worksheet, a text of the application shown with a row), and in a neutral judgement box that waits for a question; also on History, in the history list and the record of a past checklist (its title, its rows, its judgements), and on Closing, in the final confirmation (its title, the labels of the values, the lines of what stops a completion)
- Placeholder {question}: the identifier of the question that the content sheet leaves open, as the checklist file of the run writes it (docs/step-7/checklist-format.md)
- Arnaud:

### Text TX429
- Key: runNotJudged
- Text: "Not judged: {reason}"
  - Origin: PROPOSED
- Shown: Run: in a neutral judgement box where the rules could not judge something, with why; also inside the line of a cell that takes no value (runCellTakesNoValue); also on Closing, in the judgements and the lines of what stops a completion of the final confirmation, and on History, in the record of a past checklist
- Placeholder {reason}: the reason the rules give, in words: runReasonNoCell, runReasonZeroDivisor, or one of the texts of the reasons about cells and general rules (cannotJudgeCellTypeUnknown, cannotJudgeManufactureDateNotADate, cannotJudgeAgeLimit, cannotJudgeGeneralRule, cannotJudgeOther)
- Arnaud:

### Text TX430
- Key: runReasonNoCell
- Text: "no cell is known for this value."
  - Origin: PROPOSED
- Shown: Run: the reason inside runNotJudged when a value of a cell is about no cell; also where a reason stands in place of a question (runAppliesNotDecided, runValuesNotDecided, runUnitNotDecided, runWarningAtLeast); also on Closing, in the list of the final confirmation, and on History, in the record of a past checklist
- Arnaud:

### Text TX431
- Key: runReasonZeroDivisor
- Text: "a number the computation divides by is zero."
  - Origin: PROPOSED
- Shown: Run: the reason inside runNotJudged when a number that a computation divides by is zero; also where a reason stands in place of a question (runAppliesNotDecided, runValuesNotDecided, runUnitNotDecided, runWarningAtLeast); also on Closing, in the list of the final confirmation, and on History, in the record of a past checklist
- Arnaud:

### Text TX432
- Key: runWarningAtLeast
- Text: "{level}, or higher: not decided yet (question {questions}). {text}"
  - Origin: PROPOSED
- Shown: Run: a judgement box in the colours of its level, under the thing it judges (a value, a step, a timer, or the checklist as a whole at the top of the list), for a warning whose level is at least that level and may be higher until its questions are answered; also on Closing, in the list of the final confirmation, and on History, in the record of a past checklist; on History, for an aborted checklist that could not be judged when it was aborted, its text is historyNotJudgedAtAbort
- Placeholder {level}: the word of the level of the warning: warningLevelInfo, warningLevelWarning or warningLevelCritical
- Placeholder {questions}: what may raise the level, one after the other separated by a comma and a space: for each, the identifier of the question that the content sheet leaves open, as the checklist file of the run writes it (docs/step-7/checklist-format.md); when the run view gives a reason in place of a question (whyText in lib/ui/run/run_texts.dart), that reason in words, one of the texts of the reasons of the rules
- Placeholder {text}: what the warning says: one of the warning sentences of the run (runWarningAbove to runWarningNotJudgedAtClosing) or of the cells (cellAgeReachedNoLimit, cellAgeNearingLimitNoLimit, cellInstallationDateMissing, cellManufactureDateMissing); historyNotJudgedAtAbort on History in the case said above
- Arnaud:

### Text TX433
- Key: runWarningAbove
- Text: "Above {limit}."
  - Origin: PROPOSED
  - Origin: REQ "A printed limit is read as it is written: ">" or "<" leaves the number itself outside the limit, and "between", "min", "max" or "x to y" keep it inside."
- Shown: Run: the text of a warning box (after the word of its level, or inside runWarningAtLeast) raised by a typed or computed value above a limit whose number itself does not raise it; also on Closing, in the list of the final confirmation, and on History, in the record of a past checklist
- Placeholder {limit}: the number of the limit that raised the warning, from the frozen checklist, as stored with the decimal mark of the phone; with its unit after it (runNumberWithUnit) when the limit has one: runUnitMonths or runUnitYears, or the unit as the checklist file writes it
- Arnaud:

### Text TX434
- Key: runWarningAtOrAbove
- Text: "At or above {limit}."
  - Origin: PROPOSED
  - Origin: REQ "A printed limit is read as it is written: ">" or "<" leaves the number itself outside the limit, and "between", "min", "max" or "x to y" keep it inside."
- Shown: Run: the text of a warning box (after the word of its level, or inside runWarningAtLeast) raised by a typed or computed value at or above a limit whose number itself raises it; also on Closing, in the list of the final confirmation, and on History, in the record of a past checklist
- Placeholder {limit}: the number of the limit that raised the warning, from the frozen checklist, as stored with the decimal mark of the phone; with its unit after it (runNumberWithUnit) when the limit has one: runUnitMonths or runUnitYears, or the unit as the checklist file writes it
- Arnaud:

### Text TX435
- Key: runWarningBelow
- Text: "Below {limit}."
  - Origin: PROPOSED
  - Origin: REQ "A printed limit is read as it is written: ">" or "<" leaves the number itself outside the limit, and "between", "min", "max" or "x to y" keep it inside."
- Shown: Run: the text of a warning box (after the word of its level, or inside runWarningAtLeast) raised by a typed or computed value below a limit whose number itself does not raise it; also on Closing, in the list of the final confirmation, and on History, in the record of a past checklist
- Placeholder {limit}: the number of the limit that raised the warning, from the frozen checklist, as stored with the decimal mark of the phone; with its unit after it (runNumberWithUnit) when the limit has one: runUnitMonths or runUnitYears, or the unit as the checklist file writes it
- Arnaud:

### Text TX436
- Key: runWarningAtOrBelow
- Text: "At or below {limit}."
  - Origin: PROPOSED
  - Origin: REQ "A printed limit is read as it is written: ">" or "<" leaves the number itself outside the limit, and "between", "min", "max" or "x to y" keep it inside."
- Shown: Run: the text of a warning box (after the word of its level, or inside runWarningAtLeast) raised by a typed or computed value at or below a limit whose number itself raises it; also on Closing, in the list of the final confirmation, and on History, in the record of a past checklist
- Placeholder {limit}: the number of the limit that raised the warning, from the frozen checklist, as stored with the decimal mark of the phone; with its unit after it (runNumberWithUnit) when the limit has one: runUnitMonths or runUnitYears, or the unit as the checklist file writes it
- Arnaud:

### Text TX437
- Key: runWarningOutsideLimit
- Text: "Outside a limit of the checklist."
  - Origin: PROPOSED
- Shown: Run: the text of a warning box raised by a typed or computed value outside a limit that is not one number on one side (a tolerance), or whose side, or whether its number itself raises it, is left open; also on Closing, in the list of the final confirmation, and on History, in the record of a past checklist
- Arnaud:

### Text TX438
- Key: runWarningAnswersRule
- Text: "Does not agree with another answer of this checklist."
  - Origin: PROPOSED
- Shown: Run: the text of a warning box raised by a rule between two answers of the checklist; also on Closing, in the list of the final confirmation, and on History, in the record of a past checklist
- Arnaud:

### Text TX439
- Key: runWarningFailedStep
- Text: "This step failed."
  - Origin: PROPOSED
  - Origin: REQ "A failed step is a warning if the step is optional and a critical warning if it is mandatory, which means every step that is not optional."
- Shown: Run: the text of the warning box of a failed step, under the step; also on Closing, in the list of the final confirmation, and on History, in the record of a past checklist
- Arnaud:

### Text TX440
- Key: runWarningTimedTestStopped
- Text: "The test was stopped before its duration."
  - Origin: PROPOSED
  - Origin: REQ "A timed test stopped before its duration is recorded and is a warning; this includes the pre-breathe."
- Shown: Run: the text of the warning box of a timed test that was stopped before its duration, under its timer; also on Closing, in the list of the final confirmation, and on History, in the record of a past checklist
- Arnaud:

### Text TX441
- Key: runWarningSolidStateZero
- Text: "The solid state sensor reads 0 mV in air."
  - Origin: PROPOSED
  - Origin: REQ "When a solid state sensor reads 0 mV in air, it is a critical warning: the potential causes are multiple (lack of power, faulty wiring, sensor failure, reversed polarity, etc.) but are all life threatening."
- Shown: Run: the text of the warning box raised when a solid state sensor reads 0 mV in air, under the value of the cell; also on Closing, in the list of the final confirmation, and on History, in the record of a past checklist
- Arnaud:

### Text TX442
- Key: runWarningNotJudgedAtClosing
- Text: "This checklist could not be judged when it was closed."
  - Origin: PROPOSED
- Shown: Run: the text of the warning box that a closing recorded for a checklist that the rules could not judge, in a judgement box of a closed checklist; also on Closing, and on History in the record of a past checklist that was not aborted (an aborted one shows historyNotJudgedAtAbort in its place)
- Arnaud:

### Text TX443
- Key: runNumberWithUnit
- Text: "{number} {unit}"
  - Origin: PROPOSED
- Shown: Run: a number followed by its unit: inside the text of a warning that names its limit; in the sentence of a row, for a number typed for a value whose unit follows the Metric or Imperial setting or is not decided; as the value of a number field on a closed checklist; also on History (the same places in a record) and on Closing (the warnings and the step lines of the final confirmation)
- Placeholder {number}: the number as stored, with the decimal mark of the phone and the decimals as typed
- Placeholder {unit}: the unit in words or symbols: runUnitMetres, runUnitFeet, runUnitKilograms, runUnitPounds, runUnitMonths or runUnitYears, the unit as the checklist file writes it, or the sentence runUnitsSettingNotChosen or runUnitNotDecided when the unit is not known
- Arnaud:

### Text TX444
- Key: runLabelledValue
- Text: "{label}: {value}"
  - Origin: PROPOSED
- Shown: Run: a value shown with no field, its label then the value: the values of a closed checklist (a number, a text, a duration in hours and minutes, the date and the time), also as what a screen reader reads for a value of a worksheet table; also on History, in the head of a record (the diver, the location, the buddy and the other lines of its head), its free notes and its rows
- Placeholder {label}: the label of the value, of the field or of the line, with no colon at its end
- Placeholder {value}: the value as shown (a number with its unit, a text, a duration, the date and the time, the free notes) or runNoValue when nothing is stored
- Arnaud:

### Text TX445
- Key: runNoValue
- Text: "nothing entered"
  - Origin: PROPOSED
- Shown: Run: in place of a value with nothing stored, after its label (runLabelledValue), on a closed checklist; also on History, in the head of a record, its free notes and its rows
- Arnaud:

### Text TX446
- Key: runUnitMetres
- Text: "m"
  - Origin: PROPOSED
  - Origin: REQ "the Imperial setting only changes depths to feet and weights to pounds (lb)."
- Shown: Run: beside the number field of a depth under the Metric setting; also after a number typed for a depth in the sentence of its row and as the value on a closed checklist; also on History and on Closing, where the same sentence is shown
- Arnaud:

### Text TX447
- Key: runUnitFeet
- Text: "ft"
  - Origin: PROPOSED
  - Origin: REQ "the Imperial setting only changes depths to feet and weights to pounds (lb)."
- Shown: Run: beside the number field of a depth under the Imperial setting; also after a number typed for a depth in the sentence of its row and as the value on a closed checklist; also on History and on Closing, where the same sentence is shown
- Arnaud:

### Text TX448
- Key: runUnitKilograms
- Text: "kg"
  - Origin: PROPOSED
  - Origin: REQ "the Imperial setting only changes depths to feet and weights to pounds (lb)."
- Shown: Run: beside the number field of a weight under the Metric setting; also after a number typed for a weight in the sentence of its row and as the value on a closed checklist; also on History and on Closing, where the same sentence is shown
- Arnaud:

### Text TX449
- Key: runUnitPounds
- Text: "lb"
  - Origin: PROPOSED
  - Origin: REQ "the Imperial setting only changes depths to feet and weights to pounds (lb)."
- Shown: Run: beside the number field of a weight under the Imperial setting; also after a number typed for a weight in the sentence of its row and as the value on a closed checklist; also on History and on Closing, where the same sentence is shown
- Arnaud:

### Text TX450
- Key: runUnitMonths
- Text: "months"
  - Origin: PROPOSED
- Shown: Run: the unit of a value or a limit in months: beside its field, after its value on a closed checklist, and after the number of a limit inside the text of a warning; also on History and on Closing, where the same values and warnings are shown
- Arnaud:

### Text TX451
- Key: runUnitYears
- Text: "years"
  - Origin: PROPOSED
- Shown: Run: the unit of a value or a limit in years: beside its field, after its value on a closed checklist, and after the number of a limit inside the text of a warning; also on History and on Closing, where the same values and warnings are shown
- Arnaud:

### Text TX452
- Key: runUnitNotDecided
- Text: "Unit not decided yet (question {question})"
  - Origin: PROPOSED
- Shown: Run: a neutral line under the number field of a value whose unit its content sheet has not decided, in place of its unit; also after the number typed for it, in the sentence of its row and as its value on a closed checklist; also on History and on Closing, where the same sentence is shown
- Placeholder {question}: the identifier of the question that the content sheet leaves open, as the checklist file of the run writes it (docs/step-7/checklist-format.md); when the run view gives a reason in place of a question (whyText in lib/ui/run/run_texts.dart), that reason in words, one of the texts of the reasons of the rules
- Arnaud:

### Text TX453
- Key: runRequired
- Text: "Required"
  - Origin: PROPOSED
  - Origin: REQ "If a field is marked mandatory, a value is needed to move forward: a checklist cannot be completed while a mandatory value is missing."
- Shown: Run: under a field of a value of a checklist in progress (a number field, also in the table of a worksheet, a text field or the two fields of a value in hours and minutes), while it holds no value, when the value is required: on a mandatory step, a step whose tick is not decided, an optional step that is passed, or a row with no tick
- Arnaud:

### Text TX454
- Key: runOptional
- Text: "Optional"
  - Origin: PROPOSED
- Shown: Run: under a field of a value of a checklist in progress (a number field, also in the table of a worksheet, a text field or the two fields of a value in hours and minutes), while it holds no value, when the value may stay empty; also under the fields of the location and of the buddy of the head of the list
- Arnaud:

### Text TX455
- Key: runRequiredNotDecided
- Text: "Whether this value is required is not decided yet (question {question})."
  - Origin: PROPOSED
- Shown: Run: under a field of a value of a checklist in progress (a number field, also in the table of a worksheet, a text field or the two fields of a value in hours and minutes), while it holds no value, when its content sheet has not decided whether the value is required
- Placeholder {question}: the identifier of the question that the content sheet leaves open, as the checklist file of the run writes it (docs/step-7/checklist-format.md)
- Arnaud:

### Text TX456
- Key: runMissing
- Text: "Missing: needed to complete the checklist."
  - Origin: PROPOSED
  - Origin: REQ "If a field is marked mandatory, a value is needed to move forward: a checklist cannot be completed while a mandatory value is missing."
- Shown: Run: under a field of a value of a checklist in progress (a number field, also in the table of a worksheet, a text field or the two fields of a value in hours and minutes), once the field has lost the focus, where the run view says that the empty value stops a completion
- Arnaud:

### Text TX457
- Key: runNotANumber
- Text: "Not a number yet: kept as typed, and counted as missing."
  - Origin: PROPOSED
- Shown: Run: a neutral line under a number field of a checklist in progress whose typed text is not a number, once the field has lost the focus; under the value kept as typed on a closed checklist; also on History, in the record of a past checklist
- Arnaud:

### Text TX458
- Key: runNotSaved
- Text: "Not saved: what you entered is still shown here."
  - Origin: PROPOSED
- Shown: Run: a neutral line under a field, under a step or under the date and the time of a checklist in progress, when the save of what was typed or answered failed
- Arnaud:

### Text TX459
- Key: runNotSavedNotStorable
- Text: "Not saved: this cannot be stored as typed."
  - Origin: PROPOSED
- Shown: Run: a neutral line under a field or a step of a checklist in progress, when the database cannot store what was typed
- Arnaud:

### Text TX460
- Key: runNotSavedClosed
- Text: "Not saved: the checklist was closed or cancelled."
  - Origin: PROPOSED
- Shown: Run: a neutral line under a field or a step, when a save is refused because the checklist was closed or cancelled meanwhile
- Arnaud:

### Text TX461
- Key: runValueTypeNotDecided
- Text: "What this value is, is not decided yet (question {question}): it cannot be entered."
  - Origin: PROPOSED
- Shown: Run: a neutral line above the place of a value whose type its content sheet has not decided; also on History, in the rows of the record of a past checklist, which the same row widget draws read-only
- Placeholder {question}: the identifier of the question that the content sheet leaves open, as the checklist file of the run writes it (docs/step-7/checklist-format.md)
- Arnaud:

### Text TX462
- Key: runCannotBeTyped
- Text: "This value cannot be entered in this version of the application: the free notes can hold it."
  - Origin: PROPOSED
- Shown: Run: a neutral line under the label of a value whose type is a choice or a date, in place of a field; also on History, in the rows of the record of a past checklist, which the same row widget draws read-only
- Arnaud:

### Text TX463
- Key: runValueLabel
- Text: "Value"
  - Origin: PROPOSED
- Shown: Run: the label of a value whose list gives none, on its field or before its value; also on History, in the rows of the record of a past checklist, which the same row widget draws read-only
- Arnaud:

### Text TX464
- Key: runCellValue
- Text: "Cell {position}, {label}"
  - Origin: PROPOSED
  - Origin: REQ "The cells are entered in the order of the dive computer."
- Shown: Run: the label of the field, or of the value on a closed checklist, of one cell of a value per cell; also on History, in the rows of the record of a past checklist, which the same row widget draws read-only
- Placeholder {position}: the position of the cell in the unit, a whole number, in the order of the dive computer
- Placeholder {label}: the label of the value, from the list, or runValueLabel, or runNotDecidedYet
- Arnaud:

### Text TX465
- Key: runStepValueSpoken
- Text: "Step {number}, {label}"
  - Origin: PROPOSED
- Shown: Run: what a screen reader reads as the name of a field of a step on a checklist in progress, also a field of a worksheet table; for a sub-step with no number of its own, the label of the field is read after it
- Placeholder {number}: the number of the step as the row shows it; for a sub-step, which has no number of its own, the number of the step it is shown under
- Placeholder {label}: the label of the field (with its cell, runCellValue, for a value per cell); for a sub-step with no number of its own, the text of the sub-step as its row shows it
- Arnaud:

### Text TX466
- Key: runCellNone
- Text: "Cell {position}: no cell is recorded at this position on the date of the checklist. This version of the application cannot record a value for it."
  - Origin: PROPOSED
- Shown: Run: a neutral line in place of the field of one cell of a value per cell, on a checklist in progress, when no cell is recorded at that position on the date of the checklist; also in place of the age of that cell (runCellAge) on Run, on a closed checklist and on History
- Placeholder {position}: the position of the cell in the unit, a whole number, in the order of the dive computer
- Arnaud:

### Text TX467
- Key: runCellSeveral
- Text: "Cell {position}: several cells are installed at this position on the date of the checklist; which one was read is not guessed, so nothing can be entered for it."
  - Origin: PROPOSED
- Shown: Run: a neutral line in place of the field of one cell of a value per cell, on a checklist in progress, when several cells are installed at that position on the date of the checklist; also in place of the age of that cell (runCellAge) on Run, on a closed checklist and on History
- Placeholder {position}: the position of the cell in the unit, a whole number, in the order of the dive computer
- Arnaud:

### Text TX468
- Key: runCellTakesNoValue
- Text: "Cell {position}: nothing can be entered for this cell. {why}"
  - Origin: PROPOSED
- Shown: Run: a neutral line in place of the field of one cell of a value per cell, on a checklist in progress, when the run view says that the cell takes no value; also in place of the age of that cell (runCellAge) on Run, on a closed checklist and on History
- Placeholder {position}: the position of the cell in the unit, a whole number, in the order of the dive computer
- Placeholder {why}: why the cell takes no value: runNotDecidedYet with its question, or runNotJudged with its reason
- Arnaud:

### Text TX469
- Key: runNothingToEnter
- Text: "Nothing can be entered here."
  - Origin: PROPOSED
- Shown: Run: a neutral line in place of the field of a value, on a checklist in progress, when nothing can be saved there and the run view gives no other reason; also in place of the age of a cell (runCellAge) on Run, on a closed checklist and on History
- Arnaud:

### Text TX470
- Key: runCellAge
- Text: "Cell {position}: {age}, installed on {date}"
  - Origin: PROPOSED
- Shown: Run: one line per cell, in the order of the positions, for a value of the type cell age from installation (row R10 of the Sidewinder list); also on History, in the rows of the record of a past checklist, which the same row widget draws read-only
- Placeholder {position}: the position of the cell in the unit, a whole number, in the order of the dive computer
- Placeholder {age}: the age of the cell on the date of the checklist in whole months or years, in words (ageMonths or ageYears)
- Placeholder {date}: the installation date of the cell, written YYYY-MM-DD
- Arnaud:

### Text TX471
- Key: runCellAgeNotCounted
- Text: "Cell {position}: installed on {date}; its age cannot be counted."
  - Origin: PROPOSED
- Shown: Run: in place of runCellAge, for a cell whose installation date is known and whose age cannot be counted in whole months or years; also on History, in the rows of the record of a past checklist, which the same row widget draws read-only
- Placeholder {position}: the position of the cell in the unit, a whole number, in the order of the dive computer
- Placeholder {date}: the installation date of the cell, written YYYY-MM-DD
- Arnaud:

### Text TX472
- Key: runCellAgeNoDate
- Text: "Cell {position}: no installation date, so its age cannot be counted."
  - Origin: PROPOSED
- Shown: Run: in place of runCellAge, for a cell with no installation date; also on History, in the rows of the record of a past checklist, which the same row widget draws read-only
- Placeholder {position}: the position of the cell in the unit, a whole number, in the order of the dive computer
- Arnaud:

### Text TX473
- Key: runDurationSeconds
- Text: "{number} s"
  - Origin: PROPOSED
- Shown: Run: in the fallback of the timer of a timed step, inside runTimerMinimum or runTimerMaximum, for a duration in seconds. Found only in the fallback of a timer that the run screen draws when no part draws the timer (RunTimerFallback in lib/ui/run/run_rows.dart). The routes of the application give the run screen and the History record the parts of M6 (M6RunRowParts), which always draw a timer: no screen of the application as built reaches this text
- Placeholder {number}: the number of the duration from the checklist, as stored, with the decimal mark of the phone
- Arnaud:

### Text TX474
- Key: runDurationMinutes
- Text: "{number} min"
  - Origin: PROPOSED
- Shown: Run: in the fallback of the timer of a timed step, inside runTimerMinimum or runTimerMaximum, for a duration in minutes. Found only in the fallback of a timer that the run screen draws when no part draws the timer (RunTimerFallback in lib/ui/run/run_rows.dart). The routes of the application give the run screen and the History record the parts of M6 (M6RunRowParts), which always draw a timer: no screen of the application as built reaches this text
- Placeholder {number}: the number of the duration from the checklist, as stored, with the decimal mark of the phone
- Arnaud:

### Text TX475
- Key: runDurationHoursUnit
- Text: "h"
  - Origin: PROPOSED
- Shown: Run: beside the field of the hours of a value in hours and minutes (row R22 of the Sidewinder list), on a checklist in progress; above that field when there is no room beside it
- Arnaud:

### Text TX476
- Key: runDurationMinutesUnit
- Text: "min"
  - Origin: PROPOSED
- Shown: Run: beside the field of the minutes of a value in hours and minutes, on a checklist in progress; above that field when there is no room beside it
- Arnaud:

### Text TX477
- Key: runDurationHoursWord
- Text: "hours"
  - Origin: PROPOSED
- Shown: Run: what a screen reader reads of the field of the hours of a value in hours and minutes, on a checklist in progress, after the name of the value and before its requirement
- Arnaud:

### Text TX478
- Key: runDurationMinutesWord
- Text: "minutes"
  - Origin: PROPOSED
- Shown: Run: what a screen reader reads of the field of the minutes of a value in hours and minutes, on a checklist in progress, after the name of the value and before its requirement
- Arnaud:

### Text TX479
- Key: runDurationShown
- Text: "{hours} h {minutes} min"
  - Origin: PROPOSED
- Shown: Run: a value in hours and minutes that holds a duration, in the sentence of its row in place of its blank, and after its label on a closed checklist; also on History (the same places in a record) and on Closing (the step lines of the final confirmation)
- Placeholder {hours}: the whole hours of the duration, 0 included, as digits
- Placeholder {minutes}: the minutes left after the whole hours, 0 to 59, as digits
- Arnaud:

### Text TX480
- Key: runDurationSpoken
- Text: "{hours, plural, =1{1 hour} other{{hours} hours}} {minutes, plural, =1{1 minute} other{{minutes} minutes}}"
  - Origin: PROPOSED
- Shown: Run: what a screen reader reads for a value in hours and minutes that holds a duration, after its label, on a closed checklist; also on History, in the record of a past checklist
- Placeholder {hours}: the whole hours of the duration, 0 included
- Placeholder {minutes}: the minutes left after the whole hours, 0 to 59
- Arnaud:

### Text TX481
- Key: runDurationMinutesRange
- Text: "The minutes go from 0 to 59."
  - Origin: PROPOSED
- Shown: Run: a neutral line under the two fields of a value in hours and minutes of a checklist in progress whose minutes field holds 60 or more, once neither field has the focus; under the value kept as typed on a closed checklist; also on History, in the record of a past checklist
- Arnaud:

### Text TX482
- Key: runDurationNotReadable
- Text: "The value stored here cannot be read by this version of the application."
  - Origin: PROPOSED
- Shown: Run: a neutral line under the two empty fields of a value in hours and minutes whose stored form cannot be read, on a checklist in progress; in place of the value on a closed checklist; also on History, in the record of a past checklist
- Arnaud:

### Text TX483
- Key: runTimerMinimum
- Text: "Duration of the test: at least {duration}."
  - Origin: PROPOSED
  - Origin: REQ "They are in scope: the application shows the duration of the test and offers a button to run a timer if the user wants to."
- Shown: Run: in the fallback of the timer of a timed step, the duration of the test when it is a minimum. Found only in the fallback of a timer that the run screen draws when no part draws the timer (RunTimerFallback in lib/ui/run/run_rows.dart). The routes of the application give the run screen and the History record the parts of M6 (M6RunRowParts), which always draw a timer: no screen of the application as built reaches this text
- Placeholder {duration}: the duration from the checklist in words: runDurationSeconds or runDurationMinutes
- Arnaud:

### Text TX484
- Key: runTimerMaximum
- Text: "Duration of the test: at most {duration}."
  - Origin: PROPOSED
  - Origin: REQ "They are in scope: the application shows the duration of the test and offers a button to run a timer if the user wants to."
- Shown: Run: in the fallback of the timer of a timed step, the duration of the test when it is a maximum. Found only in the fallback of a timer that the run screen draws when no part draws the timer (RunTimerFallback in lib/ui/run/run_rows.dart). The routes of the application give the run screen and the History record the parts of M6 (M6RunRowParts), which always draw a timer: no screen of the application as built reaches this text
- Placeholder {duration}: the duration from the checklist in words: runDurationSeconds or runDurationMinutes
- Arnaud:

### Text TX485
- Key: runTimerKeepGoingOffered
- Text: "The test may go on after this duration."
  - Origin: PROPOSED
- Shown: Run: in the fallback of the timer of a timed step, under the duration, when the checklist lets the test go on after it. Found only in the fallback of a timer that the run screen draws when no part draws the timer (RunTimerFallback in lib/ui/run/run_rows.dart). The routes of the application give the run screen and the History record the parts of M6 (M6RunRowParts), which always draw a timer: no screen of the application as built reaches this text
- Arnaud:

### Text TX486
- Key: runTimerKeepGoingNotOffered
- Text: "The test does not go on after this duration."
  - Origin: PROPOSED
  - Origin: REQ "Where a duration is a maximum, the possibility to keep going is not offered."
- Shown: Run: in the fallback of the timer of a timed step, under the duration, when the checklist does not let the test go on after it. Found only in the fallback of a timer that the run screen draws when no part draws the timer (RunTimerFallback in lib/ui/run/run_rows.dart). The routes of the application give the run screen and the History record the parts of M6 (M6RunRowParts), which always draw a timer: no screen of the application as built reaches this text
- Arnaud:

### Text TX487
- Key: runTimerKeepGoingNotGiven
- Text: "The checklist does not say whether the test may go on after this duration."
  - Origin: PROPOSED
- Shown: Run: in the fallback of the timer of a timed step, under the duration, when the checklist does not say whether the test may go on after it. Found only in the fallback of a timer that the run screen draws when no part draws the timer (RunTimerFallback in lib/ui/run/run_rows.dart). The routes of the application give the run screen and the History record the parts of M6 (M6RunRowParts), which always draw a timer: no screen of the application as built reaches this text
- Arnaud:

### Text TX488
- Key: runTimerKeepGoingNotDecided
- Text: "Whether the test may go on after this duration is not decided yet (question {question})."
  - Origin: PROPOSED
- Shown: Run: in the fallback of the timer of a timed step, under the duration, when its content sheet has not decided whether the test may go on after it. Found only in the fallback of a timer that the run screen draws when no part draws the timer (RunTimerFallback in lib/ui/run/run_rows.dart). The routes of the application give the run screen and the History record the parts of M6 (M6RunRowParts), which always draw a timer: no screen of the application as built reaches this text
- Placeholder {question}: the identifier of the question that the content sheet leaves open, as the checklist file of the run writes it (docs/step-7/checklist-format.md); empty when the run view gives none
- Arnaud:

### Text TX489
- Key: runTimerYourself
- Text: "No timer is shown here in this version: time the test yourself."
  - Origin: PROPOSED
- Shown: Run: in the fallback of the timer of a timed step, a neutral line under the duration, where no timer is drawn. Found only in the fallback of a timer that the run screen draws when no part draws the timer (RunTimerFallback in lib/ui/run/run_rows.dart). The routes of the application give the run screen and the History record the parts of M6 (M6RunRowParts), which always draw a timer: no screen of the application as built reaches this text
- Arnaud:

### Text TX490
- Key: runTimerNotDecided
- Text: "Duration not decided yet (question {question})."
  - Origin: PROPOSED
- Shown: Run: in the fallback of the timer of a timed step, a neutral line when the duration of the test is not decided on its content sheet. Found only in the fallback of a timer that the run screen draws when no part draws the timer (RunTimerFallback in lib/ui/run/run_rows.dart). The routes of the application give the run screen and the History record the parts of M6 (M6RunRowParts), which always draw a timer: no screen of the application as built reaches this text
- Placeholder {question}: the identifier of the question that the content sheet leaves open, as the checklist file of the run writes it (docs/step-7/checklist-format.md); when the run view gives a reason in place of a question (whyText in lib/ui/run/run_texts.dart), that reason in words, one of the texts of the reasons of the rules
- Arnaud:

### Text TX491
- Key: runTimerNotSupported
- Text: "This version of the application cannot time this test."
  - Origin: PROPOSED
- Shown: Run: in the fallback of the timer of a timed step, a neutral line when this version cannot time the test. Found only in the fallback of a timer that the run screen draws when no part draws the timer (RunTimerFallback in lib/ui/run/run_rows.dart). The routes of the application give the run screen and the History record the parts of M6 (M6RunRowParts), which always draw a timer: no screen of the application as built reaches this text
- Arnaud:

### Text TX492
- Key: runTimerHeld
- Text: "Time held at the last test: {held}"
  - Origin: PROPOSED
  - Origin: REQ "The time a test was really held is recorded."
- Shown: Run: in the fallback of the timer of a timed step, when the time a test was held is stored. Found only in the fallback of a timer that the run screen draws when no part draws the timer (RunTimerFallback in lib/ui/run/run_rows.dart). The routes of the application give the run screen and the History record the parts of M6 (M6RunRowParts), which always draw a timer: no screen of the application as built reaches this text
- Placeholder {held}: the time held as stored, in minutes, a colon and the seconds on two digits, cut to the second
- Arnaud:

### Text TX493
- Key: runTimerNotStopped
- Text: "A timer of this test was started and is not stopped."
  - Origin: PROPOSED
- Shown: Run: in the fallback of the timer of a timed step, when a timer of the test was started and its time held is not stored. Found only in the fallback of a timer that the run screen draws when no part draws the timer (RunTimerFallback in lib/ui/run/run_rows.dart). The routes of the application give the run screen and the History record the parts of M6 (M6RunRowParts), which always draw a timer: no screen of the application as built reaches this text
- Arnaud:

### Text TX494
- Key: runPrinted
- Text: "As printed: {text}"
  - Origin: PROPOSED
- Shown: Run: one line under a row for each duration that the paper form prints for it; also on History, in the rows of the record of a past checklist, which the same row widget draws read-only
- Placeholder {text}: the duration as the paper form prints it, from the frozen copy of the list
- Arnaud:

### Text TX495
- Key: runWorksheetNotDone
- Text: "{column}: {why}"
  - Origin: PROPOSED
- Shown: Run: in the fallback of a worksheet that the run screen draws when no part draws the worksheet (RunWorksheetFallback in lib/ui/run/run_rows.dart), one line under the table per column that the application does not compute, for a reason of the rules. The routes of the application give the run screen and the History record the parts of M6 (M6RunRowParts), which always draw a worksheet: no screen of the application as built reaches this text
- Placeholder {column}: the label of the column of the worksheet, from the list, or runValueLabel, or runNotDecidedYet
- Placeholder {why}: runNotJudged with the reason the rules give
- Arnaud:

### Text TX496
- Key: runTimeLabel
- Text: "Time (HH:MM)"
  - Origin: PROPOSED
  - Origin: REQ "pre-fill user data (name, date, time)"
- Shown: Run: the label of the field of the time, under the date, in the head of a checklist in progress
- Arnaud:

### Text TX497
- Key: runTimeErrorShape
- Text: "Type the time as HH:MM, on 24 hours."
  - Origin: PROPOSED
- Shown: Run: under the field of the time of a checklist in progress, when what is typed is not in the form HH:MM or is empty
- Arnaud:

### Text TX498
- Key: runTimeErrorHour
- Text: "The hours go from 00 to 23."
  - Origin: PROPOSED
- Shown: Run: under the field of the time of a checklist in progress, when the hours typed are out of their range
- Arnaud:

### Text TX499
- Key: runTimeErrorMinute
- Text: "The minutes go from 00 to 59."
  - Origin: PROPOSED
- Shown: Run: under the field of the time of a checklist in progress, when the minutes typed are out of their range
- Arnaud:

### Text TX500
- Key: runDateCalendar
- Text: "Choose the date of the checklist in a calendar"
  - Origin: PROPOSED
  - Origin: REQ "The date needs to be changeable by hand (it is a pre-filled editable field) in case the diver wants to add its past checklist manually."
- Shown: Run: the label of the button of the date field, in the head of a checklist in progress, that opens a calendar
- Arnaud:

### Text TX501
- Key: runDateAndTime
- Text: "{date} {time}"
  - Origin: PROPOSED
- Shown: Run: the date and the time of a closed checklist, after the label of the date row of its head; also on History, in each line of the history list and in the head of a record
- Placeholder {date}: the date of the checklist, written YYYY-MM-DD
- Placeholder {time}: the time of the checklist, written HH:MM
- Arnaud:

### Text TX502
- Key: runDateRefused
- Text: "The date was not changed: on {date}, the cells of the unit at positions {positions} are not exactly one cell each, or are not the cells of the values entered."
  - Origin: PROPOSED
  - Origin: REQ "A checklist dated in the past: its millivolts belong to the cells that were installed at that date."
- Shown: Run: a neutral line under the date and the time of a checklist in progress, when a change of its date was refused, above the button runOpenUnit; the date of the checklist stays as it was
- Placeholder {date}: the date that was typed and refused, written YYYY-MM-DD
- Placeholder {positions}: the positions of the unit where the cells do not fit, whole numbers separated by a comma and a space
- Arnaud:

### Text TX503
- Key: runOpenUnit
- Text: "Open the unit"
  - Origin: PROPOSED
- Shown: Run: the button under runDateRefused; it opens the screen of the unit (Units)
- Arnaud:

### Text TX504
- Key: runNotesLabel
- Text: "Free notes"
  - Origin: PROPOSED
  - Origin: REQ "a checklist has a free notes field, because divers sometimes write extra information by hand on their paper checklist."
- Shown: Run: the label of the free notes field, at the end of the list of a checklist in progress, and before the notes on a closed checklist; also on History, the last line of the record of a past checklist
- Arnaud:

### Text TX505
- Key: runTooManyDecimals
- Text: "Too many decimals: this value takes at most {count} after the decimal mark. Kept as typed, and counted as missing."
  - Origin: PROPOSED
- Shown: Run: a neutral line under a number field whose typed text has more decimals than the field takes, in place of runNotANumber, once the field has lost the focus; under the value kept as typed on a closed checklist; also on History, in the record of a past checklist
- Placeholder {count}: the number of decimals the field takes: those of the checklist file for that value, else the application's own number of decimals (decision D21)
- Arnaud:

### Text TX506
- Key: runBoxReadOnly
- Text: "Step {number}: {state}"
  - Origin: PROPOSED
- Shown: Run: what a screen reader reads for the box of a step, which takes no touch, on a closed checklist; also on History, in the rows of the record of a past checklist
- Placeholder {number}: the number of the step as the row shows it; for a sub-step, which has no number of its own, the number of the step it is shown under
- Placeholder {state}: the state of the step in words (runStateNotAnswered, runStatePassed, runStateFailed or runStateSkipped), inside runStepStateOptional when the tick of the step is known to be optional
- Arnaud:

### Text TX507
- Key: runCellAgesFromToday
- Text: "These installation dates and ages are computed from the cells as they are recorded today: they are not stored with this checklist."
  - Origin: PROPOSED
- Shown: Run: a neutral line under the ages of the cells (runCellAge) on a closed checklist, never on a checklist in progress; also on History, in the record of a past checklist
- Arnaud:

### Text TX508
- Key: runRequiredOnceTicked
- Text: "Required only when the step is ticked."
  - Origin: PROPOSED
  - Origin: REQ "A mandatory value of an optional step is needed only when the step is ticked."
- Shown: Run: under a field of a value of a checklist in progress (a number field, also in the table of a worksheet, a text field or the two fields of a value in hours and minutes), while it holds no value, in place of runRequired, when the value is required and its step is known to be optional and is not passed
- Arnaud:

### Text TX509
- Key: runSubStepOtherAnswers
- Text: "Other answers for step {number}, {text}"
  - Origin: PROPOSED
  - Origin: REQ "The diver marks a step as passed in one touch, on the box of the row; "failed" and "skipped / not applicable" are behind a second, separate control on the same row."
- Shown: Run: the tooltip of the second control at the end of the row of a sub-step with a tick of its own, on a checklist in progress, which a screen reader also reads; the control opens the sheet of the other answers of the sub-step; not on a closed checklist nor on History
- Placeholder {number}: the number of the step the sub-step is shown under
- Placeholder {text}: the text of the row from the frozen copy of its list, every printed part after the other, each blank replaced by the value typed for it (a number in the unit of its field, a text as typed, a duration in hours and minutes), or by a blank of underscores when nothing is typed
- Arnaud:
