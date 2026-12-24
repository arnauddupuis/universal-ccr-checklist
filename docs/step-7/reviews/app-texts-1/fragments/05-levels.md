### Text TX141
- Key: levelsTitle
- Text: "Cell levels"
  - Origin: PROPOSED
  - Origin: REQ "They are a configuration option that the user can edit, with 3 limiting factors:"
- Shown: Levels: the title in the bar at the top of the Levels screen, opened from the row settingsLevelsLink of the settings
- Arnaud:

### Text TX142
- Key: levelsLoading
- Text: "Opening the levels…"
  - Origin: PROPOSED
- Shown: Levels: in the middle of the screen, under a turning wheel, while the levels are being read
- Arnaud:

### Text TX143
- Key: levelsReadFailed
- Text: "The levels could not be read."
  - Origin: PROPOSED
- Shown: Levels: in place of the levels, with the button commonTryAgain, when they could not be read; alone, without that button, when what was read is gone; also in the dialog of one level, with its button levelsCancel, when that level could not be read
- Arnaud:

### Text TX144
- Key: levelsNone
- Text: "No level is shipped."
  - Origin: PROPOSED
- Shown: Levels: under the paragraph levelsIntro, in place of the levels, when no level is read
- Arnaud:

### Text TX145
- Key: levelsIntro
- Text: "Only the number of a level can be changed: its warning level, and whether it warns below or above the number, stay as shipped. A change applies at once to the warnings of the cells and to the next checklist; a checklist in progress keeps the levels it started with."
  - Origin: PROPOSED
  - Origin: REQ "They are a configuration option that the user can edit, with 3 limiting factors:"
- Shown: Levels: the paragraph at the top of the list of the levels, always shown once they are read
- Arnaud:

### Text TX146
- Key: levelsGroupAll
- Text: "Every cell type"
  - Origin: PROPOSED
- Shown: Levels: the heading of the group of the levels that apply to every cell type; in the cell types sheet (docs/content/cell-types.md) that is the level of the linearity
- Arnaud:

### Text TX147
- Key: levelsGroupTypeNotDecided
- Text: "Cell type not decided yet"
  - Origin: PROPOSED
- Shown: Levels: the heading of the group of the levels whose cell type is not decided
- Arnaud:

### Text TX148
- Key: levelsGroupNotShipped
- Text: "No longer shipped"
  - Origin: PROPOSED
- Shown: Levels: the heading of the group of the levels that the application no longer ships
- Arnaud:

### Text TX149
- Key: levelsQuantityAgeFromInstallation
- Text: "Age from installation"
  - Origin: PROPOSED
  - Origin: REQ "The limit is 12 months from the date of installation by default, and it is a configurable setting."
- Shown: Levels: the line on top of each level of the age from installation, naming what it judges; also the title of the dialog of such a level, and part of what a screen reader reads with its buttons (levelsChangeLabel, levelsBackToShippedLabel)
- Arnaud:

### Text TX150
- Key: levelsQuantityAgeFromManufacture
- Text: "Age from manufacture"
  - Origin: PROPOSED
  - Origin: REQ "Age from the date of manufacture: a second warning at 18 months from the date of manufacture."
- Shown: Levels: the line on top of each level of the age from manufacture, naming what it judges; also the title of the dialog of such a level, and part of what a screen reader reads with its buttons
- Arnaud:

### Text TX151
- Key: levelsQuantityMillivoltsInAir
- Text: "Millivolts in air"
  - Origin: PROPOSED
  - Origin: REQ "mV in air: below 10 mV is an info, below 9.5 mV is a warning and below 9 mV is a critical warning."
- Shown: Levels: the line on top of each level of the millivolts in air, naming what it judges; also the title of the dialog of such a level, and part of what a screen reader reads with its buttons
- Arnaud:

### Text TX152
- Key: levelsQuantityMillivoltsInOxygen
- Text: "Millivolts in oxygen"
  - Origin: PROPOSED
  - Origin: REQ "mV in O2: we don't want to dive with cells below 35 mV."
- Shown: Levels: the line on top of each level of the millivolts in oxygen, naming what it judges; also the title of the dialog of such a level, and part of what a screen reader reads with its buttons
- Arnaud:

### Text TX153
- Key: levelsQuantityLinearity
- Text: "Linearity"
  - Origin: PROPOSED
  - Origin: REQ "Linearity: below 75% is a critical warning."
- Shown: Levels: the line on top of the level of the linearity, naming what it judges
- Arnaud:

### Text TX154
- Key: levelsQuantityUnknown
- Text: "Unknown reading"
  - Origin: PROPOSED
- Shown: Levels: the line on top of a level, and the title of its dialog, when the reading it judges is none that this version of the application knows
- Arnaud:

### Text TX155
- Key: levelsAtOrAbove
- Text: "at or above {value}"
  - Origin: PROPOSED
- Shown: Levels: in the box of a level, after the word of its level (the key warningLine), when the level is raised at its number and above it and the number is not a whole number of months or years; also in the dialog of the level and in what a screen reader reads with its buttons
- Placeholder {value}: the number of the level that applies now (the diver's number when it applies, else the shipped one) with the decimal mark of the phone, and its unit, by the key levelsValueMillivolts, levelsValuePercent or levelsValueOther
- Arnaud:

### Text TX156
- Key: levelsAbove
- Text: "above {value}"
  - Origin: PROPOSED
- Shown: Levels: in the box of a level, after the word of its level (the key warningLine), when the level is raised above its number, not at it, and the number is not a whole number of months or years; also in the dialog of the level and in what a screen reader reads with its buttons
- Placeholder {value}: the number of the level that applies now with the decimal mark of the phone, and its unit, by the key levelsValueMillivolts, levelsValuePercent or levelsValueOther
- Arnaud:

### Text TX157
- Key: levelsAtOrBelow
- Text: "at or below {value}"
  - Origin: PROPOSED
- Shown: Levels: in the box of a level, after the word of its level (the key warningLine), when the level is raised at its number and below it and the number is not a whole number of months or years; also in the dialog of the level and in what a screen reader reads with its buttons
- Placeholder {value}: the number of the level that applies now with the decimal mark of the phone, and its unit, by the key levelsValueMillivolts, levelsValuePercent or levelsValueOther
- Arnaud:

### Text TX158
- Key: levelsBelow
- Text: "below {value}"
  - Origin: PROPOSED
- Shown: Levels: in the box of a level, after the word of its level (the key warningLine), when the level is raised below its number, not at it, and the number is not a whole number of months or years; also in the dialog of the level and in what a screen reader reads with its buttons
- Placeholder {value}: the number of the level that applies now with the decimal mark of the phone, and its unit, by the key levelsValueMillivolts, levelsValuePercent or levelsValueOther
- Arnaud:

### Text TX159
- Key: levelsAtOrAboveMonths
- Text: "{count, plural, =1{at or above 1 month} other{at or above {count} months}}"
  - Origin: PROPOSED
- Shown: Levels: in the box of a level counted in months whose number is whole, after the word of its level (the key warningLine), when the level is raised at its number and above it; also in the dialog of the level and in what a screen reader reads with its buttons
- Placeholder {count}: the whole number of months of the level that applies now (the diver's number when it applies, else the shipped one)
- Arnaud:

### Text TX160
- Key: levelsAboveMonths
- Text: "{count, plural, =1{above 1 month} other{above {count} months}}"
  - Origin: PROPOSED
- Shown: Levels: in the box of a level counted in months whose number is whole, after the word of its level (the key warningLine), when the level is raised above its number, not at it; also in the dialog of the level and in what a screen reader reads with its buttons
- Placeholder {count}: the whole number of months of the level that applies now
- Arnaud:

### Text TX161
- Key: levelsAtOrBelowMonths
- Text: "{count, plural, =1{at or below 1 month} other{at or below {count} months}}"
  - Origin: PROPOSED
- Shown: Levels: in the box of a level counted in months whose number is whole, after the word of its level (the key warningLine), when the level is raised at its number and below it; also in the dialog of the level and in what a screen reader reads with its buttons
- Placeholder {count}: the whole number of months of the level that applies now
- Arnaud:

### Text TX162
- Key: levelsBelowMonths
- Text: "{count, plural, =1{below 1 month} other{below {count} months}}"
  - Origin: PROPOSED
- Shown: Levels: in the box of a level counted in months whose number is whole, after the word of its level (the key warningLine), when the level is raised below its number, not at it; also in the dialog of the level and in what a screen reader reads with its buttons
- Placeholder {count}: the whole number of months of the level that applies now
- Arnaud:

### Text TX163
- Key: levelsAtOrAboveYears
- Text: "{count, plural, =1{at or above 1 year} other{at or above {count} years}}"
  - Origin: PROPOSED
- Shown: Levels: in the box of a level counted in years whose number is whole, after the word of its level (the key warningLine), when the level is raised at its number and above it; also in the dialog of the level and in what a screen reader reads with its buttons
- Placeholder {count}: the whole number of years of the level that applies now (the diver's number when it applies, else the shipped one)
- Arnaud:

### Text TX164
- Key: levelsAboveYears
- Text: "{count, plural, =1{above 1 year} other{above {count} years}}"
  - Origin: PROPOSED
- Shown: Levels: in the box of a level counted in years whose number is whole, after the word of its level (the key warningLine), when the level is raised above its number, not at it; also in the dialog of the level and in what a screen reader reads with its buttons
- Placeholder {count}: the whole number of years of the level that applies now
- Arnaud:

### Text TX165
- Key: levelsAtOrBelowYears
- Text: "{count, plural, =1{at or below 1 year} other{at or below {count} years}}"
  - Origin: PROPOSED
- Shown: Levels: in the box of a level counted in years whose number is whole, after the word of its level (the key warningLine), when the level is raised at its number and below it; also in the dialog of the level and in what a screen reader reads with its buttons
- Placeholder {count}: the whole number of years of the level that applies now
- Arnaud:

### Text TX166
- Key: levelsBelowYears
- Text: "{count, plural, =1{below 1 year} other{below {count} years}}"
  - Origin: PROPOSED
- Shown: Levels: in the box of a level counted in years whose number is whole, after the word of its level (the key warningLine), when the level is raised below its number, not at it; also in the dialog of the level and in what a screen reader reads with its buttons
- Placeholder {count}: the whole number of years of the level that applies now
- Arnaud:

### Text TX167
- Key: levelsFartherThan
- Text: "more than {distance} from {centre}"
  - Origin: PROPOSED
- Shown: Levels: in the box of a level that is a tolerance, after the word of its level (the key warningLine), when the level is raised beyond its distance and not at it; no level of the cell types sheet (docs/content/cell-types.md) is a tolerance today
- Placeholder {distance}: the distance of the tolerance with the decimal mark of the phone and its unit
- Placeholder {centre}: the centre of the tolerance with the decimal mark of the phone and its unit
- Arnaud:

### Text TX168
- Key: levelsAtOrFartherThan
- Text: "{distance} or more from {centre}"
  - Origin: PROPOSED
- Shown: Levels: in the box of a level that is a tolerance, after the word of its level (the key warningLine), when the level is raised at its distance and beyond it; no level of the cell types sheet (docs/content/cell-types.md) is a tolerance today
- Placeholder {distance}: the distance of the tolerance with the decimal mark of the phone and its unit
- Placeholder {centre}: the centre of the tolerance with the decimal mark of the phone and its unit
- Arnaud:

### Text TX169
- Key: levelsValueMillivolts
- Text: "{value} mV"
  - Origin: PROPOSED
- Shown: Levels: inside the condition of a level in millivolts (levelsAtOrAbove to levelsBelow), inside levelsShippedValue, and inside levelsSetAside and levelsSetAsideOutOfOrder
- Placeholder {value}: a number of millivolts of a level, read from the files or typed by the diver, with the decimal mark of the phone and all its decimals
- Arnaud:

### Text TX170
- Key: levelsValuePercent
- Text: "{value}%"
  - Origin: PROPOSED
- Shown: Levels: inside the condition of a level in percent (levelsAtOrAbove to levelsBelow), inside levelsShippedValue, and inside levelsSetAside and levelsSetAsideOutOfOrder
- Placeholder {value}: a percentage of a level, read from the files or typed by the diver, with the decimal mark of the phone and all its decimals
- Arnaud:

### Text TX171
- Key: levelsValueOther
- Text: "{value} {unit}"
  - Origin: PROPOSED
- Shown: Levels: in the same places as levelsValueMillivolts, for a number whose unit is neither millivolts nor percent, nor a whole number of months or years
- Placeholder {value}: the number with the decimal mark of the phone and all its decimals
- Placeholder {unit}: the unit as the file writes it
- Arnaud:

### Text TX172
- Key: levelsNotDecided
- Text: "Not decided yet: this level cannot be changed."
  - Origin: PROPOSED
- Shown: Levels: in a neutral box in place of the limit of a level that is not decided, on the screen and in the dialog of that level; also what a screen reader reads as the limit of such a level with its buttons
- Arnaud:

### Text TX173
- Key: levelsPartLimitNotDecided
- Text: "Not decided yet (question {question})."
  - Origin: PROPOSED
- Shown: Levels: in a neutral box among the limits of the level of the linearity, for a limit of the linearity that is not decided
- Placeholder {question}: the identifier of the question that the shipped cell types file names for that limit
- Arnaud:

### Text TX174
- Key: levelsPartLimitNotShown
- Text: "This limit cannot be shown here."
  - Origin: PROPOSED
- Shown: Levels: in a neutral box among the limits of the level of the linearity, for a limit of the linearity that is not a bound
- Arnaud:

### Text TX175
- Key: levelsPartNotEditable
- Text: "Set by the linearity worksheet: it cannot be changed for now."
  - Origin: PROPOSED
- Shown: Levels: the line under the limits of the level of the linearity, which is shown with its number and has no button to change it; also what a screen reader reads as the limit of that level with its buttons
- Arnaud:

### Text TX176
- Key: levelsChanged
- Text: "Changed by you"
  - Origin: PROPOSED
- Shown: Levels: the line under the limit of a level whose number the diver changed and whose change applies
- Arnaud:

### Text TX177
- Key: levelsShippedValue
- Text: "Shipped value: {value}"
  - Origin: PROPOSED
- Shown: Levels: the line under levelsChanged, on a level whose change applies; also in the dialog of a level that can be changed, under its limit, above the field of the number
- Placeholder {value}: the number that the application ships for that level, from the files, with the decimal mark of the phone and its unit
- Arnaud:

### Text TX178
- Key: levelsSetAside
- Text: "Your number, {value}, is set aside: this level changed in the application since you set it. The shipped value applies."
  - Origin: PROPOSED
- Shown: Levels: in a box under the limit of a level, when the number the diver set is set aside because the level changed in the application since it was set
- Placeholder {value}: the number that the diver set for that level, with the decimal mark of the phone and its unit
- Arnaud:

### Text TX179
- Key: levelsChange
- Text: "Change the number"
  - Origin: PROPOSED
  - Origin: REQ "They are a configuration option that the user can edit, with 3 limiting factors:"
- Shown: Levels: the button of a level that can be changed, which opens the dialog of its number
- Arnaud:

### Text TX180
- Key: levelsChangeLabel
- Text: "Change the number: {quantity}, {limit}"
  - Origin: PROPOSED
- Shown: Levels: what a screen reader reads for the button levelsChange of a level; never shown as words on the screen
- Placeholder {quantity}: what the level judges, one of the texts levelsQuantityAgeFromInstallation to levelsQuantityUnknown
- Placeholder {limit}: the line of the limit that applies now as the row shows it: the word of its level and its condition (the key warningLine), or levelsNotDecided, or levelsPartNotEditable
- Arnaud:

### Text TX181
- Key: levelsBackToShipped
- Text: "Back to the shipped value"
  - Origin: PROPOSED
- Shown: Levels: the button of a level whose number the diver changed, applied or set aside, on a row of its own; it drops the diver's number with no confirmation
- Arnaud:

### Text TX182
- Key: levelsBackToShippedLabel
- Text: "Back to the shipped value: {quantity}, {limit}"
  - Origin: PROPOSED
- Shown: Levels: what a screen reader reads for the button levelsBackToShipped of a level; never shown as words on the screen
- Placeholder {quantity}: what the level judges, one of the texts levelsQuantityAgeFromInstallation to levelsQuantityUnknown
- Placeholder {limit}: the line of the limit that applies now as the row shows it: the word of its level and its condition (the key warningLine), or levelsNotDecided, or levelsPartNotEditable
- Arnaud:

### Text TX183
- Key: levelsNumberLabel
- Text: "Number"
  - Origin: PROPOSED
- Shown: Levels: the visible label of the field of the number in the dialog of a level; its unit stands beside the field
- Arnaud:

### Text TX184
- Key: levelsNumberLabelMonths
- Text: "Number of months"
  - Origin: PROPOSED
- Shown: Levels: what a screen reader reads as the label of the field of the number in the dialog of a level counted in months
- Arnaud:

### Text TX185
- Key: levelsNumberLabelYears
- Text: "Number of years"
  - Origin: PROPOSED
- Shown: Levels: what a screen reader reads as the label of the field of the number in the dialog of a level counted in years
- Arnaud:

### Text TX186
- Key: levelsNumberLabelMillivolts
- Text: "Number in millivolts (mV)"
  - Origin: PROPOSED
- Shown: Levels: what a screen reader reads as the label of the field of the number in the dialog of a level in millivolts
- Arnaud:

### Text TX187
- Key: levelsNumberLabelPercent
- Text: "Number in percent (%)"
  - Origin: PROPOSED
- Shown: Levels: what a screen reader reads as the label of the field of the number in the dialog of a level in percent
- Arnaud:

### Text TX188
- Key: levelsNumberLabelOther
- Text: "Number ({unit})"
  - Origin: PROPOSED
- Shown: Levels: what a screen reader reads as the label of the field of the number in the dialog of a level whose unit is none of months, years, millivolts and percent
- Placeholder {unit}: the unit of the level as the file writes it
- Arnaud:

### Text TX189
- Key: levelsSuffixMonths
- Text: "{count, plural, =1{month} other{months}}"
  - Origin: PROPOSED
- Shown: Levels: the unit beside the field of the number, in the dialog of a level counted in months
- Placeholder {count}: the whole number typed in the field; while the field holds no whole number, the whole number of the limit that applies now, else 0
- Arnaud:

### Text TX190
- Key: levelsSuffixYears
- Text: "{count, plural, =1{year} other{years}}"
  - Origin: PROPOSED
- Shown: Levels: the unit beside the field of the number, in the dialog of a level counted in years
- Placeholder {count}: the whole number typed in the field; while the field holds no whole number, the whole number of the limit that applies now, else 0
- Arnaud:

### Text TX191
- Key: levelsSuffixMillivolts
- Text: "mV"
  - Origin: PROPOSED
- Shown: Levels: the unit beside the field of the number, in the dialog of a level in millivolts
- Arnaud:

### Text TX192
- Key: levelsSuffixPercent
- Text: "%"
  - Origin: PROPOSED
- Shown: Levels: the unit beside the field of the number, in the dialog of a level in percent
- Arnaud:

### Text TX193
- Key: levelsNumberEmpty
- Text: "Type a number."
  - Origin: PROPOSED
- Shown: Levels: in a box under the field of the number of a level, when the number is saved while the field holds nothing, or when the field is left or the number saved while a decimal mark in it has no digit before it or after it
- Arnaud:

### Text TX194
- Key: levelsNumberInvalid
- Text: "Only digits, with one comma or one point."
  - Origin: PROPOSED
- Shown: Levels: in a box under the field of the number of a level, when the field is left or the number saved while it holds a character that is not a digit, a comma or a point, or more than one comma or point
- Arnaud:

### Text TX195
- Key: levelsNumberTooManyDecimals
- Text: "At most {count} decimals."
  - Origin: PROPOSED
- Shown: Levels: in a box under the field of the number of a level, when the field is left or the number saved while it holds more decimals than the field takes
- Placeholder {count}: the largest number of decimals that the field of a level takes, a constant of the code (levelTypedDecimals in lib/ui/levels/level_dialog.dart, from decision D21)
- Arnaud:

### Text TX196
- Key: levelsSave
- Text: "Save"
  - Origin: PROPOSED
- Shown: Levels: the button of the dialog of a level that saves the number typed; the dialog closes when the save is done
- Arnaud:

### Text TX197
- Key: levelsSaving
- Text: "Saving…"
  - Origin: PROPOSED
- Shown: Levels: on the button levelsSave, in place of its words, beside an hourglass, while the save runs; the button is then disabled
- Arnaud:

### Text TX198
- Key: levelsCancel
- Text: "Cancel"
  - Origin: PROPOSED
- Shown: Levels: the button of the dialog of a level that closes it and keeps the number as it was; disabled while a save runs; also the one button of that dialog while the level is read, cannot be read, is gone, or cannot be changed
- Arnaud:

### Text TX199
- Key: levelsLeaveQuestion
- Text: "Leave without saving the number you typed?"
  - Origin: PROPOSED
- Shown: Levels: the question of a small dialog asked when the dialog of a level is left by back, or by a touch outside it, with a number typed and not saved
- Arnaud:

### Text TX200
- Key: levelsLeave
- Text: "Leave"
  - Origin: PROPOSED
- Shown: Levels: the button of the question levelsLeaveQuestion that leaves the dialog of the level; the number typed is lost
- Arnaud:

### Text TX201
- Key: levelsStay
- Text: "Stay"
  - Origin: PROPOSED
- Shown: Levels: the button of the question levelsLeaveQuestion that goes back to the dialog of the level, with the number typed
- Arnaud:

### Text TX202
- Key: levelsSetAsideOutOfOrder
- Text: "Your number, {value}, is set aside: with it, the levels of this reading are out of order. The shipped value applies."
  - Origin: PROPOSED
  - Origin: ANSWER GENERAL R11
- Shown: Levels: in a box under the limit of a level, in place of levelsSetAside, when the number the diver set is set aside because, with it, the levels of the same reading would be out of order
- Placeholder {value}: the number that the diver set for that level, with the decimal mark of the phone and its unit
- Arnaud:
