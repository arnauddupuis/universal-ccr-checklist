# Step 1: analysis of the checklist templates

This document covers step 1 of [REQUIREMENTS.md](../../REQUIREMENTS.md): what the checklists in `input_data/checklists_templates` contain, what they have in common, where they differ, and what kind of data each field expects.

It says only what is printed in the eight source documents. It does not explain what a step is for or why a limit has its value: that needs sourced research and Arnaud's input, which is step 3. The hand-filled scans are step 2 and are not covered here.

References such as `fx-ccr S1.5` point to an item in the transcription of that template, in [templates/](templates/).

## Summary

- **Eight sources, six rebreathers, 277 items.** Each source is transcribed item by item in [templates/](templates/), verbatim.
- **A checklist is mostly ticks.** Of the 277 items, 19 ask the diver to write something (the Sidewinder worksheet counted once). The rest are actions to do and confirm.
- **The documents disagree on form.** They differ on how a step is marked, on whether values are written at all, and on how the work is split into phases.
- **Two templates contain calculations, not one.** The Sidewinder has its linearity worksheet. The FX CCR has two tables that compare expected and measured values, with a different pass rule.
- **Several things printed on the forms had no place in REQUIREMENTS.md.** The main ones are sub-steps under a step, "if not diving now" blocks, and limits that differ from one document to another for the same rebreather. They are listed in "Where the documents go beyond REQUIREMENTS.md", with the decisions Arnaud has taken since.
- **Questions for Arnaud** are at the end: 10 are answered and 14 are open.

## What was analysed and how

| Template | Source file | Pages | Transcription |
|---|---|---|---|
| FX CCR | `FX-CCR Functionality Checklist v1.5-CAL KIT.pdf` | 2 | [fx-ccr.md](templates/fx-ccr.md) |
| JJ-CCR | `jj_ccr_checklist.pdf` | 2 | [jj-ccr.md](templates/jj-ccr.md) |
| O2ptima CM | `O2ptima-CM-Assembly-Checklist.pdf` | 1 | [o2ptima-cm.md](templates/o2ptima-cm.md) |
| O2ptima (survival and preflight) | `O2ptima-Survival-Pre-Flight-Checklist.pdf` | 1 | [o2ptima-preflight.md](templates/o2ptima-preflight.md) |
| rEvo (PDF v0.4) | `rEvo_checklist_v04_031013.pdf` | 2 | [revo-v04.md](templates/revo-v04.md) |
| rEvo (web page) | `rEvo Checklist - Technical Diving Training.html` | n/a | [revo-web.md](templates/revo-web.md) |
| Sidewinder | `Sidewinder Checklist v4.pdf` | 1 | [sidewinder.md](templates/sidewinder.md) |
| Symbios CM | `Symbios-CM-Rebreather-Checklist-v1.2.pdf` | 1 | [symbios-cm.md](templates/symbios-cm.md) |

How the transcriptions were checked:

- **Two independent readings per PDF.** One agent transcribed each PDF. A second agent read the same PDF without seeing the first one's work and returned the ordered list of sections, items and blanks. The two were compared by script.
- **No dropped or reordered step.** The readings differed in five places, all about how to classify something printed, not about whether it is there. Each was settled against the page image:
  - `fx-ccr`: the two blocks "If Diving Immediately:" and "If NOT Diving Immediately:" have no number and no tick circle. They are recorded as printed text, not as steps. Arnaud has since confirmed that they are notes.
  - `fx-ccr S1.11`: four lettered sub-steps; the two bullets under D are nested under D.
  - `jj-ccr`: the warning under the chapter title is not a step.
  - `revo-v04 S1.2`: three values to write (%O2, %He, pressure), not two.
  - `symbios-cm`: "If not diving now:" is recorded as one item with four numbered lines (`S2.36`), and the two value grids as tables.
- **Wording checked against the PDF text, by script.** Every quoted string inside an item (step texts, sub-steps, labels, limits, durations: 742 strings) was searched in the text embedded in the PDF, keeping case, digits, punctuation and symbols and ignoring only spacing and line breaks. All were found except strings that exist only in the page image, which were read by eye:
  - `sidewinder S1.8`, "Inspect mouthpiece, and perform mushroom valve check": three separate readings of the image agree.
  - `symbios-cm S1.9`, ">2.6v": confirmed on a 400 dpi render of the cell.
  - `symbios-cm S4.3`, the arrow in "Diluent flush → O2 addition".
- **Labels added by the transcription are marked as such.** "Start- O2:" and "End- O2:" in `fx-ccr S1.10` are not printed: the form prints "O2:" twice, once on the "Start-" line and once on the "End-" line.
- **The web page was not read by eye.** Its items, section names and accepted ranges are data inside the page's script. They were extracted by a script and are reproduced as they are.

## The templates at a glance

| Template | Checklists in the document | Items | How a step is marked | Header fields | Values to write |
|---|---|---|---|---|---|
| FX CCR | 2: an untitled one (steps 1 to 13) and "Pre-Dive Checks:" (14 to 20) | 20, with 44 sub-steps | circle | Name, Date | 25: 4 pressures and 21 table cells |
| JJ-CCR | 3: "9.1 Preparations on land", "9.2 Shortly prior to diving", "9.3 Shortly after entering the water" | 35 | nothing printed | none | none |
| O2ptima CM | 1, untitled | 30 | blank line before the step | Date, Dive Location, Dive Buddy | 20 |
| O2ptima (survival and preflight) | 2: "Survival Checklist" and "Preflight Checklist" | 12 | tick box | none | none |
| rEvo (PDF v0.4) | 3: "build check", "closed check", "pre-jump check" | 55 | nothing printed | none | 8 |
| rEvo (web page) | 2: "Rebreather Build Checklist" and "Closed Check" (in 3 parts) | 50 | tick box on 46, values only on 4 | none | 10 |
| Sidewinder | 1, untitled | 14 | tick box | Diver, Date | 12 table cells |
| Symbios CM | 4: "_Calibration Checklist", "_Assembly Checklist", "Onsite Checklist", "Pre-Dive Checklist" | 61 | tick box on 46, nothing on 15 | Name, Date | 8 |

## What the templates have in common

- **A checklist is an ordered list of short steps.** Every source is a sequence the diver follows from top to bottom. None is a free-form table or a questionnaire.
- **Most steps are confirmed, not measured.** Only 19 of the 277 items carry a value to write (counting each table as one item).
- **The same checks come back in every document.** All eight sources contain a negative test and a positive (or overpressure) test of the loop. All eight check the batteries or their voltages, and the sensor millivolts or the calibration. Seven of the eight refer to the content of the gas cylinders, analysed or confirmed; the Sidewinder form does not.
- **Three oxygen sensors is the common case.** Every source that names its sensors names three, except the rEvo web page, which has five (see "Oxygen sensors").
- **Values, when written, are the same few kinds.** Sensor millivolts, battery level, gas content, cylinder pressure. See "The data the diver writes".
- **Limits are printed next to the step they apply to.** No source has a separate table of limits.
- **None prints a time of day, a dive number or a signature.**

## Where the templates differ

### How the work is split

- **One list or several.** The Sidewinder form and the O2ptima assembly form are a single list. The other six documents contain two to four titled checklists each.
- **The titled checklists follow the timeline of a dive.** JJ-CCR names them by moment ("on land", "shortly prior to diving", "shortly after entering the water"). Symbios, rEvo, FX CCR and O2ptima name them by activity (calibration, assembly or build, closed check, onsite, survival, preflight, pre-dive, pre-jump).
- **Later checklists repeat earlier checks.** `jj-ccr S2.1` to `S2.6` repeat steps of 9.1 in shorter words. `fx-ccr S2.1` asks "Pos / Neg checks?" after the tests of `S1.7` and `S1.8`. The rEvo pre-jump check repeats most of the closed check.
- **Checklists refer to each other.** The O2ptima assembly form ends with "Always complete the Preflight Checklist prior to beginning the dive". `o2ptima-preflight S1.6`, the last step of the "Survival Checklist", is "Complete the Preflight Checklist before diving". That Preflight Checklist is the second list of the same page; Arnaud added the page to `input_data` after the first version of this analysis. `fx-ccr` does the same after step 13: "Continue with “Pre-Dive Checks”".
- **Some steps come at or after entering the water.** `jj-ccr` section 9.3 is titled "Shortly after entering the water" (3 steps). In `fx-ccr S2.7`, line 5 is "Enter when ready" and is followed by "6. Complete S-Drill"; the form does not say where line 6 takes place.

### How a step is written

- **Length.** JJ-CCR writes full sentences with the reason and the procedure. rEvo v0.4 writes a few words separated by slashes ("open O2 / add O2 manually (all) / pressure ?").
- **Sub-steps.** FX CCR puts lettered sub-steps under 11 of its 20 steps (44 in total). The diver ticks the step, not the sub-steps. `revo-v04 S3.15` and `symbios-cm S2.36` also have lines under a step. The other documents have none.
- **Steps written as questions.** rEvo v0.4 ends many steps with "?". `fx-ccr S2.1` to `S2.4` and `jj-ccr S1.1` and `S1.2` are questions too. Three of them print what to do with the answer: `jj-ccr S1.1` ("If not, it is best not to dive!"), `jj-ccr S1.2` ("Soda lime that has already been used must never be used for another dive.") and `revo-v04 S1.7` ("If not add/replace sensor and mark date"). The others print nothing.
- **Steps with no tick.** In Symbios, three items of the calibration checklist are only a label above blanks (`S1.1`, `S1.2`, `S1.9`), and the Onsite and Pre-Dive checklists have no tick box at all. On the rEvo web page, four items are values only.
- **A table as a step.** The Symbios "Pre-Dive Checklist" is a table of five rows lettered C, H, A, O, S, each with a name and a description or a list of bullets.

### What is written down

- **JJ-CCR and the O2ptima survival and preflight page record nothing.** JJ-CCR prints limits (`S1.9`) but no blank. The O2ptima page prints neither a limit nor a blank.
- **The Sidewinder form records only the worksheet.** It prints a battery limit (`S1.2`) with no blank for the reading.
- **FX CCR records the most:** 25 values, 21 of them in its two tables. O2ptima follows with 20 blanks, including the scrubber material and its usage.
- **Only FX CCR records PO2.** The others check a PO2 against a limit without writing it.
- **Only Symbios records sensor dates**, and it asks for the manufacture date (`S1.1`).

### How strict the document is

- **Two documents print an explicit stop.**
  - `jj-ccr S1.9`: "It is prohibited to dive using the equipment if these values are not correct!"
  - `jj-ccr S3.1`: "Never start a deeper descent without carrying out this check."
  - `fx-ccr S1.11`: "If less than 3.9v (~62%), change/recharge before continuing".
- **The rEvo web page blocks.** A value outside its range, an empty field or an unticked box prevents the section from validating, and the second part stays hidden until the first validates. REQUIREMENTS.md chose the opposite (warn and record, never block). This is noted here as a difference, not as a reason to change the decision.
- **The rEvo web page also requires the diver to accept a disclaimer** before the checklist is shown.
- **Two documents end with a reminder that is not a step.**
  - `o2ptima-preflight`, under the last step, with no tick box: "ALWAYS PERFORM BUBBLE CHECK" and "*** ALWAYS KNOW YOUR PO2 ***".
  - `fx-ccr S2.7`, line 7: "Remember CCR Diving Rule #1: Always Know Your PO2!"

## The data the diver writes

"Precision" is what the documents show about decimals. Where it says "not shown", nothing printed tells how many decimals are expected.

| Kind of value | Where it is written | Unit as printed | Precision shown |
|---|---|---|---|
| Sensor millivolts in air | `sidewinder` worksheet column "MV"; `o2ptima-cm S1.4`; `revo-v04 S1.5`; `revo-web S1.1`, `S1.2`; `fx-ccr S1.5` table "mV" | "mV", "MV", "millivolts" | one decimal: "8.5 - 13" (`fx-ccr`), entry step 0.1 (`revo-web`). O2ptima prints whole numbers ("10 and 14"). |
| Sensor millivolts in oxygen | `sidewinder` column "Actual"; `o2ptima-cm S1.15`; `fx-ccr S1.5` | "mV" | not shown, apart from the whole numbers "50 and 62" (`o2ptima-cm`) |
| Expected millivolts in oxygen (calculated) | `sidewinder` column "/ .21"; `fx-ccr S1.5` row "Expected in O2" | "mV" (`fx-ccr`) | not shown |
| Linearity (calculated) | `sidewinder` column "%" | "%" | not shown |
| PO2 per sensor | `fx-ccr S1.5` table "PO2" (in air, expected in O2, in O2, in O2 after calibration) | none printed | two decimals: "0.05" |
| Battery voltage | `o2ptima-cm S1.5` ("Ext.", "Int."); `symbios-cm S1.9` ("GF O₂ Sensor") | "V", "v" | one or two decimals in the printed limits ("7.6V", "2.6v", "1.25V") |
| Battery level | `symbios-cm S1.9` ("Handset", "CCR Head", "HUD") | "%" | not shown |
| Gas content | `o2ptima-cm S1.3`; `revo-v04 S1.1`, `S1.2`; `revo-web S1.12`; `symbios-cm S1.2` | "% O2", "% He", "%O2", "%He", "%" | entry step 0.1 (`revo-web`); otherwise not shown |
| Cylinder pressure | `o2ptima-cm S1.26`; `revo-v04 S1.1`, `S1.2`; `revo-web S1.13`; `fx-ccr S1.10` (start and end, diluent and O2) | "bar"; none printed on `fx-ccr` | not shown |
| Sensor manufacture date | `symbios-cm S1.1`, one per sensor | none | not shown (day, month or year) |
| Scrubber material | `o2ptima-cm S1.8`: "EAC" or "Sorb", and "(type: …)" | none | a choice and a free text |
| Scrubber state | `o2ptima-cm S1.8`: "New" or "Used", and "( … min)" | "min" | a choice and a number; not shown whether it is time used or time left |
| Identification | Name or Diver, Date (`fx-ccr`, `sidewinder`, `symbios-cm`); Date, Dive Location, Dive Buddy (`o2ptima-cm`) | none | no date format is printed anywhere |

Points that matter for the field types:

- **No unit is printed for PO2 anywhere.** Arnaud: PO2 is always in bar, even for people using imperial units.
- **Pressure is in bar wherever a unit is printed.** No document uses psi. The Imperial setting of the application will have no printed source to follow.
- **Decimals are printed for millivolts, PO2 and voltage.** For pressure, gas content, battery level in percent and scrubber minutes, the documents do not show whether decimals are expected.
- **Several blanks have no label.** `o2ptima-cm S1.4` and `S1.15` label their blanks "1)", "2)", "3)". The Sidewinder worksheet has three rows with no label at all. The application has to supply the sensor identity that the paper leaves out.

## Limits printed on the forms

