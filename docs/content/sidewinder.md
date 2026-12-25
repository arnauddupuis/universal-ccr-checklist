# Content sheet: Sidewinder

- Sheet: unit
- Format: 3
- Last numbers: L1 S1 R51 V20 Q49 O0 B1 W1 C4 M10 N8
- Removed: Q33, Q35, V13, N1, N2, V4, R39, R43, R12, V6, V7

## Sources

### Source PROTEC
- Document: "Protec Sidewinder Checklist (Adapted from Edd Sorenson)"
  - Origin: PRINTED PROTEC other "Protec Sidewinder Checklist (Adapted from Edd Sorenson)"
- Revision: none printed
- File: input_data/checklists_templates/Sidewinder Checklist v4.pdf
- Transcription: docs/step-1/templates/sidewinder.md
- Arnaud:

### Source KISS
- Document: "Predive Checklist, ORCA SPIRIT ‐ SPIRIT LTE ‐ SPIRIT SIDEWINDER MANUAL"
  - Origin: PRINTED KISS other "Predive Checklist"
  - Origin: MANUAL M5
  - Origin: ANSWER Q1
  - Origin: PROPOSED
- Revision: "MSL 72.161 Jetsam/Orca Spirit manual R.5"
  - Origin: PRINTED KISS other "MSL 72.161 Jetsam/Orca Spirit manual R.5"
- Address: https://www.kissrebreathers.com/_files/ugd/813ebd_201f8e67b65d4ed59bc9d910ecf28a0b.pdf
- SHA-256: f9688b000549637f8033f3def4219fce0762538802ba2c619b91efa56317264f
- Transcription: docs/step-5/research/sidewinder/kiss-predive-checklist.md
- Arnaud:

### Quote M1
- From: KISS
- Page: PDF page 24
- Text: "(Longer is not necessary and will damage the diaphragm.)"
- Evidence: claims sidewinder

### Quote M2
- From: KISS
- Page: PDF page 24
- Text: "60 seconds is adequate"
- Evidence: claims sidewinder

### Quote M3
- From: KISS
- Page: PDF page 65, Sidewinder addendum, list "Not included with this kit:"
- Text: "3, K‐22D sensors"
- Evidence: claims sidewinder

### Quote M4
- From: KISS
- Page: PDF page 67, Sidewinder addendum, "COUNTERLUNG:"
- Text: "a single counterlung which is approximately 10 litres."
- Evidence: claims sidewinder

### Quote M5
- From: KISS
- Page: PDF page 1, cover
- Text: "ORCA SPIRIT ‐ SPIRIT LTE ‐ SPIRIT SIDEWINDER MANUAL"
- Evidence: claims sidewinder

### Quote M6
- From: KISS
- Page: PDF page 27
- Text: "safe to dive if the millivolt reading is between 9 and 13, AND they can be calibrated in both air and oxygen."
- Evidence: claims sidewinder

### Quote M7
- From: KISS
- Page: PDF page 33, "Shearwater Computers"
- Text: "Good sensors should be in the range of 35‐ 60 mV at sea level in 100% oxygen."
- Evidence: claims sidewinder

### Quote M8
- From: KISS
- Page: PDF page 27, warning
- Text: "If even just one of these 3 items doesn't comply, DO NOT DIVE!!!!"
- Evidence: claims sidewinder

### Quote M9
- From: KISS
- Page: PDF page 24
- Text: "The oxygen tank valve and mouthpiece should be closed during these tests."
- Evidence: claims sidewinder

### Quote M10
- From: KISS
- Page: PDF page 68, Sidewinder addendum, "DSV—MOUTHPIECE:"
- Text: "The mouthpiece on this system is a Dive Surface Valve (DSV) and does not include a bailout system as other rebreather mouthpieces do."
- Evidence: claims sidewinder

## Model
- Id: sidewinder
- Name: "Sidewinder"
  - Origin: REQ "The application ships with checklists for the FX CCR, JJ, O2ptima CM, rEvo, Sidewinder and Symbios CM."
- Cells allowed: 3
  - Origin: ANSWER PROTEC "the 3 rows are for the 3 O2 cells (one row per cell)."
  - Origin: MANUAL M3
- Cells by default: 3
  - Origin: ANSWER PROTEC "the 3 rows are for the 3 O2 cells (one row per cell)."
  - Origin: MANUAL M3
- Arnaud:

### Battery B1
- Name: "Computer battery"
  - Origin: PROPOSED
  - Origin: REQ "The Sidewinder checklist gets a real field for the computer battery voltage (for statistics purposes). Ticking the box is mandatory and recording the measured voltage is optional."
- Arnaud:

## Worksheet W1
- Title: "Linearity Worksheet"
  - Origin: PRINTED PROTEC table "Linearity Worksheet"
- Definition: WD1
- Shows: TX10, TX11
- Arnaud:

### Column C1
- Label: "MV"
  - Origin: PRINTED PROTEC table "Linearity Worksheet"
- Part: WP1
  - Origin: ANSWER PROTEC "yes column are labelled but referred at as number: 1 = "MV", 2 = "/.21", 3 = "Actual" and 4 = "%""
  - Origin: ANSWER PROTEC "Column 1 and 3 are milliVolts read on the dive computer."
  - Origin: REQ "Note the millivolts of the O2 sensor in the air."
- Limit: critical when above 13 mV
  - Origin: MANUAL M6
  - Origin: ANSWER Q31
  - Origin: MANUAL M8
  - Origin: REQ "A reading above 13 mV in air is a critical warning (red): the manual says "DO NOT DIVE" outside that range."
  - Origin: ANSWER Q45
  - Origin: ANSWER Q46
  - Origin: REQ "A reading of exactly 13 mV or exactly 60 mV raises nothing."
- Arnaud:

### Column C2
- Label: "/ .21"
  - Origin: PRINTED PROTEC table "Linearity Worksheet"
- Part: WP2
  - Origin: ANSWER PROTEC "yes column are labelled but referred at as number: 1 = "MV", 2 = "/.21", 3 = "Actual" and 4 = "%""
  - Origin: ANSWER PROTEC "Column 1 / 0.21 (result goes in column 2)"
- Arnaud:

### Column C3
- Label: "Actual"
  - Origin: PRINTED PROTEC table "Linearity Worksheet"
- Part: WP3
  - Origin: ANSWER PROTEC "yes column are labelled but referred at as number: 1 = "MV", 2 = "/.21", 3 = "Actual" and 4 = "%""
  - Origin: ANSWER PROTEC "Column 1 and 3 are milliVolts read on the dive computer."
  - Origin: REQ "When doing the O2 flush, note the millivolts."
- Limit: warning when above 60 mV
  - Origin: MANUAL M7
  - Origin: ANSWER Q31
  - Origin: ANSWER Q46
  - Origin: REQ "A reading above 60 mV in oxygen is a warning (orange)."
  - Origin: REQ "A reading of exactly 13 mV or exactly 60 mV raises nothing."
- Arnaud:

### Column C4
- Label: "%"
  - Origin: PRINTED PROTEC table "Linearity Worksheet"
- Part: WP4
  - Origin: ANSWER PROTEC "yes column are labelled but referred at as number: 1 = "MV", 2 = "/.21", 3 = "Actual" and 4 = "%""
  - Origin: ANSWER PROTEC "Column 3 / Column 2 (result goes in column 4)"
- Arnaud:

## List L1
- Title: "Predive Checklist"
  - Origin: PRINTED KISS other "Predive Checklist"
  - Origin: ANSWER Q2
- Kind: checklist
- Version: 1
- Made from: PROTEC, KISS
- Questions: Q30, Q40
- Arnaud:

#### R1
- Kind: header
- Text: "Diver:"
- Source: as printed, PROTEC header "Diver:"
- Source: merged, KISS header "NAME:"
- Why: the KISS header field "NAME:" is the same field: one field with the Protec words
  - Origin: ANSWER Q4
  - Origin: REQ "The style is that of Protec, and when both documents have the same step the Protec words are kept."
- Field: diver
- Arnaud:

#### R2
- Kind: header
- Text: "Date:"
- Source: as printed, PROTEC header "Date:"
- Source: merged, KISS header "DATE:"
- Why: the KISS header field "DATE:" is the same field: one field with the Protec words
  - Origin: ANSWER Q4
  - Origin: REQ "The style is that of Protec, and when both documents have the same step the Protec words are kept."
- Field: date
- Arnaud:

#### R3
- Kind: header
- Text: "Dive Location:"
- Source: changed, KISS header "DIVE LOCATION:"
- Why: capitals only at the start of each word, as the Protec header fields "Diver:" and "Date:"
  - Origin: REQ "The style is that of Protec, and when both documents have the same step the Protec words are kept."
  - Origin: ANSWER A27 a
  - Origin: REQ ""Dive Location" and "Dive Buddy" are optional fields that any checklist can have."
  - Origin: PROPOSED
- Field: location
- Arnaud:

#### R4
- Kind: header
- Text: "Planned Depth:"
- Source: changed, KISS header "PLANNED DEPTH:"
- Why: capitals only at the start of each word, as the Protec header fields "Diver:" and "Date:"
  - Origin: REQ "The style is that of Protec, and when both documents have the same step the Protec words are kept."
  - Origin: ANSWER A27 a
  - Origin: PROPOSED
- Field: other
- Value V1: number, m or ft, optional
  - Origin: PRINTED KISS header "PLANNED DEPTH:"
  - Origin: REQ "the Imperial setting only changes depths to feet and weights to pounds (lb)."
  - Origin: ANSWER Q9
  - Origin: ANSWER Q10
  - Origin: ANSWER Q41
- Questions: Q6
- Arnaud:

#### R5
- Kind: header
- Text: "Planned Set Point:"
- Source: changed, KISS header "PLANNED SET POINT:"
- Why: capitals only at the start of each word, as the Protec header fields "Diver:" and "Date:"
  - Origin: REQ "The style is that of Protec, and when both documents have the same step the Protec words are kept."
  - Origin: ANSWER A27 a
  - Origin: PROPOSED
- Field: other
- Value V2: number, bar, optional
  - Origin: PRINTED KISS header "PLANNED SET POINT:"
  - Origin: ANSWER Q7
  - Origin: ANSWER Q10
- Arnaud:

#### R6
- Kind: header
- Text: "Today’s Dive Number:"
- Source: changed, KISS header "TODAY’S DIVE NUMBER:"
- Why: capitals only at the start of each word, as the Protec header fields "Diver:" and "Date:"
  - Origin: REQ "The style is that of Protec, and when both documents have the same step the Protec words are kept."
  - Origin: ANSWER A27 a
  - Origin: PROPOSED
- Field: other
- Value V3: number, none, optional
  - Origin: PRINTED KISS header "TODAY’S DIVE NUMBER:"
  - Origin: ANSWER Q8
  - Origin: ANSWER Q10
- Questions: Q8
- Arnaud:

#### R7
- Kind: header
- Text: "Dive Buddy:"
- Source: new
- Why: no form prints it; REQUIREMENTS.md lets any checklist have it, and it is added to this checklist
  - Origin: REQ ""Dive Location" and "Dive Buddy" are optional fields that any checklist can have."
  - Origin: ANSWER Q5
  - Origin: PROPOSED
- Field: buddy
- Questions: Q5
- Arnaud:

### Section S1
- Title: none
- Questions: Q3
- Arnaud:

#### R8
- Kind: step
- Text: "Check that diluent/bailout system is in perfect working order"
- Source: changed, KISS S1.1
- Printed: KISS S1.1 "I have checked my diluent/bailout system and it is in perfect working order."
- Why: Protec style: an instruction, not a statement in the first person. No final full stop.
  - Origin: REQ "The style is that of Protec, and when both documents have the same step the Protec words are kept."
  - Origin: ANSWER A27 a
  - Origin: PROPOSED
- Step: mandatory
- Value: none
- Limit: none
- Duration: none
- Hardware: always
- Arnaud:

#### R9
- Kind: step
- Text: "Check that bailout system is appropriate for the planned dive depth of {V1}"
- Source: changed, KISS S1.2
- Printed: KISS S1.2 "My bailout system is appropriate for the dive depth I am planning of, ________feet/meter."
- Why: Protec style: an instruction, not a statement in the first person. "the dive depth I am planning of," becomes "the planned dive depth of", without the comma. The printed units "feet/meter" are not in the text: only the unit used is shown, and the depth follows the Metric/Imperial setting. The blank is the planned depth of the header (R4): one value, typed once, shown here. No final full stop.
  - Origin: REQ "The style is that of Protec, and when both documents have the same step the Protec words are kept."
  - Origin: ANSWER A27 a
  - Origin: ANSWER Q9
  - Origin: REQ "the Imperial setting only changes depths to feet and weights to pounds (lb)."
  - Origin: ANSWER Q6
  - Origin: PROPOSED
- Step: mandatory
- Value: none
  - Origin: ANSWER Q6
- Limit: none
- Duration: none
- Hardware: always
- Questions: Q6, Q41
- Arnaud:

#### R10
- Kind: step
- Text: "Check age of sensors"
- Source: changed, KISS S1.3
- Printed: KISS S1.3 "My sensors are ________ months old."
- Why: Protec style: an instruction, not a statement in the first person. The diver types no age: the application shows the age of each cell from its installation date, in a field under the sentence, so the sentence holds no blank and "months old" is not in it. No final full stop.
  - Origin: REQ "The style is that of Protec, and when both documents have the same step the Protec words are kept."
  - Origin: ANSWER A27 a
  - Origin: ANSWER Q11
  - Origin: PROPOSED
- Step: mandatory
- Value V5: cell age from installation, months, filled by the application, per cell
  - Origin: PRINTED KISS S1.3 "months old."
  - Origin: ANSWER Q11
- Label V5: none
- Limit V5: none
- Duration: none
- Hardware: always
- Questions: Q11
- Arnaud:

#### R11
- Kind: step
- Text: "Turn on computer, note millivolts and fill in column 1 of Linearity Worksheet"
- Source: changed, PROTEC S1.1
- Printed: PROTEC S1.1 "Turn on computer, note millivolts and fill in coloumn 1 and 2 of Linearity Worksheet"
- Source: merged, KISS S1.4
- Printed: KISS S1.4 "The millivolt readings on my sensors is: _____; _____; _____."
- Source: merged, KISS S2.5
- Printed: KISS S2.5 "I have turned my displays on."
- Why: spelling of "coloumn". The words "and 2" are left out: column 2 ("/ .21") is computed by the application, and the text no longer asks the diver to fill it; proposed words, Q48. The KISS item on the millivolt readings is the same step: one row with the Protec words, at this place. The KISS item "I have turned my displays on." is the same step as "Turn on computer": it is not a row of its own.
  - Origin: REQ "the spelling mistakes of the paper forms are corrected."
  - Origin: ANSWER GENERAL F22
  - Origin: PROPOSED
  - Origin: ANSWER Q12
  - Origin: ANSWER Q25
  - Origin: REQ "The style is that of Protec, and when both documents have the same step the Protec words are kept."
- Step: mandatory
- Value: none
- Limit: none
- Duration: none
- Hardware: always
- Fills: W1 C1, C2
- Questions: Q31, Q48
- Arnaud:

#### R50
- Kind: note
- Parent: R11
- Text: "Range of the KISS manual in air: 9 to 13 mV"
- Source: new
- Why: the range of the KISS manual for the millivolts in air (M6, "between 9 and 13"), shown with the step where they are noted. New words: the sentence of the manual is cut before its subject, so it would start in lower case, and it adds the calibration in both gases, which is not the range. No final full stop.
  - Origin: ANSWER Q31
  - Origin: MANUAL M6
  - Origin: REQ "A sentence always starts with a capital letter, in the whole application."
  - Origin: REQ "The millivolt steps of the Sidewinder show the ranges of the KISS manual: 9 to 13 mV in air, 35 to 60 mV in oxygen."
  - Origin: PROPOSED
- Arnaud:

#### R13
- Kind: step
- Text: "Analyse O2 cylinder: {V8}% O2"
- Source: changed, KISS S1.6
- Printed: KISS S1.6 "I have analysed my O2 cylinder and it has ________% O2"
- Why: Protec style: an instruction, not a statement in the first person. "and it has" becomes a colon before the blank.
  - Origin: REQ "The style is that of Protec, and when both documents have the same step the Protec words are kept."
  - Origin: ANSWER A27 a
  - Origin: PROPOSED
- Step: mandatory
- Value V8: number, %, required
  - Origin: PRINTED KISS S1.6 "% O2"
  - Origin: ANSWER Q10
- Label V8: none
- Limit V8: none
- Duration: none
- Hardware: always
- Arnaud:

#### R14
- Kind: step
- Text: "Note diluent in main diluent/bailout cylinder: {V9}. Analyse it and confirm what percentage of O2/Helium/Nitrogen it contains"
- Source: changed, KISS S1.7
- Printed: KISS S1.7 "I am diving with _______________ diluent in my main diluent/bailout cylinder. I have analysed it and have confirmed what percentage of O2/Helium/Nitrogen it contains."
- Why: Protec style: an instruction, not a statement in the first person. "I am diving with ___ diluent in my main diluent/bailout cylinder." becomes "Note diluent in main diluent/bailout cylinder: ___." No final full stop.
  - Origin: REQ "The style is that of Protec, and when both documents have the same step the Protec words are kept."
  - Origin: ANSWER A27 a
  - Origin: PROPOSED
- Step: mandatory
- Value V9: text, none, required
  - Origin: PRINTED KISS S1.7 "diluent in my main diluent/bailout cylinder."
  - Origin: ANSWER Q10
- Label V9: none
- Limit V9: none
- Duration: none
- Hardware: always
- Questions: Q14
- Arnaud:

#### R15
- Kind: step
- Text: "Note mix in secondary bailout cylinder: {V10}. Analyse it and confirm what percentage of O2/Helium/Nitrogen it contains"
- Source: changed, KISS S1.8
- Printed: KISS S1.8 "I am diving with _______________ mix in my secondary bailout cylinder. I have analysed it and have confirmed what percentage of O2/Helium/Nitrogen it contains."
- Why: Protec style: an instruction, not a statement in the first person. "I am diving with ___ mix in my secondary bailout cylinder." becomes "Note mix in secondary bailout cylinder: ___." No final full stop.
  - Origin: REQ "The style is that of Protec, and when both documents have the same step the Protec words are kept."
  - Origin: ANSWER A27 a
  - Origin: PROPOSED
- Step: optional
  - Origin: ANSWER Q14
- Value V10: text, none, required
  - Origin: PRINTED KISS S1.8 "mix in my secondary bailout cylinder."
  - Origin: ANSWER Q10
- Label V10: none
- Limit V10: none
- Duration: none
- Hardware: always
- Arnaud:

#### R16
- Kind: step
- Text: "Note mix in third bailout cylinder: {V11}. Analyse it and confirm what percentage of O2/Helium/Nitrogen it contains"
- Source: changed, KISS S1.9
- Printed: KISS S1.9 "I am diving with _______________ mix in my third bailout cylinder. I have analysed it and have confirmed what percentage of O2/Helium/Nitrogen it contains."
- Why: Protec style: an instruction, not a statement in the first person. "I am diving with ___ mix in my third bailout cylinder." becomes "Note mix in third bailout cylinder: ___." No final full stop.
  - Origin: REQ "The style is that of Protec, and when both documents have the same step the Protec words are kept."
  - Origin: ANSWER A27 a
  - Origin: PROPOSED
- Step: optional
  - Origin: ANSWER Q14
- Value V11: text, none, optional
  - Origin: PRINTED KISS S1.9 "mix in my third bailout cylinder."
  - Origin: ANSWER Q10
- Label V11: none
- Limit V11: none
- Duration: none
- Hardware: always
- Arnaud:

#### R17
- Kind: step
- Text: "If using more cylinders, also write down the mixture, analyse them and confirm what percentage of O2/Helium/Nitrogen they contain"
- Source: changed, KISS S1.10
- Printed: KISS S1.10 "If I am using more cylinders I will also write down the mixture and ensure that I have analysed them and have confirmed what percentage of O2/Helium/Nitrogen they contain."
- Why: Protec style: an instruction, not a statement in the first person. "I will" becomes a comma and "and ensure that I have analysed them" becomes ", analyse them". No final full stop.
  - Origin: REQ "The style is that of Protec, and when both documents have the same step the Protec words are kept."
  - Origin: ANSWER A27 a
  - Origin: PROPOSED
- Step: optional
  - Origin: ANSWER Q14
- Value V20: text, none, required
  - Origin: ANSWER Q14
  - Origin: ANSWER Q43
- Label V20: "Mixtures"
  - Origin: ANSWER Q14
  - Origin: PROPOSED
- Limit V20: none
- Duration: none
- Hardware: always
- Arnaud:

#### R18
- Kind: step
- Text: "Check that absorbent has been used for {V12} hours"
- Source: changed, KISS S1.11 part "My absorbent has been used for ________ hours,"
- Why: Protec style: an instruction, not a statement in the first person. Only the hours used are kept; the hours left are not asked. No comma and no final full stop.
  - Origin: REQ "The style is that of Protec, and when both documents have the same step the Protec words are kept."
  - Origin: ANSWER A27 a
  - Origin: ANSWER Q15
  - Origin: PROPOSED
- Step: mandatory
- Value V12: number, h, optional
  - Origin: PRINTED KISS S1.11 "My absorbent has been used for"
  - Origin: REQ "in scope as an optional field (we usually have our scrubber time on our computer)."
- Label V12: none
- Limit V12: none
- Duration: none
- Hardware: always
- Questions: Q15
- Arnaud:

#### R19
- Kind: step
- Text: "Check that dive computer is in perfect working order"
- Source: changed, KISS S1.12
- Printed: KISS S1.12 "My dive computer is in perfect working order."
- Why: Protec style: an instruction, not a statement in the first person. No final full stop.
  - Origin: REQ "The style is that of Protec, and when both documents have the same step the Protec words are kept."
  - Origin: ANSWER A27 a
  - Origin: PROPOSED
- Step: mandatory
- Value: none
- Limit: none
- Duration: none
- Hardware: always
- Arnaud:

#### R20
- Kind: step
- Text: "Check voltage of computer battery (>1.25V)"
- Source: as printed, PROTEC S1.2
- Source: merged, KISS S1.13
- Printed: KISS S1.13 "The battery voltage on my computer is ________."
- Source: merged, KISS S1.5
- Printed: KISS S1.5 "My PPO2 display uses ________ batteries and they have ________ hours left on them."
- Why: the KISS item on the battery voltage is the same step: one row with the Protec words and the voltage field, at this place. The KISS item on the batteries of the PPO2 display is not a row of its own: the PPO2 display is the dive computer whose battery is on this row, the remark on its removed row calls it redundant with this row, and that row is removed. Its two blanks (the batteries, the hours left) get no value.
  - Origin: ANSWER Q16
  - Origin: REQ "The style is that of Protec, and when both documents have the same step the Protec words are kept."
  - Origin: ANSWER Q13
  - Origin: ANSWER R20 2026-12-06
  - Origin: ANSWER Q42
- Step: mandatory
- Value V14: battery B1, V, optional
  - Origin: REQ "The Sidewinder checklist gets a real field for the computer battery voltage (for statistics purposes). Ticking the box is mandatory and recording the measured voltage is optional."
- Label V14: none
- Printed limit: PROTEC S1.2 "(>1.25V)"
- Limit V14: warning when at or below 1.25 V
  - Origin: PRINTED PROTEC S1.2 "(>1.25V)"
  - Origin: REQ "a value outside a range printed by a checklist is a warning also for battery voltages, intermediate pressures and PO2."
  - Origin: ANSWER Q17
- Duration: none
- Hardware: always
- Questions: Q18
- History: 2026-12-06, row R12 removed and merged into this row (Q42), Arnaud: "That field is never going to be filled, it's useless. We should have a field to input the current voltage of the battery (like my manual addition on the Protec sheet). It's redundant with R20 (which is much better)"
- Arnaud:

#### R21
- Kind: step
- Text: "Check that you and your buddy have practiced bailout procedures and understand what to do in an emergency"
- Source: changed, KISS S1.14
- Printed: KISS S1.14 "My buddy and I have practiced bailout procedures and understand what to do in an emergency."
- Why: Protec style: an instruction, not a statement in the first person. "My buddy and I" becomes "you and your buddy". No final full stop.
  - Origin: REQ "The style is that of Protec, and when both documents have the same step the Protec words are kept."
  - Origin: ANSWER A27 a
  - Origin: PROPOSED
- Step: mandatory
- Value: none
- Limit: none
- Duration: none
- Hardware: always
- Arnaud:

#### R22
- Kind: step
- Text: "Note surface interval before this dive: {V15}"
- Source: changed, KISS S1.15
- Printed: KISS S1.15 "My surface interval before this dive is ________."
- Why: Protec style: an instruction, not a statement in the first person. A colon before the blank. No final full stop.
  - Origin: REQ "The style is that of Protec, and when both documents have the same step the Protec words are kept."
  - Origin: ANSWER A27 a
  - Origin: PROPOSED
- Step: optional
  - Origin: ANSWER Q44
- Value V15: hours and minutes, none, optional
  - Origin: ANSWER Q19
  - Origin: ANSWER Q10
- Label V15: none
- Limit V15: none
- Duration: none
- Hardware: always
- Questions: Q10
- Arnaud:

#### R23
- Kind: step
- Text: "Note CNS before this dive: {V16}"
- Source: changed, KISS S1.16
- Printed: KISS S1.16 "My CNS before this dive is ________."
- Why: Protec style: an instruction, not a statement in the first person. A colon before the blank. No final full stop.
  - Origin: REQ "The style is that of Protec, and when both documents have the same step the Protec words are kept."
  - Origin: ANSWER A27 a
  - Origin: PROPOSED
- Step: optional
  - Origin: ANSWER Q44
- Value V16: number, %, optional
  - Origin: PRINTED KISS S1.16 "My CNS before this dive is"
  - Origin: ANSWER Q19
  - Origin: ANSWER Q10
- Label V16: none
- Limit V16: none
- Duration: none
- Hardware: always
- Arnaud:

#### R24
- Kind: step
- Text: "Note weight used: {V17}"
- Source: changed, KISS S1.17
- Printed: KISS S1.17 "I am using ________ lb/kg of weight."
- Why: Protec style: an instruction, not a statement in the first person. "I am using ___ lb/kg of weight." becomes "Note weight used: ___". The printed units "lb/kg" are not in the text: only the unit used is shown, and the weight follows the Metric/Imperial setting. No final full stop.
  - Origin: REQ "The style is that of Protec, and when both documents have the same step the Protec words are kept."
  - Origin: ANSWER A27 a
  - Origin: ANSWER Q9
  - Origin: PROPOSED
- Step: mandatory
- Value V17: number, kg or lb, required
  - Origin: PRINTED KISS S1.17 "lb/kg of weight."
  - Origin: ANSWER Q9
  - Origin: REQ "the Imperial setting only changes depths to feet and weights to pounds (lb)."
  - Origin: ANSWER Q10
- Label V17: none
- Limit V17: none
- Duration: none
- Hardware: always
- Arnaud:

#### R25
- Kind: step
- Text: "Pack scrubber canisters, put screens in place"
- Source: as printed, PROTEC S1.3
- Step: mandatory
- Value: none
- Limit: none
- Duration: none
- Hardware: always
- Arnaud:

#### R26
- Kind: step
- Text: "Inspect and lube canister o-rings"
- Source: as printed, PROTEC S1.4
- Step: mandatory
- Value: none
- Limit: none
- Duration: none
- Hardware: always
- Arnaud:

#### R27
- Kind: step
- Text: "Install heads with proper tower alignments"
- Source: as printed, PROTEC S1.5
- Step: mandatory
- Value: none
- Limit: none
- Duration: none
- Hardware: always
- Arnaud:

#### R28
- Kind: step
- Text: "Inspect and lube counterlung o-rings, mount counterlung"
- Source: as printed, PROTEC S1.6
- Step: mandatory
- Value: none
- Limit: none
- Duration: none
- Hardware: always
- Arnaud:

#### R29
- Kind: step
- Text: "Attach towers, secure with plastic clip, attach top boltsnaps to harness"
- Source: as printed, PROTEC S1.7
- Step: mandatory
- Value: none
- Limit: none
- Duration: none
- Hardware: always
- Arnaud:

#### R33
- Kind: step
- Text: "Inspect mouthpiece, and perform mushroom valve check"
- Source: as printed, PROTEC S1.8
- Source: merged, KISS S2.1
- Printed: KISS S2.1 "I have ensured that the Valve Disks (mushroom valves) on the Valve Plates are flat and smooth. I have done a BOV/DSV positive and negative diaphragm test to ensure that they are sealing properly. I have also ensured that they have been installed correctly and the gas flow is going in the correct direction, left to right."
- Why: the KISS item on the valve disks is the same step: one row with the Protec words; the KISS words are not shown. The row is in the Protec assembly, at the place of the Protec step.
  - Origin: ANSWER Q20
  - Origin: ANSWER Q36
  - Origin: REQ "The style is that of Protec, and when both documents have the same step the Protec words are kept."
- Place: moved
  - Origin: ANSWER Q36
- Step: mandatory
- Value: none
- Limit: none
- Duration: none
- Hardware: always
- Arnaud:

#### R34
- Kind: step
- Text: "Perform breathing hose positive and negative pressure test to ensure that loop hoses are not damaged"
- Source: changed, KISS S2.2
- Printed: KISS S2.2 "I have done a breathing hose positive and negative pressure test to ensure that my loop hoses are not damaged."
- Why: Protec style: an instruction, not a statement in the first person. No final full stop. The row is right after R33, where Arnaud put it in his answer to Q47: "step 25 should actually be just after step 22".
  - Origin: REQ "The style is that of Protec, and when both documents have the same step the Protec words are kept."
  - Origin: ANSWER A27 a
  - Origin: ANSWER Q47
  - Origin: PROPOSED
- Place: moved
  - Origin: ANSWER Q47
- Step: mandatory
- Value: none
- Limit: none
- Duration: none
- Hardware: always
- Arnaud:

#### R30
- Kind: step
- Text: "Inspect and lube loop o-rings. Install loop to towers (verify EXHALE goes to RIGHT tower, and bayonets are closed)"
- Source: as printed, PROTEC S1.9
- Step: mandatory
- Value: none
- Limit: none
- Duration: none
- Hardware: always
- Arnaud:

#### R31
- Kind: step
- Text: "Mount O2, properly route hose and 1st stage. Leave tank off."
- Source: as printed, PROTEC S1.10
- Step: mandatory
- Value: none
- Limit: none
- Duration: none
- Hardware: always
- Arnaud:

#### R32
- Kind: note
- Text: "This pre‐dive check should be done after your unit has been assembled, your scrubber canister filled, lungs attached, all fittings/hoses checked & secure, etc. It should be done prior to entering the water."
- Source: as printed, KISS other "This pre‐dive check should be done after your unit has been assembled, your scrubber canister filled, lungs attached, all fittings/hoses checked & secure, etc. It should be done prior to entering the water."
- Why: printed at the top of the second KISS sheet, which starts here
  - Origin: REQ "a checklist can carry notes that are not steps."
  - Origin: ANSWER P13
  - Origin: REQ "The Protec assembly steps go between the two sheets of the KISS checklist, whose second sheet is done on the assembled unit."
- Arnaud:

#### R35
- Kind: step
- Text: "Perform negative check on air (should hold .18/.19)"
- Source: as printed, PROTEC S1.11
- Source: merged, KISS S2.3
- Printed: KISS S2.3 "I have done a negative pressure test on the fully assembled KISS rebreather and it maintains full vacuum pressure."
- Why: the KISS item on the negative pressure test is the same step: one row with the Protec words, here in the second KISS sheet; "maintains full vacuum pressure" is not shown
  - Origin: ANSWER Q21
  - Origin: REQ "The style is that of Protec, and when both documents have the same step the Protec words are kept."
- Step: mandatory
- Role: negative check
  - Origin: PRINTED PROTEC S1.11 "Perform negative check on air"
- Value: none
  - Origin: ANSWER Q22
- Printed limit: PROTEC S1.11 "(should hold .18/.19)"
- Limit: none
  - Origin: ANSWER Q22
- Printed limit: KISS S2.3 "it maintains full vacuum pressure"
- Limit: none
  - Origin: ANSWER Q34
- Duration: 60 s, maximum, keep going no
  - Origin: REQ "For the negative test: "60 seconds is adequate", and "(Longer is not necessary and will damage the diaphragm.)". Its timer stops at 60 seconds, with no possibility to keep going, and the application shows that sentence."
  - Origin: MANUAL M2
- Hardware: always
- Arnaud:

#### R36
- Kind: note
- Parent: R35
- Text: "(Longer is not necessary and will damage the diaphragm.)"
- Source: as printed, M1
- Why: shown with the timer of the negative check
  - Origin: REQ "For the negative test: "60 seconds is adequate", and "(Longer is not necessary and will damage the diaphragm.)". Its timer stops at 60 seconds, with no possibility to keep going, and the application shows that sentence."
- Arnaud:

#### R38
- Kind: step
- Text: "Ensure that counterlung is properly positioned and not twisted or restricted in any way"
- Source: changed, KISS S2.4 part "I have ensured that the counterlung's are properly positioned and not twisted or restricted in any way."
- Why: Protec style: an instruction, not a statement in the first person. One counterlung, since the Sidewinder has a single counterlung: "the counterlung's are" becomes "counterlung is". No final full stop.
  - Origin: REQ "The style is that of Protec, and when both documents have the same step the Protec words are kept."
  - Origin: ANSWER A27 a
  - Origin: REQ "The KISS text, written for all KISS units, is adapted to the Sidewinder if it is cheap."
  - Origin: ANSWER A27 c
  - Origin: MANUAL M4
  - Origin: PROPOSED
- Step: mandatory
- Value: none
- Limit: none
- Duration: none
- Hardware: always
- Questions: Q23
- Arnaud:

#### R40
- Kind: step
- Text: "Connect diluent/bailout cylinder to rebreather. Verify that the cylinder is full: {V18} bar. Check the pressure gauge for any sign of leakage of diluent in the system. Ensure that the ADV and the bailout regulator are working correctly. (The diluent gas used is appropriate for the planned dive)"
- Source: changed, KISS S2.6
- Printed: KISS S2.6 "I’ve connected my diluent/bailout cylinder to my rebreather. I have verified that the cylinder is full. It has________ PSI/BAR in it. I’ve checked the pressure gauge for any sign of leakage of diluent in the system. I’ve ensured that the ADV and the bailout regulator are working correctly. (The diluent gas I am using is appropriate for the dive that I am planning)"
- Why: Protec style: instructions, not statements in the first person. "It has___ PSI/BAR in it." becomes a colon before the blank, and only the unit used is shown: "PSI/BAR" becomes "bar". "(The diluent gas I am using is appropriate for the dive that I am planning)" becomes "(The diluent gas used is appropriate for the planned dive)".
  - Origin: REQ "The style is that of Protec, and when both documents have the same step the Protec words are kept."
  - Origin: ANSWER A27 a
  - Origin: ANSWER Q9
  - Origin: REQ "In the first version every pressure is typed and shown in bar, also in Imperial: the Imperial setting only changes depths to feet and weights to pounds (lb)."
  - Origin: PROPOSED
- Step: mandatory
- Value V18: number, bar, required
  - Origin: PRINTED KISS S2.6 "PSI/BAR in it."
  - Origin: REQ "In the first version every pressure is typed and shown in bar, also in Imperial: the Imperial setting only changes depths to feet and weights to pounds (lb)."
  - Origin: ANSWER Q10
- Label V18: none
- Limit V18: none
- Printed limit: KISS S2.6 "I have verified that the cylinder is full."
- Limit: none
  - Origin: ANSWER Q34
- Duration: none
- Hardware: always
- Questions: Q9, Q38
- Arnaud:

#### R41
- Kind: step
- Text: "Open the oxygen valve and check that the cylinder is full: {V19} bar. Ensure that the manual add valve is working by pushing the button and watching the displays, while breathing on the unit. Also, ensure that the constant flow is working by listening for the flow"
- Source: changed, KISS S2.7
- Printed: KISS S2.7 "I’ve opened the oxygen valve and checked that the cylinder is full. It has ________ PSI/BAR in it. I’ve ensured that the manual add valve is working by pushing the button and watching the displays, while breathing on the unit. Also, I’ve ensured that the constant flow is working by listening for the flow."
- Why: Protec style: instructions, not statements in the first person. "It has ___ PSI/BAR in it." becomes a colon before the blank, and only the unit used is shown: "PSI/BAR" becomes "bar". No final full stop.
  - Origin: REQ "The style is that of Protec, and when both documents have the same step the Protec words are kept."
  - Origin: ANSWER A27 a
  - Origin: ANSWER Q9
  - Origin: REQ "In the first version every pressure is typed and shown in bar, also in Imperial: the Imperial setting only changes depths to feet and weights to pounds (lb)."
  - Origin: PROPOSED
- Step: mandatory
- Value V19: number, bar, required
  - Origin: PRINTED KISS S2.7 "PSI/BAR in it."
  - Origin: REQ "In the first version every pressure is typed and shown in bar, also in Imperial: the Imperial setting only changes depths to feet and weights to pounds (lb)."
  - Origin: ANSWER Q10
- Label V19: none
- Limit V19: none
- Printed limit: KISS S2.7 "checked that the cylinder is full."
- Limit: none
  - Origin: ANSWER Q34
- Duration: none
- Hardware: always
- Questions: Q9, Q24, Q38
- Arnaud:

#### R42
- Kind: step
- Text: "Open mouthpiece slightly, flush with oxygen. Monitor cells for smooth, even increases. Calibrate if necessary. Fill column 3 of Linearity worksheet"
- Source: changed, PROTEC S1.12
- Printed: PROTEC S1.12 "Open mouthpiece slightly, flush with oxygen. Monitor cells for smooth, even increases. Calibrate if necessary. Fill coloumn 3 and 4 of Linearity worksheet"
- Source: merged, KISS S2.8
- Printed: KISS S2.8 "I’ve calibrated the sensors in oxygen. I have verified the sensor readings in air."
- Why: spelling of "coloumn". The words "and 4" are left out: column 4 ("%") is computed by the application, and the text no longer asks the diver to fill it; proposed words, Q49. The KISS sentence "I’ve calibrated the sensors in oxygen." is the same step as the oxygen flush: one row with the Protec words only. The second sentence of the KISS item, "I have verified the sensor readings in air.", is not a row of its own.
  - Origin: REQ "the spelling mistakes of the paper forms are corrected."
  - Origin: ANSWER GENERAL F22
  - Origin: PROPOSED
  - Origin: ANSWER Q26
  - Origin: REQ "The style is that of Protec, and when both documents have the same step the Protec words are kept."
- Step: mandatory
- Value: none
- Limit: none
- Duration: none
- Hardware: always
- Fills: W1 C3, C4
- Questions: Q31, Q24, Q49
- Arnaud:

#### R51
- Kind: note
- Parent: R42
- Text: "Good sensors should be in the range of 35‐ 60 mV at sea level in 100% oxygen."
- Source: as printed, M7
- Why: the range of the KISS manual for the millivolts in oxygen, shown with the step where they are noted
  - Origin: ANSWER Q31
  - Origin: REQ "The millivolt steps of the Sidewinder show the ranges of the KISS manual: 9 to 13 mV in air, 35 to 60 mV in oxygen."
- Arnaud:

#### R37
- Kind: step
- Text: "Perform positive check. Check that cells maintain above 1.00"
- Source: as printed, PROTEC S1.13
- Source: merged, KISS S2.4 part "I have done a positive pressure test on the fully assembled KISS rebreather and it maintains full pressure."
- Why: the first KISS sentence on the positive pressure test is the same step: one row with the Protec words; "it maintains full pressure" is not shown. The row comes right after the oxygen flush (R42), as in the Protec order.
  - Origin: ANSWER Q23
  - Origin: ANSWER Q24
  - Origin: REQ "The style is that of Protec, and when both documents have the same step the Protec words are kept."
- Place: moved
  - Origin: ANSWER Q24
- Step: mandatory
- Role: positive check
  - Origin: PRINTED PROTEC S1.13 "Perform positive check"
- Value: none
  - Origin: ANSWER Q22
- Printed limit: PROTEC S1.13 "Check that cells maintain above 1.00"
- Limit: none
  - Origin: ANSWER Q22
- Printed limit: KISS S2.4 "it maintains full pressure"
- Limit: none
  - Origin: ANSWER Q34
- Duration: default, keep going yes
  - Origin: REQ "For the positive test the manual gives no number (the counterlungs must stay firm "for several minutes"): we default to 3 minutes."
  - Origin: ANSWER P30
- Hardware: always
- Arnaud:

#### R44
- Kind: step
- Text: "Open mouthpiece to put loop to ambient pressure, close DSV"
- Source: as printed, PROTEC S1.14
- Step: mandatory
- Value: none
- Limit: none
- Duration: none
- Hardware: always
- Questions: Q37
- Arnaud:

#### R45
- Kind: step
- Text: "Ensure that the size of bail‐out gas cylinder is adequate for the planned dive, that it is full and that the regulator is working correctly. Also ensure that wing and drysuit inflation are working correctly"
- Source: changed, KISS S2.9
- Printed: KISS S2.9 "I’ve ensured that the size of my bail‐out gas cylinder is adequate for the dive that I am planning, that it is full and that the regulator is working correctly. I have also ensured that my wing and drysuit inflation are working correctly."
- Why: Protec style: instructions, not statements in the first person. "the dive that I am planning" becomes "the planned dive". No final full stop.
  - Origin: REQ "The style is that of Protec, and when both documents have the same step the Protec words are kept."
  - Origin: ANSWER A27 a
  - Origin: PROPOSED
- Step: mandatory
- Value: none
- Printed limit: KISS S2.9 "that it is full"
- Limit: none
  - Origin: ANSWER Q34
- Duration: none
- Hardware: always
- Questions: Q38
- Arnaud:

#### R46
- Kind: step
- Text: "Pre‐breathe the KISS rebreather for at least 5 minutes before entering the water"
- Source: changed, KISS S2.10
- Printed: KISS S2.10 "I have pre‐breathed my KISS rebreather for at least 5 minutes before entering the water."
- Why: Protec style: an instruction, not a statement in the first person. "my KISS rebreather" becomes "the KISS rebreather". No final full stop.
  - Origin: REQ "The style is that of Protec, and when both documents have the same step the Protec words are kept."
  - Origin: ANSWER A27 a
  - Origin: PROPOSED
- Step: optional
  - Origin: ANSWER Q27
  - Origin: REQ "The step can stay unticked when the checklist is completed"
- Role: pre-breathe
  - Origin: ANSWER Q27
- Value: none
- Limit: none
- Printed duration: KISS S2.10 "for at least 5 minutes"
- Duration: 5 min, minimum, keep going yes
  - Origin: PRINTED KISS S2.10 "for at least 5 minutes"
  - Origin: ANSWER Q28
- Hardware: always
- Questions: Q38
- Arnaud:

#### R47
- Kind: reminder
- Text: "Double check that oxygen and diluent cylinders are open, that displays are on, and that computer is properly programmed before entering the water"
- Source: changed, KISS S2.11
- Printed: KISS S2.11 "I will double check that my oxygen and diluent cylinders are open, that my displays are on, and my computer is properly programmed before I enter the water."
- Why: Protec style: an instruction, not a statement in the first person. "and my computer" becomes "and that computer", and "before I enter the water" becomes "before entering the water". No final full stop. Shown in place as a reminder, without a tick.
  - Origin: REQ "The style is that of Protec, and when both documents have the same step the Protec words are kept."
  - Origin: ANSWER A27 a
  - Origin: ANSWER Q29
  - Origin: REQ "A reminder that is one step inside a checklist, such as the FX CCR pre-jump drill, is shown in place, without a tick."
  - Origin: PROPOSED
- Hardware: always
- Questions: Q38
- Arnaud:

#### R48
- Kind: reminder
- Text: "Once in the water, do a bubble check with buddy to double check that there are no leaks in the system"
- Source: changed, KISS S2.12
- Printed: KISS S2.12 "Once in the water, I will do a bubble check with my buddy to double check that there are no leaks in my system."
- Why: Protec style, without "I" and "my": "my system" becomes "the system". No final full stop. Shown without a tick, since it happens in the water.
  - Origin: REQ "The style is that of Protec, and when both documents have the same step the Protec words are kept."
  - Origin: ANSWER A27 a
  - Origin: REQ "steps that happen at or after entering the water are shown as a reminder only."
  - Origin: REQ "A reminder that is one step inside a checklist, such as the FX CCR pre-jump drill, is shown in place, without a tick."
  - Origin: PROPOSED
- Hardware: always
- Arnaud:

#### R49
- Kind: note
- Text: "The diluent tank is NOT an adequate gas supply for emergency situations."
- Source: as printed, KISS other "The diluent tank is NOT an adequate gas supply for emergency situations."
- Why: printed in red under the last item of the second KISS sheet
  - Origin: REQ "a checklist can carry notes that are not steps."
  - Origin: ANSWER P13
- Arnaud:

## Source items that are not a row

### N8
- Item: KISS S1.11 part "which means that I have ________ hours left on it."
- Kept: no
  - Origin: ANSWER Q15
- Arnaud:

### N3
- Item: KISS other "INITIALS"
- Kept: no
  - Origin: ANSWER Q32
- Arnaud:

### N7
- Item: KISS other "↓"
- Kept: no
  - Origin: ANSWER Q32
- Arnaud:

### N4
- Item: PROTEC other "PROTEC DIVE CENTERS"
- Kept: no
  - Origin: ANSWER Q39
- Arnaud:

### N5
- Item: KISS other "53"
- Kept: no
  - Origin: ANSWER Q39
- Arnaud:

### N6
- Item: KISS other "54"
- Kept: no
  - Origin: ANSWER Q39
- Arnaud:

## Questions for Arnaud

### Q1
- About: KISS
- Question: Which document name does the "About" tab show for the KISS source? (a) "Predive Checklist"; (b) the title of the manual; (c) both.
  - Quote: PRINTED KISS other "Predive Checklist"
  - Quote: MANUAL M5
  - Quote: REQ "The Sidewinder pre-configured checklist merges the Protec sheet with the manufacturer's own "Predive Checklist" (KISS manual R.5)."
  - Quote: REQ "That tab also names the manufacturer's document and revision the checklist was made from."
- Arnaud: c

### Q2
- About: L1
- Question: Which title for the merged list? (a) the Protec title; (b) "Predive Checklist"; (c) your words.
  - Quote: PRINTED PROTEC other "Protec Sidewinder Checklist (Adapted from Edd Sorenson)"
  - Quote: PRINTED KISS other "Predive Checklist"
  - Quote: REQ "It is one merged list."
- Arnaud: b

### Q3
- About: S1
- Question: Neither form prints a section title. (a) One section with no title, as drafted; (b) three sections (first KISS sheet, Protec assembly, second KISS sheet), with titles you give.
  - Quote: REQ "A checklist can be divided into sections (like "Closed loop", "Open Loop", "Negative", etc.), we need to be able to represent these sections."
  - Quote: REQ "The Protec assembly steps go between the two sheets of the KISS checklist, whose second sheet is done on the assembled unit."
- Arnaud: a

### Q4
- About: N1, N2
- Question: Are the KISS header fields "NAME:" and "DATE:" the same fields as the Protec "Diver:" and "Date:" (R1, R2)? Yes or no.
  - Quote: PRINTED KISS header "NAME:"
  - Quote: PRINTED KISS header "DATE:"
  - Quote: PRINTED PROTEC header "Diver:"
  - Quote: PRINTED PROTEC header "Date:"
- Arnaud: Yes

### Q5
- About: R7
- Question: No form prints a buddy field. REQUIREMENTS.md allows it on any checklist, and the plan gives every run a buddy (plan, "Data model", Run: "notes, location and buddy"). Add the optional "Dive Buddy" field to this checklist? Yes or no.
  - Quote: REQ ""Dive Location" and "Dive Buddy" are optional fields that any checklist can have."
- Arnaud: Yes

### Q6
- About: R4, R9
- Question: The header "PLANNED DEPTH:" (R4) and the step on the bailout system (R9) both ask for the planned depth. One value for both? Yes or no.
  - Quote: PRINTED KISS header "PLANNED DEPTH:"
  - Quote: PRINTED KISS S1.2 "the dive depth I am planning of,"
- Arnaud: Yes

### Q7
- About: R5
- Question: Which unit for the "PLANNED SET POINT:"? The form prints none.
  - Quote: PRINTED KISS header "PLANNED SET POINT:"
- Arnaud: bar (the setpoint is the PO2 a hCCR or eCCR automatically maintain, the commonly accepted value is 1.3)

### Q8
- About: R6
- Question: What does "TODAY’S DIVE NUMBER:" count? (a) the dives of the day; (b) something else: what?
  - Quote: PRINTED KISS header "TODAY’S DIVE NUMBER:"
- Arnaud: a (it's important for successive dives and decompression but we don't have to manage it)

### Q9
- About: R4, R9, R24, R40, R41
- Question: Depths and pressures are decided by the sentence quoted below. Two points are left. (a) Weight (R24): kg, lb, or by the Metric/Imperial setting? (b) The texts print "feet/meter" (R9), "lb/kg" (R24) and "PSI/BAR" (R40, R41): keep these words, or show only the unit used? The depth fields (V1, V4) keep this question mark only because the sheet cannot write metres or feet yet: nothing to answer for them.
  - Quote: REQ "In the first version every pressure is typed and shown in bar, also in Imperial: the Imperial setting only changes depths to feet."
  - Quote: PRINTED KISS S1.2 "feet/meter"
  - Quote: PRINTED KISS S1.17 "lb/kg of weight."
  - Quote: PRINTED KISS S2.6 "PSI/BAR in it."
- Arnaud: a) by the Metric/Imperial setting. b) Only the unit used. The exception being PO2 that is always in bar or other exceptions that we previously defined.

### Q10
- About: R4, R5, R6, R9, R10, R12, R13, R14, R15, R16, R22, R23, R24, R40, R41
- Question: For each value of these rows: must the diver write it to complete the checklist (required), or not (optional)?
- Waits for: F16
- Arnaud: Optional: R4, R5, R6, R16, R22, R23. The others are mandatory.

### Q11
- About: R10
- Question: Sensor age. (a) Keep it as printed: one value typed for all the sensors; (b) one value per cell; (c) the application shows the age of each cell from its installation date.
  - Quote: PRINTED KISS S1.3 "months old."
  - Quote: REQ "A cell records its manufacture date as well as its installation date."
- Arnaud: c

### Q12
- About: R11
- Question: Is the KISS item "The millivolt readings on my sensors is: _____; _____; _____." the same step as the first Protec step (millivolts in air, columns 1 and 2)? If yes: one row, with the Protec words, at this place. Yes or no.
  - Quote: PRINTED KISS S1.4 "The millivolt readings on my sensors is: _____; _____; _____."
  - Quote: PRINTED PROTEC S1.1 "Turn on computer, note millivolts and fill in coloumn 1 and 2 of Linearity Worksheet"
  - Quote: REQ "The style is that of Protec, and when both documents have the same step the Protec words are kept."
  - Quote: REQ "When the two documents order things differently the KISS order leads, except for the gases, where the Protec order makes more sense: the millivolts in air first, then the oxygen flush."
- Arnaud: Yes

### Q13
- About: R12
- Question: Is the "PPO2 display" of this row your dive computer, whose battery is on R20? Yes or no.
  - Quote: PRINTED KISS S1.5 "My PPO2 display uses"
  - Quote: PRINTED KISS S1.12 "My dive computer is in perfect working order."
  - Quote: PRINTED PROTEC S1.2 "Check voltage of computer battery (>1.25V)"
- Arnaud: Yes

### Q14
- About: R14, R15, R16, R17
- Question: (a) Are the steps for the secondary and third bailout cylinders (R15, R16) and for more cylinders (R17) optional? (b) R17 prints no blank: add a text field for the other mixtures? Yes or no for each.
  - Quote: PRINTED KISS S1.10 "If I am using more cylinders I will also write down the mixture and ensure that I have analysed them and have confirmed what percentage of O2/Helium/Nitrogen they contain."
  - Quote: REQ "a checklist can be completed with a step left unanswered if and only if that step is marked optional."
  - Quote: REQ "A step that is not optional cannot be skipped."
- Arnaud: a) yes b) yes for each

### Q15
- About: R18
- Question: Scrubber time: the KISS sheet prints hours used and hours left. Keep (a) both, (b) hours used only, (c) hours left only?
  - Quote: PRINTED KISS S1.11 "My absorbent has been used for ________ hours, which means that I have ________ hours left on it."
  - Quote: REQ "in scope as an optional field (we usually have our scrubber time on our computer)."
- Arnaud: b

### Q16
- About: R20
- Question: Is the KISS item "The battery voltage on my computer is ________." the same step as the Protec "Check voltage of computer battery (>1.25V)"? If yes: one row, with the Protec words and the voltage field, at this place. Yes or no.
  - Quote: PRINTED KISS S1.13 "The battery voltage on my computer is ________."
  - Quote: PRINTED PROTEC S1.2 "Check voltage of computer battery (>1.25V)"
  - Quote: REQ "The Sidewinder checklist gets a real field for the computer battery voltage (for statistics purposes). Ticking the box is mandatory and recording the measured voltage is optional."
  - Quote: REQ "The style is that of Protec, and when both documents have the same step the Protec words are kept."
- Arnaud: Yes

### Q17
- About: R20
- Question: Is a voltage of exactly 1.25 V a warning?
  - Quote: PRINTED PROTEC S1.2 "(>1.25V)"
- Waits for: F2
- Arnaud: Yes a warning (orange)

### Q18
- About: R20
- Question: Which label, if any, does the voltage field show?
- Waits for: F6
- Arnaud: none

### Q19
- About: R22, R23
- Question: (a) Surface interval (R22): a free text, or a duration in hours and minutes? (b) CNS (R23): which unit? The form prints none.
  - Quote: PRINTED KISS S1.15 "My surface interval before this dive is ________."
  - Quote: PRINTED KISS S1.16 "My CNS before this dive is ________."
- Arnaud: a) duration in hours and minutes. b) It is a percentage (example: "My CNS before this dive is 50%)

### Q20
- About: R33
- Question: Is the KISS item on the valve disks (flat and smooth, diaphragm test, gas flow left to right) the same step as the Protec "Inspect mouthpiece, and perform mushroom valve check"? Yes: one row with the Protec words (R33), the KISS words are not shown, and its place is Q36. No: two rows, each at the place of its own document. Yes or no.
  - Quote: PRINTED KISS S2.1 "I have ensured that the Valve Disks (mushroom valves) on the Valve Plates are flat and smooth. I have done a BOV/DSV positive and negative diaphragm test to ensure that they are sealing properly. I have also ensured that they have been installed correctly and the gas flow is going in the correct direction, left to right."
  - Quote: PRINTED PROTEC S1.8 "Inspect mouthpiece, and perform mushroom valve check"
  - Quote: REQ "The style is that of Protec, and when both documents have the same step the Protec words are kept."
- Arnaud: Yes they are the same step (Protec wording is better)

### Q21
- About: R35
- Question: Is the KISS item "I have done a negative pressure test on the fully assembled KISS rebreather and it maintains full vacuum pressure." the same step as the Protec "Perform negative check on air (should hold .18/.19)"? If yes: one row with the Protec words, here in the second KISS sheet, and "maintains full vacuum pressure" is not shown. Yes or no.
  - Quote: PRINTED KISS S2.3 "I have done a negative pressure test on the fully assembled KISS rebreather and it maintains full vacuum pressure."
  - Quote: PRINTED PROTEC S1.11 "Perform negative check on air (should hold .18/.19)"
  - Quote: REQ "The style is that of Protec, and when both documents have the same step the Protec words are kept."
- Arnaud: Yes

### Q22
- About: R35, R37
- Question: These two steps print a PO2 limit and no blank. (a) A tick only; (b) one field to record the PO2; (c) one field per cell. With (b) or (c): which values raise a warning?
  - Quote: PRINTED PROTEC S1.11 "(should hold .18/.19)"
  - Quote: PRINTED PROTEC S1.13 "Check that cells maintain above 1.00"
  - Quote: REQ "More generally, when a checklist prints a limit but no blank to write the value (JJ intermediate pressures, rEvo and FX CCR battery voltages), the pre-configured checklist adds a field to record the value."
  - Quote: REQ "in the Sidewinder checklist, the PO2 during the negative check should hold around 0.18 or 0.19 bar."
  - Quote: ANSWER PROTEC "bar (PO2 is always in bar even for people using imperial units. It represent the partial pressure of oxygen in the breathing mix)."
  - Quote: REQ "a value outside a range printed by a checklist is a warning also for battery voltages, intermediate pressures and PO2."
- Arnaud: a

### Q23
- About: R37, R38
- Question: (a) Is the first KISS sentence "I have done a positive pressure test on the fully assembled KISS rebreather and it maintains full pressure." the same step as the Protec "Perform positive check. Check that cells maintain above 1.00"? If yes: one row with the Protec words (R37), and "it maintains full pressure" is not shown. (b) The KISS item is drafted as two rows: its first sentence in R37, its second in R38. Keep two rows? Yes or no for each.
  - Quote: PRINTED KISS S2.4 "I have done a positive pressure test on the fully assembled KISS rebreather and it maintains full pressure. I have ensured that the counterlung's are properly positioned and not twisted or restricted in any way."
  - Quote: PRINTED PROTEC S1.13 "Perform positive check. Check that cells maintain above 1.00"
  - Quote: REQ "The style is that of Protec, and when both documents have the same step the Protec words are kept."
  - Quote: ANSWER P13
- Arnaud: a) Yes. b) Yes. Additional information: the positive check from Protec does not cover the counter lung not being twisted, it's actually a good step to have.

### Q24
- About: R37, R41, R42
- Question: Where does the positive check (R37) go? KISS puts it before the oxygen is opened (R41). Protec puts it after the oxygen flush (R42) and checks that the cells stay "above 1.00". (a) As drafted, after R36 (KISS order); (b) right after R42; (c) right after R43. R38 and R43 do not move. The place of R44 is Q37.
  - Quote: PRINTED PROTEC S1.13 "Perform positive check. Check that cells maintain above 1.00"
  - Quote: PRINTED KISS S2.7 "I’ve opened the oxygen valve"
  - Quote: MANUAL M9
  - Quote: REQ "When the two documents order things differently the KISS order leads, except for the gases, where the Protec order makes more sense: the millivolts in air first, then the oxygen flush."
- Arnaud: b (Protec order makes a lot more sense: after the O2 flush, we know the gas inside the loop)

### Q25
- About: R39
- Question: Is "Turn displays on" the same step as "Turn on computer" of R11? (a) Yes: keep only R11; (b) no: keep both.
  - Quote: PRINTED KISS S2.5 "I have turned my displays on."
  - Quote: PRINTED PROTEC S1.1 "Turn on computer"
- Arnaud: a

### Q26
- About: R42, R43
- Question: (a) Is the KISS "I’ve calibrated the sensors in oxygen." the same step as the Protec oxygen flush (R42)? If yes: one row with the Protec words. (b) The KISS item is drafted as two rows: its first sentence in R42, its second ("I have verified the sensor readings in air.") as its own step R43, after the flush. Keep two rows? Yes or no for each.
  - Quote: PRINTED KISS S2.8 "I’ve calibrated the sensors in oxygen. I have verified the sensor readings in air."
  - Quote: PRINTED PROTEC S1.12 "Open mouthpiece slightly, flush with oxygen. Monitor cells for smooth, even increases. Calibrate if necessary. Fill coloumn 3 and 4 of Linearity worksheet"
  - Quote: REQ "When the two documents order things differently the KISS order leads, except for the gases, where the Protec order makes more sense: the millivolts in air first, then the oxygen flush."
  - Quote: ANSWER P13
- Arnaud: a) Yes (Keep Protec word only). b) No. Additional information: the procedure is to flush the loop with oxygen and monitor the cell (smooth increase). When it's stable we perform we make sure that the reading is ok or we calibrate the sensors in pure oxygen. Then we do the positive pressure check. I honnestly don't like KISS procedure, it's misleading. For things that are in both checklist, Protec's one should have the priority.

### Q27
- About: R46
- Question: Is this row the pre-breathe of REQUIREMENTS.md, whose tick may stay empty when the checklist is completed? Yes or no.
  - Quote: PRINTED KISS S2.10 "I have pre‐breathed my KISS rebreather for at least 5 minutes before entering the water."
  - Quote: REQ "The step can stay unticked when the checklist is completed"
  - Quote: REQ "The pre-breathe is different: it is a full 5 minutes of breathing and monitoring just before entering the water (final ok check)."
- Arnaud: Yes

### Q28
- About: R46
- Question: When the timer reaches 5 minutes, may the diver let it run on?
  - Quote: PRINTED KISS S2.10 "for at least 5 minutes"
- Waits for: F17
- Arnaud: Yes

### Q29
- About: R47
- Question: This check is done just before entering the water. (a) A step with a tick; (b) a reminder in place, without a tick.
  - Quote: PRINTED KISS S2.11 "I will double check that my oxygen and diluent cylinders are open, that my displays are on, and my computer is properly programmed before I enter the water."
  - Quote: REQ "steps that happen at or after entering the water are shown as a reminder only."
  - Quote: REQ "A reminder that is one step inside a checklist, such as the FX CCR pre-jump drill, is shown in place, without a tick."
- Arnaud: b

### Q30
- About: L1
- Question: Drafted: every step is mandatory, except the rows of Q14 and Q27, still open. Is any other step optional (its tick may stay empty)? Which?
  - Quote: REQ "a checklist can be completed with a step left unanswered if and only if that step is marked optional."
- Arnaud: I answered in Q10

### Q31
- About: R11, R42
- Question: (a) Print the ranges of the KISS manual on the millivolt steps: 9 to 13 mV in air, 35 to 60 mV in oxygen? Yes or no. (b) If yes: a reading above 13 mV in air, or above 60 mV in oxygen, is it orange or red? Below 9 mV and below 35 mV are already red.
  - Quote: MANUAL M6
  - Quote: MANUAL M7
  - Quote: MANUAL M8
  - Quote: REQ "A value outside the range printed by a checklist is a warning."
  - Quote: REQ "If the manufacturer's manual says that diving is "prohibited" outside the limit, it is a critical warning (red)."
  - Quote: REQ "mV in air: below 10 mV is an info, below 9.5 mV is a warning and below 9 mV is a critical warning."
  - Quote: REQ "The 9 mV is the lower side of the KISS range for the K-22D sensor ("safe to dive if the millivolt reading is between 9 and 13")."
  - Quote: REQ "The cell type has no upper limit in air."
  - Quote: REQ "mV in O2: we don't want to dive with cells below 35 mV. This is a critical warning. The cell type has no upper limit in O2."
- Arnaud: a) Yes. b) Orange (it should not happen but could)

### Q32
- About: N3, N7
- Question: The KISS sheets print a column "INITIALS", with an arrow pointing down, and a blank for initials before each item. Is the tick of each step enough, with no initials? Yes or no.
  - Quote: PRINTED KISS other "INITIALS"
  - Quote: REQ "every step of a checklist becomes a tick in the application, also when the paper form prints no tick box."
  - Quote: REQ "No one checks if you wrongfully tick a box on a paper checklist either: that is the diver's responsibility."
- Arnaud: Yes

### Q34
- About: R35, R37, R40, R41, R45
- Question: These rows print a state and no number: "maintains full vacuum pressure" (R35), "maintains full pressure" (R37), "the cylinder is full" (R40, R41), "that it is full" (R45). (a) Words to confirm only, no warning; (b) for R40 and R41, a minimum pressure in bar that raises a warning: which?
  - Quote: PRINTED KISS S2.3 "it maintains full vacuum pressure"
  - Quote: PRINTED KISS S2.4 "it maintains full pressure"
  - Quote: PRINTED KISS S2.6 "I have verified that the cylinder is full."
  - Quote: PRINTED KISS S2.7 "checked that the cylinder is full."
  - Quote: PRINTED KISS S2.9 "that it is full"
  - Quote: REQ "a value outside a range printed by a checklist is a warning also for battery voltages, intermediate pressures and PO2."
- Arnaud: a

### Q36
- About: R33
- Question: Where does R33 (the mouthpiece and mushroom valve check) go? (a) As drafted: first row of the second KISS sheet, the place of the KISS item; (b) in the Protec assembly, between R29 and R30, the place of the Protec step.
  - Quote: REQ "When the two documents order things differently the KISS order leads, except for the gases, where the Protec order makes more sense: the millivolts in air first, then the oxygen flush."
  - Quote: REQ "The Protec assembly steps go between the two sheets of the KISS checklist, whose second sheet is done on the assembled unit."
- Arnaud: b

### Q37
- About: R44
- Question: Protec prints "Open mouthpiece to put loop to ambient pressure, close DSV" (R44) right after the positive check. KISS has no such step. Where does R44 go? (a) As drafted, after R43; (b) right after R37, wherever R37 goes.
  - Quote: PRINTED PROTEC S1.14 "Open mouthpiece to put loop to ambient pressure, close DSV"
  - Quote: PRINTED PROTEC S1.13 "Perform positive check. Check that cells maintain above 1.00"
- Arnaud: a (the Protec style)

### Q38
- About: R39, R40, R41, R45, R46, R47
- Question: The KISS text is written for all KISS units. Change any of these words for the Sidewinder? Say which, and the new words. (a) "the bailout regulator" (R40); (b) "wing and drysuit inflation" (R45); (c) "the KISS rebreather" (R46); (d) "displays" (R39, R41, R47).
  - Quote: REQ "The KISS text, written for all KISS units, is adapted to the Sidewinder if it is cheap."
  - Quote: MANUAL M10
  - Quote: PRINTED KISS S2.6 "the bailout regulator"
  - Quote: PRINTED KISS S2.9 "wing and drysuit inflation"
  - Quote: PRINTED KISS S2.10 "my KISS rebreather"
  - Quote: PRINTED KISS S2.5 "displays"
- Arnaud: None they are ok

### Q39
- About: N4, N5, N6
- Question: Not shown in the application, as drafted: the Protec logo "PROTEC DIVE CENTERS" (N4) and the KISS page numbers "53" and "54" (N5, N6). Leave them out? Yes or no.
  - Quote: PRINTED PROTEC other "PROTEC DIVE CENTERS"
  - Quote: PRINTED KISS other "53"
  - Quote: PRINTED KISS other "54"
- Arnaud: Yes

### Q40
- About: L1, R1, R2, R3, R4, R5, R6, R7
- Question: The header is drafted in this order: Diver, Date, Dive Location, Planned Depth, Planned Set Point, Today’s Dive Number, Dive Buddy. That is the KISS order, with the two Protec fields first and the new "Dive Buddy" last. Keep this order? Yes or no.
  - Quote: REQ "When the two documents order things differently the KISS order leads, except for the gases, where the Protec order makes more sense: the millivolts in air first, then the oxygen flush."
- Arnaud: Yes

### Q41
- About: R4, R9
- Question: In Q6 you answered "Yes": one value for the planned depth of the header (R4) and of the step on the bailout system (R9). In Q10 you answered "Optional: R4, R5, R6, R16, R22, R23. The others are mandatory.", so R4 is optional and R9 is mandatory. Must the planned depth be written to complete the checklist? Yes or no.
  - Quote: ANSWER Q6
  - Quote: ANSWER Q10
  - Quote: PRINTED KISS header "PLANNED DEPTH:"
  - Quote: PRINTED KISS S1.2 "the dive depth I am planning of,"
- Arnaud: No (it's optional)

### Q42
- About: R12, R20
- Question: On R12 you wrote: "That field is never going to be filled, it's useless. We should have a field to input the current voltage of the battery (like my manual addition on the Protec sheet). It's redundant with R20 (which is much better)". In Q10 you answered "Optional: R4, R5, R6, R16, R22, R23. The others are mandatory.", which leaves the two values of R12 mandatory. Which one applies to R12? a) R12 is removed, as your remark says. b) R12 is kept, with its two values mandatory, as Q10 says. a or b.
  - Quote: PRINTED KISS S1.5 "My PPO2 display uses"
  - Quote: PRINTED PROTEC S1.2 "Check voltage of computer battery (>1.25V)"
  - Quote: ANSWER Q10
- Arnaud: a

### Q43
- About: R17
- Question: In Q14 you answered "a) yes b) yes for each": R17 is optional and gets a text field for the other mixtures. When the diver ticks R17, must that field be filled? Yes or no.
  - Quote: PRINTED KISS S1.10 "I will also write down the mixture"
  - Quote: ANSWER Q14
- Arnaud: Yes (I might come back on this later after I field test the app)

### Q44
- About: R22, R23
- Question: In Q30 you answered "I answered in Q10". Q10 was about the values to write, and Q30 is about the ticks. In Q10 you named R22 (surface interval) and R23 (CNS) as optional. May the ticks of R22 and R23 also stay empty when the checklist is completed? Yes or no.
  - Quote: ANSWER Q30
  - Quote: ANSWER Q10
- Arnaud: Yes

### Q45
- About: C1
- Question: In Q31 you answered "a) Yes. b) Orange (it should not happen but could)" for a reading above 13 mV in air or above 60 mV in oxygen. The page of the KISS manual that gives 9 to 13 mV in air also says: "If even just one of these 3 items doesn't comply, DO NOT DIVE!!!!", and REQUIREMENTS.md says that a limit outside which the manual prohibits diving is a critical warning (red). Above 13 mV in air: a) orange, as you answered; b) red, as that sentence gives. a or b.
  - Quote: ANSWER Q31
  - Quote: MANUAL M6
  - Quote: MANUAL M8
  - Quote: REQ "If the manufacturer's manual says that diving is "prohibited" outside the limit, it is a critical warning (red)."
- Arnaud: b (I understand why they say that, it's the safe way of doing it).

### Q46
- About: C1, C3
- Question: In Q31 you answered "a) Yes. b) Orange (it should not happen but could)": a reading above the range of the KISS manual raises a level, above 13 mV in air ("between 9 and 13") and above 60 mV in oxygen ("35‐ 60 mV"). Does a reading of exactly 13 mV in air, or exactly 60 mV in oxygen, raise it? Yes or no.
  - Quote: ANSWER Q31
  - Quote: MANUAL M6
  - Quote: MANUAL M7
- Waits for: F2
- Arnaud: No (greater than these values)

### Q47
- About: R34
- Question: Where does R34 (the breathing hose positive and negative pressure test) go? Written after the fact: Arnaud said it unasked on 2026-12-09, while he tested the first build, whose step 22 is R33 and whose step 25 is R34 (docs/step-7/chat-2026-12-09-sidewinder.md).
- Arnaud: "in the sidewinder checklist, step 25 should actually be just after step 22 (mushroom valve check verify gas circulation and breathing hose negative check verify that they are air tight)" (chat, 2026-12-09)

### Q48
- About: R11
- Question: Column 2 ("/ .21") is computed by the application, and you answered F22 "change so that they no longer ask the diver to compute". Proposed words for R11: "Turn on computer, note millivolts and fill in column 1 of Linearity Worksheet" (the printed words with "coloumn" corrected and "and 2" left out). Ok, or which words?
  - Quote: PRINTED PROTEC S1.1 "Turn on computer, note millivolts and fill in coloumn 1 and 2 of Linearity Worksheet"
  - Quote: ANSWER GENERAL F22
  - Quote: ANSWER PROTEC "Column 1 / 0.21 (result goes in column 2)"
  - Quote: REQ "Divide that number by 0.21. This gives the theoretical value in O2. (Computed by the application.)"
- Arnaud: ok

### Q49
- About: R42
- Question: Column 4 ("%") is computed by the application, and you answered F22 "change so that they no longer ask the diver to compute". Proposed words for R42: "Open mouthpiece slightly, flush with oxygen. Monitor cells for smooth, even increases. Calibrate if necessary. Fill column 3 of Linearity worksheet" (the printed words with "coloumn" corrected and "and 4" left out). Ok, or which words?
  - Quote: PRINTED PROTEC S1.12 "Open mouthpiece slightly, flush with oxygen. Monitor cells for smooth, even increases. Calibrate if necessary. Fill coloumn 3 and 4 of Linearity worksheet"
  - Quote: ANSWER GENERAL F22
  - Quote: ANSWER PROTEC "Column 3 / Column 2 (result goes in column 4)"
  - Quote: REQ "Divide the actual millivolts by the theoretical value. This gives a coefficient that tells us how close to the theoretical value we are. (Computed by the application.)"
- Arnaud: ok
