Generated from cell-types.md by tools/content/sheet.py view. A reading copy: the sheet is the source, nothing reads this file back, and it holds nothing that is not in the sheet, with one exception: whether a general question that a question waits for is answered, and that answer, come from docs/step-7/questions-for-arnaud.md.

# Content sheet: Cell types

## Cell types

| Id | Name | Kind | Questions | Arnaud |
|---|---|---|---|---|
| CT1 | "Galvanic cell" | galvanic |  |  |
| CT2 | "Solid state sensor" | solid state |  |  |

## Levels

| Id | Cell type | Quantity | Limit | Questions | Arnaud |
|---|---|---|---|---|---|
| LV1 | CT1 | age from installation | warning when at or above 12 months |  |  |
| LV2 | CT1 | age from manufacture | warning when at or above 18 months |  |  |
| LV3 | CT1 | millivolts in air | info when below 10 mV |  |  |
| LV4 | CT1 | millivolts in air | warning when below 9.5 mV |  |  |
| LV5 | CT1 | millivolts in air | critical when below 9 mV |  |  |
| LV6 | CT1 | millivolts in oxygen | critical when below 35 mV |  |  |
| LV7 | CT2 | age from installation | warning when at or above 5 years |  |  |
| LV8 | CT2 | age from manufacture | ? (Q2) | Q2 |  |
| LV9 | all | linearity | WP4 | Q1 |  |

## Worksheet definition WD1: the linearity worksheet, shows TX10, TX11

| | WP1 | WP2 | WP3 | WP4 |
|---|---|---|---|---|
| Filled | by the diver | by the application | by the diver | by the application |
| Holds | cell millivolts in air, mV, required | number, mV | cell millivolts in oxygen, mV, required | linearity, % |
| Formula |  | WP1 divided by 0.21 |  | WP3 divided by WP2 |
| Shown |  | ? (Q3) |  | 2 decimals, cut |
| Limits |  |  |  | critical when below 75 % |
| Questions |  | Q3 |  |  |
| Arnaud |  |  |  |  |

## General rules

| Id | What | Value | Kind | Default for | Questions | Arnaud |
|---|---|---|---|---|---|---|
| GR1 | duration of the negative check when neither the checklist nor the manufacturer's manual gives one | 60 s | maximum | negative check |  |  |
| GR2 | duration of the positive check when neither the checklist nor the manufacturer's manual gives one | 3 min | minimum | positive check |  |  |
| GR3 | delay after which a checklist reopened after a long pause offers to redo the positive check, counted from the last change made in the checklist | 6 h |  |  |  |  |
| GR4 | how long before each of the three age limits of a cell the warning that the cell nears its end of life starts | 1 months |  |  |  |  |
| GR5 | level of the warning during that time before an age limit | info |  |  |  |  |
| GR6 | the day of the month from which an age limit counts when the manufacture date of a cell has a year and a month and no day | 28 |  |  |  |  |
| GR7 | level of the warning that a cell has no manufacture date, shown as long as the date is empty | info |  |  | Q4 |  |
| GR8 | level of a failed step that is optional | warning |  |  |  |  |
| GR9 | level of a failed step that is mandatory, which means every step that is not optional | critical |  |  |  |  |
| GR10 | level of a timed test stopped before its duration, the pre-breathe included | warning |  |  |  |  |
| GR11 | level of a positive check or a negative check whose time defined by the checklist is not reached | critical |  |  |  |  |
| GR12 | level of the warning that a cell has no installation date | info |  |  |  |  |
| GR13 | level of the warning when a solid state sensor reads 0 mV in air | critical |  |  |  |  |

## Questions for Arnaud: still open (4)

### Q1 (about LV9, WP4)

Is the 75% of the linearity one value for the whole application, or a level that each cell type carries and the user can edit?
- REQ "Linearity: below 75% is a critical warning."
- REQ "the age limit and the 75% linearity limit always apply."
- REQ "The rules live in the **cell type**."
- REQ "They are a configuration option that the user can edit, with 3 limiting factors:"
- REQ "**linearity health** (optional)."
- Waits for F14
- Arnaud: 

### Q2 (about CT2, LV8)

The 18 months from the manufacture date are written under "Galvanic cells". Does a solid state sensor also have a warning from its manufacture date?
- REQ "Age from the date of manufacture: a second warning at 18 months from the date of manufacture. It is one general setting for all models."
- REQ "we start with a 5 year limit, counted from the date of installation. A solid state sensor past its limit is a warning."
- REQ "It applies to the three age limits (installation, manufacture, solid state)."
- REQ "the age limit and the 75% linearity limit always apply."
- Waits for F14
- Arnaud: 

### Q3 (about WP2)

REQUIREMENTS.md gives the decimals of the coefficient only. With how many decimals, cut or rounded, is the theoretical value in O2 shown?
- REQ "The coefficient is shown as a percentage with 2 decimals (more is useless)."
- REQ "Divide that number by 0.21. This gives the theoretical value in O2. (Computed by the application.)"
- Waits for F19
- Arnaud: 

### Q4 (about GR7, CT2)

If a solid state sensor has no warning from its manufacture date (F14 b, Q2), is the info for a missing manufacture date still shown for it?
- REQ "When a cell has no manufacture date, the warning from the manufacture date cannot be shown: a warning tells the user that the cell is missing its manufacture date, and it stays as long as the date is empty. It is an info (blue)."
- REQ "Age from the date of manufacture: a second warning at 18 months from the date of manufacture. It is one general setting for all models."
- REQ "It applies to the three age limits (installation, manufacture, solid state)."
- REQ "the age limit and the 75% linearity limit always apply."
- Arnaud: 

## Questions for Arnaud: answered (0)

None.
