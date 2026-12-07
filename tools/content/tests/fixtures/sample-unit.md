# Content sheet: Sample unit, invented for the tests of tools/content/sheet.py

- Sheet: unit
- Format: 3
- Last numbers: L3 S4 R25 V13 Q14 O2 B1 W3 C5 M2 N2
- Removed: R23, V9, V4.c

## Sources

### Source SAMPLE
- Document: "Sample Form For The Sheet Tests"
  - Origin: PRINTED SAMPLE other "Sample Form For The Sheet Tests"
- Revision: "Sample revision 7"
  - Origin: PRINTED SAMPLE other "Sample revision 7"
- File: tools/content/tests/fixtures/sample-document.txt
- Transcription: tools/content/tests/fixtures/sample-transcription.md
- Questions: Q11, Q1
- History: 2026-12-04, sample change after his words, Arnaud: "sample words, invented for the tests"
- Arnaud: ok (2026-12-05)

### Source OTHER
- Document: "MSL 72.161 Jetsam/Orca Spirit manual R.5"
  - Origin: MANUAL M1
- Revision: none printed
- Address: https://example.invalid/sample-other.pdf
- SHA-256: 0123456789abcdef0123456789abcdef0123456789abcdef0123456789abcdef
- Transcription: tools/content/tests/fixtures/sample-transcription-other.md
- Arnaud:

### Quote M1
- From: OTHER
- Page: sample page, invented for the tests
- Text: "MSL 72.161 Jetsam/Orca Spirit manual R.5"
- Evidence: claims sidewinder

### Quote M2
- From: OTHER
- Page: sample page two, invented for the tests
- Text: "Sample quoted sentence of the other document."
- Evidence: transcription

## Model
- Id: sample-unit
- Name: "Sample Unit"
  - Origin: PROPOSED
- Cells allowed: 7, 11
  - Origin: PROPOSED
- Cells by default: 7
  - Origin: ANSWER Q1
- Arnaud: "sample remark, invented for the tests" (chat, 2026-12-05)

### Option O1
- Name: "Sample option"
  - Origin: PROPOSED
- Arnaud: ok (chat, 2026-12-05)

### Option O2
- Name: ? (Q10)
- Arnaud:

### Battery B1
- Name: "Sample battery"
  - Origin: PROPOSED
- Arnaud:

## Worksheet W1
- Title: "Sample Grid"
  - Origin: PRINTED SAMPLE table "Sample Grid"
- Definition: WD1
- Shows: TX1
- Arnaud:

### Column C1
- Label: "Alpha"
  - Origin: PRINTED SAMPLE table "Sample Grid"
- Part: WP1
  - Origin: PROPOSED
- Limit: warning when at ? (Q13) or above 23 mV
  - Origin: PROPOSED
- Printed limit: SAMPLE S1.2 "(sample bound 7)"
- Limit: none
  - Origin: PROPOSED
- Arnaud:

### Column C2
- Label: none
- Part: ? (Q9)
- Arnaud:

## Worksheet W2
- Title: none
- Definition: printed table
- Rule: warning when C3 at or above C4
  - Origin: PROPOSED
- Arnaud:

### Column C3
- Label: "Beta"
  - Origin: PRINTED SAMPLE table "Sample Grid"
- Filled: by the diver
  - Origin: PROPOSED
- Holds: number, mV, required
- Shown: 1 decimals, rounded
  - Origin: PROPOSED
- Printed limit: SAMPLE S1.2 "(sample bound 7)"
- Limit: info when below 7 mV
  - Origin: PROPOSED
- Arnaud:

### Column C4
- Label: ? (Q9)
- Filled: by the application
  - Origin: PROPOSED
- Holds: linearity, %
- Formula: C3 divided by 7
  - Origin: PROPOSED
- Shown: ? (Q9) decimals, cut
  - Origin: PROPOSED
- Arnaud:

### Column C5
- Label: none
- Filled: printed
  - Origin: PROPOSED
- Content: "Alpha"
  - Origin: PRINTED SAMPLE table "Sample Grid"
- Arnaud:

## Worksheet W3
- Title: ? (Q9)
- Definition: ? (Q9)
- Arnaud:

## List L1
- Title: "CCR Checklist"
  - Origin: REQ "The name under the icon is "CCR Checklist"."
- Kind: checklist
- Version: 1
- Made from: SAMPLE, OTHER
- Arnaud:

#### R1
- Kind: header
- Text: "Sample name:"
- Source: as printed, SAMPLE header "Sample name:"
- Field: diver
- Arnaud: ok (2026-12-05)

#### R2
- Kind: header
- Text: "Sample extra:"
- Source: as printed, SAMPLE header "Sample extra:"
- Field: other
- Value V1: text, none, optional
  - Origin: PRINTED SAMPLE header "Sample extra:"
- Arnaud:

#### R3
- Kind: header
- Text: "Sample when:"
- Source: new
- Why: invented for the tests
  - Origin: PROPOSED
- Field: date
- Arnaud:

#### R4
- Kind: header
- Text: "Sample where:"
- Source: new
- Why: invented for the tests
  - Origin: PROPOSED
- Field: location
- Arnaud:

#### R5
- Kind: header
- Text: "Sample with:"
- Source: new
- Why: invented for the tests
  - Origin: PROPOSED
- Field: buddy
- Arnaud:

### Section S1
- Title: none
- Arnaud:

#### R6
- Kind: step
- Text: "Sample step one"
- Source: as printed, SAMPLE S1.1
- Step: mandatory
- Value: none
- Limit: none
- Duration: none
- Hardware: always
- Arnaud: ok (chat, 2026-12-05)

#### R7
- Kind: step
- Text: "Sample step two reads {V2} units."
- Source: as printed, SAMPLE S1.2
- Step: optional
  - Origin: ANSWER P30
- Role: pre-breathe
  - Origin: PROPOSED
- Value V2: number, bar, optional
  - Hardware: O1
  - Origin: ANSWER A26 b
- Label V2: "Sample label"
  - Origin: PROPOSED
- Printed limit: SAMPLE S1.2 "(sample bound 7)"
- Limit V2: warning when above 7 bar
  - Hardware: not O1
  - Origin: PRINTED SAMPLE S1.2 "(sample bound 7)"
- Limit V2: ? (Q2) when ? (Q2) 7 ? (Q2)
  - Origin: PROPOSED
- Value V3: battery B1, V, optional
  - Origin: PROPOSED
- Label V3: none
- Limit V3: none
  - Origin: PROPOSED
- Value V4: choice, none, ? (Q2)
  - Origin: PROPOSED
- Label V4: ? (Q2)
- Option V4.a: "Sample option a"
  - Origin: PROPOSED
  - Origin: ANSWER SAMPLE "Sample answer words"
- Option V4.b: ? (Q2)
- Limit V4: ? (Q2)
- Rule: info when V2 below V3
  - Origin: PROPOSED
- Rule: ? (Q2) when V2 ? (Q2) V3
  - Origin: PROPOSED
- Rule: warning when V2 more than 7 V from V3
  - Origin: PROPOSED
- Rule: critical when V2 7 V or more from V3
  - Origin: PROPOSED
- Printed duration: SAMPLE S1.2 "sample wait 11"
- Printed duration: SAMPLE S1.2 "sample wait 17"
- Duration: 11 min, minimum, keep going yes
  - Origin: PRINTED SAMPLE S1.2 "sample wait 11"
- Hardware: O1
- History: 2026-12-04, sample change after his words, Arnaud: "sample words, invented for the tests"
- Arnaud:

#### R8
- Kind: step
- Text: "Sample step three with {C1}, {C2.2} and {V5.2}"
- Source: changed, SAMPLE S1.3
- Printed: SAMPLE S1.3 "Sample stepp three"
- Why: spelling of "stepp"
  - Origin: REQ "the spelling mistakes of the paper forms are corrected."
- Step: mandatory
- Role: negative check
  - Origin: PROPOSED
- Role: positive check
  - Origin: PROPOSED
- Value V5: cell millivolts in air, mV, required, per cell
  - Origin: PRINTED SAMPLE S1.3 sub "B. Sample sub two"
- Label V5: "Sample cells"
  - Origin: PROPOSED
- Limit V5: info when at or below 23 mV
  - Origin: PROPOSED
