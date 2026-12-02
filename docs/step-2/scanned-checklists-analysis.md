# Step 2: analysis of the hand-filled checklists

This document covers step 2 of [REQUIREMENTS.md](../../REQUIREMENTS.md): how the six Sidewinder checklists in `input_data/scanned_checklists` were actually filled in, and what that means for importing a paper checklist.

The printed form is transcribed in [sidewinder.md](../step-1/templates/sidewinder.md). The values read from the six sheets are in [scans-reference-readings.json](scans-reference-readings.json).

## Summary

- **Six sheets, one diver, one rebreather,** dated from 2026-01-24 to 2026-10-24.
- **Every value could be read.** Two independent readers agreed on every digit of the 90 handwritten fields. They differed 10 times, on form only: a dot or a dash as decimal mark, a space, a stray dot, letter case.
- **Reading was still uncertain in places.** In 36 of the 90 fields at least one reader was not sure of a character, most often a 1 against a 7, a 2 against a 7, or an 8 against a 9.
- **The arithmetic settles most doubts.** Wherever the calculated columns are filled in, they agree with the readings. One sheet has them blank, so its six measurements cannot be cross-checked (question 1).
- **The paper is filled in less regularly than the form suggests.** Four habits matter for the import: three ways to write a date, three ways to write the linearity, a battery voltage written where the form has no blank, and calculated columns left empty.
- **The sample is narrow.** All six photos were taken in one session, in the same light, of sheets where every box is ticked and every value is in range. They say nothing about daylight, other handwriting, other forms, or a failed check.

## What was read and how

| Sheet (date written) | File |
|---|---|
| 24/01/26 | `PXL_20261201_015339541.jpg` |
| 31/01/2026 | `PXL_20261201_015352524.jpg` |
| 14/02/2026 | `PXL_20261201_015407572.jpg` |
| 27/02/2026 | `PXL_20261201_015419877.jpg` |
| 2026-09-12 | `PXL_20261201_015330954.jpg` |
| 2026-10-24 | `PXL_20261201_015255882.jpg` |

- **Two independent readings per sheet.** Twelve agents read the six photos, two per photo, without seeing each other's result. Each was told to read every character on its own shape and not to use the arithmetic or the neighbouring cells to guess a digit.
- **Comparison by script,** field by field: the diver's name, the date, the battery voltage and the twelve cells of the worksheet, which makes 15 fields per sheet and 90 in all.
- **Arithmetic check afterwards.** For each row, the expected value (reading in air ÷ 0.21) and the linearity (reading in oxygen ÷ expected value) were recomputed from the two measurements and compared with what is written. Because the readers did not use the arithmetic, this is an independent check of their readings.

## What is written on each sheet

Measurements, as read. "mV air" and "mV O2" are columns 1 and 3 of the worksheet; one row per cell, top to bottom.

| Date | Battery | Cell | mV air | mV O2 | "/ .21" written | "%" written | Linearity recomputed |
|---|---|---|---|---|---|---|---|
| 2026-01-24 | 1.64 V | 1 | 12.3 | 53.2 | 58.57 | 91 | 90.8% |
| | | 2 | 12.1 | 52.2 | 57.62 | 90.6 | 90.6% |
| | | 3 | 12.0 | 51.8 | 57.14 | 90.6 | 90.7% |
| 2026-01-31 | 1.62 V | 1 | 12.2 | 52.8 | 58.09 | 0.91 | 90.9% |
| | | 2 | 12.1 | 51.9 | 57.62 | 0.9 | 90.1% |
| | | 3 | 11.9 | 51.5 | 56.66 | 0.91 | 90.9% |
| 2026-02-14 | 1.64 V | 1 | 12.5 | 53.5 | 59.52 | 0.9 | 89.9% |
| | | 2 | 12.0 | 52.0 | 57.14 | 0.91 | 91.0% |
| | | 3 | 12.3 | 51.7 | 58.57 | 0.88 | 88.3% |
| 2026-02-27 | 1.65 V | 1 | 12.5 | 53.4 | 59.52 | 90 | 89.7% |
| | | 2 | 12.1 | 52.3 | 57.62 | 90.7 | 90.8% |
| | | 3 | 12.6 | 52.7 | 60 | (blank) | 87.8% |
| 2026-09-12 | 1.68 V | 1 | 12.3 | 55.1 | (blank) | (blank) | 94.1% |
| | | 2 | 11.9 | 52.7 | (blank) | (blank) | 93.0% |
| | | 3 | 12.0 | 53.1 | (blank) | (blank) | 92.9% |
| 2026-10-24 | 1.59 V | 1 | 12.2 | 52.5 | 58.09 | 90 | 90.4% |
| | | 2 | 11.8 | 50.0 | 56.19 | 89 | 89.0% |
| | | 3 | 11.9 | 50.6 | 56.66 | 89 | 89.3% |

The 2026-01-31 sheet also carries a second, hand-drawn table titled "Post flooding linearity check.", with the same four columns:

| Cell | mV air | mV O2 | "/ .21" written | "%" written |
|---|---|---|---|---|
| 1 | 12.2 | 52.9 | 58.09 | 91% |
| 2 | 12.0 | 52.5 | 57.14 | 92% |
| 3 | 12.1 | 52.2 | 57.62 | 91% |

Ranges over the six sheets (printed worksheet only):

- **mV in air:** 11.8 to 12.6.
- **mV in oxygen:** 50.0 to 55.1.
- **Linearity:** 87.8% to 94.1%.
- **Computer battery:** 1.59 V to 1.68 V.

## How the sheets are filled in

### Ticks

- **All 14 boxes are ticked on all six sheets** (84 of 84). There is no cross, no empty box and no other mark.
- **The check marks do not stay in the box.** On every sheet most marks start inside the box and run out above its top right corner, some as far as the line above or into the printed text of the step.

### Header

- **Name:** "Arnaud" on the four sheets of January and February, "Arnaud Dupuis" on the two later ones. It is cursive; at least one reader was unsure of some of its letters on five sheets.
- **Date:** three formats.
  - "24/01/26": day, month, two-digit year (one sheet).
  - "31/01/2026": day, month, four-digit year (three sheets).
  - "2026-09-12": year, month, day (the two most recent sheets).

### Battery voltage

- **Written on every sheet,** although the form has no blank for it. It sits in the free space to the right of the printed limit "(>1.25V)".
- **Six sheets, five ways of writing it:** "1.64 V", "(1.62v)", "(1.64V)", "(1.65V)", "1.68 V", "1.59V". It is in parentheses on three sheets; the unit is a capital or a small v, with or without a space.

### Worksheet

- **The two measurements are always there:** 18 of 18 readings in air and 18 of 18 in oxygen.
- **The calculated columns are not.** On the 2026-09-12 sheet both are empty for the three cells. On the 2026-02-27 sheet the last "%" is empty.
- **Measurements have one decimal.** Every reading in air and in oxygen is written with one decimal ("12.0", "50.0").
- **The decimal mark is often a short stroke, not a dot.** In 9 of the 44 filled cells at least one reader transcribed it as a dash ("12-2"); in 2 of them both did.
- **"/ .21" is written with two decimals,** with no fixed rounding. Of the 15 written values, 4 are cut off after the second decimal (58.095 written "58.09"), 3 are rounded (57.619 written "57.62"), and for the other 8 both give the same result.
- **The linearity is written in three ways:**
  - a whole percentage, "90" (5 cells);
  - a percentage with one decimal, "90.6" (3 cells);
  - a ratio, "0.91" (6 cells).

  The "%" sign is never written in the printed table, and always in the hand-drawn one. Rounding is not fixed here either: 7 values are rounded, 2 are cut off, and 5 are the same either way.
- **Writing leaves its cell.** Tails of digits run into the cell below; on the 2026-02-27 sheet "90.7" runs out of the table to the right.
- **One value is overwritten:** the reading in oxygen of cell 2 on the 2026-02-27 sheet ("52.3" over another digit).
- **One stray mark:** a dot before "0.88" on the 2026-02-14 sheet, which one reader transcribed as ".0.88".

### Extra handwriting

- **A whole extra table** on the 2026-01-31 sheet, drawn by hand under the last step, with its own title. Arnaud has explained it: after flooding the unit he repeated the linearity check and wrote it on the same sheet. REQUIREMENTS.md covers this with the free notes field.
- **Nothing else:** no note, no underline, no comment on any other sheet.

### Pen

Blue ballpoint on the two most recent sheets, dark ink on the four earlier ones. One pen per sheet.

## How reliably the values can be read

- **No digit was read differently by the two readers** in any of the 90 fields.
- **Ten fields differ in form only:** seven on the decimal mark (dot or dash), one on a space inside the battery voltage ("1. 68 V"), one on the stray dot before "0.88", and one on the letter case of the surname ("DUPUIS" or "Dupuis").
- **36 fields were read the same but with doubt.** The alternatives the readers listed show which characters are hard in this handwriting:
  - **1 or 7:** "51.7" or "57.7", "51.5" or "57.5".
  - **2 or 7:** "52.7" or "57.7".
  - **8, 9, 3 or 4:** "89" or "88", "51.9" or "51.8" or "51.4", "52.3" or "52.8".
  - **0 or 6:** "12.0" or "12.6", "2026" or "2020" or "2028".
  - **A missing decimal mark:** "12.0" or "1200".
- **The arithmetic agrees with every reading it can test.** On the five sheets where "/ .21" is filled in, each written value matches the reading in air divided by 0.21, and each written linearity matches the two measurements of its row.
- **It rules out almost every doubtful alternative on those five sheets.** With "57.7" instead of "51.7" on the 2026-02-14 sheet, the linearity would be 98.5%, not the "0.88" that is written. One measurement escapes: on the 2026-01-31 sheet, cell 2 in oxygen was read "51.9", and "51.8" or "51.4" would also give the "0.9" written next to it, because that linearity has a single decimal.
- **What the arithmetic cannot test:**
  - the six measurements of the 2026-09-12 sheet, where the calculated columns are blank (question 1);
  - the reading in oxygen of cell 3 on the 2026-02-27 sheet (52.7), whose "%" is blank;
  - the reading in oxygen of cell 2 on the 2026-01-31 sheet (51.9), for the reason above;
  - the battery voltages, the dates and the names, which nothing else on the sheet repeats.

## How the photos were taken

- **Format:** 4624 × 3472 pixels, Ultra HDR JPEG. One image tool failed on that format until the extra HDR data was removed.
- **Orientation:** all six are photographed sideways, the top of the sheet to the right.
- **Light:** warm indoor light with a pink cast, uneven across the page, some sensor noise. No flash glare and no hard shadow.
- **Geometry:** slight perspective and slight paper curl on every photo; the printed frame is never square to the image.
- **Background:** the sheet lies on a patterned fabric, visible around its edges.
- **Another sheet shows through.** On four photos, faint grey text from another sheet is visible through the paper, not mirrored. On the 2026-01-24 photo it is the hand-drawn "Post flooding" table of the 2026-01-31 sheet. Both readers could transcribe it, and both read one of its values wrongly ("57.9" where the real table says "52.9").
- **One session.** The six files were taken within two minutes of each other, so they represent a single set of conditions.

## What this means for the import of a paper checklist

Each point follows from something observed above.

1. **Values are not always in a blank.** The battery voltage is in the margin, next to the step it belongs to. The import has to attach a nearby handwritten value to a step, not only fill printed blanks.
2. **One value has several written forms.** The import must accept a dot or a short stroke as decimal mark, a unit in either case, parentheses, a "%" sign or none, and a ratio or a percentage for the linearity.
3. **Dates need care.** Three formats appear on six sheets from the same diver. A date such as 03/04/2026 cannot be told apart from its month-first reading (question 3).
4. **Calculated values should be recomputed, and used as a check.** Where "/ .21" and "%" are written, they can confirm or contradict the recognised measurements. That is the strongest protection available against a misread digit. Where they are blank, the application computes them and the diver's review is the only check.
5. **Missing values are normal.** One sheet in six has empty calculated columns. REQUIREMENTS.md already says the scan pre-fills a checklist that the user completes.
6. **A tick is bigger than its box.** Detecting a tick has to look around the box, and a stroke crossing into the next step's text must not be read as writing.
7. **Not everything visible is on the sheet.** Text showing through from another sheet can be read as data. The import has to ignore faint writing, and the review screen has to show the diver what was picked up.
8. **Extra tables go to the notes,** or are ignored. The hand-drawn table has the same columns as the printed one and could be mistaken for it.
9. **Uncertain characters should be shown as uncertain.** Even careful readers hesitated on four fields in ten. The review screen should point at the values the recognition is least sure of, and at any row where the arithmetic does not agree.
10. **The photo needs preparing:** rotation, perspective, uneven light, and the Ultra HDR format.

## What the six sheets do not show

- **Other forms.** Only the Sidewinder form, which has tick boxes and one table. The O2ptima form has blanks inside sentences, the Symbios form has boxes, FX CCR has two tables.
- **Other handwriting.** One diver.
- **Other conditions.** One light, one camera, one session. No daylight, flash, wet or crumpled paper.
- **A checklist that went wrong.** No empty box, no value outside a limit, no abandoned checklist.
- **A comma as decimal mark.** None is used here; other divers may use one.

## Questions for Arnaud

1. The 2026-09-12 sheet has no calculated columns, so nothing confirms its readings. Are these right: battery 1.68 V; cell 1, 12.3 mV in air and 55.1 in oxygen; cell 2, 11.9 and 52.7; cell 3, 12.0 and 53.1?
2. Is the row order always the same, so that row 1 is the same physical cell on every sheet? The per-cell history built from imported sheets depends on it.
3. How should the import treat a slashed date that can be read two ways, such as 03/04/2026: assume day first, follow the phone's regional setting, or always ask in the review screen?
4. With how many decimals should the application show the linearity? You have written "90", "90.6" and "0.91".
5. These six photos were taken in one session. Can you add photos taken in other conditions (daylight, at a dive site, a creased or damp sheet), and sheets filled in by other divers or on other forms? They matter more for testing the import than more sheets like these.
6. Are the other values that the arithmetic cannot confirm right: 52.7 mV in oxygen for cell 3 on the 2026-02-27 sheet, 51.9 mV in oxygen for cell 2 on the 2026-01-31 sheet, and the six battery voltages in the table above?