| Subject | Limit as printed | Where |
|---|---|---|
| Sensor mV in air | "8.5 - 13" | `fx-ccr S1.5` |
| | "between 10 and 14 mV (for Analytical Industries Inc. sensors)" | `o2ptima-cm S1.4` |
| | 8.0 to 12.9, in the page's script | `revo-web S1.1`, `S1.2` |
| Sensor mV in oxygen | "between 50 and 62 mV (for Analytical Industries Inc. sensors)" | `o2ptima-cm S1.15` |
| | "should be +/- 2mV of expected values above" | `fx-ccr S1.5` |
| PO2 in oxygen | "should be +/- 0.05 of expected values above" | `fx-ccr S1.5` |
| PO2, other | "should hold .18/.19" (negative check on air) | `sidewinder S1.11` |
| | "Flush dil : PPO2 0.21 – 0.22 ?" | `revo-v04 S2.14` |
| | "PPO2 > 0.7" | `revo-v04 S3.13` |
| PO2, unit not printed | "Check that cells maintain above 1.00" (positive check). Arnaud: it is a PO2 in bar. | `sidewinder S1.13` |
| Battery | "(>1.25V)" | `sidewinder S1.2` |
| | "Ext. … V (min 7.6V)", "Int. … V (min depends on type of battery used)" | `o2ptima-cm S1.5` |
| | "EXT Voltage > 6.5V" | `revo-v04 S1.6` |
| | "(>1.25V/3.30V, >6.5V**)" | `revo-v04 S2.7` |
| | "EXT > 6.5V, INT > 1.4V or 3.4V on SAFT" | `revo-web S1.3` |
| | "Check EXT battery > 6.5V" | `revo-web S2.7` |
| | "B1 & B2: If less than 3.9v (~62%), change/recharge before continuing" | `fx-ccr S1.11` |
| | "Yellow- battery must be be changed/charged. Red- battery must be changed/charged immediately." | `fx-ccr S1.11` |
| | ">2.6v" | `symbios-cm S1.9` |
| Sensor age | "youngest sensor is < 7 months old?" | `revo-v04 S1.7`, `revo-web S1.4` |
| Intermediate pressure | diluent "9.0 to 10.0 bar", oxygen "7.0 – 7.5 bar" | `jj-ccr S1.9` |
| | "Recent IP check (~7 bar)" | `symbios-cm S1.3` |
| Cylinder pressure | 50 to 300, in the page's script | `revo-web S1.13` |
| Oxygen content | 94 to 100, in the page's script | `revo-web S1.12` |
| Depth | "within the first 6 metres of descending" | `jj-ccr S3.1` |

What the table shows:

- **The same quantity has a different limit in each document.** The lower limit for a sensor in air is 8.0, 8.5 or 10 mV depending on the source. This supports the rule already in REQUIREMENTS.md that the checklist's own range wins.
- **A limit can depend on the hardware.** O2ptima ties its mV ranges to one sensor manufacturer and its internal battery limit to "the type of battery used". rEvo prints two voltages separated by a slash.
- **The two rEvo sources print different battery voltages.** The PDF prints "Batteries rEvodreams / shearwater (>1.25V/3.30V, >6.5V**)" and does not say which voltage belongs to which battery. The web page prints "EXT > 6.5V, INT > 1.4V or 3.4V on SAFT". Whether ">1.25V/3.30V" and "INT > 1.4V or 3.4V" are about the same battery is not printed (see question 3).
- **A limit is not always a simple range.** FX CCR prints a tolerance around a calculated value (±2 mV, ±0.05). `fx-ccr S1.11` prints colours (yellow, red) instead of numbers.
- **Some limits are approximate or unexplained.** "~7 bar" (`symbios-cm S1.3`), "SP 0.5" (`symbios-cm S4.5`), "above 1.00" with no unit (`sidewinder S1.13`).

## Calculations printed on the forms

Two templates ask the diver to calculate.

**Sidewinder, "Linearity Worksheet".** A table of three unlabelled rows and four columns: "MV", "/ .21", "Actual", "%". The form prints no formula. `S1.1` says to fill columns 1 and 2 when the computer is turned on, and `S1.12` to fill columns 3 and 4 after the oxygen flush. The meaning of the columns is the one Arnaud gave, recorded in REQUIREMENTS.md.

**FX CCR, tables "mV" and "PO2" (`S1.5`).** Both have one column per sensor (S1, S2, S3).

| Row | Table "mV" | Table "PO2" |
|---|---|---|
| Expected in air | pre-printed "8.5 - 13" | no such row |
| Measured in air | written | written |
| Expected in O2 | "divide measured air values ⬆ by .21" | "divide measured values ⬆ by .21" |
| Measured in O2 | written; "should be +/- 2mV of expected values above" | written; "should be +/- 0.05 of expected values above" |
| Measured in O2, after calibration | no such row | written; "(after calibration if needed)" |

A footnote adds: "tables above assume use of 100% oxygen, math will need to be adjusted for less than 100% (eg: 93%)". The form does not print the adjusted calculation.

How the two compare:

- **The first calculation is the same.** Both divide the reading in air by .21.
- **The pass rule is different.** The Sidewinder worksheet ends with a ratio in percent. FX CCR ends with an absolute tolerance: ±2 mV, or ±0.05 on PO2.
- **FX CCR applies it twice,** to millivolts and to PO2, and keeps a row for the PO2 after calibration.
- **FX CCR ties it to the oxygen purity.**

One more place records two readings to compare: `fx-ccr S1.10` has "Start-" and "End-" blanks for the diluent and oxygen pressures of a 30 second leak test. No acceptable loss is printed.

O2ptima records the millivolts in air (`S1.4`) and in oxygen (`S1.15`) for the same three sensors, which are the inputs of the same calculation, but does not ask for it.

## Durations printed on the forms

| Template | Durations |
|---|---|
| FX CCR | negative test "1 minute min" (`S1.7`); positive test "1 minute min" (`S1.8`); leak test "30 seconds min" (`S1.10`); pre-breathe "5 minutes" (`S1.13`) |
| JJ-CCR | "wait a few minutes" (`S1.13`); "2-3 minutes" (`S1.21`); "at least 2-3 minutes" (`S2.8`). No duration for the negative test (`S1.15`). |
| O2ptima CM | negative test "a minimum of 30 seconds" (`S1.24`); positive test "a minimum of 2 minutes" (`S1.25`); "5 minute pre-breath" (`S1.28`) |
| O2ptima (survival and preflight) | none, and no limit either |
| rEvo (PDF v0.4) | "fire solenoid 10 seconds" (`S1.6`); "Pre-breath 5 min [or RCT>0:45 ?]**" (`S3.15`) |
| rEvo (web page) | "Overpressure test 1 min" (`S3.5`); "Start negative test for about 5 minutes" (`S3.10`) |
| Sidewinder | none |
| Symbios CM | "hold CCR button for 7 seconds" (`S1.10`); "SP 0.5 stability check for 4 mins" (`S4.5`) |

- **Most durations are minimums** ("min", "minimum", "at least").
- **The same test has a different duration in each document.** The negative test lasts 30 seconds, 1 minute or about 5 minutes depending on the source.
- **One step has an alternative end condition:** the rEvo pre-breathe ends after 5 minutes or when RCT is over 0:45.
- **A test can span other steps.** On the rEvo, the negative test starts at `revo-v04 S2.16` and is checked at `S2.22`, six steps later. A timer for it has to keep running while the diver ticks other steps.

## Oxygen sensors

- **Three sensors** in FX CCR (S1, S2, S3), O2ptima (1, 2, 3), rEvo v0.4 (cell1, cell2, cell 3), Sidewinder (three rows) and Symbios (Sensor 1, 2, 3).
- **Five on the rEvo web page,** in two groups: "Check millivolts in air in Controller:" (Cell 1 to 3) and "Check millivolts in Backup SW/rEvo Dreams:" (Cell 4 and 5). The cells are grouped by the device that reads them.
- **Symbios prints the type of each sensor:** "Sensor 1 (Galvanic)", "Sensor 2 (Galvanic)", "Sensor 3 (GF or Galvanic)". It also gives the "GF O₂ Sensor" its own battery cell (`S1.9`).
- **JJ-CCR names no individual sensor.** It only says to calibrate them "with the controller and then with the HUD" (`S1.19`).

## Optional and conditional content

- **Hardware-dependent steps.** The rEvo PDF marks them with `**` and square brackets: `revo-v04 S1.11`, `S2.2`, `S2.3`, `S2.7`, `S3.10`, `S3.15`. In `S2.2`, `S3.10` and `S3.15` only part of the step is in brackets.
- **Steps that apply only in some cases,** written with "if":
  - `o2ptima-cm S1.1` "If not completed before storage", `S1.2` "if needed", `S1.9` "If using EAC".
  - `symbios-cm S3.3` "(if transported since assembly)".
  - `fx-ccr S1.4` "Re-pack scrubber if needed", `S1.5` "If needed, perform cal according to manual".
  - `revo-web S1.6` "Remove water from counterlungs if needed", `S1.24` "Install drysuit bottle if used".
- **Blocks at the end of a checklist for the diver who is not diving now.** Arnaud has confirmed that these are notes: it is very common to prepare the rebreather the night before the dive.
  - `fx-ccr`, after step 13: "If Diving Immediately: Continue with “Pre-Dive Checks”" and "If NOT Diving Immediately: Close O2 + diluent cylinder valves, drain hoses, turn off electronics, and secure unit".
  - `symbios-cm S2.36`, at the end of the assembly checklist: "If not diving now:" followed by four numbered shutdown steps.
- **Choices.** `o2ptima-cm S1.8` asks for one of "EAC" or "Sorb" and one of "New" or "Used".

## Where the documents go beyond REQUIREMENTS.md

Each point is something printed that the current requirements do not cover, or cover differently.

1. **Calculations.** REQUIREMENTS.md said the linearity worksheet was the only calculation in `input_data`. FX CCR adds two tables with a different pass rule, a PO2 version, an "after calibration" row and a note on oxygen purity. That sentence has been corrected. **Decided:** one field type for both if possible, otherwise two.
2. **Sub-steps.** The field model has a label, a question and an answer. FX CCR needs a step with lettered sub-steps under it, where only the step is ticked. **Decided:** sub-steps are shown under their step.
3. **"If not diving now" blocks.** REQUIREMENTS.md has "completed" and "Aborted / Do not dive". FX CCR and Symbios print a third case: the unit is ready, the diver is not diving now, and it is shut down and stored. **Decided:** these blocks are notes, not a third way to end a checklist.
4. **Steps at or after entry.** JJ-CCR section 9.3 is after entering the water, and the FX CCR pre-jump drill continues after "Enter when ready".
5. **Header fields.** O2ptima prints "Dive Location" and "Dive Buddy". REQUIREMENTS.md pre-fills name, date and time. No form prints a time.
6. **Limits that depend on hardware.** A battery limit that depends on the battery type, mV ranges for one sensor brand.
7. **Limits that are not a range.** A tolerance around a calculated value; a colour.
8. **Sensors grouped by reading device.** The five rEvo cells are split between the controller and the backup. REQUIREMENTS.md describes the number and type of cells, not which device reads them.
9. **Values that the paper does not ask for.** JJ-CCR prints limits with no blank, like the Sidewinder battery voltage that already gets a field. The same choice arises for each printed limit that has no blank. **Decided:** the pre-configured checklist adds a field to record the value.
10. **Manufacture date.** Symbios records the manufacture date of each sensor. REQUIREMENTS.md uses the installation date for the age rule.
11. **Source and version of a template.** FX CCR prints its version and tells the diver to check a website for the latest one. The Symbios page prints no version. A pre-configured checklist needs to say which document and version it was made from.
12. **Checklists that refer to each other.** The O2ptima assembly form and the last step of the O2ptima "Survival Checklist" both send the diver to the "Preflight Checklist"; FX CCR sends the diver to its "Pre-Dive Checks". REQUIREMENTS.md has several checklists per model but nothing that links one to the next.
13. **Reminders that are not steps.** "ALWAYS KNOW YOUR PO2" is printed at the end of both the O2ptima preflight page and the FX CCR pre-jump drill. **Decided:** the application shows "Always perform a bubble check" and "Always know your PO2" when a checklist is validated, for every CCR.

## Terms to source in step 3

The documents use these without explaining them. REQUIREMENTS.md already defines GF, RCT, ".18/.19" and the `**` marks. The complete list for each template is at the end of its transcription. Arnaud has defined every term of the Sidewinder checklist in [sidewinder.md](templates/sidewinder.md); several of them (DSV, loop, counterlung, flush, negative and positive check, mushroom valve check) are used by the other checklists too.

- **Abbreviations:** ADV, BCD, BO, BOV, CC, CC+, CMCL, CMF, DSV, EAC, HUD, IP, MAV, NERD, OC, OPV, rMS, SAFT, SP.
- **Named tests and drills:** negative and positive check (or pressure test), overpressure test, stereo check, bubble check, leak down check, leak test, linearity, calibration, pre-breathe, pre-jump drill, S-Drill, stability check.

## Questions for Arnaud

Smaller points about a single template are at the end of each transcription file. Those lists were written from the document alone, so they also contain points that REQUIREMENTS.md already answers (the columns of the linearity worksheet, the Sidewinder battery field, the `**` marks).

### Answered

These are recorded in REQUIREMENTS.md.

- **Should the linearity worksheet type also cover the FX CCR tables?** If it is possible to have both in the same field type, yes. Otherwise two field types.
- **Are the "If not diving now" blocks steps, a third way to end a checklist, or a note?** A note. It is very common to prepare the rebreather the night before the dive, particularly for an early dive.
- **Are sub-steps shown under their step, or steps of their own?** Shown under their step.
- **When a form prints a limit but no blank, should the pre-configured checklist add a field to record the value?** Yes.
- **Can the O2ptima "Preflight Checklist" be provided?** Yes, it is now in `input_data` and transcribed in [o2ptima-preflight.md](templates/o2ptima-preflight.md).
- **Are "Survival Checklist" and "Preflight Checklist" two more checklists of the O2ptima CM?** Yes. The real checklist is the assembly one. The pre-flight is just the final check before entering the water, and it might be of limited use in the application.
- **Are "ALWAYS PERFORM BUBBLE CHECK" and "ALWAYS KNOW YOUR PO2" reminders or steps?** Reminders. The application shows both lines when a checklist is validated, for every CCR.
- **Do Survival and Preflight ship as pre-configured checklists?** Yes, both, for the O2ptima CM.
- **What is the unit of "above 1.00" in `sidewinder S1.13`?** Bar. PO2 is always in bar, even for people using imperial units.
- **Sidewinder questions.** Arnaud answered the questions of [sidewinder.md](templates/sidewinder.md) in that file, under "Answers from Arnaud": the worksheet columns are referred to by number (1 = "MV", 2 = "/.21", 3 = "Actual", 4 = "%"), the three rows are the three O2 cells, the battery box must be ticked and recording the voltage is optional, and "v4" is the Protec versioning.

### Open

**Calculations and limits**

1. FX CCR says the calculation must be adjusted when the oxygen is less than 100% (for example 93%). Should the application ask for the oxygen purity and adjust, and with which calculation? The form does not print it.
2. `fx-ccr S1.10` records start and end pressures for a 30 second leak test, with no unit and no acceptable loss. Which unit, and is there a limit?
3. The rEvo PDF prints "Batteries rEvodreams / shearwater (>1.25V/3.30V, >6.5V**)" and the web page prints "EXT > 6.5V, INT > 1.4V or 3.4V on SAFT". Which battery does each voltage belong to, are ">1.25V/3.30V" and "INT > 1.4V or 3.4V" the same battery, and which values go in the rEvo checklists?

**Structure**

4. Steps at or after entering the water (JJ-CCR 9.3, the lines of the FX CCR pre-jump drill from "Enter when ready"): are they in the application, shown as a reminder, or left out?
5. The Symbios "Onsite" and "Pre-Dive" checklists and the whole JJ-CCR and rEvo PDF have no tick box. Should every step become a tick in the application?
6. Is each titled checklist of a document a separate checklist in the application (four for Symbios, three for JJ-CCR, two on the O2ptima survival and preflight page), in line with the decision to have several checklists per model?
7. Should the application keep the forms' own wording exactly, including spelling mistakes ("coloumn", "solonoid", "PP02")?

**Fields**

8. O2ptima prints "Dive Location" and "Dive Buddy". Are they fields of that checklist only, or common fields that any checklist can have?
9. `o2ptima-cm S1.8`: are "EAC / Sorb" and "New / Used" choices to mark, and does "( … min)" mean time already used?
10. Symbios asks for the manufacture date of each sensor. Does the application record a manufacture date as well as the installation date?
11. In the Symbios battery table, the "GF O₂ Sensor" cell has ">2.6v" pre-printed. Does the diver write the voltage there, or only confirm it is above 2.6?
12. The rEvo web page splits five cells between the controller and the backup. Does a cell need to record which device reads it?

**Sources**

13. Is "O2ptima CMCL" (the printed title of the assembly form) the same unit as the O2ptima CM, and is the JJ-CCR checklist complete with sections 9.1 to 9.3 (the PDF is pages 104 and 105 of a manual)?
14. Which title and version should the Symbios checklist carry? The page prints neither; the file name says v1.2 and the PDF properties say "RB Checklist 3.0".
