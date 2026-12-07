Generated from sidewinder.md by tools/content/sheet.py view. A reading copy: the sheet is the source, nothing reads this file back, and it holds nothing that is not in the sheet, with one exception: whether a general question that a question waits for is answered, and that answer, come from docs/step-7/questions-for-arnaud.md.

# Content sheet: Sidewinder

## Sources

| Key | Document | Revision | Transcription | Questions | Arnaud |
|---|---|---|---|---|---|
| PROTEC | "Protec Sidewinder Checklist (Adapted from Edd Sorenson)" | none printed | docs/step-1/templates/sidewinder.md |  |  |
| KISS | ? (Q1) | "MSL 72.161 Jetsam/Orca Spirit manual R.5" | docs/step-5/research/sidewinder/kiss-predive-checklist.md | Q1 |  |

M1, from KISS, PDF page 24: "(Longer is not necessary and will damage the diaphragm.)"

M2, from KISS, PDF page 24: "60 seconds is adequate"

M3, from KISS, PDF page 65, Sidewinder addendum, list "Not included with this kit:": "3, K‐22D sensors"

M4, from KISS, PDF page 67, Sidewinder addendum, "COUNTERLUNG:": "a single counterlung which is approximately 10 litres."

M5, from KISS, PDF page 1, cover: "ORCA SPIRIT ‐ SPIRIT LTE ‐ SPIRIT SIDEWINDER MANUAL"

M6, from KISS, PDF page 27: "safe to dive if the millivolt reading is between 9 and 13, AND they can be calibrated in both air and oxygen."

M7, from KISS, PDF page 33, "Shearwater Computers": "Good sensors should be in the range of 35‐ 60 mV at sea level in 100% oxygen."

M8, from KISS, PDF page 27, warning: "If even just one of these 3 items doesn't comply, DO NOT DIVE!!!!"

M9, from KISS, PDF page 24: "The oxygen tank valve and mouthpiece should be closed during these tests."

M10, from KISS, PDF page 68, Sidewinder addendum, "DSV—MOUTHPIECE:": "The mouthpiece on this system is a Dive Surface Valve (DSV) and does not include a bailout system as other rebreather mouthpieces do."

## Model

- "Sidewinder", id sidewinder; cells allowed 3, by default 3. Questions: none. Arnaud: 
- B1: "Computer battery". Questions: none. Arnaud: 

## Worksheet W1: "Linearity Worksheet" (WD1)

- Questions: none. Arnaud: 

| | C1 "MV" | C2 "/ .21" | C3 "Actual" | C4 "%" |
|---|---|---|---|---|
| Part | WP1 | WP2 | WP3 | WP4 |
| Questions |  |  |  |  |
| Arnaud |  |  |  |  |

## List L1: ? (Q2) (checklist, version 1, made from PROTEC, KISS)

Questions: Q2, Q30, Q40. Arnaud: 

| Row | Kind | Text | Typed | Limits and durations | Questions | Arnaud |
|---|---|---|---|---|---|---|
| R1 | header, field diver | "Diver:"<br>(as printed, PROTEC header "Diver:") |  |  |  |  |
| R2 | header, field date | "Date:"<br>(as printed, PROTEC header "Date:") |  |  |  |  |
| R3 | header, field location | "Dive Location:"<br>(changed, KISS header "DIVE LOCATION:"; why: capitals only at the start of each word, as the Protec header fields "Diver:" and "Date:") |  |  |  |  |
| R4 | header, field other | "Planned Depth:"<br>(changed, KISS header "PLANNED DEPTH:"; why: capitals only at the start of each word, as the Protec header fields "Diver:" and "Date:") | V1: number, ? (Q9), ? (Q10) |  | Q9, Q10, Q6 |  |
| R5 | header, field other | "Planned Set Point:"<br>(changed, KISS header "PLANNED SET POINT:"; why: capitals only at the start of each word, as the Protec header fields "Diver:" and "Date:") | V2: number, ? (Q7), ? (Q10) |  | Q7, Q10 |  |
| R6 | header, field other | "Today’s Dive Number:"<br>(changed, KISS header "TODAY’S DIVE NUMBER:"; why: capitals only at the start of each word, as the Protec header fields "Diver:" and "Date:") | V3: number, none, ? (Q10) |  | Q10, Q8 |  |
| R7 | header, field buddy | "Dive Buddy:"<br>(new; why: no form prints it; REQUIREMENTS.md lets any checklist have it) |  |  | Q5 |  |
| S1 | section | none | | | Q3 |  |
| R8 | step, tick mandatory | "Check that diluent/bailout system is in perfect working order"<br>(changed, KISS S1.1; printed "I have checked my diluent/bailout system and it is in perfect working order."; why: Protec style: an instruction, not a statement in the first person. No final full stop.) | nothing typed | no limit<br>no timer |  |  |
| R9 | step, tick mandatory | "Check that bailout system is appropriate for the planned dive depth of {V4} feet/meter"<br>(changed, KISS S1.2; printed "My bailout system is appropriate for the dive depth I am planning of, ________feet/meter."; why: Protec style: an instruction, not a statement in the first person. "the dive depth I am planning of," becomes "the planned dive depth of", without the comma. No final full stop.) | V4: number, ? (Q9), ? (Q10)<br>label none | V4: none<br>no timer | Q9, Q10, Q6 |  |
| R10 | step, tick mandatory | "Check age of sensors: {V5} months old"<br>(changed, KISS S1.3; printed "My sensors are ________ months old."; why: Protec style: an instruction, not a statement in the first person. A colon before the blank. No final full stop.) | V5: number, months, ? (Q10)<br>label none | V5: none<br>no timer | Q10, Q11 |  |
| R11 | step, tick mandatory, place ? (Q12) | "Turn on computer, note millivolts and fill in column 1 and 2 of Linearity Worksheet"<br>(changed, PROTEC S1.1; printed "Turn on computer, note millivolts and fill in coloumn 1 and 2 of Linearity Worksheet"; ? (Q12), KISS S1.4; printed "The millivolt readings on my sensors is: _____; _____; _____."; why: spelling of "coloumn") | fills W1 C1, C2 | no limit<br>no timer | Q12, Q31 |  |
| R12 | step, tick mandatory | "Check that PPO2 display uses {V6} batteries and they have {V7} hours left on them"<br>(changed, KISS S1.5; printed "My PPO2 display uses ________ batteries and they have ________ hours left on them."; why: Protec style: an instruction, not a statement in the first person. No final full stop.) | V6: text, none, ? (Q10)<br>label none<br>V7: number, h, ? (Q10)<br>label none | V6: none<br>V7: none<br>no timer | Q10, Q13 | That field is never going to be filled, it's useless. We should have a field to input the current voltage of the battery (like my manual addition on the Protec sheet). It's redundant with R20 (which is much better) |
| R13 | step, tick mandatory | "Analyse O2 cylinder: {V8}% O2"<br>(changed, KISS S1.6; printed "I have analysed my O2 cylinder and it has ________% O2"; why: Protec style: an instruction, not a statement in the first person. "and it has" becomes a colon before the blank.) | V8: number, %, ? (Q10)<br>label none | V8: none<br>no timer | Q10 |  |
| R14 | step, tick mandatory | "Note diluent in main diluent/bailout cylinder: {V9}. Analyse it and confirm what percentage of O2/Helium/Nitrogen it contains"<br>(changed, KISS S1.7; printed "I am diving with _______________ diluent in my main diluent/bailout cylinder. I have analysed it and have confirmed what percentage of O2/Helium/Nitrogen it contains."; why: Protec style: an instruction, not a statement in the first person. "I am diving with ___ diluent in my main diluent/bailout cylinder." becomes "Note diluent in main diluent/bailout cylinder: ___." No final full stop.) | V9: text, none, ? (Q10)<br>label none | V9: none<br>no timer | Q10, Q14 |  |
| R15 | step, tick ? (Q14) | "Note mix in secondary bailout cylinder: {V10}. Analyse it and confirm what percentage of O2/Helium/Nitrogen it contains"<br>(changed, KISS S1.8; printed "I am diving with _______________ mix in my secondary bailout cylinder. I have analysed it and have confirmed what percentage of O2/Helium/Nitrogen it contains."; why: Protec style: an instruction, not a statement in the first person. "I am diving with ___ mix in my secondary bailout cylinder." becomes "Note mix in secondary bailout cylinder: ___." No final full stop.) | V10: text, none, ? (Q10)<br>label none | V10: none<br>no timer | Q14, Q10 |  |
| R16 | step, tick ? (Q14) | "Note mix in third bailout cylinder: {V11}. Analyse it and confirm what percentage of O2/Helium/Nitrogen it contains"<br>(changed, KISS S1.9; printed "I am diving with _______________ mix in my third bailout cylinder. I have analysed it and have confirmed what percentage of O2/Helium/Nitrogen it contains."; why: Protec style: an instruction, not a statement in the first person. "I am diving with ___ mix in my third bailout cylinder." becomes "Note mix in third bailout cylinder: ___." No final full stop.) | V11: text, none, ? (Q10)<br>label none | V11: none<br>no timer | Q14, Q10 |  |
| R17 | step, tick ? (Q14) | "If using more cylinders, also write down the mixture, analyse them and confirm what percentage of O2/Helium/Nitrogen they contain"<br>(changed, KISS S1.10; printed "If I am using more cylinders I will also write down the mixture and ensure that I have analysed them and have confirmed what percentage of O2/Helium/Nitrogen they contain."; why: Protec style: an instruction, not a statement in the first person. "I will" becomes a comma and "and ensure that I have analysed them" becomes ", analyse them". No final full stop.) | nothing typed | no limit<br>no timer | Q14 |  |
| R18 | step, tick mandatory | "Check that absorbent has been used for {V12} hours, which means that there are {V13} hours left on it"<br>(changed, KISS S1.11; printed "My absorbent has been used for ________ hours, which means that I have ________ hours left on it."; why: Protec style: an instruction, not a statement in the first person. "I have" becomes "there are". No final full stop.) | V12: number, h, optional<br>label none<br>V13: number, h, optional<br>label none | V12: none<br>V13: none<br>no timer | Q15 |  |
| R19 | step, tick mandatory | "Check that dive computer is in perfect working order"<br>(changed, KISS S1.12; printed "My dive computer is in perfect working order."; why: Protec style: an instruction, not a statement in the first person. No final full stop.) | nothing typed | no limit<br>no timer |  |  |
| R20 | step, tick mandatory, place ? (Q16) | "Check voltage of computer battery (>1.25V)"<br>(as printed, PROTEC S1.2; ? (Q16), KISS S1.13; printed "The battery voltage on my computer is ________.") | V14: battery B1, V, optional<br>label ? (Q18) | printed "(>1.25V)" →<br>V14: warning when ? (Q17) 1.25 V<br>no timer | Q16, Q18, Q17 |  |
| R21 | step, tick mandatory | "Check that you and your buddy have practiced bailout procedures and understand what to do in an emergency"<br>(changed, KISS S1.14; printed "My buddy and I have practiced bailout procedures and understand what to do in an emergency."; why: Protec style: an instruction, not a statement in the first person. "My buddy and I" becomes "you and your buddy". No final full stop.) | nothing typed | no limit<br>no timer |  |  |
| R22 | step, tick mandatory | "Note surface interval before this dive: {V15}"<br>(changed, KISS S1.15; printed "My surface interval before this dive is ________."; why: Protec style: an instruction, not a statement in the first person. A colon before the blank. No final full stop.) | V15: ? (Q19)<br>label none | V15: none<br>no timer | Q19, Q10 |  |
| R23 | step, tick mandatory | "Note CNS before this dive: {V16}"<br>(changed, KISS S1.16; printed "My CNS before this dive is ________."; why: Protec style: an instruction, not a statement in the first person. A colon before the blank. No final full stop.) | V16: number, ? (Q19), ? (Q10)<br>label none | V16: none<br>no timer | Q19, Q10 |  |
| R24 | step, tick mandatory | "Note weight used: {V17} lb/kg"<br>(changed, KISS S1.17; printed "I am using ________ lb/kg of weight."; why: Protec style: an instruction, not a statement in the first person. "I am using ___ lb/kg of weight." becomes "Note weight used: ___ lb/kg". No final full stop.) | V17: number, ? (Q9), ? (Q10)<br>label none | V17: none<br>no timer | Q9, Q10 |  |
| R25 | step, tick mandatory | "Pack scrubber canisters, put screens in place"<br>(as printed, PROTEC S1.3) | nothing typed | no limit<br>no timer |  |  |
| R26 | step, tick mandatory | "Inspect and lube canister o-rings"<br>(as printed, PROTEC S1.4) | nothing typed | no limit<br>no timer |  |  |
| R27 | step, tick mandatory | "Install heads with proper tower alignments"<br>(as printed, PROTEC S1.5) | nothing typed | no limit<br>no timer |  |  |
| R28 | step, tick mandatory | "Inspect and lube counterlung o-rings, mount counterlung"<br>(as printed, PROTEC S1.6) | nothing typed | no limit<br>no timer |  |  |
| R29 | step, tick mandatory | "Attach towers, secure with plastic clip, attach top boltsnaps to harness"<br>(as printed, PROTEC S1.7) | nothing typed | no limit<br>no timer |  |  |
| R30 | step, tick mandatory | "Inspect and lube loop o-rings. Install loop to towers (verify EXHALE goes to RIGHT tower, and bayonets are closed)"<br>(as printed, PROTEC S1.9) | nothing typed | no limit<br>no timer |  |  |
| R31 | step, tick mandatory | "Mount O2, properly route hose and 1st stage. Leave tank off."<br>(as printed, PROTEC S1.10) | nothing typed | no limit<br>no timer |  |  |
| R32 | note | "This pre‐dive check should be done after your unit has been assembled, your scrubber canister filled, lungs attached, all fittings/hoses checked & secure, etc. It should be done prior to entering the water."<br>(as printed, KISS other "This pre‐dive check should be done after your unit has been assembled, your scrubber canister filled, lungs attached, all fittings/hoses checked & secure, etc. It should be done prior to entering the water."; why: printed at the top of the second KISS sheet, which starts here) |  |  |  |  |
| R33 | step, tick mandatory, place ? (Q36) | "Inspect mouthpiece, and perform mushroom valve check"<br>(as printed, PROTEC S1.8; ? (Q20), KISS S2.1; printed "I have ensured that the Valve Disks (mushroom valves) on the Valve Plates are flat and smooth. I have done a BOV/DSV positive and negative diaphragm test to ensure that they are sealing properly. I have also ensured that they have been installed correctly and the gas flow is going in the correct direction, left to right.") | nothing typed | no limit<br>no timer | Q20, Q36 |  |
| R34 | step, tick mandatory | "Perform breathing hose positive and negative pressure test to ensure that loop hoses are not damaged"<br>(changed, KISS S2.2; printed "I have done a breathing hose positive and negative pressure test to ensure that my loop hoses are not damaged."; why: Protec style: an instruction, not a statement in the first person. No final full stop.) | nothing typed | no limit<br>no timer |  |  |
| R35 | step, tick mandatory, negative check, place ? (Q21) | "Perform negative check on air (should hold .18/.19)"<br>(as printed, PROTEC S1.11; ? (Q21), KISS S2.3; printed "I have done a negative pressure test on the fully assembled KISS rebreather and it maintains full vacuum pressure.") | ? (Q22) | printed "(should hold .18/.19)" →<br>? (Q22)<br>printed "it maintains full vacuum pressure" →<br>? (Q34)<br>timer 60 s, maximum, the diver cannot keep going | Q21, Q22, Q34 |  |
| ↳ R36 | note | "(Longer is not necessary and will damage the diaphragm.)"<br>(as printed, M1; why: shown with the timer of the negative check) |  |  |  |  |
| R37 | step, tick mandatory, positive check, place ? (Q24) | "Perform positive check. Check that cells maintain above 1.00"<br>(as printed, PROTEC S1.13; ? (Q23), KISS S2.4 part "I have done a positive pressure test on the fully assembled KISS rebreather and it maintains full pressure.") | ? (Q22) | printed "Check that cells maintain above 1.00" →<br>? (Q22)<br>printed "it maintains full pressure" →<br>? (Q34)<br>timer: the default duration, the diver may keep going | Q23, Q24, Q22, Q34 |  |
| R38 | step, tick mandatory | "Ensure that counterlung is properly positioned and not twisted or restricted in any way"<br>(changed, KISS S2.4 part "I have ensured that the counterlung's are properly positioned and not twisted or restricted in any way."; why: Protec style: an instruction, not a statement in the first person. One counterlung, since the Sidewinder has a single counterlung: "the counterlung's are" becomes "counterlung is". No final full stop.) | nothing typed | no limit<br>no timer | Q23 |  |
| R39 | step, tick mandatory | "Turn displays on"<br>(changed, KISS S2.5; printed "I have turned my displays on."; why: Protec style: an instruction, not a statement in the first person. No final full stop.) | nothing typed | no limit<br>no timer | Q25, Q38 |  |
| R40 | step, tick mandatory | "Connect diluent/bailout cylinder to rebreather. Verify that the cylinder is full: {V18} PSI/BAR. Check the pressure gauge for any sign of leakage of diluent in the system. Ensure that the ADV and the bailout regulator are working correctly. (The diluent gas used is appropriate for the planned dive)"<br>(changed, KISS S2.6; printed "I’ve connected my diluent/bailout cylinder to my rebreather. I have verified that the cylinder is full. It has________ PSI/BAR in it. I’ve checked the pressure gauge for any sign of leakage of diluent in the system. I’ve ensured that the ADV and the bailout regulator are working correctly. (The diluent gas I am using is appropriate for the dive that I am planning)"; why: Protec style: instructions, not statements in the first person. "It has___ PSI/BAR in it." becomes a colon before the blank. "(The diluent gas I am using is appropriate for the dive that I am planning)" becomes "(The diluent gas used is appropriate for the planned dive)".) | V18: number, bar, ? (Q10)<br>label none | V18: none<br>printed "I have verified that the cylinder is full." →<br>? (Q34)<br>no timer | Q10, Q34, Q9, Q38 |  |
| R41 | step, tick mandatory | "Open the oxygen valve and check that the cylinder is full: {V19} PSI/BAR. Ensure that the manual add valve is working by pushing the button and watching the displays, while breathing on the unit. Also, ensure that the constant flow is working by listening for the flow"<br>(changed, KISS S2.7; printed "I’ve opened the oxygen valve and checked that the cylinder is full. It has ________ PSI/BAR in it. I’ve ensured that the manual add valve is working by pushing the button and watching the displays, while breathing on the unit. Also, I’ve ensured that the constant flow is working by listening for the flow."; why: Protec style: instructions, not statements in the first person. "It has ___ PSI/BAR in it." becomes a colon before the blank. No final full stop.) | V19: number, bar, ? (Q10)<br>label none | V19: none<br>printed "checked that the cylinder is full." →<br>? (Q34)<br>no timer | Q10, Q34, Q9, Q24, Q38 |  |
| R42 | step, tick mandatory, place ? (Q26) | "Open mouthpiece slightly, flush with oxygen. Monitor cells for smooth, even increases. Calibrate if necessary. Fill column 3 and 4 of Linearity worksheet"<br>(changed, PROTEC S1.12; printed "Open mouthpiece slightly, flush with oxygen. Monitor cells for smooth, even increases. Calibrate if necessary. Fill coloumn 3 and 4 of Linearity worksheet"; ? (Q26), KISS S2.8 part "I’ve calibrated the sensors in oxygen."; why: spelling of "coloumn") | fills W1 C3, C4 | no limit<br>no timer | Q26, Q31, Q24 |  |
| R43 | step, tick mandatory | "Verify the sensor readings in air"<br>(changed, KISS S2.8 part "I have verified the sensor readings in air."; why: Protec style: an instruction, not a statement in the first person. No final full stop.) | nothing typed | no limit<br>no timer | Q26 |  |
| R44 | step, tick mandatory, place ? (Q37) | "Open mouthpiece to put loop to ambient pressure, close DSV"<br>(as printed, PROTEC S1.14) | nothing typed | no limit<br>no timer | Q37 |  |
| R45 | step, tick mandatory | "Ensure that the size of bail‐out gas cylinder is adequate for the planned dive, that it is full and that the regulator is working correctly. Also ensure that wing and drysuit inflation are working correctly"<br>(changed, KISS S2.9; printed "I’ve ensured that the size of my bail‐out gas cylinder is adequate for the dive that I am planning, that it is full and that the regulator is working correctly. I have also ensured that my wing and drysuit inflation are working correctly."; why: Protec style: instructions, not statements in the first person. "the dive that I am planning" becomes "the planned dive". No final full stop.) | nothing typed | printed "that it is full" →<br>? (Q34)<br>no timer | Q34, Q38 |  |
| R46 | step, tick ? (Q27), ? (Q27) | "Pre‐breathe the KISS rebreather for at least 5 minutes before entering the water"<br>(changed, KISS S2.10; printed "I have pre‐breathed my KISS rebreather for at least 5 minutes before entering the water."; why: Protec style: an instruction, not a statement in the first person. "my KISS rebreather" becomes "the KISS rebreather". No final full stop.) | nothing typed | no limit<br>printed "for at least 5 minutes"<br>timer 5 min, minimum, keep going ? (Q28) | Q27, Q28, Q38 |  |
| R47 | ? (Q29) | "Double check that oxygen and diluent cylinders are open, that displays are on, and that computer is properly programmed before entering the water"<br>(changed, KISS S2.11; printed "I will double check that my oxygen and diluent cylinders are open, that my displays are on, and my computer is properly programmed before I enter the water."; why: Protec style: an instruction, not a statement in the first person. "and my computer" becomes "and that computer", and "before I enter the water" becomes "before entering the water". No final full stop.) |  |  | Q29, Q38 |  |
| R48 | reminder | "Once in the water, do a bubble check with buddy to double check that there are no leaks in the system"<br>(changed, KISS S2.12; printed "Once in the water, I will do a bubble check with my buddy to double check that there are no leaks in my system."; why: Protec style, without "I" and "my": "my system" becomes "the system". No final full stop. Shown without a tick, since it happens in the water.) |  |  |  |  |
| R49 | note | "The diluent tank is NOT an adequate gas supply for emergency situations."<br>(as printed, KISS other "The diluent tank is NOT an adequate gas supply for emergency situations."; why: printed in red under the last item of the second KISS sheet) |  |  |  |  |

## Source items that are not a row

| Id | Item | Kept | Questions | Arnaud |
|---|---|---|---|---|
| N1 | KISS header "NAME:" | ? (Q4) | Q4 |  |
| N2 | KISS header "DATE:" | ? (Q4) | Q4 |  |
| N3 | KISS other "INITIALS" | ? (Q32) | Q32 |  |
| N7 | KISS other "↓" | ? (Q32) | Q32 |  |
| N4 | PROTEC other "PROTEC DIVE CENTERS" | ? (Q39) | Q39 |  |
| N5 | KISS other "53" | ? (Q39) | Q39 |  |
| N6 | KISS other "54" | ? (Q39) | Q39 |  |

## Questions for Arnaud: still open (26)

### Q1 (about KISS)

Which document name does the "About" tab show for the KISS source? (a) "Predive Checklist"; (b) the title of the manual; (c) both.
- PRINTED KISS other "Predive Checklist"
- MANUAL M5
- REQ "The Sidewinder pre-configured checklist merges the Protec sheet with the manufacturer's own "Predive Checklist" (KISS manual R.5)."
- REQ "That tab also names the manufacturer's document and revision the checklist was made from."
- Answered, and "? (Q1)" is still written in: Source KISS
- Arnaud: c

### Q2 (about L1)

Which title for the merged list? (a) the Protec title; (b) "Predive Checklist"; (c) your words.
- PRINTED PROTEC other "Protec Sidewinder Checklist (Adapted from Edd Sorenson)"
- PRINTED KISS other "Predive Checklist"
- REQ "It is one merged list."
- Answered, and "? (Q2)" is still written in: L1
- Arnaud: b

### Q4 (about N1, N2)

Are the KISS header fields "NAME:" and "DATE:" the same fields as the Protec "Diver:" and "Date:" (R1, R2)? Yes or no.
- PRINTED KISS header "NAME:"
- PRINTED KISS header "DATE:"
- PRINTED PROTEC header "Diver:"
- PRINTED PROTEC header "Date:"
- Answered, and "? (Q4)" is still written in: N1, N2
- Arnaud: Yes

### Q7 (about R5)

Which unit for the "PLANNED SET POINT:"? The form prints none.
- PRINTED KISS header "PLANNED SET POINT:"
- Answered, and "? (Q7)" is still written in: R5
- Arnaud: bar (the setpoint is the PO2 a hCCR or eCCR automatically maintain, the commonly accepted value is 1.3)

### Q9 (about R4, R9, R24, R40, R41)

Depths and pressures are decided by the sentence quoted below. Two points are left. (a) Weight (R24): kg, lb, or by the Metric/Imperial setting? (b) The texts print "feet/meter" (R9), "lb/kg" (R24) and "PSI/BAR" (R40, R41): keep these words, or show only the unit used? The depth fields (V1, V4) keep this question mark only because the sheet cannot write metres or feet yet: nothing to answer for them.
- REQ "In the first version every pressure is typed and shown in bar, also in Imperial: the Imperial setting only changes depths to feet."
- PRINTED KISS S1.2 "feet/meter"
- PRINTED KISS S1.17 "lb/kg of weight."
- PRINTED KISS S2.6 "PSI/BAR in it."
- Answered, and "? (Q9)" is still written in: R4, R9, R24
- Arnaud: a) by the Metric/Imperial setting. b) Only the unit used. The exception being PO2 that is always in bar or other exceptions that we previously defined.

### Q10 (about R4, R5, R6, R9, R10, R12, R13, R14, R15, R16, R22, R23, R24, R40, R41)

For each value of these rows: must the diver write it to complete the checklist (required), or not (optional)?
- Waits for F16
- Answered, and "? (Q10)" is still written in: R4, R5, R6, R9, R10, R12, R13, R14, R15, R16, R23, R24, R40, R41
- Arnaud: Optional: R4, R5, R6, R16, R22, R23. The others are mandatory.

### Q12 (about R11)

Is the KISS item "The millivolt readings on my sensors is: _____; _____; _____." the same step as the first Protec step (millivolts in air, columns 1 and 2)? If yes: one row, with the Protec words, at this place. Yes or no.
- PRINTED KISS S1.4 "The millivolt readings on my sensors is: _____; _____; _____."
- PRINTED PROTEC S1.1 "Turn on computer, note millivolts and fill in coloumn 1 and 2 of Linearity Worksheet"
- REQ "The style is that of Protec, and when both documents have the same step the Protec words are kept."
- REQ "When the two documents order things differently the KISS order leads, except for the gases, where the Protec order makes more sense: the millivolts in air first, then the oxygen flush."
- Answered, and "? (Q12)" is still written in: R11
- Arnaud: Yes

### Q14 (about R14, R15, R16, R17)