- Duration: default, keep going no, for negative check
  - Origin: PROPOSED
- Duration: ? (Q3) s, maximum, keep going no, for positive check
  - Origin: PROPOSED
- Hardware: not O1
- Fills: W1 C1, C2
- Shows: TX2, TX1
- Arnaud: "sample remark, invented for the tests" (chat, 2026-12-05)

#### R9
- Kind: sub-step
- Parent: R8
- Text: "A. Sample sub one"
- Source: as printed, SAMPLE S1.3 sub "A. Sample sub one"
- Step: none
- Arnaud: ok (2026-12-05)

#### R10
- Kind: sub-step
- Parent: R8
- Text: "B. Sample sub two"
- Source: as printed, SAMPLE S1.3 sub "B. Sample sub two"
- Step: mandatory
- Value: none
- Limit: none
- Duration: none
- Hardware: always
- Arnaud:

#### R11
- Kind: sub-step
- Parent: R10
- Text: "Sample sub-step of a sub-step"
- Source: new
- Why: invented for the tests
  - Origin: PROPOSED
- Step: ? (Q3)
- Arnaud:

#### R12
- Kind: step
- Text: "Sample piece one."
- Source: as printed, SAMPLE S1.4 part "Sample piece one."
- Step: mandatory
- Role: ? (Q4)
- Value V6: date, none, required, per cell
  - Origin: PRINTED SAMPLE S1.4 "Sample piece one."
- Label V6: "Sample date"
  - Origin: PROPOSED
- Limit V6: none
- Value V7: cell millivolts in oxygen, mV, required, per cell
  - Origin: PRINTED SAMPLE S1.1
- Label V7: none
- Limit V7: critical when below 41 mV
  - Origin: PROPOSED
- Value V8: ? (Q4)
- Label V8: ? (Q4)
- Limit V8: ? (Q4)
- Duration: none
- Hardware: ? (Q4)
- Fills: W2 C3, C4
- Arnaud:

#### R13
- Kind: step
- Text: "Sample cell left"
- Text: "Sample cell right"
- Source: as printed, SAMPLE S1.6
- Source: merged, SAMPLE S1.5
- Printed: SAMPLE S1.5 "Sample step five"
- Why: invented merge for the tests
  - Origin: ANSWER Q1
  - Origin: PRINTED SAMPLE S1.1
- Step: mandatory
- Value: ? (Q5)
- Limit: ? (Q5)
- Duration: ? (Q5)
- Hardware: always
- Arnaud:

#### R14
- Kind: step
- Text: "Sample step seven"
- Source: as printed, SAMPLE S1.7
- Step: mandatory
- Value: none
- Limit: none
- Duration: none
- Hardware: always
- Arnaud:

#### R15
- Kind: note
- Parent: R14
- Text: "Sample quoted sentence of the other document."
- Source: as printed, M2
- Why: shown with the step above, invented for the tests
  - Origin: PRINTED M2
- Arnaud:

#### R16
- Kind: worksheet
- Hardware: O1
- Worksheet: W1
- Arnaud:

#### R17
- Kind: step
- Text: "Sample range item"
- Source: as printed, OTHER S1.2
- Step: mandatory
- Value: none
  - Origin: PROPOSED
- Printed limit: OTHER S1.2 "Sample A"
- Limit: none
  - Origin: PROPOSED
- Printed limit: OTHER S1.2 "Sample B"
- Limit: none
  - Origin: PROPOSED
- Duration: none
- Hardware: always
- Arnaud:

### Section S2
- Title: "Sample Second Part"
  - Origin: PRINTED SAMPLE section "Sample Second Part"
- Arnaud:

#### R18
- Kind: step
- Text: "Sample last line"
- Source: as printed, SAMPLE S2.2
- Place: moved
  - Origin: ANSWER R7 2026-12-04
- Step: mandatory
- Value: none
- Limit: none
- Duration: none
- Hardware: always
- Arnaud:

#### R19
- Kind: step
- Text: "Sample second part step"
- Source: as printed, SAMPLE S2.1
- Place: ? (Q6)
- Step: mandatory
- Value: none
- Limit: none
- Duration: none
- Hardware: always
- Arnaud:

#### R25
- Kind: step
- Text: "Sample step of the forms of version 3, with the extra {V1}"
- Source: new
- Why: invented for the tests
  - Origin: PROPOSED
- Step: mandatory
- Value V10: number, m or ft, required
  - Origin: PROPOSED
- Label V10: none
- Limit V10: none
- Value V11: number, kg or lb, optional
  - Origin: PROPOSED
- Label V11: "Sample weight"
  - Origin: PROPOSED
- Limit V11: none
- Value V12: hours and minutes, none, optional
  - Origin: PROPOSED
- Label V12: none
- Limit V12: ? (Q6)
- Value V13: cell age from installation, months, filled by the application, per cell
  - Origin: PROPOSED
- Label V13: none
- Limit V13: none
- Duration: none
- Hardware: always
- Arnaud:

## List L2
- Title: "Sample reminders"
  - Origin: PROPOSED
- Kind: reminder
- Version: 2
- Made from: OTHER
- Shown after: L1
  - Origin: PROPOSED
- Arnaud:

### Section S3
- Title: ? (Q7)
- Arnaud:

#### R20
- Kind: reminder
- Text: "Sample reminder one"
- Source: as printed, OTHER S1.1
- Hardware: always
- Arnaud:

#### R21
- Kind: sub-step
- Parent: R20
- Text: "Sample reminder sub"
- Source: as printed, OTHER S1.1 sub "Sample reminder sub"
- Arnaud:

#### R22
- Kind: note
- Parent: R20
- Text: "Sample reminder note"
- Source: new
- Why: invented for the tests
  - Origin: PROPOSED
- Arnaud:

## List L3
- Title: ? (Q12)
- Kind: checklist
- Version: 1
- Made from: SAMPLE
- Arnaud:

### Section S4
- Title: none
- Arnaud:

#### R24
- Kind: note
- Text: "Sample list three note"
- Source: new
- Why: invented for the tests
  - Origin: PROPOSED
- Arnaud:

## Source items that are not a row

### N1
- Item: SAMPLE S1.4 part "Sample piece two."
- Kept: ? (Q8)
- Arnaud:

### N2
- Item: OTHER S1.3
- Printed: OTHER S1.3 "Sample reminder three"
- Kept: no
  - Origin: ANSWER A25
- Arnaud:

## Questions for Arnaud

### Q1
- About: Model, R13, SAMPLE
- Question: Sample question one, invented for the tests?
  - Quote: REQ "The name under the icon is "CCR Checklist"."
- History: 2026-12-04, sample change after his words, Arnaud: "sample words, invented for the tests"
- Arnaud: Sample answer, invented for the tests.

### Q2
- About: R7, V4
- Question: Sample question two, invented for the tests?
  - Quote: PRINTED SAMPLE S1.2 "(sample bound 7)"
- Arnaud:

### Q3
- About: R8, R11
- Question: Sample question three, invented for the tests?
- Arnaud:

### Q4
- About: R12
- Question: Sample question four, invented for the tests?
- Arnaud:

### Q5
- About: R13
- Question: Sample question five, invented for the tests?
- Arnaud:

### Q6
- About: R19, R25
- Question: Sample question six, invented for the tests?
- Arnaud:

### Q7
- About: S3, L2
- Question: Sample question seven, invented for the tests?
- Arnaud:

### Q8
- About: N1
- Question: Sample question eight, invented for the tests?
- Arnaud:

### Q9
- About: W3, C2, C4
- Question: Sample question nine, invented for the tests?
- Arnaud:

### Q10
- About: O2
- Question: Sample question ten, invented for the tests?
- Arnaud:

### Q11
- About: SAMPLE
- Question: Sample question eleven, invented for the tests?
  - Quote: ANSWER SAMPLE "Sample answer words"
- Arnaud:

### Q12
- About: L3
- Question: Sample question twelve, invented for the tests?
- Arnaud:

### Q13
- About: C1
- Question: Sample question thirteen, invented for the tests?
- Arnaud:

### Q14
- About: R23
- Question: Sample question fourteen, about a row removed since, invented for the tests?
- Arnaud: Sample answer fourteen, invented for the tests.
