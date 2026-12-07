Generated from sidewinder.md by tools/content/sheet.py view. A reading copy: the sheet is the source, nothing reads this file back, and it holds nothing that is not in the sheet, with one exception: whether a general question that a question waits for is answered, and that answer, come from docs/step-7/questions-for-arnaud.md.

# Content sheet: Sidewinder

## Sources

| Key | Document | Revision | Transcription | Questions | Arnaud |
|---|---|---|---|---|---|
| PROTEC | "Protec Sidewinder Checklist (Adapted from Edd Sorenson)" | none printed | docs/step-1/templates/sidewinder.md |  |  |
| KISS | "Predive Checklist, ORCA SPIRIT ‐ SPIRIT LTE ‐ SPIRIT SIDEWINDER MANUAL" | "MSL 72.161 Jetsam/Orca Spirit manual R.5" | docs/step-5/research/sidewinder/kiss-predive-checklist.md |  |  |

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
| Limits | ? (Q45) when above 13 mV (exactly 13 mV: ? (Q46)) |  | warning when above 60 mV (exactly 60 mV: ? (Q46)) |  |
| Questions | Q45, Q46 |  | Q46 |  |
| Arnaud |  |  |  |  |

## List L1: "Predive Checklist" (checklist, version 1, made from PROTEC, KISS)

Questions: Q30, Q40. Arnaud: 

| Row | Kind | Text | Typed | Limits and durations | Questions | Arnaud |
|---|---|---|---|---|---|---|
| R1 | header, field diver | "Diver:"<br>(as printed, PROTEC header "Diver:"; merged, KISS header "NAME:"; why: the KISS header field "NAME:" is the same field: one field with the Protec words) |  |  |  |  |
| R2 | header, field date | "Date:"<br>(as printed, PROTEC header "Date:"; merged, KISS header "DATE:"; why: the KISS header field "DATE:" is the same field: one field with the Protec words) |  |  |  |  |
| R3 | header, field location | "Dive Location:"<br>(changed, KISS header "DIVE LOCATION:"; why: capitals only at the start of each word, as the Protec header fields "Diver:" and "Date:") |  |  |  |  |
| R4 | header, field other | "Planned Depth:"<br>(changed, KISS header "PLANNED DEPTH:"; why: capitals only at the start of each word, as the Protec header fields "Diver:" and "Date:") | V1: number, m or ft, ? (Q41) (in m or ft, as the Metric or Imperial setting says) |  | Q41, Q6 |  |
| R5 | header, field other | "Planned Set Point:"<br>(changed, KISS header "PLANNED SET POINT:"; why: capitals only at the start of each word, as the Protec header fields "Diver:" and "Date:") | V2: number, bar, optional |  |  |  |
| R6 | header, field other | "Today’s Dive Number:"<br>(changed, KISS header "TODAY’S DIVE NUMBER:"; why: capitals only at the start of each word, as the Protec header fields "Diver:" and "Date:") | V3: number, none, optional |  | Q8 |  |
| R7 | header, field buddy | "Dive Buddy:"<br>(new; why: no form prints it; REQUIREMENTS.md lets any checklist have it, and it is added to this checklist) |  |  | Q5 |  |
| S1 | section | none | | | Q3 |  |
| R8 | step, tick mandatory | "Check that diluent/bailout system is in perfect working order"<br>(changed, KISS S1.1; printed "I have checked my diluent/bailout system and it is in perfect working order."; why: Protec style: an instruction, not a statement in the first person. No final full stop.) | nothing typed | no limit<br>no timer |  |  |
| R9 | step, tick mandatory | "Check that bailout system is appropriate for the planned dive depth of {V1}"<br>(changed, KISS S1.2; printed "My bailout system is appropriate for the dive depth I am planning of, ________feet/meter."; why: Protec style: an instruction, not a statement in the first person. "the dive depth I am planning of," becomes "the planned dive depth of", without the comma. The printed units "feet/meter" are not in the text: only the unit used is shown, and the depth follows the Metric/Imperial setting. The blank is the planned depth of the header (R4): one value, typed once, shown here. No final full stop.) | shows {V1}, the value of the header R4<br>nothing typed | no limit<br>no timer | Q6, Q41 |  |
| R10 | step, tick mandatory | "Check age of sensors"<br>(changed, KISS S1.3; printed "My sensors are ________ months old."; why: Protec style: an instruction, not a statement in the first person. The diver types no age: the application shows the age of each cell from its installation date, in a field under the sentence, so the sentence holds no blank and "months old" is not in it. No final full stop.) | V5: cell age from installation, months, filled by the application, per cell (not typed: the application shows the age of each cell from its installation date)<br>label none | V5: none<br>no timer | Q11 |  |
| R11 | step, tick mandatory | "Turn on computer, note millivolts and fill in column 1 and 2 of Linearity Worksheet"<br>(changed, PROTEC S1.1; printed "Turn on computer, note millivolts and fill in coloumn 1 and 2 of Linearity Worksheet"; merged, KISS S1.4; printed "The millivolt readings on my sensors is: _____; _____; _____."; merged, KISS S2.5; printed "I have turned my displays on."; why: spelling of "coloumn". The KISS item on the millivolt readings is the same step: one row with the Protec words, at this place. The KISS item "I have turned my displays on." is the same step as "Turn on computer": it is not a row of its own.) | fills W1 C1, C2 | no limit<br>no timer | Q31 |  |
| ↳ R50 | note | "Range of the KISS manual in air: 9 to 13 mV"<br>(new; why: the range of the KISS manual for the millivolts in air (M6, "between 9 and 13"), shown with the step where they are noted. New words: the sentence of the manual is cut before its subject, so it would start in lower case, and it adds the calibration in both gases, which is not the range. No final full stop.) |  |  |  |  |
| R12 | step, tick mandatory | "Check that PPO2 display uses {V6} batteries and they have {V7} hours left on them"<br>(changed, KISS S1.5; printed "My PPO2 display uses ________ batteries and they have ________ hours left on them."; why: Protec style: an instruction, not a statement in the first person. No final full stop.) | V6: text, none, ? (Q10)<br>label none<br>V7: number, h, ? (Q10)<br>label none | V6: none<br>V7: none<br>no timer | Q10, Q13 | That field is never going to be filled, it's useless. We should have a field to input the current voltage of the battery (like my manual addition on the Protec sheet). It's redundant with R20 (which is much better) |
| R13 | step, tick mandatory | "Analyse O2 cylinder: {V8}% O2"<br>(changed, KISS S1.6; printed "I have analysed my O2 cylinder and it has ________% O2"; why: Protec style: an instruction, not a statement in the first person. "and it has" becomes a colon before the blank.) | V8: number, %, required<br>label none | V8: none<br>no timer |  |  |
| R14 | step, tick mandatory | "Note diluent in main diluent/bailout cylinder: {V9}. Analyse it and confirm what percentage of O2/Helium/Nitrogen it contains"<br>(changed, KISS S1.7; printed "I am diving with _______________ diluent in my main diluent/bailout cylinder. I have analysed it and have confirmed what percentage of O2/Helium/Nitrogen it contains."; why: Protec style: an instruction, not a statement in the first person. "I am diving with ___ diluent in my main diluent/bailout cylinder." becomes "Note diluent in main diluent/bailout cylinder: ___." No final full stop.) | V9: text, none, required<br>label none | V9: none<br>no timer | Q14 |  |
| R15 | step, tick optional | "Note mix in secondary bailout cylinder: {V10}. Analyse it and confirm what percentage of O2/Helium/Nitrogen it contains"<br>(changed, KISS S1.8; printed "I am diving with _______________ mix in my secondary bailout cylinder. I have analysed it and have confirmed what percentage of O2/Helium/Nitrogen it contains."; why: Protec style: an instruction, not a statement in the first person. "I am diving with ___ mix in my secondary bailout cylinder." becomes "Note mix in secondary bailout cylinder: ___." No final full stop.) | V10: text, none, required<br>label none | V10: none<br>no timer |  |  |
| R16 | step, tick optional | "Note mix in third bailout cylinder: {V11}. Analyse it and confirm what percentage of O2/Helium/Nitrogen it contains"<br>(changed, KISS S1.9; printed "I am diving with _______________ mix in my third bailout cylinder. I have analysed it and have confirmed what percentage of O2/Helium/Nitrogen it contains."; why: Protec style: an instruction, not a statement in the first person. "I am diving with ___ mix in my third bailout cylinder." becomes "Note mix in third bailout cylinder: ___." No final full stop.) | V11: text, none, optional<br>label none | V11: none<br>no timer |  |  |
| R17 | step, tick optional | "If using more cylinders, also write down the mixture, analyse them and confirm what percentage of O2/Helium/Nitrogen they contain"<br>(changed, KISS S1.10; printed "If I am using more cylinders I will also write down the mixture and ensure that I have analysed them and have confirmed what percentage of O2/Helium/Nitrogen they contain."; why: Protec style: an instruction, not a statement in the first person. "I will" becomes a comma and "and ensure that I have analysed them" becomes ", analyse them". No final full stop.) | V20: text, none, ? (Q43)<br>label "Mixtures" | V20: none<br>no timer | Q43 |  |
| R18 | step, tick mandatory | "Check that absorbent has been used for {V12} hours"<br>(changed, KISS S1.11 part "My absorbent has been used for ________ hours,"; why: Protec style: an instruction, not a statement in the first person. Only the hours used are kept; the hours left are not asked. No comma and no final full stop.) | V12: number, h, optional<br>label none | V12: none<br>no timer | Q15 |  |
| R19 | step, tick mandatory | "Check that dive computer is in perfect working order"<br>(changed, KISS S1.12; printed "My dive computer is in perfect working order."; why: Protec style: an instruction, not a statement in the first person. No final full stop.) | nothing typed | no limit<br>no timer |  |  |
| R20 | step, tick mandatory | "Check voltage of computer battery (>1.25V)"<br>(as printed, PROTEC S1.2; merged, KISS S1.13; printed "The battery voltage on my computer is ________."; why: the KISS item on the battery voltage is the same step: one row with the Protec words and the voltage field, at this place) | V14: battery B1, V, optional<br>label none | printed "(>1.25V)" →<br>V14: warning when at or below 1.25 V<br>no timer | Q18 |  |
| R21 | step, tick mandatory | "Check that you and your buddy have practiced bailout procedures and understand what to do in an emergency"<br>(changed, KISS S1.14; printed "My buddy and I have practiced bailout procedures and understand what to do in an emergency."; why: Protec style: an instruction, not a statement in the first person. "My buddy and I" becomes "you and your buddy". No final full stop.) | nothing typed | no limit<br>no timer |  |  |
| R22 | step, tick ? (Q44) | "Note surface interval before this dive: {V15}"<br>(changed, KISS S1.15; printed "My surface interval before this dive is ________."; why: Protec style: an instruction, not a statement in the first person. A colon before the blank. No final full stop.) | V15: hours and minutes, none, optional (a duration typed in hours and minutes)<br>label none | V15: none<br>no timer | Q44, Q10 |  |
| R23 | step, tick ? (Q44) | "Note CNS before this dive: {V16}"<br>(changed, KISS S1.16; printed "My CNS before this dive is ________."; why: Protec style: an instruction, not a statement in the first person. A colon before the blank. No final full stop.) | V16: number, %, optional<br>label none | V16: none<br>no timer | Q44 |  |
| R24 | step, tick mandatory | "Note weight used: {V17}"<br>(changed, KISS S1.17; printed "I am using ________ lb/kg of weight."; why: Protec style: an instruction, not a statement in the first person. "I am using ___ lb/kg of weight." becomes "Note weight used: ___". The printed units "lb/kg" are not in the text: only the unit used is shown, and the weight follows the Metric/Imperial setting. No final full stop.) | V17: number, ? (Q9), required<br>label none | V17: none<br>no timer | Q9 |  |
| R25 | step, tick mandatory | "Pack scrubber canisters, put screens in place"<br>(as printed, PROTEC S1.3) | nothing typed | no limit<br>no timer |  |  |
| R26 | step, tick mandatory | "Inspect and lube canister o-rings"<br>(as printed, PROTEC S1.4) | nothing typed | no limit<br>no timer |  |  |
| R27 | step, tick mandatory | "Install heads with proper tower alignments"<br>(as printed, PROTEC S1.5) | nothing typed | no limit<br>no timer |  |  |
| R28 | step, tick mandatory | "Inspect and lube counterlung o-rings, mount counterlung"<br>(as printed, PROTEC S1.6) | nothing typed | no limit<br>no timer |  |  |
| R29 | step, tick mandatory | "Attach towers, secure with plastic clip, attach top boltsnaps to harness"<br>(as printed, PROTEC S1.7) | nothing typed | no limit<br>no timer |  |  |
| R33 | step, tick mandatory, place moved | "Inspect mouthpiece, and perform mushroom valve check"<br>(as printed, PROTEC S1.8; merged, KISS S2.1; printed "I have ensured that the Valve Disks (mushroom valves) on the Valve Plates are flat and smooth. I have done a BOV/DSV positive and negative diaphragm test to ensure that they are sealing properly. I have also ensured that they have been installed correctly and the gas flow is going in the correct direction, left to right."; why: the KISS item on the valve disks is the same step: one row with the Protec words; the KISS words are not shown. The row is in the Protec assembly, at the place of the Protec step.) | nothing typed | no limit<br>no timer |  |  |
| R30 | step, tick mandatory | "Inspect and lube loop o-rings. Install loop to towers (verify EXHALE goes to RIGHT tower, and bayonets are closed)"<br>(as printed, PROTEC S1.9) | nothing typed | no limit<br>no timer |  |  |
| R31 | step, tick mandatory | "Mount O2, properly route hose and 1st stage. Leave tank off."<br>(as printed, PROTEC S1.10) | nothing typed | no limit<br>no timer |  |  |
| R32 | note | "This pre‐dive check should be done after your unit has been assembled, your scrubber canister filled, lungs attached, all fittings/hoses checked & secure, etc. It should be done prior to entering the water."<br>(as printed, KISS other "This pre‐dive check should be done after your unit has been assembled, your scrubber canister filled, lungs attached, all fittings/hoses checked & secure, etc. It should be done prior to entering the water."; why: printed at the top of the second KISS sheet, which starts here) |  |  |  |  |
| R34 | step, tick mandatory | "Perform breathing hose positive and negative pressure test to ensure that loop hoses are not damaged"<br>(changed, KISS S2.2; printed "I have done a breathing hose positive and negative pressure test to ensure that my loop hoses are not damaged."; why: Protec style: an instruction, not a statement in the first person. No final full stop.) | nothing typed | no limit<br>no timer |  |  |
| R35 | step, tick mandatory, negative check | "Perform negative check on air (should hold .18/.19)"<br>(as printed, PROTEC S1.11; merged, KISS S2.3; printed "I have done a negative pressure test on the fully assembled KISS rebreather and it maintains full vacuum pressure."; why: the KISS item on the negative pressure test is the same step: one row with the Protec words, here in the second KISS sheet; "maintains full vacuum pressure" is not shown) | nothing typed | printed "(should hold .18/.19)" →<br>no limit<br>printed "it maintains full vacuum pressure" →<br>no limit<br>timer 60 s, maximum, the diver cannot keep going |  |  |
| ↳ R36 | note | "(Longer is not necessary and will damage the diaphragm.)"<br>(as printed, M1; why: shown with the timer of the negative check) |  |  |  |  |
| R38 | step, tick mandatory | "Ensure that counterlung is properly positioned and not twisted or restricted in any way"<br>(changed, KISS S2.4 part "I have ensured that the counterlung's are properly positioned and not twisted or restricted in any way."; why: Protec style: an instruction, not a statement in the first person. One counterlung, since the Sidewinder has a single counterlung: "the counterlung's are" becomes "counterlung is". No final full stop.) | nothing typed | no limit<br>no timer | Q23 |  |
| R40 | step, tick mandatory | "Connect diluent/bailout cylinder to rebreather. Verify that the cylinder is full: {V18} bar. Check the pressure gauge for any sign of leakage of diluent in the system. Ensure that the ADV and the bailout regulator are working correctly. (The diluent gas used is appropriate for the planned dive)"<br>(changed, KISS S2.6; printed "I’ve connected my diluent/bailout cylinder to my rebreather. I have verified that the cylinder is full. It has________ PSI/BAR in it. I’ve checked the pressure gauge for any sign of leakage of diluent in the system. I’ve ensured that the ADV and the bailout regulator are working correctly. (The diluent gas I am using is appropriate for the dive that I am planning)"; why: Protec style: instructions, not statements in the first person. "It has___ PSI/BAR in it." becomes a colon before the blank, and only the unit used is shown: "PSI/BAR" becomes "bar". "(The diluent gas I am using is appropriate for the dive that I am planning)" becomes "(The diluent gas used is appropriate for the planned dive)".) | V18: number, bar, required<br>label none | V18: none<br>printed "I have verified that the cylinder is full." →<br>no limit<br>no timer | Q9, Q38 |  |
| R41 | step, tick mandatory | "Open the oxygen valve and check that the cylinder is full: {V19} bar. Ensure that the manual add valve is working by pushing the button and watching the displays, while breathing on the unit. Also, ensure that the constant flow is working by listening for the flow"<br>(changed, KISS S2.7; printed "I’ve opened the oxygen valve and checked that the cylinder is full. It has ________ PSI/BAR in it. I’ve ensured that the manual add valve is working by pushing the button and watching the displays, while breathing on the unit. Also, I’ve ensured that the constant flow is working by listening for the flow."; why: Protec style: instructions, not statements in the first person. "It has ___ PSI/BAR in it." becomes a colon before the blank, and only the unit used is shown: "PSI/BAR" becomes "bar". No final full stop.) | V19: number, bar, required<br>label none | V19: none<br>printed "checked that the cylinder is full." →<br>no limit<br>no timer | Q9, Q24, Q38 |  |
| R42 | step, tick mandatory | "Open mouthpiece slightly, flush with oxygen. Monitor cells for smooth, even increases. Calibrate if necessary. Fill column 3 and 4 of Linearity worksheet"<br>(changed, PROTEC S1.12; printed "Open mouthpiece slightly, flush with oxygen. Monitor cells for smooth, even increases. Calibrate if necessary. Fill coloumn 3 and 4 of Linearity worksheet"; merged, KISS S2.8; printed "I’ve calibrated the sensors in oxygen. I have verified the sensor readings in air."; why: spelling of "coloumn". The KISS sentence "I’ve calibrated the sensors in oxygen." is the same step as the oxygen flush: one row with the Protec words only. The second sentence of the KISS item, "I have verified the sensor readings in air.", is not a row of its own.) | fills W1 C3, C4 | no limit<br>no timer | Q31, Q24 |  |
| ↳ R51 | note | "Good sensors should be in the range of 35‐ 60 mV at sea level in 100% oxygen."<br>(as printed, M7; why: the range of the KISS manual for the millivolts in oxygen, shown with the step where they are noted) |  |  |  |  |
| R37 | step, tick mandatory, positive check, place moved | "Perform positive check. Check that cells maintain above 1.00"<br>(as printed, PROTEC S1.13; merged, KISS S2.4 part "I have done a positive pressure test on the fully assembled KISS rebreather and it maintains full pressure."; why: the first KISS sentence on the positive pressure test is the same step: one row with the Protec words; "it maintains full pressure" is not shown. The row comes right after the oxygen flush (R42), as in the Protec order.) | nothing typed | printed "Check that cells maintain above 1.00" →<br>no limit<br>printed "it maintains full pressure" →<br>no limit<br>timer: the default duration, the diver may keep going |  |  |
| R44 | step, tick mandatory | "Open mouthpiece to put loop to ambient pressure, close DSV"<br>(as printed, PROTEC S1.14) | nothing typed | no limit<br>no timer | Q37 |  |
| R45 | step, tick mandatory | "Ensure that the size of bail‐out gas cylinder is adequate for the planned dive, that it is full and that the regulator is working correctly. Also ensure that wing and drysuit inflation are working correctly"<br>(changed, KISS S2.9; printed "I’ve ensured that the size of my bail‐out gas cylinder is adequate for the dive that I am planning, that it is full and that the regulator is working correctly. I have also ensured that my wing and drysuit inflation are working correctly."; why: Protec style: instructions, not statements in the first person. "the dive that I am planning" becomes "the planned dive". No final full stop.) | nothing typed | printed "that it is full" →<br>no limit<br>no timer | Q38 |  |
| R46 | step, tick optional, pre-breathe | "Pre‐breathe the KISS rebreather for at least 5 minutes before entering the water"<br>(changed, KISS S2.10; printed "I have pre‐breathed my KISS rebreather for at least 5 minutes before entering the water."; why: Protec style: an instruction, not a statement in the first person. "my KISS rebreather" becomes "the KISS rebreather". No final full stop.) | nothing typed | no limit<br>printed "for at least 5 minutes"<br>timer 5 min, minimum, the diver may keep going | Q38 |  |
| R47 | reminder | "Double check that oxygen and diluent cylinders are open, that displays are on, and that computer is properly programmed before entering the water"<br>(changed, KISS S2.11; printed "I will double check that my oxygen and diluent cylinders are open, that my displays are on, and my computer is properly programmed before I enter the water."; why: Protec style: an instruction, not a statement in the first person. "and my computer" becomes "and that computer", and "before I enter the water" becomes "before entering the water". No final full stop. Shown in place as a reminder, without a tick.) |  |  | Q38 |  |
| R48 | reminder | "Once in the water, do a bubble check with buddy to double check that there are no leaks in the system"<br>(changed, KISS S2.12; printed "Once in the water, I will do a bubble check with my buddy to double check that there are no leaks in my system."; why: Protec style, without "I" and "my": "my system" becomes "the system". No final full stop. Shown without a tick, since it happens in the water.) |  |  |  |  |
| R49 | note | "The diluent tank is NOT an adequate gas supply for emergency situations."<br>(as printed, KISS other "The diluent tank is NOT an adequate gas supply for emergency situations."; why: printed in red under the last item of the second KISS sheet) |  |  |  |  |

## Source items that are not a row

| Id | Item | Kept | Questions | Arnaud |
|---|---|---|---|---|
| N8 | KISS S1.11 part "which means that I have ________ hours left on it." | no |  |  |
| N3 | KISS other "INITIALS" | no |  |  |
| N7 | KISS other "↓" | no |  |  |
| N4 | PROTEC other "PROTEC DIVE CENTERS" | no |  |  |
| N5 | KISS other "53" | no |  |  |
| N6 | KISS other "54" | no |  |  |

## Questions for Arnaud: still open (8)

### Q9 (about R4, R9, R24, R40, R41)

Depths and pressures are decided by the sentence quoted below. Two points are left. (a) Weight (R24): kg, lb, or by the Metric/Imperial setting? (b) The texts print "feet/meter" (R9), "lb/kg" (R24) and "PSI/BAR" (R40, R41): keep these words, or show only the unit used? The depth fields (V1, V4) keep this question mark only because the sheet cannot write metres or feet yet: nothing to answer for them.
- REQ "In the first version every pressure is typed and shown in bar, also in Imperial: the Imperial setting only changes depths to feet."
- PRINTED KISS S1.2 "feet/meter"
- PRINTED KISS S1.17 "lb/kg of weight."
- PRINTED KISS S2.6 "PSI/BAR in it."
- Answered, and "? (Q9)" is still written in: R24
- Arnaud: a) by the Metric/Imperial setting. b) Only the unit used. The exception being PO2 that is always in bar or other exceptions that we previously defined.

