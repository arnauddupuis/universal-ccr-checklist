Generated from app-texts.md by tools/content/sheet.py view. A reading copy: the sheet is the source, nothing reads this file back, and it holds nothing that is not in the sheet.

# Content sheet: Application texts

## Texts

| Id | Text | Where the words come from | Shown | Questions | Arnaud |
|---|---|---|---|---|---|
| TX1 | "The application does not replace the manufacturer's procedures or proper rebreather training. Your life is in danger if a checklist is not completed correctly. The application warns of an out-of-range or failed item and records it; a critical warning does not prevent finishing a checklist. Whether you dive your unit or not is your responsibility." | **proposed wording**<br>REQ "The application does not replace the manufacturer's procedures or proper rebreather training. It must say so in a disclaimer. I validate a proposal for its text."<br>REQ "CCR divers life are in danger if the checklist is not completed correctly."<br>REQ "**Out of range or failed item:** warn and record. The application does not block: ultimately the diver is responsible for diving its unit or not."<br>REQ "A critical warning is recorded but does not prevent the checklist from finishing." | the disclaimer, when the application starts (REQUIREMENTS.md, line 11); whether it is shown again when the application comes back from the background is ? (Q2); with the box of TX2 and the button of TX3; the "Accept" button blocks the application until it is accepted (REQUIREMENTS.md, line 11) | Q2, Q1 |  (History: 1) |
| TX2 | "do not show anymore" | given words<br>REQ "It is shown when the application starts, with a "do not show anymore" checkbox, and an "Accept" button blocks the application until it is accepted." | the label of the checkbox of the disclaimer (TX1) | Q3 |  (History: 1) |
| TX3 | "Accept" | given words<br>REQ "It is shown when the application starts, with a "do not show anymore" checkbox, and an "Accept" button blocks the application until it is accepted." | the button of the disclaimer (TX1); it "blocks the application until it is accepted" (REQUIREMENTS.md, line 11) |  | validated |
| TX4 | "Are you certain that you correctly check everything (need I remind you that your life depend on it)?" | given words<br>REQ "When the diver is done, before marking the checklist as complete, we need to have a big button that forces the question "Are you certain that you correctly check everything (need I remind you that your life depend on it)?". When the user click it, we mark the checklist at completed." | the final question, before the checklist is marked as completed (REQUIREMENTS.md: "When the diver is done, before marking the checklist as complete, we need to have a big button that forces the question"); whether it is written on the big button or above the buttons of the final confirmation is ? (Q12) | Q12, Q4 |  (History: 1) |
| TX5 | "Always perform a bubble check" | given words<br>REQ "When the checklist is validated, we show these 2 lines, for every CCR: "Always perform a bubble check" and "Always know your PO2"." | when the checklist is validated (REQUIREMENTS.md: "When the checklist is validated, we show these 2 lines, for every CCR"), first of the two closing lines; not after an abort (REQUIREMENTS.md: "The two lines above are not shown after an abort."); whether also when a scanned sheet or a past checklist typed by hand is validated is ? (Q11) | Q11 |  (History: 1) |
| TX6 | "Always know your PO2" | given words<br>REQ "When the checklist is validated, we show these 2 lines, for every CCR: "Always perform a bubble check" and "Always know your PO2"." | when the checklist is validated (REQUIREMENTS.md: "When the checklist is validated, we show these 2 lines, for every CCR"), second of the two closing lines; not after an abort (REQUIREMENTS.md: "The two lines above are not shown after an abort."); whether also when a scanned sheet or a past checklist typed by hand is validated is ? (Q11) | Q11 |  (History: 1) |
| TX7 | "Aborted / Do not dive" | given words<br>REQ "A checklist can also end with an "Aborted / Do not dive" outcome." | the name of the outcome; a button of the final confirmation, offered first when the checklist has a critical warning (REQUIREMENTS.md: "the final confirmation says so and offers "Aborted / Do not dive" first"; plan, default P12: "Its buttons are named after the outcome"); where else it is shown is ? (Q6) | Q6, Q5 | I think it's the only place |
| TX8 | "Draft, not validated: do not use it for a dive" | **proposed wording**<br>REQ "On a unit that I have not validated yet, the application shows a visible notice, for example "Draft, not validated: do not use it for a dive"." | a visible notice on a unit that Arnaud has not validated yet, in the builds for the testers (plan, A32 (c): "on a unit he has not validated yet, a test build shows a visible notice that it is a draft and must not be used for a dive"); on which screens is ? (Q7) | Q7, Q5 | I'm not sure |
| TX9 | "This translation was not checked by a human diver." | **proposed wording**<br>REQ "I validate the English and the French; the other languages are reviewed by independent agents, and the application says in those languages that the translation was not checked by a human diver." | only in Spanish, German and Polish (plan, A29 (c): "the application says, in Spanish, German and Polish, that the translation was not checked by a human diver"); where and when is ? (Q8) | Q8, Q5 |  (History: 1) |
| TX10 | "The linearity worksheet assumes a correct calibration of the O2 sensors." | **proposed wording**<br>REQ "A warning saying that the linearity worksheet assumes a correct calibration of the O2 sensors is enough." | a warning shown with the linearity worksheet; with which worksheets and tables is ? (Q9) | Q9, Q5 | With every linearity worksheet we display. I'm thinking of a small line below the table. |
| TX11 | "This result is the linearity of the cell up to 1.0 bar at the surface. It is not a proof that the cell will read a setpoint of 1.2 or 1.3 correctly during the dive: current limiting cannot be checked before the dive." | **proposed wording**<br>REQ "The application presents the result as the linearity of the cell up to 1.0 bar at the surface. It is not a proof that the cell will read a setpoint of 1.2 or 1.3 correctly during the dive: current limiting cannot be checked before the dive (`docs/step-3/report.md`, 4.6)." | with the result of each linearity worksheet; whether also with the tables of the FX CCR is ? (Q9) | Q9, Q5 | yes |
| TX12 | "The manufacturer's manual forbids any re-use of the absorbent." | **proposed wording**<br>REQ "The JJ and FX CCR manuals forbid any re-use of the absorbent (JJ: "Soda lime that has already been used must never be used for another dive."). Their checklists keep the scrubber time field, with a warning saying so." | with the scrubber time field of the JJ and FX CCR checklists | Q10 | validated |
| TX13 | "This part of the screen could not be shown." | **proposed wording** | ? (Q13); no sentence of REQUIREMENTS.md and no answer of Arnaud asks for this text or says when it is shown: it was written by an agent in milestone M0, whose code shows it in a release build in place of a part of a screen that failed to be built (question U8) | Q13, Q5 | Where and why would it be shown? |