(a) Are the steps for the secondary and third bailout cylinders (R15, R16) and for more cylinders (R17) optional? (b) R17 prints no blank: add a text field for the other mixtures? Yes or no for each.
- PRINTED KISS S1.10 "If I am using more cylinders I will also write down the mixture and ensure that I have analysed them and have confirmed what percentage of O2/Helium/Nitrogen they contain."
- REQ "a checklist can be completed with a step left unanswered if and only if that step is marked optional."
- REQ "A step that is not optional cannot be skipped."
- Answered, and "? (Q14)" is still written in: R15, R16, R17
- Arnaud: a) yes b) yes for each

### Q16 (about R20)

Is the KISS item "The battery voltage on my computer is ________." the same step as the Protec "Check voltage of computer battery (>1.25V)"? If yes: one row, with the Protec words and the voltage field, at this place. Yes or no.
- PRINTED KISS S1.13 "The battery voltage on my computer is ________."
- PRINTED PROTEC S1.2 "Check voltage of computer battery (>1.25V)"
- REQ "The Sidewinder checklist gets a real field for the computer battery voltage (for statistics purposes). Ticking the box is mandatory and recording the measured voltage is optional."
- REQ "The style is that of Protec, and when both documents have the same step the Protec words are kept."
- Answered, and "? (Q16)" is still written in: R20
- Arnaud: Yes

### Q17 (about R20)

Is a voltage of exactly 1.25 V a warning?
- PRINTED PROTEC S1.2 "(>1.25V)"
- Waits for F2
- Answered, and "? (Q17)" is still written in: R20
- Arnaud: Yes a warning (orange)

### Q18 (about R20)

Which label, if any, does the voltage field show?
- Waits for F6
- Answered, and "? (Q18)" is still written in: R20
- Arnaud: none

### Q19 (about R22, R23)

(a) Surface interval (R22): a free text, or a duration in hours and minutes? (b) CNS (R23): which unit? The form prints none.
- PRINTED KISS S1.15 "My surface interval before this dive is ________."
- PRINTED KISS S1.16 "My CNS before this dive is ________."
- Answered, and "? (Q19)" is still written in: R22, R23
- Arnaud: a) duration in hours and minutes. b) It is a percentage (example: "My CNS before this dive is 50%)

### Q20 (about R33)

Is the KISS item on the valve disks (flat and smooth, diaphragm test, gas flow left to right) the same step as the Protec "Inspect mouthpiece, and perform mushroom valve check"? Yes: one row with the Protec words (R33), the KISS words are not shown, and its place is Q36. No: two rows, each at the place of its own document. Yes or no.
- PRINTED KISS S2.1 "I have ensured that the Valve Disks (mushroom valves) on the Valve Plates are flat and smooth. I have done a BOV/DSV positive and negative diaphragm test to ensure that they are sealing properly. I have also ensured that they have been installed correctly and the gas flow is going in the correct direction, left to right."
- PRINTED PROTEC S1.8 "Inspect mouthpiece, and perform mushroom valve check"
- REQ "The style is that of Protec, and when both documents have the same step the Protec words are kept."
- Answered, and "? (Q20)" is still written in: R33
- Arnaud: Yes they are the same step (Protec wording is better)

### Q21 (about R35)

Is the KISS item "I have done a negative pressure test on the fully assembled KISS rebreather and it maintains full vacuum pressure." the same step as the Protec "Perform negative check on air (should hold .18/.19)"? If yes: one row with the Protec words, here in the second KISS sheet, and "maintains full vacuum pressure" is not shown. Yes or no.
- PRINTED KISS S2.3 "I have done a negative pressure test on the fully assembled KISS rebreather and it maintains full vacuum pressure."
- PRINTED PROTEC S1.11 "Perform negative check on air (should hold .18/.19)"
- REQ "The style is that of Protec, and when both documents have the same step the Protec words are kept."
- Answered, and "? (Q21)" is still written in: R35
- Arnaud: Yes

### Q22 (about R35, R37)

These two steps print a PO2 limit and no blank. (a) A tick only; (b) one field to record the PO2; (c) one field per cell. With (b) or (c): which values raise a warning?
- PRINTED PROTEC S1.11 "(should hold .18/.19)"
- PRINTED PROTEC S1.13 "Check that cells maintain above 1.00"
- REQ "More generally, when a checklist prints a limit but no blank to write the value (JJ intermediate pressures, rEvo and FX CCR battery voltages), the pre-configured checklist adds a field to record the value."
- REQ "in the Sidewinder checklist, the PO2 during the negative check should hold around 0.18 or 0.19 bar."
- ANSWER PROTEC "bar (PO2 is always in bar even for people using imperial units. It represent the partial pressure of oxygen in the breathing mix)."
- REQ "a value outside a range printed by a checklist is a warning also for battery voltages, intermediate pressures and PO2."
- Answered, and "? (Q22)" is still written in: R35, R37
- Arnaud: a

### Q23 (about R37, R38)

(a) Is the first KISS sentence "I have done a positive pressure test on the fully assembled KISS rebreather and it maintains full pressure." the same step as the Protec "Perform positive check. Check that cells maintain above 1.00"? If yes: one row with the Protec words (R37), and "it maintains full pressure" is not shown. (b) The KISS item is drafted as two rows: its first sentence in R37, its second in R38. Keep two rows? Yes or no for each.
- PRINTED KISS S2.4 "I have done a positive pressure test on the fully assembled KISS rebreather and it maintains full pressure. I have ensured that the counterlung's are properly positioned and not twisted or restricted in any way."
- PRINTED PROTEC S1.13 "Perform positive check. Check that cells maintain above 1.00"
- REQ "The style is that of Protec, and when both documents have the same step the Protec words are kept."
- ANSWER P13
- Answered, and "? (Q23)" is still written in: R37
- Arnaud: a) Yes. b) Yes. Additional information: the positive check from Protec does not cover the counter lung not being twisted, it's actually a good step to have.

### Q24 (about R37, R41, R42)

Where does the positive check (R37) go? KISS puts it before the oxygen is opened (R41). Protec puts it after the oxygen flush (R42) and checks that the cells stay "above 1.00". (a) As drafted, after R36 (KISS order); (b) right after R42; (c) right after R43. R38 and R43 do not move. The place of R44 is Q37.
- PRINTED PROTEC S1.13 "Perform positive check. Check that cells maintain above 1.00"
- PRINTED KISS S2.7 "I’ve opened the oxygen valve"
- MANUAL M9
- REQ "When the two documents order things differently the KISS order leads, except for the gases, where the Protec order makes more sense: the millivolts in air first, then the oxygen flush."
- Answered, and "? (Q24)" is still written in: R37
- Arnaud: b (Protec order makes a lot more sense: after the O2 flush, we know the gas inside the loop)

### Q26 (about R42, R43)

(a) Is the KISS "I’ve calibrated the sensors in oxygen." the same step as the Protec oxygen flush (R42)? If yes: one row with the Protec words. (b) The KISS item is drafted as two rows: its first sentence in R42, its second ("I have verified the sensor readings in air.") as its own step R43, after the flush. Keep two rows? Yes or no for each.
- PRINTED KISS S2.8 "I’ve calibrated the sensors in oxygen. I have verified the sensor readings in air."
- PRINTED PROTEC S1.12 "Open mouthpiece slightly, flush with oxygen. Monitor cells for smooth, even increases. Calibrate if necessary. Fill coloumn 3 and 4 of Linearity worksheet"
- REQ "When the two documents order things differently the KISS order leads, except for the gases, where the Protec order makes more sense: the millivolts in air first, then the oxygen flush."
- ANSWER P13
- Answered, and "? (Q26)" is still written in: R42
- Arnaud: a) Yes (Keep Protec word only). b) No. Additional information: the procedure is to flush the loop with oxygen and monitor the cell (smooth increase). When it's stable we perform we make sure that the reading is ok or we calibrate the sensors in pure oxygen. Then we do the positive pressure check. I honnestly don't like KISS procedure, it's misleading. For things that are in both checklist, Protec's one should have the priority.

### Q27 (about R46)

Is this row the pre-breathe of REQUIREMENTS.md, whose tick may stay empty when the checklist is completed? Yes or no.
- PRINTED KISS S2.10 "I have pre‐breathed my KISS rebreather for at least 5 minutes before entering the water."
- REQ "The step can stay unticked when the checklist is completed"
- REQ "The pre-breathe is different: it is a full 5 minutes of breathing and monitoring just before entering the water (final ok check)."
- Answered, and "? (Q27)" is still written in: R46
- Arnaud: Yes

### Q28 (about R46)

When the timer reaches 5 minutes, may the diver let it run on?
- PRINTED KISS S2.10 "for at least 5 minutes"
- Waits for F17
- Answered, and "? (Q28)" is still written in: R46
- Arnaud: Yes

### Q29 (about R47)

This check is done just before entering the water. (a) A step with a tick; (b) a reminder in place, without a tick.
- PRINTED KISS S2.11 "I will double check that my oxygen and diluent cylinders are open, that my displays are on, and my computer is properly programmed before I enter the water."
- REQ "steps that happen at or after entering the water are shown as a reminder only."
- REQ "A reminder that is one step inside a checklist, such as the FX CCR pre-jump drill, is shown in place, without a tick."
- Answered, and "? (Q29)" is still written in: R47
- Arnaud: b

### Q32 (about N3, N7)

The KISS sheets print a column "INITIALS", with an arrow pointing down, and a blank for initials before each item. Is the tick of each step enough, with no initials? Yes or no.
- PRINTED KISS other "INITIALS"
- REQ "every step of a checklist becomes a tick in the application, also when the paper form prints no tick box."
- REQ "No one checks if you wrongfully tick a box on a paper checklist either: that is the diver's responsibility."
- Answered, and "? (Q32)" is still written in: N3, N7
- Arnaud: Yes

### Q34 (about R35, R37, R40, R41, R45)

These rows print a state and no number: "maintains full vacuum pressure" (R35), "maintains full pressure" (R37), "the cylinder is full" (R40, R41), "that it is full" (R45). (a) Words to confirm only, no warning; (b) for R40 and R41, a minimum pressure in bar that raises a warning: which?
- PRINTED KISS S2.3 "it maintains full vacuum pressure"
- PRINTED KISS S2.4 "it maintains full pressure"
- PRINTED KISS S2.6 "I have verified that the cylinder is full."
- PRINTED KISS S2.7 "checked that the cylinder is full."
- PRINTED KISS S2.9 "that it is full"
- REQ "a value outside a range printed by a checklist is a warning also for battery voltages, intermediate pressures and PO2."
- Answered, and "? (Q34)" is still written in: R35, R37, R40, R41, R45
- Arnaud: a

### Q36 (about R33)

Where does R33 (the mouthpiece and mushroom valve check) go? (a) As drafted: first row of the second KISS sheet, the place of the KISS item; (b) in the Protec assembly, between R29 and R30, the place of the Protec step.
- REQ "When the two documents order things differently the KISS order leads, except for the gases, where the Protec order makes more sense: the millivolts in air first, then the oxygen flush."
- REQ "The Protec assembly steps go between the two sheets of the KISS checklist, whose second sheet is done on the assembled unit."
- Answered, and "? (Q36)" is still written in: R33
- Arnaud: b

### Q37 (about R44)

Protec prints "Open mouthpiece to put loop to ambient pressure, close DSV" (R44) right after the positive check. KISS has no such step. Where does R44 go? (a) As drafted, after R43; (b) right after R37, wherever R37 goes.
- PRINTED PROTEC S1.14 "Open mouthpiece to put loop to ambient pressure, close DSV"
- PRINTED PROTEC S1.13 "Perform positive check. Check that cells maintain above 1.00"
- Answered, and "? (Q37)" is still written in: R44
- Arnaud: a (the Protec style)

### Q39 (about N4, N5, N6)

Not shown in the application, as drafted: the Protec logo "PROTEC DIVE CENTERS" (N4) and the KISS page numbers "53" and "54" (N5, N6). Leave them out? Yes or no.
- PRINTED PROTEC other "PROTEC DIVE CENTERS"
- PRINTED KISS other "53"
- PRINTED KISS other "54"
- Answered, and "? (Q39)" is still written in: N4, N5, N6
- Arnaud: Yes

## Questions for Arnaud: answered (12)

| Question | About | His answer |
|---|---|---|
| Q3 | S1 | a |
| Q5 | R7 | Yes |
| Q6 | R4, R9 | Yes |
| Q8 | R6 | a (it's important for successive dives and decompression but we don't have to manage it) |
| Q11 | R10 | c |
| Q13 | R12 | Yes |
| Q15 | R18 | b |
| Q25 | R39 | a |
| Q30 | L1 | I answered in Q10 |
| Q31 | R11, R42 | a) Yes. b) Orange (it should not happen but could) |
| Q38 | R39, R40, R41, R45, R46, R47 | None they are ok |
| Q40 | L1, R1, R2, R3, R4, R5, R6, R7 | Yes |
