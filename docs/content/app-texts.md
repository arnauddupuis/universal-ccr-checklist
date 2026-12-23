# Content sheet: Application texts

- Sheet: application texts
- Format: 3
- Version: 1
- Last numbers: TX19 Q27
- Removed: none

## Texts

### Text TX1
- Key: disclaimerText
- Text: "The application does not replace the manufacturer's procedures or proper rebreather training. Your life is in danger if a checklist is not completed correctly. The application warns of an out-of-range or failed item and records it; a critical warning does not prevent finishing a checklist. Whether you dive your unit or not is your responsibility."
  - Origin: PROPOSED
  - Origin: REQ "The application does not replace the manufacturer's procedures or proper rebreather training. It must say so in a disclaimer. I validate a proposal for its text."
  - Origin: REQ "CCR divers life are in danger if the checklist is not completed correctly."
  - Origin: REQ "**Out of range or failed item:** warn and record. The application does not block: ultimately the diver is responsible for diving its unit or not."
  - Origin: REQ "A critical warning is recorded but does not prevent the checklist from finishing."
- Shown: the disclaimer, shown when the application starts, with the checkbox of TX2 and the button of TX3: it stays on and blocks the application until the diver touches "Accept" (REQUIREMENTS.md, line 11); not shown again when the application comes back from the background still running, even hours later (REQUIREMENTS.md, line 11, and Q2); shown again when the diver comes back after Android has stopped the application in the background, if "Do not show anymore" was not ticked (U13); when Android closes only its screen and keeps the application in memory: asked in Q27
- Questions: Q27
- History: 2026-12-05, the Shown line was rewritten with his answer to Q2 and the Questions line was removed, Arnaud: "No. It shows when the application starts and it remains on until the diver click on "Accept". But it does not show every time the app loose focus and comes back from the background."
- Arnaud:

### Text TX2
- Key: disclaimerDoNotShowAgain
- Text: "Do not show anymore"
  - Origin: REQ "It is shown when the application starts, with a "Do not show anymore" checkbox, and an "Accept" button blocks the application until it is accepted."
  - Origin: ANSWER Q3
- Shown: the label of the checkbox of the disclaimer (TX1) (REQUIREMENTS.md, line 11)
- History: 2026-12-05, the text got the capital letter he asked for and the Questions line was removed, Arnaud: "validated but with a majuscule to "do" => "Do not show anymore" (the rule is true for the whole application: a sentence always starts with a majuscule)"
- Arnaud:

### Text TX3
- Key: disclaimerAccept
- Text: "Accept"
  - Origin: REQ "It is shown when the application starts, with a "Do not show anymore" checkbox, and an "Accept" button blocks the application until it is accepted."
- Shown: the button of the disclaimer (TX1) (REQUIREMENTS.md, line 11); it blocks the application until the diver touches it (REQUIREMENTS.md, line 11)
- History: 2026-12-05, the quote of its origin follows line 11 of REQUIREMENTS.md corrected at his request (W6) and the text did not change; his word below had been written as ok (2026-12-05) under F20, Arnaud: "validated"
- Arnaud:

### Text TX4
- Key: closingQuestion
- Text: "Are you certain that you correctly checked everything (need I remind you that your life depends on it)?"
  - Origin: REQ "When the diver is done, before marking the checklist as complete, we need to have a big button that forces the question "Are you certain that you correctly checked everything (need I remind you that your life depends on it)?". A first touch on it opens the final confirmation; a second touch marks the checklist as completed."
  - Origin: ANSWER Q4
- Shown: the final question, before the checklist is marked as completed (REQUIREMENTS.md, line 171); written on the big button at the end of the checklist (Q19, Q24); the first touch opens the final confirmation, listing the warnings, failed steps and skipped steps (Q24); warnings are those recorded; skipped steps include unanswered optional steps (plan, P12); under the list, the same big button and a button "Aborted / Do not dive" (Q24); with a critical warning, the confirmation says so and "Aborted / Do not dive" comes first (REQUIREMENTS.md, line 174; Q24); a second touch on the big button completes (Q19, Q24); no press-and-hold, no delay (plan, P11); no button "Mark as completed" (Q24); line 171 of REQUIREMENTS.md still says that one click completes: asked in W8 of the general list
- History: 2026-12-05, the Shown line was rewritten with his answer to Q12 and Q16 was added to the Questions line, Arnaud: "Text validated (although I wonder if the correct spelling is not "depends" in that case?), written above the buttons of the final confirmation."
- History: 2026-12-05, he confirmed the text in the chat and the Shown line was then rewritten with his answer to Q19, Arnaud: "TX4. Yes it's ok for me."
- Arnaud:

### Text TX5
- Key: closingBubbleCheck
- Text: "Always perform a bubble check."
  - Origin: REQ "When the checklist is validated, we show these 2 lines, for every CCR: "Always perform a bubble check." and "Always know your PO2!"."
  - Origin: ANSWER Q14
- Shown: the first of the two closing lines, shown for every CCR when a checklist run in the application is completed (REQUIREMENTS.md, line 172; Q11); not after an abort (REQUIREMENTS.md, line 173); not when a scanned sheet or a past checklist typed by hand is validated, except a scanned paper list dated the same day as the scan (REQUIREMENTS.md, line 172; Q11, Q15)
- History: 2026-12-05, the Shown line was rewritten with his answer to Q11 and a Questions line was added, Arnaud: "no (it's a past sheet so the dive either happened or not but it's in the past, the exception is if the manual sheet is dated from the same day)"
- Arnaud:

### Text TX6
- Key: closingKnowYourPo2
- Text: "Always know your PO2!"
  - Origin: REQ "When the checklist is validated, we show these 2 lines, for every CCR: "Always perform a bubble check." and "Always know your PO2!"."
  - Origin: ANSWER Q14
- Shown: the second of the two closing lines, shown for every CCR when a checklist run in the application is completed (REQUIREMENTS.md, line 172; Q11); not after an abort (REQUIREMENTS.md, line 173); not when a scanned sheet or a past checklist typed by hand is validated, except a scanned paper list dated the same day as the scan (REQUIREMENTS.md, line 172; Q11, Q15)
- History: 2026-12-05, the Shown line was rewritten with his answer to Q11 written on TX5 and a Questions line was added, Arnaud: "validated ("Always know your PO2!")"
- Arnaud:

### Text TX7
- Key: closingAbortedOutcome
- Text: "Aborted / Do not dive"
  - Origin: REQ "A checklist can also end with an "Aborted / Do not dive" outcome."
- Shown: the name of the outcome (REQUIREMENTS.md, line 173); a button of the final confirmation, under its list, with the same big button (TX4) (Q24); offered first when the checklist has a critical warning (REQUIREMENTS.md, line 174, and Q24); touching it does not abort at once: it opens "Abort this checklist?" (TX15) with its reason field (TX17) (Q23); shown on an aborted checklist in the list of past checklists (Q6); also when one aborted checklist is opened (Q22); the control that aborts a checklist and its second confirmation have other texts: TX14 to TX19 (Q18)
- Questions: Q26
- History: 2026-12-05, the Shown line was rewritten with his answer to Q6 and its open part is written with the number of Q18, Arnaud: "I think it's the only place"
- Arnaud:

### Text TX8
- Key: homeDraftNotice
- Text: "Draft, not validated: do not use it for a dive"
  - Origin: PROPOSED
  - Origin: REQ "On a unit that I have not validated yet, the application shows a visible notice, for example "Draft, not validated: do not use it for a dive"."
- Shown: a visible notice on a unit that Arnaud has not validated yet, in the builds for the testers (plan, A32 c); shown on the screen of the unit, on its reminders and on its past checklists (Q7), also when one past checklist is opened (Q22); not at the top of a checklist of that unit while it runs (Q7); the main session chooses its position on each screen until Arnaud tries the application (Q7)
- History: 2026-12-05, the Shown line was rewritten with his answers to Q7 and the Questions line now names Q22, Arnaud: "I'm not sure"
- Arnaud:

### Text TX9
- Key: translationNotice
- Text: "This translation was not checked by a human diver."
  - Origin: PROPOSED
  - Origin: REQ "I validate the English and the French; the other languages are reviewed by independent agents, and the application says in those languages that the translation was not checked by a human diver."
- Shown: only in Spanish, German and Polish (plan, A29 c); the application follows the language of the phone (REQUIREMENTS.md, line 38, and Q17); when the diver selects the language: a line of text under the choice, in the colour of the info level (Q8, Q17); when the language of the phone is used: a toast that the diver can dismiss, on the main screen (Q8); the toast is blue (Q21); once dismissed, it never comes back (Q21)
- History: 2026-12-05, the Shown line was rewritten with his answer to Q8 and the part still open is written with the number of Q17, Arnaud: "A warning when the user select the language. If we use its phone language, a dismissible toast inside the application on the main screen."
- Arnaud:

### Text TX10
- Text: "The linearity worksheet assumes a correct calibration of the O2 sensors."
  - Origin: PROPOSED
  - Origin: REQ "A warning saying that the linearity worksheet assumes a correct calibration of the O2 sensors is enough."
- Shown: a small line below the table, in blue (Q9); with every linearity worksheet, and, asked about the two tables of the FX CCR, "with every table whatever the model" (Q9); the words stay as they are with the FX CCR tables (Q25)
- History: 2026-12-05, the Shown line was rewritten with his answer to Q9, Arnaud: "With every linearity worksheet we display. I'm thinking of a small line below the table."
- Arnaud:

### Text TX11
- Text: "This result is the linearity of the cell up to 1.0 bar at the surface. It is not a proof that the cell will read a setpoint of 1.2 or 1.3 correctly during the dive: current limiting cannot be checked before the dive."
  - Origin: PROPOSED
  - Origin: REQ "The application presents the result as the linearity of the cell up to 1.0 bar at the surface. It is not a proof that the cell will read a setpoint of 1.2 or 1.3 correctly during the dive: current limiting cannot be checked before the dive (`docs/step-3/report.md`, 4.6)."
- Shown: with the result of each linearity worksheet (REQUIREMENTS.md, line 122); also with the tables of the FX CCR (Q9); as a small line below the table, in blue, like TX10 (Q20); the words stay as they are with the FX CCR tables (Q25)
- History: 2026-12-05, the Shown line was rewritten with his answer to Q9, Arnaud: "yes"
- Arnaud:

### Text TX12
- Text: "The manufacturer's manual forbids any re-use of the absorbent."
  - Origin: PROPOSED
  - Origin: REQ "The JJ and FX CCR manuals forbid any re-use of the absorbent (JJ: "Soda lime that has already been used must never be used for another dive."). Their checklists keep the scrubber time field, with a warning saying so."
- Shown: with the scrubber time field of the JJ and FX CCR checklists, on both (Q10); no sentence of their manuals is shown in its place (Q10); in blue (Q10)
- History: 2026-12-05, the Shown line was rewritten with his answer to Q10 and the Questions line was removed, Arnaud: "validated"
- Arnaud:

### Text TX13
- Key: brokenPartMessage
- Text: "This part of the screen could not be shown."
  - Origin: PROPOSED
  - Origin: ANSWER Q13
- Shown: the sentence is kept (Q13); in place of a part of a screen that fails because of a bug of ours, and the error goes to the local log (Q13); no sentence of REQUIREMENTS.md asks for it, and an open question names it (U8); from the code, not from Arnaud: in release builds, where a part of the screen fails to build; not in debug builds (code: lib/core/errors/error_handlers.dart); in the language of the application, or in English if none is known (code: lib/startup/start_up.dart)
- History: 2026-12-05, the Shown line was rewritten with his answer to Q13 and the text got the origin of that answer, Arnaud: "Where and why would it be shown?"
- Arnaud:

### Text TX14
- Key: closingAbortAction
- Text: "Abort / Do not dive"
  - Origin: PROPOSED
  - Origin: ANSWER Q18
- Shown: the control that aborts a checklist, reachable during the whole checklist (Q18); the diver can abort at any moment (REQUIREMENTS.md, line 173); its second confirmation is TX15 to TX19 (Q18), and REQUIREMENTS.md, line 173 asks for a second confirmation
- Arnaud:

### Text TX15
- Key: closingAbortTitle
- Text: "Abort this checklist?"
  - Origin: PROPOSED
  - Origin: ANSWER Q18
- Shown: the title of the second confirmation of the control that aborts (TX14) (Q18, and REQUIREMENTS.md, line 173); also opened by the button "Aborted / Do not dive" of the final confirmation (TX7) (Q23)
- Arnaud:

### Text TX16
- Key: closingAbortLine
- Text: "It is recorded as "Aborted / Do not dive" and can no longer be changed."
  - Origin: PROPOSED
  - Origin: ANSWER Q18
- Shown: a line of the second confirmation of the control that aborts, with its title (TX15) (Q18); an aborted checklist is kept in the history and is immutable like a completed one (REQUIREMENTS.md, line 173); a completed one can be neither modified nor deleted, in the first version at least (REQUIREMENTS.md, line 175); "Aborted / Do not dive" in it is the name of the outcome (TX7)
- Questions: Q26
- Arnaud:

### Text TX17
- Key: closingAbortReason
- Text: "Reason (optional)"
  - Origin: PROPOSED
  - Origin: ANSWER Q18
- Shown: the reason field of the second confirmation of the control that aborts (Q18); also on the screen opened by the button "Aborted / Do not dive" of the final confirmation (TX7) (Q23); the reason is optional (REQUIREMENTS.md, line 173)
- Arnaud:

### Text TX18
- Key: closingAbortConfirm
- Text: "Abort / Do not dive"
  - Origin: PROPOSED
  - Origin: ANSWER Q18
- Shown: one of the two buttons of the second confirmation of the control that aborts (Q18); by its words, the button that aborts
- Questions: Q26
- Arnaud:

### Text TX19
- Key: closingAbortBack
- Text: "Back to the checklist"
  - Origin: PROPOSED
  - Origin: ANSWER Q18
- Shown: one of the two buttons of the second confirmation of the control that aborts (Q18); by its words, the button that goes back to the checklist
- Questions: Q26
- Arnaud:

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
- History: 2026-12-05, he was asked in the chat to confirm how his line on TX1 was read and his answer took the place of this line, Arnaud: "See my answer in TX1"
- Arnaud: "No, it's going to be a huge pain in the butt to have that kind of reminder every few hours." (chat, 2026-12-05)

### Q3
- About: TX2
- Question: REQUIREMENTS.md writes the label in small letters inside a sentence; the build today shows "Do not show anymore", with a capital D. The sheet keeps your words as written. Should the label start with a capital letter?
  - Quote: REQ "It is shown when the application starts, with a "do not show anymore" checkbox, and an "Accept" button blocks the application until it is accepted."
- Arnaud: "validated but with a majuscule to "do" => "Do not show anymore" (the rule is true for the whole application: a sentence always starts with a majuscule)" (written on TX2, 2026-12-05)

### Q4
- About: TX4
- Question: On TX4 you wrote: "Text validated (although I wonder if the correct spelling is not "depends" in that case?), written above the buttons of the final confirmation." You asked about "depends": in English the verb takes an "s" after "your life", so "your life depends on it" is the correct spelling. The first version of this question also asked about "check" and "checked". Which text do you want: (a) as written; (b) with "depends" only; (c) with "checked" and "depends": "Are you certain that you correctly checked everything (need I remind you that your life depends on it)?" If the text changes, is line 171 of REQUIREMENTS.md corrected the same way?
  - Quote: REQ "Are you certain that you correctly check everything (need I remind you that your life depend on it)?"
  - Quote: REQ "the spelling mistakes of the paper forms are corrected."
- Arnaud: "I want the correct grammar in English. And yes you should correct all the grammar and spelling mistakes I made." (chat, 2026-12-05)

### Q5
- About: TX7, TX8, TX9, TX10, TX11, TX13, TX14, TX15, TX16, TX17, TX18, TX19
- Question: Gate 1 of the plan names five texts that you validate line by line: the disclaimer, the warning on the linearity worksheet, the warning on re-used absorbent, the final question, the two closing lines. This sheet has others: TX7, TX8, TX9, TX13 and the six texts of the abort control (TX14 to TX19), a second text on the linearity worksheet (TX10 and TX11 are two), and later ones such as the cell age warnings. To "you answered on TX7 to TX13 one by one. Do you validate these texts on this sheet, line by line? Yes or no." you answered: "No, I just started answering before reading the whole document." To Q9 (b) you answered "both", which includes "you validate this text here" for TX11. For these other texts: (a) you validate each one on this sheet, like the five; (b) you do not, and you say who or what checks them. a or b? This is question F7 of the general list.
- Waits for: F7
- History: 2026-12-05, he answered in the chat and the question was asked again with two choices, Arnaud: "No, I just started answering before reading the whole document."
- Arnaud: "Answer a, give them to me and I'll validate them." (chat, 2026-12-05)

### Q6
- About: TX7
- Question: On TX7 you wrote: "I think it's the only place" REQUIREMENTS.md names two other moments: the diver "can abort at any moment", with "a second confirmation"; and an aborted checklist "is kept in the history". Which words are shown (a) on the control that aborts a checklist and on its second confirmation; (b) on an aborted checklist in the list of past checklists: "Aborted / Do not dive", or other words? Other words would come to you as new texts on this sheet.
  - Quote: REQ "The diver can abort at any moment. A second confirmation is a must have, to avoid aborting by mistake, and a reason can be given (optional)."
  - Quote: REQ "An aborted checklist is kept in the history and is immutable like a completed one."
- Arnaud: "a) I'm mobile, what are the suggestions? b) yes these words." (chat, 2026-12-05)

### Q7
- About: TX8
- Question: The text of TX8 is "Draft, not validated: do not use it for a dive", your example of REQUIREMENTS.md. In the chat you answered: "My doubt is about position. I'll leave the decision to you and will circle back when I can try the application." So the position on each screen is chosen by the main session until you try the application. On point (a) you asked: "(you mean: on the screen of the unit until a checklist is completed, correct?)". No: "not validated" in this notice is about you, not about the diver. The notice is shown on a unit whose checklists you have not validated yet on its content sheet. It does not go away when the diver completes a checklist; it stays as long as you have not validated that unit. With that meaning, yes or no for each place: (a) the screen of the unit; (b) the top of every checklist of that unit while it runs; (c) the reminders of that unit; (d) the past checklists of that unit, in the list and when one is opened. Your answers were: "b) no. c) yes. d) yes."
  - Quote: REQ "On a unit that I have not validated yet, the application shows a visible notice, for example "Draft, not validated: do not use it for a dive"."
- History: 2026-12-05, he asked in the chat for the wording and it was added to the question, Arnaud: "Can you give me the wording again please (I don't have access to my computer right now, I'm on my mobile phone)"
- History: 2026-12-05, he answered in the chat with a question back on point a and the question was asked again with the meaning of the notice, Arnaud: "Q7. My doubt is about position. I'll leave the decision to you and will circle back when I can try the application. a) the screen of the unit (you mean: on the screen of the unit until a checklist is completed, correct?). b) no. c) yes. d) yes."
- Arnaud: "a) yes. For the others same." (chat, 2026-12-05)

### Q8
- About: TX9
- Question: REQUIREMENTS.md gives no wording for this notice; the proposal is built from your sentence. Where and when is it shown: once when the language is chosen, on every checklist, on the disclaimer?
  - Quote: REQ "I validate the English and the French; the other languages are reviewed by independent agents, and the application says in those languages that the translation was not checked by a human diver."
- Arnaud: "A warning when the user select the language. If we use its phone language, a dismissible toast inside the application on the main screen." (written on TX9, 2026-12-05)

### Q9
- About: TX10, TX11
- Question: On TX10 you wrote: "With every linearity worksheet we display. I'm thinking of a small line below the table." On TX11 you wrote: "yes" Four points are left. (a) The FX CCR has two tables that compare expected and measured values, with a tolerance and not a percentage (line 127). Is TX10 shown with these tables too? (b) Your "yes" on TX11: yes to which: (1) TX11 is also shown with the tables of the FX CCR; (2) you validate this text here; (3) both? (c) "I'm thinking of a small line below the table": is that decided for TX10? (d) Your sentence calls TX10 "A warning": plain text, or the colour of a level (blue for an info, orange for a warning, line 89)?
  - Quote: REQ "The FX CCR notes that the calculation must be adjusted when the oxygen is less than 100%: the application does not ask for the oxygen purity and does not adjust, the diver needs to know that."
  - Quote: REQ "A warning saying that the linearity worksheet assumes a correct calibration of the O2 sensors is enough."
  - Quote: REQ "The FX CCR tables add a PO2 table, a tolerance (+/- 2 mV, +/- 0.05) instead of a percentage, and a row after calibration."
  - Quote: REQ "Where both readings exist, the linearity is computed."
  - Quote: REQ "there are three levels, info (in blue for example), warning (in orange) and critical warning (in red)."
- Arnaud: "a) yes with every table whatever the model. b) both. c) yes it is. d) in blue." (chat, 2026-12-05)

### Q10
- About: TX12
- Question: On TX12 you wrote: "validated" (a) So TX12 is shown on both the JJ and the FX CCR, and no sentence of their manuals is shown in its place: yes or no? The JJ manual (jj-manual-3.04, page 23, section 4.12): "IMPORTANT: Soda lime that has already been used must never be used for another dive." The FX CCR manual (fx-manual-2025.1, PDF page 43, section 5.1.1, box "IMPORTANT:"): "Any sorbent that has already been used must never be used for another dive!" Both are verified claims of docs/step-3/evidence/claims.json (slugs jj-ccr and fx-ccr, also in docs/step-3/evidence/jj-ccr.md and fx-ccr.md); neither manual is in the repository. A sentence of a manual would go on the unit sheet, not here. (b) Your sentence also calls this text "a warning": plain text, or the colour of a level (blue for an info, orange for a warning, line 89)?
  - Quote: REQ "The JJ and FX CCR manuals forbid any re-use of the absorbent (JJ: "Soda lime that has already been used must never be used for another dive.")."
  - Quote: REQ "Their checklists keep the scrubber time field, with a warning saying so."
  - Quote: REQ "there are three levels, info (in blue for example), warning (in orange) and critical warning (in red)."
- Arnaud: "a) yes b) in blue." (chat, 2026-12-05)

### Q11
- About: TX5, TX6
- Question: Your sentence shows the two lines "When the checklist is validated". The plan, milestone M7, writes "the two closing lines after a completion only". Line 186 uses "validated" for a scanned sheet too: "The scan basically pre-fills a new checklist that needs to be validated by the user." Are the two lines shown only when a checklist run in the application is completed, or also when a scanned sheet, or a past checklist typed by hand, is validated?
  - Quote: REQ "When the checklist is validated, we show these 2 lines, for every CCR: "Always perform a bubble check" and "Always know your PO2"."
  - Quote: REQ "The scan basically pre-fills a new checklist that needs to be validated by the user."
  - Quote: REQ "The date needs to be changeable by hand (it is a pre-filled editable field) in case the diver wants to add its past checklist manually."
- Arnaud: "no (it's a past sheet so the dive either happened or not but it's in the past, the exception is if the manual sheet is dated from the same day)" (written on TX5, 2026-12-05)

### Q12
- About: TX4
- Question: Two defaults of the plan place your question differently. P11: "The big button shows the question of CHK-10; a second touch completes. No press-and-hold, no delay." P12: "The confirmation lists, above the question, the recorded warnings, the failed steps and the skipped steps, which include the optional steps left unanswered (A2). Its buttons are named after the outcome ("Mark as completed", "Aborted / Do not dive")." CHK-10 is your question. Is the question written on the big button, above a button named "Mark as completed", or in both places?
  - Quote: REQ "When the diver is done, before marking the checklist as complete, we need to have a big button that forces the question"
  - Quote: ANSWER P11
  - Quote: ANSWER P12
- Arnaud: "Text validated (although I wonder if the correct spelling is not "depends" in that case?), written above the buttons of the final confirmation." (written on TX4, 2026-12-05)

### Q13
- About: TX13
- Question: On TX13 you wrote: "Where and why would it be shown?" Where: anywhere in the application, in place of one part of a screen. Why: a bug of ours. Example: on a statistics screen, the code that builds one chart fails. Without this text, a release build shows an empty grey area in place of the chart. With it, the diver reads this sentence in place of the chart, the rest of the screen still works, and the error is written in the local log. It is never shown when the code has no bug. Do you keep the sentence with these words, change the words, or show nothing but the grey area? U8 of your list names this text.
- Arnaud: "Keep the sentence." (chat, 2026-12-05)

### Q14
- About: TX5, TX6
- Question: On TX6 you wrote: "validated ("Always know your PO2!")" Your line has an exclamation mark; line 172 of REQUIREMENTS.md has none: "Always know your PO2". Does the line end with "!"? And "Always perform a bubble check": with "!" or without?
  - Quote: REQ "When the checklist is validated, we show these 2 lines, for every CCR: "Always perform a bubble check" and "Always know your PO2"."
- Arnaud: ""Always perform a bubble check." and "Always know your PO2!"" (chat, 2026-12-05)

### Q15
- About: TX5, TX6
- Question: On TX5 you wrote: "no (it's a past sheet so the dive either happened or not but it's in the past, the exception is if the manual sheet is dated from the same day)" Two points on the exception. (a) "dated from the same day": the same day as what: the day the sheet is entered in the application, or another day? (b) "the manual sheet": a past checklist typed by hand, a scanned paper sheet, or both?
  - Quote: REQ "The scan basically pre-fills a new checklist that needs to be validated by the user."
  - Quote: REQ "The date needs to be changeable by hand (it is a pre-filled editable field) in case the diver wants to add its past checklist manually."
- Arnaud: "a) the same day as the scan. b) a scanned paper list." (chat, 2026-12-05)

### Q16
- About: TX4
- Question: Your answer to Q12 puts the question above the buttons of the final confirmation. Default P11 of the plan, which you accepted with the plan, said: "The big button shows the question of CHK-10; a second touch completes. No press-and-hold, no delay." (CHK-10 is your question.) Your answer replaces its first part. Default P12 names the buttons of the final confirmation "Mark as completed" and "Aborted / Do not dive". REQUIREMENTS.md asks for "a big button that forces the question". (a) Which button is the big button, and which words are on it? (b) Does "a second touch completes" still hold?
  - Quote: REQ "we need to have a big button that forces the question"
  - Quote: ANSWER P11
  - Quote: ANSWER P12
- Arnaud: "Sorry it's my misunderstanding: keep the original plan." (chat, 2026-12-05)

### Q17
- About: TX9
- Question: On TX9 you wrote: "A warning when the user select the language. If we use its phone language, a dismissible toast inside the application on the main screen." Three points are left. (a) Once the diver has dismissed the toast, is it shown again at the next start of the application, or never again? (b) The warning shown when the language is selected: a line of text under the choice, or a window that the diver must close? (c) "A warning": plain text, or the colour of a level (blue for an info, orange for a warning, line 89)? The toast exists only if the application can use the language of the phone: that is U1 of your list, still open.
  - Quote: REQ "I validate the English and the French; the other languages are reviewed by independent agents, and the application says in those languages that the translation was not checked by a human diver."
  - Quote: REQ "English by default, with translations for French, Spanish, German and Polish."
  - Quote: REQ "there are three levels, info (in blue for example), warning (in orange) and critical warning (in red)."
- Arnaud: "a) no. b) a line of text under the choice. c) colored as information level. The application does follow the language of the phone." (chat, 2026-12-05)

### Q18
- About: TX7
- Question: To (a) of Q6, "Which words are shown (a) on the control that aborts a checklist and on its second confirmation", you answered: "a) I'm mobile, what are the suggestions?" These are proposals of the main session; nothing is decided. For each of the six, keep it, change it, or give your own words: (a) the control that aborts, reachable during the whole checklist: "Abort / Do not dive"; (b) the title of its second confirmation: "Abort this checklist?"; (c) a line under the title: "It is recorded as "Aborted / Do not dive" and can no longer be changed."; (d) the field: "Reason (optional)"; (e) the button that confirms: "Abort / Do not dive"; (f) the button that goes back: "Back to the checklist". Each text that you keep becomes a text of this sheet.
  - Quote: REQ "The diver can abort at any moment. A second confirmation is a must have, to avoid aborting by mistake, and a reason can be given (optional)."
  - Quote: REQ "An aborted checklist is kept in the history and is immutable like a completed one."
  - Quote: REQ "a cancelled checklist is not recorded"
- Arnaud: "Q6. a) that's perfect." (chat, 2026-12-05)

### Q19
- About: TX4
- Question: To Q16 you answered: "Sorry it's my misunderstanding: keep the original plan." The plan has two defaults. P11: "The big button shows the question of CHK-10; a second touch completes. No press-and-hold, no delay." (CHK-10 is your question.) P12: "The confirmation lists, above the question, the recorded warnings, the failed steps and the skipped steps, which include the optional steps left unanswered (A2). Its buttons are named after the outcome ("Mark as completed", "Aborted / Do not dive")." Q12 was asked because the two can be read in two ways. Which one is the plan for you: (a) the question is written on the big button, and a second touch on the same button completes; (b) the question is written above two buttons named "Mark as completed" and "Aborted / Do not dive", and "Mark as completed" is the big button; (c) something else: say what.
  - Quote: REQ "we need to have a big button that forces the question"
  - Quote: ANSWER P11
  - Quote: ANSWER P12
- Arnaud: "a)" (chat, 2026-12-05)

### Q20
- About: TX10, TX11
- Question: By your answers to Q9, TX10 and TX11 are also shown with the two tables of the FX CCR. These tables compare expected and measured values with a tolerance, not a percentage (line 127). (a) TX10 says "The linearity worksheet assumes a correct calibration of the O2 sensors.": do these words stay with the FX CCR tables, or do they need other words there? (b) TX11 starts with "This result is the linearity of the cell up to 1.0 bar at the surface.": the same question. (c) Is TX11 shown like TX10, as a small line below the table and in blue?
  - Quote: REQ "Two checklists of `input_data` contain a calculation: the Sidewinder, with this linearity worksheet, and the FX CCR, with two tables that compare expected and measured values"
  - Quote: REQ "The FX CCR tables add a PO2 table, a tolerance (+/- 2 mV, +/- 0.05) instead of a percentage, and a row after calibration."
- Arnaud: "a) yes. b) yes. c) yes." (chat, 2026-12-05)

### Q21
- About: TX9
- Question: (a) To "Once the diver has dismissed the toast, is it shown again at the next start of the application, or never again?" you answered: "a) no." Does it mean that a dismissed toast never comes back? Yes or no. (b) Your "colored as information level" was about the line of text under the choice of the language. Is the toast in that colour too?
  - Quote: REQ "there are three levels, info (in blue for example), warning (in orange) and critical warning (in red)."
- Arnaud: "a) yes. b) yes" (chat, 2026-12-05)

### Q22
- About: TX7, TX8
- Question: (a) You said yes to "Aborted / Do not dive" on an aborted checklist in the list of past checklists (Q6 b). Is it also shown when one aborted checklist of the list is opened? Yes or no. (b) You said yes to the draft notice (TX8) on the past checklists of a unit that you have not validated (Q7 d). Is it also shown when one of these past checklists is opened? Yes or no.
  - Quote: REQ "List past checklists: each element of the list is clickable and shows a read-only representation of the checklist."
- Arnaud: "a) yes. b) yes" (chat, 2026-12-05)

### Q23
- About: TX7, TX14
- Question: There are two ways to abort. During the checklist, the control "Abort / Do not dive" (TX14) opens a second confirmation, "Abort this checklist?". At the end, the final confirmation has a button "Aborted / Do not dive", offered first when the checklist has a critical warning. Does touching that button of the final confirmation abort at once, or does it also open "Abort this checklist?" with its reason field?
  - Quote: REQ "A second confirmation is a must have, to avoid aborting by mistake, and a reason can be given (optional)."
  - Quote: REQ "When a checklist has a critical warning, the final confirmation says so and offers "Aborted / Do not dive" first."
- Arnaud: "it also open "Abort this checklist?" with its reason field." (chat, 2026-12-05)

### Q24
- About: TX4, TX7
- Question: You chose (a) of Q19: the question is written on the big button, and a second touch on the same button completes. Default P12, which is part of the plan that you kept, says: "The confirmation lists, above the question, the recorded warnings, the failed steps and the skipped steps, which include the optional steps left unanswered (A2). Its buttons are named after the outcome ("Mark as completed", "Aborted / Do not dive")." Line 174 of REQUIREMENTS.md says: "When a checklist has a critical warning, the final confirmation says so and offers "Aborted / Do not dive" first." Here is one way to put them together; it is a proposal of the main session. (1) At the end of the checklist there is the big button, with your question written on it. (2) The first touch opens the final confirmation: the list of the recorded warnings, of the failed steps and of the skipped steps; under it the same big button with your question, and a button "Aborted / Do not dive", which comes first when there is a critical warning. (3) A second touch on the big button completes the checklist. There is no button named "Mark as completed". Is that right: yes, or what changes?
  - Quote: REQ "When the user clicks it, we mark the checklist as completed."
  - Quote: REQ "When a checklist has a critical warning, the final confirmation says so and offers "Aborted / Do not dive" first."
  - Quote: ANSWER P11
  - Quote: ANSWER P12
- Arnaud: "Yes." (chat, 2026-12-05)

### Q25
- About: TX10, TX11
- Question: To Q20 (a) and (b), "do these words stay with the FX CCR tables, or do they need other words there?", you answered "a) yes. b) yes." The main session reads: the words of TX10 and TX11 stay as they are with the FX CCR tables. Is that right: yes or no?
  - Quote: REQ "The FX CCR tables add a PO2 table, a tolerance (+/- 2 mV, +/- 0.05) instead of a percentage, and a row after calibration."
- Arnaud: "Yes" (chat, 2026-12-05)

### Q26
- About: TX7, TX16, TX18, TX19
- Question: To Q23 you answered that the button "Aborted / Do not dive" of the final confirmation also opens "Abort this checklist?" with its reason field. Is it the same screen as during the checklist, whole: its line "It is recorded as "Aborted / Do not dive" and can no longer be changed." (TX16) and its two buttons "Abort / Do not dive" (TX18) and "Back to the checklist" (TX19)? Yes or no.
  - Quote: REQ "A second confirmation is a must have, to avoid aborting by mistake, and a reason can be given (optional)."
- Arnaud:

### Q27
- About: TX1
- Question: On a device, Android was made to close only the screen of the application and to keep the application in memory. Coming back, the application starts again from its first screen and shows the disclaimer again if "Do not show anymore" was not ticked. Is that fine, as when Android has stopped the application (your answer "a" to U13)? This is question U14 of the general list.
  - Quote: REQ "It is not shown again when the application loses focus and comes back from the background, even hours later."
- Waits for: U14
- Arnaud:
