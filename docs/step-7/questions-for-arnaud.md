# Step 7: open questions for Arnaud

Started on 2026-12-05, during milestone M0. One list for every question that waits for Arnaud, with labels that do not change. He answers in the chat by label, or on the `Arnaud:` line here. An answered question stays in the list with his words.

"I do not know" is a valid answer: the point then stays open. Silence accepts nothing.

Where the labels come from: K = GitHub and tools; N = the sheets of 2026-12-04; R = the new reading of REQUIREMENTS.md ([requirements-findings.md](requirements-findings.md), which gives the quotes behind each R); U = the interface, raised by the reviewers of the first code; F = the content sheets: how they are validated, and rules that concern every unit ([FORMAT.md](../content/FORMAT.md) says how a sheet waits for one of these answers); W = sentences of REQUIREMENTS.md that are stale or unclear; J = the rules that judge a run (milestone M3, [rules.md](rules.md), "Open points").

## The batch after the trip (2026-12-23)

On 2026-12-23 you wrote: "the trip is over, the test went well." These are the diving questions that were kept for that moment, in one place. Nothing here is about presentation. Answer by label in the chat, or on the `Arnaud:` lines; "I do not know" is a valid answer.

### First: the seven that hold a gate

Each of these holds one requirement that is not proven: CHK-32 (milestone M5: R2 and R14), FIELD-43 (M6: R17, with R15), CHK-47 (M7: the question after Q15, with R16); R18 holds a setting.

- **R2.** It is in Part 2 below, with its `Arnaud:` line ("Cells created for a past checklist").

**R14. With R2: the type and the manufacture date of a cell created for a past checklist.** REQUIREMENTS.md says of a checklist dated in the past: "If no cell is recorded for that date, the value is recorded and the cells are created on demand (obviously the unit had cells at that time)." R2 asks which installation date such a cell gets. It also needs a cell type (the levels of its type judge the millivolts of that checklist) and it has no manufacture date: do you type the type and the dates, or does it take those of the cell installed now at that position? With R2, when the cells of a past checklist are built (after the trip).

- Arnaud: Type the info with pre-filled data from the installed cells.

**After Q15 of the sheet of the application's texts** (the two closing lines are shown for "a scanned paper list" dated "the same day as the scan"): for a picture picked from the gallery, which day is the day of the scan; which date is compared, the one written on the paper or the date field after the review; and how a past checklist typed by hand is told from a run whose date was edited. At the milestone of the import (M7 and the import milestones of the plan).

- Arnaud: the one written on paper has priority.

**R15. "Keep going" after a long absence, and the time held.** REQUIREMENTS.md says: "The time a test was really held is recorded." When a timer is left running, the application is left for a long time, and "keep going" is chosen on the way back, the whole time since the start is recorded as the time held. Is that the time a test was really held? At the gate of M6 (filed by decision D65 (o)).

- Arnaud: Yes it is 

**R16. An abort before any reading, and the age of a cell.** A checklist aborted before any reading is typed records no warning for the age of a cell, though the screen showed that warning at the first row of the readings. Should the record of such an abort carry it? At the gate of M7 (filed by decision D65 (o)).

- Arnaud: Yes it should carry it

**R17. What "can be modified" covers at the end of a timer.** REQUIREMENTS.md says: "End of a timer: the application shows it, vibrates and plays a sound; this behaviour can be modified in the settings." Which of the three can a diver turn off: the sound, the vibration, both, also what the screen shows? And is it enough that the application's settings open the settings of Android for its timer alerts, where the sound and the vibration are changed, or do you want switches inside the application? At the gate of M6, with the settings of the end of a timer (after the trip; decision D86).

- Arnaud: either the sound or the vibrations, both cannot be OFF at the same time (but they can be ON at the same time).

**R18. The delay of the offer to redo the positive check, as a setting.** REQUIREMENTS.md says: "The offer appears after 6 hours by default (or else we might bug the cave divers, who often have a long walk to their dive site)"; the plan makes that delay a setting. (a) Is there a largest delay that a diver may set? (b) May he turn the offer off altogether? Before the setting is built (after the trip; decision D91).

- Arnaud: a) Yes (up to 24h). b) Yes (it's his/her responsibility)

### Then: the others, each where it already stands

- In Part 1 and Part 2 below, each with its `Arnaud:` line: **W12** (a sentence for REQUIREMENTS.md on the place of the breathing hose test: yes, or your words), **R4**, **R8**, **R9**, **R10**, **R11**, **F14** (b), **R12**.
- On the cell types sheet, [docs/content/cell-types.md](../content/cell-types.md), "Questions for Arnaud": **Q1** to **Q4**, each with its `Arnaud:` line.
- Told to you in the chat on 2026-12-09 and not answered ([chat-2026-12-09-sidewinder.md](chat-2026-12-09-sidewinder.md)): the note R32 of the Sidewinder sheet (the sentence of the KISS checklist "This pre-dive check should be done after your unit has been assembled…") kept its place when the breathing hose test moved, and so now comes after that test. Do you want it moved too?

  - Arnaud: 

## Follow-ups to your answers of 2026-12-23

Your answers of 2026-12-23 are read one by one in [reviews/answers-2026-12-23/](reviews/answers-2026-12-23/). Nine points are left where your words do not say enough to build on (FU1 to FU9), and two more were found on 2026-12-24 (FU10 and FU11, at the end of this section). Each is one line to answer; nothing here is about presentation. What your other answers settle is being built without waiting for these.

**FU1 (after R2). The installation date of a cell created for a past checklist.** You wrote that the date in my example was a mistake: noted, your cells are in since June 2025. The case I meant: you type an old paper checklist, the application has no cell at a position for that date, and it creates one. By your answer to R14 you type its info, pre-filled from the installed cell. Is its installation date one of the things you type? Yes or no.

- Arnaud: yes

**FU2 (after R4). Which age is judged on a past checklist.** You answered "yes it does". My example gave no manufacture date, so I cannot tell which rule you had in mind. For a paper checklist that you type today and that is dated 2026-03-15, the application judges: a) the age of the cell on 2026-03-15, the date written on the checklist; b) the age of the cell on the day you type it. a or b.

- Arnaud: a

**FU3 (after R10). A unit with only some of its cells entered.** You answered "a) yes. b) critical." For a unit with two of its three cells entered: critical too, or a lower level?

- Arnaud: warning

**FU4 (after R11). The numbers a diver may type for a level.** You answered "a) yes" to "does the application refuse some numbers, or warn". (1) Is a bad number refused, or accepted with a warning? (2) Which numbers are bad: is 0 bad (0 mV, 0 months), and is there a largest age, in months for a galvanic cell and in years for a solid state sensor? (3) May two levels of one reading have the same number, for example a warning below 9 mV and a critical level below 9 mV?

- Arnaud: 1) Accepted with a warning. 2) 0 is bad (0 mV is a completely dead cell), no largest age (age for cells is more an indicator than a definitive value, the mV range and speed of increase are the real important data). 3) No, a critical level must be lesser than the warning level (worst case if warning is set to 9 mV, critical has to be set to 8.9 mV).

**FU5 (after R12). A solid state sensor on a Sidewinder, below 9 mV in air.** You answered "warning". On the Sidewinder sheet (Q45) you chose red above 13 mV in air, because the page of the KISS manual that gives 9 to 13 mV says "If even just one of these 3 items doesn't comply, DO NOT DIVE!!!!". Below 9 mV in air, for a solid state sensor: a) orange, as you answered; b) red, as above 13 mV. a or b.

- Arnaud: b (that point is moot because the Sidewinder does not support solid state cells and any such modifications is not supported by the app)

**FU6 (after F14). The 75% and the manufacture date of a solid state sensor.** (a) You wrote "a level that each cell carries"; my question said "each cell type". Is the 75% a level of each cell type (one for galvanic cells, one for solid state sensors), or a number on each single cell of a unit? (b) You wrote "no (it shoud be 5 years to remain consistent)". For a solid state sensor: a) a warning at 5 years from its manufacture date, beside the 5 years from installation; b) no warning from the manufacture date at all. a or b.

- Arnaud: (a) each cell type (my mistake sorry). (b) b

**FU7 (after R16). An abort after some readings.** You answered that the record of a checklist aborted before any reading carries the age warning of a cell. For a checklist aborted after some readings are typed: does its record also carry the age warning of the cells that have no reading yet? Yes or no.

- Arnaud: yes

**FU8 (after the question that followed Q15). A past checklist typed by hand.** You answered "the one written on paper has priority". One part is left. REQUIREMENTS.md says that the two closing lines ("Always perform a bubble check." and "Always know your PO2!") "are not shown when a scanned sheet or a past checklist typed by hand is validated", and that a past checklist is added by hand by changing the date. A checklist can also be started the evening before a dive and completed the next morning. When is a checklist "a past checklist typed by hand": a) as soon as you change its date to an earlier day; b) something else, in your words.

- Arnaud: a

**FU9 (after U3). Extra decimals.** You added: "The exception is the correclty formatted number with 2 decimal, we should just silently drop the extra decimal and accept the value." Example: the field takes 2 decimals and you type 10.2399. The application keeps 10.23 (cut, not rounded) and shows no message. Is that right? Yes or no.

- Arnaud: yes

**FU10 (found while the texts were put on their sheet). A checklist that the application cannot judge or cannot read.** REQUIREMENTS.md says of a checklist with a critical warning: "The application still never blocks: the diver can complete the checklist." Today there is one case where the application does block: when it cannot judge the checklist (its rules cannot be applied to what is stored) or cannot read it, the checklist can only be aborted or cancelled, not completed, and the screen says so ("it cannot be completed": the texts TX401, TX609 and TX610 of the texts sheet). That choice was mine, not yours. In that case: a) the diver can still complete the checklist, and it is recorded with no warning judged; b) abort or cancel is the only way out, as today. a or b.

- Arnaud: b

**FU11 (seen on the device run of 2026-12-24). A timer stopped by an abort.** REQUIREMENTS.md says: "A timed test stopped before its duration is recorded and is a warning". When you abort a checklist while a timer is running, the application stops that timer, and the record of the aborted checklist then carries, on that step, the time held and "Critical warning: The test was stopped before its duration." (critical for the negative and the positive check), though you did not stop the test yourself: the abort did. Is that what the record of an aborted checklist should say: a) yes, as today; b) the time held is recorded, with no warning for a timer that the abort stopped.

- Arnaud: b (the checklist was aborted, so we don't know if the timed check would have completed. The fact that the diver abort the checklist is a strong indication that he knows that his CCR is not safe to dive).

## Follow-ups to your answers of 2026-12-25

Your answers of 2026-12-25 (FU1 to FU11) are read one by one in [reviews/answers-2026-12-25/check-of-the-readings.md](reviews/answers-2026-12-25/check-of-the-readings.md). What they settle is being built. Seven points are left where your words do not say enough to build on. Each is one line to answer; nothing here is about presentation.

**FU12 (after FU5 and R9). A solid state sensor on a Sidewinder.** You wrote that the point of FU5 is moot "because the Sidewinder does not support solid state cells and any such modifications is not supported by the app". Today the application offers the solid state sensor on every unit, with an orange warning on a unit that is not a Symbios: that comes from your answer R9 ("a) yes. b) a warning."). On a Sidewinder: a) still offered with that warning, as today; b) not offered at all. a or b. (The sentence W30 for REQUIREMENTS.md says "offered, with a warning": it is held until this answer.)

- Arnaud:

**FU13 (after FU1). The cell created for a past checklist: when it was taken out.** You type its installation date. That cell is no longer in the unit today (another cell is installed at its position). Its removal date: a) you type it too; b) the application takes the installation date of the cell that is at that position now. a or b.

- Arnaud:

**FU14 (after FU3). One cell entered out of three.** You answered "warning" for a unit with two of its three cells entered. Is it "warning" for every unit with at least one cell entered but not all of them (one of three, four of five)? Yes or no.

- Arnaud:

**FU15 (after FU4). Two levels with the same number, and other zeros.** (a) You wrote that a critical level must be lesser than the warning level. When a diver types a number that makes two levels of one reading equal: a) the number is refused, as a number that puts the levels out of order is refused today; b) it is accepted with a warning, as 0 is. (b) You wrote "0 is bad" and gave the reason for 0 mV. Is 0 also a bad number for an age (0 months, 0 years) and for the linearity limit (0 %)? Yes or no.

- Arnaud:

**FU16 (after FU6; this is Q4 of the cell types sheet). The missing manufacture date of a solid state sensor.** A solid state sensor has no warning from its manufacture date (your FU6 (b)). Is the blue info "the manufacture date is missing" still shown for a solid state sensor whose manufacture date is empty? Yes or no.

- Arnaud:

**FU17 (after FU7). The record of an aborted checklist and the missing dates.** The record of an aborted checklist carries the age warning of the cells that have no reading yet. Does it also carry, for those cells, the blue info of a missing installation date or of a missing manufacture date? Yes or no.

- Arnaud:

**FU18 (after FU8). A past checklist typed by hand.** (a) You change the date of a checklist to an earlier day, then back to the day you started it: is it still "a past checklist typed by hand" (the two closing lines not shown)? Yes or no. (b) When a past checklist typed by hand is validated, the two closing lines are not shown. Are the reminder lists that follow the checklist (the lists of things to remember after the checklist) still shown? Yes or no.

- Arnaud:

## Sentences for REQUIREMENTS.md from your answers of 2026-12-23 (W13 to W38)

The five sentences you said yes to or worded are in REQUIREMENTS.md since 2026-12-23 (W8, W12, W1, W2, and line 210 for W4). Your other answers of that day are not in it yet: 26 sentences are proposed in [reviews/answers-2026-12-23/proposed-sentences.md](reviews/answers-2026-12-23/proposed-sentences.md), each with the line it concerns, where it goes, and your words. Each says only what your answer says, for the case the question asked. Eleven are marked optional there (REQUIREMENTS.md does not need them). Nothing waits for this: what your answers settle is built from your answers.

One answer is enough: "all yes", or "all yes but W.. and W..", with your words for those.

- Arnaud: all yes

## Part 1: needed now (milestone M0 and the first content sheet)

### GitHub and tools

**K1. The token.** You pasted the token of your personal account in the chat on 2026-12-05. It is in the transcript of the session on your disk. Will you revoke it and put a new one in `.env`?

- Arnaud (chat, 2026-12-05): "I put a new scoped one in `.env`"

**K2. CLAUDE.md.** It still says "Never use the `gh` tool, for anything", which your new rule contradicts. May the main session replace that line with: "`gh` is logged in on Arnaud's professional GitHub account: never run it directly. For this project use `tools/gh-perso.sh`, which runs `gh` as his personal account with the token of `.env`. Never print or commit `.env`. Only the main session uses it."

- Arnaud (chat, 2026-12-05): "Yes replace it please". Done the same day.

**K3. The invalid `GH_TOKEN` in `.claude/settings.json`.** It makes a plain `gh` fail inside this project, so a slip cannot write as your professional account; `tools/gh-perso.sh` overrides it for its own command. The line is in the file, not committed. Keep it, and may the main session commit it?

- Arnaud (chat, 2026-12-05): "Keep it (this will be the default if no `.env` is available, correct?)". Answer given to him: the invalid token is what a plain `gh` gets in every Claude Code session of this project, with or without `.env`; without `.env`, `tools/gh-perso.sh` stops with an error and does not fall back to a plain `gh`.

**K4. Pushes.** Your git asks `gh` for the login to github.com. With the personal token a push goes out as `arnauddupuis`. The main session still pushes only when you ask. Is that right?

- Arnaud (chat, 2026-12-05): "Yes it's alright. `arnauddupuis` is my personnal account and `adupuis` my professional one."

### The sheets of 2026-12-04

**N2.12.** O2ptima sheet, step 15, second value: one reader saw "52.3", the other "52-3". Which mark did you write between the 2 and the 3: a dot, or something else?

- Arnaud: it is a dot (52.3)

### The first build

**R1. The disclaimer in a test build.** May a build go to the testers, or to your own phone at the end of M1, with a disclaimer text that you have not validated yet? Or does every build wait for your validation of that text?

- Arnaud: yes it can (I already have requests from people on the boat)

**U1. The language at first start.** REQUIREMENTS.md says "English by default". On a phone set to French, does the application start in French, or in English until you choose French in the settings? The code written today follows the phone, and falls back to English for a language we do not have.

- Arnaud: "The application does follow the language of the phone." (chat, 2026-12-05, given with his answer to Q17 of `docs/content/app-texts.md`)

**U2. The time of a checklist.** The date is YYYY-MM-DD. For the time, is "14:05" (24 hours, no seconds) right in every language, English included?

- Arnaud: Yes

**U3. Numbers typed with something around them.** The diver types " 10.2" with a space, or "52 mV" with the unit. Should the application accept it silently and keep 10.2 and 52, or refuse it and show a message? Today it refuses. (A second decimal mark, letters inside the number and thousands separators are always refused.)

- Arnaud: Refuse and show a message. The exception is the correclty formatted number with 2 decimal, we should just silently drop the extra decimal and accept the value.

**U4. The calendar.** In our date field the date is typed and shown as YYYY-MM-DD. If the diver opens the calendar instead, the top of the calendar window shows the chosen day in the phone's style, for example "Wed, Dec 2". Is that acceptable, or must that line be YYYY-MM-DD too?

- Arnaud: it's acceptable 

**U5. The colours.** The first themes are grey, with colour kept for the three warning levels (blue, orange, red). To be readable in sunlight the orange is dark, close to brown, in the light theme, and the reds are pale in the dark theme. The four themes are shown in [themes-preview.png](themes-preview.png): a sample screen in light, dark, light high contrast and dark high contrast (the texts in it are examples, not texts of the application). Is "grey, with colour only for warnings" the direction you want, and do these blues, oranges and reds read as blue, orange and red to you?

- Arnaud: They'll do for now but ultimately I want to have themes that resemble Unabara's themes (park that for later). 

**U6. Red for a wrong entry.** Android's usual colour for "this field is wrong" (a date that does not exist, for example) is red, which is also the colour of a critical warning. Should a wrong entry get another colour, so that red only ever means "critical warning"?

- Arnaud: it's ok for now (Critical warning has an icon on top of the color). We may revisit this at a later time.

**U7. The back gesture on the disclaimer.** On the disclaimer, the back gesture leaves the application, as it does on the first screen of any Android application; the disclaimer shows again at the next start. Is that right, or should back do nothing there, so that the diver must accept or use the home button? One more case: if something opened a screen behind the disclaimer (a notification, later), back closes that hidden screen first, and nothing visible changes.

- Arnaud: it's alright. Leaving the app before accepting the disclaimer means that it wasn't accepted, so it should be shown again next time. Preventing the app to close is just adding pain in the user experience. We should not do that.

**U9. A disclaimer whose text changes.** A tester ticked "Do not show anymore" on today's draft text. Later you validate another text. Must the new text be shown to that tester once again? Today it is: the application remembers which text was accepted.

- Arnaud: Yes, if the disclaimer changes it should be shown again.

**U8. The texts of the first screens.** They are drafts, marked as such in the code, and they will come to you on the sheet of the application's texts with their French: the disclaimer (today only your sentence "The application does not replace the manufacturer's procedures or proper rebreather training."), "Do not show anymore", "Accept", and one new sentence shown if a part of a screen fails: "This part of the screen could not be shown." One point can be answered now: which word do divers use for "rebreather" in French, Spanish, German and Polish? The drafts use "recycleur" in French and keep "rebreather" in the three others.

- Arnaud: that's correct

**U10. "When the application starts".** The disclaimer "is shown when the application starts". Today that means a fresh start. If the application was left in the background and comes back hours later, still alive, it is not shown again. Is that right?

- Arnaud: "No. It shows when the application starts and it remains on until the diver click on "Accept". But it does not show every time the app loose focus and comes back from the background." (written on TX1 of `docs/content/app-texts.md`, 2026-12-05)
- Arnaud (chat, 2026-12-05), to "The application was left in the background for hours and comes back, still running: is the disclaimer shown again? Yes or no.": "No, it's going to be a huge pain in the butt to have that kind of reminder every few hours."

**U11. The copyright notice.** REQUIREMENTS.md says "The copyright owner is Arnaud Dupuis." Where must the notice appear (the "About" screen, a NOTICE file, both), with which year, and does every source file get the Apache header?

- Arnaud: both, starting 2026, yes for the Apache header

### The content sheets

**F12. An "ok" in the chat.** When you write in the chat "R1 to R20 ok" about a content sheet, may the main session record it on those rows as your validation, with the date? Or does only an "ok" that you type in the file count?

- Arnaud: yes !

**F6. The label of a field.** REQUIREMENTS.md says every field has "a label to identify it". Is the label a text that the diver reads, for example "Ext." beside a voltage or the name of a battery on a chart, which you then validate on the sheet? Or an internal name that the diver never sees?

- Arnaud: the label is internal (for us to idenitfy the field)

**F2. A value exactly on a printed limit.** The forms print limits in several ways: "(>1.25V)", "(min 7.6V)", "Readings should be between 10 and 14 mV", "9.0 to 10.0 bar". REQUIREMENTS.md says, for the FX CCR tables only, that "a value exactly on the tolerance is inside it". Is there one rule for all printed limits (a value exactly on the printed number is inside the limit, no warning), or do you decide it row by row on each sheet? Example: the Sidewinder battery at exactly 1.25 V with "(>1.25V)".

- Arnaud: "It's a rule for all printed limits." (chat, 2026-12-07)

**F25. The rule of F2, in one case.** You answered F2: "It's a rule for all printed limits." Your two answers on the Sidewinder sheet: exactly 1.25 V with the printed "(>1.25V)" is a warning (Q17); exactly 13 mV with "between 9 and 13" is not (Q46). Which rule is it? a) A printed limit is read as it is written: ">" or "<" leaves the number itself outside, and "between", "min", "max" or "x to y" keep it inside. b) A value exactly on the printed number is always inside the limit: then exactly 1.25 V raises nothing, and Q17 changes. a or b.

- Arnaud: "Rule a" (chat, 2026-12-07)

**F1. Sub-steps.** The FX CCR form prints lettered sub-steps under a step ("A. Change to .19 Setpoint" under step 3), and only the step has a tick box on paper. In the application, does each sub-step get its own tick, or do you tick only the step?

- Arnaud: let's follow the FX form and put a tick only on the step

**F16. A printed blank with no rule.** A form prints a blank to fill, for example a cylinder pressure or a gas content, and no sentence of yours says whether it must be filled. Is writing the value required to complete the checklist, or optional? One rule for all such blanks, or row by row? (Decided already: sensor millivolts are required; a value beside a limit to confirm is optional.)

- Arnaud: 

**F17. "Keep going" on a printed minimum.** A form prints a minimum, for example "for at least 5 minutes" or "(30 seconds min)". When the timer reaches it, may the diver let it run on? (Decided already: on a maximum, no.)

- Arnaud: 

**F18. The marks of the paper forms.** The rEvo form marks some items with `**` and square brackets, the O2ptima form prints `***` around a line, the FX CCR prints bullets. Does the diver see these marks in the application, or only the text without them?

- Arnaud: only the text without the marks

**F21. A printed state with no number.** Some forms print a state to check and no number: "the cylinder is full", "it maintains full pressure", "stable". Is such a step only words to confirm with the tick, with no warning? Or do you give a limit for some of them, sheet by sheet? (On the Sidewinder sheet this is Q34.)

- Arnaud: confirm with a tick

**F22. Printed words that tell the diver to compute.** Some forms tell the diver to fill a column that the application computes itself: Protec "fill in column 1 and 2 of Linearity Worksheet" (column 2 is computed), FX CCR "Expected in O2 (divide measured air values by .21)". Are these words kept as printed, or changed so that they no longer ask the diver to compute?

- Arnaud: change so that they no longer ask the diver to compute

**F23. Logos and page numbers.** The forms print a logo ("PROTEC DIVE CENTERS") and page numbers ("53", "54"). Are they left out of the application, on every unit? (On the Sidewinder sheet this is Q39.)

- Arnaud: yes: left out of the application on every unit

**F24. "Dive Location" and "Dive Buddy".** REQUIREMENTS.md says that they "are optional fields that any checklist can have." Does every pre-configured checklist get both fields, also when its form prints neither? (On the Sidewinder sheet this is Q5.)

- Arnaud: yes (as optional fields)

**F10. Our version of a checklist.** Proposed: a whole number (1, 2, 3…) that goes up by one each time a validated checklist changes, a corrected word included. Do you agree?

- Arnaud: agreed

**F11. The general values.** REQUIREMENTS.md gives values that belong to no unit: "60 seconds for the negative check, as a maximum, and 3 minutes for the positive check", "after 6 hours by default", "1 month before the limit", "the 28 of that month". Proposed: they are listed in one part of the cell types sheet and you validate them there, line by line, like the rest. Do you agree?

- Arnaud: agreed

**F20. The word that accepts a block.** On the sheet of the application's texts you wrote "validated" on TX3 and TX12. The script reads only `ok (2026-12-05)`, the word "ok" and a date, as your acceptance of a block. Where you write "validated" or "ok" on a block, may the main session write it as `ok` with the date of your line? Or do you type `ok (date)` yourself?

- Arnaud: "Yes you may, it is what I meant." (chat, 2026-12-05)

**W5. Your answers of 2026-12-05 and REQUIREMENTS.md.** Four answers that you gave on the sheet of the application's texts are not in REQUIREMENTS.md. (a) "a sentence always starts with a majuscule", for the whole application; line 11 still writes "do not show anymore". (b) The disclaimer: "it does not show every time the app loose focus and comes back from the background". (c) The two closing lines are not shown for a past sheet, and "the exception is if the manual sheet is dated from the same day"; the plan, milestone M7, says "the two closing lines after a completion only". (d) The final question is "written above the buttons of the final confirmation"; default P11 of the plan said "The big button shows the question of CHK-10". Do you want them written into REQUIREMENTS.md, in your words, for you to read in the diff? Or do they stay on the sheet only?

- Arnaud: "Yes please" (chat, 2026-12-05)
- Note of the main session, not his words: point (d) fell the same day. To Q16 of the sheet, which asked about default P11, he answered in the chat: "Sorry it's my misunderstanding: keep the original plan."

**W6. The words for REQUIREMENTS.md.** You said yes to W5. Before the file changes, these are the sentences proposed; REQUIREMENTS.md is not changed until you say yes to them, because points 3 to 5 go beyond the four points of W5.

1. Line 11, the disclaimer: `with a "Do not show anymore" checkbox`, and two sentences added after "until it is accepted.": `It remains on until the diver clicks on "Accept". It is not shown again when the application loses focus and comes back from the background, even hours later.`
2. A new line under "Languages": `**Wording of the application:** a sentence always starts with a capital letter, in the whole application.`
3. Line 171, the final question (your answer to Q4 of the sheet): `"Are you certain that you correctly checked everything (need I remind you that your life depends on it)?". When the user clicks it, we mark the checklist as completed.`
4. Line 172, the two closing lines (your answers to Q11, Q14 and Q15 of the sheet): `"Always perform a bubble check." and "Always know your PO2!"`, and two sentences added: `They are not shown when a scanned sheet or a past checklist typed by hand is validated: it is a past sheet. The exception is a scanned paper list dated the same day as the scan.`
5. Line 38, "Languages" (your sentence given with Q17 of the sheet; it was not among the four points of W5): `The application follows the language of the phone.` after "English by default, with translations for French, Spanish, German and Polish." One point is not said: on a phone set to a language that we do not have, is the application in English?

(a) Yes to the five, or which one changes? (b) To Q4 you also wrote "you should correct all the grammar and spelling mistakes I made". Where: (1) only in the texts that a diver reads; (2) also in the rest of REQUIREMENTS.md? With (2), every sentence of REQUIREMENTS.md that another document quotes must be changed there too.

- Arnaud: "a) Yes to the five. b) only what divers can read." (chat, 2026-12-05)
- Note of the main session, not his words: he wrote this line under the label "Q22". It is read as his answer to W6: W6 asks "(a) Yes to the five, or which one changes?" and (b) where the grammar and spelling are corrected, and Q22 of the sheet is one yes or no question. He was told so in the chat (the words are in `docs/step-7/chat-2026-12-05-app-texts.md`). The question of point 5 is asked again as U12.
- Note of the main session, not his words: sentence 2 was not written as a new line under "Languages". It is on line 105, after "**Wording:** the spelling mistakes of the paper forms are corrected.", and without the label "Wording of the application:", so that no line number of REQUIREMENTS.md moves: the sheets and the lists cite its lines by number. Asked of him as W7.

**W7. The place of the sentence on capital letters.** You said yes to "A new line: Wording of the application: a sentence always starts with a capital letter, in the whole application." In REQUIREMENTS.md it is not a new line: it is on line 105, "**Wording:** the spelling mistakes of the paper forms are corrected. A sentence always starts with a capital letter, in the whole application." A new line would move the number of every line after it, and the sheets and the lists cite lines by number. Is that place right, or do you want it as its own line under "Languages"?

- Arnaud: "ok." (chat, 2026-12-05)

**U12. A language that we do not have.** REQUIREMENTS.md now says "English by default" and "The application follows the language of the phone." On a phone set to a language that the application does not have, Italian for example, is the application in English? Today it is (decision D13).

- Arnaud: "Yes, English is the default." (chat, 2026-12-05)

**U13. The disclaimer when Android has stopped the application.** REQUIREMENTS.md now says that the disclaimer "is not shown again when the application loses focus and comes back from the background, even hours later." That holds while the application is still running. When it stays in the background for a long time, Android can stop it to free memory; when the diver comes back, the application then starts again from the beginning. If the box "Do not show anymore" was not ticked, the disclaimer is shown again in that case. (a) That is fine: a restart is a start. (b) It must not be shown again in that case either. a or b?

- Arnaud: "a" (chat, 2026-12-05)

**U14. The disclaimer when Android closes only the screen of the application.** Seen on the device on 2026-12-05 ([m0-device-run.md](m0-device-run.md), step 9b). Android can close the screen of the application and keep the application in memory; a developer setting, "Don't keep activities", makes it do so every time. Coming back, the application starts again from its first screen, and the disclaimer is shown again if "Do not show anymore" was not ticked. It is the same result as in U13, where you answered "a". Is that fine here too? Yes or no.

- Arnaud: yes

**W8. Line 171 of REQUIREMENTS.md and the two touches.** Line 171 says of the big button: "When the user clicks it, we mark the checklist as completed." Your yes to Q24 of the sheet of the application's texts gives two touches: the first opens the final confirmation, the second completes. Proposed, in place of that sentence: `A first touch on it opens the final confirmation; a second touch marks the checklist as completed.` Yes, or your words?

- Arnaud: yes

**W9. Your answers on the Sidewinder sheet and REQUIREMENTS.md.** Three of your answers of 2026-12-06 add to a sentence of REQUIREMENTS.md or differ from it. Before the file changes, these are the sentences proposed.

- (a) Line 37 says: "the Imperial setting only changes depths to feet." Your answer to Q9: the weight is "by the Metric/Imperial setting". Proposed, in place of those words: `the Imperial setting only changes depths to feet and weights to pounds (lb).`
- (b) Line 208 says that when a checklist prints a limit but no blank to write the value, "the pre-configured checklist adds a field to record the value". Your answer to Q22 ("a"): the negative check ("should hold .18/.19") and the positive check ("above 1.00") of the Sidewinder are a tick only. Proposed, added to the lines on the Sidewinder: `The negative and the positive check of the Sidewinder are a tick only: no field is added to record their PO2.`
- (c) Line 207 says: "When the two documents order things differently the KISS order leads, except for the gases, where the Protec order makes more sense: the millivolts in air first, then the oxygen flush." Your answers to Q24 ("b") and Q36 ("b") put two more steps at their Protec place. Proposed, added after that sentence: `Two more steps are at their Protec place: the positive check, right after the oxygen flush, and the mouthpiece and mushroom valve check, among the assembly steps.`

Yes to the three, or your words?

- Arnaud: "W9. Yes to the 3 of them." "W9 a. Yes" (chat, 2026-12-07)

**W10. Your answers of 2026-12-07 on the Sidewinder sheet and REQUIREMENTS.md.** Two of your answers add to REQUIREMENTS.md. Before the file changes, these are the sentences proposed.

- (a) Lines 143 to 149 speak of a range "printed by a checklist" ("A value outside the range printed by a checklist is a warning") and say of a galvanic cell: "The cell type has no upper limit in air." Your answers to Q31, Q45 and Q46 use the ranges of the KISS manual on the Sidewinder. Proposed, added to the lines on the Sidewinder: `The millivolt steps of the Sidewinder show the ranges of the KISS manual: 9 to 13 mV in air, 35 to 60 mV in oxygen. A reading above 13 mV in air is a critical warning (red): the manual says "DO NOT DIVE" outside that range. A reading above 60 mV in oxygen is a warning (orange). A reading of exactly 13 mV or exactly 60 mV raises nothing.`
- (b) Line 84 says: "a checklist cannot be completed while a mandatory value is missing." Your answer to Q43 ("Yes"): the field of the other mixtures must be filled when the diver ticks the step, and that step is optional. Proposed, added after that sentence: `A mandatory value of an optional step is needed only when the step is ticked.`

Yes to the two, or your words?

- Arnaud: "W10 a. Yes" "W10 b. Yes" (chat, 2026-12-07)

**W11. The rule for a printed limit, in REQUIREMENTS.md.** You answered F25 with "Rule a". Proposed, added right after the sentence on the FX CCR tables ("a value exactly on the tolerance is inside it"): `A printed limit is read as it is written: ">" or "<" leaves the number itself outside the limit, and "between", "min", "max" or "x to y" keep it inside.` Yes, or your words?

- Arnaud: "yes" (chat, 2026-12-07)

**R13. A solid state sensor on this trip.** On the trip that starts on 2026-12-13, will your Sidewinder carry a solid state sensor? Yes or no.

- Arnaud: "No (only galvanic cells)." (chat, 2026-12-07)

**W12. The place of the breathing hose test on the Sidewinder, in REQUIREMENTS.md.** On 2026-12-09, testing the first build, you wrote: "in the sidewinder checklist, step 25 should actually be just after step 22 (mushroom valve check verify gas circulation and breathing hose negative check verify that they are air tight)". The sheet follows (row R34 right after row R33). REQUIREMENTS.md, line 207, says that the KISS order leads and names the steps that are at another place. Proposed, added right after "and the mouthpiece and mushroom valve check, among the assembly steps.":

`On the Sidewinder, the breathing hose positive and negative pressure test comes right after the mouthpiece and mushroom valve check.`

(Reworded on 2026-12-09 after the domain check of the change: the first wording, sent to you in the chat, added ": the first verifies the gas circulation, the second that the hoses are air tight", which made your remark on what each check verifies read as the reason for the order. If you want that remark in REQUIREMENTS.md, say it in your words.)

Yes, or your words?

- Arnaud: yes

## Part 2: needed soon (milestones M2 and M3)

**R2. Cells created for a past checklist.** Your Sidewinder has cells installed on 2026-10-01 in the application. You type a paper checklist dated 2026-03-15. The application creates cells for that date. Which installation date do they get: the date of the checklist, no date, or a date you type?

- Arnaud: The date in the application is a mistake (my unit was built by kiss in June 2025, my cells are in since then)

**R3. Imperial and depths inside a text.** With the Imperial setting, a reminder says "a bubble check before 3 m". Is it shown in feet, or as printed?

- Arnaud: in feet

**R4. The age of a cell in a past checklist.** A cell was installed on 2025-06-01. You type a paper checklist dated 2026-03-15: on that day the cell was 9 months old; today it is 18 months old. Does that checklist show an age warning?

- Arnaud: yes it does

**R8. A checklist dated on the day a cell was changed.** The cell at position 1 of your unit was changed on 2026-03-15: one cell was taken out and another put in that day. You type a paper checklist dated 2026-03-15. Which cell do its millivolts at position 1 belong to?

- Arnaud: I'm not sure, I think it's the new one.

**R9. A solid state sensor on a unit that is not a Symbios.** REQUIREMENTS.md says: "The only CCR model on our list that officially supports solid state sensors is the Halcyon Symbios. Mixing them on a rEvo (2 solid state sensors and 3 galvanic) is an unsupported modification of the rEvo." When you enter a cell of a unit, the application lists the cell types it knows. (a) On a unit of another model than the Symbios, is the solid state sensor offered at all? (b) If it is offered, does the application warn when one is entered, and at which level: info, warning or critical? Today the application offers every cell type on every unit and warns nothing.

- Arnaud: a) yes. b) a warning.

**R10. A unit whose cells are not entered.** You create a unit and enter none of its cells, or two of its three. The home screen then has no age warning for the cells that are missing, and the unit looks like a unit whose cells are fine. (a) Does the application warn that cells of the unit are not entered? (b) If yes, at which level, and is it the same for a unit with only some of its positions entered? Today the application warns nothing; the screens show the positions with no cell as empty.

- Arnaud: a) yes. b) critical.

**R11. The numbers a diver may type for a level.** The application lets you change the number of a level of a cell type: for example the critical level of a galvanic cell in air (shipped "below 9 mV"), the warning at 12 months from installation, or the 5 years of a solid state sensor. (a) Does the application refuse some numbers, or warn when they are typed: 0 mV, 0 months, 1000 months, 100 years? (b) May a diver set the levels of one reading out of order, for example a warning below 8 mV while the critical level is below 9 mV? (c) The age limits are counted in whole months or whole years, as on the sheet ("12 months", "18 months", "5 years"); four and a half years cannot be typed. Is that enough? Today the application refuses only what it cannot store or count: a minus sign, more digits than it can keep, and decimals for months or years.

