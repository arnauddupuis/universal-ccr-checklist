# Content sheet: Application texts

- Sheet: application texts
- Format: 2
- Version: 1
- Last numbers: TX13 Q13
- Removed: none

## Texts

### Text TX1
- Text: "The application does not replace the manufacturer's procedures or proper rebreather training. Your life is in danger if a checklist is not completed correctly. The application warns of an out-of-range or failed item and records it; a critical warning does not prevent finishing a checklist. Whether you dive your unit or not is your responsibility."
  - Origin: PROPOSED
  - Origin: REQ "The application does not replace the manufacturer's procedures or proper rebreather training. It must say so in a disclaimer. I validate a proposal for its text."
  - Origin: REQ "CCR divers life are in danger if the checklist is not completed correctly."
  - Origin: REQ "**Out of range or failed item:** warn and record. The application does not block: ultimately the diver is responsible for diving its unit or not."
  - Origin: REQ "A critical warning is recorded but does not prevent the checklist from finishing."
- Shown: the disclaimer, when the application starts (REQUIREMENTS.md, line 11); whether it is shown again when the application comes back from the background is ? (Q2); with the box of TX2 and the button of TX3; the "Accept" button blocks the application until it is accepted (REQUIREMENTS.md, line 11)
- Questions: Q1
- Arnaud: No. It shows when the application starts and it remains on until the diver click on "Accept". But it does not show every time the app loose focus and comes back from the background.

### Text TX2
- Text: "do not show anymore"
  - Origin: REQ "It is shown when the application starts, with a "do not show anymore" checkbox, and an "Accept" button blocks the application until it is accepted."
- Shown: the label of the checkbox of the disclaimer (TX1)
- Questions: Q3
- Arnaud: validated but with a majuscule to "do" => "Do not show anymore" (the rule is true for the whole application: a sentence always starts with a majuscule)

### Text TX3
- Text: "Accept"
  - Origin: REQ "It is shown when the application starts, with a "do not show anymore" checkbox, and an "Accept" button blocks the application until it is accepted."
- Shown: the button of the disclaimer (TX1); it "blocks the application until it is accepted" (REQUIREMENTS.md, line 11)
- Arnaud: validated

### Text TX4
- Text: "Are you certain that you correctly check everything (need I remind you that your life depend on it)?"
  - Origin: REQ "When the diver is done, before marking the checklist as complete, we need to have a big button that forces the question "Are you certain that you correctly check everything (need I remind you that your life depend on it)?". When the user click it, we mark the checklist at completed."
- Shown: the final question, before the checklist is marked as completed (REQUIREMENTS.md: "When the diver is done, before marking the checklist as complete, we need to have a big button that forces the question"); whether it is written on the big button or above the buttons of the final confirmation is ? (Q12)
- Questions: Q4
- Arnaud: Text validated (although I wonder if the correct spelling is not "depends" in that case?), written above the buttons of the final confirmation.

### Text TX5
- Text: "Always perform a bubble check"
  - Origin: REQ "When the checklist is validated, we show these 2 lines, for every CCR: "Always perform a bubble check" and "Always know your PO2"."
- Shown: when the checklist is validated (REQUIREMENTS.md: "When the checklist is validated, we show these 2 lines, for every CCR"), first of the two closing lines; not after an abort (REQUIREMENTS.md: "The two lines above are not shown after an abort."); whether also when a scanned sheet or a past checklist typed by hand is validated is ? (Q11)
- Arnaud: no (it's a past sheet so the dive either happened or not but it's in the past, the exception is if the manual sheet is dated from the same day)

### Text TX6
- Text: "Always know your PO2"
  - Origin: REQ "When the checklist is validated, we show these 2 lines, for every CCR: "Always perform a bubble check" and "Always know your PO2"."
- Shown: when the checklist is validated (REQUIREMENTS.md: "When the checklist is validated, we show these 2 lines, for every CCR"), second of the two closing lines; not after an abort (REQUIREMENTS.md: "The two lines above are not shown after an abort."); whether also when a scanned sheet or a past checklist typed by hand is validated is ? (Q11)
- Arnaud: validated ("Always know your PO2!")

### Text TX7
- Text: "Aborted / Do not dive"
  - Origin: REQ "A checklist can also end with an "Aborted / Do not dive" outcome."
- Shown: the name of the outcome; a button of the final confirmation, offered first when the checklist has a critical warning (REQUIREMENTS.md: "the final confirmation says so and offers "Aborted / Do not dive" first"; plan, default P12: "Its buttons are named after the outcome"); where else it is shown is ? (Q6)
- Questions: Q5
- Arnaud: I think it's the only place

### Text TX8
- Text: "Draft, not validated: do not use it for a dive"
  - Origin: PROPOSED
  - Origin: REQ "On a unit that I have not validated yet, the application shows a visible notice, for example "Draft, not validated: do not use it for a dive"."
- Shown: a visible notice on a unit that Arnaud has not validated yet, in the builds for the testers (plan, A32 (c): "on a unit he has not validated yet, a test build shows a visible notice that it is a draft and must not be used for a dive"); on which screens is ? (Q7)
- Questions: Q5
- Arnaud: I'm not sure

### Text TX9
- Text: "This translation was not checked by a human diver."
  - Origin: PROPOSED
  - Origin: REQ "I validate the English and the French; the other languages are reviewed by independent agents, and the application says in those languages that the translation was not checked by a human diver."
- Shown: only in Spanish, German and Polish (plan, A29 (c): "the application says, in Spanish, German and Polish, that the translation was not checked by a human diver"); where and when is ? (Q8)
- Questions: Q5
- Arnaud: A warning when the user select the language. If we use its phone language, a dismissible toast inside the application on the main screen.

### Text TX10
- Text: "The linearity worksheet assumes a correct calibration of the O2 sensors."
  - Origin: PROPOSED
  - Origin: REQ "A warning saying that the linearity worksheet assumes a correct calibration of the O2 sensors is enough."
- Shown: a warning shown with the linearity worksheet; with which worksheets and tables is ? (Q9)
- Questions: Q5
- Arnaud: With every linearity worksheet we display. I'm thinking of a small line below the table.

### Text TX11
- Text: "This result is the linearity of the cell up to 1.0 bar at the surface. It is not a proof that the cell will read a setpoint of 1.2 or 1.3 correctly during the dive: current limiting cannot be checked before the dive."
  - Origin: PROPOSED
  - Origin: REQ "The application presents the result as the linearity of the cell up to 1.0 bar at the surface. It is not a proof that the cell will read a setpoint of 1.2 or 1.3 correctly during the dive: current limiting cannot be checked before the dive (`docs/step-3/report.md`, 4.6)."
- Shown: with the result of each linearity worksheet; whether also with the tables of the FX CCR is ? (Q9)
- Questions: Q5
- Arnaud: yes

### Text TX12
- Text: "The manufacturer's manual forbids any re-use of the absorbent."
  - Origin: PROPOSED
  - Origin: REQ "The JJ and FX CCR manuals forbid any re-use of the absorbent (JJ: "Soda lime that has already been used must never be used for another dive."). Their checklists keep the scrubber time field, with a warning saying so."
- Shown: with the scrubber time field of the JJ and FX CCR checklists
- Questions: Q10
- Arnaud: validated

### Text TX13
- Text: "This part of the screen could not be shown."
  - Origin: PROPOSED
- Shown: ? (Q13); no sentence of REQUIREMENTS.md and no answer of Arnaud asks for this text or says when it is shown: it was written by an agent in milestone M0, whose code shows it in a release build in place of a part of a screen that failed to be built (question U8)
- Questions: Q5
- Arnaud: Where and why would it be shown?

## Questions for Arnaud

### Q1
- About: TX1
- Question: The proposal has four statements. REQUIREMENTS.md asks the disclaimer for the first one only, and the proposal keeps your words for it (line 11): (1) "The application does not replace the manufacturer's procedures or proper rebreather training." The three others are additions of the drafter that line 11 does not ask for, each built from another sentence of yours: (2) "Your life is in danger if a checklist is not completed correctly." rewrites the CRITICAL KNOWLEDGE sentence of line 9, "CCR divers life are in danger if the checklist is not completed correctly.", which is addressed to the project, not to the diver; (3) "The application warns of an out-of-range or failed item and records it; a critical warning does not prevent finishing a checklist." is built from line 87, "**Out of range or failed item:** warn and record.", and line 89, "A critical warning is recorded but does not prevent the checklist from finishing."; (4) "Whether you dive your unit or not is your responsibility." is built from line 87, "ultimately the diver is responsible for diving its unit or not." For each of statements 2 to 4: keep it, change it, or drop it? Does the disclaimer need a statement that is not in the proposal? If so, give its words or its meaning.
  - Quote: REQ "The application does not replace the manufacturer's procedures or proper rebreather training. It must say so in a disclaimer. I validate a proposal for its text."
  - Quote: REQ "CCR divers life are in danger if the checklist is not completed correctly."
  - Quote: REQ "**Out of range or failed item:** warn and record. The application does not block: ultimately the diver is responsible for diving its unit or not."
  - Quote: REQ "A critical warning is recorded but does not prevent the checklist from finishing."
- Arnaud: Keep all of them. I think it's enough.

### Q2
- About: TX1
- Question: "When the application starts": is the disclaimer shown again when the application comes back from the background, still alive, hours later? This is question U10 of the general list.
  - Quote: REQ "It is shown when the application starts, with a "do not show anymore" checkbox, and an "Accept" button blocks the application until it is accepted."
- Waits for: U10
- Arnaud: See my answer in TX1

### Q3
- About: TX2
- Question: REQUIREMENTS.md writes the label in small letters inside a sentence; the build today shows "Do not show anymore", with a capital D. The sheet keeps your words as written. Should the label start with a capital letter?
  - Quote: REQ "It is shown when the application starts, with a "do not show anymore" checkbox, and an "Accept" button blocks the application until it is accepted."
- Arnaud:

### Q4
- About: TX4
- Question: The sheet copies your question exactly, with "check" and "depend". The rule on spelling is about the paper forms; this is your own sentence. Should it read "correctly checked everything" and "your life depends on it", or stay as written?
  - Quote: REQ "Are you certain that you correctly check everything (need I remind you that your life depend on it)?"
  - Quote: REQ "the spelling mistakes of the paper forms are corrected."
- Arnaud:

### Q5
- About: TX7, TX8, TX9, TX10, TX11, TX13
- Question: The plan names five texts for this sheet (gate 1: the disclaimer, the warning on the linearity worksheet, the warning on re-used absorbent, the final question, the two closing lines). TX7, TX8, TX9 and TX13 are not among them. Gate 1 names one warning on the linearity worksheet and the sheet has two texts for it, TX10 and TX11: the sheet does not choose which one gate 1 means. Do you validate these texts here, line by line? This is question F7 of the general list.
- Waits for: F7
- Arnaud:

### Q6
- About: TX7
- Question: Besides the button of the final confirmation, where is "Aborted / Do not dive" shown: on the control that aborts at any moment, on its second confirmation, on an aborted checklist in the list of past checklists?
  - Quote: REQ "The diver can abort at any moment. A second confirmation is a must have, to avoid aborting by mistake, and a reason can be given (optional)."
- Arnaud:

### Q7
- About: TX8
- Question: On which screens is the draft notice shown: on the unit, on every checklist of the unit while it runs, on its reminders, on its past checklists?
  - Quote: REQ "On a unit that I have not validated yet, the application shows a visible notice, for example "Draft, not validated: do not use it for a dive"."
- Arnaud:

### Q8
- About: TX9
- Question: REQUIREMENTS.md gives no wording for this notice; the proposal is built from your sentence. Where and when is it shown: once when the language is chosen, on every checklist, on the disclaimer?
  - Quote: REQ "I validate the English and the French; the other languages are reviewed by independent agents, and the application says in those languages that the translation was not checked by a human diver."
- Arnaud:

### Q9
- About: TX10, TX11
- Question: Your sentence on calibration follows the FX CCR tables; your sentence on the result is in the part on the linearity worksheet. With which worksheets is each text shown: the Sidewinder worksheet, the linearity computed where the paper has no blank, the FX CCR tables? Your sentence calls the calibration text "A warning": is it shown with the colour of the warning level (orange, line 89), of another level, or as plain text?
  - Quote: REQ "The FX CCR notes that the calculation must be adjusted when the oxygen is less than 100%: the application does not ask for the oxygen purity and does not adjust, the diver needs to know that."
  - Quote: REQ "A warning saying that the linearity worksheet assumes a correct calibration of the O2 sensors is enough."
  - Quote: REQ "Where both readings exist, the linearity is computed."
  - Quote: REQ "there are three levels, info (in blue for example), warning (in orange) and critical warning (in red)."
- Arnaud:

### Q10
- About: TX12
- Question: One text for both units, or each unit shows the sentence of its own manual? The JJ manual (jj-manual-3.04, page 23, section 4.12): "IMPORTANT: Soda lime that has already been used must never be used for another dive." The FX CCR manual (fx-manual-2025.1, PDF page 43, section 5.1.1, box "IMPORTANT:"): "Any sorbent that has already been used must never be used for another dive!" Both are verified claims of docs/step-3/evidence/claims.json (slugs jj-ccr and fx-ccr, also in docs/step-3/evidence/jj-ccr.md and fx-ccr.md); the FX CCR manual itself is not in the repository. A sentence of a manual would go on the unit sheet, not here. Your sentence also calls this text "a warning": is it shown with the colour of the warning level (orange, line 89), of another level, or as plain text?
  - Quote: REQ "The JJ and FX CCR manuals forbid any re-use of the absorbent (JJ: "Soda lime that has already been used must never be used for another dive.")."
  - Quote: REQ "Their checklists keep the scrubber time field, with a warning saying so."
  - Quote: REQ "there are three levels, info (in blue for example), warning (in orange) and critical warning (in red)."
- Arnaud:

### Q11
- About: TX5, TX6
- Question: Your sentence shows the two lines "When the checklist is validated". The plan, milestone M7, writes "the two closing lines after a completion only". Line 186 uses "validated" for a scanned sheet too: "The scan basically pre-fills a new checklist that needs to be validated by the user." Are the two lines shown only when a checklist run in the application is completed, or also when a scanned sheet, or a past checklist typed by hand, is validated?
  - Quote: REQ "When the checklist is validated, we show these 2 lines, for every CCR: "Always perform a bubble check" and "Always know your PO2"."
  - Quote: REQ "The scan basically pre-fills a new checklist that needs to be validated by the user."
  - Quote: REQ "The date needs to be changeable by hand (it is a pre-filled editable field) in case the diver wants to add its past checklist manually."
- Arnaud:

### Q12
- About: TX4
- Question: Two defaults of the plan place your question differently. P11: "The big button shows the question of CHK-10; a second touch completes. No press-and-hold, no delay." P12: "The confirmation lists, above the question, the recorded warnings, the failed steps and the skipped steps, which include the optional steps left unanswered (A2). Its buttons are named after the outcome ("Mark as completed", "Aborted / Do not dive")." CHK-10 is your question. Is the question written on the big button, above a button named "Mark as completed", or in both places?
  - Quote: REQ "When the diver is done, before marking the checklist as complete, we need to have a big button that forces the question"
  - Quote: ANSWER P11
  - Quote: ANSWER P12
- Arnaud:

### Q13
- About: TX13
- Question: No sentence of REQUIREMENTS.md and no answer of yours asks for this text. The code of milestone M0 shows it, in a release build, in place of a part of a screen that failed to be built; U8 of your list names it. Is it kept, with these words or others, and when is it shown?
- Arnaud:
