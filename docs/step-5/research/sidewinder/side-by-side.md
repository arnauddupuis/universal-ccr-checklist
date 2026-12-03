# Sidewinder: the Protec sheet and the KISS "Predive Checklist" side by side

Material for the merge that Arnaud decided on 2026-12-02 (REQUIREMENTS.md line 190). This file makes no merge decision, proposes no order of steps and contains no merged checklist. Everything that needs a choice is in part C, "Questions for Arnaud".

## Sources, and how to read this file

Three sources are kept apart everywhere in this file:

| Short name | What it is | Where |
|---|---|---|
| **Protec** | The dive centre's sheet, 14 steps, IDs S1.1 to S1.14 | `docs/step-1/templates/sidewinder.md` (transcription of `input_data/checklists_templates/Sidewinder Checklist v4.pdf`) |
| **KISS checklist** | The manufacturer's two check sheets, 17 + 12 items, IDs K1.1 to K1.17 and K2.1 to K2.12 | `kiss-predive-checklist.md` in this folder. K1.4 is item S1.4 of that file, K2.3 is its item S2.3, and so on. PDF pages 53 and 54 of the manual. |
| **Manual** | The prose of the same manual, outside the two check sheets. A sentence of the manual is not a checklist step. | KISS manual R.5, see below |

The manual: "ORCA SPIRIT ‐ SPIRIT LTE ‐ SPIRIT SIDEWINDER MANUAL", footer "MSL 72.161 Jetsam/Orca Spirit manual R.5", 124 PDF pages, downloaded on 2026-12-02 from <https://www.kissrebreathers.com/_files/ugd/813ebd_201f8e67b65d4ed59bc9d910ecf28a0b.pdf>. SHA-256 of the downloaded file: `f9688b000549637f8033f3def4219fce0762538802ba2c619b91efa56317264f`, equal to the hash recorded in `docs/step-3/evidence/sidewinder.md` line 12. The file is in `download/` of this folder, not in the repository.

Conventions for the quotes of the manual:

- Page numbers are PDF pages. On every page quoted here the printed page number is the same as the PDF page, except one: PDF page 123 (the RESA plan) prints no page number, and the table of contents on PDF page 5 announces it as "RESA Recommends Page 126".
- The text layer drops the letters of some ligatures ("ti", "tt", "ft", "tti"). Every page quoted below was also rendered to an image and read; the quotes show the full words of the image. Words cut by a hyphen at the end of a line are written whole. The hyphen of the text layer (U+2010) is written as the ordinary hyphen in part A.
- Every quoted string of this file was checked by script (`scripts/sidebyside_check.py`, output in `work/sidebyside_check.out`): quotes of the manual against the text of their page with the dropped ligatures allowed, quotes of the Protec sheet against `docs/step-1/templates/sidewinder.md`, quotes of the KISS checklist against `kiss-predive-checklist.md`, quotes of REQUIREMENTS.md against that file.
- Figures attributed to Shearwater's own manuals were not downloaded again. They are cited as lines of `docs/step-3/evidence/sidewinder.md`, not as quotes checked here.

## Part A. What else the manual says that belongs to a Sidewinder pre-dive checklist

### A1. What the two check sheets are, and whether they are meant for the Sidewinder

- **p. 52** — "This pre-dive checklist is a combination of the KISS checklist, and what some of the A.N.D.I. instructors are using."
- **p. 52** — "I have edited the check list to make it work for a KISS diver to use for every dive. The first part of our new check list, are items that must be addressed and/or confirmed prior to suiting up for the dive."
- **p. 52** — "The second part of the check list are items that are usually checked shortly before a dive. This list can also be printed out, but other options are to copy it onto a dive slate or wet-notes in a permanent ink marker."
- **p. 52** — "DIVERS SHOULD FOLLOW THE PRE-DIVE CHECKLISTS BEFORE EVERY DIVE AND KEEP A COPY OF THE CHECKLIST WITH THE KISS REBREATHER AT ALL TIMES." (printed in red)
- **p. 54** — "This pre-dive check should be done after your unit has been assembled, your scrubber canister filled, lungs attached, all fittings/hoses checked & secure, etc. It should be done prior to entering the water." (first lines of the second sheet, bold)
- **p. 65** — "The KISS Spirit Sidewinder Addendum will outline the differences between the LTE and the Sidewinder."
- **p. 65** — "It is important that the general procedures in this manual are followed. As mentioned, this section outlines the unique components for the Sidewinder."
- **p. 69** — "At this point, you should have a fully assembled KISS Spirit Sidekick, and verified all procedures using the 2 predive check sheets." (the sentence prints "Sidekick" inside the Sidewinder addendum, under the heading "PUTTING IT ON:")
- **p. 59** — "The KISS OS LTE Addendum will outline the differences between the LTE and standard OS." (the Sidewinder addendum describes differences from the LTE, and the LTE addendum differences from the standard Orca Spirit)
- **p. 2** — "ALL INFORMATION IN THIS MANUAL IS SUBJECT TO CHANGE."
- **p. 123** — "Use a checklist before every dive, for assembly and pre-dive checks, ensuring that when you get in the water you haven’t forgotten something stupid." (RESA 10 point plan reproduced at the end of the manual, point 3)

Where the manufacturer says it publishes manual updates (two private Facebook groups, manual page 57): `docs/step-3/evidence/sidewinder.md` lines 62 to 65; page 57 was not read again as an image here.

Not found: a checklist written for the Sidewinder alone. The two sheets name no model; they say "KISS rebreather". `docs/step-3/evidence/sidewinder.md` line 475 records the same search over the manufacturer's library. The manual prints no copyright or reuse statement (search of the text for `copyright`, `©`, `reproduc`, `permission` and `all rights`: no hit).

### A2. The Sidewinder addendum (PDF pages 65 to 69)

What the kit contains and does not contain (p. 65):

- **p. 65** — "DSV mouthpiece"
- **p. 65** — "Oxygen first stage, with delrin plug & OPV"
- **p. 65** — "2 , retractable loop hoses with 8 x ballast rings"
- **p. 65** — "1 x Fischer cable, hardwired to the sensor head"
- **p. 65** — "Not included with this kit:" followed by, among others, "Diluent/bailout cylinder & first/second stage", "PPO2 display and/or computer", "Secondary display system", "Pressure gauges" and "3, K-22D sensors"
- **p. 65** — "4. Positioning of the scrubber head towers (canisters should be filled and ready to dive)." (item 4 of the list "Covered in this addendum:")

Canisters and their hardware:

- **p. 66** — "Included with your rebreather are 4 hose clamps, 6 snap bolt’s, and a generous length of black cord."
- **p. 66** — "Secure the two clips that are inline with the counterlung opening, to the side of the harness, with the third clip attached to the front outer side of the shoulder strap. The canister should fit snuggly to the harness."
- **p. 67** — "Once the clips have been secured to the canisters, they are dedicated to being a left or right canister. They are not interchangeable."
- **p. 67** — "When wearing the unit, the left canister is the exhaust and Fischer cable canister, and the right is the ADV canister."

Counterlung:

- **p. 67** — "The Sidewinder utilizes a single counterlung which is approximately 10 litres. The volume will vary depending on how tight the harness fits, and how the unit is rigged. On this unit, minimum loop volume is critical."
- **p. 67** — "Inspect the counterlung, and ensure that all the parts have been properly cleaned, are not damaged, the vacuum break is in place, and it is ready to use."
- **p. 67** — "First wipe and clean the sealing area on the lung. Then apply a very light amount of lubricant to this area, including the O-rings."
- **p. 67** — "Next, wipe and clean the counterlung attachment which is secured to the canister."
- **p. 67** — "While applying the lubricant, double check that the O-rings are not damaged or indented. If you feel an indent or other damage while applying the lubricant, change the O-ring for a new one."
- **p. 67** — "Push the counterlung attachment on the canister, onto the counterlung; you will need to push firmly."
- **p. 67** — "It is important that they are pushed all the way on and are straight. When this is done correctly, the retaining circ clip will easily snap into the groove."

Towers:

- **p. 68** — "Once the scrubber canister's have the hardware attached, and they are secured to the harness, you will need to ensure that the scrubber head towers are facing the proper direction."
- **p. 68** — "Once you determine where the tower’s are supposed to sit, the diver should put a mark on the canister to ensure they rig it the same each time."
- **p. 68** — "*WARNING: THE SCRUBBER TOWER’S MUST BE POSITIONED CORRECTLY." (red)

Mouthpiece and loop hoses:

- **p. 68** — "The mouthpiece on this system is a Dive Surface Valve (DSV) and does not include a bailout system as other rebreather mouthpieces do."
- **p. 68** — "An upgrade is available for those that wish to use a standard BOV."
- **p. 68** — "Secure the loop hoses, and attach the DSV. To ensure that it is properly situated, turn the hose attachments so that when holding up the DSV the rubber mouth-bite faces your mouth."

Oxygen side and display cable:

- **p. 68** — "The oxygen manual add valve, oxygen first stage, and the oxygen rated LP hoses will sit on the divers right side."
- **p. 68** — "The Fischer cable will sit on the divers left side."

Not found in the addendum: any positive or negative test, any calibration procedure, any millivolt figure, any pre-breathe, any absorbent quantity or duration. A search of the text of pages 65 to 69 for `test`, `calibra`, `breath`, `hour`, `minute`, `millivolt` and `absorbent` finds these letters only inside "newest", "rebreather", "work of breathing" and "breathing loop". The only mention of pre-dive checks in the addendum is the sentence of page 69 about the "2 predive check sheets". `docs/step-3/evidence/sidewinder.md` line 487 records the same absence. The procedures quoted in A3 to A8 therefore come from the Orca Spirit body of the manual (and one from the LTE addendum), which is written for a bailout mouthpiece ("BOV") and two counterlungs. Whether each applies unchanged to the Sidewinder is a question for Arnaud where REQUIREMENTS.md has not already settled it.

### A3. Positive and negative tests (pages 23 and 24, heading "POSITIVE / NEGATIVE TESTING:")

- **p. 23** — "Once the KISS OS has been completely assembled you are ready to do the positive and negative pressure tests. While these tests will give you the best indication of any leaks in the system, it is still a good idea to do a quick bubble check when you enter the water."
- **p. 23** — "WHEN DOING YOUR TESTS, YOU SHOULD BE VERY CERTAIN THAT THEY PASS. IF YOU HAVE ANY DOUBT AND ARE UNSURE THAT THE TEST PASSED, YOU PROBABLY HAVE A SMALL LEAK. FIND IT!!" (red)

Negative test:

- **p. 23** — "To do the negative test, first ensure the plug is secured to the male end of the off board accessory. All gases should be off, the unit fully assembled, exhaust valve closed. Then put the BOV into your mouth, turn the knob and inhale the gas from the loop into your lungs and exhale it out of your nose until it is impossible to inhale any further."
- **p. 23** — "When the loop is empty, there should be no leakage into the rebreather and you shouldn’t feel any extra gas sneaking into your mouth. If you don’t feel any extra gas, close the loop while inhaling."
- **p. 24** — "Also, look at the counterlung’s. They should be completely flat. Once you close the mouthpiece, watch the hoses and lungs closely."
- **p. 24** — "Leave the loop closed for a few moments, 60 seconds is adequate, to see if the vacuum holds and then open the loop to let air back in. (Longer is not necessary and will damage the diaphragm.)"
- **p. 24** — "You should hear a “whoosh” as pressure is released. If you don’t hear this sound, you have a leak! Or if the “whoosh” isn’t as strong as it usually is, you have a leak."
- **p. 24** — "It is important to not leave the vacuum in the loop for more than a few moments as this will cause damage to the diaphragm. If this happens, the ADV will not work properly." (red warning)
- **p. 24** — "When you do the negative test, suck until you get a good seal, and then immediately close off the BOV." (red note)
- **p. 64** — "The stretch marks are a result of doing long negative tests on the unit. Remember, a negative test should only be about 1 minute long." (LTE addendum, "Installing the ADV diaphragm:")
- **p. 50** — "When doing your negative pressure test, it is possible to damage the exhaust diaphragm in the second stage. If your inhalation is extremely hard, for an extended period of time, this can happen." (red note, in the section on the bailout mouthpiece with a second stage)

Positive test:

- **p. 24** — "To do the positive test, tighten the exhaust valve by turning it fully clockwise. Put the BOV into your mouth, turn the knob and exhale into the loop until you hear the exhaust valve release and then quickly close the BOV without letting any air escape the loop. The counterlung's should be expanded to their maximum size. Listen carefully for any air leaks and ensure that the counterlung's remain firm for several minutes. The oxygen tank valve and mouthpiece should be closed during these tests. After the test is complete and you open the BOV again you will hear the sound of the pressure being released. This is important!"

What the tests do not cover:

- **p. 51** — "IT SHOULD BE NOTED THAT A LEAK ON THE MOUTHPIECE, INCLUDING THE RUBBER MOUTH BIT, WILL NOT BE DETECTED ON THE POSITIVE AND NEGATIVE TESTS!!" (red)

Not found in the manual: a PO2 value to hold during the negative test (no hit for ".18" or ".19"); a reading of the cells during the positive test; a positive test done with oxygen; a procedure for the "breathing hose positive and negative pressure test" of K2.2 (outside the check sheet, the words "breathing hose" appear on pages 18 and 23 and in the HOLLIS mouthpiece pages 106 to 111, in other sentences). `docs/step-3/evidence/sidewinder.md` lines 479 and 480 record the first two searches.

### A4. Calibration procedure and its order (page 30, heading "Calibration")

The procedure, in the order printed:

- **p. 30** — "The following procedures are for preparing the KISS OS for calibration. The steps outlined here must be done first, in order for the calibration to be accurate."
- **p. 30** — "The displays should be calibrated with oxygen. The procedure for this, is as follows:"
- **p. 30** — "Ensure that the diluent and oxygen cylinder valves are closed. If the diluent cylinder is not attached to the off board accessory whip, then be certain that the sealing cap is attached to the whip." (step 1)
- **p. 30** — "Draw all of the gas out of the loop. Do this by putting the BOV into your mouth, open the loop, inhale the gas into your lungs and then exhale it out of your nose. When the loop is flat, close the BOV switch without allowing any gas to leak back into the loop." (step 2)
- **p. 30** — "*Note: it is important that you do not exhale any gas back into the loop while doing this." (red)
- **p. 30** — "With the loop closed, open the oxygen tank and press the manual add valve button, adding oxygen into the loop until the exhaust valve burps. (the exhaust valve should be fully closed)" (step 3)
- **p. 30** — "Repeat steps 2 & 3 until the loop has been completely flushed with oxygen. This usually takes 3 to 4 flushes." (step 4)
- **p. 30** — "Once the loop has been completely flushed, close the oxygen cylinder and open and close the mouthpiece quickly to bring the gas in the loop to ambient pressure. With the loop closed, calibrate to 1.00." (step 5)
- **p. 30** — "*Note: once the above procedures have been completed the calibration procedures for the display that is being used, must be followed." (red)
- **p. 30** — "The readings should be verified with air. To verify with air, first ensure that both tank valves are turned off. Then, remove the loop hose which is attached to the exhaust side of the mouthpiece. Put the mouthpiece into your mouth, open the loop and breathe. This will draw fresh air through the loop and eliminate the pure oxygen which you flushed the loop with. It will take a few minutes for the oxygen percentage to drop."
- **p. 30** — "The KISS rebreather should be flushed with oxygen prior to every dive to ensure that the displays are reading correctly, and re-calibrated every time the absorbent is changed."

So on page 30 the order is oxygen first (flush, then calibrate), then air (verification). The second check sheet prints the same order in one item: K2.8, "I’ve calibrated the sensors in oxygen. I have verified the sensor readings in air."

When to calibrate:

- **p. 27** — "Don’t waste time calibrating the sensors if they are reading within a 1/2 percent."

With a Shearwater computer (page 33, a section that says of itself: "This information has been obtained from the Shearwater manual."):

- **p. 33** — "Start by following the procedures on the calibration page. These instructions must be followed in order to ensure the unit is properly flushed with oxygen."
- **p. 33** — "Pressing the SELECT button will calibrate the sensor displays. The displays should now all read .98. If any display shows FAIL, the calibration has failed because the mV reading is out of range."
- **p. 33** — "The system defaults to a calibration gas of 98% oxygen. This is to compensate for the difficulty in completely filling the loop with 100% oxygen and also to allow for water vapour."
- **p. 34** — "Three sensors all showing FAIL is usually caused by an accidental calibration in air, or a calibration with the cable unplugged."

For the KISS Crystal display, page 31 prints either gas for the first flush:

- **p. 31** — "Flush with either air or oxygen, 2 cable side taps to initiate"
- **p. 31** — "2 pt calibration: Do a successive flush with opposite gas and recalibrate."
- **p. 31** — "Sensor Linearity is displayed"

### A5. Millivolt ranges

In air, for the K-22D sensor:

- **p. 27** — "The K-22D sensors are safe to dive if the millivolt reading is between 9 and 13, AND they can be calibrated in both air and oxygen."
- **p. 29** — "When you open up your new K-22D sensors, they will have a millivolt reading between 9 and 13 millivolts. As long as they are in that range, they are safe to use."
- **p. 27** — "*WARNING: It is extremely important that the sensors millivolt readings are in the correct range, and that they can be calibrated in both oxygen and air. If even just one of these 3 items doesn't comply, DO NOT DIVE!!!!" (red)
- **p. 27** — "New sensors will read low when first installed and will creep up slightly over the course of a week or so."
- **p. 27** — "Both the KISS display and the Shearwater computers will read the millivolts of the sensors or a volt meter can be purchased at your local hardware or electronics store."

In oxygen (Shearwater section of the manual):

- **p. 33** — "Good sensors should be in the range of 35- 60 mV at sea level in 100% oxygen. The valid millivolt range for calibration is 30- 70 mV. This scales with percentage of oxygen and barometric pressure."
- **p. 34** — "Most sensors are designed to output 10 mV +/- 3 mV in air. If the output is linear, then that translates to a range of 30 to 70 as valid mV readings in 98% oxygen. The computer will refuse to calibrate outside that range."

Shearwater's own manuals print 35 to 65 mV for good sensors where the KISS manual prints 35 to 60: `docs/step-3/evidence/sidewinder.md` lines 263 to 270 (not downloaded again here).

Neither check sheet prints a millivolt range. K1.4 has three blanks and no limit.

### A6. Sensor age

- **p. 27** — "These sensors should be changed annually, sooner if they are damaged or abused."
- **p. 27** — "An easy way to remember your sensors anniversary date is to write the date on the bag when you open it, and keep the bag in safe place. Also, use a Sharpie black marker to write the date on the top lip of the sensor."
- **p. 29** — "Even if a sensor is reading in the proper range, as it ages you may no longer be able to calibrate it properly. Sensors should not be used for more than 1 year." (red warning)
- **p. 29** — "In diving applications the sensor will last 1 year, depending on how often you dive and how they are stored."
- **p. 29** — "As your sensors start to age you will notice that they are harder to calibrate, slower to react and will drift more after calibration."
- **p. 29** — "Do not dive with a leaking sensor."
- **p. 27** — "Prior to installing them, it is best to open the bags and let them sit for at least 24 hours prior to calibration as they need to go through a “wake up” period."
- **p. 27** — "*WARNING: Do not mix sensor brands in your rebreather!" (red)
- **p. 123** — "Unless the manufacturer of your unit advises differently, change your oxygen sensors every 12 months" (RESA plan, point 4)

The first check sheet asks for the age and prints no limit: K1.3, "`My sensors are ________ months old.`"

### A7. Pre-breathe

- **p. 52** — "One part of the 2nd check sheet is worth discussion. That is the 5 minute pre-breath that is required prior to diving. Note that this pre-breath is NOT to warm up the scrubber. It is to determine if the scrubber and the rebreather are working properly. It gives you a chance to monitor your display system to ensure that it is working. And most importantly, to determine how you feel during and after the pre-breath."
- **p. 52** — "It will help you determine if your scrubber has been properly packed, if you forgot to change the absorbent, or if the canister is completely empty!!! Also if your mouthpiece valve disks (mushroom valves) are in place and working properly."
- **p. 52** — "The pre-breath is a minimum of 5 minutes as this much time is required for our bodies to tell us that something is wrong. The bottom line is that this 5 minute pre-breath confirms your system check has been done and that all is working."
- **p. 23** — "When arriving at your dive destination, either by car or by boat, it is very important that diver’s pre-breathe their units for at least 5 minutes. This is not to warm up the absorbent, but rather to ensure that everything is working as it should!" (red warning)
- **p. 43** — "This generally happens after a diver does his pre-dive testing and pre-breathe and the unit’s lungs are inflated. To solve this problem, simply exhale gas out of the loop through your nose." (about a loop that is full at the surface)

The second check sheet: K2.10, "I have pre‐breathed my KISS rebreather for at least 5 minutes before entering the water."

### A8. Absorbent: packing and duration

Duration (page 23, under the bold word "Duration:", at the end of the section "Filling the Scrubber Canister" of the Orca Spirit):

- **p. 23** — "Cold water, 10°C/50°F : 2 hours"
- **p. 23** — "Warm water, 24°C/75°F: 3.5 hours"
- **p. 23** — "The Spirit is not recommended for use in water colder than 10C / 50F."
- **p. 22** — "The KISS OS scrubber canisters hold a total of 5.3 pounds of absorbent. We use Sodasorb HP from diverssupplyinc.net. Please see the Scrubber Duration page for more information on duration testing and recommended dive times. Sodasorb HP is the brand of adsorbent that we used for testing and it is what we recommend."

- **p. 6** — "Scrubber holds 6.2 lb (2.8 kg) of Sofnolime 408 grade absorbent (different brands may have different weights)" (page "SPECIFICATIONS: KISS ORCA SPIRIT"; pages 6 and 22 do not give the same weight nor the same brand)

The three lines of page 23 are the only durations of the absorbent found in the manual's own pages. The Sidewinder addendum gives no absorbent quantity and no duration (A2).

Packing (page 22, Orca Spirit canisters):

- **p. 22** — "Fill the first canister half way, and then tap the side with a screwdriver handle or something similar. This is required to settle the absorbent properly."
- **p. 22** — "Press the top screen into place, and while pushing down on the screen with steady pressure, tap the side of the canister again to settle the absorbent; using a screw driver handle or similar."
- **p. 22** — "It is recommended that the O-rings be left in place and not removed each time for inspection."
- **p. 22** — "Apply lubricant to the inside edge and top edge of the canister. You should lube these area’s very well!"
- **p. 22** — "Double check that the O-ring areas on the scrubber head are still clean, wipe if required, and then apply lubricant to them."
- **p. 23** — "Slide the canister through the proper Fastex clamp, and position it so that the Indexing Mark is facing the opposite canister. This ensures that all hoses will be properly oriented."
- **p. 12** — "*NOTE: ALL O-RINGS SHOULD BE LIGHTLY LUBRICATED!! DO NOT USE EXCESS AMOUNTS OF LUBRICANT; THE O-RINGS SHOULD ONLY BE SLIGHTLY SHINY."

After transport:

- **p. 23** — "If you see large granules and air spaces at the top, and smaller granules and dust at the bottom, then you know this has happened. If you see this, prior to diving you must pour out the absorbent and repack the canister’s." (red warning; the same warning says "The Orca Spirit canisters are clear")
- **p. 65** — "2, scrubber canisters with protective black coating" (list of what the Sidewinder package includes)

Re-use and early change (RESA plan):

- **p. 123** — "Changing it early is much better than changing it late. Push the scrubber to it’s limits and one day you will be caught out."

The first check sheet: K1.11, "`My absorbent has been used for ________ hours, which means that I have ________ hours left on it.`" It prints no total.

### A9. Mushroom valves and mouthpiece

- **p. 9** — "This is important as the BOV mushroom valves (valve disks) must be inspected prior to every dive."
- **p. 47** — "MUSHROOM VALVES SHOULD BE TESTED PRIOR TO EVERY DIVE AND AFTER REASSEMBLY. WITH THE MOUTHPIECE IN YOUR MOUTH THE GAS FLOW IS FROM LEFT TO RIGHT. SUCK IN AND THE LEFT SIDE VALVE OPENS AND EXHALE AND THE RIGHT SIDE VALVE OPENS."
- **p. 49** — "In closed circuit mode, cover the right (exhale) side and the LP hose inlet, and blow (gently!!) into the mouthpiece. The mushroom valve should seal and no gas should exit out of the second stage port or the front switch plate." (heading "MOUTHPIECE TEST")
- **p. 49** — "In closed circuit mode, cover the left (inhale) side and the LP hose inlet, and suck (gently!!) into the mouthpiece."
- **p. 50** — "IF THE MUSHROOM VALVES ARE DISTORTED OR DAMAGED THEY MUST BE REPLACED!!!"
- **p. 13** — "*NOTE: The right side Gas Addition Head is the Exhale side; the left side Sensor Head is the Inhale side." (Orca Spirit assembly)

Pages 46 to 50 describe the mouthpiece named on page 47 as "Dive Rite or Apeks Second Stage", which has a "second stage port" (p. 49); the Sidewinder kit has a "DSV mouthpiece" (A2). The addendum does not describe a mushroom valve test for the DSV.

### A10. Other things the manual tells the diver to check before diving

- **p. 18** — "A LOOSE TOWER WILL LEAK!!! CHECK THE TOWERS PRIOR TO DIVING TO ENSURE THEY ARE TIGHT." (red note)
- **p. 19** — "PRIOR TO DIVING, ENSURE THAT HOSES HAVE BEEN PROPERLY ATTACHED TO THE TOWERS AND TO THE BOV!!!" (red)
- **p. 10** — "The OPV is an important part of the first stage regulator and divers should not dive the KISS OS without one present."
- **p. 15** — "Prior to this the diver should ensure that the cylinder has been filled, and that the gas has been analyzed and confirmed to be oxygen. Diver’s should always analyze their own gas so they are certain they know what they are diving."
- **p. 15** — "Open cylinder and double check the pressure on the pressure gauge. Close cylinder." (step 4 of securing the oxygen cylinder, Orca Spirit)
- **p. 54** — "The diluent tank is NOT an adequate gas supply for emergency situations." (red line under the last item of the second sheet)
- **p. 6** — "A bailout system is required for all dives. The bailout system should be appropriate for the dive that is planned." (specifications of the Orca Spirit)

Batteries of the displays. The manual prints no minimum voltage for any display or computer. What it prints about batteries:

- **p. 31** — "There is only 1 diving screen which will display the individual output of each cell along with the battery level." (KISS Crystal display)
- **p. 31** — "It will run on either 4 AAA batteries or 1 9volt battery. The battery type can be selected in the setup menu but that only affects the battery level display." (KISS Crystal display)
- **p. 37** — "When you turn the HUD on, if it flashes orange for 30 seconds, this indicates a low battery." (Shearwater HUD, under "BATTERY WARNING:")
- **p. 37** — "Replace the battery with a 3.6 volt Lithium - Saft 14500." (Shearwater HUD)

The Sidewinder kit includes neither display nor computer (A2, p. 65). Battery figures of the Shearwater computers are in `docs/step-3/evidence/sidewinder.md` lines 173 to 176 and 236 to 247 (Shearwater's own manuals, not downloaded again here).
- **p. 123** — "Leak check prior to dive and always bubble check in the water" (RESA plan, point 10)

## Part B. The two checklists side by side

### B1. One row per step of the Protec sheet

How to read the table:

- Same subject means both documents have a step about the same thing; it does not mean that the two steps ask for the same action or use the same criterion. Partial means that only a part of the Protec step has a counterpart, or that the KISS item is about a neighbouring thing. The matching is made on the wording only.
- The last column points to prose of the manual on the same subject. It is not a checklist step.
- Each KISS item appears in one row of the second column, except K2.4, whose two sentences are in two rows (S1.6 and S1.13). The full text of every KISS item is in `kiss-predive-checklist.md`.

| Protec step | KISS checklist item(s) on the same subject | Match | Manual prose on the same subject |
|---|---|---|---|
| S1.1 "Turn on computer, note millivolts and fill in coloumn 1 and 2 of Linearity Worksheet" | K1.4 "`The millivolt readings on my sensors is: _____; _____; _____.`" and K2.5 "I have turned my displays on." | Partial. K1.4 has three blanks, prints no gas and no worksheet. K2.5 says "displays", is on the second sheet and comes after the two loop tests. | A5 (ranges in air) |
| S1.2 "Check voltage of computer battery (>1.25V)" | K1.13 "`The battery voltage on my computer is ________.`" | Same subject. Protec: a limit and no blank. KISS: a blank and no limit. | None found: the manual prints no battery voltage for a dive computer (`docs/step-3/evidence/sidewinder.md` line 478) |
| S1.3 "Pack scrubber canisters, put screens in place" | None | No equivalent. The second sheet assumes it is done ("your scrubber canister filled", p. 54). | A8 (packing, p. 22) |
| S1.4 "Inspect and lube canister o-rings" | None | No equivalent | A8 (p. 22 and p. 12) |
| S1.5 "Install heads with proper tower alignments" | None | No equivalent | A8 (Indexing Mark, p. 23); A2 (towers, p. 68) |
| S1.6 "Inspect and lube counterlung o-rings, mount counterlung" | K2.4, second sentence: "I have ensured that the counterlung's are properly positioned and not twisted or restricted in any way." | Partial. The KISS sentence is about the position of the counterlungs, in the plural; it says nothing of o-rings or mounting. The second sheet assumes "lungs attached" (p. 54). | A2 (counterlung, p. 67) |
| S1.7 "Attach towers, secure with plastic clip, attach top boltsnaps to harness" | None | No equivalent | A2 (clips, p. 66; retaining circ clip, p. 67) |
| S1.8 "Inspect mouthpiece, and perform mushroom valve check" | K2.1 "I have ensured that the Valve Disks (mushroom valves) on the Valve Plates are flat and smooth. I have done a BOV/DSV positive and negative diaphragm test to ensure that they are sealing properly. I have also ensured that they have been installed correctly and the gas flow is going in the correct direction, left to right." | Same subject. The KISS item says what is checked (flat and smooth, sealing, direction of the flow). | A9 |
| S1.9 "Inspect and lube loop o-rings. Install loop to towers (verify EXHALE goes to RIGHT tower, and bayonets are closed)" | None of its own. The last sentence of K2.1 (row above) is about the direction of the gas flow through the valve disks, "left to right". | No equivalent for the o-rings and for installing the loop. The direction is named in both, in different words and about different parts. | A9 (p. 13: right side is the exhale side); A10 (p. 18, p. 19); A2 (p. 67: which canister is which) |
| S1.10 "Mount O2, properly route hose and 1st stage. Leave tank off." | None | No equivalent for mounting the cylinder. See B4, order: K2.7 opens the oxygen valve, later in the sequence. | A2 (p. 68: oxygen side); A10 (p. 15) |
| S1.11 "Perform negative check on air (should hold .18/.19)" | K2.3 "I have done a negative pressure test on the fully assembled KISS rebreather and it maintains full vacuum pressure." | Same subject. Different criterion (B4, limits). "on air" is not in the KISS item. | A3 |
| S1.12 "Open mouthpiece slightly, flush with oxygen. Monitor cells for smooth, even increases. Calibrate if necessary. Fill coloumn 3 and 4 of Linearity worksheet" | K2.8 "I’ve calibrated the sensors in oxygen. I have verified the sensor readings in air." | Partial. Calibration in oxygen is in both. Only Protec: how to flush, "Monitor cells for smooth, even increases", "if necessary", the worksheet. Only KISS: the verification in air after the calibration. | A4 |
| S1.13 "Perform positive check. Check that cells maintain above 1.00" | K2.4, first sentence: "I have done a positive pressure test on the fully assembled KISS rebreather and it maintains full pressure." | Same subject. Different criterion (B4, limits). | A3 |
| S1.14 "Open mouthpiece to put loop to ambient pressure, close DSV" | None | No equivalent in the KISS checklist. | A4: step 5 of page 30 has the same action inside the calibration procedure, before "calibrate to 1.00" |
| Table "Linearity Worksheet" (columns "MV", "/ .21", "Actual", "%"), filled at S1.1 and S1.12 | None | No equivalent. The KISS checklist has no table and no calculation. | None: no formula and no worksheet in the manual (`docs/step-3/evidence/sidewinder.md` line 481). Page 31 says of the Crystal display: "Sensor Linearity is displayed". |
| Header "Diver:" | Header "NAME:" | Same subject | |
| Header "Date:" | Header "DATE:" | Same subject | |

### B2. Items of the KISS checklist with no equivalent on the Protec sheet

Seven KISS items are in the table above (K1.4, K1.13, K2.1, K2.3, K2.4, K2.5, K2.8). The other 22 have no equivalent on the Protec sheet. Exact text, in the order of the sheets:

First sheet (page 53, "prior to suiting up"):

- K1.1 "I have checked my diluent/bailout system and it is in perfect working order."
- K1.2 "`My bailout system is appropriate for the dive depth I am planning of, ________feet/meter.`"
- K1.3 "`My sensors are ________ months old.`"
- K1.5 "`My PPO2 display uses ________ batteries and they have ________ hours left on them.`"
- K1.6 "`I have analysed my O2 cylinder and it has ________% O2`"
- K1.7 "`I am diving with _______________ diluent in my main diluent/bailout cylinder. I have analysed it and have confirmed what percentage of O2/Helium/Nitrogen it contains.`"
- K1.8 "`I am diving with _______________ mix in my secondary bailout cylinder. I have analysed it and have confirmed what percentage of O2/Helium/Nitrogen it contains.`"
- K1.9 "`I am diving with _______________ mix in my third bailout cylinder. I have analysed it and have confirmed what percentage of O2/Helium/Nitrogen it contains.`"
- K1.10 "If I am using more cylinders I will also write down the mixture and ensure that I have analysed them and have confirmed what percentage of O2/Helium/Nitrogen they contain."
- K1.11 "`My absorbent has been used for ________ hours, which means that I have ________ hours left on it.`"
- K1.12 "My dive computer is in perfect working order."
- K1.14 "My buddy and I have practiced bailout procedures and understand what to do in an emergency."
- K1.15 "`My surface interval before this dive is ________.`"
- K1.16 "`My CNS before this dive is ________.`"
- K1.17 "`I am using ________ lb/kg of weight.`"

Second sheet (page 54, "prior to entering the water"):

- K2.2 "I have done a breathing hose positive and negative pressure test to ensure that my loop hoses are not damaged."
- K2.6 "`I’ve connected my diluent/bailout cylinder to my rebreather. I have verified that the cylinder is full. It has________ PSI/BAR in it. I’ve checked the pressure gauge for any sign of leakage of diluent in the system. I’ve ensured that the ADV and the bailout regulator are working correctly. (The diluent gas I am using is appropriate for the dive that I am planning)`"
- K2.7 "`I’ve opened the oxygen valve and checked that the cylinder is full. It has ________ PSI/BAR in it. I’ve ensured that the manual add valve is working by pushing the button and watching the displays, while breathing on the unit. Also, I’ve ensured that the constant flow is working by listening for the flow.`"
- K2.9 "I’ve ensured that the size of my bail‐out gas cylinder is adequate for the dive that I am planning, that it is full and that the regulator is working correctly. I have also ensured that my wing and drysuit inflation are working correctly."
- K2.10 "I have pre‐breathed my KISS rebreather for at least 5 minutes before entering the water."
- K2.11 "I will double check that my oxygen and diluent cylinders are open, that my displays are on, and my computer is properly programmed before I enter the water."
- K2.12 "Once in the water, I will do a bubble check with my buddy to double check that there are no leaks in my system."

Also printed on the KISS sheets and absent from the Protec sheet:

- Header fields "DIVE LOCATION:", "PLANNED DEPTH:", "PLANNED SET POINT:" and "TODAY’S DIVE NUMBER:".
- A blank for initials before every item (the Protec sheet prints tick boxes).
- The red line of page 54: "The diluent tank is NOT an adequate gas supply for emergency situations."
- The opening lines of page 54 (quoted in A1).

By subject, the 22 items are about: the bailout and diluent system (K1.1, K1.2, K1.14, K2.6, K2.9), gas analysis (K1.6 to K1.10), sensor age (K1.3), batteries and computer (K1.5, K1.12), absorbent hours (K1.11), dive data of the diver (K1.15, K1.16, K1.17), a test of the loop hoses alone (K2.2), the oxygen supply and the manual add valve (K2.7), the pre-breathe (K2.10), and what happens at and after the entry (K2.11, K2.12).

### B3. Steps of the Protec sheet with no equivalent in the KISS checklist

- S1.3 "Pack scrubber canisters, put screens in place"
- S1.4 "Inspect and lube canister o-rings"
- S1.5 "Install heads with proper tower alignments"
- S1.7 "Attach towers, secure with plastic clip, attach top boltsnaps to harness"
- S1.9 "Inspect and lube loop o-rings. Install loop to towers (verify EXHALE goes to RIGHT tower, and bayonets are closed)" (only the direction of the flow is named in the KISS checklist, in K2.1)
- S1.10 "Mount O2, properly route hose and 1st stage. Leave tank off."
- S1.14 "Open mouthpiece to put loop to ambient pressure, close DSV"
- The table "Linearity Worksheet" and the two instructions that fill it: "fill in coloumn 1 and 2 of Linearity Worksheet" (S1.1) and "Fill coloumn 3 and 4 of Linearity worksheet" (S1.12)
- Parts of steps: "Monitor cells for smooth, even increases" (S1.12); "Inspect and lube counterlung o-rings, mount counterlung" (S1.6) apart from the position of the counterlung; the limits "(>1.25V)", "(should hold .18/.19)" and "Check that cells maintain above 1.00"

These are the assembly steps and the linearity worksheet. The second KISS sheet starts once the unit is assembled (A1, p. 54); the manual describes assembly in prose (A2, A8).

### B4. Where the two documents differ in order, in limits and in durations

#### Order

1. **Which gas the sensor readings start with.**
   - Protec: millivolts are noted first, at S1.1 ("Turn on computer, note millivolts and fill in coloumn 1 and 2 of Linearity Worksheet"), before any oxygen is added; the oxygen comes at S1.12 ("Open mouthpiece slightly, flush with oxygen. Monitor cells for smooth, even increases. Calibrate if necessary. Fill coloumn 3 and 4 of Linearity worksheet"). REQUIREMENTS.md line 108 says the first reading is "in the air".
   - KISS checklist: K1.4 on the first sheet ("`The millivolt readings on my sensors is: _____; _____; _____.`") prints no gas. K2.8 on the second sheet prints oxygen first, then air: "I’ve calibrated the sensors in oxygen. I have verified the sensor readings in air."
   - Manual, p. 30: "The displays should be calibrated with oxygen." and, after the calibration, "The readings should be verified with air."
2. **Where the calibration sits among the loop tests.**
   - Protec: S1.11 negative check, then S1.12 oxygen flush and calibration "if necessary", then S1.13 positive check.
   - KISS checklist: K2.3 negative test, K2.4 positive test, K2.5 displays on, K2.6 diluent connected, K2.7 oxygen valve opened, then K2.8 calibration.
3. **Oxygen valve and loop tests.**
   - Protec: S1.10 ends with "Leave tank off." and comes before the negative check (S1.11). The positive check (S1.13) comes after the oxygen flush of S1.12 and has a criterion on the cells ("Check that cells maintain above 1.00").
   - KISS checklist: both loop tests (K2.3, K2.4) come before K2.7, "I’ve opened the oxygen valve and checked that the cylinder is full."
   - Manual: p. 23, negative test, "All gases should be off"; p. 24, positive test, "exhale into the loop until you hear the exhaust valve release" and "The oxygen tank valve and mouthpiece should be closed during these tests."
4. **When the computer or displays are turned on.**
   - Protec: first step, S1.1 "Turn on computer".
   - KISS checklist: K2.5 "I have turned my displays on." is the fifth item of the second sheet, after the two loop tests; the first sheet already asks for millivolt readings (K1.4) and for the battery voltage (K1.13).
5. **Where the mushroom valve check sits.**
   - Protec: S1.8, in the middle of the assembly, before the loop is installed on the towers (S1.9).
   - KISS checklist: K2.1, first item of the second sheet, which is done "after your unit has been assembled" (p. 54).
6. **Bringing the loop to ambient pressure.**
   - Protec: last step, S1.14 "Open mouthpiece to put loop to ambient pressure, close DSV", after the positive check.
   - KISS checklist: no such item.
   - Manual, p. 30, step 5: "open and close the mouthpiece quickly to bring the gas in the loop to ambient pressure. With the loop closed, calibrate to 1.00." It comes after the flush and before the calibration.
7. **How the loop is flushed with oxygen.**
   - Protec: S1.12 "Open mouthpiece slightly, flush with oxygen."
   - Manual, p. 30, steps 2 to 4: the loop is emptied by mouth, closed, filled "until the exhaust valve burps", and "This usually takes 3 to 4 flushes."
   - KISS checklist: no flush instruction; K2.7 has the diver push the manual add valve "while breathing on the unit".
8. **Assembly and pre-dive in one list or two.**
   - Protec: one list of 14 steps that goes from turning the computer on, through assembly (S1.3 to S1.10), to the tests (S1.11 to S1.14).
   - KISS checklist: two sheets, the first "prior to suiting up for the dive" (p. 52), the second "after your unit has been assembled" and "prior to entering the water" (p. 54). No assembly step.
9. **Both documents put the negative test before the positive test** (S1.11 then S1.13; K2.3 then K2.4). This is the same in both.

#### Limits

| Subject | Protec | KISS checklist | Manual | REQUIREMENTS.md |
|---|---|---|---|---|
| Computer battery | S1.2 "(>1.25V)", no blank | K1.13 a blank, no limit | No minimum voltage. Pages 31 and 37 describe the batteries of the Crystal display and of the Shearwater HUD (A10). | Lines 97 and 188: tick mandatory, value optional, a real field. The figure 1.25 is not written for the Sidewinder in REQUIREMENTS.md (line 193 is about the rEvo). |
| Negative test, pass criterion | S1.11 "(should hold .18/.19)" | K2.3 "it maintains full vacuum pressure" | p. 24: counterlungs "should be completely flat", hoses and lungs do not change, and "You should hear a “whoosh” as pressure is released." No PO2 value. | Line 225 (glossary): ".18/.19" is the PO2 during the negative check, around 0.18 or 0.19 bar. |
| Positive test, pass criterion | S1.13 "Check that cells maintain above 1.00" | K2.4 "it maintains full pressure" | p. 24: "ensure that the counterlung's remain firm for several minutes". No cell reading. p. 30: "calibrate to 1.00"; p. 33, with a Shearwater computer: "The displays should now all read .98." | Unit of "above 1.00" is bar (`docs/step-1/templates/sidewinder.md` line 246). |
| Millivolts in air | None printed (S1.1) | None printed (K1.4) | p. 27: "between 9 and 13" for the K-22D | Line 140: info below 10 mV, warning below 9.5 mV, critical below 9 mV, no upper limit in the cell type. Line 135: a value outside the range printed by a checklist is a warning. |
| Millivolts in oxygen | None printed (S1.12) | None printed (K2.8) | p. 33: "35- 60 mV" for good sensors, "30- 70 mV" valid for calibration | Line 141: critical below 35 mV, no upper limit in the cell type. |
| Linearity | Worksheet, no limit printed | Nothing | Nothing as a pre-dive check | Lines 119 and 142: below 75% is a critical warning. |
| Sensor age | Nothing | K1.3 a blank in months, no limit | p. 27 "changed annually"; p. 29 "Sensors should not be used for more than 1 year." | Lines 137 to 139: 12 months from installation by default, and 18 months from manufacture. |
| When to calibrate | S1.12 "Calibrate if necessary" | K2.8 "I’ve calibrated the sensors in oxygen." | p. 27: not "if they are reading within a 1/2 percent"; p. 30: "re-calibrated every time the absorbent is changed" | Nothing specific |
| Absorbent | Nothing | K1.11 two blanks (hours used, hours left), no total | p. 23: "2 hours" at "10°C/50°F", "3.5 hours" at "24°C/75°F", for the Orca Spirit; "not recommended for use in water colder than 10C / 50F" | Line 89: scrubber time is an optional field. |
| Cylinder pressures | Nothing | K2.6 and K2.7: a blank in "PSI/BAR", and the cylinder "is full" | p. 15: "double check the pressure on the pressure gauge" | Nothing specific |
| Gas content | Nothing | K1.6 a blank in "% O2"; K1.7 to K1.9 a blank for the name of the gas | p. 15: gas "analyzed and confirmed to be oxygen" | Nothing specific for the Sidewinder |

#### Durations

| Subject | Protec | KISS checklist | Manual | REQUIREMENTS.md |
|---|---|---|---|---|
| Negative test | None printed | None printed | p. 24: "60 seconds is adequate" and "(Longer is not necessary and will damage the diaphragm.)"; p. 64: "about 1 minute long" | Line 201: 60 seconds, the timer stops there, the sentence is shown. Settled. |
| Positive test | None printed | None printed | p. 24: "for several minutes" | Line 201: default of 3 minutes. Settled. |
| Pre-breathe | No such step | K2.10 "for at least 5 minutes" | p. 52: "a minimum of 5 minutes"; p. 23: "for at least 5 minutes" | Line 88: the step and its timer are kept, it can stay unticked, and it is not described as a test of the scrubber. Line 87 names "pre-breathe for 5 minutes" as an example of a timed step. |
| Oxygen flush | None printed | None printed | p. 30: "This usually takes 3 to 4 flushes." | Nothing |
| Verification in air after the oxygen | No such step | None printed (K2.8) | p. 30: "It will take a few minutes for the oxygen percentage to drop." | Nothing |

#### Form

- How a step is marked: tick boxes on the Protec sheet; a blank for initials on the KISS sheets. REQUIREMENTS.md line 93: "every step of a checklist becomes a tick in the application".
- Voice: the Protec steps are instructions ("Perform negative check on air"); the KISS items are statements by the diver in the first person ("I have checked", "My sensors are", "I am diving with", "I’ve calibrated"); K2.11 and K2.12 are in the future ("I will double check", "I will do a bubble check").
- Values to write: the Protec sheet has one table of 12 cells and no other blank; the KISS sheets have 6 header fields and 19 blanks inside 15 items, and no table.
- Scope of the wording: the Protec sheet is written for the Sidewinder ("towers", "bayonets", "DSV"). The KISS sheets are written for every unit of the manual: "BOV/DSV", "counterlung's" in the plural, "KISS rebreather", "wing and drysuit inflation".

### B5. What REQUIREMENTS.md already fixes for the Sidewinder

Search of REQUIREMENTS.md for "Sidewinder", "KISS", "Protec", ".18/.19", "1.25", "tower" and "60 seconds", plus the general rules that bear on the merge. Line numbers are those of the file at commit 6cd2e30.

| Line | What it fixes |
|---|---|
| 17, 18 | The Sidewinder is one of the templates of step 1; the scanned sheets of step 2 are Arnaud's own Sidewinder sheets. |
| 65 | A CCR model is a type of rebreather (the Sidewinder is the example); checklists are attached to a model. |
| 87 | Timed steps: the application shows the duration and offers a timer. When a checklist has no duration for the negative or the positive check, the default is 3 minutes. |
| 88 | Pre-breathe: step and timer kept; the step can stay unticked; the application does not describe the pre-breathe as a test of the scrubber. |
| 89 | Scrubber time is in scope as an optional field. |
| 93 | Every step becomes a tick, also when the paper form prints no tick box. |
| 94 | The millivolts of the O2 sensors are mandatory values. |
| 95 | Steps that happen at or after entering the water, and all pre-entry lists, are shown as a reminder only. |
| 96 | "Dive Location" and "Dive Buddy" are optional fields that any checklist can have. |
| 97 | A limit to confirm and a value to record (the Sidewinder battery voltage): ticking is mandatory, writing the value is optional. |
| 98 | Conflicting limits: the most conservative, also for durations; a duration that is a maximum is decided case by case. |
| 99 | A manufacturer's checklist against its own manual: the more conservative wins. |
| 100 | Spelling mistakes of the paper forms are corrected. |
| 102 to 122 | The linearity worksheet: readings in air then in O2 (lines 108 to 111), shown at the relevant steps (115), percentage with 2 decimals (116), below 75% critical (119), "the Sidewinder, with this linearity worksheet" (122). |
| 127 | A cell records its manufacture date and its installation date. |
| 129 | The number of cells is mostly defined by the model; the vast majority of models have 3. |
| 135 | A checklist's own range and the cell type's levels: the most conservative applies; a value outside the range printed by a checklist is a warning. |
| 137 to 139 | Galvanic cells: end of life counted from installation, 12 months by default; second warning at 18 months from manufacture. |
| 140 | Millivolts in air: info below 10, warning below 9.5, critical below 9; "The 9 mV is the lower side of the KISS range for the K-22D sensor"; no upper limit in the cell type. |
| 141 | Millivolts in O2: critical below 35 mV; no upper limit in the cell type. |
| 142 | Linearity below 75% is a critical warning. |
| 161 | After validation, for every CCR: "Always perform a bubble check" and "Always know your PO2". |
| 178 | On the scans, the computer battery voltage is written in the margin because the paper form has no field for it. |
| 186 | The application ships with a checklist for the Sidewinder; "We have the rights to ship them." |
| 188 | The Sidewinder checklist gets a real field for the computer battery voltage; tick mandatory, value optional. |
| 189 | "v4" is the Protec versioning, not ours. |
| 190 | The Sidewinder pre-configured checklist "merges the Protec sheet with the manufacturer's own" Predive Checklist, named with "(KISS manual R.5)". "The merged checklist needs my validation." |
| 191 | When a checklist prints a limit but no blank, the pre-configured checklist adds a field to record the value. |
| 193 | The only "1.25" of the file: the rEvo battery voltages. The Sidewinder's ">1.25V" is not written in REQUIREMENTS.md. |
| 194 | Each titled checklist of a document is a separate checklist in the application; pre-entry lists are reminders. |
| 201 | Sidewinder loop tests: durations of the KISS manual. Negative test: timer stops at 60 seconds, no possibility to keep going, the manual's sentence is shown. Positive test: default of 3 minutes. |
| 204 | Post-dive checklists are not in the first version (the manual's page 55, "POST DIVE CHECK LIST", is one). |
| 205 | Versions are our own; an "About" or "Info" tab names the manufacturer's document and revision. |
| 225 | Glossary: ".18/.19" is the PO2 during the negative check, around 0.18 or 0.19 bar. |
| 226 | Glossary: "Tower" has the meaning of the KISS manual. |

Also settled outside REQUIREMENTS.md: Arnaud's Sidewinder has KISS K-22D sensors (`docs/step-3/report.md`, answers, question 2).

## Part C. Questions for Arnaud

Each question can be answered by its number. None is answered here.

Shape of the merged checklist

1. The Protec sheet is one list of 14 steps. The KISS checklist is two sheets under one title: 17 items "prior to suiting up" (gases, bailout, sensor age, batteries, absorbent hours, dive data) and 12 items before entering the water (tests, cylinders, calibration, pre-breathe). Do you want the merged Sidewinder checklist as one list, or as several checklists, and which ones?
2. When the two documents put the same things in a different order, which one leads: the Protec order, the KISS order, or an order you give step by step?
3. The Protec steps are instructions ("Perform negative check on air"). The KISS items are statements ("I have done a negative pressure test on the fully assembled KISS rebreather and it maintains full vacuum pressure."). Which style do you want, and when both documents have the same step, whose words are kept?
4. The Protec sheet says "bayonets", "plastic clip" and "top boltsnaps". The KISS manual says "quick disconnect hose stubs", "retaining circ clip" and "snap bolts". Which vocabulary goes in the merged checklist? Is the "plastic clip" of the Protec step "Attach towers, secure with plastic clip" the "retaining circ clip" of the counterlung attachment?
5. The KISS checklist is written for all KISS units: it says "BOV/DSV", "counterlung's" (plural), "the bailout regulator", "wing and drysuit inflation". The Sidewinder addendum says the unit has a DSV with no bailout system and a single counterlung. Do we adapt these words to the Sidewinder, or keep the manufacturer's text as printed?
6. The KISS sheets ask for the diver's initials before each item. REQUIREMENTS.md makes every step a tick. Is a tick enough, with no initials?
7. The Protec steps of assembly (pack the canisters, o-rings, heads, counterlung, towers, mouthpiece, loop, oxygen cylinder) have no equivalent in the KISS checklist, which starts with an assembled unit. Are they all kept?

Sensors and calibration

8. The KISS item "`The millivolt readings on my sensors is: _____; _____; _____.`" does not say in which gas. Is it the same reading as the first Protec step (millivolts in air, column 1 of the linearity worksheet), so that the two become one step?
9. Order of the gases. Protec: millivolts in air first, then the oxygen flush and the calibration. KISS checklist: "I’ve calibrated the sensors in oxygen. I have verified the sensor readings in air." The manual also calibrates in oxygen first and verifies in air after. Which order goes in the merged checklist?
10. Do you want a step to verify the readings in air after the oxygen calibration, as the KISS checklist has ("I have verified the sensor readings in air.")? In the manual it means removing a loop hose and breathing through the loop for "a few minutes" until the oxygen drops.
11. Protec says "Calibrate if necessary". The KISS item says "I’ve calibrated the sensors in oxygen." The manual says not to calibrate "if they are reading within a 1/2 percent" and to recalibrate "every time the absorbent is changed". Which rule does the merged checklist show?
12. How is the loop flushed with oxygen on the Sidewinder checklist: the Protec way ("Open mouthpiece slightly, flush with oxygen"), or the manual's way (empty the loop by mouth, close it, add oxygen until the exhaust valve burps, "3 to 4 flushes")? Or should the step not describe the method?
13. The manual gives ranges that neither checklist prints: 9 to 13 mV in air for the K-22D, and 35 to 60 mV in oxygen for good sensors. Should the merged checklist print them on its millivolt steps? If it does, REQUIREMENTS.md line 135 makes a reading outside the printed range a warning, for example above 13 mV in air, while line 140 says the cell type has no upper limit in air.
14. The KISS item "`My sensors are ________ months old.`" has one blank for the three sensors. The application already knows the installation date of each cell. Do we keep this step, and if so does the diver type a number or confirm the age the application shows?
15. During the oxygen flush the Protec step says "Monitor cells for smooth, even increases". The KISS checklist has nothing like it. Is this sentence kept in the merged checklist?

Loop tests and mouthpiece

16. Negative test. Protec: "(should hold .18/.19)". KISS checklist: "it maintains full vacuum pressure". The manual gives other signs: counterlung completely flat, hoses that do not move, a "whoosh" when the mouthpiece is opened. Which of these criteria does the step show?
17. Positive test. Protec does it after the oxygen flush and asks that "cells maintain above 1.00". The KISS checklist says "it maintains full pressure" and places the test before the oxygen valve is opened; the manual does it by exhaling into the loop, with the oxygen valve closed. Which method and which criterion go in the merged checklist?
18. The manual says that after calibration a Shearwater computer reads .98, not 1.00 (default calibration gas of 98%). Is "above 1.00" still the right figure for the positive test on your unit?
19. The KISS checklist has an item of its own for the loop hoses: "I have done a breathing hose positive and negative pressure test to ensure that my loop hoses are not damaged." The manual does not describe this test. Do we add it, and how is it done on the Sidewinder?
20. Mushroom valves. Protec: "Inspect mouthpiece, and perform mushroom valve check", during assembly. KISS: valve disks "flat and smooth", a "BOV/DSV positive and negative diaphragm test", and gas flow "left to right", as the first item before entering the water. One step or two, with which words, and where?
21. The Protec sheet ends with "Open mouthpiece to put loop to ambient pressure, close DSV", after the positive check. The KISS checklist has no such step; the manual has it inside the calibration, before calibrating. Where does it go in the merged checklist?
22. The KISS item of the positive test also says: "I have ensured that the counterlung's are properly positioned and not twisted or restricted in any way." The Protec sheet only has "Inspect and lube counterlung o-rings, mount counterlung". Is this check of the position of the counterlung added, and where?

Gases and cylinders

23. Oxygen. Protec: "Mount O2, properly route hose and 1st stage. Leave tank off." The KISS checklist has an item that opens the oxygen valve, writes the cylinder pressure, tests the manual add valve "while breathing on the unit" and listens for the constant flow; it comes after the loop tests and before the calibration. Do we add it, where, and with a field for the pressure?
24. Gas analysis. The KISS checklist asks for the oxygen percentage of the oxygen cylinder, and for the gas in the diluent/bailout cylinder, in a second and in a third bailout cylinder, and in any other cylinder. The Protec sheet has nothing on gas. Which of these items are added, and for how many cylinders by default?
25. For the diluent and bailout gases the KISS sheet prints one blank for the name of the mix and no blank for the percentages. Do you want one text field per cylinder, or fields for the oxygen and helium percentages?
26. Diluent. The KISS checklist has an item for connecting the diluent/bailout cylinder: cylinder full, pressure written, no leak on the gauge, ADV and bailout regulator working. Do we add it, with a field for the pressure?
27. Bailout. The KISS checklist has four items about bailout: the system is in working order, it suits the planned depth (with a blank for the depth), the size of the cylinder is adequate and its regulator works, and "My buddy and I have practiced bailout procedures". Which are added?
28. The second KISS sheet ends with a red line: "The diluent tank is NOT an adequate gas supply for emergency situations." Should the merged checklist show it as a note?
29. The KISS item about the bailout cylinder also says: "I have also ensured that my wing and drysuit inflation are working correctly." The Protec sheet has nothing on the wing or the drysuit. Is it added?

Batteries, computer and absorbent

30. Battery voltage. Protec prints a limit, ">1.25V"; the KISS checklist prints a blank and no limit; no KISS or Shearwater document read so far prints 1.25 V. Is ">1.25V" kept as the limit of the merged checklist, and which computer and which battery does it assume?
31. The KISS checklist also has "`My PPO2 display uses ________ batteries and they have ________ hours left on them.`" and "My dive computer is in perfect working order." On your unit, is the "PPO2 display" the same device as the computer? Which of these two items are added?
32. Protec starts with "Turn on computer". The KISS checklist has "I have turned my displays on." in the middle of its second sheet, after the loop tests. One step, and where?
33. Absorbent. The KISS item asks for the hours used and the hours left. The only durations in the manual are for the Orca Spirit (2 hours at 10°C/50°F, 3.5 hours at 24°C/75°F, and "not recommended for use in water colder than 10C / 50F"); the Sidewinder addendum gives none. Do we add the item, as two free fields or as the optional scrubber time field of REQUIREMENTS.md? Is there a total duration for the Sidewinder that the application should know, and from which source?

Dive data, end of the checklist, and the manual's prose

34. The KISS sheets ask for data about the dive and the diver: planned depth, planned set point, today's dive number, surface interval, CNS, weight carried. Which of these become fields of the Sidewinder checklist, and in which units? What does "TODAY’S DIVE NUMBER" count?
35. Pre-breathe. The KISS checklist has "I have pre-breathed my KISS rebreather for at least 5 minutes before entering the water." The Protec sheet has no pre-breathe step. Is it added to the Sidewinder checklist? (REQUIREMENTS.md already says how a pre-breathe step behaves: a timer, and it can stay unticked.)
36. The last two KISS items happen at the entry and in the water: the double check that cylinders are open, displays on and computer programmed, and the bubble check with the buddy. Are both shown as reminders at the end of the Sidewinder checklist, as REQUIREMENTS.md does for such steps?
37. The manual tells the diver to check things before diving that neither checklist has as a step: "CHECK THE TOWERS PRIOR TO DIVING TO ENSURE THEY ARE TIGHT", an OPV on the oxygen first stage, a visual check that the absorbent has not settled after transport, and the mark that fixes the position of the towers on the canister. Do you want any of them as steps?
38. The calibration, the test procedures and the absorbent durations are in the Orca Spirit part of the manual, written for a bailout mouthpiece and two counterlungs. The Sidewinder addendum only says "It is important that the general procedures in this manual are followed." Apart from the loop test durations you already settled, do these procedures apply to your Sidewinder as written?
39. REQUIREMENTS.md names the KISS manual R.5 (file dated 2019). The manual says it can change and that updates are announced in the KISS Facebook groups. Do you know of a newer revision, or of a KISS checklist written for the Sidewinder alone?
40. The application will ship the manufacturer's wording inside the merged checklist. REQUIREMENTS.md says "We have the rights to ship them" about the checklists of `input_data`. Does that cover the text of the KISS manual? The manual prints no copyright or reuse statement.
