Generated from app-texts.md by tools/content/sheet.py view. A reading copy: the sheet is the source, nothing reads this file back, and it holds nothing that is not in the sheet, with one exception: whether a general question that a question waits for is answered, and that answer, come from docs/step-7/questions-for-arnaud.md.

# Content sheet: Application texts

## Texts

| Id | Text | Where the words come from | Shown | Questions | Arnaud |
|---|---|---|---|---|---|
| TX1 | "The application does not replace the manufacturer's procedures or proper rebreather training. Your life is in danger if a checklist is not completed correctly. The application warns of an out-of-range or failed item and records it; a critical warning does not prevent finishing a checklist. Whether you dive your unit or not is your responsibility." | **proposed wording**<br>REQ "The application does not replace the manufacturer's procedures or proper rebreather training. It must say so in a disclaimer. I validate a proposal for its text."<br>REQ "CCR divers life are in danger if the checklist is not completed correctly."<br>REQ "**Out of range or failed item:** warn and record. The application does not block: ultimately the diver is responsible for diving its unit or not."<br>REQ "A critical warning is recorded but does not prevent the checklist from finishing." | the disclaimer, when the application starts (REQUIREMENTS.md, line 11); not shown again when the application comes back from the background (answer to Q2: "it does not show every time the app loose focus and comes back from the background"); with the box of TX2 and the button of TX3; the "Accept" button blocks the application until it is accepted (REQUIREMENTS.md, line 11); it stays on until the diver touches "Accept" (answer to Q2: "it remains on until the diver click on "Accept"") |  |  (History: 1) |
| TX2 | "Do not show anymore" | **proposed wording**<br>REQ "It is shown when the application starts, with a "do not show anymore" checkbox, and an "Accept" button blocks the application until it is accepted."<br>ANSWER Q3 | the label of the checkbox of the disclaimer (TX1) |  |  (History: 1) |
| TX3 | "Accept" | given words<br>REQ "It is shown when the application starts, with a "do not show anymore" checkbox, and an "Accept" button blocks the application until it is accepted." | the button of the disclaimer (TX1); it "blocks the application until it is accepted" (REQUIREMENTS.md, line 11) |  | validated |
| TX4 | "Are you certain that you correctly check everything (need I remind you that your life depend on it)?" | given words<br>REQ "When the diver is done, before marking the checklist as complete, we need to have a big button that forces the question "Are you certain that you correctly check everything (need I remind you that your life depend on it)?". When the user click it, we mark the checklist at completed." | the final question, before the checklist is marked as completed (REQUIREMENTS.md: "When the diver is done, before marking the checklist as complete, we need to have a big button that forces the question"); written above the buttons of the final confirmation (answer to Q12: "written above the buttons of the final confirmation") | Q4, Q16 |  (History: 1) |
| TX5 | "Always perform a bubble check" | given words<br>REQ "When the checklist is validated, we show these 2 lines, for every CCR: "Always perform a bubble check" and "Always know your PO2"." | when the checklist is validated (REQUIREMENTS.md: "When the checklist is validated, we show these 2 lines, for every CCR"), first of the two closing lines; not after an abort (REQUIREMENTS.md: "The two lines above are not shown after an abort."); not when a scanned sheet or a past checklist typed by hand is validated (answer to Q11: "no (it's a past sheet so the dive either happened or not but it's in the past, the exception is if the manual sheet is dated from the same day)"); to which sheets the exception "the exception is if the manual sheet is dated from the same day" applies is ? (Q15) | Q15, Q14 |  (History: 1) |
| TX6 | "Always know your PO2" | given words<br>REQ "When the checklist is validated, we show these 2 lines, for every CCR: "Always perform a bubble check" and "Always know your PO2"." | when the checklist is validated (REQUIREMENTS.md: "When the checklist is validated, we show these 2 lines, for every CCR"), second of the two closing lines; not after an abort (REQUIREMENTS.md: "The two lines above are not shown after an abort."); not when a scanned sheet or a past checklist typed by hand is validated (answer to Q11, written on TX5: "no (it's a past sheet so the dive either happened or not but it's in the past, the exception is if the manual sheet is dated from the same day)"); to which sheets the exception "the exception is if the manual sheet is dated from the same day" applies is ? (Q15) | Q15, Q14 |  (History: 1) |
| TX7 | "Aborted / Do not dive" | given words<br>REQ "A checklist can also end with an "Aborted / Do not dive" outcome." | the name of the outcome; a button of the final confirmation, offered first when the checklist has a critical warning (REQUIREMENTS.md: "the final confirmation says so and offers "Aborted / Do not dive" first"; plan, default P12: "Its buttons are named after the outcome"); where else it is shown is ? (Q6) | Q6, Q5 | I think it's the only place |
| TX8 | "Draft, not validated: do not use it for a dive" | **proposed wording**<br>REQ "On a unit that I have not validated yet, the application shows a visible notice, for example "Draft, not validated: do not use it for a dive"." | a visible notice on a unit that Arnaud has not validated yet, in the builds for the testers (plan, A32 (c): "on a unit he has not validated yet, a test build shows a visible notice that it is a draft and must not be used for a dive"); on which screens is ? (Q7) | Q7, Q5 | I'm not sure |
| TX9 | "This translation was not checked by a human diver." | **proposed wording**<br>REQ "I validate the English and the French; the other languages are reviewed by independent agents, and the application says in those languages that the translation was not checked by a human diver." | only in Spanish, German and Polish (plan, A29 (c): "the application says, in Spanish, German and Polish, that the translation was not checked by a human diver"); where and when: answer to Q8, "A warning when the user select the language. If we use its phone language, a dismissible toast inside the application on the main screen."; whether the toast is shown again after it is dismissed, and the form of the warning shown when the language is selected, is ? (Q17) | Q17, Q5 |  (History: 1) |
| TX10 | "The linearity worksheet assumes a correct calibration of the O2 sensors." | **proposed wording**<br>REQ "A warning saying that the linearity worksheet assumes a correct calibration of the O2 sensors is enough." | a warning shown with the linearity worksheet; with which worksheets and tables is ? (Q9) | Q9, Q5 | With every linearity worksheet we display. I'm thinking of a small line below the table. |
| TX11 | "This result is the linearity of the cell up to 1.0 bar at the surface. It is not a proof that the cell will read a setpoint of 1.2 or 1.3 correctly during the dive: current limiting cannot be checked before the dive." | **proposed wording**<br>REQ "The application presents the result as the linearity of the cell up to 1.0 bar at the surface. It is not a proof that the cell will read a setpoint of 1.2 or 1.3 correctly during the dive: current limiting cannot be checked before the dive (`docs/step-3/report.md`, 4.6)." | with the result of each linearity worksheet; whether also with the tables of the FX CCR is ? (Q9) | Q9, Q5 | yes |
| TX12 | "The manufacturer's manual forbids any re-use of the absorbent." | **proposed wording**<br>REQ "The JJ and FX CCR manuals forbid any re-use of the absorbent (JJ: "Soda lime that has already been used must never be used for another dive."). Their checklists keep the scrubber time field, with a warning saying so." | with the scrubber time field of the JJ and FX CCR checklists | Q10 | validated |
| TX13 | "This part of the screen could not be shown." | **proposed wording** | ? (Q13); no sentence of REQUIREMENTS.md and no answer of Arnaud asks for this text or says when it is shown: it was written by an agent in milestone M0, whose code shows it in a release build in place of a part of a screen that failed to be built (question U8) | Q13, Q5 | Where and why would it be shown? |

## Questions for Arnaud: still open (11)

### Q4 (about TX4)

On TX4 you wrote: "Text validated (although I wonder if the correct spelling is not "depends" in that case?), written above the buttons of the final confirmation." You asked about "depends": in English the verb takes an "s" after "your life", so "your life depends on it" is the correct spelling. The first version of this question also asked about "check" and "checked". Which text do you want: (a) as written; (b) with "depends" only; (c) with "checked" and "depends": "Are you certain that you correctly checked everything (need I remind you that your life depends on it)?" If the text changes, is line 171 of REQUIREMENTS.md corrected the same way?
- REQ "Are you certain that you correctly check everything (need I remind you that your life depend on it)?"
- REQ "the spelling mistakes of the paper forms are corrected."
- Arnaud: 

### Q5 (about TX7, TX8, TX9, TX10, TX11, TX13)

The plan names five texts for this sheet (gate 1: the disclaimer, the warning on the linearity worksheet, the warning on re-used absorbent, the final question, the two closing lines). TX7, TX8, TX9 and TX13 are not among them. Gate 1 names one warning on the linearity worksheet and the sheet has two texts for it, TX10 and TX11: the sheet does not choose which one gate 1 means. Do you validate these texts here, line by line? This is question F7 of the general list.
- Waits for F7
- Arnaud: 

