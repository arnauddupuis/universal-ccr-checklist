# Content sheet: Cell types

- Sheet: cell types
- Format: 3
- Version: 1
- Last numbers: CT2 LV9 WD1 WP4 GR14 Q4
- Removed: none

## Cell types

### Cell type CT1
- Name: "Galvanic cell"
  - Origin: PROPOSED
  - Origin: REQ "Some cells are galvanic, others are solid state sensors."
- Kind: galvanic
  - Origin: REQ "Some cells are galvanic, others are solid state sensors."
- Arnaud:

### Cell type CT2
- Name: "Solid state sensor"
  - Origin: PROPOSED
  - Origin: REQ "Some cells are galvanic, others are solid state sensors."
- Kind: solid state
  - Origin: REQ "Some cells are galvanic, others are solid state sensors."
- Arnaud:

## Levels

### Level LV1
- Cell type: CT1
- Quantity: age from installation
- Limit: warning when at or above 12 months
  - Origin: REQ "Age: we start being careful around the 12 to 18 month period. A cell past its age limit is a warning. The limit is 12 months from the date of installation by default, and it is a configurable setting."
  - Origin: REQ "It starts 1 month before the limit, which seems sufficient to order new cells: an info (blue) during that month, then a warning (orange) at the limit."
  - Origin: REQ "It applies to the three age limits (installation, manufacture, solid state)."
  - Origin: ANSWER A16 d
- Arnaud:

### Level LV2
- Cell type: CT1
- Quantity: age from manufacture
- Limit: warning when at or above 18 months
  - Origin: REQ "Age from the date of manufacture: a second warning at 18 months from the date of manufacture. It is one general setting for all models."
  - Origin: REQ "It starts 1 month before the limit, which seems sufficient to order new cells: an info (blue) during that month, then a warning (orange) at the limit."
  - Origin: REQ "It applies to the three age limits (installation, manufacture, solid state)."
- Arnaud:

### Level LV3
- Cell type: CT1
- Quantity: millivolts in air
- Limit: info when below 10 mV
  - Origin: REQ "mV in air: below 10 mV is an info, below 9.5 mV is a warning and below 9 mV is a critical warning. The same levels apply to galvanic cells on all models: different levels per model make no sense."
  - Origin: REQ "The cell type has no upper limit in air."
- Arnaud:

### Level LV4
- Cell type: CT1
- Quantity: millivolts in air
- Limit: warning when below 9.5 mV
  - Origin: REQ "mV in air: below 10 mV is an info, below 9.5 mV is a warning and below 9 mV is a critical warning. The same levels apply to galvanic cells on all models: different levels per model make no sense."
  - Origin: REQ "The cell type has no upper limit in air."
- Arnaud:

### Level LV5
- Cell type: CT1
- Quantity: millivolts in air
- Limit: critical when below 9 mV
  - Origin: REQ "mV in air: below 10 mV is an info, below 9.5 mV is a warning and below 9 mV is a critical warning. The same levels apply to galvanic cells on all models: different levels per model make no sense."
  - Origin: REQ "The cell type has no upper limit in air."
- Arnaud:

### Level LV6
- Cell type: CT1
- Quantity: millivolts in oxygen
- Limit: critical when below 35 mV
  - Origin: REQ "mV in O2: we don't want to dive with cells below 35 mV. This is a critical warning. The cell type has no upper limit in O2."
- Arnaud:

### Level LV7
- Cell type: CT2
- Quantity: age from installation
- Limit: warning when at or above 5 years
  - Origin: REQ "we start with a 5 year limit, counted from the date of installation. A solid state sensor past its limit is a warning."
  - Origin: ANSWER A17 a
  - Origin: REQ "It starts 1 month before the limit, which seems sufficient to order new cells: an info (blue) during that month, then a warning (orange) at the limit."
  - Origin: REQ "It applies to the three age limits (installation, manufacture, solid state)."
  - Origin: ANSWER A16 d
- Arnaud:

### Level LV8
- Cell type: CT2
- Quantity: age from manufacture
- Limit: ? (Q2)
- Arnaud:

### Level LV9
- Cell type: all
- Quantity: linearity
- Limit: WP4
- Questions: Q1
- Arnaud:

## Worksheet definition WD1
- What: the linearity worksheet
- Shows: TX10, TX11
- Arnaud:

### Part WP1
- Filled: by the diver
  - Origin: REQ "Note the millivolts of the O2 sensor in the air."
  - Origin: REQ "for the millivolts of the O2 sensors, in air and in oxygen, a tick is not enough, the value must be written."
- Holds: cell millivolts in air, mV, required
- Arnaud:

### Part WP2
- Filled: by the application
  - Origin: REQ "Divide that number by 0.21. This gives the theoretical value in O2. (Computed by the application.)"
- Holds: number, mV
- Formula: WP1 divided by 0.21
  - Origin: REQ "Divide that number by 0.21."
- Shown: 2 decimals, cut
  - Origin: ANSWER GENERAL F19
- Arnaud:

### Part WP3
- Filled: by the diver
  - Origin: REQ "When doing the O2 flush, note the millivolts."
  - Origin: REQ "for the millivolts of the O2 sensors, in air and in oxygen, a tick is not enough, the value must be written."
- Holds: cell millivolts in oxygen, mV, required
- Arnaud:

### Part WP4
- Filled: by the application
  - Origin: REQ "Divide the actual millivolts by the theoretical value. This gives a coefficient that tells us how close to the theoretical value we are. (Computed by the application.)"
- Holds: linearity, %
- Formula: WP3 divided by WP2
  - Origin: REQ "Divide the actual millivolts by the theoretical value."
- Shown: 2 decimals, cut
  - Origin: REQ "The coefficient is shown as a percentage with 2 decimals (more is useless)."
  - Origin: REQ "The 75% is judged on the value shown with 2 decimals. That value is cut, not rounded: 74.996 is shown as 74.99 and raises the critical warning."
  - Origin: ANSWER A6 d
- Limit: critical when below 75 %
  - Origin: REQ "I wouldn't dive with a number below 75%: it is a critical warning."
  - Origin: REQ "Linearity: below 75% is a critical warning."
  - Origin: REQ "The 75% is judged on the value shown with 2 decimals. That value is cut, not rounded: 74.996 is shown as 74.99 and raises the critical warning."
  - Origin: REQ "There is no warning level above 75% and no rule for a result above 100%"
  - Origin: ANSWER A6 c
- Arnaud:

## General rules

### General rule GR1
- What: duration of the negative check when neither the checklist nor the manufacturer's manual gives one
- Value: 60 s
  - Origin: REQ "When neither the checklist nor the manufacturer's manual gives a duration for the negative or the positive check, the default is 60 seconds for the negative check, as a maximum, and 3 minutes for the positive check."
  - Origin: ANSWER A1 a
- Kind: maximum
  - Origin: REQ "the default is 60 seconds for the negative check, as a maximum"
  - Origin: ANSWER A1 a
- Default for: negative check
- Arnaud:

### General rule GR2
- What: duration of the positive check when neither the checklist nor the manufacturer's manual gives one
- Value: 3 min
  - Origin: REQ "When neither the checklist nor the manufacturer's manual gives a duration for the negative or the positive check, the default is 60 seconds for the negative check, as a maximum, and 3 minutes for the positive check."
  - Origin: ANSWER A1 a
- Kind: minimum
  - Origin: ANSWER P30
- Default for: positive check
- Arnaud:

### General rule GR3
- What: delay after which a checklist reopened after a long pause offers to redo the positive check, counted from the last change made in the checklist
- Value: 6 h
  - Origin: REQ "The offer appears after 6 hours by default (or else we might bug the cave divers, who often have a long walk to their dive site), on every checklist that has a positive check."
  - Origin: ANSWER A12 c
  - Origin: ANSWER P29
- Arnaud:

### General rule GR4
- What: how long before each of the three age limits of a cell the warning that the cell nears its end of life starts
- Value: 1 months
  - Origin: REQ "It starts 1 month before the limit, which seems sufficient to order new cells: an info (blue) during that month, then a warning (orange) at the limit."
  - Origin: REQ "It applies to the three age limits (installation, manufacture, solid state)."
  - Origin: ANSWER A16 a
- Arnaud:

### General rule GR5
- What: level of the warning during that time before an age limit
- Value: info
  - Origin: REQ "It starts 1 month before the limit, which seems sufficient to order new cells: an info (blue) during that month, then a warning (orange) at the limit."
  - Origin: ANSWER A16 d
- Arnaud:

### General rule GR6
- What: the day of the month from which an age limit counts when the manufacture date of a cell has a year and a month and no day
- Value: 28
  - Origin: REQ "When the date has no day, the limit counts from the 28 of that month."
  - Origin: ANSWER A15 d
- Arnaud:

### General rule GR7
- What: level of the warning that a cell has no manufacture date, shown as long as the date is empty
- Value: info
  - Origin: REQ "When a cell has no manufacture date, the warning from the manufacture date cannot be shown: a warning tells the user that the cell is missing its manufacture date, and it stays as long as the date is empty. It is an info (blue)."
- Questions: Q4
- Arnaud:

### General rule GR8
- What: level of a failed step that is optional
- Value: warning
  - Origin: REQ "A failed step is a warning if the step is optional and a critical warning if it is mandatory, which means every step that is not optional."
- Arnaud:

### General rule GR9
- What: level of a failed step that is mandatory, which means every step that is not optional
- Value: critical
  - Origin: REQ "A failed step is a warning if the step is optional and a critical warning if it is mandatory, which means every step that is not optional."
- Arnaud:

### General rule GR10
- What: level of a timed test stopped before its duration, the pre-breathe included
- Value: warning
  - Origin: REQ "A timed test stopped before its duration is recorded and is a warning; this includes the pre-breathe."
- Arnaud:

### General rule GR11
- What: level of a positive check or a negative check whose time defined by the checklist is not reached
- Value: critical
  - Origin: REQ "For the positive and negative checks, if the time defined by the checklist is not reached, it is a critical warning."
- Arnaud:

### General rule GR12
- What: level of the warning that a cell has no installation date
- Value: info
  - Origin: REQ "A cell without an installation date gets a warning that says so. It is an info (blue): if the cell is too old, the linearity check will show it."
- Arnaud:

### General rule GR13
- What: level of the warning when a solid state sensor reads 0 mV in air
- Value: critical
  - Origin: REQ "When a solid state sensor reads 0 mV in air, it is a critical warning: the potential causes are multiple (lack of power, faulty wiring, sensor failure, reversed polarity, etc.) but are all life threatening."
- Arnaud:

### General rule GR14
- What: largest delay that a diver may set, in the settings, for the offer to redo the positive check, whose delay by default is GR3
- Value: 24 h
  - Origin: ANSWER GENERAL R18
- Arnaud: ok (chat, 2026-12-25)

## Questions for Arnaud

### Q1
- About: LV9, WP4
- Question: Is the 75% of the linearity one value for the whole application, or a level that each cell type carries and the user can edit?
  - Quote: REQ "Linearity: below 75% is a critical warning."
  - Quote: REQ "the age limit and the 75% linearity limit always apply."
  - Quote: REQ "The rules live in the **cell type**."
  - Quote: REQ "They are a configuration option that the user can edit, with 3 limiting factors:"
  - Quote: REQ "**linearity health** (optional)."
- Waits for: F14
- Arnaud:

### Q2
- About: CT2, LV8
- Question: The 18 months from the manufacture date are written under "Galvanic cells". Does a solid state sensor also have a warning from its manufacture date?
  - Quote: REQ "Age from the date of manufacture: a second warning at 18 months from the date of manufacture. It is one general setting for all models."
  - Quote: REQ "we start with a 5 year limit, counted from the date of installation. A solid state sensor past its limit is a warning."
  - Quote: REQ "It applies to the three age limits (installation, manufacture, solid state)."
  - Quote: REQ "the age limit and the 75% linearity limit always apply."
- Waits for: F14
- Arnaud:

### Q3
- About: WP2
- Question: REQUIREMENTS.md gives the decimals of the coefficient only. With how many decimals, cut or rounded, is the theoretical value in O2 shown?
  - Quote: REQ "The coefficient is shown as a percentage with 2 decimals (more is useless)."
  - Quote: REQ "Divide that number by 0.21. This gives the theoretical value in O2. (Computed by the application.)"
- Waits for: F19
- Arnaud:

### Q4
- About: GR7, CT2
- Question: If a solid state sensor has no warning from its manufacture date (F14 b, Q2), is the info for a missing manufacture date still shown for it?
  - Quote: REQ "When a cell has no manufacture date, the warning from the manufacture date cannot be shown: a warning tells the user that the cell is missing its manufacture date, and it stays as long as the date is empty. It is an info (blue)."
  - Quote: REQ "Age from the date of manufacture: a second warning at 18 months from the date of manufacture. It is one general setting for all models."
  - Quote: REQ "It applies to the three age limits (installation, manufacture, solid state)."
  - Quote: REQ "the age limit and the 75% linearity limit always apply."
- Arnaud:
