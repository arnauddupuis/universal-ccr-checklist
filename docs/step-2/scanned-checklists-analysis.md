# Step 2: analysis of the hand-filled checklists

This document covers step 2 of [REQUIREMENTS.md](../../REQUIREMENTS.md): how the six Sidewinder checklists in `input_data/scanned_checklists` were actually filled in, and what that means for importing a paper checklist.

The printed form is transcribed in [sidewinder.md](../step-1/templates/sidewinder.md). The values read from the six sheets are in [scans-reference-readings.json](scans-reference-readings.json).

## Summary

- **Six sheets, one diver, one rebreather,** dated from 2026-01-24 to 2026-10-24.
- **Two readers agree on every digit** of the 90 handwritten fields. They differed 10 times, on form only: a dot or a dash as decimal mark, a space, a stray dot, letter case.
- **Agreement is not proof.** Both readers are the same vision model, and on a faint table they made the same mistake. The readings have to be confirmed by Arnaud against the paper (question 1).
- **This is not a test of the import.** The readers are large vision models. Nothing here says how an on-device engine will do.
- **Reading was still uncertain in places.** In 36 of the 90 fields at least one reader was not sure of a character, most often a 1 against a 7, a 2 against a 7, or an 8 against a 9.
- **The arithmetic confirms the readings in air, and the readings in oxygen only loosely.** Of the 18 readings in air, 14 are pinned down by the written "/ .21". Of the 18 readings in oxygen, only 3 are pinned down by the written "%"; 11 are confirmed to within about half a millivolt or worse, and 4 cannot be checked.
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

- **Two readings per sheet.** Twelve agents read the six photos, two per photo, without seeing each other's result. Each was told to read every character on its own shape and not to use the arithmetic or the neighbouring cells to guess a digit. Whether they followed that instruction cannot be verified.
- **The two readers are not truly independent.** They are the same vision model run twice on the same images, so they can share a mistake.
- **Comparison by script,** field by field: the diver's name, the date, the battery voltage and the twelve cells of the worksheet, which makes 15 fields per sheet and 90 in all.
- **Arithmetic check afterwards.** For each row, the expected value (reading in air ÷ 0.21) and the linearity (reading in oxygen ÷ expected value) were recomputed from the two measurements and compared with what is written. As far as the readers followed their instruction, this is a separate check of their readings.

## What is written on each sheet

Measurements, as read and not yet confirmed by Arnaud. "mV air" and "mV O2" are columns 1 and 3 of the worksheet. "Row" is the row of the worksheet, top to bottom; whether a row is always the same cell is question 2.

| Date | Battery | Row | mV air | mV O2 | "/ .21" written | "%" written | Linearity recomputed |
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

| Row | mV air | mV O2 | "/ .21" written | "%" written |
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
- **The decimal mark is often a short stroke, not a dot.** In 9 of the 65 filled cells at least one reader transcribed it as a dash ("12-2"); in 2 of them both did.
- **"/ .21" is written with two decimals,** with no fixed rounding. Of the 15 written values, 4 are cut off after the second decimal (58.095 written "58.09"), 3 are rounded (57.619 written "57.62"), and for the other 8 both give the same result.
- **The linearity is written in three ways:**
  - a whole percentage, "90" (5 cells);
  - a percentage with one decimal, "90.6" (3 cells);
  - a ratio, "0.91" (6 cells).

  The "%" sign is never written in the printed table, and always in the hand-drawn one. Rounding is not fixed here either: 7 values are rounded, 2 are cut off, and 5 are the same either way.
- **Writing leaves its cell.** Tails of digits run into the cell below; on the 2026-02-27 sheet "90.7" runs out of the table to the right.
- **One value is overwritten:** the reading in oxygen of row 2 on the 2026-02-27 sheet ("52.3" over another digit).
- **One stray mark:** a dot before "0.88" on the 2026-02-14 sheet, which one reader transcribed as ".0.88".

### Extra handwriting

- **A whole extra table** on the 2026-01-31 sheet, drawn by hand under the last step, with its own title. Arnaud has explained it: after flooding the unit he repeated the linearity check and wrote it on the same sheet. REQUIREMENTS.md covers this with the free notes field.
- **Nothing else:** no note, no underline, no comment on any other sheet.

### Pen

Blue ballpoint on the two most recent sheets, dark ink on the four earlier ones. Five sheets look written with one pen. On the 2026-01-31 sheet both readers noted two kinds of stroke: broader for the figures of the printed worksheet, finer for the ticks, the date, the battery voltage and the hand-drawn table. A second pen or a second sitting is possible but not established.

## How reliably the values can be read

- **No digit was read differently by the two readers** in any of the 90 fields. This shows the handwriting is consistent enough for one reader to repeat itself, not that the reading is right.
- **Ten fields differ in form only:** seven on the decimal mark (dot or dash), one on a space inside the battery voltage ("1. 68 V"), one on the stray dot before "0.88", and one on the letter case of the surname ("DUPUIS" or "Dupuis").
- **36 fields were read the same but with doubt.** The alternatives the readers listed show which characters are hard in this handwriting:
  - **1 or 7:** "51.7" or "57.7", "51.5" or "57.5".
  - **2 or 7:** "52.7" or "57.7".
  - **8, 9, 3 or 4:** "89" or "88", "51.9" or "51.8" or "51.4", "52.3" or "52.8".
  - **0 or 6:** "12.0" or "12.6", "2026" or "2020" or "2028".
  - **A missing decimal mark:** "12.0" or "1200".
- **The arithmetic agrees with every reading it can test.** On the five sheets where "/ .21" is filled in, each written value matches the reading in air divided by 0.21, and each written linearity matches the two measurements of its row.
- **How much that proves depends on how the calculated value is written.**
  - **Readings in air: 14 of 18 pinned down.** A "/ .21" written with two decimals fits only one reading in air. The exception is row 3 of the 2026-02-27 sheet, where "60" is written without decimals and fits 12.5 to 12.8. The 2026-09-12 sheet has no "/ .21".
  - **Readings in oxygen: 3 of 18 pinned down.** Only a linearity written with one decimal of a percent ("90.6") fits a single reading. A whole percentage or a two-decimal ratio leaves a range of 0.7 to 0.8 mV: on the 2026-10-24 sheet, "90" fits any reading from 52.0 to 52.8. A ratio written "0.9" fits almost anything: on the 2026-01-31 sheet, row 2, it fits 49.0 to 57.6.
- **So a misread digit in an oxygen reading can pass the check.** A 1 read as a 7 ("51.7" as "57.7") is caught, because it moves the value by 6 mV. A 3 read as an 8, or a 4 read as a 9, in the decimal place may not be.
- **Nothing on the sheet repeats** the battery voltages, the dates or the names, so nothing checks them.

The status of each field (the readers' doubts, what the arithmetic says, and Arnaud's confirmation, pending everywhere) is in [scans-reference-readings.json](scans-reference-readings.json).

## How the photos were taken

- **Format:** 4624 × 3472 pixels, Ultra HDR JPEG. One image tool failed on that format until the extra HDR data was removed.
- **Orientation:** all six are photographed sideways, the top of the sheet to the right.
- **Light:** warm indoor light with a pink cast, uneven across the page, some sensor noise. No flash glare and no hard shadow.
- **Geometry:** slight perspective and slight paper curl on every photo; the printed frame is never square to the image.
- **Background:** the sheet lies on a patterned fabric, visible around its edges.
- **Faint text that is not written on the sheet.** On four photos, faint grey text is visible that is not mirrored, so it is not the back of the sheet. On the 2026-01-24 photo it is the hand-drawn "Post flooding" table of the 2026-01-31 sheet, which is the next photo in the series. Both readers could transcribe it, and both read one of its values wrongly ("57.9" where the real table says "52.9"). The likely cause is that each sheet was photographed lying on the next one; the first and the last photos of the series show none (question 5).
- **One session.** The six files were taken within two minutes of each other, so they represent a single set of conditions.

## What this means for the import of a paper checklist

Each point follows from something observed above.

1. **Values are not always in a blank.** The battery voltage is in the margin, next to the step it belongs to. The import has to attach a nearby handwritten value to a step, not only fill printed blanks.
2. **One value has several written forms.** The import must accept a dot or a short stroke as decimal mark, a unit in either case, parentheses, a "%" sign or none, and a ratio or a percentage for the linearity.
3. **Dates need care.** Three formats appear on six sheets from the same diver. A date such as 03/04/2026 cannot be told apart from its month-first reading (question 3).
4. **Calculated values should be recomputed, and used as a check.** Where "/ .21" and "%" are written, they can confirm or contradict the recognised measurements. The check is strong for the readings in air and weak for the readings in oxygen, so it does not replace the diver's review. Where the calculated columns are blank, the review is the only check.
5. **Missing values are normal.** One sheet in six has empty calculated columns. REQUIREMENTS.md already says the scan pre-fills a checklist that the user completes.
6. **A tick is bigger than its box.** Detecting a tick has to look around the box, and a stroke crossing into the next step's text must not be read as writing.
7. **Not everything visible is on the sheet.** Faint text from a sheet underneath can be read as data. If that only happens when sheets are photographed on a pile, advice to the user (photograph one sheet on a plain surface) may be enough; the review screen still has to show the diver what was picked up.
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

1. Can you check the table of "What is written on each sheet" against your paper sheets: the dates, the battery voltages, and the 18 rows of measurements? The readings are consistent, but nothing confirms the battery voltages, the 2026-09-12 sheet, or most of the readings in oxygen to better than half a millivolt.
2. Is the row order always the same, so that row 1 is the same physical cell on every sheet? The per-cell history built from imported sheets depends on it.
3. How should the import treat a slashed date that can be read two ways, such as 03/04/2026: assume day first, follow the phone's regional setting, or always ask in the review screen?
4. With how many decimals should the application show the linearity? You have written "90", "90.6" and "0.91". One decimal of a percent is also what makes the calculated value a real check of the measurement.
5. Were the sheets photographed lying on top of each other? Four photos show faint text from another sheet.
6. These six photos were taken in one session. Can you add photos taken in other conditions (daylight, at a dive site, a creased or damp sheet), and sheets filled in by other divers or on other forms? They matter more for testing the import than more sheets like these.