### Q6 (about TX7)

On TX7 you wrote: "I think it's the only place" REQUIREMENTS.md names two other moments: the diver "can abort at any moment", with "a second confirmation"; and an aborted checklist "is kept in the history". Which words are shown (a) on the control that aborts a checklist and on its second confirmation; (b) on an aborted checklist in the list of past checklists: "Aborted / Do not dive", or other words? Other words would come to you as new texts on this sheet.
- REQ "The diver can abort at any moment. A second confirmation is a must have, to avoid aborting by mistake, and a reason can be given (optional)."
- REQ "An aborted checklist is kept in the history and is immutable like a completed one."
- Arnaud: 

### Q7 (about TX8)

On TX8 you wrote: "I'm not sure" Is your doubt about the screens, about the words of the notice, or both? For the screens, yes or no for each place: (a) the screen of the unit; (b) the top of every checklist of that unit while it runs; (c) the reminders of that unit; (d) the past checklists of that unit, in the list and when one is opened.
- REQ "On a unit that I have not validated yet, the application shows a visible notice, for example "Draft, not validated: do not use it for a dive"."
- Arnaud: 

### Q9 (about TX10, TX11)

On TX10 you wrote: "With every linearity worksheet we display. I'm thinking of a small line below the table." On TX11 you wrote: "yes" Four points are left. (a) The FX CCR has two tables that compare expected and measured values, with a tolerance and not a percentage (line 127). Is TX10 shown with these tables too? (b) Your "yes" on TX11: yes to which: (1) TX11 is also shown with the tables of the FX CCR; (2) you validate this text here; (3) both? (c) "I'm thinking of a small line below the table": is that decided for TX10? (d) Your sentence calls TX10 "A warning": plain text, or the colour of a level (blue for an info, orange for a warning, line 89)?
- REQ "The FX CCR notes that the calculation must be adjusted when the oxygen is less than 100%: the application does not ask for the oxygen purity and does not adjust, the diver needs to know that."
- REQ "A warning saying that the linearity worksheet assumes a correct calibration of the O2 sensors is enough."
- REQ "The FX CCR tables add a PO2 table, a tolerance (+/- 2 mV, +/- 0.05) instead of a percentage, and a row after calibration."
- REQ "Where both readings exist, the linearity is computed."
- REQ "there are three levels, info (in blue for example), warning (in orange) and critical warning (in red)."
- Arnaud: 

### Q10 (about TX12)

On TX12 you wrote: "validated" (a) So TX12 is shown on both the JJ and the FX CCR, and no sentence of their manuals is shown in its place: yes or no? The JJ manual (jj-manual-3.04, page 23, section 4.12): "IMPORTANT: Soda lime that has already been used must never be used for another dive." The FX CCR manual (fx-manual-2025.1, PDF page 43, section 5.1.1, box "IMPORTANT:"): "Any sorbent that has already been used must never be used for another dive!" Both are verified claims of docs/step-3/evidence/claims.json (slugs jj-ccr and fx-ccr, also in docs/step-3/evidence/jj-ccr.md and fx-ccr.md); neither manual is in the repository. A sentence of a manual would go on the unit sheet, not here. (b) Your sentence also calls this text "a warning": plain text, or the colour of a level (blue for an info, orange for a warning, line 89)?
- REQ "The JJ and FX CCR manuals forbid any re-use of the absorbent (JJ: "Soda lime that has already been used must never be used for another dive.")."
- REQ "Their checklists keep the scrubber time field, with a warning saying so."
- REQ "there are three levels, info (in blue for example), warning (in orange) and critical warning (in red)."
- Arnaud: 

### Q13 (about TX13)

On TX13 you wrote: "Where and why would it be shown?" Where: anywhere in the application, in place of one part of a screen. Why: a bug of ours. Example: on a statistics screen, the code that builds one chart fails. Without this text, a release build shows an empty grey area in place of the chart. With it, the diver reads this sentence in place of the chart, the rest of the screen still works, and the error is written in the local log. It is never shown when the code has no bug. Do you keep the sentence with these words, change the words, or show nothing but the grey area? U8 of your list names this text.
- Arnaud: 

### Q14 (about TX5, TX6)

On TX6 you wrote: "validated ("Always know your PO2!")" Your line has an exclamation mark; line 172 of REQUIREMENTS.md has none: "Always know your PO2". Does the line end with "!"? And "Always perform a bubble check": with "!" or without?
- REQ "When the checklist is validated, we show these 2 lines, for every CCR: "Always perform a bubble check" and "Always know your PO2"."
- Arnaud: 

### Q15 (about TX5, TX6)

On TX5 you wrote: "no (it's a past sheet so the dive either happened or not but it's in the past, the exception is if the manual sheet is dated from the same day)" Two points on the exception. (a) "dated from the same day": the same day as what: the day the sheet is entered in the application, or another day? (b) "the manual sheet": a past checklist typed by hand, a scanned paper sheet, or both?
- REQ "The scan basically pre-fills a new checklist that needs to be validated by the user."
- REQ "The date needs to be changeable by hand (it is a pre-filled editable field) in case the diver wants to add its past checklist manually."
- Arnaud: 

### Q16 (about TX4)

Your answer to Q12 puts the question above the buttons of the final confirmation. Default P11 of the plan, which you accepted with the plan, said: "The big button shows the question of CHK-10; a second touch completes. No press-and-hold, no delay." (CHK-10 is your question.) Your answer replaces its first part. Default P12 names the buttons of the final confirmation "Mark as completed" and "Aborted / Do not dive". REQUIREMENTS.md asks for "a big button that forces the question". (a) Which button is the big button, and which words are on it? (b) Does "a second touch completes" still hold?
- REQ "we need to have a big button that forces the question"
- ANSWER P11
- ANSWER P12
- Arnaud: 

### Q17 (about TX9)

On TX9 you wrote: "A warning when the user select the language. If we use its phone language, a dismissible toast inside the application on the main screen." Three points are left. (a) Once the diver has dismissed the toast, is it shown again at the next start of the application, or never again? (b) The warning shown when the language is selected: a line of text under the choice, or a window that the diver must close? (c) "A warning": plain text, or the colour of a level (blue for an info, orange for a warning, line 89)? The toast exists only if the application can use the language of the phone: that is U1 of your list, still open.
- REQ "I validate the English and the French; the other languages are reviewed by independent agents, and the application says in those languages that the translation was not checked by a human diver."
- REQ "English by default, with translations for French, Spanish, German and Polish."
- REQ "there are three levels, info (in blue for example), warning (in orange) and critical warning (in red)."
- Arnaud: 

## Questions for Arnaud: answered (6)

| Question | About | His answer |
|---|---|---|
| Q1 | TX1 | Keep all of them. I think it's enough. |
| Q2 | TX1 | See my answer in TX1 |
| Q3 | TX2 | "validated but with a majuscule to "do" => "Do not show anymore" (the rule is true for the whole application: a sentence always starts with a majuscule)" (written on TX2, 2026-12-05) |
| Q8 | TX9 | "A warning when the user select the language. If we use its phone language, a dismissible toast inside the application on the main screen." (written on TX9, 2026-12-05) |
| Q11 | TX5, TX6 | "no (it's a past sheet so the dive either happened or not but it's in the past, the exception is if the manual sheet is dated from the same day)" (written on TX5, 2026-12-05) |
| Q12 | TX4 | "Text validated (although I wonder if the correct spelling is not "depends" in that case?), written above the buttons of the final confirmation." (written on TX4, 2026-12-05) |