### Q10 (about R4, R5, R6, R9, R10, R12, R13, R14, R15, R16, R22, R23, R24, R40, R41)

For each value of these rows: must the diver write it to complete the checklist (required), or not (optional)?
- Waits for F16
- Answered, and "? (Q10)" is still written in: R12
- Arnaud: Optional: R4, R5, R6, R16, R22, R23. The others are mandatory.

### Q41 (about R4, R9)

In Q6 you answered "Yes": one value for the planned depth of the header (R4) and of the step on the bailout system (R9). In Q10 you answered "Optional: R4, R5, R6, R16, R22, R23. The others are mandatory.", so R4 is optional and R9 is mandatory. Must the planned depth be written to complete the checklist? Yes or no.
- ANSWER Q6
- ANSWER Q10
- PRINTED KISS header "PLANNED DEPTH:"
- PRINTED KISS S1.2 "the dive depth I am planning of,"
- Arnaud: 

### Q42 (about R12, R20)

On R12 you wrote: "That field is never going to be filled, it's useless. We should have a field to input the current voltage of the battery (like my manual addition on the Protec sheet). It's redundant with R20 (which is much better)". In Q10 you answered "Optional: R4, R5, R6, R16, R22, R23. The others are mandatory.", which leaves the two values of R12 mandatory. Which one applies to R12? a) R12 is removed, as your remark says. b) R12 is kept, with its two values mandatory, as Q10 says. a or b.
- PRINTED KISS S1.5 "My PPO2 display uses"
- PRINTED PROTEC S1.2 "Check voltage of computer battery (>1.25V)"
- ANSWER Q10
- Arnaud: 

### Q43 (about R17)

In Q14 you answered "a) yes b) yes for each": R17 is optional and gets a text field for the other mixtures. When the diver ticks R17, must that field be filled? Yes or no.
- PRINTED KISS S1.10 "I will also write down the mixture"
- ANSWER Q14
- Arnaud: 

### Q44 (about R22, R23)

In Q30 you answered "I answered in Q10". Q10 was about the values to write, and Q30 is about the ticks. In Q10 you named R22 (surface interval) and R23 (CNS) as optional. May the ticks of R22 and R23 also stay empty when the checklist is completed? Yes or no.
- ANSWER Q30
- ANSWER Q10
- Arnaud: 

### Q45 (about C1)

In Q31 you answered "a) Yes. b) Orange (it should not happen but could)" for a reading above 13 mV in air or above 60 mV in oxygen. The page of the KISS manual that gives 9 to 13 mV in air also says: "If even just one of these 3 items doesn't comply, DO NOT DIVE!!!!", and REQUIREMENTS.md says that a limit outside which the manual prohibits diving is a critical warning (red). Above 13 mV in air: a) orange, as you answered; b) red, as that sentence gives. a or b.
- ANSWER Q31
- MANUAL M6
- MANUAL M8
- REQ "If the manufacturer's manual says that diving is "prohibited" outside the limit, it is a critical warning (red)."
- Arnaud: 

### Q46 (about C1, C3)

In Q31 you answered "a) Yes. b) Orange (it should not happen but could)": a reading above the range of the KISS manual raises a level, above 13 mV in air ("between 9 and 13") and above 60 mV in oxygen ("35‐ 60 mV"). Does a reading of exactly 13 mV in air, or exactly 60 mV in oxygen, raise it? Yes or no.
- ANSWER Q31
- MANUAL M6
- MANUAL M7
- Waits for F2
- Arnaud: 

## Questions for Arnaud: answered (36)

| Question | About | His answer |
|---|---|---|
| Q1 | KISS | c |
| Q2 | L1 | b |
| Q3 | S1 | a |
| Q4 | N1 (removed), N2 (removed) | Yes |
| Q5 | R7 | Yes |
| Q6 | R4, R9 | Yes |
| Q7 | R5 | bar (the setpoint is the PO2 a hCCR or eCCR automatically maintain, the commonly accepted value is 1.3) |
| Q8 | R6 | a (it's important for successive dives and decompression but we don't have to manage it) |
| Q11 | R10 | c |
| Q12 | R11 | Yes |
| Q13 | R12 | Yes |
| Q14 | R14, R15, R16, R17 | a) yes b) yes for each |
| Q15 | R18 | b |
| Q16 | R20 | Yes |
| Q17 | R20 | Yes a warning (orange) |
| Q18 | R20 | none |
| Q19 | R22, R23 | a) duration in hours and minutes. b) It is a percentage (example: "My CNS before this dive is 50%) |
| Q20 | R33 | Yes they are the same step (Protec wording is better) |
| Q21 | R35 | Yes |
| Q22 | R35, R37 | a |
| Q23 | R37, R38 | a) Yes. b) Yes. Additional information: the positive check from Protec does not cover the counter lung not being twisted, it's actually a good step to have. |
| Q24 | R37, R41, R42 | b (Protec order makes a lot more sense: after the O2 flush, we know the gas inside the loop) |
| Q25 | R39 (removed) | a |
| Q26 | R42, R43 (removed) | a) Yes (Keep Protec word only). b) No. Additional information: the procedure is to flush the loop with oxygen and monitor the cell (smooth increase). When it's stable we perform we make sure that the reading is ok or we calibrate the sensors in pure oxygen. Then we do the positive pressure check. I honnestly don't like KISS procedure, it's misleading. For things that are in both checklist, Protec's one should have the priority. |
| Q27 | R46 | Yes |
| Q28 | R46 | Yes |
| Q29 | R47 | b |
| Q30 | L1 | I answered in Q10 |
| Q31 | R11, R42 | a) Yes. b) Orange (it should not happen but could) |
| Q32 | N3, N7 | Yes |
| Q34 | R35, R37, R40, R41, R45 | a |
| Q36 | R33 | b |
| Q37 | R44 | a (the Protec style) |
| Q38 | R39 (removed), R40, R41, R45, R46, R47 | None they are ok |
| Q39 | N4, N5, N6 | Yes |
| Q40 | L1, R1, R2, R3, R4, R5, R6, R7 | Yes |