- Arnaud: a) yes. b) no he may not. c) yes it's enough (the real tests are the millivolts and the speed at wich the increase during the positive check)

**R5. "So it is decided case by case".** REQUIREMENTS.md, on durations that are a maximum, ends with "so it is decided case by case". Your answer of 2026-12-02 stopped before these words; they were added when it was recorded. Keep them, or strike them?

- Arnaud: keep them

**R6. An empty mandatory value.** On the Sidewinder the millivolts in air are still empty. Can the diver tick the steps after them and fill the millivolts later? (The checklist cannot be completed without them: that part is decided.)

- Arnaud: yes

**F7. The application's own texts.** The plan names five texts for you to validate line by line: the disclaimer, the warning on the linearity worksheet, the warning on re-used absorbent, the final question, the two closing lines. Do you also want to validate the others, such as the "draft" notice, the notice on translations not checked by a diver, the cell age warnings, the message for a missing manufacture date, and "Aborted / Do not dive"?

- Arnaud (chat, 2026-12-05), to "you answered on TX7 to TX13 one by one. Do you validate these texts on this sheet, line by line? Yes or no.": "No, I just started answering before reading the whole document."
- Note of the main session, not his words: not read as an answer to F7; asked again as Q5 of the sheet, with two choices.
- Arnaud: "Answer a, give them to me and I'll validate them." (chat, 2026-12-05, given as his answer to Q5 of `docs/content/app-texts.md`, which asks F7 with two choices: "(a) you validate each one on this sheet, like the five; (b) you do not, and you say who or what checks them")

**F8. A test build before the cell types are validated.** The "draft" notice exists for a unit you have not validated. What must a test build show while the cell types sheet (the levels of 10, 9.5, 9 and 35 mV, the 75%) or the texts sheet is not validated yet?

- Arnaud: I don't understand the question.

**F9. An undecided row in a test build.** On a draft unit, a row still has a question (a limit or a duration not decided). What does the test build show for that row: the step without that limit, or nothing until it is decided?

- Arnaud: the test without the limit

**F14. The 75% and the 18 months.** (a) Is the 75% of the linearity one value for the whole application, or a level that each cell type carries and the user can edit? (b) Does the warning at 18 months from the manufacture date also apply to a solid state sensor?

- Arnaud: a) a level that each cell carries and can be edited by the ser. b) no (it shoud be 5 years to remain consistent)

**F19. Decimals of computed values.** The linearity is shown with 2 decimals, cut. With how many decimals, cut or rounded, are the other values that the application computes shown, for example the "/ .21" column of the worksheet?

- Arnaud: same => 2 decimals cut

**W1 to W4. Four sentences of REQUIREMENTS.md.** They are stale or unclear; [requirements-findings.md](requirements-findings.md), section 3, quotes each with the reason. They are your text: say for each whether you change it.

- W1: "the galvanic cells are nearing their end of life", while the warning applies to the three age limits, solid state included.
- W2: "The O2ptima CM has 3 checklists in `input_data`", while a fourth one, the Post Dive Checklist, is named further down.
- W3: "A value outside the range printed by a checklist is a warning." You confirmed that printed upper limits apply; no sentence names the upper side.
- W4: "the 2 rEvo documents" and "the two documents differ", while there are three. This one waits for the rEvo sheet.

- Arnaud: W1) "the cells are nearing their end of life". W2) change the 3 to 4... W3) I don't understand: outside the upper limit is still outside the range, is it not? W4) The correct 2 and put 3 instead...

### The rules that judge a run (milestone M3)

Raised by the rules of M3 on 2026-12-06. You answered J1, J2 and J4 in this file the same day (commit `482e12f`). J3 is in Part 3 and waits for the Symbios sheet. You then answered three cases of J1 and three proposed sentences in the chat; REQUIREMENTS.md follows. Until the rules follow too, the application records nothing for these cases; what it does meanwhile is in [rules.md](rules.md), "Open points" (O7, O10, O5).

**J1. A timed test stopped early.** You wrote: "The time a test was really held is recorded." A timed test is stopped before the duration that its checklist gives, for example a positive check held for less than its 3 minutes. Is the time only recorded, or does it also raise a warning? If a warning: info, warning or critical?

- Arnaud: It is recorded and is a warning in general. For the specific case of the positive check, if it is not held for at least 3 minutes, it is critical.
- Arnaud (chat, 2026-12-06), to "J1 (a). "At least 3 minutes" for the positive check: is it always 3 minutes, or the duration each checklist gives for its positive check?": "The question asked for 3 minutes so I answered with that use case in mind. The correct wording of my sentence is "For the specific case of the positive check, if it is not held for at least the time defined by the checklist, it is critical.""
- Arnaud (chat, 2026-12-06), to "J1 (b). The Sidewinder negative check stops at 60 seconds, a maximum. If it is stopped at 40 seconds, is that a warning too?": "No, for positive and negative checks if the time defined by the checklist is not reached it's critical."
- Arnaud (chat, 2026-12-06), to "J1 (c). A pre-breathe stopped at 3 minutes of its 5: a warning too?": "Yes warning for pre-breath (as I said many times, for the vast majority of CCR divers the pre-breath phase is done just before entering water and we don't have our phones at that time)."
- Arnaud (chat, 2026-12-06), to the sentence S1 proposed for REQUIREMENTS.md: "Yes (adjusted with my answer to J1 a)". The sentences are in REQUIREMENTS.md, "Timed steps"; both messages are kept whole in [chat-2026-12-06-m3-rules.md](chat-2026-12-06-m3-rules.md).
- Note of the main session, not his words: a test with no time recorded is not a test stopped early: the timer is offered, not imposed ("offers a button to run a timer if the user wants to"). "The time defined by the checklist" is read as the duration that the checklist of the application gives, the default included where no document gives one ("we default to 3 minutes").

**J2. A solid state sensor that reads 0 mV in air.** You wrote: "the age limit and the 75% linearity limit always apply." When a solid state sensor reads 0 mV in air, its linearity cannot be computed (the reading in air is the divisor). What does the application do then: no warning, or a warning? If a warning: info, warning or critical?

- Arnaud: The potential causes are multiple (lack of power, faulty wiring, sensor failure, reversed polarity, etc.) but are all life threatening so a 0 mV reading is critical.
- Arnaud (chat, 2026-12-06), to a sentence of the main session that widened his answer to every sensor, in air and in oxygen: "No, I answered your question only and my answer only applies to solid state sensor. I did not mention galvanic cells in my answer. You were asking about solid state sensors and I answered **that** question."
- Note of the main session, not his words: so the answer is exactly the question: a solid state sensor that reads 0 mV in air is a critical warning. Nothing changes for a galvanic cell (its own levels already judge it), and nothing is added for a reading in oxygen. REQUIREMENTS.md got the question and his answer in one sentence, "O2 cells".

**J4. A cell without an installation date.** You wrote: "When a cell has no manufacture date, the warning from the manufacture date cannot be shown: a warning tells the user that the cell is missing its manufacture date, and it stays as long as the date is empty. It is an info (blue)." Does a cell without an installation date get a warning? If so, at which level? (It goes with R2, above: the cells created for a past checklist.)

- Arnaud: It gets a warning at info level. The reason is that if the cell is too old we will see it in the linearity check.
- Arnaud (chat, 2026-12-06), to the sentence S3 proposed for REQUIREMENTS.md ("A cell without an installation date gets a warning that says so. It is an info (blue): if the cell is too old, the linearity check will show it."): "Yes". It is in REQUIREMENTS.md, "O2 cells".
- Note of the main session, not his words: R2 (which installation date a cell created for a past checklist gets) is still open; this answer says what such a cell shows while the date is empty.

**R12. A solid state sensor on a Sidewinder, below the ranges of the KISS manual.** You answered on the Sidewinder sheet (Q31) that the ranges of the KISS manual are shown on the millivolt steps: 9 to 13 mV in air, 35 to 60 mV in oxygen. For a galvanic cell, below 9 mV in air and below 35 mV in oxygen are already red by your own levels. REQUIREMENTS.md says that your levels for galvanic cells "do not apply to a solid state sensor", and that "a millivolt range printed by the model's checklist or manual does". For a solid state sensor on a Sidewinder that reads below 9 mV in air, or below 35 mV in oxygen: which level? (Not sent: it goes with R9, whether a solid state sensor is offered on a unit other than the Symbios. Until it is answered the sheet writes the high ends of the ranges only.)

- Arnaud: warning

## Part 3: asked later, on a content sheet or at a gate

These are listed so that nothing is lost. Each is asked when its sheet or its gate comes.

- **R7.** The limits and the scope of the import of paper sheets: at gate 3, after the measurement of M1.
- **F3.** Sidewinder: the two steps that print a limit and no blank ("should hold .18/.19", "above 1.00"): do they get a field to record the value? On the Sidewinder sheet.
- **F4.** When a unit has several checklists (O2ptima CM, rEvo), after which one is its reminder list shown? On those sheets.
- **F5.** Symbios, "O₂ Sensors Manufacture Date": typed at each run, or shown from the cells of the unit? On the Symbios sheet.
- **F13.** If a field with a depth, a weight or a pressure in psi is kept from the KISS checklist, which unit? On the Sidewinder sheet.
- **F15.** rEvo: "Negative test (start)" and, six lines lower, "Negative test ok?": which row carries the timer? On the rEvo sheet.
- **J3.** You wrote: "a millivolt range printed by the model's checklist or manual does" (apply to a solid state sensor). When a diver has edited such a printed millivolt limit of a checklist, does the edited limit still apply to a solid state sensor? On the Symbios sheet, the first model with solid state sensors. Note of the main session, not part of the question: a millivolt limit of a checklist that neither its form nor its manual prints is read as not applying to a solid state sensor (REQUIREMENTS.md: "if it does not, we use the 75% threshold by default"; the domain check of M3, N7); the code still applies it today (open point O3 of rules.md), to correct with the first sheet that has such a limit.
- **After Q15 of the sheet of the application's texts.** Moved on 2026-12-23, whole, to "The batch after the trip" at the top of this file.
- **After Q21 of the sheet of the application's texts** ("a dismissed toast never comes back"): does that still hold when the language of the phone changes to another language that no diver checked, from Spanish to German for example? At the milestone of the settings (M4). **Not asked: decided by the main session, decision D40 (m) (the toast does not come back; the change applies at once); he can overrule it on a build.**
- **After "The application follows the language of the phone."** (REQUIREMENTS.md, "Languages"): when the language of the phone is changed while the application runs, does the application change language at once, or at its next start? The test of today proves the language at start only. At the milestone of the settings (M4). **Not asked: decided by the main session, decision D40 (m) (the toast does not come back; the change applies at once); he can overrule it on a build.**
- **After Q22 (b) of the sheet of the application's texts** (the draft notice is shown when a past checklist of a draft unit is opened): a past checklist was run while its unit was a draft, and he has since validated the unit; is the notice still shown on that past checklist? At the milestone of the history (M7).
- **After Q24 of that sheet** (the final confirmation: a list, the big button, "Aborted / Do not dive"): can the diver leave the final confirmation and go back to the checklist without completing or aborting, for example to correct a step that it lists? At M7.
- **Texts of the final confirmation that are still to write**, for him to validate on that sheet (his answer to F7): the words that say that the checklist has a critical warning (REQUIREMENTS.md, line 174: "the final confirmation says so"), the headings of its lists of warnings, failed steps and skipped steps, and whether "Back to the checklist" (TX19) is right when the abort was started from the final confirmation. With the other texts of M7.
- **R14.** Moved on 2026-12-23, whole, to "The batch after the trip" at the top of this file.
- **R15.** Moved on 2026-12-23, whole, to "The batch after the trip" at the top of this file.
- **R16.** Moved on 2026-12-23, whole, to "The batch after the trip" at the top of this file.
- **R17.** Moved on 2026-12-23, whole, to "The batch after the trip" at the top of this file.
- **R18.** Moved on 2026-12-23, whole, to "The batch after the trip" at the top of this file.
- The 22 other points that the new reading sends to the content sheets are in [requirements-findings.md](requirements-findings.md), section 4.

## Not asked: decided by the main session

Decisions about tooling, engineering and presentation that needed no domain knowledge are in [decisions.md](decisions.md), each with its reason. You can overrule any of them.