## Questions for Arnaud

### Q1 (about TX1)

The proposal has four statements. REQUIREMENTS.md asks the disclaimer for the first one only, and the proposal keeps your words for it (line 11): (1) "The application does not replace the manufacturer's procedures or proper rebreather training." The three others are additions of the drafter that line 11 does not ask for, each built from another sentence of yours: (2) "Your life is in danger if a checklist is not completed correctly." rewrites the CRITICAL KNOWLEDGE sentence of line 9, "CCR divers life are in danger if the checklist is not completed correctly.", which is addressed to the project, not to the diver; (3) "The application warns of an out-of-range or failed item and records it; a critical warning does not prevent finishing a checklist." is built from line 87, "**Out of range or failed item:** warn and record.", and line 89, "A critical warning is recorded but does not prevent the checklist from finishing."; (4) "Whether you dive your unit or not is your responsibility." is built from line 87, "ultimately the diver is responsible for diving its unit or not." For each of statements 2 to 4: keep it, change it, or drop it? Does the disclaimer need a statement that is not in the proposal? If so, give its words or its meaning.
- REQ "The application does not replace the manufacturer's procedures or proper rebreather training. It must say so in a disclaimer. I validate a proposal for its text."
- REQ "CCR divers life are in danger if the checklist is not completed correctly."
- REQ "**Out of range or failed item:** warn and record. The application does not block: ultimately the diver is responsible for diving its unit or not."
- REQ "A critical warning is recorded but does not prevent the checklist from finishing."
- Arnaud: Keep all of them. I think it's enough.

### Q2 (about TX1)

"When the application starts": is the disclaimer shown again when the application comes back from the background, still alive, hours later? This is question U10 of the general list.
- REQ "It is shown when the application starts, with a "do not show anymore" checkbox, and an "Accept" button blocks the application until it is accepted."
- Waits for U10
- Arnaud: See my answer in TX1 (his line on TX1, copied on 2026-12-05: "No. It shows when the application starts and it remains on until the diver click on "Accept". But it does not show every time the app loose focus and comes back from the background.")

### Q3 (about TX2)

REQUIREMENTS.md writes the label in small letters inside a sentence; the build today shows "Do not show anymore", with a capital D. The sheet keeps your words as written. Should the label start with a capital letter?
- REQ "It is shown when the application starts, with a "do not show anymore" checkbox, and an "Accept" button blocks the application until it is accepted."
- Arnaud: "validated but with a majuscule to "do" => "Do not show anymore" (the rule is true for the whole application: a sentence always starts with a majuscule)" (written on TX2, 2026-12-05)

### Q4 (about TX4)

On TX4 you wrote: "Text validated (although I wonder if the correct spelling is not "depends" in that case?), written above the buttons of the final confirmation." The text is validated; the spelling is still open. In English the verb takes an "s" after "your life": "your life depends on it". The same sentence has "that you correctly check everything", where English writes "checked". Which text do you want: (a) as written; (b) "depends" only; (c) "checked" and "depends": "Are you certain that you correctly checked everything (need I remind you that your life depends on it)?" If the text changes, say whether line 171 of REQUIREMENTS.md is corrected the same way.
- REQ "Are you certain that you correctly check everything (need I remind you that your life depend on it)?"
- REQ "the spelling mistakes of the paper forms are corrected."
- Arnaud: 

### Q5 (about TX7, TX8, TX9, TX10, TX11, TX13)

The plan names five texts for this sheet (gate 1: the disclaimer, the warning on the linearity worksheet, the warning on re-used absorbent, the final question, the two closing lines). TX7, TX8, TX9 and TX13 are not among them. Gate 1 names one warning on the linearity worksheet and the sheet has two texts for it, TX10 and TX11: the sheet does not choose which one gate 1 means. Do you validate these texts here, line by line? This is question F7 of the general list.
- Waits for F7
- Arnaud: 

### Q6 (about TX7)

On TX7 you wrote: "I think it's the only place" Then two other places need words. (a) The control that aborts a checklist at any moment, and its second confirmation: "Aborted / Do not dive", or other words? (b) An aborted checklist in the list of past checklists: "Aborted / Do not dive", or other words? Other words would come to you as new texts on this sheet.
- REQ "The diver can abort at any moment. A second confirmation is a must have, to avoid aborting by mistake, and a reason can be given (optional)."
- Arnaud: 

### Q7 (about TX8)

On TX8 you wrote: "I'm not sure" Yes or no for each place: (a) the screen of the unit; (b) the top of every checklist of that unit while it runs; (c) the reminders of that unit; (d) the past checklists of that unit, in the list and when one is opened.
- REQ "On a unit that I have not validated yet, the application shows a visible notice, for example "Draft, not validated: do not use it for a dive"."
- Arnaud: 

### Q8 (about TX9)

REQUIREMENTS.md gives no wording for this notice; the proposal is built from your sentence. Where and when is it shown: once when the language is chosen, on every checklist, on the disclaimer?
- REQ "I validate the English and the French; the other languages are reviewed by independent agents, and the application says in those languages that the translation was not checked by a human diver."
- Arnaud: "A warning when the user select the language. If we use its phone language, a dismissible toast inside the application on the main screen." (written on TX9, 2026-12-05)

### Q9 (about TX10, TX11)

On TX10 you wrote: "With every linearity worksheet we display. I'm thinking of a small line below the table." On TX11 you wrote: "yes" Three points are left. (a) The FX CCR has two tables that compare expected and measured values, with a tolerance and not a percentage (line 127). Is TX10 shown below these tables too? (b) Is your "yes" on TX11 the answer to "also with the tables of the FX CCR"? TX11 speaks of "the linearity of the cell". (c) Your sentence calls TX10 "A warning". Is the small line below the table plain text, or in the colour of a level (blue for an info, orange for a warning, line 89)?
- REQ "The FX CCR notes that the calculation must be adjusted when the oxygen is less than 100%: the application does not ask for the oxygen purity and does not adjust, the diver needs to know that."
- REQ "A warning saying that the linearity worksheet assumes a correct calibration of the O2 sensors is enough."
- REQ "The FX CCR tables add a PO2 table, a tolerance (+/- 2 mV, +/- 0.05) instead of a percentage, and a row after calibration."
- REQ "Where both readings exist, the linearity is computed."
- REQ "there are three levels, info (in blue for example), warning (in orange) and critical warning (in red)."
- Arnaud: 

### Q10 (about TX12)

On TX12 you wrote: "validated" Two points are left: your word does not say which of the two you choose in (a), nor (b). (a) One text for both units, TX12, or each unit shows the sentence of its own manual? The JJ manual (jj-manual-3.04, page 23, section 4.12): "IMPORTANT: Soda lime that has already been used must never be used for another dive." The FX CCR manual (fx-manual-2025.1, PDF page 43, section 5.1.1, box "IMPORTANT:"): "Any sorbent that has already been used must never be used for another dive!" Both are verified claims of docs/step-3/evidence/claims.json (slugs jj-ccr and fx-ccr, also in docs/step-3/evidence/jj-ccr.md and fx-ccr.md); the FX CCR manual itself is not in the repository. A sentence of a manual would go on the unit sheet, not here. (b) Your sentence also calls this text "a warning": is it shown with the colour of the warning level (orange, line 89), of another level, or as plain text?
- REQ "The JJ and FX CCR manuals forbid any re-use of the absorbent (JJ: "Soda lime that has already been used must never be used for another dive.")."
- REQ "Their checklists keep the scrubber time field, with a warning saying so."
- REQ "there are three levels, info (in blue for example), warning (in orange) and critical warning (in red)."
- Arnaud: 

### Q11 (about TX5, TX6)

Your sentence shows the two lines "When the checklist is validated". The plan, milestone M7, writes "the two closing lines after a completion only". Line 186 uses "validated" for a scanned sheet too: "The scan basically pre-fills a new checklist that needs to be validated by the user." Are the two lines shown only when a checklist run in the application is completed, or also when a scanned sheet, or a past checklist typed by hand, is validated?
- REQ "When the checklist is validated, we show these 2 lines, for every CCR: "Always perform a bubble check" and "Always know your PO2"."
- REQ "The scan basically pre-fills a new checklist that needs to be validated by the user."
- REQ "The date needs to be changeable by hand (it is a pre-filled editable field) in case the diver wants to add its past checklist manually."
- Arnaud: "no (it's a past sheet so the dive either happened or not but it's in the past, the exception is if the manual sheet is dated from the same day)" (written on TX5, 2026-12-05)

### Q12 (about TX4)

Two defaults of the plan place your question differently. P11: "The big button shows the question of CHK-10; a second touch completes. No press-and-hold, no delay." P12: "The confirmation lists, above the question, the recorded warnings, the failed steps and the skipped steps, which include the optional steps left unanswered (A2). Its buttons are named after the outcome ("Mark as completed", "Aborted / Do not dive")." CHK-10 is your question. Is the question written on the big button, above a button named "Mark as completed", or in both places?
- REQ "When the diver is done, before marking the checklist as complete, we need to have a big button that forces the question"
- ANSWER P11
- ANSWER P12
- Arnaud: "Text validated (although I wonder if the correct spelling is not "depends" in that case?), written above the buttons of the final confirmation." (written on TX4, 2026-12-05)

### Q13 (about TX13)

On TX13 you wrote: "Where and why would it be shown?" Where: anywhere in the application, in place of one part of a screen. Why: a bug of ours. Example: on a statistics screen, the code that draws one chart fails. Without this text, a release build shows an empty grey area in place of the chart. With it, the diver reads this sentence in place of the chart, the rest of the screen still works, and the error is written in the local log. It is never shown when the code has no bug. Do you keep the sentence with these words, change the words, or show nothing but the grey area? U8 of your list names this text.
- Arnaud: 

### Q14 (about TX5, TX6)

On TX6 you wrote: "validated ("Always know your PO2!")" Your line has an exclamation mark; line 172 of REQUIREMENTS.md has none: "Always know your PO2". Does the line end with "!"? And "Always perform a bubble check": with "!" or without?
- REQ "When the checklist is validated, we show these 2 lines, for every CCR: "Always perform a bubble check" and "Always know your PO2"."
- Arnaud: 

### Q15 (about TX5, TX6)

On TX5 you wrote: "no (it's a past sheet so the dive either happened or not but it's in the past, the exception is if the manual sheet is dated from the same day)" To which sheets does the exception of the same day apply: (a) a past checklist typed by hand whose date is the day it is validated in the application; (b) a scanned sheet whose date is the day it is validated; (c) both?
- REQ "The scan basically pre-fills a new checklist that needs to be validated by the user."
- REQ "The date needs to be changeable by hand (it is a pre-filled editable field) in case the diver wants to add its past checklist manually."
- Arnaud: 

### Q16 (about TX4)

Your answer to Q12 puts the question above the buttons of the final confirmation. Default P12 names these buttons "Mark as completed" and "Aborted / Do not dive". REQUIREMENTS.md asks for "a big button that forces the question". Is the big button the one that completes the checklist, and are its words "Mark as completed"? If not, which words?
- REQ "we need to have a big button that forces the question"
- ANSWER P12
- Arnaud: 

### Q17 (about TX9)

On TX9 you wrote: "A warning when the user select the language. If we use its phone language, a dismissible toast inside the application on the main screen." Two points are left. (a) Once the diver has dismissed the toast, is it shown again at the next start of the application, or never again? (b) The warning shown when the language is selected: a line of text under the choice, or a window that the diver must close?
- REQ "I validate the English and the French; the other languages are reviewed by independent agents, and the application says in those languages that the translation was not checked by a human diver."
- Arnaud: 
