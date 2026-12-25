# Content sheet: Application texts

- Sheet: application texts
- Format: 3
- Version: 1
- Last numbers: TX687 Q27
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
- Shown: only in Spanish, German and Polish (plan, A29 c); the application follows the language of the phone (REQUIREMENTS.md, line 38, and Q17); when the diver selects the language: a line of text under the choice, in the colour of the info level (Q8, Q17); when the language of the phone is used: a toast that the diver can dismiss, on the main screen (Q8); the toast is blue (Q21); once dismissed, it never comes back (Q21); also on the disclaimer, above its text, in Spanish, German and Polish, with no button (decision D122 (e) of the main session)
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

## Interface texts

### Text TX20
- Key: applicationName
- Text: "Universal CCR Checklist"
  - Origin: REQ "the application is called "Universal CCR Checklist"."
- Shown: Start: the title in the bar of the disclaimer, shown when the application starts; also the title that the application gives to the system for itself; also the heading at the top of the About screen of the application, opened from the last row of the settings. It is not the title of the home screen, which is homeTitle (decision D53 (g)).
- Arnaud: ok (chat, 2026-12-25)

### Text TX21
- Key: dataFailureTitle
- Text: "The checklists cannot be opened"
  - Origin: PROPOSED
- Shown: Start: the title of the screen that stands in place of a screen when the data of the application could not be opened, upgraded or seeded, under an error icon and above dataFailureText; at start it stands in place of the home screen, and it stands in place of any other screen that reads the diver's data when that data is not opened (the screens of the units and of the cells, the levels, the past checklists, a checklist being run, the closing screens, the reminder lists and the About tab of a list).
- Arnaud: ok (chat, 2026-12-25)

### Text TX22
- Key: dataFailureText
- Text: "The application could not open its data. Nothing was deleted."
  - Origin: PROPOSED
- Shown: Start: the sentence under dataFailureTitle, on the same screen and in the same cases; also alone, in a box, on the settings screen in place of the name of the diver, the units and Metric or Imperial when the data could not be opened (the theme and the language stay usable there); also alone in the dialog of a level opened from the levels screen when the data could not be opened, with its cancel button.
- Arnaud: ok (chat, 2026-12-25)

### Text TX23
- Key: homeLoading
- Text: "Opening the checklists…"
  - Origin: PROPOSED
- Shown: Home: under a spinner, in place of the home screen while its first read runs, at start.
- Arnaud: ok (chat, 2026-12-25)

### Text TX24
- Key: homeEmpty
- Text: "No checklist is installed."
  - Origin: PROPOSED
- Shown: Home: under the heading homeChecklistsHeader when the application ships no model, so that no model and no list is listed there.
- Arnaud: ok (chat, 2026-12-25)

### Text TX25
- Key: homeNameNotDecided
- Text: "Name not decided yet"
  - Origin: PROPOSED
- Shown: Home: in place of the name of a model that its content sheet leaves undecided: as the heading of the model among the checklists of the application, and on the card of a unit of that model. Also in place of a name left undecided on other screens: the name of a model in the list of units of the settings, on the archived units, on the screen of a unit and in the creation of a unit; the name of a cell type on the card of a unit, on the screen of a unit, on the cell screens and as the name of a group of the levels screen; the name of a hardware option on the screen of a unit, in its correction and in the creation of a unit.
- Arnaud: ok (chat, 2026-12-25)

### Text TX26
- Key: homeTitleNotDecided
- Text: "Title not decided yet"
  - Origin: PROPOSED
- Shown: Home: in place of the title of a list that its content sheet leaves undecided: on the row of the list among the checklists of the application, in the start buttons (runStartList, runStartListOn) and in the lines of the checklist in progress (runStartInProgress, runStartInProgressHere, runStartInProgressElsewhere, runStartRefusedInProgress). Also the title of the About tab of such a list, the title of such a reminder list on its screen, and the label of its button on the screen of a unit.
- Arnaud: ok (chat, 2026-12-25)

### Text TX27
- Key: homeKindChecklist
- Text: "Checklist"
  - Origin: PROPOSED
  - Origin: REQ "All the pre-entry lists (O2ptima Preflight, rEvo pre-jump check, JJ 9.2, FX CCR pre-jump drill) are shown as a reminder too, not as checklists to run just before entering the water, in the first version."
- Shown: Home: under the title of a list among the checklists of the application, when that list is a checklist that is run; the screen reader reads it after the title. Also on the About tab of the list, under its title.
- Arnaud: ok (chat, 2026-12-25)

### Text TX28
- Key: homeKindReminder
- Text: "Reminder"
  - Origin: PROPOSED
  - Origin: REQ "All the pre-entry lists (O2ptima Preflight, rEvo pre-jump check, JJ 9.2, FX CCR pre-jump drill) are shown as a reminder too, not as checklists to run just before entering the water, in the first version."
- Shown: Home: under the title of a list among the checklists of the application, when that list is a reminder list; the screen reader reads it after the title. Also on the About tab of the list, under its title.
- Arnaud: ok (chat, 2026-12-25)

### Text TX29
- Key: homeKindNotDecided
- Text: "Checklist or reminder: not decided yet"
  - Origin: PROPOSED
- Shown: Home: under the title of a list among the checklists of the application, when its content sheet leaves undecided whether it is a checklist or a reminder; the screen reader reads it after the title. Also on the About tab of the list, under its title.
- Arnaud: ok (chat, 2026-12-25)

### Text TX30
- Key: homeOpenSettings
- Text: "Settings"
  - Origin: PROPOSED
  - Origin: REQ "Settings with the user's name, its owned CCR units and default one (if only one unit is owned it is the default one), the possibility to select dark/light/system mode, the units (Metric / Imperial) and the language."
- Shown: Home: the tooltip of the button with a gear icon in the bar of the home screen, also what the screen reader reads for it; a touch opens the settings.
- Arnaud: ok (chat, 2026-12-25)

### Text TX31
- Key: homeTitle
- Text: "CCR Checklist"
  - Origin: REQ "The name under the icon is "CCR Checklist"."
- Shown: Home: the title in the bar of the home screen, the name under the icon (REQUIREMENTS.md, line 33; decision D53 (g)).
- Arnaud: ok (chat, 2026-12-25)

### Text TX32
- Key: homeUnitsHeader
- Text: "Your units"
  - Origin: PROPOSED
- Shown: Home: the heading above the units of the diver, under the checklist in progress and the notice on translations when they are shown.
- Arnaud: ok (chat, 2026-12-25)

### Text TX33
- Key: homeNoUnit
- Text: "No unit yet."
  - Origin: PROPOSED
- Shown: Home: under homeUnitsHeader when the diver has no unit that is not archived; the button homeAddUnit follows.
- Arnaud: ok (chat, 2026-12-25)

### Text TX34
- Key: homeAddUnit
- Text: "Add a unit"
  - Origin: PROPOSED
- Shown: Home: the button under the units that opens the creation of a unit, filled when the diver has no unit and outlined otherwise. Also the title in the bar of the screen that creates a unit.
- Arnaud: ok (chat, 2026-12-25)

### Text TX35
- Key: runStartHeader
- Text: "Checklists"
  - Origin: PROPOSED
- Shown: Home: not on the home screen itself: on the screen of a unit, the heading of the section of its checklists, above the buttons that start or continue a checklist and the button runStartPastChecklists.
- Arnaud: ok (chat, 2026-12-25)

### Text TX36
- Key: runStartList
- Text: "Start {title}"
  - Origin: PROPOSED
  - Origin: REQ "start a checklist process (process can be started for any units defined, but uses the `default` one by default)"
- Shown: Home: a button for each list that can be started on the default unit, under the card of the default unit, while no checklist is in progress; a touch starts the checklist on that unit and opens it at once. Also on the screen of a unit, one button for each list that can be started on that unit, while no checklist is in progress. While the start runs, the button shows runStartStarting.
- Placeholder {title}: the title of the list, from the shipped file of the list, in the language of the application; homeTitleNotDecided when its sheet leaves the title undecided
- Arnaud: ok (chat, 2026-12-25)

### Text TX37
- Key: runStartListOn
- Text: "Start {title} on {unit}"
  - Origin: PROPOSED
- Shown: Home: not drawn: what the screen reader reads for a button runStartList, on the home screen and on the screen of a unit.
- Placeholder {title}: the title of the list, from the shipped file of the list, in the language of the application; homeTitleNotDecided when its sheet leaves the title undecided
- Placeholder {unit}: the name that the diver gave the unit on which the button starts the checklist
- Arnaud: ok (chat, 2026-12-25)

### Text TX38
- Key: runStartStarting
- Text: "Starting…"
  - Origin: PROPOSED
- Shown: Home: in place of the label of a button runStartList while its start runs, beside an hourglass icon; the button then takes no touch. On the home screen and on the screen of a unit.
- Arnaud: ok (chat, 2026-12-25)

### Text TX39
- Key: runStartInProgress
- Text: "Checklist in progress: {title}, {unit}, {date}"
  - Origin: PROPOSED
  - Origin: REQ "One checklist at a time: a diver should be focused on the current checklist, so there is never more than one checklist in progress."
- Shown: Home: at the top of the home screen while a checklist is in progress, above the button runStartContinue; no start button is shown then.
- Placeholder {title}: the title of the list of the checklist in progress, from the copy of the list kept with that checklist; runTitle when that copy cannot be read, homeTitleNotDecided when its sheet leaves the title undecided
- Placeholder {unit}: the name that the diver gave the unit of the checklist in progress
- Placeholder {date}: the date of the checklist in progress, as YYYY-MM-DD
- Arnaud: ok (chat, 2026-12-25)

### Text TX40
- Key: runStartContinue
- Text: "Continue the checklist"
  - Origin: PROPOSED
  - Origin: REQ "When a checklist is reopened after a long pause, the earlier ticks stay as they are, and it reopens where it was left."
- Shown: Home: the button under runStartInProgress at the top of the home screen; a touch opens the checklist in progress where it was left. Also on the screen of the unit of the checklist in progress, under runStartInProgressHere.
- Arnaud: ok (chat, 2026-12-25)

### Text TX41
- Key: runStartInProgressHere
- Text: "A checklist is in progress on this unit: {title}, {date}."
  - Origin: PROPOSED
  - Origin: REQ "One checklist at a time: a diver should be focused on the current checklist, so there is never more than one checklist in progress."
- Shown: Home: not on the home screen: on the screen of the unit on which a checklist is in progress, in the section of its checklists, in place of the start buttons, above runStartContinue.
- Placeholder {title}: the title of the list of the checklist in progress, from the copy of the list kept with that checklist; runTitle when that copy cannot be read, homeTitleNotDecided when its sheet leaves the title undecided
- Placeholder {date}: the date of the checklist in progress, as YYYY-MM-DD
- Arnaud: ok (chat, 2026-12-25)

### Text TX42
- Key: runStartInProgressElsewhere
- Text: "A checklist is in progress on {unit}: {title}, {date}. It must be completed, aborted or cancelled before another one starts."
  - Origin: PROPOSED
  - Origin: REQ "A checklist in progress must be completed, aborted or cancelled before another one is started."
- Shown: Home: not on the home screen: on the screen of a unit while a checklist is in progress on another unit, in the section of its checklists, in place of the start buttons, above runStartOpenInProgress.
- Placeholder {unit}: the name that the diver gave the unit of the checklist in progress
- Placeholder {title}: the title of the list of the checklist in progress, from the copy of the list kept with that checklist; runTitle when that copy cannot be read, homeTitleNotDecided when its sheet leaves the title undecided
- Placeholder {date}: the date of the checklist in progress, as YYYY-MM-DD
- Arnaud: ok (chat, 2026-12-25)

### Text TX43
- Key: runStartOpenInProgress
- Text: "Open the checklist in progress"
  - Origin: PROPOSED
- Shown: Home: a button under runStartRefusedInProgress, when a start was refused because a checklist is in progress, on the home screen and on the screen of a unit; also on the screen of a unit under runStartInProgressElsewhere. A touch opens the checklist in progress.
- Arnaud: ok (chat, 2026-12-25)

### Text TX44
- Key: runStartRefusedInProgress
- Text: "The checklist did not start: a checklist is in progress on {unit}: {title}, {date}. It must be completed, aborted or cancelled before another one starts."
  - Origin: PROPOSED
  - Origin: REQ "A checklist in progress must be completed, aborted or cancelled before another one is started."
- Shown: Home: in a box under the button runStartList whose start was refused, on the home screen (under the default unit) and on the screen of a unit; nothing was written; said when the start is refused because a checklist is in progress, above the button runStartOpenInProgress.
- Placeholder {unit}: the name that the diver gave the unit of the checklist in progress
- Placeholder {title}: the title of the list of the checklist in progress, from the copy of the list kept with that checklist; runTitle when that copy cannot be read, homeTitleNotDecided when its sheet leaves the title undecided
- Placeholder {date}: the date of the checklist in progress, as YYYY-MM-DD
- Arnaud: ok (chat, 2026-12-25)

### Text TX45
- Key: runStartRefusedCells
- Text: "The checklist did not start: on {date}, {positions}. A checklist starts only when each cell position of the unit holds exactly one cell installed on the date of the checklist: enter or correct the cells first."
  - Origin: PROPOSED
- Shown: Home: in a box under the button runStartList whose start was refused, on the home screen (under the default unit) and on the screen of a unit; nothing was written; said when the start is refused for the cells of the unit (decision D61 (a)), above the button runStartOpenUnit on the home screen and above the button runStartShowCells on the screen of a unit.
- Placeholder {date}: the date for which the refused checklist was asked, as YYYY-MM-DD
- Placeholder {positions}: one text for each position that the refusal names, in order (runStartCellNone, runStartCellSeveral or runStartCellOther), joined by a comma and a space
- Arnaud: ok (chat, 2026-12-25)

### Text TX46
- Key: runStartCellNone
- Text: "position {position} has no cell installed"
  - Origin: PROPOSED
- Shown: Home: inside runStartRefusedCells, for a position where no cell is installed on the date of the checklist; on the home screen and on the screen of a unit.
- Placeholder {position}: the number of the cell position that the refusal names, from 1
- Arnaud: ok (chat, 2026-12-25)

### Text TX47
- Key: runStartCellSeveral
- Text: "position {position} has {count, plural, other{{count} cells}} installed"
  - Origin: PROPOSED
- Shown: Home: inside runStartRefusedCells, for a position where several cells are installed on the date of the checklist; on the home screen and on the screen of a unit.
- Placeholder {position}: the number of the cell position that the refusal names, from 1
- Placeholder {count}: the number of cells that the refusal names at that position, installed there on the date of the checklist
- Arnaud: ok (chat, 2026-12-25)

### Text TX48
- Key: runStartCellOther
- Text: "position {position} holds another cell than the one its values point to"
  - Origin: PROPOSED
- Shown: Home: inside runStartRefusedCells, for a position whose one cell is not the cell that values of the checklist point to; the runs repository gives that case only when the checklist already has values about cells, and a start has none, so the code that shows it under a start button is not expected to be reached.
- Placeholder {position}: the number of the cell position that the refusal names, from 1
- Arnaud: ok (chat, 2026-12-25)

### Text TX49
- Key: runStartOpenUnit
- Text: "Open the unit"
  - Origin: PROPOSED
- Shown: Home: a button under runStartRefusedCells on the home screen; a touch opens the screen of the unit, where its cells are entered or corrected.
- Arnaud: ok (chat, 2026-12-25)

### Text TX50
- Key: runStartShowCells
- Text: "Show the cells"
  - Origin: PROPOSED
- Shown: Home: not on the home screen: on the screen of a unit, a button under runStartRefusedCells; a touch moves the screen to the cells of the unit, by position.
- Arnaud: ok (chat, 2026-12-25)

### Text TX51
- Key: runStartRefusedArchived
- Text: "The checklist did not start: this unit is archived."
  - Origin: PROPOSED
- Shown: Home: in a box under the button runStartList whose start was refused, on the home screen (under the default unit) and on the screen of a unit; nothing was written; said when the start is refused because the unit is archived.
- Arnaud: ok (chat, 2026-12-25)

### Text TX52
- Key: runStartRefusedRetired
- Text: "The checklist did not start: this version of the application no longer ships it."
  - Origin: PROPOSED
- Shown: Home: in a box under the button runStartList whose start was refused, on the home screen (under the default unit) and on the screen of a unit; nothing was written; said when the start is refused because the installed application no longer ships the list.
- Arnaud: ok (chat, 2026-12-25)

### Text TX53
- Key: runStartRefusedGone
- Text: "The checklist did not start: this unit or this checklist no longer exists."
  - Origin: PROPOSED
- Shown: Home: in a box under the button runStartList whose start was refused, on the home screen (under the default unit) and on the screen of a unit; nothing was written; said when the start is refused because the unit or the list no longer exists.
- Arnaud: ok (chat, 2026-12-25)

### Text TX54
- Key: runStartNone
- Text: "No checklist can be started on this unit."
  - Origin: PROPOSED
- Shown: Home: not on the home screen: on the screen of a unit, in the section of its checklists, when no list can be started on the unit and no checklist is in progress.
- Arnaud: ok (chat, 2026-12-25)

### Text TX55
- Key: runStartReadFailed
- Text: "The checklists of this unit could not be read."
  - Origin: PROPOSED
- Shown: Home: not on the home screen: on the screen of a unit, in a box in place of the section of its checklists when they could not be read, or when the data could not be opened; the button commonTryAgain follows.
- Arnaud: ok (chat, 2026-12-25)

### Text TX56
- Key: runStartUnitsWhy
- Text: "Before the first checklist, choose Metric or Imperial: depths and weights are typed and shown in the units of this setting. It can be changed later in the settings."
  - Origin: PROPOSED
  - Origin: REQ "a setting, Metric or Imperial."
  - Origin: REQ "the Imperial setting only changes depths to feet and weights to pounds (lb)."
- Shown: Home: in the dialog titled settingsMeasurementHeader, above its two buttons settingsMetric and settingsImperial, when a start button runStartList is touched on the home screen or on the screen of a unit while Metric or Imperial is not chosen yet (decision D65 (f)); the choice is saved, then the checklist starts; leaving the dialog starts nothing.
- Arnaud: ok (chat, 2026-12-25)

### Text TX57
- Key: runStartPastChecklists
- Text: "Past checklists"
  - Origin: PROPOSED
  - Origin: REQ "List past checklists: each element of the list is clickable and shows a read-only representation of the checklist."
- Shown: Home: not on the home screen: on the screen of a unit, the last button of the section of its checklists; a touch opens the list of the past checklists of the unit.
- Arnaud: ok (chat, 2026-12-25)

### Text TX58
- Key: homeDefaultUnit
- Text: "Default unit"
  - Origin: PROPOSED
  - Origin: REQ "its owned CCR units and default one (if only one unit is owned it is the default one)"
- Shown: Home: on the card of the default unit, under its name and its model; the screen reader reads it with the card. Also in the list of units of the settings, under the default unit.
- Arnaud: ok (chat, 2026-12-25)

### Text TX59
- Key: homeOpenUnit
- Text: "Open the unit"
  - Origin: PROPOSED
- Shown: Home: not drawn: what the screen reader says that a touch on the card of a unit does (it opens the screen of the unit). Also on each unit of the screen of the archived units.
- Arnaud: ok (chat, 2026-12-25)

### Text TX60
- Key: homeModelNotReadable
- Text: "Model cannot be read"
  - Origin: PROPOSED
- Shown: Home: on the card of a unit, in place of the name of its model, when the installed application can no longer read that model (decision D43 (t)). Also in the list of units of the settings, on the archived units and on the screen of the unit.
- Arnaud: ok (chat, 2026-12-25)

### Text TX61
- Key: homeCellLine
- Text: "Cell {position} · {type}"
  - Origin: PROPOSED
- Shown: Home: on the card of a unit, the line of a cell that has a warning to show, above its warnings; the screen reader reads it with the card. Also the row of each installed cell on the screen of a unit, the heading of the screen of a cell, and the line of the cell on the screens that change and remove a cell.
- Placeholder {position}: the number of the cell position, from 1
- Placeholder {type}: the name of the cell type of the cell, from the shipped cell types; homeCellTypeNotShipped when the application no longer ships that type, homeNameNotDecided when its sheet leaves the name undecided
- Arnaud: ok (chat, 2026-12-25)

### Text TX62
- Key: homeCellNotEntered
- Text: "Cell {position}: not entered"
  - Origin: PROPOSED
- Shown: Home: on the card of a unit, a neutral line for each position where no cell is entered, when at least one other position of the unit holds a cell (a unit with none of its cells entered shows homeCellsNotEntered in place of these lines). Also on the screen of a unit, above the button that enters the cell of that position, under the same condition; on an archived unit for each empty position.
- Placeholder {position}: the number of the cell position, from 1
- Arnaud: ok (chat, 2026-12-25)

### Text TX63
- Key: homeCellTypeNotShipped
- Text: "Cell type no longer shipped"
  - Origin: PROPOSED
- Shown: Home: inside homeCellLine on the card of a unit, in place of the name of a cell type that the installed application no longer ships. Also on the screen of a unit, on the cell screens, and as the name of a group of the levels screen.
- Arnaud: ok (chat, 2026-12-25)

### Text TX64
- Key: homeChecklistsHeader
- Text: "Checklists of the application"
  - Origin: PROPOSED
- Shown: Home: the heading under the units and the button homeAddUnit, above the models and the lists that the application ships, each list row opening its About tab.
- Arnaud: ok (chat, 2026-12-25)

### Text TX65
- Key: homeReadFailed
- Text: "Your units could not be read."
  - Origin: PROPOSED
- Shown: Home: in place of the home screen when the data opened but could not be read, with the button commonTryAgain.
- Arnaud: ok (chat, 2026-12-25)

### Text TX66
- Key: homeCellsNotEntered
- Text: "None of the cells of this unit is entered."
  - Origin: PROPOSED
  - Origin: ANSWER GENERAL R10
- Shown: Home: on the card of a unit that has none of its cells entered: the sentence of a critical warning, in a red box, after the word of its level (warningLine), in place of the lines of its positions. Also on the screen of that unit, under the heading of its cells. Not on an archived unit, and not on a unit with only some of its cells entered (follow-up FU3). It blocks nothing and nothing of it is recorded.
- Arnaud: ok (chat, 2026-12-25)

### Text TX67
- Key: translationNoticeHide
- Text: "Hide this notice"
  - Origin: PROPOSED
  - Origin: ANSWER Q8
  - Origin: ANSWER Q21
- Shown: Home: the button of the notice on translations (translationNotice, TX9), at the top of the home screen when the application follows the language of the phone into Spanish, German or Polish; once touched, the notice never comes back, also after a change of language (decision D40 (m)).
- Arnaud: ok (chat, 2026-12-25)

### Text TX68
- Key: aboutTitle
- Text: "About"
  - Origin: PROPOSED
  - Origin: REQ "The version is only shown in an "About" or "Info" tab of the checklist."
- Shown: About: the title in the bar of the About tab of a list, opened by a touch on the row of the list among the checklists of the application on the home screen (decision D86 (c)).
- Arnaud: ok (chat, 2026-12-25)

### Text TX69
- Key: aboutLoading
- Text: "Opening the list…"
  - Origin: PROPOSED
- Shown: About: under a spinner on the About tab of a list while it is first read.
- Arnaud: ok (chat, 2026-12-25)

### Text TX70
- Key: aboutReadFailed
- Text: "This list could not be read."
  - Origin: PROPOSED
- Shown: About: on the About tab of a list when the data opened but the list could not be read, with the button commonTryAgain.
- Arnaud: ok (chat, 2026-12-25)

### Text TX71
- Key: aboutGone
- Text: "This list is no longer in the application."
  - Origin: PROPOSED
- Shown: About: on the About tab of a list that the installed application no longer ships; nothing else is shown and nothing can be tried again (decision D48 (d)).
- Arnaud: ok (chat, 2026-12-25)

### Text TX72
- Key: aboutVersion
- Text: "Version {version}"
  - Origin: PROPOSED
  - Origin: REQ "The version is only shown in an "About" or "Info" tab of the checklist."
- Shown: About: on the About tab of a list, under its kind and the draft notice when it is shown; the only screen that shows the version of a list.
- Placeholder {version}: our own version of the list, the whole number of the key version of the list in its file, written as plain digits
- Arnaud: ok (chat, 2026-12-25)

### Text TX73
- Key: aboutMadeFromHeader
- Text: "Made from these documents"
  - Origin: PROPOSED
  - Origin: REQ "That tab also names the manufacturer's document and revision the checklist was made from."
- Shown: About: on the About tab of a list, the heading under its version, above the documents that the list was made from.
- Arnaud: ok (chat, 2026-12-25)

### Text TX74
- Key: aboutRevision
- Text: "Revision: {revision}"
  - Origin: PROPOSED
  - Origin: REQ "That tab also names the manufacturer's document and revision the checklist was made from."
- Shown: About: on the About tab of a list, under the name of each document that the list was made from, when its file gives a revision; the screen reader reads it with the name.
- Placeholder {revision}: the revision of the document, as the file of the list gives it
- Arnaud: ok (chat, 2026-12-25)

### Text TX75
- Key: aboutNoRevision
- Text: "This document prints no revision."
  - Origin: PROPOSED
  - Origin: REQ "That tab also names the manufacturer's document and revision the checklist was made from."
- Shown: About: on the About tab of a list, under the name of a document that the list was made from, when its file says that the document prints no revision.
- Arnaud: ok (chat, 2026-12-25)

### Text TX76
- Key: aboutRevisionNotDecided
- Text: "Revision not decided yet"
  - Origin: PROPOSED
  - Origin: REQ "That tab also names the manufacturer's document and revision the checklist was made from."
- Shown: About: on the About tab of a list, under the name of a document that the list was made from, when its content sheet leaves the revision undecided.
- Arnaud: ok (chat, 2026-12-25)

### Text TX77
- Key: aboutDocumentNotDecided
- Text: "Document not decided yet"
  - Origin: PROPOSED
  - Origin: REQ "That tab also names the manufacturer's document and revision the checklist was made from."
- Shown: About: on the About tab of a list, in place of the name of a document that the list was made from, when its content sheet leaves that name undecided.
- Arnaud: ok (chat, 2026-12-25)

### Text TX78
- Key: aboutNoDocument
- Text: "This list names no document it was made from."
  - Origin: PROPOSED
  - Origin: REQ "That tab also names the manufacturer's document and revision the checklist was made from."
- Shown: About: on the About tab of a list, under aboutMadeFromHeader, when the file of the list names no document that it was made from.
- Arnaud: ok (chat, 2026-12-25)

### Text TX79
- Key: aboutOpenHint
- Text: "Show its version and the documents it was made from"
  - Origin: PROPOSED
  - Origin: REQ "The version is only shown in an "About" or "Info" tab of the checklist. That tab also names the manufacturer's document and revision the checklist was made from."
- Shown: About: not on the About tab itself: on the home screen, not drawn, what the screen reader says that a touch on the row of a list among the checklists of the application does (it opens the About tab of the list).
- Arnaud: ok (chat, 2026-12-25)

### Text TX80
- Key: aboutApplicationTitle
- Text: "About"
  - Origin: PROPOSED
  - Origin: ANSWER GENERAL U11
- Shown: About: the title in the bar of the About screen of the application, opened from the last row of the settings (settingsAboutLink); not the About tab of a list.
- Arnaud: ok (chat, 2026-12-25)

### Text TX81
- Key: aboutApplicationVersion
- Text: "Application version {version}"
  - Origin: PROPOSED
- Shown: About: on the About screen of the application, under its name (applicationName); the line is left out when the build gives no version name.
- Placeholder {version}: the version name of the package, as the build of the application gives it, written as it is
- Arnaud: ok (chat, 2026-12-25)

### Text TX82
- Key: aboutApplicationLicence
- Text: "Licensed under the Apache License, Version 2.0"
  - Origin: PROPOSED
  - Origin: REQ "Apache 2.0. The copyright owner is Arnaud Dupuis."
  - Origin: ANSWER GENERAL U11
- Shown: About: on the About screen of the application, under the copyright notice (one constant line, not a text of lib/l10n), above the text of the disclaimer (disclaimerText).
- Arnaud: ok (chat, 2026-12-25)

### Text TX83
- Key: settingsTitle
- Text: "Settings"
  - Origin: PROPOSED
  - Origin: REQ "Settings with the user's name, its owned CCR units and default one (if only one unit is owned it is the default one), the possibility to select dark/light/system mode, the units (Metric / Imperial) and the language."
- Shown: Settings: the title in the bar at the top of the settings screen, opened from the settings button of the bar of the home screen (homeOpenSettings) and from the button runOpenSettings of a field of a run
- Arnaud: ok (chat, 2026-12-25)

### Text TX84
- Key: settingsLoading
- Text: "Opening your settings…"
  - Origin: PROPOSED
- Shown: Settings: at the top of the screen, beside a turning wheel, while the name, the units and Metric or Imperial are being read; the theme and the language are shown under it at once
- Arnaud: ok (chat, 2026-12-25)

### Text TX85
- Key: settingsReadFailed
- Text: "Your settings could not be read."
  - Origin: PROPOSED
- Shown: Settings: at the top of the screen, in a box with the button commonTryAgain, in place of the name, the units and Metric or Imperial when they could not be read or were gone; the theme and the language stay shown and usable; when the data of the diver cannot be opened at all, the box holds dataFailureText instead, without that button
- Arnaud: ok (chat, 2026-12-25)

### Text TX86
- Key: settingsNameHeader
- Text: "Your name"
  - Origin: PROPOSED
  - Origin: REQ "Settings with the user's name, its owned CCR units and default one (if only one unit is owned it is the default one), the possibility to select dark/light/system mode, the units (Metric / Imperial) and the language."
- Shown: Settings: the heading of the first section, above the field of the diver's name, once the settings are read
- Arnaud: ok (chat, 2026-12-25)

### Text TX87
- Key: settingsNameLabel
- Text: "Name"
  - Origin: PROPOSED
  - Origin: REQ "Settings with the user's name, its owned CCR units and default one (if only one unit is owned it is the default one), the possibility to select dark/light/system mode, the units (Metric / Imperial) and the language."
- Shown: Settings: the label of the field of the diver's name; the name is saved at each change
- Arnaud: ok (chat, 2026-12-25)

### Text TX88
- Key: settingsNameOptional
- Text: "Optional"
  - Origin: PROPOSED
- Shown: Settings: the helper line under the field of the diver's name
- Arnaud: ok (chat, 2026-12-25)

### Text TX89
- Key: settingsUnitsHeader
- Text: "Your units"
  - Origin: PROPOSED
  - Origin: REQ "Settings with the user's name, its owned CCR units and default one (if only one unit is owned it is the default one), the possibility to select dark/light/system mode, the units (Metric / Imperial) and the language."
- Shown: Settings: the heading of the section of the diver's units, after the name, once the settings are read
- Arnaud: ok (chat, 2026-12-25)

### Text TX90
- Key: settingsNoUnit
- Text: "No unit yet."
  - Origin: PROPOSED
- Shown: Settings: in the section of the units, when the diver has no unit that may be chosen as the default one (the units that are not archived)
- Arnaud: ok (chat, 2026-12-25)

### Text TX91
- Key: settingsAddUnit
- Text: "Add a unit"
  - Origin: PROPOSED
- Shown: Settings: the button under the list of the units, which opens the creation of a unit; always shown in that section
- Arnaud: ok (chat, 2026-12-25)

### Text TX92
- Key: settingsArchivedUnits
- Text: "Archived units ({count})"
  - Origin: PROPOSED
- Shown: Settings: the row under the button settingsAddUnit that opens the list of the archived units; shown only when one unit or more is archived
- Placeholder {count}: the number of the diver's archived units
- Arnaud: ok (chat, 2026-12-25)

### Text TX93
- Key: settingsDefaultHeader
- Text: "Default unit"
  - Origin: PROPOSED
  - Origin: REQ "Settings with the user's name, its owned CCR units and default one (if only one unit is owned it is the default one), the possibility to select dark/light/system mode, the units (Metric / Imperial) and the language."
- Shown: Settings: the small heading of the choice of the default unit, in the section of the units, when the diver has one unit or more that is not archived; with two units or more, also what a screen reader reads as the label of the group of choices
- Arnaud: ok (chat, 2026-12-25)

### Text TX94
- Key: settingsDefaultOnly
- Text: "{name} is your only unit, so it is the default one."
  - Origin: PROPOSED
  - Origin: REQ "Settings with the user's name, its owned CCR units and default one (if only one unit is owned it is the default one), the possibility to select dark/light/system mode, the units (Metric / Imperial) and the language."
- Shown: Settings: under the heading settingsDefaultHeader, in place of a choice, when the diver has exactly one unit that is not archived
- Placeholder {name}: the name that the diver gave that one unit
- Arnaud: ok (chat, 2026-12-25)

### Text TX95
- Key: settingsDefaultNoneChosen
- Text: "None chosen: the unit created first is the default one."
  - Origin: PROPOSED
- Shown: Settings: under the choices of the default unit, when the diver has two units or more that are not archived and has chosen none of them as the default one, or the chosen one is archived or deleted
- Arnaud: ok (chat, 2026-12-25)

### Text TX96
- Key: settingsThemeHeader
- Text: "Theme"
  - Origin: PROPOSED
  - Origin: REQ "Settings with the user's name, its owned CCR units and default one (if only one unit is owned it is the default one), the possibility to select dark/light/system mode, the units (Metric / Imperial) and the language."
- Shown: Settings: the heading of the section of the theme, after the units; also what a screen reader reads as the label of the group of its three choices; shown also while the other settings are read or cannot be
- Arnaud: ok (chat, 2026-12-25)

### Text TX97
- Key: settingsThemePhone
- Text: "Same as the phone"
  - Origin: PROPOSED
  - Origin: REQ "Settings with the user's name, its owned CCR units and default one (if only one unit is owned it is the default one), the possibility to select dark/light/system mode, the units (Metric / Imperial) and the language."
- Shown: Settings: the first of the three choices of the theme, the one in force when the diver has chosen none
- Arnaud: ok (chat, 2026-12-25)

### Text TX98
- Key: settingsThemeLight
- Text: "Light"
  - Origin: PROPOSED
  - Origin: REQ "Settings with the user's name, its owned CCR units and default one (if only one unit is owned it is the default one), the possibility to select dark/light/system mode, the units (Metric / Imperial) and the language."
- Shown: Settings: the second of the three choices of the theme
- Arnaud: ok (chat, 2026-12-25)

### Text TX99
- Key: settingsThemeDark
- Text: "Dark"
  - Origin: PROPOSED
  - Origin: REQ "Settings with the user's name, its owned CCR units and default one (if only one unit is owned it is the default one), the possibility to select dark/light/system mode, the units (Metric / Imperial) and the language."
- Shown: Settings: the third of the three choices of the theme
- Arnaud: ok (chat, 2026-12-25)

### Text TX100
- Key: settingsNotKept
- Text: "Applied now, but it could not be kept: it will be lost when the application closes."
  - Origin: PROPOSED
- Shown: Settings: in a box under the choices of the theme, under the choices of the language, or under the choices of the end of a timer, when the choice just touched could not be written; the choice stays applied
- Arnaud: ok (chat, 2026-12-25)

### Text TX101
- Key: settingsMeasurementHeader
- Text: "Metric or Imperial"
  - Origin: REQ "a setting, Metric or Imperial."
- Shown: Settings: the heading of the section Metric or Imperial, after the theme, once the settings are read; also what a screen reader reads as the label of its two choices. Also on Home and on the screen of a unit: the title of the dialog that a touch on a Start button opens before a checklist starts, while Metric or Imperial is not chosen (lib/ui/settings/start_system_choice.dart)
- Arnaud: ok (chat, 2026-12-25)

### Text TX102
- Key: settingsMetric
- Text: "Metric"
  - Origin: REQ "a setting, Metric or Imperial."
- Shown: Settings: the first of the two choices of the section settingsMeasurementHeader. Also on Home and on the screen of a unit: the first of the two buttons of the dialog asked before a checklist starts while Metric or Imperial is not chosen
- Arnaud: ok (chat, 2026-12-25)

### Text TX103
- Key: settingsImperial
- Text: "Imperial"
  - Origin: REQ "a setting, Metric or Imperial."
- Shown: Settings: the second of the two choices of the section settingsMeasurementHeader. Also on Home and on the screen of a unit: the second of the two buttons of the dialog asked before a checklist starts while Metric or Imperial is not chosen
- Arnaud: ok (chat, 2026-12-25)

### Text TX104
- Key: settingsMeasurementNotChosen
- Text: "Not chosen yet."
  - Origin: PROPOSED
- Shown: Settings: under the two choices of the section settingsMeasurementHeader, while the diver has chosen neither; neither choice is then shown selected
- Arnaud: ok (chat, 2026-12-25)

### Text TX105
- Key: settingsMeasurementNote
- Text: "In this version every pressure is typed and shown in bar, also in Imperial: the Imperial setting only changes depths to feet and weights to pounds (lb). PO2 is always in bar."
  - Origin: PROPOSED
  - Origin: REQ "In the first version every pressure is typed and shown in bar, also in Imperial: the Imperial setting only changes depths to feet and weights to pounds (lb)."
  - Origin: REQ "PO2 is always in bar, even for people using imperial units."
- Shown: Settings: under the two choices of the section settingsMeasurementHeader, always, whatever the choice
- Arnaud: ok (chat, 2026-12-25)

### Text TX106
- Key: settingsLanguageHeader
- Text: "Language"
  - Origin: PROPOSED
  - Origin: REQ "Settings with the user's name, its owned CCR units and default one (if only one unit is owned it is the default one), the possibility to select dark/light/system mode, the units (Metric / Imperial) and the language."
- Shown: Settings: the heading of the section of the language, after Metric or Imperial; also what a screen reader reads as the label of the group of its choices; shown also while the other settings are read or cannot be
- Arnaud: ok (chat, 2026-12-25)

### Text TX107
- Key: settingsLanguagePhone
- Text: "Same as the phone ({language})"
  - Origin: PROPOSED
  - Origin: REQ "The application follows the language of the phone."
- Shown: Settings: the first of the six choices of the language, the one that follows the phone; the name in it changes when the phone changes its language
- Placeholder {language}: the name of the language that the application takes from the phone, one of the five names of the keys settingsLanguageEnglish to settingsLanguagePolish; English when the phone is in none of the four other languages
- Arnaud: ok (chat, 2026-12-25)

### Text TX108
- Key: settingsLanguageEnglish
- Text: "English"
  - Origin: PROPOSED
  - Origin: REQ "English by default, with translations for French, Spanish, German and Polish."
- Shown: Settings: the choice of English among the choices of the language; also the name of the language inside settingsLanguagePhone when the application takes English from the phone
- Arnaud: ok (chat, 2026-12-25)

### Text TX109
- Key: settingsLanguageFrench
- Text: "Français"
  - Origin: PROPOSED
  - Origin: REQ "English by default, with translations for French, Spanish, German and Polish."
- Shown: Settings: the choice of French among the choices of the language; also the name of the language inside settingsLanguagePhone when the phone is in French
- Arnaud: ok (chat, 2026-12-25)

### Text TX110
- Key: settingsLanguageSpanish
- Text: "Español"
  - Origin: PROPOSED
  - Origin: REQ "English by default, with translations for French, Spanish, German and Polish."
- Shown: Settings: the choice of Spanish among the choices of the language, followed by the line translationNotice in Spanish; also the name of the language inside settingsLanguagePhone when the phone is in Spanish
- Arnaud: ok (chat, 2026-12-25)

### Text TX111
- Key: settingsLanguageGerman
- Text: "Deutsch"
  - Origin: PROPOSED
  - Origin: REQ "English by default, with translations for French, Spanish, German and Polish."
- Shown: Settings: the choice of German among the choices of the language, followed by the line translationNotice in German; also the name of the language inside settingsLanguagePhone when the phone is in German
- Arnaud: ok (chat, 2026-12-25)

### Text TX112
- Key: settingsLanguagePolish
- Text: "Polski"
  - Origin: PROPOSED
  - Origin: REQ "English by default, with translations for French, Spanish, German and Polish."
- Shown: Settings: the choice of Polish among the choices of the language, followed by the line translationNotice in Polish; also the name of the language inside settingsLanguagePhone when the phone is in Polish
- Arnaud: ok (chat, 2026-12-25)

### Text TX113
- Key: settingsLevelsLink
- Text: "Levels of the cell types"
  - Origin: PROPOSED
  - Origin: REQ "They are a configuration option that the user can edit, with 3 limiting factors:"
- Shown: Settings: the row after the section of the language that opens the Levels screen; always shown
- Arnaud: ok (chat, 2026-12-25)

### Text TX114
- Key: settingsRemindersHeader
- Text: "Cell age reminders"
  - Origin: PROPOSED
  - Origin: REQ "We need to display a warning when the cells are nearing their end of life. The warning is shown on the home screen, during the checklist and as a notification."
- Shown: Settings: the heading of the section on the reminders of the age of the cells, after the row settingsLevelsLink; always shown
- Arnaud: ok (chat, 2026-12-25)

### Text TX115
- Key: settingsRemindersText
- Text: "The application can notify you when a cell nears one of its age limits, if the phone allows its notifications. Notifications are turned on or off in the settings of Android; without them, the warnings stay on the home screen and in the checklist."
  - Origin: PROPOSED
  - Origin: REQ "We need to display a warning when the cells are nearing their end of life. The warning is shown on the home screen, during the checklist and as a notification."
- Shown: Settings: the paragraph under the heading settingsRemindersHeader, always shown
- Arnaud: ok (chat, 2026-12-25)

### Text TX116
- Key: settingsRemindersAllowed
- Text: "Notifications are allowed."
  - Origin: PROPOSED
- Shown: Settings: the line of state of the section on the reminders, under its paragraph, when the phone allows the notifications of the application; no line of state is shown while the permission is not known
- Arnaud: ok (chat, 2026-12-25)

### Text TX117
- Key: settingsRemindersNotAllowed
- Text: "Notifications are not allowed."
  - Origin: PROPOSED
- Shown: Settings: the line of state of the section on the reminders, under its paragraph, when the phone does not allow the notifications of the application
- Arnaud: ok (chat, 2026-12-25)

### Text TX118
- Key: settingsRemindersAllow
- Text: "Allow notifications"
  - Origin: PROPOSED
- Shown: Settings: the button of the section on the reminders, under the line of state, while the notifications are not allowed; a touch asks the phone through its own dialog
- Arnaud: ok (chat, 2026-12-25)

### Text TX119
- Key: settingsRemindersAsking
- Text: "Asking the phone…"
  - Origin: PROPOSED
- Shown: Settings: on the same button as settingsRemindersAllow, in place of its words, while the phone is being asked; the button is disabled until the phone answers
- Arnaud: ok (chat, 2026-12-25)

### Text TX120
- Key: settingsRemindersRefused
- Text: "Notifications are still not allowed; they are turned on in the notification settings of Android."
  - Origin: PROPOSED
- Shown: Settings: under the button settingsRemindersAllow, while the notifications are not allowed and the application has asked the phone during this run of the application; it stays while a new ask runs and goes when the phone allows them
- Arnaud: ok (chat, 2026-12-25)

### Text TX121
- Key: settingsRemindersOpenSettings
- Text: "Notification settings of Android"
  - Origin: PROPOSED
- Shown: Settings: the row of the section on the reminders that opens the notification settings of the application in the settings of Android; always shown
- Arnaud: ok (chat, 2026-12-25)

### Text TX122
- Key: settingsRemindersSettingsFailed
- Text: "The notification settings of Android for this application could not be opened; they are found in the settings of the phone."
  - Origin: PROPOSED
- Shown: Settings: in a box under the row settingsRemindersOpenSettings, when the last touch on that row opened nothing
- Arnaud: ok (chat, 2026-12-25)

### Text TX123
- Key: settingsTimerEndHeader
- Text: "End of a timer"
  - Origin: REQ "End of a timer:** the application shows it, vibrates and plays a sound. In the settings the diver can turn off either the sound or the vibration; both cannot be off at the same time (both can be on)."
- Shown: Settings: the heading of the section on what the phone does at the end of a timer, after the section on the reminders; also what a screen reader reads as the label of the group of its three choices
- Arnaud: ok (chat, 2026-12-25)

### Text TX124
- Key: settingsTimerEndText
- Text: "What the application asks the phone to do at the end of a timer. The sound and the vibration cannot both be turned off."
  - Origin: PROPOSED
  - Origin: REQ "End of a timer:** the application shows it, vibrates and plays a sound. In the settings the diver can turn off either the sound or the vibration; both cannot be off at the same time (both can be on)."
  - Origin: ANSWER GENERAL R17
- Shown: Settings: the paragraph under the heading settingsTimerEndHeader, above its three choices, always shown
- Arnaud: ok (chat, 2026-12-25)

### Text TX125
- Key: settingsTimerEndBoth
- Text: "Sound and vibration"
  - Origin: PROPOSED
  - Origin: REQ "End of a timer:** the application shows it, vibrates and plays a sound. In the settings the diver can turn off either the sound or the vibration; both cannot be off at the same time (both can be on)."
  - Origin: ANSWER GENERAL R17
- Shown: Settings: the first of the three choices of the end of a timer, the one in force when the diver has chosen none
- Arnaud: ok (chat, 2026-12-25)

### Text TX126
- Key: settingsTimerEndSoundOnly
- Text: "Sound only"
  - Origin: PROPOSED
  - Origin: REQ "End of a timer:** the application shows it, vibrates and plays a sound. In the settings the diver can turn off either the sound or the vibration; both cannot be off at the same time (both can be on)."
  - Origin: ANSWER GENERAL R17
- Shown: Settings: the second of the three choices of the end of a timer
- Arnaud: ok (chat, 2026-12-25)

### Text TX127
- Key: settingsTimerEndVibrationOnly
- Text: "Vibration only"
  - Origin: PROPOSED
  - Origin: REQ "End of a timer:** the application shows it, vibrates and plays a sound. In the settings the diver can turn off either the sound or the vibration; both cannot be off at the same time (both can be on)."
  - Origin: ANSWER GENERAL R17
- Shown: Settings: the third of the three choices of the end of a timer
- Arnaud: ok (chat, 2026-12-25)

### Text TX128
- Key: settingsTimerEndSilencedSound
- Text: "The settings of Android have turned off the sound of these alerts. It is changed in the notification settings of Android."
  - Origin: PROPOSED
- Shown: Settings: in a box under the three choices of the end of a timer, when the application reads from Android that the alerts of the choice in force have their sound turned off and their vibration not; read again each time the application comes back to the front; nothing is said when Android cannot be read
- Arnaud: ok (chat, 2026-12-25)

### Text TX129
- Key: settingsTimerEndSilencedVibration
- Text: "The settings of Android have turned off the vibration of these alerts. It is changed in the notification settings of Android."
  - Origin: PROPOSED
- Shown: Settings: in a box under the three choices of the end of a timer, when the application reads from Android that the alerts of the choice in force have their vibration turned off and their sound not; read again each time the application comes back to the front
- Arnaud: ok (chat, 2026-12-25)

### Text TX130
- Key: settingsTimerEndSilencedBoth
- Text: "The settings of Android have turned off the sound and the vibration of these alerts. They are changed in the notification settings of Android."
  - Origin: PROPOSED
- Shown: Settings: in a box under the three choices of the end of a timer, in place of settingsTimerEndSilencedSound and settingsTimerEndSilencedVibration, when the application reads from Android that the alerts of the choice in force have both their sound and their vibration turned off; read again each time the application comes back to the front
- Arnaud: ok (chat, 2026-12-25)

### Text TX131
- Key: settingsTimerEndSoundGiven
- Text: "The settings of Android have given a sound to these alerts, which were chosen as vibration only. It is changed in the notification settings of Android."
  - Origin: PROPOSED
- Shown: Settings: in the same box under the three choices of the end of a timer, on a line of its own, when the application reads from Android that a sound was given to the alerts of the choice vibration only, the choice in force; read again each time the application comes back to the front
- Arnaud: ok (chat, 2026-12-25)

### Text TX132
- Key: settingsTimerEndImportanceLowered
- Text: "The settings of Android have lowered the importance of these alerts below the level at which Android shows them over the screen. It is changed in the notification settings of Android."
  - Origin: PROPOSED
- Shown: Settings: in the same box under the three choices of the end of a timer, on a line of its own, when the application reads from Android that the importance of the alerts of the choice in force was lowered; read again each time the application comes back to the front
- Arnaud: ok (chat, 2026-12-25)

### Text TX133
- Key: settingsRedoHeader
- Text: "Offer to redo the positive check"
  - Origin: PROPOSED
  - Origin: REQ "We can offer to redo the positive check (the negative one is going to be false, because the unit is still full of oxygen). The offer appears after 6 hours by default (or else we might bug the cave divers, who often have a long walk to their dive site), on every checklist that has a positive check."
- Shown: Settings: the heading of the section on the delay of the offer to redo the positive check, after the section on the end of a timer
- Arnaud: ok (chat, 2026-12-25)

### Text TX134
- Key: settingsRedoText
- Text: "A checklist in progress that is opened again after this delay with no change offers to redo the positive check."
  - Origin: PROPOSED
  - Origin: REQ "We can offer to redo the positive check (the negative one is going to be false, because the unit is still full of oxygen). The offer appears after 6 hours by default (or else we might bug the cave divers, who often have a long walk to their dive site), on every checklist that has a positive check."
- Shown: Settings: the paragraph under the heading settingsRedoHeader, above the list of the delays, always shown
- Arnaud: ok (chat, 2026-12-25)

### Text TX135
- Key: settingsRedoLabel
- Text: "Delay"
  - Origin: PROPOSED
  - Origin: REQ "We can offer to redo the positive check (the negative one is going to be false, because the unit is still full of oxygen). The offer appears after 6 hours by default (or else we might bug the cave divers, who often have a long walk to their dive site), on every checklist that has a positive check."
  - Origin: ANSWER GENERAL R18
- Shown: Settings: the label of the list of the delays of the offer to redo the positive check; the list holds the default, each whole hour (named by the key redoHours) and off
- Arnaud: ok (chat, 2026-12-25)

### Text TX136
- Key: settingsRedoDefault
- Text: "Default ({delay})"
  - Origin: PROPOSED
  - Origin: REQ "We can offer to redo the positive check (the negative one is going to be false, because the unit is still full of oxygen). The offer appears after 6 hours by default (or else we might bug the cave divers, who often have a long walk to their dive site), on every checklist that has a positive check."
- Shown: Settings: the first entry of the list of the delays, the one in force when the diver has set none, when the delay of the general rule GR3 of the cell types file can be read now
- Placeholder {delay}: the delay of the general rule GR3 of the cell types file as it applies now: its number with the decimal mark of the phone and all its decimals, and its unit in words (by the key redoHours, timerMinutes or timerSeconds, as the file gives the unit)
- Arnaud: ok (chat, 2026-12-25)

### Text TX137
- Key: settingsRedoDefaultNotKnown
- Text: "Default"
  - Origin: PROPOSED
- Shown: Settings: the first entry of the list of the delays, in place of settingsRedoDefault, when the delay of the general rule GR3 cannot be read now
- Arnaud: ok (chat, 2026-12-25)

### Text TX138
- Key: settingsRedoOff
- Text: "Off: the offer never appears"
  - Origin: PROPOSED
  - Origin: ANSWER GENERAL R18
- Shown: Settings: the last entry of the list of the delays of the offer to redo the positive check
- Arnaud: ok (chat, 2026-12-25)

### Text TX139
- Key: settingsRedoNotKept
- Text: "This delay could not be kept: the checklists still use the one kept before."
  - Origin: PROPOSED
- Shown: Settings: in a box under the list of the delays, when the delay just chosen could not be written; the list shows the choice until the screen is closed
- Arnaud: ok (chat, 2026-12-25)

### Text TX140
- Key: settingsAboutLink
- Text: "About"
  - Origin: PROPOSED
  - Origin: ANSWER GENERAL U11
- Shown: Settings: the last row of the screen, which opens the About screen of the application; always shown
- Arnaud: ok (chat, 2026-12-25)

### Text TX141
- Key: levelsTitle
- Text: "Cell levels"
  - Origin: PROPOSED
  - Origin: REQ "They are a configuration option that the user can edit, with 3 limiting factors:"
- Shown: Levels: the title in the bar at the top of the Levels screen, opened from the row settingsLevelsLink of the settings
- Arnaud: ok (chat, 2026-12-25)

### Text TX142
- Key: levelsLoading
- Text: "Opening the levels…"
  - Origin: PROPOSED
- Shown: Levels: in the middle of the screen, under a turning wheel, while the levels are being read
- Arnaud: ok (chat, 2026-12-25)

### Text TX143
- Key: levelsReadFailed
- Text: "The levels could not be read."
  - Origin: PROPOSED
- Shown: Levels: in place of the levels, with the button commonTryAgain, when they could not be read; alone, without that button, when what was read is gone; also in the dialog of one level, with its button levelsCancel, when that level could not be read
- Arnaud: ok (chat, 2026-12-25)

### Text TX144
- Key: levelsNone
- Text: "No level is shipped."
  - Origin: PROPOSED
- Shown: Levels: under the paragraph levelsIntro, in place of the levels, when no level is read
- Arnaud: ok (chat, 2026-12-25)

### Text TX145
- Key: levelsIntro
- Text: "Only the number of a level can be changed: its warning level, and whether it warns below or above the number, stay as shipped. A change applies at once to the warnings of the cells and to the next checklist; a checklist in progress keeps the levels it started with."
  - Origin: PROPOSED
  - Origin: REQ "They are a configuration option that the user can edit, with 3 limiting factors:"
- Shown: Levels: the paragraph at the top of the list of the levels, always shown once they are read
- Arnaud: ok (chat, 2026-12-25)

### Text TX146
- Key: levelsGroupAll
- Text: "Every cell type"
  - Origin: PROPOSED
- Shown: Levels: the heading of the group of the levels that apply to every cell type; in the cell types sheet (docs/content/cell-types.md) that is the level of the linearity
- Arnaud: ok (chat, 2026-12-25)

### Text TX147
- Key: levelsGroupTypeNotDecided
- Text: "Cell type not decided yet"
  - Origin: PROPOSED
- Shown: Levels: the heading of the group of the levels whose cell type is not decided
- Arnaud: ok (chat, 2026-12-25)

### Text TX148
- Key: levelsGroupNotShipped
- Text: "No longer shipped"
  - Origin: PROPOSED
- Shown: Levels: the heading of the group of the levels that the application no longer ships
- Arnaud: ok (chat, 2026-12-25)

### Text TX149
- Key: levelsQuantityAgeFromInstallation
- Text: "Age from installation"
  - Origin: PROPOSED
  - Origin: REQ "The limit is 12 months from the date of installation by default, and it is a configurable setting."
- Shown: Levels: the line on top of each level of the age from installation, naming what it judges; also the title of the dialog of such a level, and part of what a screen reader reads with its buttons (levelsChangeLabel, levelsBackToShippedLabel)
- Arnaud: ok (chat, 2026-12-25)

### Text TX150
- Key: levelsQuantityAgeFromManufacture
- Text: "Age from manufacture"
  - Origin: PROPOSED
  - Origin: REQ "Age from the date of manufacture: a second warning at 18 months from the date of manufacture."
- Shown: Levels: the line on top of each level of the age from manufacture, naming what it judges; also the title of the dialog of such a level, and part of what a screen reader reads with its buttons
- Arnaud: ok (chat, 2026-12-25)

### Text TX151
- Key: levelsQuantityMillivoltsInAir
- Text: "Millivolts in air"
  - Origin: PROPOSED
  - Origin: REQ "mV in air: below 10 mV is an info, below 9.5 mV is a warning and below 9 mV is a critical warning."
- Shown: Levels: the line on top of each level of the millivolts in air, naming what it judges; also the title of the dialog of such a level, and part of what a screen reader reads with its buttons
- Arnaud: ok (chat, 2026-12-25)

### Text TX152
- Key: levelsQuantityMillivoltsInOxygen
- Text: "Millivolts in oxygen"
  - Origin: PROPOSED
  - Origin: REQ "mV in O2: we don't want to dive with cells below 35 mV."
- Shown: Levels: the line on top of each level of the millivolts in oxygen, naming what it judges; also the title of the dialog of such a level, and part of what a screen reader reads with its buttons
- Arnaud: ok (chat, 2026-12-25)

### Text TX153
- Key: levelsQuantityLinearity
- Text: "Linearity"
  - Origin: PROPOSED
  - Origin: REQ "Linearity: below 75% is a critical warning."
- Shown: Levels: the line on top of the level of the linearity, naming what it judges
- Arnaud: ok (chat, 2026-12-25)

### Text TX154
- Key: levelsQuantityUnknown
- Text: "Unknown reading"
  - Origin: PROPOSED
- Shown: Levels: the line on top of a level, and the title of its dialog, when the reading it judges is none that this version of the application knows
- Arnaud: ok (chat, 2026-12-25)

### Text TX155
- Key: levelsAtOrAbove
- Text: "at or above {value}"
  - Origin: PROPOSED
- Shown: Levels: in the box of a level, after the word of its level (the key warningLine), when the level is raised at its number and above it and the number is not a whole number of months or years; also in the dialog of the level and in what a screen reader reads with its buttons
- Placeholder {value}: the number of the level that applies now (the diver's number when it applies, else the shipped one) with the decimal mark of the phone, and its unit, by the key levelsValueMillivolts, levelsValuePercent or levelsValueOther
- Arnaud: ok (chat, 2026-12-25)

### Text TX156
- Key: levelsAbove
- Text: "above {value}"
  - Origin: PROPOSED
- Shown: Levels: in the box of a level, after the word of its level (the key warningLine), when the level is raised above its number, not at it, and the number is not a whole number of months or years; also in the dialog of the level and in what a screen reader reads with its buttons
- Placeholder {value}: the number of the level that applies now with the decimal mark of the phone, and its unit, by the key levelsValueMillivolts, levelsValuePercent or levelsValueOther
- Arnaud: ok (chat, 2026-12-25)

### Text TX157
- Key: levelsAtOrBelow
- Text: "at or below {value}"
  - Origin: PROPOSED
- Shown: Levels: in the box of a level, after the word of its level (the key warningLine), when the level is raised at its number and below it and the number is not a whole number of months or years; also in the dialog of the level and in what a screen reader reads with its buttons
- Placeholder {value}: the number of the level that applies now with the decimal mark of the phone, and its unit, by the key levelsValueMillivolts, levelsValuePercent or levelsValueOther
- Arnaud: ok (chat, 2026-12-25)

### Text TX158
- Key: levelsBelow
- Text: "below {value}"
  - Origin: PROPOSED
- Shown: Levels: in the box of a level, after the word of its level (the key warningLine), when the level is raised below its number, not at it, and the number is not a whole number of months or years; also in the dialog of the level and in what a screen reader reads with its buttons
- Placeholder {value}: the number of the level that applies now with the decimal mark of the phone, and its unit, by the key levelsValueMillivolts, levelsValuePercent or levelsValueOther
- Arnaud: ok (chat, 2026-12-25)

### Text TX159
- Key: levelsAtOrAboveMonths
- Text: "{count, plural, =1{at or above 1 month} other{at or above {count} months}}"
  - Origin: PROPOSED
- Shown: Levels: in the box of a level counted in months whose number is whole, after the word of its level (the key warningLine), when the level is raised at its number and above it; also in the dialog of the level and in what a screen reader reads with its buttons
- Placeholder {count}: the whole number of months of the level that applies now (the diver's number when it applies, else the shipped one)
- Arnaud: ok (chat, 2026-12-25)

### Text TX160
- Key: levelsAboveMonths
- Text: "{count, plural, =1{above 1 month} other{above {count} months}}"
  - Origin: PROPOSED
- Shown: Levels: in the box of a level counted in months whose number is whole, after the word of its level (the key warningLine), when the level is raised above its number, not at it; also in the dialog of the level and in what a screen reader reads with its buttons
- Placeholder {count}: the whole number of months of the level that applies now
- Arnaud: ok (chat, 2026-12-25)

### Text TX161
- Key: levelsAtOrBelowMonths
- Text: "{count, plural, =1{at or below 1 month} other{at or below {count} months}}"
  - Origin: PROPOSED
- Shown: Levels: in the box of a level counted in months whose number is whole, after the word of its level (the key warningLine), when the level is raised at its number and below it; also in the dialog of the level and in what a screen reader reads with its buttons
- Placeholder {count}: the whole number of months of the level that applies now
- Arnaud: ok (chat, 2026-12-25)

### Text TX162
- Key: levelsBelowMonths
- Text: "{count, plural, =1{below 1 month} other{below {count} months}}"
  - Origin: PROPOSED
- Shown: Levels: in the box of a level counted in months whose number is whole, after the word of its level (the key warningLine), when the level is raised below its number, not at it; also in the dialog of the level and in what a screen reader reads with its buttons
- Placeholder {count}: the whole number of months of the level that applies now
- Arnaud: ok (chat, 2026-12-25)

### Text TX163
- Key: levelsAtOrAboveYears
- Text: "{count, plural, =1{at or above 1 year} other{at or above {count} years}}"
  - Origin: PROPOSED
- Shown: Levels: in the box of a level counted in years whose number is whole, after the word of its level (the key warningLine), when the level is raised at its number and above it; also in the dialog of the level and in what a screen reader reads with its buttons
- Placeholder {count}: the whole number of years of the level that applies now (the diver's number when it applies, else the shipped one)
- Arnaud: ok (chat, 2026-12-25)

### Text TX164
- Key: levelsAboveYears
- Text: "{count, plural, =1{above 1 year} other{above {count} years}}"
  - Origin: PROPOSED
- Shown: Levels: in the box of a level counted in years whose number is whole, after the word of its level (the key warningLine), when the level is raised above its number, not at it; also in the dialog of the level and in what a screen reader reads with its buttons
- Placeholder {count}: the whole number of years of the level that applies now
- Arnaud: ok (chat, 2026-12-25)

### Text TX165
- Key: levelsAtOrBelowYears
- Text: "{count, plural, =1{at or below 1 year} other{at or below {count} years}}"
  - Origin: PROPOSED
- Shown: Levels: in the box of a level counted in years whose number is whole, after the word of its level (the key warningLine), when the level is raised at its number and below it; also in the dialog of the level and in what a screen reader reads with its buttons
- Placeholder {count}: the whole number of years of the level that applies now
- Arnaud: ok (chat, 2026-12-25)

### Text TX166
- Key: levelsBelowYears
- Text: "{count, plural, =1{below 1 year} other{below {count} years}}"
  - Origin: PROPOSED
- Shown: Levels: in the box of a level counted in years whose number is whole, after the word of its level (the key warningLine), when the level is raised below its number, not at it; also in the dialog of the level and in what a screen reader reads with its buttons
- Placeholder {count}: the whole number of years of the level that applies now
- Arnaud: ok (chat, 2026-12-25)

### Text TX167
- Key: levelsFartherThan
- Text: "more than {distance} from {centre}"
  - Origin: PROPOSED
- Shown: Levels: in the box of a level that is a tolerance, after the word of its level (the key warningLine), when the level is raised beyond its distance and not at it; no level of the cell types sheet (docs/content/cell-types.md) is a tolerance today
- Placeholder {distance}: the distance of the tolerance with the decimal mark of the phone and its unit
- Placeholder {centre}: the centre of the tolerance with the decimal mark of the phone and its unit
- Arnaud: ok (chat, 2026-12-25)

### Text TX168
- Key: levelsAtOrFartherThan
- Text: "{distance} or more from {centre}"
  - Origin: PROPOSED
- Shown: Levels: in the box of a level that is a tolerance, after the word of its level (the key warningLine), when the level is raised at its distance and beyond it; no level of the cell types sheet (docs/content/cell-types.md) is a tolerance today
- Placeholder {distance}: the distance of the tolerance with the decimal mark of the phone and its unit
- Placeholder {centre}: the centre of the tolerance with the decimal mark of the phone and its unit
- Arnaud: ok (chat, 2026-12-25)

### Text TX169
- Key: levelsValueMillivolts
- Text: "{value} mV"
  - Origin: PROPOSED
- Shown: Levels: inside the condition of a level in millivolts (levelsAtOrAbove to levelsBelow), inside levelsShippedValue, and inside levelsSetAside and levelsSetAsideOutOfOrder
- Placeholder {value}: a number of millivolts of a level, read from the files or typed by the diver, with the decimal mark of the phone and all its decimals
- Arnaud: ok (chat, 2026-12-25)

### Text TX170
- Key: levelsValuePercent
- Text: "{value}%"
  - Origin: PROPOSED
- Shown: Levels: inside the condition of a level in percent (levelsAtOrAbove to levelsBelow), inside levelsShippedValue, and inside levelsSetAside and levelsSetAsideOutOfOrder
- Placeholder {value}: a percentage of a level, read from the files or typed by the diver, with the decimal mark of the phone and all its decimals
- Arnaud: ok (chat, 2026-12-25)

### Text TX171
- Key: levelsValueOther
- Text: "{value} {unit}"
  - Origin: PROPOSED
- Shown: Levels: in the same places as levelsValueMillivolts, for a number whose unit is neither millivolts nor percent, nor a whole number of months or years
- Placeholder {value}: the number with the decimal mark of the phone and all its decimals
- Placeholder {unit}: the unit as the file writes it
- Arnaud: ok (chat, 2026-12-25)

### Text TX172
- Key: levelsNotDecided
- Text: "Not decided yet: this level cannot be changed."
  - Origin: PROPOSED
- Shown: Levels: in a neutral box in place of the limit of a level that is not decided, on the screen and in the dialog of that level; also what a screen reader reads as the limit of such a level with its buttons
- Arnaud: ok (chat, 2026-12-25)

### Text TX173
- Key: levelsPartLimitNotDecided
- Text: "Not decided yet (question {question})."
  - Origin: PROPOSED
- Shown: Levels: in a neutral box among the limits of the level of the linearity, for a limit of the linearity that is not decided
- Placeholder {question}: the identifier of the question that the shipped cell types file names for that limit
- Arnaud: ok (chat, 2026-12-25)

### Text TX174
- Key: levelsPartLimitNotShown
- Text: "This limit cannot be shown here."
  - Origin: PROPOSED
- Shown: Levels: in a neutral box among the limits of the level of the linearity, for a limit of the linearity that is not a bound
- Arnaud: ok (chat, 2026-12-25)

### Text TX175
- Key: levelsPartNotEditable
- Text: "Set by the linearity worksheet: it cannot be changed for now."
  - Origin: PROPOSED
- Shown: Levels: the line under the limits of the level of the linearity, which is shown with its number and has no button to change it; also what a screen reader reads as the limit of that level with its buttons
- Arnaud: ok (chat, 2026-12-25)

### Text TX176
- Key: levelsChanged
- Text: "Changed by you"
  - Origin: PROPOSED
- Shown: Levels: the line under the limit of a level whose number the diver changed and whose change applies
- Arnaud: ok (chat, 2026-12-25)

### Text TX177
- Key: levelsShippedValue
- Text: "Shipped value: {value}"
  - Origin: PROPOSED
- Shown: Levels: the line under levelsChanged, on a level whose change applies; also in the dialog of a level that can be changed, under its limit, above the field of the number
- Placeholder {value}: the number that the application ships for that level, from the files, with the decimal mark of the phone and its unit
- Arnaud: ok (chat, 2026-12-25)

### Text TX178
- Key: levelsSetAside
- Text: "Your number, {value}, is set aside: this level changed in the application since you set it. The shipped value applies."
  - Origin: PROPOSED
- Shown: Levels: in a box under the limit of a level, when the number the diver set is set aside because the level changed in the application since it was set
- Placeholder {value}: the number that the diver set for that level, with the decimal mark of the phone and its unit
- Arnaud: ok (chat, 2026-12-25)

### Text TX179
- Key: levelsChange
- Text: "Change the number"
  - Origin: PROPOSED
  - Origin: REQ "They are a configuration option that the user can edit, with 3 limiting factors:"
- Shown: Levels: the button of a level that can be changed, which opens the dialog of its number
- Arnaud: ok (chat, 2026-12-25)

### Text TX180
- Key: levelsChangeLabel
- Text: "Change the number: {quantity}, {limit}"
  - Origin: PROPOSED
- Shown: Levels: what a screen reader reads for the button levelsChange of a level; never shown as words on the screen
- Placeholder {quantity}: what the level judges, one of the texts levelsQuantityAgeFromInstallation to levelsQuantityUnknown
- Placeholder {limit}: the line of the limit that applies now as the row shows it: the word of its level and its condition (the key warningLine), or levelsNotDecided, or levelsPartNotEditable
- Arnaud: ok (chat, 2026-12-25)

### Text TX181
- Key: levelsBackToShipped
- Text: "Back to the shipped value"
  - Origin: PROPOSED
- Shown: Levels: the button of a level whose number the diver changed, applied or set aside, on a row of its own; it drops the diver's number with no confirmation
- Arnaud: ok (chat, 2026-12-25)

### Text TX182
- Key: levelsBackToShippedLabel
- Text: "Back to the shipped value: {quantity}, {limit}"
  - Origin: PROPOSED
- Shown: Levels: what a screen reader reads for the button levelsBackToShipped of a level; never shown as words on the screen
- Placeholder {quantity}: what the level judges, one of the texts levelsQuantityAgeFromInstallation to levelsQuantityUnknown
- Placeholder {limit}: the line of the limit that applies now as the row shows it: the word of its level and its condition (the key warningLine), or levelsNotDecided, or levelsPartNotEditable
- Arnaud: ok (chat, 2026-12-25)

### Text TX183
- Key: levelsNumberLabel
- Text: "Number"
  - Origin: PROPOSED
- Shown: Levels: the visible label of the field of the number in the dialog of a level; its unit stands beside the field
- Arnaud: ok (chat, 2026-12-25)

### Text TX184
- Key: levelsNumberLabelMonths
- Text: "Number of months"
  - Origin: PROPOSED
- Shown: Levels: what a screen reader reads as the label of the field of the number in the dialog of a level counted in months
- Arnaud: ok (chat, 2026-12-25)

### Text TX185
- Key: levelsNumberLabelYears
- Text: "Number of years"
  - Origin: PROPOSED
- Shown: Levels: what a screen reader reads as the label of the field of the number in the dialog of a level counted in years
- Arnaud: ok (chat, 2026-12-25)

### Text TX186
- Key: levelsNumberLabelMillivolts
- Text: "Number in millivolts (mV)"
  - Origin: PROPOSED
- Shown: Levels: what a screen reader reads as the label of the field of the number in the dialog of a level in millivolts
- Arnaud: ok (chat, 2026-12-25)

### Text TX187
- Key: levelsNumberLabelPercent
- Text: "Number in percent (%)"
  - Origin: PROPOSED
- Shown: Levels: what a screen reader reads as the label of the field of the number in the dialog of a level in percent
- Arnaud: ok (chat, 2026-12-25)

### Text TX188
- Key: levelsNumberLabelOther
- Text: "Number ({unit})"
  - Origin: PROPOSED
- Shown: Levels: what a screen reader reads as the label of the field of the number in the dialog of a level whose unit is none of months, years, millivolts and percent
- Placeholder {unit}: the unit of the level as the file writes it
- Arnaud: ok (chat, 2026-12-25)

### Text TX189
- Key: levelsSuffixMonths
- Text: "{count, plural, =1{month} other{months}}"
  - Origin: PROPOSED
- Shown: Levels: the unit beside the field of the number, in the dialog of a level counted in months
- Placeholder {count}: the whole number typed in the field; while the field holds no whole number, the whole number of the limit that applies now, else 0
- Arnaud: ok (chat, 2026-12-25)

### Text TX190
- Key: levelsSuffixYears
- Text: "{count, plural, =1{year} other{years}}"
  - Origin: PROPOSED
- Shown: Levels: the unit beside the field of the number, in the dialog of a level counted in years
- Placeholder {count}: the whole number typed in the field; while the field holds no whole number, the whole number of the limit that applies now, else 0
- Arnaud: ok (chat, 2026-12-25)

### Text TX191
- Key: levelsSuffixMillivolts
- Text: "mV"
  - Origin: PROPOSED
- Shown: Levels: the unit beside the field of the number, in the dialog of a level in millivolts
- Arnaud: ok (chat, 2026-12-25)

### Text TX192
- Key: levelsSuffixPercent
- Text: "%"
  - Origin: PROPOSED
- Shown: Levels: the unit beside the field of the number, in the dialog of a level in percent
- Arnaud: ok (chat, 2026-12-25)

### Text TX193
- Key: levelsNumberEmpty
- Text: "Type a number."
  - Origin: PROPOSED
- Shown: Levels: in a box under the field of the number of a level, when the number is saved while the field holds nothing, or when the field is left or the number saved while a decimal mark in it has no digit before it or after it
- Arnaud: ok (chat, 2026-12-25)

### Text TX194
- Key: levelsNumberInvalid
- Text: "Only digits, with one comma or one point."
  - Origin: PROPOSED
- Shown: Levels: in a box under the field of the number of a level, when the field is left or the number saved while it holds a character that is not a digit, a comma or a point, or more than one comma or point
- Arnaud: ok (chat, 2026-12-25)

### Text TX195
- Key: levelsNumberTooManyDecimals
- Text: "At most {count} decimals."
  - Origin: PROPOSED
- Shown: Levels: in a box under the field of the number of a level, when the field is left or the number saved while it holds more decimals than the field takes
- Placeholder {count}: the largest number of decimals that the field of a level takes, a constant of the code (levelTypedDecimals in lib/ui/levels/level_dialog.dart, from decision D21)
- Arnaud: ok (chat, 2026-12-25)

### Text TX196
- Key: levelsSave
- Text: "Save"
  - Origin: PROPOSED
- Shown: Levels: the button of the dialog of a level that saves the number typed; the dialog closes when the save is done
- Arnaud: ok (chat, 2026-12-25)

### Text TX197
- Key: levelsSaving
- Text: "Saving…"
  - Origin: PROPOSED
- Shown: Levels: on the button levelsSave, in place of its words, beside an hourglass, while the save runs; the button is then disabled
- Arnaud: ok (chat, 2026-12-25)

### Text TX198
- Key: levelsCancel
- Text: "Cancel"
  - Origin: PROPOSED
- Shown: Levels: the button of the dialog of a level that closes it and keeps the number as it was; disabled while a save runs; also the one button of that dialog while the level is read, cannot be read, is gone, or cannot be changed
- Arnaud: ok (chat, 2026-12-25)

### Text TX199
- Key: levelsLeaveQuestion
- Text: "Leave without saving the number you typed?"
  - Origin: PROPOSED
- Shown: Levels: the question of a small dialog asked when the dialog of a level is left by back, or by a touch outside it, with a number typed and not saved
- Arnaud: ok (chat, 2026-12-25)

### Text TX200
- Key: levelsLeave
- Text: "Leave"
  - Origin: PROPOSED
- Shown: Levels: the button of the question levelsLeaveQuestion that leaves the dialog of the level; the number typed is lost
- Arnaud: ok (chat, 2026-12-25)

### Text TX201
- Key: levelsStay
- Text: "Stay"
  - Origin: PROPOSED
- Shown: Levels: the button of the question levelsLeaveQuestion that goes back to the dialog of the level, with the number typed
- Arnaud: ok (chat, 2026-12-25)

### Text TX202
- Key: levelsSetAsideOutOfOrder
- Text: "Your number, {value}, is set aside: with it, the levels of this reading are out of order. The shipped value applies."
  - Origin: PROPOSED
  - Origin: ANSWER GENERAL R11
- Shown: Levels: in a box under the limit of a level, in place of levelsSetAside, when the number the diver set is set aside because, with it, the levels of the same reading would be out of order
- Placeholder {value}: the number that the diver set for that level, with the decimal mark of the phone and its unit
- Arnaud: ok (chat, 2026-12-25)

### Text TX203
- Key: reminderPermissionText
- Text: "The application can notify you when a cell nears one of its age limits, if the phone allows its notifications; without them, the warnings stay on the home screen and in the checklist."
  - Origin: PROPOSED
  - Origin: REQ "We need to display a warning when the cells are nearing their end of life. The warning is shown on the home screen, during the checklist and as a notification."
- Shown: Units: the sentence of the notice of the permission of the notifications, on the screen of a unit that is not archived, above the heading of the cells (TX232); shown while the reminders of the age of the cells wait for the permission of the phone, and only until the diver touches the button of TX205 (then hidden on every unit until the next start of the application) or has been asked once during this start with no permission given; it goes by itself once the phone allows the notifications; with the buttons of TX204 and TX205
- Arnaud: ok (chat, 2026-12-25)

### Text TX204
- Key: reminderPermissionAllow
- Text: "Allow notifications"
  - Origin: PROPOSED
- Shown: Units: the first button of the notice of TX203, on the screen of a unit; a touch opens the dialog of the phone that asks for the permission of the notifications; the same words as TX544 (timerAllowNotifications), under a key of its own
- Arnaud: ok (chat, 2026-12-25)

### Text TX205
- Key: reminderPermissionNotNow
- Text: "Not now"
  - Origin: PROPOSED
- Shown: Units: the second button of the notice of TX203, on the screen of a unit; a touch hides the notice on every unit until the next start of the application and never opens the dialog of the phone
- Arnaud: ok (chat, 2026-12-25)

### Text TX206
- Key: reminderPermissionAsking
- Text: "Asking the phone…"
  - Origin: PROPOSED
- Shown: Units: in place of the words of the button of TX204, on the notice of TX203, from the touch until the phone has answered; both buttons of the notice are disabled meanwhile
- Arnaud: ok (chat, 2026-12-25)

### Text TX207
- Key: unitTitle
- Text: "Unit"
  - Origin: PROPOSED
- Shown: Units: the title at the top of the screen of a unit, opened from the home screen or from the list of the archived units
- Arnaud: ok (chat, 2026-12-25)

### Text TX208
- Key: unitLoading
- Text: "Loading…"
  - Origin: PROPOSED
- Shown: Units: under a spinner, while a screen reads its data for the first time: the screen of a unit, the creation of a unit, the correction of a unit and the list of the archived units; also on the screens of the cells (Cells): the screen of a cell, the form of a new or corrected cell, the change of a cell and the removal of a cell
- Arnaud: ok (chat, 2026-12-25)

### Text TX209
- Key: unitFormLeaveQuestion
- Text: "Leave without saving?"
  - Origin: PROPOSED
- Shown: Units: the title of the question asked when the diver goes back from a form that holds input not saved: the creation and the correction of a unit; also the forms of the cells (Cells): a new or corrected cell, the change of a cell, the removal of a cell; with the buttons of TX211 and TX210; not asked while a save runs
- Arnaud: ok (chat, 2026-12-25)

### Text TX210
- Key: unitFormLeave
- Text: "Leave without saving"
  - Origin: PROPOSED
- Shown: Units: the second button of the question of TX209, 24 dp below the first; a touch leaves the form, and what was typed is lost; also in the forms of the cells (Cells)
- Arnaud: ok (chat, 2026-12-25)

### Text TX211
- Key: unitFormStay
- Text: "Back to the form"
  - Origin: PROPOSED
- Shown: Units: the first button of the question of TX209; a touch, a touch outside the question or back keeps the form open; also in the forms of the cells (Cells), and on the form of a cell as the button that goes back to the form from the question of TX320 (cellRecordedBefore), asked before a corrected installation date is saved
- Arnaud: ok (chat, 2026-12-25)

### Text TX212
- Key: unitModelLabel
- Text: "Model"
  - Origin: PROPOSED
- Shown: Units: the heading above the list of the models, on the creation of a unit (the screen titled by TX34, homeAddUnit); also read by the screen reader as the name of that group of choices
- Arnaud: ok (chat, 2026-12-25)

### Text TX213
- Key: unitNoModel
- Text: "No model is installed."
  - Origin: PROPOSED
- Shown: Units: under the heading of TX212, on the creation of a unit, when the installed application ships no model
- Arnaud: ok (chat, 2026-12-25)

### Text TX214
- Key: unitModelsReadFailed
- Text: "The models could not be read."
  - Origin: PROPOSED
- Shown: Units: in place of the creation of a unit, when the models could not be read; with the button of TX369 (commonTryAgain) that reads them again
- Arnaud: ok (chat, 2026-12-25)

### Text TX215
- Key: unitCellsNotDecided
- Text: "Its number of cells is not decided yet: no unit of it can be created."
  - Origin: PROPOSED
- Shown: Units: on the creation of a unit, under the name of a model whose content sheet leaves its numbers of cells undecided; that model is listed without a choice and cannot be chosen
- Arnaud: ok (chat, 2026-12-25)

### Text TX216
- Key: unitNameLabel
- Text: "Name"
  - Origin: PROPOSED
- Shown: Units: the label of the field of the name of the unit, on the creation of a unit and on its correction
- Arnaud: ok (chat, 2026-12-25)

### Text TX217
- Key: unitCellCountLabel
- Text: "Number of cells"
  - Origin: PROPOSED
  - Origin: REQ "The user chooses 3 or 4 cells when creating the unit, and with 4 the checklist shows a fourth millivolt blank."
- Shown: Units: the heading of the number of cells, on the creation of a unit once a model is chosen, and on the correction of a unit that is not archived; also read by the screen reader as the name of that group of choices when the model allows more than one number
- Arnaud: ok (chat, 2026-12-25)

### Text TX218
- Key: unitCellCount
- Text: "{count, plural, =1{1 cell} other{{count} cells}}"
  - Origin: PROPOSED
  - Origin: REQ "The user chooses 3 or 4 cells when creating the unit, and with 4 the checklist shows a fourth millivolt blank."
- Shown: Units: on the screen of a unit, a line under its model; on the creation of a unit once a model is chosen and on the correction of a unit that is not archived: one choice per number of cells that the model allows, or one plain line when it allows only one
- Placeholder {count}: the number of cells of the unit on its screen; on the creation and the correction, each number of cells that the model allows, read from the shipped model
- Arnaud: ok (chat, 2026-12-25)

### Text TX219
- Key: unitOptionsLabel
- Text: "Hardware options"
  - Origin: PROPOSED
  - Origin: REQ "some items only apply when the unit is equipped with specific hardware"
- Shown: Units: the heading of the hardware options, on the creation of a unit once a model with hardware options is chosen, and on the correction of a unit that is not archived and whose model has hardware options
- Arnaud: ok (chat, 2026-12-25)

### Text TX220
- Key: unitOptionFitted
- Text: "Fitted"
  - Origin: PROPOSED
  - Origin: REQ "some items only apply when the unit is equipped with specific hardware"
- Shown: Units: the first of the two choices under the name of each hardware option, on the creation and the correction of a unit; the screen reader reads TX254 (unitOptionFittedOf) in its place
- Arnaud: ok (chat, 2026-12-25)

### Text TX221
- Key: unitOptionNotFitted
- Text: "Not fitted"
  - Origin: PROPOSED
  - Origin: REQ "some items only apply when the unit is equipped with specific hardware"
- Shown: Units: the second of the two choices under the name of each hardware option, on the creation and the correction of a unit; the screen reader reads TX255 (unitOptionNotFittedOf) in its place
- Arnaud: ok (chat, 2026-12-25)

### Text TX222
- Key: unitOptionNameUnknown
- Text: "Option without a name ({key})"
  - Origin: PROPOSED
- Shown: Units: in place of the name of a hardware option that no model file names now: in the line of TX231 on the screen of a unit, and above the choices of TX220 and TX221 on the creation and the correction of a unit
- Placeholder {key}: the identifier of the hardware option in the model file, as the unit stored it
- Arnaud: ok (chat, 2026-12-25)

### Text TX223
- Key: unitChooseModel
- Text: "Choose a model."
  - Origin: PROPOSED
- Shown: Units: under the list of the models, on the creation of a unit, after a touch on the button of TX226 with no model chosen
- Arnaud: ok (chat, 2026-12-25)

### Text TX224
- Key: unitChooseCount
- Text: "Choose a number of cells."
  - Origin: PROPOSED
  - Origin: REQ "The user chooses 3 or 4 cells when creating the unit, and with 4 the checklist shows a fourth millivolt blank."
- Shown: Units: under the choices of the number of cells, on the creation of a unit, after a touch on the button of TX226 with a model chosen and no number of cells chosen
- Arnaud: ok (chat, 2026-12-25)

### Text TX225
- Key: unitChooseOption
- Text: "Choose fitted or not fitted."
  - Origin: PROPOSED
- Shown: Units: under the choices of a hardware option, on the creation of a unit, after a touch on the button of TX226 while that option has no answer
- Arnaud: ok (chat, 2026-12-25)

### Text TX226
- Key: unitCreate
- Text: "Create the unit"
  - Origin: PROPOSED
- Shown: Units: the main button at the end of the creation of a unit; a touch creates the unit, and its screen then takes the place of the form; TX256 in its place while the write runs
- Arnaud: ok (chat, 2026-12-25)

### Text TX227
- Key: unitReadFailed
- Text: "This unit could not be read."
  - Origin: PROPOSED
- Shown: Units: in place of the screen of a unit, or of its correction, when the unit could not be read; with the button of TX369 (commonTryAgain); also on the screens of the cells (Cells): the form of a new cell and the change of a cell, when their unit could not be read
- Arnaud: ok (chat, 2026-12-25)

### Text TX228
- Key: unitModelRetired
- Text: "This model is no longer shipped by the application."
  - Origin: PROPOSED
- Shown: Units: a notice on the screen of a unit whose model the installed application no longer ships, under the lines of its name, model, number of cells and options
- Arnaud: ok (chat, 2026-12-25)

### Text TX229
- Key: unitArchivedNotice
- Text: "Archived on {date}: it is not on the home screen, and its history stays."
  - Origin: PROPOSED
- Shown: Units: a notice on the screen of an archived unit, under the lines of its name, model, number of cells and options
- Placeholder {date}: the day the unit was archived, written YYYY-MM-DD (REQUIREMENTS.md, line 39)
- Arnaud: ok (chat, 2026-12-25)

### Text TX230
- Key: unitInProgressNotice
- Text: "A checklist is in progress on this unit. Until it is completed, aborted or cancelled, its cells, its number of cells and its options cannot be changed, and the unit cannot be archived or deleted."
  - Origin: PROPOSED
- Shown: Units: a neutral notice on the screen of a unit while a checklist is in progress on that unit, under the lines of its name, model, number of cells and options
- Arnaud: ok (chat, 2026-12-25)

### Text TX231
- Key: unitOptionsLine
- Text: "Hardware options: {names}"
  - Origin: PROPOSED
  - Origin: REQ "some items only apply when the unit is equipped with specific hardware"
- Shown: Units: on the screen of a unit, a line under its number of cells; not shown when the unit is equipped with no hardware option
- Placeholder {names}: the names of the hardware options the unit is equipped with, separated by a comma and a space; each is the name in the model file in the language of the application, TX25 (homeNameNotDecided) when its sheet leaves it open, or TX222 when no model file names it now
- Arnaud: ok (chat, 2026-12-25)

### Text TX232
- Key: unitCellsHeader
- Text: "Cells"
  - Origin: PROPOSED
- Shown: Units: the heading of the cells of the unit, by position, on the screen of a unit, under its checklists and its reminder lists
- Arnaud: ok (chat, 2026-12-25)

### Text TX233
- Key: unitEnterCell
- Text: "Enter the cell"
  - Origin: PROPOSED
- Shown: Units: the button under a position with no cell, on the screen of a unit that is not archived and has some of its cells entered; a touch opens the form of a new cell at that position; the screen reader reads TX253 in its place
- Arnaud: ok (chat, 2026-12-25)

### Text TX234
- Key: unitOpenCell
- Text: "Open the cell"
  - Origin: PROPOSED
- Shown: Units: not drawn: read by the screen reader as what a touch on the row of a cell does, on the screen of a unit, for its installed and its removed cells
- Arnaud: ok (chat, 2026-12-25)

### Text TX235
- Key: unitPositionSeveralCells
- Text: "Several cells are installed at this position. Remove the ones that are no longer in the unit."
  - Origin: PROPOSED
- Shown: Units: a neutral notice on the screen of a unit, under a position that holds more than one installed cell
- Arnaud: ok (chat, 2026-12-25)

### Text TX236
- Key: unitPositionBeyondCount
- Text: "This position is beyond the number of cells of the unit."
  - Origin: PROPOSED
- Shown: Units: a neutral notice on the screen of a unit, under a cell installed at a position above the number of cells of the unit
- Arnaud: ok (chat, 2026-12-25)

### Text TX237
- Key: unitRemovedHeader
- Text: "Removed cells"
  - Origin: PROPOSED
- Shown: Units: the heading of the cells removed from the unit, on the screen of a unit, under its positions; not shown when no cell was removed
- Arnaud: ok (chat, 2026-12-25)

### Text TX238
- Key: unitCorrect
- Text: "Correct the unit"
  - Origin: PROPOSED
- Shown: Units: the first button of the actions at the end of the screen of a unit, which opens its correction; also the title of that correction
- Arnaud: ok (chat, 2026-12-25)

### Text TX239
- Key: unitArchive
- Text: "Archive the unit"
  - Origin: PROPOSED
- Shown: Units: a button of the actions at the end of the screen of a unit that is not archived, under the button of TX238; a touch archives the unit at once, with no question; TX256 in its place while the write runs
- Arnaud: ok (chat, 2026-12-25)

### Text TX240
- Key: unitUnarchive
- Text: "Bring the unit back"
  - Origin: PROPOSED
- Shown: Units: a button of the actions at the end of the screen of an archived unit, in place of the button of TX239; a touch brings the unit back to the home screen; TX256 in its place while the write runs
- Arnaud: ok (chat, 2026-12-25)

### Text TX241
- Key: unitDelete
- Text: "Delete the unit"
  - Origin: PROPOSED
- Shown: Units: the last button of the screen of a unit, set apart from the other actions, shown only when no checklist is recorded on the unit; a touch asks the question of TX243 first; also the second button of that question, 24 dp below the first, which deletes the unit; TX257 in its place while the deletion runs
- Arnaud: ok (chat, 2026-12-25)

### Text TX242
- Key: unitDeleteNotOffered
- Text: "A checklist is recorded on this unit: it can be archived, not deleted."
  - Origin: PROPOSED
- Shown: Units: at the end of the screen of a unit on which a checklist is recorded, in place of the button of TX241
- Arnaud: ok (chat, 2026-12-25)

### Text TX243
- Key: unitDeleteQuestion
- Text: "Delete this unit?"
  - Origin: PROPOSED
- Shown: Units: the title of the question asked after a touch on the button of TX241, on the screen of a unit; with the text of TX244 and the buttons of TX245 and TX241
- Arnaud: ok (chat, 2026-12-25)

### Text TX244
- Key: unitDeleteIrreversible
- Text: "{name} and its cells are deleted. This cannot be undone."
  - Origin: PROPOSED
- Shown: Units: the text of the question of TX243, before a unit is deleted
- Placeholder {name}: the name the diver gave the unit
- Arnaud: ok (chat, 2026-12-25)

### Text TX245
- Key: unitDeleteKeep
- Text: "Keep the unit"
  - Origin: PROPOSED
- Shown: Units: the first button of the question of TX243; a touch, a touch outside the question or back keeps the unit
- Arnaud: ok (chat, 2026-12-25)

### Text TX246
- Key: unitArchivedTitle
- Text: "Archived units"
  - Origin: PROPOSED
- Shown: Units: the title at the top of the list of the archived units, opened from the settings by the row of TX92 (settingsArchivedUnits)
- Arnaud: ok (chat, 2026-12-25)

### Text TX247
- Key: unitNoArchived
- Text: "No unit is archived."
  - Origin: PROPOSED
- Shown: Units: on the list of the archived units, when no unit is archived
- Arnaud: ok (chat, 2026-12-25)

### Text TX248
- Key: unitArchivedOn
- Text: "Archived on {date}"
  - Origin: PROPOSED
- Shown: Units: on the list of the archived units, on the row of each unit, under the name of its model
- Placeholder {date}: the day the unit was archived, written YYYY-MM-DD (REQUIREMENTS.md, line 39)
- Arnaud: ok (chat, 2026-12-25)

### Text TX249
- Key: unitArchivedReadFailed
- Text: "The archived units could not be read."
  - Origin: PROPOSED
- Shown: Units: in place of the list of the archived units, when it could not be read; with the button of TX369 (commonTryAgain)
- Arnaud: ok (chat, 2026-12-25)

### Text TX250
- Key: unitSave
- Text: "Save the unit"
  - Origin: PROPOSED
- Shown: Units: the main button at the end of the correction of a unit; a touch saves the correction and goes back to the screen of the unit; TX256 in its place while the write runs
- Arnaud: ok (chat, 2026-12-25)

### Text TX251
- Key: unitEditArchivedNotice
- Text: "This unit is archived: only its name can be corrected."
  - Origin: PROPOSED
- Shown: Units: a notice at the top of the correction of an archived unit, above the field of its name; that correction shows no number of cells and no hardware options
- Arnaud: ok (chat, 2026-12-25)

### Text TX252
- Key: unitCountBelowCell
- Text: "A cell is installed at a position beyond this number of cells: remove it first."
  - Origin: PROPOSED
- Shown: Units: under the button of TX250, on the correction of a unit, when the save is refused because a cell is installed at a position above the new number of cells; shown there in place of TX376 (refusalCellBeyondCount)
- Arnaud: ok (chat, 2026-12-25)

### Text TX253
- Key: unitEnterCellAt
- Text: "Enter cell {position}"
  - Origin: PROPOSED
- Shown: Units: read by the screen reader for the button of TX233 under each position with no cell, on the screen of a unit that is not archived; drawn as the words of that button only on a unit with none of its cells entered, where the critical warning of TX66 (homeCellsNotEntered) stands in place of the lines of the positions
- Placeholder {position}: the number of the position of the unit that has no cell
- Arnaud: ok (chat, 2026-12-25)

### Text TX254
- Key: unitOptionFittedOf
- Text: "{option}: fitted"
  - Origin: PROPOSED
- Shown: Units: not drawn: read by the screen reader for the choice of TX220 of each hardware option, on the creation and the correction of a unit
- Placeholder {option}: the name of the hardware option: its name in the model file in the language of the application, TX25 (homeNameNotDecided) when its sheet leaves it open, or TX222 when no model file names it now
- Arnaud: ok (chat, 2026-12-25)

### Text TX255
- Key: unitOptionNotFittedOf
- Text: "{option}: not fitted"
  - Origin: PROPOSED
- Shown: Units: not drawn: read by the screen reader for the choice of TX221 of each hardware option, on the creation and the correction of a unit
- Placeholder {option}: the name of the hardware option: its name in the model file in the language of the application, TX25 (homeNameNotDecided) when its sheet leaves it open, or TX222 when no model file names it now
- Arnaud: ok (chat, 2026-12-25)

### Text TX256
- Key: unitSaving
- Text: "Saving…"
  - Origin: PROPOSED
- Shown: Units: beside an hourglass, in place of the words of a button while its write runs, the button disabled: the buttons of TX226, TX250, TX239 and TX240; also on the screens of the cells (Cells): the save of a new or corrected cell, the change of a cell, the removal of a cell, and the button that puts a removed cell back
- Arnaud: ok (chat, 2026-12-25)

### Text TX257
- Key: unitDeleting
- Text: "Deleting…"
  - Origin: PROPOSED
- Shown: Units: beside an hourglass, in place of the words of the button of TX241 while the deletion of the unit runs, the button disabled; also on the screen of a cell (Cells), in place of the button of TX293 (cellDelete) while the deletion of the cell runs
- Arnaud: ok (chat, 2026-12-25)

### Text TX258
- Key: cellChange
- Text: "Change the cell"
  - Origin: PROPOSED
  - Origin: REQ "Utility: the user need to have the ability to tell the application that it changed the O2 cells (this sets the change date to now)."
  - Origin: REQ "Cells are changed one by one: we are not supposed to change all cells at the same time."
- Shown: Cells: the title of the screen that changes the cell at a position of a unit, and the button at its bottom that records the change; the button of the screen of an installed cell, on a unit that is not archived, that opens that screen; also on Units: the button under each position of the screen of a unit that has a cell, when the unit is not archived
- Arnaud: ok (chat, 2026-12-25)

### Text TX259
- Key: cellMadeOn
- Text: "Made {date}"
  - Origin: PROPOSED
  - Origin: REQ "A cell records its manufacture date as well as its installation date."
  - Origin: REQ "On my cells the manufacture date is just a year and a month, with no day (for example `2026-08`)."
- Shown: Cells: on the screen of a cell, the line of its manufacture date when it was entered as a month alone; also on Units: in the lines of each cell, installed or removed, on the screen of a unit
- Placeholder {date}: the manufacture date of the cell as it was entered, a year and a month, written YYYY-MM
- Arnaud: ok (chat, 2026-12-25)

### Text TX260
- Key: cellMadeUnknown
- Text: "Manufacture date not entered"
  - Origin: PROPOSED
- Shown: Cells: on the screen of a cell, in place of its manufacture date when none is entered; also on Units: in the lines of each cell, installed or removed, on the screen of a unit
- Arnaud: ok (chat, 2026-12-25)

### Text TX261
- Key: cellInstalledOn
- Text: "Installed {date}"
  - Origin: PROPOSED
  - Origin: REQ "A cell records its manufacture date as well as its installation date."
  - Origin: REQ "**Dates:** YYYY-MM-DD."
- Shown: Cells: on the screen of a cell, the line of its installation date; on the change of a cell, under each cell in place; also on Units: in the lines of each cell, installed or removed, on the screen of a unit
- Placeholder {date}: the installation date of the cell, written YYYY-MM-DD
- Arnaud: ok (chat, 2026-12-25)

### Text TX262
- Key: cellInstalledUnknown
- Text: "Installation date not entered"
  - Origin: PROPOSED
- Shown: Cells: on the screen of a cell, in place of its installation date when none is entered; on the change of a cell, under a cell in place that has none; also on Units: in the lines of each cell, installed or removed, on the screen of a unit
- Arnaud: ok (chat, 2026-12-25)

### Text TX263
- Key: cellRemovedOn
- Text: "Removed {date}"
  - Origin: PROPOSED
  - Origin: REQ "**Dates:** YYYY-MM-DD."
- Shown: Cells: on the screen of a cell that has a removal date, the line of that date; also on Units: in the lines of each removed cell, under the heading of the removed cells of the screen of a unit
- Placeholder {date}: the removal date of the cell, written YYYY-MM-DD
- Arnaud: ok (chat, 2026-12-25)

### Text TX264
- Key: cellTitle
- Text: "Cell"
  - Origin: PROPOSED
- Shown: Cells: the title of the screen of a cell, opened from the line of a cell on the screen of a unit
- Arnaud: ok (chat, 2026-12-25)

### Text TX265
- Key: cellNewTitle
- Text: "New cell"
  - Origin: PROPOSED
- Shown: Cells: the title of the form that enters a new cell at a position of a unit
- Arnaud: ok (chat, 2026-12-25)

### Text TX266
- Key: cellReadFailed
- Text: "This cell could not be read."
  - Origin: PROPOSED
- Shown: Cells: in place of the content of the screen of a cell, of the form of a corrected cell, and of the removal of a cell or the correction of its removal date, when the cell could not be read; a button under it tries again
- Arnaud: ok (chat, 2026-12-25)

### Text TX267
- Key: cellOfUnit
- Text: "Unit: {name}"
  - Origin: PROPOSED
- Shown: Cells: on the screen of a cell, under its position and type; at the top of the form of a new or corrected cell, of the change of a cell, and of the removal of a cell or the correction of its removal date
- Placeholder {name}: the name that the diver gave the unit of the cell
- Arnaud: ok (chat, 2026-12-25)

### Text TX268
- Key: cellKindGalvanic
- Text: "Galvanic cell"
  - Origin: PROPOSED
  - Origin: REQ "Some cells are galvanic, others are solid state sensors."
- Shown: Cells: the kind of a cell type that the cell types file gives as galvanic: under the name of the type on the screen of a cell, and under each cell type offered on the form of a cell and on the change of a cell; not shown when the name of the type is the same words
- Arnaud: ok (chat, 2026-12-25)

### Text TX269
- Key: cellKindSolidState
- Text: "Solid state sensor"
  - Origin: PROPOSED
  - Origin: REQ "Some cells are galvanic, others are solid state sensors."
- Shown: Cells: the kind of a cell type that the cell types file gives as a solid state sensor: under the name of the type on the screen of a cell, and under each cell type offered on the form of a cell and on the change of a cell; not shown when the name of the type is the same words
- Arnaud: ok (chat, 2026-12-25)

### Text TX270
- Key: cellKindNotDecided
- Text: "Kind not decided yet"
  - Origin: PROPOSED
- Shown: Cells: in place of the kind of a cell type whose content sheet leaves its kind open: under the name of the type on the screen of a cell, and under each cell type offered on the form of a cell and on the change of a cell
- Arnaud: ok (chat, 2026-12-25)

### Text TX271
- Key: cellArchivedUnitNotice
- Text: "Its unit is archived: no cell is entered, changed, removed or deleted on it. The dates of its cells can be corrected."
  - Origin: PROPOSED
- Shown: Cells: a neutral notice near the top of the screen of a cell, of the form of a new or corrected cell, of the change of a cell, and of the removal of a cell or the correction of its removal date, when the unit of the cell is archived
- Arnaud: ok (chat, 2026-12-25)

### Text TX272
- Key: cellRemovedNotice
- Text: "This cell was removed on {date}: it is no longer in the unit."
  - Origin: PROPOSED
  - Origin: REQ "**Dates:** YYYY-MM-DD."
- Shown: Cells: a neutral notice near the top of the screen of a removed cell
- Placeholder {date}: the removal date of the cell, written YYYY-MM-DD
- Arnaud: ok (chat, 2026-12-25)

### Text TX273
- Key: cellDatesHeader
- Text: "Age limits"
  - Origin: PROPOSED
  - Origin: REQ "It applies to the three age limits (installation, manufacture, solid state)."
- Shown: Cells: on the screen of an installed cell, the heading above the days of its age limits, when the rules give at least one age limit or the reason why none is dated, and when those days cannot be read
- Arnaud: ok (chat, 2026-12-25)

### Text TX274
- Key: cellDatesFromInstallation
- Text: "Counted from the installation date"
  - Origin: PROPOSED
  - Origin: REQ "It applies to the three age limits (installation, manufacture, solid state)."
  - Origin: REQ "The date of installation drives the end of life: most divers count from when the bag is opened."
  - Origin: REQ "People are talking about 15 years, that is ridiculous: we start with a 5 year limit, counted from the date of installation."
- Shown: Cells: on the screen of an installed cell, under the heading of the age limits, the heading of an age limit that the cell types file counts from the installation date, when its number was not edited by the diver
- Arnaud: ok (chat, 2026-12-25)

### Text TX275
- Key: cellDatesFromManufacture
- Text: "Counted from the manufacture date"
  - Origin: PROPOSED
  - Origin: REQ "It applies to the three age limits (installation, manufacture, solid state)."
  - Origin: REQ "Age from the date of manufacture: a second warning at 18 months from the date of manufacture."
- Shown: Cells: on the screen of an installed cell, under the heading of the age limits, the heading of an age limit that the cell types file counts from the manufacture date, when its number was not edited by the diver
- Arnaud: ok (chat, 2026-12-25)

### Text TX276
- Key: cellDatesFrom
- Text: "{level} from {date}"
  - Origin: PROPOSED
- Shown: Cells: on the screen of an installed cell, under the heading of an age limit, one line for each warning of that limit whose level and first day the rules give: the day on which the time before the limit starts, and the day on which the limit is reached
- Placeholder {level}: the word of the level of that warning, as the rules give it: the text of warningLevelInfo, warningLevelWarning or warningLevelCritical
- Placeholder {date}: the first day of that warning, written YYYY-MM-DD
- Arnaud: ok (chat, 2026-12-25)

### Text TX277
- Key: cellDatesAtLeastFrom
- Text: "{level}, or higher: not decided yet, from {date}"
  - Origin: PROPOSED
- Shown: Cells: on the screen of an installed cell, under the heading of an age limit, in place of the line of a warning whose level may be higher under a question of the content sheet that is still open
- Placeholder {level}: the word of the level of that warning, as the rules give it: the text of warningLevelInfo, warningLevelWarning or warningLevelCritical; the lowest level that the open questions leave
- Placeholder {date}: the first day of that warning, written YYYY-MM-DD
- Arnaud: ok (chat, 2026-12-25)

### Text TX278
- Key: cellDatesDayNotDecided
- Text: "{level}: the day is not decided yet."
  - Origin: PROPOSED
- Shown: Cells: on the screen of an installed cell, under the heading of an age limit, in place of the line of a warning whose first day is not decided because a question of the content sheet that is still open moves it
- Placeholder {level}: the word of the level of that warning, as the rules give it: the text of warningLevelInfo, warningLevelWarning or warningLevelCritical
- Arnaud: ok (chat, 2026-12-25)

### Text TX279
- Key: cellDatesLevelNotDecided
- Text: "From {date}: the level is not decided yet."
  - Origin: PROPOSED
- Shown: Cells: on the screen of an installed cell, under the heading of an age limit, in place of the line of a warning whose first day is given and whose level cannot be told
- Placeholder {date}: the first day of that warning, written YYYY-MM-DD
- Arnaud: ok (chat, 2026-12-25)

### Text TX280
- Key: cellDatesNoDay
- Text: "No date that the application can write reaches this limit."
  - Origin: PROPOSED
- Shown: Cells: on the screen of an installed cell, under the heading of an age limit, in place of its lines, or of the line of one of its warnings, when the day is after 9999-12-31, the last date that the application writes
- Arnaud: ok (chat, 2026-12-25)

### Text TX281
- Key: cellDatesUntil
- Text: "{level} until {date}"
  - Origin: PROPOSED
- Shown: Cells: on the screen of an installed cell, under the heading of an age limit, the line of a limit on the low side: its level is reached from the start of the age until the day given; the description of the key says that no shipped file has such a limit
- Placeholder {level}: the word of the level of that warning, as the rules give it: the text of warningLevelInfo, warningLevelWarning or warningLevelCritical
- Placeholder {date}: the limit date of that limit, written YYYY-MM-DD
- Arnaud: ok (chat, 2026-12-25)

### Text TX282
- Key: cellDatesEveryDay
- Text: "{level} on every day"
  - Origin: PROPOSED
- Shown: Cells: on the screen of an installed cell, under the heading of an age limit, the line of a limit on the low side whose day is after the last date that the application writes: its level is reached on every day
- Placeholder {level}: the word of the level of that warning, as the rules give it: the text of warningLevelInfo, warningLevelWarning or warningLevelCritical
- Arnaud: ok (chat, 2026-12-25)

### Text TX283
- Key: cellDatesNoInstallation
- Text: "No installation date: nothing to count from."
  - Origin: PROPOSED
- Shown: Cells: on the screen of an installed cell, under the heading of an age limit counted from the installation date, its line when the cell has no installation date
- Arnaud: ok (chat, 2026-12-25)

### Text TX284
- Key: cellDatesNoManufacture
- Text: "No manufacture date: nothing to count from."
  - Origin: PROPOSED
  - Origin: REQ "When a cell has no manufacture date, the warning from the manufacture date cannot be shown: a warning tells the user that the cell is missing its manufacture date, and it stays as long as the date is empty."
- Shown: Cells: on the screen of an installed cell, under the heading of an age limit counted from the manufacture date, its line when the cell has no manufacture date
- Arnaud: ok (chat, 2026-12-25)

### Text TX285
- Key: cellDatesNotRead
- Text: "The dates of the age limits cannot be read."
  - Origin: PROPOSED
- Shown: Cells: on the screen of an installed cell, under the heading of the age limits, in place of their days when the cell types file as it applies now cannot be built
- Arnaud: ok (chat, 2026-12-25)

### Text TX286
- Key: cellCorrect
- Text: "Correct the cell"
  - Origin: PROPOSED
- Shown: Cells: the button of the screen of a cell that opens its correction, for every cell, also on an archived unit; and the title of that form
- Arnaud: ok (chat, 2026-12-25)

### Text TX287
- Key: cellRemove
- Text: "Remove the cell"
  - Origin: PROPOSED
- Shown: Cells: the button of the screen of an installed cell, on a unit that is not archived, that opens its removal with no cell in its place; the title of that screen; and the button at its bottom that records the removal
- Arnaud: ok (chat, 2026-12-25)

### Text TX288
- Key: cellCorrectRemoval
- Text: "Correct the removal date"
  - Origin: PROPOSED
- Shown: Cells: the button of the screen of a removed cell that opens the correction of its removal date, also on an archived unit; and the title of that screen
- Arnaud: ok (chat, 2026-12-25)

### Text TX289
- Key: cellNotRemoved
- Text: "Put the cell back as installed"
  - Origin: PROPOSED
- Shown: Cells: the button of the screen of a removed cell, on a unit that is not archived, that puts it back as installed by clearing its removal date; and the button of the question asked before, that clears it
- Arnaud: ok (chat, 2026-12-25)

### Text TX290
- Key: cellNotRemovedQuestion
- Text: "Put this cell back as installed?"
  - Origin: PROPOSED
- Shown: Cells: the title of the question asked when the diver touches the button that puts a removed cell back as installed
- Arnaud: ok (chat, 2026-12-25)

### Text TX291
- Key: cellNotRemovedText
- Text: "Its removal date is cleared."
  - Origin: PROPOSED
- Shown: Cells: the text of that question, under its title
- Arnaud: ok (chat, 2026-12-25)

### Text TX292
- Key: cellNotRemovedKeep
- Text: "Keep it removed"
  - Origin: PROPOSED
- Shown: Cells: the button of that question that keeps the removal date, above the button that clears it; neither is the default one
- Arnaud: ok (chat, 2026-12-25)

### Text TX293
- Key: cellDelete
- Text: "Delete the cell"
  - Origin: PROPOSED
- Shown: Cells: the button at the bottom of the screen of a cell, on a unit that is not archived, that asks to delete the cell; and the button of the question asked before, that deletes it
- Arnaud: ok (chat, 2026-12-25)

### Text TX294
- Key: cellDeleteOnlyMistake
- Text: "Only for a cell entered by mistake. A cell that was in the unit is removed, not deleted."
  - Origin: PROPOSED
- Shown: Cells: the line above the button that deletes a cell, at the bottom of the screen of a cell, on a unit that is not archived
- Arnaud: ok (chat, 2026-12-25)

### Text TX295
- Key: cellDeleteQuestion
- Text: "Delete this cell?"
  - Origin: PROPOSED
- Shown: Cells: the title of the question asked when the diver touches the button that deletes a cell
- Arnaud: ok (chat, 2026-12-25)

### Text TX296
- Key: cellDeleteIrreversible
- Text: "The cell and its dates are deleted. This cannot be undone."
  - Origin: PROPOSED
- Shown: Cells: the text of that question, under its title
- Arnaud: ok (chat, 2026-12-25)

### Text TX297
- Key: cellDeleteKeep
- Text: "Keep the cell"
  - Origin: PROPOSED
- Shown: Cells: the button of that question that keeps the cell, above the button that deletes it; neither is the default one
- Arnaud: ok (chat, 2026-12-25)

### Text TX298
- Key: cellPositionLine
- Text: "Position {position}"
  - Origin: PROPOSED
  - Origin: REQ "The cells are entered in the order of the dive computer."
- Shown: Cells: on the form of a new cell, the line of its position, given by the unit and not chosen; the same line on the correction of a cell of an archived unit; on the correction of a cell of a unit that is not archived, each position offered in the choice of the position
- Placeholder {position}: the number of a position of the unit, from 1: for a new cell its own position, in the choice every position of the unit and the position of the cell
- Arnaud: ok (chat, 2026-12-25)

### Text TX299
- Key: cellPositionLabel
- Text: "Position"
  - Origin: PROPOSED
- Shown: Cells: on the correction of a cell of a unit that is not archived, the heading above the choice of the position, and the name of that choice for a screen reader
- Arnaud: ok (chat, 2026-12-25)

### Text TX300
- Key: cellTypeLabel
- Text: "Cell type"
  - Origin: PROPOSED
  - Origin: REQ "The rules live in the **cell type**."
- Shown: Cells: on the form of a new or corrected cell, the heading above the cell types offered, or above the type of the cell when it cannot be changed (a cell of an archived unit), and the name of the choice of the type for a screen reader
- Arnaud: ok (chat, 2026-12-25)

### Text TX301
- Key: cellNoTypeOffered
- Text: "No cell type is offered."
  - Origin: PROPOSED
- Shown: Cells: on the form of a new cell and on the change of a cell, in place of the cell types when the installed application offers none
- Arnaud: ok (chat, 2026-12-25)

### Text TX302
- Key: cellChooseType
- Text: "Choose a cell type."
  - Origin: PROPOSED
- Shown: Cells: on the form of a new or corrected cell and on the change of a cell, under the cell types, once the diver has touched the button that saves with no type chosen
- Arnaud: ok (chat, 2026-12-25)

### Text TX303
- Key: cellManufactureLabel
- Text: "Manufacture date, optional"
  - Origin: PROPOSED
  - Origin: REQ "A cell records its manufacture date as well as its installation date."
  - Origin: REQ "When a cell has no manufacture date, the warning from the manufacture date cannot be shown: a warning tells the user that the cell is missing its manufacture date, and it stays as long as the date is empty."
- Shown: Cells: on the form of a new or corrected cell, the heading above the field of the manufacture date; a screen reader reads it as the name of the field and of its calendar button
- Arnaud: ok (chat, 2026-12-25)

### Text TX304
- Key: cellManufactureHint
- Text: "YYYY-MM or YYYY-MM-DD"
  - Origin: PROPOSED
  - Origin: REQ "On my cells the manufacture date is just a year and a month, with no day (for example `2026-08`)."
  - Origin: REQ "**Dates:** YYYY-MM-DD."
- Shown: Cells: the hint inside the field of a manufacture date, on the form of a new or corrected cell and on the change of a cell; a screen reader reads it after the name of the field
- Arnaud: ok (chat, 2026-12-25)

### Text TX305
- Key: cellInstallationLabel
- Text: "Installation date, optional"
  - Origin: PROPOSED
  - Origin: REQ "A cell records its manufacture date as well as its installation date."
  - Origin: REQ "A cell without an installation date gets a warning that says so."
  - Origin: REQ "If no information are available, the user need to be able to input an approximate date for the last change date."
- Shown: Cells: on the form of a new or corrected cell, the heading above the field of the installation date, empty for a new cell; a screen reader reads it as the name of the field and of its calendar button
- Arnaud: ok (chat, 2026-12-25)

### Text TX306
- Key: cellDateHint
- Text: "YYYY-MM-DD"
  - Origin: REQ "**Dates:** YYYY-MM-DD."
- Shown: Cells: under the heading of each date field of the cells that takes a whole date (the installation date, the date of a change, the removal date), the line that gives the form of the date; a screen reader reads it after the name of the field
- Arnaud: ok (chat, 2026-12-25)

### Text TX307
- Key: cellDateFieldLabel
- Text: "Date"
  - Origin: PROPOSED
- Shown: Cells: the label and the hint inside each date field of the cells that takes a whole date, under the heading that names the date and the line that gives its form
- Arnaud: ok (chat, 2026-12-25)

### Text TX308
- Key: cellDateCalendar
- Text: "Open the calendar: {name}"
  - Origin: PROPOSED
- Shown: Cells: what a screen reader reads for the calendar button of each date field of the cells; not drawn
- Placeholder {name}: the heading of the field of that button: the text of cellManufactureLabel, cellInstallationLabel, cellChangeDateLabel, cellRemovalLabel or cellNewManufactureLabel
- Arnaud: ok (chat, 2026-12-25)

### Text TX309
- Key: cellDateErrorEmpty
- Text: "Write a date."
  - Origin: PROPOSED
- Shown: Cells: under the field of the date of a change and under the field of a removal date when it is left empty; the fields of the manufacture date and of the installation date may be empty
- Arnaud: ok (chat, 2026-12-25)

### Text TX310
- Key: cellDateErrorShape
- Text: "Write the date as YYYY-MM-DD."
  - Origin: PROPOSED
  - Origin: REQ "**Dates:** YYYY-MM-DD."
- Shown: Cells: under a date field of the cells that takes a whole date (the installation date, the date of a change, the removal date) when its text is not written as a whole date
- Arnaud: ok (chat, 2026-12-25)

### Text TX311
- Key: cellDateErrorYear
- Text: "This year cannot be written."
  - Origin: PROPOSED
- Shown: Cells: under a date field of the cells, the manufacture date included, when the year typed is 0000
- Arnaud: ok (chat, 2026-12-25)

### Text TX312
- Key: cellDateErrorMonth
- Text: "The month is from 01 to 12."
  - Origin: PROPOSED
- Shown: Cells: under a date field of the cells, the manufacture date included, when the month typed is not a month
- Arnaud: ok (chat, 2026-12-25)

### Text TX313
- Key: cellDateErrorDay
- Text: "This day does not exist in that month."
  - Origin: PROPOSED
- Shown: Cells: under a date field of the cells, the manufacture date included, when the day typed does not exist in its month
- Arnaud: ok (chat, 2026-12-25)

### Text TX314
- Key: cellDateErrorBefore
- Text: "This date is before {date}."
  - Origin: PROPOSED
- Shown: Cells: under the field of a removal date when the date is before the installation date of the cell, and under the field of the date of a change when the date is before the latest installation date of the cells in place
- Placeholder {date}: the earliest date that the field accepts, written YYYY-MM-DD: the installation date of the cell for a removal date, the latest installation date of the cells in place for the date of a change
- Arnaud: ok (chat, 2026-12-25)

### Text TX315
- Key: cellDateErrorAfterToday
- Text: "This date is after today."
  - Origin: PROPOSED
- Shown: Cells: under a date field of the cells, the manufacture date included, when the date is after today; for a manufacture date written as a month alone, when that month is after the present month
- Arnaud: ok (chat, 2026-12-25)

### Text TX316
- Key: cellManufactureErrorShape
- Text: "Write the date as YYYY-MM or YYYY-MM-DD."
  - Origin: PROPOSED
  - Origin: REQ "On my cells the manufacture date is just a year and a month, with no day (for example `2026-08`)."
- Shown: Cells: under the field of a manufacture date, on the form of a new or corrected cell and on the change of a cell, when its text is neither a year and a month nor a whole date
- Arnaud: ok (chat, 2026-12-25)

### Text TX317
- Key: cellManufactureAfterInstallation
- Text: "The manufacture date is after the installation date."
  - Origin: PROPOSED
- Shown: Cells: under the field of the manufacture date, on the form of a new or corrected cell, once the diver has touched the button that saves while the manufacture date is after the installation date typed; the cell is not saved
- Arnaud: ok (chat, 2026-12-25)

### Text TX318
- Key: cellManufactureAfterChange
- Text: "The manufacture date is after the date of the change."
  - Origin: PROPOSED
- Shown: Cells: under the field of the manufacture date of the new cell, on the change of a cell, once the diver has touched the button that records the change while that date is after the date of the change; the change is not recorded
- Arnaud: ok (chat, 2026-12-25)

### Text TX319
- Key: cellSave
- Text: "Save the cell"
  - Origin: PROPOSED
- Shown: Cells: the button at the bottom of the form of a new or corrected cell that saves it
- Arnaud: ok (chat, 2026-12-25)

### Text TX320
- Key: cellRecordedBefore
- Text: "{count, plural, =1{1 recorded checklist holds values of this cell dated before {date}.} other{{count} recorded checklists hold values of this cell dated before {date}.}}"
  - Origin: PROPOSED
- Shown: Cells: the title of the question asked when the diver saves the correction of a cell whose installation date changed, when recorded checklists hold values of the cell dated before the new date; not asked when there are none
- Placeholder {count}: the number of recorded checklists that hold values of the cell dated before the new installation date, read from the database; never 0
- Placeholder {date}: the new installation date, written YYYY-MM-DD
- Arnaud: ok (chat, 2026-12-25)

### Text TX321
- Key: cellRecordsUnchanged
- Text: "They are not changed."
  - Origin: PROPOSED
- Shown: Cells: the text of that question, under its title
- Arnaud: ok (chat, 2026-12-25)

### Text TX322
- Key: cellSaveNewDate
- Text: "Save the new date"
  - Origin: PROPOSED
- Shown: Cells: the button of that question that saves the corrected installation date, under the button that goes back to the form (the key unitFormStay); neither is the default one
- Arnaud: ok (chat, 2026-12-25)

### Text TX323
- Key: cellInPlace
- Text: "Cell in place"
  - Origin: PROPOSED
- Shown: Cells: on the change of a cell, the heading above the cell in place at the position, with its position, its type and its installation date
- Arnaud: ok (chat, 2026-12-25)

### Text TX324
- Key: cellChangeExplanation
- Text: "The cell in place is recorded as removed on this date, and the new cell as installed on the same date."
  - Origin: PROPOSED
  - Origin: REQ "Cells are changed one by one: we are not supposed to change all cells at the same time."
  - Origin: REQ "Utility: the user need to have the ability to tell the application that it changed the O2 cells (this sets the change date to now)."
- Shown: Cells: on the change of a cell, under the cell in place and above the field of the date of the change
- Arnaud: ok (chat, 2026-12-25)

### Text TX325
- Key: cellChangeDateLabel
- Text: "Date of the change"
  - Origin: PROPOSED
  - Origin: REQ "Utility: the user need to have the ability to tell the application that it changed the O2 cells (this sets the change date to now)."
  - Origin: REQ "If no information are available, the user need to be able to input an approximate date for the last change date."
- Shown: Cells: on the change of a cell, the heading above the field of the date of the change, which holds today until the diver types another day; a screen reader reads it as the name of the field and of its calendar button
- Arnaud: ok (chat, 2026-12-25)

### Text TX326
- Key: cellNewTypeLabel
- Text: "Type of the new cell"
  - Origin: PROPOSED
- Shown: Cells: on the change of a cell, the heading above the cell types offered for the new cell, and the name of that choice for a screen reader; the type of the cell in place is chosen at first when one cell is in place and its type is offered
- Arnaud: ok (chat, 2026-12-25)

### Text TX327
- Key: cellNewManufactureLabel
- Text: "Manufacture date of the new cell, optional"
  - Origin: PROPOSED
  - Origin: REQ "A cell records its manufacture date as well as its installation date."
- Shown: Cells: on the change of a cell, the heading above the field of the manufacture date of the new cell; a screen reader reads it as the name of the field and of its calendar button
- Arnaud: ok (chat, 2026-12-25)

### Text TX328
- Key: cellChangeNoCell
- Text: "No cell is entered at this position: enter it from the screen of the unit."
  - Origin: PROPOSED
- Shown: Cells: on the change of a cell, a neutral notice in place of the form when no cell is installed at the position, on a unit that is not archived; no button opens the change at such a position
- Arnaud: ok (chat, 2026-12-25)

### Text TX329
- Key: cellRemovalLabel
- Text: "Removal date"
  - Origin: PROPOSED
- Shown: Cells: on the removal of a cell and on the correction of its removal date, the heading above the field of the removal date, which holds today for an installed cell; a screen reader reads it as the name of the field and of its calendar button
- Arnaud: ok (chat, 2026-12-25)

### Text TX330
- Key: cellRemoveExplanation
- Text: "The cell is recorded as removed on this date, and no cell takes its place. To put a new cell in, change the cell instead."
  - Origin: PROPOSED
- Shown: Cells: on the removal of an installed cell, above the field of the removal date; not on the correction of a removal date
- Arnaud: ok (chat, 2026-12-25)

### Text TX331
- Key: cellSaveRemovalDate
- Text: "Save the removal date"
  - Origin: PROPOSED
- Shown: Cells: the button at the bottom of the correction of the removal date of a removed cell, that saves it
- Arnaud: ok (chat, 2026-12-25)

### Text TX332
- Key: cellDateFieldSpoken
- Text: "{name}, {form}"
  - Origin: PROPOSED
- Shown: Cells: what a screen reader reads for each date field of the cells: the name of the field, then the form of its date; not drawn
- Placeholder {name}: the heading of the field: the text of cellManufactureLabel, cellInstallationLabel, cellChangeDateLabel, cellRemovalLabel or cellNewManufactureLabel
- Placeholder {form}: the form of its date: the text of cellDateHint for a whole date, of cellManufactureHint for a manufacture date
- Arnaud: ok (chat, 2026-12-25)

### Text TX333
- Key: cellMadeOnDay
- Text: "Made {date}"
  - Origin: PROPOSED
  - Origin: REQ "A cell records its manufacture date as well as its installation date."
  - Origin: REQ "On my cells the manufacture date is just a year and a month, with no day (for example `2026-08`)."
- Shown: Cells: on the screen of a cell, the line of its manufacture date when it was entered with its day; also on Units: in the lines of each cell, installed or removed, on the screen of a unit
- Placeholder {date}: the manufacture date of the cell as it was entered, with its day, written YYYY-MM-DD
- Arnaud: ok (chat, 2026-12-25)

### Text TX334
- Key: cellDatesFromInstallationEdited
- Text: "Counted from the installation date (limit edited by you)"
  - Origin: PROPOSED
  - Origin: REQ "It applies to the three age limits (installation, manufacture, solid state)."
  - Origin: REQ "They are a configuration option that the user can edit, with 3 limiting factors:"
- Shown: Cells: on the screen of an installed cell, under the heading of the age limits, the heading of an age limit that the cell types file counts from the installation date, when the diver edited its number in the settings
- Arnaud: ok (chat, 2026-12-25)

### Text TX335
- Key: cellDatesFromManufactureEdited
- Text: "Counted from the manufacture date (limit edited by you)"
  - Origin: PROPOSED
  - Origin: REQ "It applies to the three age limits (installation, manufacture, solid state)."
  - Origin: REQ "They are a configuration option that the user can edit, with 3 limiting factors:"
- Shown: Cells: on the screen of an installed cell, under the heading of the age limits, the heading of an age limit that the cell types file counts from the manufacture date, when the diver edited its number in the settings
- Arnaud: ok (chat, 2026-12-25)

### Text TX336
- Key: cellChangeAt
- Text: "Change cell {position}"
  - Origin: PROPOSED
- Shown: Cells: what a screen reader reads for the button that changes the cell, under each position of the screen of a unit (Units) that has a cell, when the unit is not archived; not drawn
- Placeholder {position}: the number of the position under which the button stands, from 1
- Arnaud: ok (chat, 2026-12-25)

### Text TX337
- Key: cellSolidStateNotSupported
- Text: "A solid state sensor on this model: the only CCR model on our list that officially supports solid state sensors is the Halcyon Symbios."
  - Origin: PROPOSED
  - Origin: REQ "The only CCR model on our list that officially supports solid state sensors is the Halcyon Symbios."
  - Origin: ANSWER GENERAL R9
- Shown: Cells: in a box of the level warning, after the word of that level, where a solid state sensor is entered on a unit whose model does not officially support solid state sensors, which no shipped model does today: on the form of a new or corrected cell and on the change of a cell when such a type is chosen, and on the screen of an installed cell; also on Units, under the line of such a cell on the screen of a unit, and on Home, under the line of such a cell in the card of its unit. It blocks nothing and nothing of it is recorded in a run
- Arnaud: ok (chat, 2026-12-25)

### Text TX338
- Key: warningLevelInfo
- Text: "Info"
  - Origin: PROPOSED
  - Origin: REQ "there are three levels, info (in blue for example), warning (in orange) and critical warning (in red)."
- Shown: Cell age lines: the word of the level info, at the start of the text of every warning of that level, in a box with the colours and the icon of that level; with the cell age lines on the home screen and the screen of a unit under the line of the cell, on the screen of a cell, and in the row of the age of the cells of a checklist (Run), and on the screen of a cell also in the lines of the dates of its age limits; also before each level on the Levels screen and in its dialog of a level, in the warnings of the rows, the timers and the worksheet of a checklist (Run, Timers, Worksheet), on the final confirmation (Closing), on a past checklist (History), and in the text of a cell age reminder (Notifications of Android)
- Arnaud: ok (chat, 2026-12-25)

### Text TX339
- Key: warningLevelWarning
- Text: "Warning"
  - Origin: PROPOSED
  - Origin: REQ "there are three levels, info (in blue for example), warning (in orange) and critical warning (in red)."
- Shown: Cell age lines: the word of the level warning, at the start of the text of every warning of that level, in a box with the colours and the icon of that level; with the cell age lines on the home screen and the screen of a unit under the line of the cell, on the screen of a cell, and in the row of the age of the cells of a checklist (Run), and on the screen of a cell also in the lines of the dates of its age limits; also before each level on the Levels screen and in its dialog of a level, in the warnings of the rows, the timers and the worksheet of a checklist (Run, Timers, Worksheet), on the final confirmation (Closing), on a past checklist (History), and in the text of a cell age reminder (Notifications of Android); also at the start of the warning of a solid state sensor on a model that does not officially support them (home screen, screen of a unit, screen of a cell)
- Arnaud: ok (chat, 2026-12-25)

### Text TX340
- Key: warningLevelCritical
- Text: "Critical warning"
  - Origin: PROPOSED
  - Origin: REQ "there are three levels, info (in blue for example), warning (in orange) and critical warning (in red)."
- Shown: Cell age lines: the word of the level critical warning, at the start of the text of every warning of that level, in a box with the colours and the icon of that level; with the cell age lines on the home screen and the screen of a unit under the line of the cell, on the screen of a cell, and in the row of the age of the cells of a checklist (Run), and on the screen of a cell also in the lines of the dates of its age limits; also before each level on the Levels screen and in its dialog of a level, in the warnings of the rows, the timers and the worksheet of a checklist (Run, Timers, Worksheet), on the final confirmation (Closing), on a past checklist (History), and in the text of a cell age reminder (Notifications of Android); also at the start of the warning of a unit with none of its cells entered (home screen, screen of a unit), of the notice of the final confirmation of a checklist that has a critical warning (Closing), and of the line of a past checklist that recorded one (History)
- Arnaud: ok (chat, 2026-12-25)

### Text TX341
- Key: warningLine
- Text: "{level}: {text}"
  - Origin: PROPOSED
- Shown: Cell age lines: the text of every warning box whose level is exactly its level: the word of the level, then the sentence of the warning; in the cell age lines on the home screen and the screen of a unit under the line of the cell, on the screen of a cell, and in the row of the age of the cells of a checklist (Run), and for the warning of a solid state sensor on a model that does not officially support them and of a unit with none of its cells entered; also on the Levels screen and in its dialog of a level (each level), in the warnings of the rows, the timers and the worksheet of a checklist (Run, Timers, Worksheet), on the final confirmation (Closing), on a past checklist (History), and as the text of a cell age reminder (Notifications of Android)
- Placeholder {level}: the word of the level of the warning: warningLevelInfo, warningLevelWarning or warningLevelCritical
- Placeholder {text}: the sentence of the warning: on the cell age lines, one of the sentences of the age or of the dates of a cell (cellAge*, cellManufactureDateMissing, cellInstallationDateMissing, cellWarningOther); on the other screens, the sentence of a limit, a timer, a closing line or a reminder
- Arnaud: ok (chat, 2026-12-25)

### Text TX342
- Key: warningAtLeastLine
- Text: "{level}, or higher: not decided yet. {text}"
  - Origin: PROPOSED
- Shown: Cell age lines: in place of warningLine when the level of a warning means at least that level, because a content sheet left a part of it open; in the cell age lines on the home screen and the screen of a unit under the line of the cell, on the screen of a cell, and in the row of the age of the cells of a checklist (Run); also in the warnings of the timers of a checklist (Timers) and as the text of a cell age reminder (Notifications of Android)
- Placeholder {level}: the word of the level of the warning: warningLevelInfo, warningLevelWarning or warningLevelCritical
- Placeholder {text}: the sentence of the warning: one of the sentences of the age or of the dates of a cell (cellAge*, cellManufactureDateMissing, cellInstallationDateMissing, cellWarningOther), the sentence of a timer, or the sentence of a cell age reminder
- Arnaud: ok (chat, 2026-12-25)

### Text TX343
- Key: ageMonths
- Text: "{count, plural, =1{1 month} other{{count} months}}"
  - Origin: PROPOSED
- Shown: Cell age lines: the number of an age limit counted in months, inside the sentences of the age of a cell (cellAgeNearing*, cellAgeReached*); also the age of each cell in the row of the age of the cells of a checklist (Run), and the number of a level counted in months on the Levels screen and in its dialog of a level
- Placeholder {count}: a whole number of months: the number of the age limit read from the cell types file as the settings apply it, the age of the cell counted by the rules in the row of a checklist, or the number of a level on the Levels screen
- Arnaud: ok (chat, 2026-12-25)

### Text TX344
- Key: ageYears
- Text: "{count, plural, =1{1 year} other{{count} years}}"
  - Origin: PROPOSED
- Shown: Cell age lines: the number of an age limit counted in years, inside the sentences of the age of a cell (cellAgeNearing*, cellAgeReached*); also the age of each cell in the row of the age of the cells of a checklist when it is counted in years (Run), and the number of a level counted in years on the Levels screen and in its dialog of a level
- Placeholder {count}: a whole number of years: the number of the age limit read from the cell types file as the settings apply it, the age of the cell counted by the rules in the row of a checklist, or the number of a level on the Levels screen
- Arnaud: ok (chat, 2026-12-25)

### Text TX345
- Key: cellAgeNearingInstallation
- Text: "Nearing its end of life: on {date} it reaches {limit} from its installation."
  - Origin: PROPOSED
  - Origin: REQ "We need to display a warning when the cells are nearing their end of life."
  - Origin: REQ "It applies to the three age limits (installation, manufacture, solid state)."
- Shown: Cell age lines: the sentence of the warning of the time before an age limit, after the word of its level, for a cell whose cell type the cell types file gives as galvanic and its limit counted from the installation date, when the rules give the day the limit is reached and the limit is a whole number of months or years; on the home screen and the screen of a unit under the line of the cell, on the screen of a cell, and in the row of the age of the cells of a checklist (Run)
- Placeholder {limit}: the age limit that raised the warning, read from the cell types file as the diver's settings apply it: its whole number with its unit in words (ageMonths or ageYears), followed by cellEditedLevel when the diver edited that limit
- Placeholder {date}: the day the limit is reached, from the dates of the rules, written YYYY-MM-DD
- Arnaud: ok (chat, 2026-12-25)

### Text TX346
- Key: cellAgeNearingInstallationNoDate
- Text: "Nearing its end of life: it nears {limit} from its installation."
  - Origin: PROPOSED
  - Origin: REQ "We need to display a warning when the cells are nearing their end of life."
  - Origin: REQ "It applies to the three age limits (installation, manufacture, solid state)."
- Shown: Cell age lines: as cellAgeNearingInstallation, when the day the limit is reached is not given by the rules (left open by the content sheet); on the home screen and the screen of a unit under the line of the cell, on the screen of a cell, and in the row of the age of the cells of a checklist (Run)
- Placeholder {limit}: the age limit that raised the warning, read from the cell types file as the diver's settings apply it: its whole number with its unit in words (ageMonths or ageYears), followed by cellEditedLevel when the diver edited that limit
- Arnaud: ok (chat, 2026-12-25)

### Text TX347
- Key: cellAgeNearingNoLimit
- Text: "Nearing its end of life."
  - Origin: PROPOSED
  - Origin: REQ "We need to display a warning when the cells are nearing their end of life."
- Shown: Cell age lines: the sentence of the warning of the time before an age limit, after the word of its level, for a cell whose cell type the cell types file gives as galvanic and its limit counted from the installation date, when the number of that limit is not a whole number of months or years; on the home screen and the screen of a unit under the line of the cell, on the screen of a cell, and in the row of the age of the cells of a checklist (Run)
- Arnaud: ok (chat, 2026-12-25)

### Text TX348
- Key: cellAgeNearingLimitInstallation
- Text: "Nearing an age limit: on {date} it reaches {limit} from its installation."
  - Origin: PROPOSED
  - Origin: REQ "We need to display a warning when the cells are nearing their end of life."
  - Origin: REQ "It applies to the three age limits (installation, manufacture, solid state)."
- Shown: Cell age lines: the sentence of the warning of the time before an age limit counted from the installation date, after the word of its level, for a cell that is not known to be galvanic (a solid state sensor, a kind that its sheet leaves open, or a line that is not given the kind), when the rules give the day the limit is reached and the limit is a whole number of months or years; on the home screen and the screen of a unit under the line of the cell, on the screen of a cell, and in the row of the age of the cells of a checklist (Run)
- Placeholder {limit}: the age limit that raised the warning, read from the cell types file as the diver's settings apply it: its whole number with its unit in words (ageMonths or ageYears), followed by cellEditedLevel when the diver edited that limit
- Placeholder {date}: the day the limit is reached, from the dates of the rules, written YYYY-MM-DD
- Arnaud: ok (chat, 2026-12-25)

### Text TX349
- Key: cellAgeNearingLimitManufacture
- Text: "Nearing an age limit: on {date} it reaches {limit} from its manufacture."
  - Origin: PROPOSED
  - Origin: REQ "We need to display a warning when the cells are nearing their end of life."
  - Origin: REQ "It applies to the three age limits (installation, manufacture, solid state)."
- Shown: Cell age lines: the sentence of the warning of the time before an age limit counted from the manufacture date, of any cell, after the word of its level, when the rules give the day the limit is reached and the limit is a whole number of months or years; on the home screen and the screen of a unit under the line of the cell, on the screen of a cell, and in the row of the age of the cells of a checklist (Run)
- Placeholder {limit}: the age limit that raised the warning, read from the cell types file as the diver's settings apply it: its whole number with its unit in words (ageMonths or ageYears), followed by cellEditedLevel when the diver edited that limit
- Placeholder {date}: the day the limit is reached, from the dates of the rules, written YYYY-MM-DD
- Arnaud: ok (chat, 2026-12-25)

### Text TX350
- Key: cellAgeNearingLimitInstallationNoDate
- Text: "Nearing an age limit: it nears {limit} from its installation."
  - Origin: PROPOSED
  - Origin: REQ "We need to display a warning when the cells are nearing their end of life."
  - Origin: REQ "It applies to the three age limits (installation, manufacture, solid state)."
- Shown: Cell age lines: as cellAgeNearingLimitInstallation, when the day the limit is reached is not given by the rules; on the home screen and the screen of a unit under the line of the cell, on the screen of a cell, and in the row of the age of the cells of a checklist (Run)
- Placeholder {limit}: the age limit that raised the warning, read from the cell types file as the diver's settings apply it: its whole number with its unit in words (ageMonths or ageYears), followed by cellEditedLevel when the diver edited that limit
- Arnaud: ok (chat, 2026-12-25)

### Text TX351
- Key: cellAgeNearingLimitManufactureNoDate
- Text: "Nearing an age limit: it nears {limit} from its manufacture."
  - Origin: PROPOSED
  - Origin: REQ "We need to display a warning when the cells are nearing their end of life."
  - Origin: REQ "It applies to the three age limits (installation, manufacture, solid state)."
- Shown: Cell age lines: as cellAgeNearingLimitManufacture, when the day the limit is reached is not given by the rules; on the home screen and the screen of a unit under the line of the cell, on the screen of a cell, and in the row of the age of the cells of a checklist (Run)
- Placeholder {limit}: the age limit that raised the warning, read from the cell types file as the diver's settings apply it: its whole number with its unit in words (ageMonths or ageYears), followed by cellEditedLevel when the diver edited that limit
- Arnaud: ok (chat, 2026-12-25)

### Text TX352
- Key: cellAgeNearingLimitNoLimit
- Text: "Nearing an age limit."
  - Origin: PROPOSED
  - Origin: REQ "We need to display a warning when the cells are nearing their end of life."
  - Origin: REQ "It applies to the three age limits (installation, manufacture, solid state)."
- Shown: Cell age lines: the sentence of the warning of the time before an age limit, after the word of its level, when the line cannot say which age limit raised it, or its number is not a whole number of months or years, and it is not the limit from the installation date of a cell known to be galvanic; on the home screen and the screen of a unit under the line of the cell, on the screen of a cell, and in the row of the age of the cells of a checklist (Run); also, as the sentence of a warning recorded by a checklist, in the rows of a checklist (Run), on the final confirmation (Closing) and on a past checklist (History), where every warning of the time before an age limit takes this sentence
- Arnaud: ok (chat, 2026-12-25)

### Text TX353
- Key: cellAgeReachedInstallation
- Text: "Age limit reached: {limit} from its installation."
  - Origin: PROPOSED
  - Origin: REQ "A cell past its age limit is a warning."
  - Origin: REQ "A solid state sensor past its limit is a warning."
- Shown: Cell age lines: the sentence of the warning of an age limit counted from the installation date that is reached, after the word of its level, when the limit is a whole number of months or years; on the home screen and the screen of a unit under the line of the cell, on the screen of a cell, and in the row of the age of the cells of a checklist (Run)
- Placeholder {limit}: the age limit that raised the warning, read from the cell types file as the diver's settings apply it: its whole number with its unit in words (ageMonths or ageYears), followed by cellEditedLevel when the diver edited that limit
- Arnaud: ok (chat, 2026-12-25)

### Text TX354
- Key: cellAgeReachedManufacture
- Text: "Age limit reached: {limit} from its manufacture."
  - Origin: PROPOSED
  - Origin: REQ "Age from the date of manufacture: a second warning at 18 months from the date of manufacture."
- Shown: Cell age lines: the sentence of the warning of an age limit counted from the manufacture date that is reached, after the word of its level, when the limit is a whole number of months or years; on the home screen and the screen of a unit under the line of the cell, on the screen of a cell, and in the row of the age of the cells of a checklist (Run)
- Placeholder {limit}: the age limit that raised the warning, read from the cell types file as the diver's settings apply it: its whole number with its unit in words (ageMonths or ageYears), followed by cellEditedLevel when the diver edited that limit
- Arnaud: ok (chat, 2026-12-25)

### Text TX355
- Key: cellAgeReachedNoLimit
- Text: "Age limit reached."
  - Origin: PROPOSED
  - Origin: REQ "A cell past its age limit is a warning."
- Shown: Cell age lines: the sentence of the warning of an age limit that is reached, after the word of its level, when the line cannot say which age limit raised it or its number is not a whole number of months or years; on the home screen and the screen of a unit under the line of the cell, on the screen of a cell, and in the row of the age of the cells of a checklist (Run); also, as the sentence of a warning recorded by a checklist, in the rows of a checklist (Run), on the final confirmation (Closing) and on a past checklist (History), where every warning of an age limit reached takes this sentence
- Arnaud: ok (chat, 2026-12-25)

### Text TX356
- Key: cellManufactureDateMissing
- Text: "Its manufacture date is missing: the warning from the manufacture date cannot be shown."
  - Origin: PROPOSED
  - Origin: REQ "When a cell has no manufacture date, the warning from the manufacture date cannot be shown: a warning tells the user that the cell is missing its manufacture date, and it stays as long as the date is empty."
- Shown: Cell age lines: the sentence of the warning of a cell without manufacture date, after the word of its level, on the home screen and the screen of a unit under the line of the cell, on the screen of a cell, and in the row of the age of the cells of a checklist (Run); also, as the sentence of a warning recorded by a checklist, in the rows of a checklist (Run), on the final confirmation (Closing) and on a past checklist (History)
- Arnaud: ok (chat, 2026-12-25)

### Text TX357
- Key: cellInstallationDateMissing
- Text: "Its installation date is missing."
  - Origin: PROPOSED
  - Origin: REQ "A cell without an installation date gets a warning that says so."
- Shown: Cell age lines: the sentence of the warning of a cell without installation date, after the word of its level, on the home screen and the screen of a unit under the line of the cell, on the screen of a cell, and in the row of the age of the cells of a checklist (Run); also, as the sentence of a warning recorded by a checklist, in the rows of a checklist (Run), on the final confirmation (Closing) and on a past checklist (History)
- Arnaud: ok (chat, 2026-12-25)

### Text TX358
- Key: cellWarningOther
- Text: "A warning about this cell."
  - Origin: PROPOSED
- Shown: Cell age lines: the sentence of a warning of a cell whose cause has no sentence of its own, after the word of its level, so that it is shown and never dropped; on the home screen and the screen of a unit under the line of the cell, on the screen of a cell, and in the row of the age of the cells of a checklist (Run)
- Arnaud: ok (chat, 2026-12-25)

### Text TX359
- Key: cellEditedLevel
- Text: "(edited)"
  - Origin: PROPOSED
- Shown: Cell age lines: the mark of a limit that the diver edited in the settings, in the sentences of the age of a cell: right after the number of the limit, or after the whole sentence when it shows no number; on the home screen and the screen of a unit under the line of the cell, on the screen of a cell, and in the row of the age of the cells of a checklist (Run)
- Arnaud: ok (chat, 2026-12-25)

### Text TX360
- Key: cellAgeCannotBeJudgedAll
- Text: "The cell types cannot be read: the age of this cell cannot be judged."
  - Origin: PROPOSED
- Shown: Cell age lines: one neutral box, with no colour of a level, in place of the warnings of the age of a cell when the cell types file as it applies now cannot be built; on the home screen and the screen of a unit under the line of the cell, on the screen of a cell, and in the row of the age of the cells of a checklist (Run)
- Arnaud: ok (chat, 2026-12-25)

### Text TX361
- Key: cellAgeCannotBeJudged
- Text: "Cannot be judged: {reason}"
  - Origin: PROPOSED
- Shown: Cell age lines: a neutral box, with no colour of a level, for each part of the age of a cell that cannot be judged for a reason of the rules; on the home screen and the screen of a unit under the line of the cell, on the screen of a cell, and in the row of the age of the cells of a checklist (Run); also on the screen of a cell, in the lines of the dates of its age limits, when a limit or a day cannot be judged for such a reason
- Placeholder {reason}: the reason of the rules, in words: one of the texts cannotJudgeCellTypeUnknown, cannotJudgeManufactureDateNotADate, cannotJudgeAgeLimit, cannotJudgeGeneralRule, cannotJudgeOther
- Arnaud: ok (chat, 2026-12-25)

### Text TX362
- Key: cannotJudgeCellTypeUnknown
- Text: "its cell type is not one this version of the application knows."
  - Origin: PROPOSED
- Shown: Cell age lines: the reason, inside cellAgeCannotBeJudged, when the cell type of the cell is not in the cell types file as it applies now; on the home screen and the screen of a unit under the line of the cell, on the screen of a cell, and in the row of the age of the cells of a checklist (Run), and on the screen of a cell in the lines of the dates of its age limits; also, as the reason of the rules, inside the lines of a checklist that say that something is not judged or not decided (Run), in the blockers and warnings of the final confirmation (Closing) and on a past checklist (History)
- Arnaud: ok (chat, 2026-12-25)

### Text TX363
- Key: cannotJudgeManufactureDateNotADate
- Text: "its manufacture date is not a date of the calendar."
  - Origin: PROPOSED
- Shown: Cell age lines: the reason, inside cellAgeCannotBeJudged, when the manufacture date of the cell, with the day of the month that a general rule gives it, is not a day of the calendar; on the home screen and the screen of a unit under the line of the cell, on the screen of a cell, and in the row of the age of the cells of a checklist (Run), and on the screen of a cell in the lines of the dates of its age limits; also, as the reason of the rules, inside the lines of a checklist that say that something is not judged or not decided (Run), in the blockers and warnings of the final confirmation (Closing) and on a past checklist (History)
- Arnaud: ok (chat, 2026-12-25)

### Text TX364
- Key: cannotJudgeAgeLimit
- Text: "an age limit of its cell type cannot be read."
  - Origin: PROPOSED
- Shown: Cell age lines: the reason, inside cellAgeCannotBeJudged, when an age limit of the cell type cannot be counted; on the home screen and the screen of a unit under the line of the cell, on the screen of a cell, and in the row of the age of the cells of a checklist (Run), and on the screen of a cell in the lines of the dates of its age limits; also, as the reason of the rules, inside the lines of a checklist that say that something is not judged or not decided (Run), in the blockers and warnings of the final confirmation (Closing) and on a past checklist (History)
- Arnaud: ok (chat, 2026-12-25)

### Text TX365
- Key: cannotJudgeGeneralRule
- Text: "a general rule of the cell types is missing or cannot be read."
  - Origin: PROPOSED
- Shown: Cell age lines: the reason, inside cellAgeCannotBeJudged, when a general rule of the cell types file that the age needs is missing or cannot be read; on the home screen and the screen of a unit under the line of the cell, on the screen of a cell, and in the row of the age of the cells of a checklist (Run), and on the screen of a cell in the lines of the dates of its age limits; also, as the reason of the rules, inside the lines of a checklist that say that something is not judged or not decided (Run), in the blockers and warnings of the final confirmation (Closing) and on a past checklist (History)
- Arnaud: ok (chat, 2026-12-25)

### Text TX366
- Key: cannotJudgeOther
- Text: "the application cannot name the reason."
  - Origin: PROPOSED
- Shown: Cell age lines: the reason, inside cellAgeCannotBeJudged, for any other reason of the rules, so that it is shown and never dropped; on the home screen and the screen of a unit under the line of the cell, on the screen of a cell, and in the row of the age of the cells of a checklist (Run), and on the screen of a cell in the lines of the dates of its age limits; also, as the reason of the rules, inside the lines of a checklist that say that something is not judged or not decided (Run), in the blockers and warnings of the final confirmation (Closing) and on a past checklist (History)
- Arnaud: ok (chat, 2026-12-25)

### Text TX367
- Key: cellNotDecidedYet
- Text: "Not decided yet (question {question})."
  - Origin: PROPOSED
- Shown: Cell age lines: a neutral box, with no colour of a level, for each level of the age of a cell that a draft content sheet left open; on the screen of a cell and in the row of the age of the cells of a checklist (Run), never on the home screen nor on the screen of a unit; also on the screen of a cell, in the lines of the dates of its age limits, when a limit or a day waits for a question
- Placeholder {question}: the identifier of the open question of the content sheet, as the cell types file writes it; in the cell age lines, when the entry carries a reason and no question, the reason in words (one of the cannotJudge* texts) in its place
- Arnaud: ok (chat, 2026-12-25)

### Text TX368
- Key: cellAgeHeader
- Text: "Today"
  - Origin: PROPOSED
- Shown: Cell age lines: the heading above the warnings of the age of a cell on the screen of a cell (Cells), for an installed cell only, and only when there is something to show
- Arnaud: ok (chat, 2026-12-25)

### Text TX369
- Key: commonTryAgain
- Text: "Try again"
  - Origin: PROPOSED
- Shown: Refusals and shared words: the button under a sentence that says that a read of the data failed; a touch reads again; on every screen that reads its data with the shared reading body: Home, About, Settings, Levels, Units (a unit, the creation and the correction of a unit, the archived units), Cells (a cell, the form of a cell, the change and the removal of a cell), Run, Closing (the confirmation, the completed checklist), History (the list and a record) and Reminder lists; also on the settings under TX85 (settingsReadFailed), on the screen of a unit under TX55 (runStartReadFailed), and in the reminder lists of a unit and after a completed checklist under TX679 (reminderListsReadFailed)
- Arnaud: ok (chat, 2026-12-25)

### Text TX370
- Key: refusalRunInProgress
- Text: "A checklist is in progress on this unit: complete, abort or cancel it first."
  - Origin: PROPOSED
- Shown: Refusals and shared words: in a neutral box under the button of a write that was refused because a checklist is in progress on the unit: on Units, the save of the correction of a unit, the archive and the deletion of a unit; on Cells, the save of a new or corrected cell, the change of a cell, the removal of a cell, putting a removed cell back and the deletion of a cell
- Arnaud: ok (chat, 2026-12-25)

### Text TX371
- Key: refusalValuesPointToCell
- Text: "Values of recorded checklists point to this cell: its type and its position cannot be corrected. Change the cell instead."
  - Origin: PROPOSED
- Shown: Refusals and shared words: in a neutral box under the button that saves the correction of a cell (Cells), when the correction of its type or its position is refused because values of recorded checklists point to that cell
- Arnaud: ok (chat, 2026-12-25)

### Text TX372
- Key: refusalValuesPointToCellDelete
- Text: "Values of recorded checklists point to this cell: it cannot be deleted. Remove it instead."
  - Origin: PROPOSED
- Shown: Refusals and shared words: in a neutral box under the button of TX293 (cellDelete) on the screen of a cell (Cells), when the deletion is refused because values of recorded checklists point to that cell
- Arnaud: ok (chat, 2026-12-25)

### Text TX373
- Key: refusalRecordedRuns
- Text: "Checklists are recorded on this unit: it can be archived, not deleted."
  - Origin: PROPOSED
- Shown: Refusals and shared words: in a neutral box under the button of TX241 on the screen of a unit (Units), when the deletion is refused because a checklist is recorded on the unit; the button is offered only when none is recorded, so this is said only when one was recorded after the screen was read
- Arnaud: ok (chat, 2026-12-25)

### Text TX374
- Key: refusalArchivedUnit
- Text: "An archived unit cannot be the default unit."
  - Origin: PROPOSED
- Shown: Refusals and shared words: in a neutral box on the settings (Settings), when the choice of the default unit is refused because the unit chosen is archived
- Arnaud: ok (chat, 2026-12-25)

### Text TX375
- Key: refusalSecondInstalledCell
- Text: "Another cell is installed at this position."
  - Origin: PROPOSED
- Shown: Refusals and shared words: in a neutral box under the button of the write on Cells, when it is refused because another cell is installed at that position of the unit: the save of a new or corrected cell, and putting a removed cell back
- Arnaud: ok (chat, 2026-12-25)

### Text TX376
- Key: refusalCellBeyondCount
- Text: "This position is not one of the positions of the unit."
  - Origin: PROPOSED
- Shown: Refusals and shared words: in a neutral box under the button of the write on Cells, when it is refused because the position is not one of the unit: the save of a new or corrected cell, the change of a cell, and putting a removed cell back; on the correction of a unit (Units), TX252 (unitCountBelowCell) is said in its place
- Arnaud: ok (chat, 2026-12-25)

### Text TX377
- Key: refusalRemovalBeforeInstallation
- Text: "The removal date is before the installation date."
  - Origin: PROPOSED
- Shown: Refusals and shared words: in a neutral box under the button of the write on Cells, when it is refused because the removal date of a cell would come before its installation date: the save of a corrected cell, the removal of a cell and the change of a cell
- Arnaud: ok (chat, 2026-12-25)

### Text TX378
- Key: refusalCellsOverlap
- Text: "Two cells of this position would be installed on the same days."
  - Origin: PROPOSED
- Shown: Refusals and shared words: in a neutral box under the button of the write on Cells, when it is refused because two cells of one position would be installed on the same day: the save of a new or corrected cell, the removal of a cell, putting a removed cell back and the change of a cell
- Arnaud: ok (chat, 2026-12-25)

### Text TX379
- Key: refusalLevelNotShipped
- Text: "This level is no longer shipped by the application."
  - Origin: PROPOSED
- Shown: Refusals and shared words: on Levels, when the installed application no longer ships the level: in the dialog of a level under its number after a touch on its save button, and under the row of a level after a touch on the button of TX181 (levelsBackToShipped)
- Arnaud: ok (chat, 2026-12-25)

### Text TX380
- Key: refusalLevelNotDecided
- Text: "This level is not decided yet: it cannot be edited."
  - Origin: PROPOSED
- Shown: Refusals and shared words: on Levels: in a notice of the dialog of a level whose number cannot be edited, which the code shows for a level whose place, limit or cell type its sheet left undecided, for a limit that is not a bound, and for a level that the installed application no longer ships; and in the dialog under the number when a save is refused because the level is not decided
- Arnaud: ok (chat, 2026-12-25)

### Text TX381
- Key: refusalEmptyName
- Text: "Give the unit a name."
  - Origin: PROPOSED
- Shown: Refusals and shared words: on Units, under the field of the name: on the creation of a unit once the diver has left that field or touched the button of TX226 with the name empty or made of spaces only, and on the correction of a unit as soon as the name is empty or made of spaces only; also in a neutral box under the button of the write when the creation or the correction of a unit is refused for that reason
- Arnaud: ok (chat, 2026-12-25)

### Text TX382
- Key: refusalTextNotStorable
- Text: "This text has a character that cannot be stored."
  - Origin: PROPOSED
- Shown: Refusals and shared words: in a neutral box under the button of the write, when a typed text holds a character that the database cannot store as it was typed: on Units, the creation and the correction of a unit (its name); on Settings, the name of the diver
- Arnaud: ok (chat, 2026-12-25)

### Text TX383
- Key: refusalCellCountNotAllowed
- Text: "This model does not allow this number of cells."
  - Origin: PROPOSED
- Shown: Refusals and shared words: in a neutral box under the button of TX226 or TX250 (Units), when the creation or the correction of a unit is refused because its model does not allow that number of cells
- Arnaud: ok (chat, 2026-12-25)

### Text TX384
- Key: refusalOptionNotOfModel
- Text: "This option is not one of this model."
  - Origin: PROPOSED
- Shown: Refusals and shared words: in a neutral box under the button of TX226 or TX250 (Units), when the creation or the correction of a unit is refused because a hardware option is not one of its model
- Arnaud: ok (chat, 2026-12-25)

### Text TX385
- Key: refusalModelRetired
- Text: "This model is no longer shipped by the application."
  - Origin: PROPOSED
- Shown: Refusals and shared words: in a neutral box under the button of TX226 (Units), when the creation of a unit is refused because the installed application no longer ships the model chosen; the correction of a unit does not raise it
- Arnaud: ok (chat, 2026-12-25)

### Text TX386
- Key: refusalCellTypeNotOffered
- Text: "This cell type is no longer offered."
  - Origin: PROPOSED
- Shown: Refusals and shared words: in a neutral box under the button of the write on Cells, when it is refused because the cell type chosen can no longer be taken (retired, or not shipped by the installed application): the save of a new or corrected cell and the change of a cell
- Arnaud: ok (chat, 2026-12-25)

### Text TX387
- Key: refusalNotWholeCount
- Text: "Type a whole number."
  - Origin: PROPOSED
  - Origin: ANSWER GENERAL R11
- Shown: Refusals and shared words: on Levels, in the dialog of a level counted in months or in years, under the number, when a save is refused because the number typed is not whole
- Arnaud: ok (chat, 2026-12-25)

### Text TX388
- Key: refusalNumberNotStorable
- Text: "This number cannot be stored."
  - Origin: PROPOSED
- Shown: Refusals and shared words: on Levels, in the dialog of a level, under the number: when the number typed is too large or negative, as soon as the field is left or the save button is touched, before any write; and when a save is refused because the checklist file format cannot write that number
- Arnaud: ok (chat, 2026-12-25)

### Text TX389
- Key: refusalLevelsOutOfOrder
- Text: "With this number, the levels of this reading would be out of order."
  - Origin: PROPOSED
  - Origin: ANSWER GENERAL R11
- Shown: Refusals and shared words: on Levels, in the dialog of a level, under the number, when a save is refused because with that number the levels of one reading would be strictly out of order; two levels with the same number are not refused
- Arnaud: ok (chat, 2026-12-25)

### Text TX390
- Key: commonGoneUnit
- Text: "This unit no longer exists."
  - Origin: PROPOSED
- Shown: Refusals and shared words: when a unit was deleted meanwhile: in place of the screen of a unit or of its correction (Units), with no button; in a neutral box under the button of a write of a unit or of its cells that names it (Units, Cells); in place of the form of a new cell and of the change of a cell (Cells); on the settings (Settings) when the default unit chosen no longer exists
- Arnaud: ok (chat, 2026-12-25)

### Text TX391
- Key: commonGoneCell
- Text: "This cell no longer exists."
  - Origin: PROPOSED
- Shown: Refusals and shared words: when a cell was deleted meanwhile: in place of the screen of a cell, of its correction and of its removal (Cells), with no button; in a neutral box under the button of a write of that cell
- Arnaud: ok (chat, 2026-12-25)

### Text TX392
- Key: commonGoneModel
- Text: "This model no longer exists."
  - Origin: PROPOSED
- Shown: Refusals and shared words: in a neutral box under the button of TX226 (Units), when the creation of a unit is refused because its model no longer exists
- Arnaud: ok (chat, 2026-12-25)

### Text TX393
- Key: commonGoneLevel
- Text: "This level no longer exists."
  - Origin: PROPOSED
- Shown: Refusals and shared words: on Levels, when a level no longer exists: in place of the dialog of the level, under the number of that dialog after a save, and under the row of a level after a touch on the button of TX181 (levelsBackToShipped)
- Arnaud: ok (chat, 2026-12-25)

### Text TX394
- Key: commonWriteFailed
- Text: "The change could not be saved."
  - Origin: PROPOSED
- Shown: Refusals and shared words: when a write failed for a reason that is not a refusal: in a neutral box under the button of the write on Units (the creation, the correction, the archive, bringing back and the deletion of a unit) and on Cells (every write of a cell); on Levels, in the dialog of a level and under the row of a level; on Settings; on Home and on the screen of a unit, under the row of a checklist whose start could not be saved; on Run, under a timed step whose timer could not be saved
- Arnaud: ok (chat, 2026-12-25)

### Text TX395
- Key: runTitle
- Text: "Checklist"
  - Origin: PROPOSED
- Shown: Run: the title in the bar of the screen of a checklist when the frozen copy of its list gives no known title (it cannot be read, or the sheet has not decided it); also on Home and Units, as the title of the list in the lines about a checklist in progress, and on Closing, as the title of the final confirmation, when that copy has no title
- Arnaud: ok (chat, 2026-12-25)

### Text TX396
- Key: runUnitsSettingNotChosen
- Text: "Choose Metric or Imperial in the settings before you enter this value."
  - Origin: PROPOSED
- Shown: Run: under the number field of a depth or a weight of a checklist in progress while the Metric or Imperial setting is not chosen, in place of its unit, above the button runOpenSettings; also, after a number typed for such a value, in the sentence of its row that shows that number, on Run, on History and in the step lines of the final confirmation on Closing; on a closed checklist and on History, the field itself shows the number with no unit
- Arnaud: ok (chat, 2026-12-25)

### Text TX397
- Key: runOpenSettings
- Text: "Open the settings"
  - Origin: PROPOSED
- Shown: Run: the button under the number field of a depth or a weight of a checklist in progress while the Metric or Imperial setting is not chosen; it opens Settings
- Arnaud: ok (chat, 2026-12-25)

### Text TX398
- Key: runLoading
- Text: "Opening the checklist…"
  - Origin: PROPOSED
- Shown: Run: with a spinner, while the screen of a checklist reads it for the first time
- Arnaud: ok (chat, 2026-12-25)

### Text TX399
- Key: runReadFailed
- Text: "The checklist could not be read."
  - Origin: PROPOSED
- Shown: Run: in place of the list when a read of the checklist failed, with the button commonTryAgain
- Arnaud: ok (chat, 2026-12-25)

### Text TX400
- Key: runGone
- Text: "This checklist no longer exists."
  - Origin: PROPOSED
- Shown: Run: in place of the list when the checklist of the screen no longer exists (it was cancelled, or never existed)
- Arnaud: ok (chat, 2026-12-25)

### Text TX401
- Key: runUnreadableInProgress
- Text: "This checklist cannot be read: nothing of it can be shown, and it cannot be completed."
  - Origin: PROPOSED
- Shown: Run: in place of the list when the screen cannot read the checklist and the checklist is in progress
- Arnaud: ok (chat, 2026-12-25)

### Text TX402
- Key: runUnreadableClosed
- Text: "This checklist cannot be read: nothing of it can be shown."
  - Origin: PROPOSED
- Shown: Run: in place of the list when the screen cannot read the checklist and the checklist is completed or aborted
- Arnaud: ok (chat, 2026-12-25)

### Text TX403
- Key: runClosedCompleted
- Text: "This checklist is completed: it can no longer be changed."
  - Origin: PROPOSED
  - Origin: REQ "Once a checklist is marked completed it is immutable: it can be neither modified nor deleted (in the first version at least)."
- Shown: Run: the first line of the list when the checklist that the screen shows is completed; its controls then take no touch
- Arnaud: ok (chat, 2026-12-25)

### Text TX404
- Key: runClosedAborted
- Text: "This checklist was aborted: it can no longer be changed."
  - Origin: PROPOSED
  - Origin: REQ "An aborted checklist is kept in the history and is immutable like a completed one."
- Shown: Run: the first line of the list when the checklist that the screen shows is aborted; its controls then take no touch
- Arnaud: ok (chat, 2026-12-25)

### Text TX405
- Key: runProgress
- Text: "{done} / {total}"
  - Origin: PROPOSED
- Shown: Run: under the bar, at the end of its line, on every checklist the screen shows, in progress or closed
- Placeholder {done}: the number of steps of the checklist that are answered (passed, failed or skipped), as digits
- Placeholder {total}: the number of steps of the checklist, among the rows that apply to the unit (a reminder and a note have no tick and are not counted), as digits
- Arnaud: ok (chat, 2026-12-25)

### Text TX406
- Key: runProgressSpoken
- Text: "{done} of {total} steps answered"
  - Origin: PROPOSED
- Shown: Run: what a screen reader reads for the progress under the bar (runProgress), in place of it
- Placeholder {done}: the number of steps of the checklist that are answered (passed, failed or skipped)
- Placeholder {total}: the number of steps of the checklist, among the rows that apply to the unit
- Arnaud: ok (chat, 2026-12-25)

### Text TX407
- Key: runNumbered
- Text: "{number}. {text}"
  - Origin: PROPOSED
- Shown: Run: the text of a row that has a number (a step, a note, a sub-step with no tick of its own), beside the box of a step; also on History, in the rows of the record of a past checklist, which the same row widget draws read-only
- Placeholder {number}: the number of the row as the list gives it
- Placeholder {text}: the text of the row from the frozen copy of its list, every printed part after the other, each blank replaced by the value typed for it (a number in the unit of its field, a text as typed, a duration in hours and minutes), or by a blank of underscores when nothing is typed
- Arnaud: ok (chat, 2026-12-25)

### Text TX408
- Key: runReminder
- Text: "Reminder: {text}"
  - Origin: PROPOSED
  - Origin: REQ "A reminder that is one step inside a checklist, such as the FX CCR pre-jump drill, is shown in place, without a tick."
- Shown: Run: the text of a reminder row that has no number, after the icon of a reminder, with no box; also on History, in the rows of the record of a past checklist, which the same row widget draws read-only
- Placeholder {text}: the text of the row from the frozen copy of its list, every printed part after the other, each blank replaced by the value typed for it (a number in the unit of its field, a text as typed, a duration in hours and minutes), or by a blank of underscores when nothing is typed
- Arnaud: ok (chat, 2026-12-25)

### Text TX409
- Key: runReminderNumbered
- Text: "{number}. Reminder: {text}"
  - Origin: PROPOSED
  - Origin: REQ "A reminder that is one step inside a checklist, such as the FX CCR pre-jump drill, is shown in place, without a tick."
- Shown: Run: the text of a reminder row that has a number, after the icon of a reminder, with no box; also on History, in the rows of the record of a past checklist, which the same row widget draws read-only
- Placeholder {number}: the number of the row as the list gives it
- Placeholder {text}: the text of the row from the frozen copy of its list, every printed part after the other, each blank replaced by the value typed for it (a number in the unit of its field, a text as typed, a duration in hours and minutes), or by a blank of underscores when nothing is typed
- Arnaud: ok (chat, 2026-12-25)

### Text TX410
- Key: runBoxPass
- Text: "Step {number}, {text}, {state}: touch to mark it passed"
  - Origin: PROPOSED
  - Origin: REQ "The diver marks a step as passed in one touch, on the box of the row; "failed" and "skipped / not applicable" are behind a second, separate control on the same row."
- Shown: Run: what a screen reader reads for the box of a step, or of a sub-step with a tick of its own, of a checklist in progress, when the step is not passed and no save of it runs; a touch on the box marks it passed; not on a closed checklist nor on History, where runBoxReadOnly is read
- Placeholder {number}: the number of the step as the row shows it; for a sub-step, which has no number of its own, the number of the step it is shown under
- Placeholder {text}: the text of the row from the frozen copy of its list, every printed part after the other, each blank replaced by the value typed for it (a number in the unit of its field, a text as typed, a duration in hours and minutes), or by a blank of underscores when nothing is typed
- Placeholder {state}: the state of the step in words (runStateNotAnswered, runStatePassed, runStateFailed or runStateSkipped), inside runStepStateOptional when the tick of the step is known to be optional
- Arnaud: ok (chat, 2026-12-25)

### Text TX411
- Key: runBoxClear
- Text: "Step {number}, {text}, {state}: touch to clear it"
  - Origin: PROPOSED
- Shown: Run: what a screen reader reads for the box of a passed step, or sub-step with a tick of its own, of a checklist in progress, when no save of it runs; a touch on the box clears it; not on a closed checklist nor on History
- Placeholder {number}: the number of the step as the row shows it; for a sub-step, which has no number of its own, the number of the step it is shown under
- Placeholder {text}: the text of the row from the frozen copy of its list, every printed part after the other, each blank replaced by the value typed for it (a number in the unit of its field, a text as typed, a duration in hours and minutes), or by a blank of underscores when nothing is typed
- Placeholder {state}: the state of the step in words (runStateNotAnswered, runStatePassed, runStateFailed or runStateSkipped), inside runStepStateOptional when the tick of the step is known to be optional
- Arnaud: ok (chat, 2026-12-25)

### Text TX412
- Key: runBoxSaving
- Text: "Step {number}: saving…"
  - Origin: PROPOSED
- Shown: Run: what a screen reader reads for the box of a step of a checklist in progress while the answer given to it is being saved (the box then shows a spinner)
- Placeholder {number}: the number of the step as the row shows it; for a sub-step, which has no number of its own, the number of the step it is shown under
- Arnaud: ok (chat, 2026-12-25)

### Text TX413
- Key: runOtherAnswers
- Text: "Other answers for step {number}"
  - Origin: PROPOSED
  - Origin: REQ "The diver marks a step as passed in one touch, on the box of the row; "failed" and "skipped / not applicable" are behind a second, separate control on the same row."
- Shown: Run: the tooltip of the second control at the end of the row of a step that has a number, on a checklist in progress, which a screen reader also reads; the control opens the sheet of the other answers of the step; not on a closed checklist nor on History
- Placeholder {number}: the number of the step
- Arnaud: ok (chat, 2026-12-25)

### Text TX414
- Key: runOtherAnswersTitle
- Text: "Step {number}"
  - Origin: PROPOSED
- Shown: Run: the title of the sheet that the second control of a step opens, on a checklist in progress; for a sub-step, the text of the sub-step is shown under it
- Placeholder {number}: the number of the step as the row shows it; for a sub-step, which has no number of its own, the number of the step it is shown under
- Arnaud: ok (chat, 2026-12-25)

### Text TX415
- Key: runAnswerFailed
- Text: "Failed"
  - Origin: PROPOSED
  - Origin: REQ "a step that failed gets a "failed" mark, which is recorded."
  - Origin: REQ "A sentence always starts with a capital letter, in the whole application."
- Shown: Run: in the sheet of the other answers of a step, the choice that marks the step failed; always offered there
- Arnaud: ok (chat, 2026-12-25)

### Text TX416
- Key: runAnswerSkipped
- Text: "Skipped / not applicable"
  - Origin: PROPOSED
  - Origin: REQ "A step can also be "skipped / not applicable", a state of its own, distinct from done."
  - Origin: REQ "A sentence always starts with a capital letter, in the whole application."
- Shown: Run: in the sheet of the other answers of a step, the choice that marks the step skipped; offered only on a step that may be skipped
- Arnaud: ok (chat, 2026-12-25)

### Text TX417
- Key: runAnswerClear
- Text: "Clear the answer"
  - Origin: PROPOSED
- Shown: Run: in the sheet of the other answers of a step, the choice that clears its answer; offered only when the step is answered
- Arnaud: ok (chat, 2026-12-25)

### Text TX418
- Key: runStateNotAnswered
- Text: "Not answered"
  - Origin: PROPOSED
- Shown: Run: in bold under the text of a step that is not answered, and inside what a screen reader reads for its box; also on History, in the rows of the record of a past checklist, which the same row widget draws read-only
- Arnaud: ok (chat, 2026-12-25)

### Text TX419
- Key: runStatePassed
- Text: "Passed"
  - Origin: PROPOSED
- Shown: Run: in bold under the text of a passed step, and inside what a screen reader reads for its box; also on History, in the rows of the record of a past checklist, which the same row widget draws read-only
- Arnaud: ok (chat, 2026-12-25)

### Text TX420
- Key: runStateFailed
- Text: "Failed"
  - Origin: PROPOSED
  - Origin: REQ "a step that failed gets a "failed" mark, which is recorded."
  - Origin: REQ "A sentence always starts with a capital letter, in the whole application."
- Shown: Run: in bold under the text of a failed step, and inside what a screen reader reads for its box; also on History, in the rows of the record of a past checklist, which the same row widget draws read-only
- Arnaud: ok (chat, 2026-12-25)

### Text TX421
- Key: runStateSkipped
- Text: "Skipped / not applicable"
  - Origin: PROPOSED
  - Origin: REQ "A step can also be "skipped / not applicable", a state of its own, distinct from done."
  - Origin: REQ "A sentence always starts with a capital letter, in the whole application."
- Shown: Run: in bold under the text of a skipped step, and inside what a screen reader reads for its box; also on History, in the rows of the record of a past checklist, which the same row widget draws read-only
- Arnaud: ok (chat, 2026-12-25)

### Text TX422
- Key: runStepStateOptional
- Text: "{state} (optional step)"
  - Origin: PROPOSED
  - Origin: REQ "a checklist can be completed with a step left unanswered if and only if that step is marked optional."
- Shown: Run: in bold under the text of a step whose tick is known to be optional, in place of the state alone, and inside what a screen reader reads for its box; also on History, in the rows of the record of a past checklist, which the same row widget draws read-only
- Placeholder {state}: the state of the step in words: runStateNotAnswered, runStatePassed, runStateFailed or runStateSkipped
- Arnaud: ok (chat, 2026-12-25)

### Text TX423
- Key: runTickNotDecided
- Text: "Whether this step may be left unanswered is not decided yet (question {question})."
  - Origin: PROPOSED
- Shown: Run: a neutral line under a step whose tick (mandatory or optional) its content sheet has not decided; also on History, in the rows of the record of a past checklist, which the same row widget draws read-only
- Placeholder {question}: the identifier of the question that the content sheet leaves open, as the checklist file of the run writes it (docs/step-7/checklist-format.md)
- Arnaud: ok (chat, 2026-12-25)

### Text TX424
- Key: runKindNotDecided
- Text: "What this row is, is not decided yet (question {question}): nothing can be entered here."
  - Origin: PROPOSED
- Shown: Run: a neutral line under the text of a row whose kind its content sheet has not decided; also on History, in the rows of the record of a past checklist, which the same row widget draws read-only
- Placeholder {question}: the identifier of the question that the content sheet leaves open, as the checklist file of the run writes it (docs/step-7/checklist-format.md)
- Arnaud: ok (chat, 2026-12-25)

### Text TX425
- Key: runAppliesNotDecided
- Text: "Whether this row applies to the unit is not decided yet (question {question}): it is shown."
  - Origin: PROPOSED
- Shown: Run: a neutral line under a row whose hardware its content sheet has not decided; also on History, in the rows of the record of a past checklist, which the same row widget draws read-only
- Placeholder {question}: the identifier of the question that the content sheet leaves open, as the checklist file of the run writes it (docs/step-7/checklist-format.md); when the run view gives a reason in place of a question (whyText in lib/ui/run/run_texts.dart), that reason in words, one of the texts of the reasons of the rules
- Arnaud: ok (chat, 2026-12-25)

### Text TX426
- Key: runValuesNotDecided
- Text: "Whether this row has values to enter is not decided yet (question {question})."
  - Origin: PROPOSED
- Shown: Run: a neutral line under a row whose values its content sheet has not decided; also on History, in the rows of the record of a past checklist, which the same row widget draws read-only
- Placeholder {question}: the identifier of the question that the content sheet leaves open, as the checklist file of the run writes it (docs/step-7/checklist-format.md); when the run view gives a reason in place of a question (whyText in lib/ui/run/run_texts.dart), that reason in words, one of the texts of the reasons of the rules
- Arnaud: ok (chat, 2026-12-25)

### Text TX427
- Key: runSectionTitleNotDecided
- Text: "The title of this section is not decided yet (question {question})."
  - Origin: PROPOSED
- Shown: Run: a neutral line in place of the title of a section that its content sheet has not decided; also on History, in the record of a past checklist
- Placeholder {question}: the identifier of the question that the content sheet leaves open, as the checklist file of the run writes it (docs/step-7/checklist-format.md)
- Arnaud: ok (chat, 2026-12-25)

### Text TX428
- Key: runNotDecidedYet
- Text: "Not decided yet (question {question})."
  - Origin: PROPOSED
- Shown: Run: in place of a text of the list that its content sheet has not decided (the text of a row, an option, the label of a value or of a column of a worksheet, a text of the application shown with a row), and in a neutral judgement box that waits for a question; also on History, in the history list and the record of a past checklist (its title, its rows, its judgements), and on Closing, in the final confirmation (its title, the labels of the values, the lines of what stops a completion)
- Placeholder {question}: the identifier of the question that the content sheet leaves open, as the checklist file of the run writes it (docs/step-7/checklist-format.md)
- Arnaud: ok (chat, 2026-12-25)

### Text TX429
- Key: runNotJudged
- Text: "Not judged: {reason}"
  - Origin: PROPOSED
- Shown: Run: in a neutral judgement box where the rules could not judge something, with why; also inside the line of a cell that takes no value (runCellTakesNoValue); also on Closing, in the judgements and the lines of what stops a completion of the final confirmation, and on History, in the record of a past checklist
- Placeholder {reason}: the reason the rules give, in words: runReasonNoCell, runReasonZeroDivisor, or one of the texts of the reasons about cells and general rules (cannotJudgeCellTypeUnknown, cannotJudgeManufactureDateNotADate, cannotJudgeAgeLimit, cannotJudgeGeneralRule, cannotJudgeOther)
- Arnaud: ok (chat, 2026-12-25)

### Text TX430
- Key: runReasonNoCell
- Text: "no cell is known for this value."
  - Origin: PROPOSED
- Shown: Run: the reason inside runNotJudged when a value of a cell is about no cell; also where a reason stands in place of a question (runAppliesNotDecided, runValuesNotDecided, runUnitNotDecided, runWarningAtLeast); also on Closing, in the list of the final confirmation, and on History, in the record of a past checklist
- Arnaud: ok (chat, 2026-12-25)

### Text TX431
- Key: runReasonZeroDivisor
- Text: "a number the computation divides by is zero."
  - Origin: PROPOSED
- Shown: Run: the reason inside runNotJudged when a number that a computation divides by is zero; also where a reason stands in place of a question (runAppliesNotDecided, runValuesNotDecided, runUnitNotDecided, runWarningAtLeast); also on Closing, in the list of the final confirmation, and on History, in the record of a past checklist
- Arnaud: ok (chat, 2026-12-25)

### Text TX432
- Key: runWarningAtLeast
- Text: "{level}, or higher: not decided yet (question {questions}). {text}"
  - Origin: PROPOSED
- Shown: Run: a judgement box in the colours of its level, under the thing it judges (a value, a step, a timer, or the checklist as a whole at the top of the list), for a warning whose level is at least that level and may be higher until its questions are answered; also on Closing, in the list of the final confirmation, and on History, in the record of a past checklist; on History, for an aborted checklist that could not be judged when it was aborted, its text is historyNotJudgedAtAbort
- Placeholder {level}: the word of the level of the warning: warningLevelInfo, warningLevelWarning or warningLevelCritical
- Placeholder {questions}: what may raise the level, one after the other separated by a comma and a space: for each, the identifier of the question that the content sheet leaves open, as the checklist file of the run writes it (docs/step-7/checklist-format.md); when the run view gives a reason in place of a question (whyText in lib/ui/run/run_texts.dart), that reason in words, one of the texts of the reasons of the rules
- Placeholder {text}: what the warning says: one of the warning sentences of the run (runWarningAbove to runWarningNotJudgedAtClosing) or of the cells (cellAgeReachedNoLimit, cellAgeNearingLimitNoLimit, cellInstallationDateMissing, cellManufactureDateMissing); historyNotJudgedAtAbort on History in the case said above
- Arnaud: ok (chat, 2026-12-25)

### Text TX433
- Key: runWarningAbove
- Text: "Above {limit}."
  - Origin: PROPOSED
  - Origin: REQ "A printed limit is read as it is written: ">" or "<" leaves the number itself outside the limit, and "between", "min", "max" or "x to y" keep it inside."
- Shown: Run: the text of a warning box (after the word of its level, or inside runWarningAtLeast) raised by a typed or computed value above a limit whose number itself does not raise it; also on Closing, in the list of the final confirmation, and on History, in the record of a past checklist
- Placeholder {limit}: the number of the limit that raised the warning, from the frozen checklist, as stored with the decimal mark of the phone; with its unit after it (runNumberWithUnit) when the limit has one: runUnitMonths or runUnitYears, or the unit as the checklist file writes it
- Arnaud: ok (chat, 2026-12-25)

### Text TX434
- Key: runWarningAtOrAbove
- Text: "At or above {limit}."
  - Origin: PROPOSED
  - Origin: REQ "A printed limit is read as it is written: ">" or "<" leaves the number itself outside the limit, and "between", "min", "max" or "x to y" keep it inside."
- Shown: Run: the text of a warning box (after the word of its level, or inside runWarningAtLeast) raised by a typed or computed value at or above a limit whose number itself raises it; also on Closing, in the list of the final confirmation, and on History, in the record of a past checklist
- Placeholder {limit}: the number of the limit that raised the warning, from the frozen checklist, as stored with the decimal mark of the phone; with its unit after it (runNumberWithUnit) when the limit has one: runUnitMonths or runUnitYears, or the unit as the checklist file writes it
- Arnaud: ok (chat, 2026-12-25)

### Text TX435
- Key: runWarningBelow
- Text: "Below {limit}."
  - Origin: PROPOSED
  - Origin: REQ "A printed limit is read as it is written: ">" or "<" leaves the number itself outside the limit, and "between", "min", "max" or "x to y" keep it inside."
- Shown: Run: the text of a warning box (after the word of its level, or inside runWarningAtLeast) raised by a typed or computed value below a limit whose number itself does not raise it; also on Closing, in the list of the final confirmation, and on History, in the record of a past checklist
- Placeholder {limit}: the number of the limit that raised the warning, from the frozen checklist, as stored with the decimal mark of the phone; with its unit after it (runNumberWithUnit) when the limit has one: runUnitMonths or runUnitYears, or the unit as the checklist file writes it
- Arnaud: ok (chat, 2026-12-25)

### Text TX436
- Key: runWarningAtOrBelow
- Text: "At or below {limit}."
  - Origin: PROPOSED
  - Origin: REQ "A printed limit is read as it is written: ">" or "<" leaves the number itself outside the limit, and "between", "min", "max" or "x to y" keep it inside."
- Shown: Run: the text of a warning box (after the word of its level, or inside runWarningAtLeast) raised by a typed or computed value at or below a limit whose number itself raises it; also on Closing, in the list of the final confirmation, and on History, in the record of a past checklist
- Placeholder {limit}: the number of the limit that raised the warning, from the frozen checklist, as stored with the decimal mark of the phone; with its unit after it (runNumberWithUnit) when the limit has one: runUnitMonths or runUnitYears, or the unit as the checklist file writes it
- Arnaud: ok (chat, 2026-12-25)

### Text TX437
- Key: runWarningOutsideLimit
- Text: "Outside a limit of the checklist."
  - Origin: PROPOSED
- Shown: Run: the text of a warning box raised by a typed or computed value outside a limit that is not one number on one side (a tolerance), or whose side, or whether its number itself raises it, is left open; also on Closing, in the list of the final confirmation, and on History, in the record of a past checklist
- Arnaud: ok (chat, 2026-12-25)

### Text TX438
- Key: runWarningAnswersRule
- Text: "Does not agree with another answer of this checklist."
  - Origin: PROPOSED
- Shown: Run: the text of a warning box raised by a rule between two answers of the checklist; also on Closing, in the list of the final confirmation, and on History, in the record of a past checklist
- Arnaud: ok (chat, 2026-12-25)

### Text TX439
- Key: runWarningFailedStep
- Text: "This step failed."
  - Origin: PROPOSED
  - Origin: REQ "A failed step is a warning if the step is optional and a critical warning if it is mandatory, which means every step that is not optional."
- Shown: Run: the text of the warning box of a failed step, under the step; also on Closing, in the list of the final confirmation, and on History, in the record of a past checklist
- Arnaud: ok (chat, 2026-12-25)

### Text TX440
- Key: runWarningTimedTestStopped
- Text: "The test was stopped before its duration."
  - Origin: PROPOSED
  - Origin: REQ "A timed test stopped before its duration is recorded and is a warning; this includes the pre-breathe."
- Shown: Run: the text of the warning box of a timed test that was stopped before its duration, under its timer; also on Closing, in the list of the final confirmation, and on History, in the record of a past checklist
- Arnaud: ok (chat, 2026-12-25)

### Text TX441
- Key: runWarningSolidStateZero
- Text: "The solid state sensor reads 0 mV in air."
  - Origin: PROPOSED
  - Origin: REQ "When a solid state sensor reads 0 mV in air, it is a critical warning: the potential causes are multiple (lack of power, faulty wiring, sensor failure, reversed polarity, etc.) but are all life threatening."
- Shown: Run: the text of the warning box raised when a solid state sensor reads 0 mV in air, under the value of the cell; also on Closing, in the list of the final confirmation, and on History, in the record of a past checklist
- Arnaud: ok (chat, 2026-12-25)

### Text TX442
- Key: runWarningNotJudgedAtClosing
- Text: "This checklist could not be judged when it was closed."
  - Origin: PROPOSED
- Shown: Run: the text of the warning box that a closing recorded for a checklist that the rules could not judge, in a judgement box of a closed checklist; also on Closing, and on History in the record of a past checklist that was not aborted (an aborted one shows historyNotJudgedAtAbort in its place)
- Arnaud: ok (chat, 2026-12-25)

### Text TX443
- Key: runNumberWithUnit
- Text: "{number} {unit}"
  - Origin: PROPOSED
- Shown: Run: a number followed by its unit: inside the text of a warning that names its limit; in the sentence of a row, for a number typed for a value whose unit follows the Metric or Imperial setting or is not decided; as the value of a number field on a closed checklist; also on History (the same places in a record) and on Closing (the warnings and the step lines of the final confirmation)
- Placeholder {number}: the number as stored, with the decimal mark of the phone and the decimals as typed
- Placeholder {unit}: the unit in words or symbols: runUnitMetres, runUnitFeet, runUnitKilograms, runUnitPounds, runUnitMonths or runUnitYears, the unit as the checklist file writes it, or the sentence runUnitsSettingNotChosen or runUnitNotDecided when the unit is not known
- Arnaud: ok (chat, 2026-12-25)

### Text TX444
- Key: runLabelledValue
- Text: "{label}: {value}"
  - Origin: PROPOSED
- Shown: Run: a value shown with no field, its label then the value: the values of a closed checklist (a number, a text, a duration in hours and minutes, the date and the time), also as what a screen reader reads for a value of a worksheet table; also on History, in the head of a record (the diver, the location, the buddy and the other lines of its head), its free notes and its rows
- Placeholder {label}: the label of the value, of the field or of the line, with no colon at its end
- Placeholder {value}: the value as shown (a number with its unit, a text, a duration, the date and the time, the free notes) or runNoValue when nothing is stored
- Arnaud: ok (chat, 2026-12-25)

### Text TX445
- Key: runNoValue
- Text: "nothing entered"
  - Origin: PROPOSED
- Shown: Run: in place of a value with nothing stored, after its label (runLabelledValue), on a closed checklist; also on History, in the head of a record, its free notes and its rows
- Arnaud: ok (chat, 2026-12-25)

### Text TX446
- Key: runUnitMetres
- Text: "m"
  - Origin: PROPOSED
  - Origin: REQ "the Imperial setting only changes depths to feet and weights to pounds (lb)."
- Shown: Run: beside the number field of a depth under the Metric setting; also after a number typed for a depth in the sentence of its row and as the value on a closed checklist; also on History and on Closing, where the same sentence is shown
- Arnaud: ok (chat, 2026-12-25)

### Text TX447
- Key: runUnitFeet
- Text: "ft"
  - Origin: PROPOSED
  - Origin: REQ "the Imperial setting only changes depths to feet and weights to pounds (lb)."
- Shown: Run: beside the number field of a depth under the Imperial setting; also after a number typed for a depth in the sentence of its row and as the value on a closed checklist; also on History and on Closing, where the same sentence is shown
- Arnaud: ok (chat, 2026-12-25)

### Text TX448
- Key: runUnitKilograms
- Text: "kg"
  - Origin: PROPOSED
  - Origin: REQ "the Imperial setting only changes depths to feet and weights to pounds (lb)."
- Shown: Run: beside the number field of a weight under the Metric setting; also after a number typed for a weight in the sentence of its row and as the value on a closed checklist; also on History and on Closing, where the same sentence is shown
- Arnaud: ok (chat, 2026-12-25)

### Text TX449
- Key: runUnitPounds
- Text: "lb"
  - Origin: PROPOSED
  - Origin: REQ "the Imperial setting only changes depths to feet and weights to pounds (lb)."
- Shown: Run: beside the number field of a weight under the Imperial setting; also after a number typed for a weight in the sentence of its row and as the value on a closed checklist; also on History and on Closing, where the same sentence is shown
- Arnaud: ok (chat, 2026-12-25)

### Text TX450
- Key: runUnitMonths
- Text: "months"
  - Origin: PROPOSED
- Shown: Run: the unit of a value or a limit in months: beside its field, after its value on a closed checklist, and after the number of a limit inside the text of a warning; also on History and on Closing, where the same values and warnings are shown
- Arnaud: ok (chat, 2026-12-25)

### Text TX451
- Key: runUnitYears
- Text: "years"
  - Origin: PROPOSED
- Shown: Run: the unit of a value or a limit in years: beside its field, after its value on a closed checklist, and after the number of a limit inside the text of a warning; also on History and on Closing, where the same values and warnings are shown
- Arnaud: ok (chat, 2026-12-25)

### Text TX452
- Key: runUnitNotDecided
- Text: "Unit not decided yet (question {question})"
  - Origin: PROPOSED
- Shown: Run: a neutral line under the number field of a value whose unit its content sheet has not decided, in place of its unit; also after the number typed for it, in the sentence of its row and as its value on a closed checklist; also on History and on Closing, where the same sentence is shown
- Placeholder {question}: the identifier of the question that the content sheet leaves open, as the checklist file of the run writes it (docs/step-7/checklist-format.md); when the run view gives a reason in place of a question (whyText in lib/ui/run/run_texts.dart), that reason in words, one of the texts of the reasons of the rules
- Arnaud: ok (chat, 2026-12-25)

### Text TX453
- Key: runRequired
- Text: "Required"
  - Origin: PROPOSED
  - Origin: REQ "If a field is marked mandatory, a value is needed to move forward: a checklist cannot be completed while a mandatory value is missing."
- Shown: Run: under a field of a value of a checklist in progress (a number field, also in the table of a worksheet, a text field or the two fields of a value in hours and minutes), while it holds no value, when the value is required: on a mandatory step, a step whose tick is not decided, an optional step that is passed, or a row with no tick
- Arnaud: ok (chat, 2026-12-25)

### Text TX454
- Key: runOptional
- Text: "Optional"
  - Origin: PROPOSED
- Shown: Run: under a field of a value of a checklist in progress (a number field, also in the table of a worksheet, a text field or the two fields of a value in hours and minutes), while it holds no value, when the value may stay empty; also under the fields of the location and of the buddy of the head of the list
- Arnaud: ok (chat, 2026-12-25)

### Text TX455
- Key: runRequiredNotDecided
- Text: "Whether this value is required is not decided yet (question {question})."
  - Origin: PROPOSED
- Shown: Run: under a field of a value of a checklist in progress (a number field, also in the table of a worksheet, a text field or the two fields of a value in hours and minutes), while it holds no value, when its content sheet has not decided whether the value is required
- Placeholder {question}: the identifier of the question that the content sheet leaves open, as the checklist file of the run writes it (docs/step-7/checklist-format.md)
- Arnaud: ok (chat, 2026-12-25)

### Text TX456
- Key: runMissing
- Text: "Missing: needed to complete the checklist."
  - Origin: PROPOSED
  - Origin: REQ "If a field is marked mandatory, a value is needed to move forward: a checklist cannot be completed while a mandatory value is missing."
- Shown: Run: under a field of a value of a checklist in progress (a number field, also in the table of a worksheet, a text field or the two fields of a value in hours and minutes), once the field has lost the focus, where the run view says that the empty value stops a completion
- Arnaud: ok (chat, 2026-12-25)

### Text TX457
- Key: runNotANumber
- Text: "Not a number yet: kept as typed, and counted as missing."
  - Origin: PROPOSED
- Shown: Run: a neutral line under a number field of a checklist in progress whose typed text is not a number, once the field has lost the focus; under the value kept as typed on a closed checklist; also on History, in the record of a past checklist
- Arnaud: ok (chat, 2026-12-25)

### Text TX458
- Key: runNotSaved
- Text: "Not saved: what you entered is still shown here."
  - Origin: PROPOSED
- Shown: Run: a neutral line under a field, under a step or under the date and the time of a checklist in progress, when the save of what was typed or answered failed
- Arnaud: ok (chat, 2026-12-25)

### Text TX459
- Key: runNotSavedNotStorable
- Text: "Not saved: this cannot be stored as typed."
  - Origin: PROPOSED
- Shown: Run: a neutral line under a field or a step of a checklist in progress, when the database cannot store what was typed
- Arnaud: ok (chat, 2026-12-25)

### Text TX460
- Key: runNotSavedClosed
- Text: "Not saved: the checklist was closed or cancelled."
  - Origin: PROPOSED
- Shown: Run: a neutral line under a field or a step, when a save is refused because the checklist was closed or cancelled meanwhile
- Arnaud: ok (chat, 2026-12-25)

### Text TX461
- Key: runValueTypeNotDecided
- Text: "What this value is, is not decided yet (question {question}): it cannot be entered."
  - Origin: PROPOSED
- Shown: Run: a neutral line above the place of a value whose type its content sheet has not decided; also on History, in the rows of the record of a past checklist, which the same row widget draws read-only
- Placeholder {question}: the identifier of the question that the content sheet leaves open, as the checklist file of the run writes it (docs/step-7/checklist-format.md)
- Arnaud: ok (chat, 2026-12-25)

### Text TX462
- Key: runCannotBeTyped
- Text: "This value cannot be entered in this version of the application: the free notes can hold it."
  - Origin: PROPOSED
- Shown: Run: a neutral line under the label of a value whose type is a choice or a date, in place of a field; also on History, in the rows of the record of a past checklist, which the same row widget draws read-only
- Arnaud: ok (chat, 2026-12-25)

### Text TX463
- Key: runValueLabel
- Text: "Value"
  - Origin: PROPOSED
- Shown: Run: the label of a value whose list gives none, on its field or before its value; also on History, in the rows of the record of a past checklist, which the same row widget draws read-only
- Arnaud: ok (chat, 2026-12-25)

### Text TX464
- Key: runCellValue
- Text: "Cell {position}, {label}"
  - Origin: PROPOSED
  - Origin: REQ "The cells are entered in the order of the dive computer."
- Shown: Run: the label of the field, or of the value on a closed checklist, of one cell of a value per cell; also on History, in the rows of the record of a past checklist, which the same row widget draws read-only
- Placeholder {position}: the position of the cell in the unit, a whole number, in the order of the dive computer
- Placeholder {label}: the label of the value, from the list, or runValueLabel, or runNotDecidedYet
- Arnaud: ok (chat, 2026-12-25)

### Text TX465
- Key: runStepValueSpoken
- Text: "Step {number}, {label}"
  - Origin: PROPOSED
- Shown: Run: what a screen reader reads as the name of a field of a step on a checklist in progress, also a field of a worksheet table; for a sub-step with no number of its own, the label of the field is read after it
- Placeholder {number}: the number of the step as the row shows it; for a sub-step, which has no number of its own, the number of the step it is shown under
- Placeholder {label}: the label of the field (with its cell, runCellValue, for a value per cell); for a sub-step with no number of its own, the text of the sub-step as its row shows it
- Arnaud: ok (chat, 2026-12-25)

### Text TX466
- Key: runCellNone
- Text: "Cell {position}: no cell is recorded at this position on the date of the checklist. This version of the application cannot record a value for it."
  - Origin: PROPOSED
- Shown: Run: a neutral line in place of the field of one cell of a value per cell, on a checklist in progress, when no cell is recorded at that position on the date of the checklist; also in place of the age of that cell (runCellAge) on Run, on a closed checklist and on History
- Placeholder {position}: the position of the cell in the unit, a whole number, in the order of the dive computer
- Arnaud: ok (chat, 2026-12-25)

### Text TX467
- Key: runCellSeveral
- Text: "Cell {position}: several cells are installed at this position on the date of the checklist; which one was read is not guessed, so nothing can be entered for it."
  - Origin: PROPOSED
- Shown: Run: a neutral line in place of the field of one cell of a value per cell, on a checklist in progress, when several cells are installed at that position on the date of the checklist; also in place of the age of that cell (runCellAge) on Run, on a closed checklist and on History
- Placeholder {position}: the position of the cell in the unit, a whole number, in the order of the dive computer
- Arnaud: ok (chat, 2026-12-25)

### Text TX468
- Key: runCellTakesNoValue
- Text: "Cell {position}: nothing can be entered for this cell. {why}"
  - Origin: PROPOSED
- Shown: Run: a neutral line in place of the field of one cell of a value per cell, on a checklist in progress, when the run view says that the cell takes no value; also in place of the age of that cell (runCellAge) on Run, on a closed checklist and on History
- Placeholder {position}: the position of the cell in the unit, a whole number, in the order of the dive computer
- Placeholder {why}: why the cell takes no value: runNotDecidedYet with its question, or runNotJudged with its reason
- Arnaud: ok (chat, 2026-12-25)

### Text TX469
- Key: runNothingToEnter
- Text: "Nothing can be entered here."
  - Origin: PROPOSED
- Shown: Run: a neutral line in place of the field of a value, on a checklist in progress, when nothing can be saved there and the run view gives no other reason; also in place of the age of a cell (runCellAge) on Run, on a closed checklist and on History
- Arnaud: ok (chat, 2026-12-25)

### Text TX470
- Key: runCellAge
- Text: "Cell {position}: {age}, installed on {date}"
  - Origin: PROPOSED
- Shown: Run: one line per cell, in the order of the positions, for a value of the type cell age from installation (row R10 of the Sidewinder list); also on History, in the rows of the record of a past checklist, which the same row widget draws read-only
- Placeholder {position}: the position of the cell in the unit, a whole number, in the order of the dive computer
- Placeholder {age}: the age of the cell on the date of the checklist in whole months or years, in words (ageMonths or ageYears)
- Placeholder {date}: the installation date of the cell, written YYYY-MM-DD
- Arnaud: ok (chat, 2026-12-25)

### Text TX471
- Key: runCellAgeNotCounted
- Text: "Cell {position}: installed on {date}; its age cannot be counted."
  - Origin: PROPOSED
- Shown: Run: in place of runCellAge, for a cell whose installation date is known and whose age cannot be counted in whole months or years; also on History, in the rows of the record of a past checklist, which the same row widget draws read-only
- Placeholder {position}: the position of the cell in the unit, a whole number, in the order of the dive computer
- Placeholder {date}: the installation date of the cell, written YYYY-MM-DD
- Arnaud: ok (chat, 2026-12-25)

### Text TX472
- Key: runCellAgeNoDate
- Text: "Cell {position}: no installation date, so its age cannot be counted."
  - Origin: PROPOSED
- Shown: Run: in place of runCellAge, for a cell with no installation date; also on History, in the rows of the record of a past checklist, which the same row widget draws read-only
- Placeholder {position}: the position of the cell in the unit, a whole number, in the order of the dive computer
- Arnaud: ok (chat, 2026-12-25)

### Text TX473
- Key: runDurationSeconds
- Text: "{number} s"
  - Origin: PROPOSED
- Shown: Run: in the fallback of the timer of a timed step, inside runTimerMinimum or runTimerMaximum, for a duration in seconds. Found only in the fallback of a timer that the run screen draws when no part draws the timer (RunTimerFallback in lib/ui/run/run_rows.dart). The routes of the application give the run screen and the History record the parts of M6 (M6RunRowParts), which always draw a timer: no screen of the application as built reaches this text
- Placeholder {number}: the number of the duration from the checklist, as stored, with the decimal mark of the phone
- Arnaud: ok (chat, 2026-12-25)

### Text TX474
- Key: runDurationMinutes
- Text: "{number} min"
  - Origin: PROPOSED
- Shown: Run: in the fallback of the timer of a timed step, inside runTimerMinimum or runTimerMaximum, for a duration in minutes. Found only in the fallback of a timer that the run screen draws when no part draws the timer (RunTimerFallback in lib/ui/run/run_rows.dart). The routes of the application give the run screen and the History record the parts of M6 (M6RunRowParts), which always draw a timer: no screen of the application as built reaches this text
- Placeholder {number}: the number of the duration from the checklist, as stored, with the decimal mark of the phone
- Arnaud: ok (chat, 2026-12-25)

### Text TX475
- Key: runDurationHoursUnit
- Text: "h"
  - Origin: PROPOSED
- Shown: Run: beside the field of the hours of a value in hours and minutes (row R22 of the Sidewinder list), on a checklist in progress; above that field when there is no room beside it
- Arnaud: ok (chat, 2026-12-25)

### Text TX476
- Key: runDurationMinutesUnit
- Text: "min"
  - Origin: PROPOSED
- Shown: Run: beside the field of the minutes of a value in hours and minutes, on a checklist in progress; above that field when there is no room beside it
- Arnaud: ok (chat, 2026-12-25)

### Text TX477
- Key: runDurationHoursWord
- Text: "hours"
  - Origin: PROPOSED
- Shown: Run: what a screen reader reads of the field of the hours of a value in hours and minutes, on a checklist in progress, after the name of the value and before its requirement
- Arnaud: ok (chat, 2026-12-25)

### Text TX478
- Key: runDurationMinutesWord
- Text: "minutes"
  - Origin: PROPOSED
- Shown: Run: what a screen reader reads of the field of the minutes of a value in hours and minutes, on a checklist in progress, after the name of the value and before its requirement
- Arnaud: ok (chat, 2026-12-25)

### Text TX479
- Key: runDurationShown
- Text: "{hours} h {minutes} min"
  - Origin: PROPOSED
- Shown: Run: a value in hours and minutes that holds a duration, in the sentence of its row in place of its blank, and after its label on a closed checklist; also on History (the same places in a record) and on Closing (the step lines of the final confirmation)
- Placeholder {hours}: the whole hours of the duration, 0 included, as digits
- Placeholder {minutes}: the minutes left after the whole hours, 0 to 59, as digits
- Arnaud: ok (chat, 2026-12-25)

### Text TX480
- Key: runDurationSpoken
- Text: "{hours, plural, =1{1 hour} other{{hours} hours}} {minutes, plural, =1{1 minute} other{{minutes} minutes}}"
  - Origin: PROPOSED
- Shown: Run: what a screen reader reads for a value in hours and minutes that holds a duration, after its label, on a closed checklist; also on History, in the record of a past checklist
- Placeholder {hours}: the whole hours of the duration, 0 included
- Placeholder {minutes}: the minutes left after the whole hours, 0 to 59
- Arnaud: ok (chat, 2026-12-25)

### Text TX481
- Key: runDurationMinutesRange
- Text: "The minutes go from 0 to 59."
  - Origin: PROPOSED
- Shown: Run: a neutral line under the two fields of a value in hours and minutes of a checklist in progress whose minutes field holds 60 or more, once neither field has the focus; under the value kept as typed on a closed checklist; also on History, in the record of a past checklist
- Arnaud: ok (chat, 2026-12-25)

### Text TX482
- Key: runDurationNotReadable
- Text: "The value stored here cannot be read by this version of the application."
  - Origin: PROPOSED
- Shown: Run: a neutral line under the two empty fields of a value in hours and minutes whose stored form cannot be read, on a checklist in progress; in place of the value on a closed checklist; also on History, in the record of a past checklist
- Arnaud: ok (chat, 2026-12-25)

### Text TX483
- Key: runTimerMinimum
- Text: "Duration of the test: at least {duration}."
  - Origin: PROPOSED
  - Origin: REQ "They are in scope: the application shows the duration of the test and offers a button to run a timer if the user wants to."
- Shown: Run: in the fallback of the timer of a timed step, the duration of the test when it is a minimum. Found only in the fallback of a timer that the run screen draws when no part draws the timer (RunTimerFallback in lib/ui/run/run_rows.dart). The routes of the application give the run screen and the History record the parts of M6 (M6RunRowParts), which always draw a timer: no screen of the application as built reaches this text
- Placeholder {duration}: the duration from the checklist in words: runDurationSeconds or runDurationMinutes
- Arnaud: ok (chat, 2026-12-25)

### Text TX484
- Key: runTimerMaximum
- Text: "Duration of the test: at most {duration}."
  - Origin: PROPOSED
  - Origin: REQ "They are in scope: the application shows the duration of the test and offers a button to run a timer if the user wants to."
- Shown: Run: in the fallback of the timer of a timed step, the duration of the test when it is a maximum. Found only in the fallback of a timer that the run screen draws when no part draws the timer (RunTimerFallback in lib/ui/run/run_rows.dart). The routes of the application give the run screen and the History record the parts of M6 (M6RunRowParts), which always draw a timer: no screen of the application as built reaches this text
- Placeholder {duration}: the duration from the checklist in words: runDurationSeconds or runDurationMinutes
- Arnaud: ok (chat, 2026-12-25)

### Text TX485
- Key: runTimerKeepGoingOffered
- Text: "The test may go on after this duration."
  - Origin: PROPOSED
- Shown: Run: in the fallback of the timer of a timed step, under the duration, when the checklist lets the test go on after it. Found only in the fallback of a timer that the run screen draws when no part draws the timer (RunTimerFallback in lib/ui/run/run_rows.dart). The routes of the application give the run screen and the History record the parts of M6 (M6RunRowParts), which always draw a timer: no screen of the application as built reaches this text
- Arnaud: ok (chat, 2026-12-25)

### Text TX486
- Key: runTimerKeepGoingNotOffered
- Text: "The test does not go on after this duration."
  - Origin: PROPOSED
  - Origin: REQ "Where a duration is a maximum, the possibility to keep going is not offered."
- Shown: Run: in the fallback of the timer of a timed step, under the duration, when the checklist does not let the test go on after it. Found only in the fallback of a timer that the run screen draws when no part draws the timer (RunTimerFallback in lib/ui/run/run_rows.dart). The routes of the application give the run screen and the History record the parts of M6 (M6RunRowParts), which always draw a timer: no screen of the application as built reaches this text
- Arnaud: ok (chat, 2026-12-25)

### Text TX487
- Key: runTimerKeepGoingNotGiven
- Text: "The checklist does not say whether the test may go on after this duration."
  - Origin: PROPOSED
- Shown: Run: in the fallback of the timer of a timed step, under the duration, when the checklist does not say whether the test may go on after it. Found only in the fallback of a timer that the run screen draws when no part draws the timer (RunTimerFallback in lib/ui/run/run_rows.dart). The routes of the application give the run screen and the History record the parts of M6 (M6RunRowParts), which always draw a timer: no screen of the application as built reaches this text
- Arnaud: ok (chat, 2026-12-25)

### Text TX488
- Key: runTimerKeepGoingNotDecided
- Text: "Whether the test may go on after this duration is not decided yet (question {question})."
  - Origin: PROPOSED
- Shown: Run: in the fallback of the timer of a timed step, under the duration, when its content sheet has not decided whether the test may go on after it. Found only in the fallback of a timer that the run screen draws when no part draws the timer (RunTimerFallback in lib/ui/run/run_rows.dart). The routes of the application give the run screen and the History record the parts of M6 (M6RunRowParts), which always draw a timer: no screen of the application as built reaches this text
- Placeholder {question}: the identifier of the question that the content sheet leaves open, as the checklist file of the run writes it (docs/step-7/checklist-format.md); empty when the run view gives none
- Arnaud: ok (chat, 2026-12-25)

### Text TX489
- Key: runTimerYourself
- Text: "No timer is shown here in this version: time the test yourself."
  - Origin: PROPOSED
- Shown: Run: in the fallback of the timer of a timed step, a neutral line under the duration, where no timer is drawn. Found only in the fallback of a timer that the run screen draws when no part draws the timer (RunTimerFallback in lib/ui/run/run_rows.dart). The routes of the application give the run screen and the History record the parts of M6 (M6RunRowParts), which always draw a timer: no screen of the application as built reaches this text
- Arnaud: ok (chat, 2026-12-25)

### Text TX490
- Key: runTimerNotDecided
- Text: "Duration not decided yet (question {question})."
  - Origin: PROPOSED
- Shown: Run: in the fallback of the timer of a timed step, a neutral line when the duration of the test is not decided on its content sheet. Found only in the fallback of a timer that the run screen draws when no part draws the timer (RunTimerFallback in lib/ui/run/run_rows.dart). The routes of the application give the run screen and the History record the parts of M6 (M6RunRowParts), which always draw a timer: no screen of the application as built reaches this text
- Placeholder {question}: the identifier of the question that the content sheet leaves open, as the checklist file of the run writes it (docs/step-7/checklist-format.md); when the run view gives a reason in place of a question (whyText in lib/ui/run/run_texts.dart), that reason in words, one of the texts of the reasons of the rules
- Arnaud: ok (chat, 2026-12-25)

### Text TX491
- Key: runTimerNotSupported
- Text: "This version of the application cannot time this test."
  - Origin: PROPOSED
- Shown: Run: in the fallback of the timer of a timed step, a neutral line when this version cannot time the test. Found only in the fallback of a timer that the run screen draws when no part draws the timer (RunTimerFallback in lib/ui/run/run_rows.dart). The routes of the application give the run screen and the History record the parts of M6 (M6RunRowParts), which always draw a timer: no screen of the application as built reaches this text
- Arnaud: ok (chat, 2026-12-25)

### Text TX492
- Key: runTimerHeld
- Text: "Time held at the last test: {held}"
  - Origin: PROPOSED
  - Origin: REQ "The time a test was really held is recorded."
- Shown: Run: in the fallback of the timer of a timed step, when the time a test was held is stored. Found only in the fallback of a timer that the run screen draws when no part draws the timer (RunTimerFallback in lib/ui/run/run_rows.dart). The routes of the application give the run screen and the History record the parts of M6 (M6RunRowParts), which always draw a timer: no screen of the application as built reaches this text
- Placeholder {held}: the time held as stored, in minutes, a colon and the seconds on two digits, cut to the second
- Arnaud: ok (chat, 2026-12-25)

### Text TX493
- Key: runTimerNotStopped
- Text: "A timer of this test was started and is not stopped."
  - Origin: PROPOSED
- Shown: Run: in the fallback of the timer of a timed step, when a timer of the test was started and its time held is not stored. Found only in the fallback of a timer that the run screen draws when no part draws the timer (RunTimerFallback in lib/ui/run/run_rows.dart). The routes of the application give the run screen and the History record the parts of M6 (M6RunRowParts), which always draw a timer: no screen of the application as built reaches this text
- Arnaud: ok (chat, 2026-12-25)

### Text TX494
- Key: runPrinted
- Text: "As printed: {text}"
  - Origin: PROPOSED
- Shown: Run: one line under a row for each duration that the paper form prints for it; also on History, in the rows of the record of a past checklist, which the same row widget draws read-only
- Placeholder {text}: the duration as the paper form prints it, from the frozen copy of the list
- Arnaud: ok (chat, 2026-12-25)

### Text TX495
- Key: runWorksheetNotDone
- Text: "{column}: {why}"
  - Origin: PROPOSED
- Shown: Run: in the fallback of a worksheet that the run screen draws when no part draws the worksheet (RunWorksheetFallback in lib/ui/run/run_rows.dart), one line under the table per column that the application does not compute, for a reason of the rules. The routes of the application give the run screen and the History record the parts of M6 (M6RunRowParts), which always draw a worksheet: no screen of the application as built reaches this text
- Placeholder {column}: the label of the column of the worksheet, from the list, or runValueLabel, or runNotDecidedYet
- Placeholder {why}: runNotJudged with the reason the rules give
- Arnaud: ok (chat, 2026-12-25)

### Text TX496
- Key: runTimeLabel
- Text: "Time (HH:MM)"
  - Origin: PROPOSED
  - Origin: REQ "pre-fill user data (name, date, time)"
- Shown: Run: the label of the field of the time, under the date, in the head of a checklist in progress
- Arnaud: ok (chat, 2026-12-25)

### Text TX497
- Key: runTimeErrorShape
- Text: "Type the time as HH:MM, on 24 hours."
  - Origin: PROPOSED
- Shown: Run: under the field of the time of a checklist in progress, when what is typed is not in the form HH:MM or is empty
- Arnaud: ok (chat, 2026-12-25)

### Text TX498
- Key: runTimeErrorHour
- Text: "The hours go from 00 to 23."
  - Origin: PROPOSED
- Shown: Run: under the field of the time of a checklist in progress, when the hours typed are out of their range
- Arnaud: ok (chat, 2026-12-25)

### Text TX499
- Key: runTimeErrorMinute
- Text: "The minutes go from 00 to 59."
  - Origin: PROPOSED
- Shown: Run: under the field of the time of a checklist in progress, when the minutes typed are out of their range
- Arnaud: ok (chat, 2026-12-25)

### Text TX500
- Key: runDateCalendar
- Text: "Choose the date of the checklist in a calendar"
  - Origin: PROPOSED
  - Origin: REQ "The date needs to be changeable by hand (it is a pre-filled editable field) in case the diver wants to add its past checklist manually."
- Shown: Run: the label of the button of the date field, in the head of a checklist in progress, that opens a calendar
- Arnaud: ok (chat, 2026-12-25)

### Text TX501
- Key: runDateAndTime
- Text: "{date} {time}"
  - Origin: PROPOSED
- Shown: Run: the date and the time of a closed checklist, after the label of the date row of its head; also on History, in each line of the history list and in the head of a record
- Placeholder {date}: the date of the checklist, written YYYY-MM-DD
- Placeholder {time}: the time of the checklist, written HH:MM
- Arnaud: ok (chat, 2026-12-25)

### Text TX502
- Key: runDateRefused
- Text: "The date was not changed: on {date}, the cells of the unit at positions {positions} are not exactly one cell each, or are not the cells of the values entered."
  - Origin: PROPOSED
  - Origin: REQ "A checklist dated in the past: its millivolts belong to the cells that were installed at that date."
- Shown: Run: a neutral line under the date and the time of a checklist in progress, when a change of its date was refused, above the button runOpenUnit; the date of the checklist stays as it was
- Placeholder {date}: the date that was typed and refused, written YYYY-MM-DD
- Placeholder {positions}: the positions of the unit where the cells do not fit, whole numbers separated by a comma and a space
- Arnaud: ok (chat, 2026-12-25)

### Text TX503
- Key: runOpenUnit
- Text: "Open the unit"
  - Origin: PROPOSED
- Shown: Run: the button under runDateRefused; it opens the screen of the unit (Units)
- Arnaud: ok (chat, 2026-12-25)

### Text TX504
- Key: runNotesLabel
- Text: "Free notes"
  - Origin: PROPOSED
  - Origin: REQ "a checklist has a free notes field, because divers sometimes write extra information by hand on their paper checklist."
- Shown: Run: the label of the free notes field, at the end of the list of a checklist in progress, and before the notes on a closed checklist; also on History, the last line of the record of a past checklist
- Arnaud: ok (chat, 2026-12-25)

### Text TX505
- Key: runTooManyDecimals
- Text: "Too many decimals: this value takes at most {count} after the decimal mark. Kept as typed, and counted as missing."
  - Origin: PROPOSED
- Shown: Run: a neutral line under a number field whose typed text has more decimals than the field takes, in place of runNotANumber, once the field has lost the focus; under the value kept as typed on a closed checklist; also on History, in the record of a past checklist
- Placeholder {count}: the number of decimals the field takes: those of the checklist file for that value, else the application's own number of decimals (decision D21)
- Arnaud: ok (chat, 2026-12-25)

### Text TX506
- Key: runBoxReadOnly
- Text: "Step {number}: {state}"
  - Origin: PROPOSED
- Shown: Run: what a screen reader reads for the box of a step, which takes no touch, on a closed checklist; also on History, in the rows of the record of a past checklist
- Placeholder {number}: the number of the step as the row shows it; for a sub-step, which has no number of its own, the number of the step it is shown under
- Placeholder {state}: the state of the step in words (runStateNotAnswered, runStatePassed, runStateFailed or runStateSkipped), inside runStepStateOptional when the tick of the step is known to be optional
- Arnaud: ok (chat, 2026-12-25)

### Text TX507
- Key: runCellAgesFromToday
- Text: "These installation dates and ages are computed from the cells as they are recorded today: they are not stored with this checklist."
  - Origin: PROPOSED
- Shown: Run: a neutral line under the ages of the cells (runCellAge) on a closed checklist, never on a checklist in progress; also on History, in the record of a past checklist
- Arnaud: ok (chat, 2026-12-25)

### Text TX508
- Key: runRequiredOnceTicked
- Text: "Required only when the step is ticked."
  - Origin: PROPOSED
  - Origin: REQ "A mandatory value of an optional step is needed only when the step is ticked."
- Shown: Run: under a field of a value of a checklist in progress (a number field, also in the table of a worksheet, a text field or the two fields of a value in hours and minutes), while it holds no value, in place of runRequired, when the value is required and its step is known to be optional and is not passed
- Arnaud: ok (chat, 2026-12-25)

### Text TX509
- Key: runSubStepOtherAnswers
- Text: "Other answers for step {number}, {text}"
  - Origin: PROPOSED
  - Origin: REQ "The diver marks a step as passed in one touch, on the box of the row; "failed" and "skipped / not applicable" are behind a second, separate control on the same row."
- Shown: Run: the tooltip of the second control at the end of the row of a sub-step with a tick of its own, on a checklist in progress, which a screen reader also reads; the control opens the sheet of the other answers of the sub-step; not on a closed checklist nor on History
- Placeholder {number}: the number of the step the sub-step is shown under
- Placeholder {text}: the text of the row from the frozen copy of its list, every printed part after the other, each blank replaced by the value typed for it (a number in the unit of its field, a text as typed, a duration in hours and minutes), or by a blank of underscores when nothing is typed
- Arnaud: ok (chat, 2026-12-25)

### Text TX510
- Key: timerStart
- Text: "Start timer"
  - Origin: PROPOSED
  - Origin: REQ "They are in scope: the application shows the duration of the test and offers a button to run a timer if the user wants to."
- Shown: Timers: the label of the button that starts the timer of a timed step, on the run screen while the checklist is in progress, before the timer was started; the button is drawn first, right under the duration
- Arnaud: ok (chat, 2026-12-25)

### Text TX511
- Key: timerStartOf
- Text: "Start the timer of step {number}"
  - Origin: PROPOSED
  - Origin: REQ "They are in scope: the application shows the duration of the test and offers a button to run a timer if the user wants to."
- Shown: Timers: not drawn; what a screen reader reads for the button of TX510, when the row has a number (a row with no number gets the words of TX510)
- Placeholder {number}: the number that the diver reads beside the row of the timed step: its place among the steps and reminders of the list, from 1
- Arnaud: ok (chat, 2026-12-25)

### Text TX512
- Key: timerStop
- Text: "Stop"
  - Origin: PROPOSED
- Shown: Timers: the label of the button that stops a running timer, on the run screen while the checklist is in progress, while the timer runs or keeps going after its end, in the place of the button of TX510
- Arnaud: ok (chat, 2026-12-25)

### Text TX513
- Key: timerStopOf
- Text: "Stop the timer of step {number}"
  - Origin: PROPOSED
- Shown: Timers: not drawn; what a screen reader reads for the button of TX512, when the row has a number (a row with no number gets the words of TX512)
- Placeholder {number}: the number that the diver reads beside the row of the timed step: its place among the steps and reminders of the list, from 1
- Arnaud: ok (chat, 2026-12-25)

### Text TX514
- Key: timerKeepGoing
- Text: "Keep going"
  - Origin: PROPOSED
  - Origin: REQ "Where a duration is a maximum, the possibility to keep going is not offered."
- Shown: Timers: the label of a button shown once the end of a timer is recorded, on the run screen while the checklist is in progress, only when the duration of the step offers to keep going (never on a maximum); beside the button of TX516
- Arnaud: ok (chat, 2026-12-25)

### Text TX515
- Key: timerKeepGoingOf
- Text: "Keep going with the timer of step {number}"
  - Origin: PROPOSED
  - Origin: REQ "Where a duration is a maximum, the possibility to keep going is not offered."
- Shown: Timers: not drawn; what a screen reader reads for the button of TX514, when the row has a number (a row with no number gets the words of TX514)
- Placeholder {number}: the number that the diver reads beside the row of the timed step: its place among the steps and reminders of the list, from 1
- Arnaud: ok (chat, 2026-12-25)

### Text TX516
- Key: timerRunAgain
- Text: "Run again"
  - Origin: PROPOSED
- Shown: Timers: the label of the button that starts the timer again, on the run screen while the checklist is in progress, after the end of the timer, after a stop, and when the write of the end failed
- Arnaud: ok (chat, 2026-12-25)

### Text TX517
- Key: timerRunAgainOf
- Text: "Run the timer of step {number} again"
  - Origin: PROPOSED
- Shown: Timers: not drawn; what a screen reader reads for the button of TX516, when the row has a number (a row with no number gets the words of TX516)
- Placeholder {number}: the number that the diver reads beside the row of the timed step: its place among the steps and reminders of the list, from 1
- Arnaud: ok (chat, 2026-12-25)

### Text TX518
- Key: timerSaving
- Text: "Saving…"
  - Origin: PROPOSED
- Shown: Timers: in the place of the label of a button of the timer (TX510, TX512, TX514 or TX516), and read by a screen reader, while the write of that button runs; the button takes no touch then
- Arnaud: ok (chat, 2026-12-25)

### Text TX519
- Key: timerSeconds
- Text: "{number} s"
  - Origin: PROPOSED
  - Origin: REQ "They are in scope: the application shows the duration of the test and offers a button to run a timer if the user wants to."
- Shown: Timers: the duration of a timed step whose checklist file gives it in seconds, inside the duration line (TX521, TX522) and the time held (TX533); also on the run screen inside the offer to redo the positive check (TX547) when the delay is in seconds; also on Settings, in the default choice of the delay of that offer; also in the notification of Android at the end of a timer
- Placeholder {number}: the number of seconds as the frozen checklist file gives it (for the offer, the number of the delay of its general rule in the cell types file), with all its decimals, never rounded, and the decimal mark of the phone's region
- Arnaud: ok (chat, 2026-12-25)

### Text TX520
- Key: timerMinutes
- Text: "{number} min"
  - Origin: PROPOSED
  - Origin: REQ "They are in scope: the application shows the duration of the test and offers a button to run a timer if the user wants to."
- Shown: Timers: the duration of a timed step whose checklist file gives it in minutes, inside the duration line (TX521, TX522) and the time held (TX533); also on the run screen inside the offer to redo the positive check (TX547) when the delay is in minutes; also on Settings, in the default choice of the delay of that offer; also in the notification of Android at the end of a timer
- Placeholder {number}: the number of minutes as the frozen checklist file gives it (for the offer, the number of the delay of its general rule in the cell types file), with all its decimals, never rounded, and the decimal mark of the phone's region
- Arnaud: ok (chat, 2026-12-25)

### Text TX521
- Key: timerDurationMinimum
- Text: "Duration: {duration}, minimum."
  - Origin: PROPOSED
  - Origin: REQ "They are in scope: the application shows the duration of the test and offers a button to run a timer if the user wants to."
- Shown: Timers: the first line of the timer of a timed step whose duration is a minimum, always shown: on the run screen, in a checklist in progress or closed, and in a record of History
- Placeholder {duration}: the duration of the timed step as its frozen checklist file gives it, its number with its unit, in the words of TX519 or TX520
- Arnaud: ok (chat, 2026-12-25)

### Text TX522
- Key: timerDurationMaximum
- Text: "Duration: {duration}, maximum."
  - Origin: PROPOSED
  - Origin: REQ "They are in scope: the application shows the duration of the test and offers a button to run a timer if the user wants to."
  - Origin: REQ "Where a duration is a maximum, the possibility to keep going is not offered."
- Shown: Timers: the first line of the timer of a timed step whose duration is a maximum, always shown: on the run screen, in a checklist in progress or closed, and in a record of History
- Placeholder {duration}: the duration of the timed step as its frozen checklist file gives it, its number with its unit, in the words of TX519 or TX520
- Arnaud: ok (chat, 2026-12-25)

### Text TX523
- Key: timerDurationDefault
- Text: "This is the default duration."
  - Origin: PROPOSED
- Shown: Timers: under the duration line (TX521 or TX522), when the duration of the step comes from a general rule of the cell types file and not from its row; on the run screen and in a record of History
- Arnaud: ok (chat, 2026-12-25)

### Text TX524
- Key: timerKeepGoingNotDecided
- Text: "Whether the timer may keep going is not decided yet (question {question})."
  - Origin: PROPOSED
- Shown: Timers: a neutral box under the duration line, when the content sheet has not decided whether the timer of the step may keep going; no button of TX514 is offered then; on the run screen and in a record of History
- Placeholder {question}: the identifier of the question of the content sheet that the value waits for, as the frozen checklist file writes it
- Arnaud: ok (chat, 2026-12-25)

### Text TX525
- Key: timerNotDecided
- Text: "The duration is not decided yet (question {question}): no timer can be run."
  - Origin: PROPOSED
- Shown: Timers: a neutral box in the place of the timer, when the duration of the step (or its role) waits for a question of its content sheet; no button is drawn; on the run screen and in a record of History
- Placeholder {question}: the identifier of the question of the content sheet that the value waits for, as the frozen checklist file writes it
- Arnaud: ok (chat, 2026-12-25)

### Text TX526
- Key: timerCannotBeRead
- Text: "The duration cannot be read: no timer can be run."
  - Origin: PROPOSED
- Shown: Timers: a neutral box in the place of the timer, when the duration of the step cannot be read for a reason that is not a question; no button is drawn; on the run screen and in a record of History
- Arnaud: ok (chat, 2026-12-25)

### Text TX527
- Key: timerNotSupportedRoles
- Text: "This version cannot time this step: it has several roles."
  - Origin: PROPOSED
- Shown: Timers: a neutral box in the place of the timer, when the row of the timed step has several roles, which this version cannot time; no button is drawn; on the run screen and in a record of History
- Arnaud: ok (chat, 2026-12-25)

### Text TX528
- Key: timerNotSupportedPrecision
- Text: "This version cannot time this step: its duration is not a whole number of milliseconds."
  - Origin: PROPOSED
- Shown: Timers: a neutral box in the place of the timer, when the duration of the step is not a whole number of milliseconds; no button is drawn; on the run screen and in a record of History
- Arnaud: ok (chat, 2026-12-25)

### Text TX529
- Key: timerNotSupportedTooLong
- Text: "This version cannot time this step: its duration is too long."
  - Origin: PROPOSED
- Shown: Timers: a neutral box in the place of the timer, when the duration of the step is too long for this version; no button is drawn; on the run screen and in a record of History
- Arnaud: ok (chat, 2026-12-25)

### Text TX530
- Key: timerLeft
- Text: "{time} left"
  - Origin: PROPOSED
- Shown: Timers: in large letters under the button of TX512, on the run screen while the checklist is in progress and the timer runs, above a bar that fills
- Placeholder {time}: the time left before the end of the timer, as minutes and seconds, m:ss, or hours, minutes and seconds, h:mm:ss, from one hour, rounded up to the whole second so that it never reads zero while time remains
- Arnaud: ok (chat, 2026-12-25)

### Text TX531
- Key: timerKeepingGoing
- Text: "Keeping going: {time}"
  - Origin: PROPOSED
- Shown: Timers: in large letters under the button of TX512, on the run screen while the checklist is in progress and the timer keeps going after its end (the diver touched the button of TX514)
- Placeholder {time}: the time since the start of the timer, as minutes and seconds, m:ss, or hours, minutes and seconds, h:mm:ss, from one hour, cut to the whole second
- Arnaud: ok (chat, 2026-12-25)

### Text TX532
- Key: timerReached
- Text: "Time reached: {time}."
  - Origin: PROPOSED
  - Origin: REQ "**End of a timer:** the application shows it, vibrates and plays a sound. In the settings the diver can turn off either the sound or the vibration; both cannot be off at the same time (both can be on)."
- Shown: Timers: under the buttons, on the run screen while the checklist is in progress, once the timer reached its end; read by a screen reader as it appears
- Placeholder {time}: the duration of the timer, as minutes and seconds, m:ss, or hours, minutes and seconds, h:mm:ss, from one hour
- Arnaud: ok (chat, 2026-12-25)

### Text TX533
- Key: timerHeldOf
- Text: "Held {held} of {duration}."
  - Origin: PROPOSED
  - Origin: REQ "The time a test was really held is recorded."
- Shown: Timers: the time held of a stopped timer: on the run screen while the checklist is in progress, under the button of TX516 and read by a screen reader as it appears; and as what is stored, in a closed checklist on the run screen and in a record of History
- Placeholder {held}: the time held as recorded, as minutes and seconds, m:ss, or hours, minutes and seconds, h:mm:ss, from one hour, cut to the whole second, never rounded up
- Placeholder {duration}: the duration of the timed step as its frozen checklist file gives it, its number with its unit, in the words of TX519 or TX520
- Arnaud: ok (chat, 2026-12-25)

### Text TX534
- Key: timerNotRun
- Text: "The timer was not run."
  - Origin: PROPOSED
- Shown: Timers: in a closed checklist on the run screen and in a record of History, under the duration line, when the timer of the step was never started
- Arnaud: ok (chat, 2026-12-25)

### Text TX535
- Key: timerNoTimeHeld
- Text: "No time held was recorded."
  - Origin: PROPOSED
- Shown: Timers: in a closed checklist on the run screen and in a record of History, under the duration line, when the timer of the step was started and no time held is stored
- Arnaud: ok (chat, 2026-12-25)

### Text TX536
- Key: timerClockMovedBack
- Text: "The clock of the phone went back before the start of the timer: the time shown may be wrong."
  - Origin: PROPOSED
- Shown: Timers: a neutral box under the bar of a running timer, on the run screen while the checklist is in progress, when the clock of the phone is before the start of the timer; the time elapsed is then counted as zero
- Arnaud: ok (chat, 2026-12-25)

### Text TX537
- Key: timerStoppedEarly
- Text: "The test was stopped before its duration."
  - Origin: PROPOSED
  - Origin: REQ "A timed test stopped before its duration is recorded and is a warning; this includes the pre-breathe."
- Shown: Timers: in a box under the timer, after the word of its level, joined to it by the line warningLine (or warningAtLeastLine for a warning at least that level), in the colours of that level, when a timed test was stopped before its duration; the level comes from the rules; on the run screen and in a record of History
- Arnaud: ok (chat, 2026-12-25)

### Text TX538
- Key: timerWarningOther
- Text: "A warning about this timer."
  - Origin: PROPOSED
- Shown: Timers: in a box under the timer, after the word of its level, joined to it by the line warningLine (or warningAtLeastLine for a warning at least that level), in the colours of that level, when the rules place on a timer a warning whose cause is not the time held; on the run screen and in a record of History
- Arnaud: ok (chat, 2026-12-25)

### Text TX539
- Key: timerNotJudgedQuestion
- Text: "The time held is not judged: not decided yet (question {question})."
  - Origin: PROPOSED
- Shown: Timers: a neutral box under the timer, when the time held cannot be judged because the rules wait for a question of the content sheet; on the run screen and in a record of History
- Placeholder {question}: the identifier of the question of the content sheet that the value waits for, as the frozen checklist file writes it
- Arnaud: ok (chat, 2026-12-25)

### Text TX540
- Key: timerNotJudged
- Text: "The time held cannot be judged."
  - Origin: PROPOSED
- Shown: Timers: a neutral box under the timer, when the time held cannot be judged for a reason that is not a question; on the run screen and in a record of History
- Arnaud: ok (chat, 2026-12-25)

### Text TX541
- Key: timerReachNotAvailable
- Text: "The application does not know whether the phone will sound, vibrate or alert at the end of a timer; the end is shown on this screen."
  - Origin: PROPOSED
  - Origin: REQ "The phone also alerts when the application is in the background or the phone is locked."
- Shown: Timers: a neutral box at the bottom of the timer of a timed step, on the run screen while the checklist is in progress, when the application does not know what the phone can do at the end of a timer: until its first read of the permissions of the phone answers, after such a read that failed (a later read, when the application comes back to the front, replaces it), and in a build that alerts through nothing of the phone; never in a closed checklist or a record
- Arnaud: ok (chat, 2026-12-25)

### Text TX542
- Key: timerReachNotificationsRefused
- Text: "The phone will not sound, vibrate or alert at the end of a timer, also when it is locked or the application is in the background: notifications are not allowed."
  - Origin: PROPOSED
  - Origin: REQ "The phone also alerts when the application is in the background or the phone is locked."
- Shown: Timers: a neutral box at the bottom of the timer of a timed step, on the run screen while the checklist is in progress, when the diver has not allowed the notifications; with the button of TX544; never in a closed checklist or a record
- Arnaud: ok (chat, 2026-12-25)

### Text TX543
- Key: timerReachExactAlarmsRefused
- Text: "The phone will not alert at the end of a timer when it is locked or the application is in the background: alarms at an exact time are not allowed."
  - Origin: PROPOSED
  - Origin: REQ "The phone also alerts when the application is in the background or the phone is locked."
- Shown: Timers: a neutral box at the bottom of the timer of a timed step, on the run screen while the checklist is in progress, when the alarms at an exact time are not allowed; with the button of TX545; never in a closed checklist or a record
- Arnaud: ok (chat, 2026-12-25)

### Text TX544
- Key: timerAllowNotifications
- Text: "Allow notifications"
  - Origin: PROPOSED
- Shown: Timers: the button inside the box of TX542; it asks the phone for the permission of notifications
- Arnaud: ok (chat, 2026-12-25)

### Text TX545
- Key: timerAllowExactAlarms
- Text: "Allow exact alarms"
  - Origin: PROPOSED
- Shown: Timers: the button inside the box of TX543; it opens the screen of the phone where alarms at an exact time are allowed
- Arnaud: ok (chat, 2026-12-25)

### Text TX546
- Key: timerReachAlertsWhenLocked
- Text: "The phone will alert at the end of a timer, also when it is locked or the application is in the background."
  - Origin: PROPOSED
  - Origin: REQ "The phone also alerts when the application is in the background or the phone is locked."
- Shown: Timers: a plain line at the bottom of the timer of a timed step, in the place of TX541, TX542 and TX543, on the run screen while the checklist is in progress, when the phone allows the notifications and the alarms at an exact time; never in a closed checklist or a record
- Arnaud: ok (chat, 2026-12-25)

### Text TX547
- Key: redoOffer
- Text: "This checklist was last changed {delay} ago or more. The earlier ticks stay as they are. The positive check can be done again."
  - Origin: PROPOSED
  - Origin: REQ "When a checklist is reopened after a long pause, the earlier ticks stay as they are, and it reopens where it was left."
  - Origin: REQ "We can offer to redo the positive check (the negative one is going to be false, because the unit is still full of oxygen)."
  - Origin: REQ "The offer appears after 6 hours by default (or else we might bug the cave divers, who often have a long walk to their dive site), on every checklist that has a positive check."
- Shown: Timers: the sentence of the box of the offer to redo the positive check, in the colours of an info, at the top of the run screen above the list, read by a screen reader as it appears; shown when the run screen opens on a checklist in progress that has a positive check that applies to the unit, or the application comes back to the front with it, and the last change made in the checklist is the delay ago or more: the delay the diver set on Settings, in whole hours, when he set one, else the delay of the general rule GR3 of the cell types file frozen with the checklist; in both cases only when that rule GR3 can be read; never when the diver turned the offer off on Settings; it goes at either of its buttons (TX548, TX549) and at a change made in the checklist
- Placeholder {delay}: the delay the diver set on Settings, its whole number of hours in the words of TX550, when he set one; else the delay of the general rule GR3 read from the cell types file frozen with the checklist, its number with its unit, in the words of TX519, TX520 or TX550
- Arnaud: ok (chat, 2026-12-25)

### Text TX548
- Key: redoGoToCheck
- Text: "Go to the positive check"
  - Origin: PROPOSED
  - Origin: REQ "We can offer to redo the positive check (the negative one is going to be false, because the unit is still full of oxygen)."
- Shown: Timers: the first button of the box of TX547, at the top of the run screen; it brings the first row of the positive check into view, makes the box go until the run screen is opened again, and changes nothing in the checklist
- Arnaud: ok (chat, 2026-12-25)

### Text TX549
- Key: redoNotNow
- Text: "Not now"
  - Origin: PROPOSED
- Shown: Timers: the second button of the box of TX547, at the top of the run screen; it makes the box go until the run screen is opened again, and changes nothing in the checklist
- Arnaud: ok (chat, 2026-12-25)

### Text TX550
- Key: redoHours
- Text: "{number} h"
  - Origin: PROPOSED
  - Origin: REQ "The offer appears after 6 hours by default (or else we might bug the cave divers, who often have a long walk to their dive site), on every checklist that has a positive check."
- Shown: Timers: inside the sentence of TX547, when its delay is in hours: always when it is the delay the diver set on Settings, and when the delay of the general rule GR3 of the cell types file is in hours; also on Settings, as each choice in whole hours of the delay of the offer to redo the positive check, and in its default choice when the delay of GR3 is in hours
- Placeholder {number}: in the offer: the whole number of hours that the diver set on Settings, when he set one, else the number of hours of the general rule GR3 as the cell types file gives it, with all its decimals, never rounded, and the decimal mark of the phone's region; in the default choice on Settings, the number of hours of GR3 as the cell types file gives it, written the same way; in the other choices on Settings, a whole number of hours of that choice
- Arnaud: ok (chat, 2026-12-25)

### Text TX551
- Key: worksheetCellHeader
- Text: "Cell"
  - Origin: PROPOSED
- Shown: Worksheet: the heading of the first column of a worksheet drawn as a table (where the width holds every column), the column of the cells; on the run screen and in a record of History
- Arnaud: ok (chat, 2026-12-25)

### Text TX552
- Key: worksheetCellName
- Text: "Cell {position}"
  - Origin: PROPOSED
- Shown: Worksheet: the name of the cell of each line of a worksheet, in the order of the dive computer, as a table or cell by cell; also inside the lines under the worksheet and in what a screen reader reads for each cell (TX553); on the run screen and in a record of History
- Placeholder {position}: the position of the cell in the unit, from 1, in the order of the dive computer
- Arnaud: ok (chat, 2026-12-25)

### Text TX553
- Key: worksheetFieldLabel
- Text: "{cell}, column {column}"
  - Origin: PROPOSED
- Shown: Worksheet: not drawn; the name of each cell of a worksheet for a screen reader, and the label given to the number field of a typed cell; on the run screen and in a record of History
- Placeholder {cell}: the name of the cell of that position, in the words of TX552
- Placeholder {column}: the label of the column as the frozen checklist file gives it, in the language of the list, or the words of TX563 when its sheet has not decided it
- Arnaud: ok (chat, 2026-12-25)

### Text TX554
- Key: worksheetValueLabel
- Text: "{label}: {value}"
  - Origin: PROPOSED
- Shown: Worksheet: not drawn; what a screen reader reads for a computed cell that shows a number, and for a cell printed by the form; on the run screen and in a record of History
- Placeholder {label}: the name of the cell and its column, in the words of TX553
- Placeholder {value}: what the cell shows: the computed number, with its unit in the words of TX559, TX560 or TX561 when the column has a unit of the checklist file; or the printed text of the cell
- Arnaud: ok (chat, 2026-12-25)

### Text TX555
- Key: worksheetEmptyLabel
- Text: "{label}: empty"
  - Origin: PROPOSED
- Shown: Worksheet: not drawn; what a screen reader reads for a computed cell that waits for a reading, which draws nothing; on the run screen and in a record of History
- Placeholder {label}: the name of the cell and its column, in the words of TX553
- Arnaud: ok (chat, 2026-12-25)

### Text TX556
- Key: worksheetNotShownLabel
- Text: "{label}: not shown"
  - Origin: PROPOSED
- Shown: Worksheet: not drawn; what a screen reader reads for a computed cell that is not shown, where the dash of TX558 is drawn; on the run screen and in a record of History
- Placeholder {label}: the name of the cell and its column, in the words of TX553
- Arnaud: ok (chat, 2026-12-25)

### Text TX557
- Key: worksheetNoField
- Text: "{label}: nothing can be entered"
  - Origin: PROPOSED
- Shown: Worksheet: not drawn; what a screen reader reads for a typed cell of a position where no value can be entered (no cell, several cells, or a cell that takes no value) or where nothing can be saved; on the run screen and in a record of History
- Placeholder {label}: the name of the cell and its column, in the words of TX553
- Arnaud: ok (chat, 2026-12-25)

### Text TX558
- Key: worksheetDash
- Text: "—"
  - Origin: PROPOSED
- Shown: Worksheet: drawn in a computed cell that is not shown; a line under the worksheet says why (TX564, TX565 or TX566); on the run screen and in a record of History
- Arnaud: ok (chat, 2026-12-25)

### Text TX559
- Key: worksheetValueMillivolts
- Text: "{value} mV"
  - Origin: PROPOSED
- Shown: Worksheet: a computed number of a column whose unit in the checklist file is millivolts, in its cell; on the run screen and in a record of History
- Placeholder {value}: the computed number as the rules give it to be shown: already cut to the decimals that the cell types file gives its part (its Shown line, "2 decimals, cut" for the parts of the shipped file that the worksheet computes); written with every decimal of that value, never rounded, and the decimal mark of the phone's region
- Arnaud: ok (chat, 2026-12-25)

### Text TX560
- Key: worksheetValuePercent
- Text: "{value}%"
  - Origin: PROPOSED
  - Origin: REQ "The coefficient is shown as a percentage with 2 decimals (more is useless)."
- Shown: Worksheet: a computed number of a column whose unit in the checklist file is the percent, in its cell; on the run screen and in a record of History
- Placeholder {value}: the computed number as the rules give it to be shown: already cut to the decimals that the cell types file gives its part (its Shown line, "2 decimals, cut" for the parts of the shipped file that the worksheet computes); written with every decimal of that value, never rounded, and the decimal mark of the phone's region
- Arnaud: ok (chat, 2026-12-25)

### Text TX561
- Key: worksheetValueOther
- Text: "{value} {unit}"
  - Origin: PROPOSED
- Shown: Worksheet: a computed number of a column whose unit in the checklist file is neither millivolts nor the percent, in its cell; on the run screen and in a record of History
- Placeholder {value}: the computed number as the rules give it, with all its decimals, never rounded, and the decimal mark of the phone's region
- Placeholder {unit}: the symbol of the unit of the column as the checklist file writes it
- Arnaud: ok (chat, 2026-12-25)

### Text TX562
- Key: worksheetUnitNotDecided
- Text: "Unit not decided yet ({question})"
  - Origin: PROPOSED
- Shown: Worksheet: under the label of a column, in the heading of a worksheet drawn as a table, when the content sheet has not decided the unit of the column; on the run screen and in a record of History
- Placeholder {question}: the identifier of the question of the content sheet that the unit waits for, as the frozen checklist file writes it; empty when the unit is not decided for a reason that is not a question
- Arnaud: ok (chat, 2026-12-25)

### Text TX563
- Key: worksheetTextNotDecided
- Text: "Not decided yet (question {question})."
  - Origin: PROPOSED
- Shown: Worksheet: in the place of the title of a worksheet, of the label of a column, of a text printed in a cell, or of an application text shown under the worksheet (TX10, TX11), when its content sheet has not decided it; on the run screen and in a record of History
- Placeholder {question}: the identifier of the question of the content sheet that the value waits for, as the frozen checklist file writes it
- Arnaud: ok (chat, 2026-12-25)

### Text TX564
- Key: worksheetColumnNotDecided
- Text: "This version of the application does not show the values of column {column} yet."
  - Origin: PROPOSED
- Shown: Worksheet: one neutral line under the worksheet for each column whose computed cells wait for a question of the content sheet, each such cell showing the dash of TX558; the line names no question; on the run screen and in a record of History; also the line written for such a column by the plain drawing of a worksheet in the rows of the run, which the route of the application does not use
- Placeholder {column}: the label of the column as the frozen checklist file gives it, in the language of the list, or the words of TX563 when its sheet has not decided it
- Arnaud: ok (chat, 2026-12-25)

### Text TX565
- Key: worksheetZeroDivisor
- Text: "Column {column}, {cell}: cannot be computed: it would divide by zero."
  - Origin: PROPOSED
- Shown: Worksheet: one neutral line under the worksheet for each computed cell that cannot be computed because its formula would divide by zero; the cell shows the dash of TX558; on the run screen and in a record of History
- Placeholder {column}: the label of the column as the frozen checklist file gives it, in the language of the list, or the words of TX563 when its sheet has not decided it
- Placeholder {cell}: the name of the cell of that position, in the words of TX552
- Arnaud: ok (chat, 2026-12-25)

### Text TX566
- Key: worksheetNotComputed
- Text: "Column {column}, {cell}: cannot be computed by this version."
  - Origin: PROPOSED
- Shown: Worksheet: one neutral line under the worksheet for each computed cell that this version cannot compute for another reason of the rules; the cell shows the dash of TX558; on the run screen and in a record of History
- Placeholder {column}: the label of the column as the frozen checklist file gives it, in the language of the list, or the words of TX563 when its sheet has not decided it
- Placeholder {cell}: the name of the cell of that position, in the words of TX552
- Arnaud: ok (chat, 2026-12-25)

### Text TX567
- Key: worksheetNoCell
- Text: "{cell}: no cell is installed at this position at the date of the checklist, and this version cannot record a value without one."
  - Origin: PROPOSED
- Shown: Worksheet: a neutral line under the worksheet for a position of the unit with no cell installed at the date of the checklist; no field is drawn at that position; on the run screen and in a record of History
- Placeholder {cell}: the name of the cell of that position, in the words of TX552
- Arnaud: ok (chat, 2026-12-25)

### Text TX568
- Key: worksheetCellsAtPosition
- Text: "{cell}: several cells are installed at this position at the date of the checklist: nothing can be entered."
  - Origin: PROPOSED
- Shown: Worksheet: a neutral line under the worksheet for a position of the unit with two cells or more installed at the date of the checklist; no field is drawn at that position; on the run screen and in a record of History
- Placeholder {cell}: the name of the cell of that position, in the words of TX552
- Arnaud: ok (chat, 2026-12-25)

### Text TX569
- Key: worksheetCellNotDecided
- Text: "{cell}: its cell type is not decided yet (question {question}): nothing can be entered."
  - Origin: PROPOSED
- Shown: Worksheet: a neutral line under the worksheet for a cell whose cell type has a kind that its content sheet has not decided; no field is drawn at that position; on the run screen and in a record of History
- Placeholder {cell}: the name of the cell of that position, in the words of TX552
- Placeholder {question}: the identifier of the question of the content sheet that the kind of the cell type waits for, as the frozen file writes it
- Arnaud: ok (chat, 2026-12-25)

### Text TX570
- Key: worksheetCellTakesNoValue
- Text: "{cell}: nothing can be entered for this cell."
  - Origin: PROPOSED
- Shown: Worksheet: a neutral line under the worksheet for a cell that takes no value for a reason that is not a question; no field is drawn at that position; on the run screen and in a record of History
- Placeholder {cell}: the name of the cell of that position, in the words of TX552
- Arnaud: ok (chat, 2026-12-25)

### Text TX571
- Key: worksheetColumnHeading
- Text: "{column}:"
  - Origin: PROPOSED
- Shown: Worksheet: on a phone where the worksheet is drawn cell by cell, the heading of each column that the row does not fill, before its value on the same line; not read by a screen reader, which reads the value; on the run screen and in a record of History
- Placeholder {column}: the label of the column as the frozen checklist file gives it, in the language of the list, or the words of TX563 when its sheet has not decided it
- Arnaud: ok (chat, 2026-12-25)

### Text TX572
- Key: closingMenu
- Text: "Abort or cancel this checklist"
  - Origin: PROPOSED
  - Origin: REQ "The diver can abort at any moment."
  - Origin: REQ "Cancelling asks for a confirmation and is possible at any moment before the checklist is completed."
- Shown: Closing: the tooltip of the menu button in the bar of the run screen, offered only while the checklist is in progress; a screen reader reads it as the name of the button, and a long press shows it; the menu holds the abort control (TX14) and the cancel (closingCancelAction)
- Arnaud: ok (chat, 2026-12-25)

### Text TX573
- Key: closingCancelAction
- Text: "Cancel the checklist"
  - Origin: PROPOSED
  - Origin: REQ "It can simply be cancelled, for example when it was started by mistake: a cancelled checklist is not recorded, and so it is not in the statistics."
- Shown: Closing: the second item of the menu of the bar of the run screen (closingMenu), under the abort control (TX14), while the checklist is in progress; a touch opens the confirmation of a cancel (closingCancelTitle)
- Arnaud: ok (chat, 2026-12-25)

### Text TX574
- Key: closingCancelTitle
- Text: "Cancel this checklist?"
  - Origin: PROPOSED
  - Origin: REQ "Cancelling asks for a confirmation and is possible at any moment before the checklist is completed."
- Shown: Closing: the title of the confirmation of a cancel, a dialog opened from the menu of the bar of the run screen; a touch outside the dialog does nothing
- Arnaud: ok (chat, 2026-12-25)

### Text TX575
- Key: closingCancelLine
- Text: "It is deleted and is not recorded."
  - Origin: PROPOSED
  - Origin: REQ "a cancelled checklist is not recorded, and so it is not in the statistics."
- Shown: Closing: the line under the title of the confirmation of a cancel (closingCancelTitle), above its two buttons, until the cancel ends
- Arnaud: ok (chat, 2026-12-25)

### Text TX576
- Key: closingCancelConfirm
- Text: "Cancel the checklist"
  - Origin: PROPOSED
  - Origin: REQ "Cancelling asks for a confirmation and is possible at any moment before the checklist is completed."
- Shown: Closing: the first, prominent button of the confirmation of a cancel; a touch cancels the checklist, takes off the alerts of its timers and goes to the home screen, which then shows closingCancelledNotice
- Arnaud: ok (chat, 2026-12-25)

### Text TX577
- Key: closingCancelBack
- Text: "Back to the checklist"
  - Origin: PROPOSED
  - Origin: REQ "Cancelling asks for a confirmation and is possible at any moment before the checklist is completed."
- Shown: Closing: the second button of the confirmation of a cancel, under closingCancelConfirm; a touch closes the dialog and goes back to the checklist, nothing cancelled
- Arnaud: ok (chat, 2026-12-25)

### Text TX578
- Key: closingConfirmTitle
- Text: "Final confirmation"
  - Origin: PROPOSED
  - Origin: REQ "A first touch on it opens the final confirmation; a second touch marks the checklist as completed."
- Shown: Closing: the title in the bar of the final confirmation, the screen opened by the first touch on the big button at the end of the run screen (TX4)
- Arnaud: ok (chat, 2026-12-25)

### Text TX579
- Key: closingLoading
- Text: "Reading the checklist…"
  - Origin: PROPOSED
- Shown: Closing: with a progress circle while the final confirmation, or the screen after a completion, reads the checklist for the first time
- Arnaud: ok (chat, 2026-12-25)

### Text TX580
- Key: closingReadFailed
- Text: "The checklist could not be read."
  - Origin: PROPOSED
- Shown: Closing: when the final confirmation or the screen after a completion could not read the checklist, with a button that tries again; also on the run screen, under the big button (TX4), when its touch could not read the checklist or could not make it ready for the final confirmation; and as a short line at the bottom of the run screen when a touch on the menu of the bar (closingMenu) could not read the checklist
- Arnaud: ok (chat, 2026-12-25)

### Text TX581
- Key: closingGone
- Text: "This checklist no longer exists: it was cancelled."
  - Origin: PROPOSED
- Shown: Closing: when the checklist no longer exists: on the final confirmation, with the button closingGoHome; on the screen after a completion, with the button closingDone; in the confirmation of an abort when the checklist was gone at the moment of the abort, and in the confirmation of a cancel when the cancel ended while another screen was on top of it, each with the button closingGoHome; and as a short line at the bottom of the run screen when a touch on the menu of the bar (closingMenu) finds the checklist gone
- Arnaud: ok (chat, 2026-12-25)

### Text TX582
- Key: closingGoHome
- Text: "Go to the home screen"
  - Origin: PROPOSED
- Shown: Closing: the button that goes to the home screen under closingGone: on the final confirmation, in the confirmation of an abort, and in the confirmation of a cancel
- Arnaud: ok (chat, 2026-12-25)

### Text TX583
- Key: closingGoToUnit
- Text: "Go to the unit"
  - Origin: PROPOSED
- Shown: Closing: the button that goes to the screen of the unit once the checklist is closed: on the final confirmation and in the confirmation of a cancel, under closingAlreadyClosed; in the confirmation of an abort, under closingAborted, closingAbortedReasonNotKept or closingAlreadyClosed, when the abort could not go to the screen of the unit at once
- Arnaud: ok (chat, 2026-12-25)

### Text TX584
- Key: closingCompletedOutcome
- Text: "Completed"
  - Origin: PROPOSED
- Shown: Closing: never alone; it is the outcome put into closingAlreadyClosed when the checklist was completed meanwhile
- Arnaud: ok (chat, 2026-12-25)

### Text TX585
- Key: closingAlreadyClosed
- Text: "This checklist is already closed: {outcome}."
  - Origin: PROPOSED
- Shown: Closing: when the checklist was closed meanwhile: on the final confirmation, and in the confirmation of an abort or of a cancel at the moment of the write, each with the button closingGoToUnit; and as a short line at the bottom of the run screen when a touch on the menu of the bar (closingMenu) finds the checklist closed
- Placeholder {outcome}: the name of the outcome of the closed checklist: the text of closingCompletedOutcome for a completed one, the text of closingAbortedOutcome (TX7) for an aborted one; the code gives closingNotCompleted for a checklist in progress, a case its callers do not reach
- Arnaud: ok (chat, 2026-12-25)

### Text TX586
- Key: closingUnitLine
- Text: "Unit: {unit}"
  - Origin: PROPOSED
- Shown: Closing: at the top of the final confirmation of a checklist in progress, under the title of its list
- Placeholder {unit}: the name of the unit of the checklist, as the checklist holds it
- Arnaud: ok (chat, 2026-12-25)

### Text TX587
- Key: closingHasCritical
- Text: "This checklist has a critical warning."
  - Origin: PROPOSED
  - Origin: REQ "When a checklist has a critical warning, the final confirmation says so and offers "Aborted / Do not dive" first."
- Shown: Closing: on the final confirmation, under the line of the unit (closingUnitLine), in a box with the icon and the colours of the critical level, after the word of that level (warningLevelCritical, through warningLine), only when the completion would record a critical warning
- Arnaud: ok (chat, 2026-12-25)

### Text TX588
- Key: closingBlockersHeading
- Text: "What stops the completion"
  - Origin: PROPOSED
  - Origin: REQ "If a field is marked mandatory, a value is needed to move forward: a checklist cannot be completed while a mandatory value is missing."
  - Origin: REQ "a checklist can be completed with a step left unanswered if and only if that step is marked optional."
- Shown: Closing: on the final confirmation, the heading of the list of what stops the completion, only while something stops it; each item names its step (closingStepLine) and what is missing, and a touch on it opens the checklist at that step
- Arnaud: ok (chat, 2026-12-25)

### Text TX589
- Key: closingBlockersSentence
- Text: "The checklist cannot be completed until these are answered."
  - Origin: PROPOSED
  - Origin: REQ "If a field is marked mandatory, a value is needed to move forward: a checklist cannot be completed while a mandatory value is missing."
  - Origin: REQ "a checklist can be completed with a step left unanswered if and only if that step is marked optional."
- Shown: Closing: on the final confirmation, near the end, in place of the big button (TX4), while something stops the completion; the button closingAbortedOutcome (TX7) stays under it
- Arnaud: ok (chat, 2026-12-25)

### Text TX590
- Key: closingStepLine
- Text: "Step {number}: {text}"
  - Origin: PROPOSED
- Shown: Closing: a step that has a number, named on the closing screens: in an item of what stops the completion (closingBlockersHeading), above the boxes of the warnings and of the items not judged of a step, and in the lists of the failed and of the skipped steps of the final confirmation; also in the dialog of the running timers (closingTimersRunningTitle), one line per step whose timer runs; a row with no number is named by its text alone
- Placeholder {number}: the number of the step, as the run screen shows it beside the row
- Placeholder {text}: the text of the step as the run screen shows it, in the language of the list, with the values typed in its blanks
- Arnaud: ok (chat, 2026-12-25)

### Text TX591
- Key: closingBlockerNotAnswered
- Text: "Not answered: this step is not optional."
  - Origin: PROPOSED
  - Origin: REQ "a checklist can be completed with a step left unanswered if and only if that step is marked optional."
- Shown: Closing: on the final confirmation, in an item of what stops the completion (closingBlockersHeading), under the name of its step, for a step that is not optional and is neither passed nor failed
- Arnaud: ok (chat, 2026-12-25)

### Text TX592
- Key: closingBlockerSkipped
- Text: "Skipped, but this step is not optional."
  - Origin: PROPOSED
  - Origin: REQ "A step that is not optional cannot be skipped."
- Shown: Closing: on the final confirmation, in an item of what stops the completion (closingBlockersHeading), under the name of its step, for a step that is not optional and is marked as skipped
- Arnaud: ok (chat, 2026-12-25)

### Text TX593
- Key: closingBlockerMissing
- Text: "Missing: {value}."
  - Origin: PROPOSED
  - Origin: REQ "If a field is marked mandatory, a value is needed to move forward: a checklist cannot be completed while a mandatory value is missing."
- Shown: Closing: on the final confirmation, in an item of what stops the completion (closingBlockersHeading), under the name of its step, for a required value of a passed step that is missing and belongs to no one cell, when the value or its column has a label; a number still being typed counts as missing
- Placeholder {value}: the label of the missing value, or of its worksheet column, in the language of the list; for a label that its content sheet has not decided, the text of runNotDecidedYet with its question
- Arnaud: ok (chat, 2026-12-25)

### Text TX594
- Key: closingBlockerMissingCell
- Text: "Missing: cell {position}, {value}."
  - Origin: PROPOSED
  - Origin: REQ "If a field is marked mandatory, a value is needed to move forward: a checklist cannot be completed while a mandatory value is missing."
- Shown: Closing: on the final confirmation, in an item of what stops the completion (closingBlockersHeading), under the name of its step, for a required value of one cell that is missing on a passed step, when the value or its column has a label; a number still being typed counts as missing
- Placeholder {position}: the position of the cell, a whole number
- Placeholder {value}: the label of the missing value, or of its worksheet column, in the language of the list; for a label that its content sheet has not decided, the text of runNotDecidedYet with its question
- Arnaud: ok (chat, 2026-12-25)

### Text TX595
- Key: closingBlockerMissingCellNoLabel
- Text: "Missing: the value of cell {position}."
  - Origin: PROPOSED
  - Origin: REQ "If a field is marked mandatory, a value is needed to move forward: a checklist cannot be completed while a mandatory value is missing."
- Shown: Closing: on the final confirmation, in an item of what stops the completion (closingBlockersHeading), under the name of its step, for a required value of one cell that is missing on a passed step, when the value and its column have no label
- Placeholder {position}: the position of the cell, a whole number
- Arnaud: ok (chat, 2026-12-25)

### Text TX596
- Key: closingBlockerMissingNoLabel
- Text: "Missing: the value of this step."
  - Origin: PROPOSED
  - Origin: REQ "If a field is marked mandatory, a value is needed to move forward: a checklist cannot be completed while a mandatory value is missing."
- Shown: Closing: on the final confirmation, in an item of what stops the completion (closingBlockersHeading), under the name of its step, for a required value of a passed step that is missing and belongs to no one cell, when the value and its column have no label
- Arnaud: ok (chat, 2026-12-25)

### Text TX597
- Key: closingBlockerNotDecided
- Text: "{why} It stops the completion until it is decided."
  - Origin: PROPOSED
- Shown: Closing: on the final confirmation, in an item of what stops the completion (closingBlockersHeading), under the name of its step, for an item whose tick or requirement its content sheet has not decided
- Placeholder {why}: the text of runNotDecidedYet with the question of the content sheet that the item waits for; with the key of the step in place of the question when the item gives none
- Arnaud: ok (chat, 2026-12-25)

### Text TX598
- Key: closingWarningsHeading
- Text: "Warnings that will be recorded"
  - Origin: PROPOSED
  - Origin: ANSWER Q24
  - Origin: ANSWER P12
- Shown: Closing: on the final confirmation, the heading of the warnings that the completion would record, each in a box with the word, the icon and the colours of its level, under the name of its step or closingWholeChecklist; closingNone under it when there is none
- Arnaud: ok (chat, 2026-12-25)

### Text TX599
- Key: closingFailedHeading
- Text: "Failed steps"
  - Origin: PROPOSED
  - Origin: REQ "a step that failed gets a "failed" mark, which is recorded."
  - Origin: ANSWER Q24
  - Origin: ANSWER P12
- Shown: Closing: on the final confirmation, the heading of the list of the steps marked as failed, each named by closingStepLine; closingNone under it when there is none
- Arnaud: ok (chat, 2026-12-25)

### Text TX600
- Key: closingSkippedHeading
- Text: "Skipped steps"
  - Origin: PROPOSED
  - Origin: REQ "An optional step left unanswered when the checklist is completed is recorded as skipped."
  - Origin: ANSWER Q24
  - Origin: ANSWER P12
- Shown: Closing: on the final confirmation, the heading of the skipped steps: the steps marked as skipped and, once nothing stops the completion, the optional steps left unanswered that the completion would record as skipped, each named by closingStepLine
- Arnaud: ok (chat, 2026-12-25)

### Text TX601
- Key: closingSkippedNote
- Text: "An optional step left unanswered is recorded as skipped."
  - Origin: PROPOSED
  - Origin: REQ "An optional step left unanswered when the checklist is completed is recorded as skipped."
  - Origin: ANSWER P12
- Shown: Closing: on the final confirmation, the first line under closingSkippedHeading, once nothing stops the completion; while something stops it, closingSkippedOnceUnblocked is shown in its place
- Arnaud: ok (chat, 2026-12-25)

### Text TX602
- Key: closingNone
- Text: "None."
  - Origin: PROPOSED
- Shown: Closing: on the final confirmation, under closingWarningsHeading or closingFailedHeading when its list is empty, and under closingSkippedNote when no step would be recorded as skipped
- Arnaud: ok (chat, 2026-12-25)

### Text TX603
- Key: closingWholeChecklist
- Text: "The whole checklist"
  - Origin: PROPOSED
- Shown: Closing: on the final confirmation, above the box of a warning (closingWarningsHeading) or of an item not judged (closingNotJudgedHeading) that is about the checklist as a whole and not about one step
- Arnaud: ok (chat, 2026-12-25)

### Text TX604
- Key: closingAtCell
- Text: "Cell {position}: {text}"
  - Origin: PROPOSED
- Shown: Closing: on the final confirmation, the words of the box of a warning (closingWarningsHeading) or of an item not judged (closingNotJudgedHeading) that is about one cell, under the name of its step
- Placeholder {position}: the position of the cell that the warning or the item is about, a whole number
- Placeholder {text}: the words of the warning or of the item not judged, as the run screen words that box
- Arnaud: ok (chat, 2026-12-25)

### Text TX605
- Key: closingNoChangeAfter
- Text: "Once completed, it can no longer be changed."
  - Origin: PROPOSED
  - Origin: REQ "Once a checklist is marked completed it is immutable: it can be neither modified nor deleted (in the first version at least)."
- Shown: Closing: on the final confirmation of a checklist in progress, under its lists and above its buttons, always
- Arnaud: ok (chat, 2026-12-25)

### Text TX606
- Key: closingWorking
- Text: "Saving…"
  - Origin: PROPOSED
- Shown: Closing: with a turning circle, in place of the words of a button whose action runs: the big button of the run screen (TX4) while the timers are stopped before the final confirmation; the big button of the final confirmation while the completion is written; the button TX18 while the abort is written; closingCancelConfirm while the cancel is written
- Arnaud: ok (chat, 2026-12-25)

### Text TX607
- Key: closingNotSaved
- Text: "Could not be saved. Nothing changed."
  - Origin: PROPOSED
- Shown: Closing: a line in neutral colours, in place, when a write could not be saved: in the confirmation of an abort when no timer was stopped before the abort failed (also when the run screen failed before the abort for another reason than the save of the timers; once the timers that were running were stopped, closingNotSavedTimersStopped is said in its place), in the confirmation of a cancel, and on the final confirmation when the completion could not be saved; nothing is tried again by itself
- Arnaud: ok (chat, 2026-12-25)

### Text TX608
- Key: closingRefused
- Text: "Not completed: something stops the completion. Nothing was saved."
  - Origin: PROPOSED
  - Origin: REQ "If a field is marked mandatory, a value is needed to move forward: a checklist cannot be completed while a mandatory value is missing."
- Shown: Closing: on the final confirmation, under closingBlockersHeading, after a second touch on the big button was refused because something stops the completion; gone at the next read of the checklist
- Arnaud: ok (chat, 2026-12-25)

### Text TX609
- Key: closingNotJudged
- Text: "This checklist cannot be completed: it could not be judged. You can abort it."
  - Origin: PROPOSED
- Shown: Closing: on the final confirmation, in a box with no level under closingNoChangeAfter, after a second touch on the big button when the rules could not judge the checklist; the big button is then replaced by the button closingAbortedOutcome (TX7); gone at the next read of the checklist
- Arnaud: ok (chat, 2026-12-25)

### Text TX610
- Key: closingUnreadable
- Text: "This checklist cannot be read, so it cannot be completed. You can abort it."
  - Origin: PROPOSED
- Shown: Closing: on the final confirmation of a checklist in progress that cannot be read, alone with one button, closingAbortedOutcome (TX7), which opens the confirmation of an abort
- Arnaud: ok (chat, 2026-12-25)

### Text TX611
- Key: closingTimersNotSaved
- Text: "The timers could not be saved, so nothing was closed. Try again."
  - Origin: PROPOSED
- Shown: Closing: a line in neutral colours, in place, when the time held of a timer still running could not be saved before a closing and no other save of that touch succeeded: under the big button of the run screen (TX4), and in the confirmation of an abort opened from the menu of the bar of the run screen while no earlier touch of it stopped a timer; nothing is opened, and that touch writes nothing; when a save of that touch succeeded, or an earlier touch of the confirmation stopped a timer, closingTimersPartlySaved (TX687) is said in its place
- Arnaud: ok (chat, 2026-12-25)

### Text TX612
- Key: closingTimersRunningTitle
- Text: "A timer is running"
  - Origin: PROPOSED
  - Origin: REQ "A timed test stopped before its duration is recorded and is a warning; this includes the pre-breathe."
- Shown: Closing: the title of a dialog shown by the first touch on the big button of the run screen (TX4) when the timer of a step was started and still runs; a touch outside the dialog does nothing
- Arnaud: ok (chat, 2026-12-25)

### Text TX613
- Key: closingTimersRunningLine
- Text: "A test stopped before its duration is recorded as stopped."
  - Origin: PROPOSED
  - Origin: REQ "A timed test stopped before its duration is recorded and is a warning; this includes the pre-breathe."
- Shown: Closing: in the dialog of the running timers (closingTimersRunningTitle), under the lines that name each step whose timer runs (closingStepLine), above its two buttons
- Arnaud: ok (chat, 2026-12-25)

### Text TX614
- Key: closingTimersStop
- Text: "Stop the timer and continue"
  - Origin: PROPOSED
- Shown: Closing: the first, prominent button of the dialog of the running timers (closingTimersRunningTitle); a touch stops every timer still running, saves its time held and opens the final confirmation
- Arnaud: ok (chat, 2026-12-25)

### Text TX615
- Key: closingTimersBack
- Text: "Back to the checklist"
  - Origin: PROPOSED
- Shown: Closing: the second button of the dialog of the running timers (closingTimersRunningTitle); a touch closes the dialog and leaves the checklist with its timers running
- Arnaud: ok (chat, 2026-12-25)

### Text TX616
- Key: closingAborted
- Text: "The checklist is aborted."
  - Origin: PROPOSED
- Shown: Closing: in the confirmation of an abort, once the abort is kept, when another screen was put on top of the dialog meanwhile, with the button closingGoToUnit; when nothing is on top, the screen of the unit is shown at once with closingAbortedNotice
- Arnaud: ok (chat, 2026-12-25)

### Text TX617
- Key: closingAbortedReasonNotKept
- Text: "The checklist is aborted. The reason could not be saved."
  - Origin: PROPOSED
  - Origin: REQ "a reason can be given (optional)"
- Shown: Closing: in the confirmation of an abort, once the abort is kept, when a reason was typed in the field of TX17 and could not be stored, with the button closingGoToUnit
- Arnaud: ok (chat, 2026-12-25)

### Text TX618
- Key: closingCompletedTitle
- Text: "Checklist completed"
  - Origin: PROPOSED
- Shown: Closing: the title in the bar of the screen after a completion, opened by the second touch on the big button of the final confirmation; that screen shows the two closing lines (TX5, TX6), the reminder lists that follow the completed list, and closingDone
- Arnaud: ok (chat, 2026-12-25)

### Text TX619
- Key: closingNotCompleted
- Text: "This checklist is not completed."
  - Origin: PROPOSED
  - Origin: REQ "The two lines above are not shown after an abort."
- Shown: Closing: on the screen after a completion, in place of the two closing lines (TX5, TX6), when the checklist it reads is not completed, with the button closingDone; the code also gives it as the outcome of a checklist in progress in closingAlreadyClosed, a case its callers do not reach
- Arnaud: ok (chat, 2026-12-25)

### Text TX620
- Key: closingDone
- Text: "Done"
  - Origin: PROPOSED
- Shown: Closing: the last button of the screen after a completion, under the two closing lines (TX5, TX6) and the reminder lists; also under closingGone and closingNotCompleted on that screen; a touch goes to the screen of the unit, or to the home screen when the unit is not known
- Arnaud: ok (chat, 2026-12-25)

### Text TX621
- Key: closingNotJudgedHeading
- Text: "Not judged, not recorded"
  - Origin: PROPOSED
- Shown: Closing: on the final confirmation, under the warnings that will be recorded (closingWarningsHeading), the heading of the items that the rules could not judge, each in a box with no level and the question it waits for; shown only when there is such an item
- Arnaud: ok (chat, 2026-12-25)

### Text TX622
- Key: closingBlockerHint
- Text: "Opens this step in the checklist"
  - Origin: PROPOSED
- Shown: Closing: never drawn; a screen reader reads it as the hint of an item of what stops the completion on the final confirmation (closingBlockersHeading), whose touch opens the checklist at its step
- Arnaud: ok (chat, 2026-12-25)

### Text TX623
- Key: closingSkippedOnceUnblocked
- Text: "The optional steps left unanswered will be listed here once nothing stops the completion."
  - Origin: PROPOSED
  - Origin: REQ "An optional step left unanswered when the checklist is completed is recorded as skipped."
- Shown: Closing: on the final confirmation, under closingSkippedHeading, while something stops the completion, in place of closingSkippedNote and closingNone; the steps marked as skipped are listed under it
- Arnaud: ok (chat, 2026-12-25)

### Text TX624
- Key: closingAbortedNotice
- Text: "The checklist is aborted and is kept in the past checklists."
  - Origin: PROPOSED
  - Origin: REQ "An aborted checklist is kept in the history and is immutable like a completed one."
- Shown: Closing: a short line at the bottom of the screen of the unit, shown after an abort, whether it was asked from the menu of the bar of the run screen or from the final confirmation; it goes away by itself after a few seconds, or at a touch
- Arnaud: ok (chat, 2026-12-25)

### Text TX625
- Key: closingCancelledNotice
- Text: "The checklist is cancelled and is not recorded."
  - Origin: PROPOSED
  - Origin: REQ "a cancelled checklist is not recorded, and so it is not in the statistics."
- Shown: Closing: a short line at the bottom of the home screen, shown after a cancel; it goes away by itself after a few seconds, or at a touch
- Arnaud: ok (chat, 2026-12-25)

### Text TX626
- Key: historyTitle
- Text: "Past checklists"
  - Origin: PROPOSED
- Shown: History: the title in the bar of the list of the past checklists of a unit, opened from the screen of the unit
- Arnaud: ok (chat, 2026-12-25)

### Text TX627
- Key: historyLoading
- Text: "Reading the past checklists…"
  - Origin: PROPOSED
- Shown: History: with a progress circle while the list of the past checklists of a unit is read for the first time
- Arnaud: ok (chat, 2026-12-25)

### Text TX628
- Key: historyReadFailed
- Text: "The past checklists could not be read."
  - Origin: PROPOSED
- Shown: History: when the list of the past checklists of a unit could not be read, with a button that tries again
- Arnaud: ok (chat, 2026-12-25)

### Text TX629
- Key: historyUnitGone
- Text: "This unit no longer exists."
  - Origin: PROPOSED
- Shown: History: in place of the list of the past checklists when its unit no longer exists; nothing to try again
- Arnaud: ok (chat, 2026-12-25)

### Text TX630
- Key: historyEmpty
- Text: "No checklist recorded on this unit."
  - Origin: PROPOSED
- Shown: History: in the list of the past checklists of a unit that has none, under the draft notice (TX8) when that notice is shown
- Arnaud: ok (chat, 2026-12-25)

### Text TX631
- Key: historyOutcomeCompleted
- Text: "Completed"
  - Origin: PROPOSED
- Shown: History: the outcome of a completed checklist, on its row of the list of the past checklists, and at the top of its record with an icon
- Arnaud: ok (chat, 2026-12-25)

### Text TX632
- Key: historyOutcomeAborted
- Text: "Aborted / Do not dive"
  - Origin: REQ "A checklist can also end with an "Aborted / Do not dive" outcome."
  - Origin: ANSWER Q6
  - Origin: ANSWER Q22
- Shown: History: the outcome of an aborted checklist, on its row of the list of the past checklists, and at the top of its record with an icon; the same words as TX7
- Arnaud: ok (chat, 2026-12-25)

### Text TX633
- Key: historyOutcomeInProgress
- Text: "In progress"
  - Origin: PROPOSED
- Shown: History: the outcome of the checklist in progress, on its row of the list of the past checklists; a touch on that row opens the checklist itself, never a record
- Arnaud: ok (chat, 2026-12-25)

### Text TX634
- Key: historyWarningsRecorded
- Text: "{count, plural, =0{No warning recorded} =1{1 warning recorded} other{{count} warnings recorded}}"
  - Origin: PROPOSED
- Shown: History: on the row of a closed checklist in the list of the past checklists, under its outcome, when its closing recorded no critical warning; never on the checklist in progress
- Placeholder {count}: the number of warnings that the closing of that checklist recorded, of every level, one per recorded warning
- Arnaud: ok (chat, 2026-12-25)

### Text TX635
- Key: historyCriticalRecorded
- Text: "{level}: recorded on this checklist."
  - Origin: PROPOSED
- Shown: History: on the row of a closed checklist in the list of the past checklists, under its outcome, in a box with the icon and the colours of the critical level, when its closing recorded a critical warning; in place of historyWarningsRecorded
- Placeholder {level}: the word of the critical level, the text of warningLevelCritical
- Arnaud: ok (chat, 2026-12-25)

### Text TX636
- Key: historyListUnreadable
- Text: "The list of this checklist cannot be read"
  - Origin: PROPOSED
- Shown: History: on a row of the list of the past checklists, in place of the title of its list, when the checklist's own copy of its list cannot be read
- Arnaud: ok (chat, 2026-12-25)

### Text TX637
- Key: historyRecordTitle
- Text: "Past checklist"
  - Origin: PROPOSED
- Shown: History: the title in the bar of the record of a past checklist while the record is read, when it could not be read, and when the title of its list cannot be read
- Arnaud: ok (chat, 2026-12-25)

### Text TX638
- Key: historyRecordLoading
- Text: "Opening the past checklist…"
  - Origin: PROPOSED
- Shown: History: with a progress circle while the record of a past checklist is read for the first time
- Arnaud: ok (chat, 2026-12-25)

### Text TX639
- Key: historyRecordReadFailed
- Text: "The past checklist could not be read."
  - Origin: PROPOSED
- Shown: History: when the record of a past checklist could not be read, with a button that tries again
- Arnaud: ok (chat, 2026-12-25)

### Text TX640
- Key: historyRecordGone
- Text: "This checklist no longer exists."
  - Origin: PROPOSED
- Shown: History: in place of the record of a past checklist that no longer exists; nothing to try again
- Arnaud: ok (chat, 2026-12-25)

### Text TX641
- Key: historyRecordInProgress
- Text: "This checklist is still in progress: it has no record yet."
  - Origin: PROPOSED
- Shown: History: on the screen of a record asked for a checklist still in progress, above historyOpenRun; the run screen is opened over it once, and the diver reads this line on the way back
- Arnaud: ok (chat, 2026-12-25)

### Text TX642
- Key: historyOpenRun
- Text: "Open the checklist"
  - Origin: PROPOSED
- Shown: History: the button under historyRecordInProgress; a touch opens the checklist in progress
- Arnaud: ok (chat, 2026-12-25)

### Text TX643
- Key: historyRecordUnreadable
- Text: "This record cannot be fully read: only its outcome, the reason given for an abort, its date and time, its unit and the warnings recorded are shown, with a notice when its fingerprint does not match or cannot be checked."
  - Origin: PROPOSED
- Shown: History: in a box with no level on the record of a past checklist whose own frozen copies cannot be read, under its outcome, the reason given for an abort (on an aborted checklist; or that none was given), its date and time and its unit; under it only the notice of the check of the fingerprint, when the record does not match it or it cannot be checked, and the warnings recorded
- Arnaud: ok (chat, 2026-12-25)

### Text TX644
- Key: historyHashDiffers
- Text: "This record no longer matches the fingerprint stored when it was closed."
  - Origin: PROPOSED
- Shown: History: in a box in the colours of the warning level, near the top of the record of a past checklist, when the record does not match the fingerprint stored at its closing; the rest of the record is still shown; also on a record that cannot be fully read
- Arnaud: ok (chat, 2026-12-25)

### Text TX645
- Key: historyHashNotChecked
- Text: "The fingerprint of this record could not be checked."
  - Origin: PROPOSED
- Shown: History: in a box with no level, near the top of the record of a past checklist, when its fingerprint cannot be checked; also on a record that cannot be fully read; nothing is shown when the fingerprint matches
- Arnaud: ok (chat, 2026-12-25)

### Text TX646
- Key: historyNotJudgedAtAbort
- Text: "This checklist could not be judged when it was aborted."
  - Origin: PROPOSED
- Shown: History: on the record of an aborted checklist, the words of the box of the warning that its closing recorded because the rules could not judge the checklist, after the word of the level it was recorded with (through warningLine), or inside runWarningAtLeast when that level may be higher
- Arnaud: ok (chat, 2026-12-25)

### Text TX647
- Key: historyAbortReason
- Text: "Reason given for the abort: {reason}"
  - Origin: PROPOSED
  - Origin: REQ "a reason can be given (optional)"
- Shown: History: at the top of the record of an aborted checklist, under its outcome, when a reason was kept
- Placeholder {reason}: the reason of the abort, as the diver typed it in the field of TX17
- Arnaud: ok (chat, 2026-12-25)

### Text TX648
- Key: historyNoAbortReason
- Text: "No reason was given for the abort."
  - Origin: PROPOSED
  - Origin: REQ "a reason can be given (optional)"
- Shown: History: at the top of the record of an aborted checklist, under its outcome, when no reason was kept
- Arnaud: ok (chat, 2026-12-25)

### Text TX649
- Key: historyDateLabel
- Text: "Date and time"
  - Origin: PROPOSED
- Shown: History: at the top of the record of a past checklist, the label of its date and its time (through runLabelledValue), unless a header row of its list shows the date; also on a record that cannot be fully read
- Arnaud: ok (chat, 2026-12-25)

### Text TX650
- Key: historyUnitLabel
- Text: "Unit"
  - Origin: PROPOSED
- Shown: History: at the top of the record of a past checklist, the label of its unit (through runLabelledValue), always; also on a record that cannot be fully read
- Arnaud: ok (chat, 2026-12-25)

### Text TX651
- Key: historyDiverLabel
- Text: "Diver"
  - Origin: PROPOSED
- Shown: History: at the top of the record of a past checklist whose rows can be read, the label of the name of the diver (through runLabelledValue), unless a header row of its list shows it
- Arnaud: ok (chat, 2026-12-25)

### Text TX652
- Key: historyLocationLabel
- Text: "Dive location"
  - Origin: PROPOSED
  - Origin: REQ "**Optional common fields:** "Dive Location" and "Dive Buddy" are optional fields that any checklist can have."
- Shown: History: at the top of the record of a past checklist whose rows can be read, the label of the dive location (through runLabelledValue), unless a header row of its list shows it
- Arnaud: ok (chat, 2026-12-25)

### Text TX653
- Key: historyBuddyLabel
- Text: "Dive buddy"
  - Origin: PROPOSED
  - Origin: REQ "**Optional common fields:** "Dive Location" and "Dive Buddy" are optional fields that any checklist can have."
- Shown: History: at the top of the record of a past checklist whose rows can be read, the label of the dive buddy (through runLabelledValue), unless a header row of its list shows it
- Arnaud: ok (chat, 2026-12-25)

### Text TX654
- Key: reminderChannelName
- Text: "Cell age reminders"
  - Origin: PROPOSED
  - Origin: REQ "The warning is shown on the home screen, during the checklist and as a notification."
- Shown: Notifications of Android: the name of the channel of the cell age reminders, in the notification settings of Android for the application, given in the language the application shows at each pass of the reminders
- Arnaud: ok (chat, 2026-12-25)

### Text TX655
- Key: reminderChannelDescription
- Text: "A notification when an O2 cell nears one of its age limits."
  - Origin: PROPOSED
  - Origin: REQ "We need to display a warning when the cells are nearing their end of life."
  - Origin: REQ "The warning is shown on the home screen, during the checklist and as a notification."
- Shown: Notifications of Android: the description of the channel of the cell age reminders, in the notification settings of Android for the application, given in the language the application shows at each pass of the reminders
- Arnaud: ok (chat, 2026-12-25)

### Text TX656
- Key: reminderTitle
- Text: "{unit}: cell {position} nears an age limit"
  - Origin: PROPOSED
  - Origin: REQ "The warning is shown on the home screen, during the checklist and as a notification."
  - Origin: REQ "The notification is sent once per cell and per limit, when the month before the limit starts."
  - Origin: REQ "It applies to the three age limits (installation, manufacture, solid state)."
- Shown: Notifications of Android: the title of a cell age reminder, a notification of the phone for one installed cell of a unit that is not archived, set once per cell and per age limit for 09:00 local time on the day its time before the limit starts, or posted at once when that moment has passed and the limit is not reached yet; nothing is posted once the limit is reached, nor while the phone does not permit the notifications of the application; touching it opens the screen of the unit; one title for every age limit
- Placeholder {unit}: the name of the unit in which the cell is installed
- Placeholder {position}: the position of the cell in the unit, in the order of the dive computer
- Arnaud: ok (chat, 2026-12-25)

### Text TX657
- Key: reminderNearingInstallation
- Text: "On {date} it reaches its age limit from its installation."
  - Origin: PROPOSED
  - Origin: REQ "The warning is shown on the home screen, during the checklist and as a notification."
  - Origin: REQ "It applies to the three age limits (installation, manufacture, solid state)."
- Shown: Notifications of Android: the sentence of the text of a cell age reminder, after the word of its level (warningLine or warningAtLeastLine), for an age limit counted from the installation date, when the rules give the day the limit is reached; the number of the limit is not given; an age that is not counted from the manufacture date, a solid state sensor included, is counted from the installation date; the reminder is a notification of the phone for one installed cell of a unit that is not archived, set once per cell and per age limit for 09:00 local time on the day its time before the limit starts, or posted at once when that moment has passed and the limit is not reached yet; nothing is posted once the limit is reached, nor while the phone does not permit the notifications of the application; touching it opens the screen of the unit
- Placeholder {date}: the day the limit is reached, from the dates of the rules, written YYYY-MM-DD
- Arnaud: ok (chat, 2026-12-25)

### Text TX658
- Key: reminderNearingManufacture
- Text: "On {date} it reaches its age limit from its manufacture."
  - Origin: PROPOSED
  - Origin: REQ "The warning is shown on the home screen, during the checklist and as a notification."
  - Origin: REQ "It applies to the three age limits (installation, manufacture, solid state)."
- Shown: Notifications of Android: the sentence of the text of a cell age reminder, after the word of its level (warningLine or warningAtLeastLine), for an age limit counted from the manufacture date, when the rules give the day the limit is reached; the number of the limit is not given; the reminder is a notification of the phone for one installed cell of a unit that is not archived, set once per cell and per age limit for 09:00 local time on the day its time before the limit starts, or posted at once when that moment has passed and the limit is not reached yet; nothing is posted once the limit is reached, nor while the phone does not permit the notifications of the application; touching it opens the screen of the unit
- Placeholder {date}: the day the limit is reached, from the dates of the rules, written YYYY-MM-DD
- Arnaud: ok (chat, 2026-12-25)

### Text TX659
- Key: reminderNearingInstallationNoDate
- Text: "It nears its age limit from its installation."
  - Origin: PROPOSED
  - Origin: REQ "The warning is shown on the home screen, during the checklist and as a notification."
  - Origin: REQ "It applies to the three age limits (installation, manufacture, solid state)."
- Shown: Notifications of Android: the sentence of the text of a cell age reminder, after the word of its level (warningLine or warningAtLeastLine), for an age limit counted from the installation date, when the day the limit is reached is not given by the rules (left open by the content sheet); the number of the limit is not given; an age that is not counted from the manufacture date, a solid state sensor included, is counted from the installation date; the reminder is a notification of the phone for one installed cell of a unit that is not archived, set once per cell and per age limit for 09:00 local time on the day its time before the limit starts, or posted at once when that moment has passed and the limit is not reached yet; nothing is posted once the limit is reached, nor while the phone does not permit the notifications of the application; touching it opens the screen of the unit
- Arnaud: ok (chat, 2026-12-25)

### Text TX660
- Key: reminderNearingManufactureNoDate
- Text: "It nears its age limit from its manufacture."
  - Origin: PROPOSED
  - Origin: REQ "The warning is shown on the home screen, during the checklist and as a notification."
  - Origin: REQ "It applies to the three age limits (installation, manufacture, solid state)."
- Shown: Notifications of Android: the sentence of the text of a cell age reminder, after the word of its level (warningLine or warningAtLeastLine), for an age limit counted from the manufacture date, when the day the limit is reached is not given by the rules (left open by the content sheet); the number of the limit is not given; the reminder is a notification of the phone for one installed cell of a unit that is not archived, set once per cell and per age limit for 09:00 local time on the day its time before the limit starts, or posted at once when that moment has passed and the limit is not reached yet; nothing is posted once the limit is reached, nor while the phone does not permit the notifications of the application; touching it opens the screen of the unit
- Arnaud: ok (chat, 2026-12-25)

### Text TX661
- Key: reminderEditedLine
- Text: "{text} (limit edited by you)"
  - Origin: PROPOSED
- Shown: Notifications of Android: the sentence of the text of a cell age reminder, with its mark, when the diver edited the number of that age limit in the settings; then put after the word of its level (warningLine or warningAtLeastLine)
- Placeholder {text}: the sentence of the reminder: one of reminderNearingInstallation, reminderNearingManufacture, reminderNearingInstallationNoDate, reminderNearingManufactureNoDate
- Arnaud: ok (chat, 2026-12-25)

### Text TX662
- Key: timerAlertChannelName
- Text: "Timer alerts"
  - Origin: PROPOSED
  - Origin: REQ "The phone also alerts when the application is in the background or the phone is locked."
- Shown: Notifications of Android: the name of the channel of the alerts of the end of a timer, in the notification settings of Android for the application, given when the channel is created, at the first alert on it, in the language the application shows then; a channel that already exists keeps the name it was created with (the plugin of the notifications creates a channel only when it does not exist; seen on a device: a French phone kept the English words, docs/step-7/trip-release-package-17.md, a36); the channel of the choice of the sound and the vibration, the default of the settings of the application
- Arnaud: ok (chat, 2026-12-25)

### Text TX663
- Key: timerAlertChannelDescription
- Text: "The alerts at the end of the timer of a checklist step."
  - Origin: PROPOSED
  - Origin: REQ "the application shows it, vibrates and plays a sound. In the settings the diver can turn off either the sound or the vibration; both cannot be off at the same time (both can be on)."
  - Origin: REQ "The phone also alerts when the application is in the background or the phone is locked."
- Shown: Notifications of Android: the description of the channel of the alerts of the end of a timer, in the notification settings of Android for the application; the channel of the choice of the sound and the vibration, the default of the settings of the application; given when the channel is created, at the first alert on it, in the language the application shows then; a channel that already exists keeps the name and the description it was created with (the plugin of the notifications creates a channel only when it does not exist; seen on a device: a French phone kept the English words, docs/step-7/trip-release-package-17.md, a36), so a phone where an earlier version created it keeps the earlier words
- Arnaud: ok (chat, 2026-12-25)

### Text TX664
- Key: timerAlertChannelSoundOnlyName
- Text: "Timer alerts, sound only"
  - Origin: PROPOSED
  - Origin: REQ "the application shows it, vibrates and plays a sound. In the settings the diver can turn off either the sound or the vibration; both cannot be off at the same time (both can be on)."
  - Origin: ANSWER GENERAL R17
- Shown: Notifications of Android: the name of the channel of the alerts of the end of a timer, in the notification settings of Android for the application, given in the language the application shows; the channel used when the settings of the application ask for the sound only
- Arnaud: ok (chat, 2026-12-25)

### Text TX665
- Key: timerAlertChannelSoundOnlyDescription
- Text: "The alerts at the end of the timer of a checklist step, when the settings of the application ask for the sound only."
  - Origin: PROPOSED
  - Origin: REQ "the application shows it, vibrates and plays a sound. In the settings the diver can turn off either the sound or the vibration; both cannot be off at the same time (both can be on)."
  - Origin: ANSWER GENERAL R17
- Shown: Notifications of Android: the description of the channel of the alerts of the end of a timer, in the notification settings of Android for the application, given in the language the application shows; the channel used when the settings of the application ask for the sound only
- Arnaud: ok (chat, 2026-12-25)

### Text TX666
- Key: timerAlertChannelVibrationOnlyName
- Text: "Timer alerts, vibration only"
  - Origin: PROPOSED
  - Origin: REQ "the application shows it, vibrates and plays a sound. In the settings the diver can turn off either the sound or the vibration; both cannot be off at the same time (both can be on)."
  - Origin: ANSWER GENERAL R17
- Shown: Notifications of Android: the name of the channel of the alerts of the end of a timer, in the notification settings of Android for the application, given in the language the application shows; the channel used when the settings of the application ask for the vibration only
- Arnaud: ok (chat, 2026-12-25)

### Text TX667
- Key: timerAlertChannelVibrationOnlyDescription
- Text: "The alerts at the end of the timer of a checklist step, when the settings of the application ask for the vibration only."
  - Origin: PROPOSED
  - Origin: REQ "the application shows it, vibrates and plays a sound. In the settings the diver can turn off either the sound or the vibration; both cannot be off at the same time (both can be on)."
  - Origin: ANSWER GENERAL R17
- Shown: Notifications of Android: the description of the channel of the alerts of the end of a timer, in the notification settings of Android for the application, given in the language the application shows; the channel used when the settings of the application ask for the vibration only
- Arnaud: ok (chat, 2026-12-25)

### Text TX668
- Key: timerEndTitle
- Text: "End of a timer"
  - Origin: PROPOSED
  - Origin: REQ "the application shows it, vibrates and plays a sound. In the settings the diver can turn off either the sound or the vibration; both cannot be off at the same time (both can be on)."
  - Origin: REQ "The phone also alerts when the application is in the background or the phone is locked."
- Shown: Notifications of Android: the title of the alert of the phone at the end of the timer of a numbered step of a checklist: set with the phone when the timer starts, by the part of the timed step and again by the Run screen when it opens or comes back to the front, and posted at the end of the timer, also when the application is in the background or the phone is locked, on the channel of the choice of the settings of the application; nothing is set when the phone does not permit the notifications or the alarms at an exact time; not written as a line of the Run screen
- Arnaud: ok (chat, 2026-12-25)

### Text TX669
- Key: timerEndBody
- Text: "Step {number}: {duration} reached."
  - Origin: PROPOSED
  - Origin: REQ "the application shows it, vibrates and plays a sound. In the settings the diver can turn off either the sound or the vibration; both cannot be off at the same time (both can be on)."
  - Origin: REQ "The phone also alerts when the application is in the background or the phone is locked."
- Shown: Notifications of Android: the text of the alert of the phone at the end of the timer of a numbered step of a checklist: set with the phone when the timer starts, by the part of the timed step and again by the Run screen when it opens or comes back to the front, and posted at the end of the timer, also when the application is in the background or the phone is locked, on the channel of the choice of the settings of the application; nothing is set when the phone does not permit the notifications or the alarms at an exact time; not written as a line of the Run screen
- Placeholder {number}: the number of the row of the timed step, as the checklist numbers its rows
- Placeholder {duration}: the duration of the timer of the step, in words (its number and its unit, as the checklist gives them)
- Arnaud: ok (chat, 2026-12-25)

### Text TX670
- Key: reminderListScreenTitle
- Text: "Reminder list"
  - Origin: PROPOSED
  - Origin: REQ "It is shown after the checklist is completed, and it can be shown at any time from the unit."
- Shown: Reminder lists: the title in the bar of the screen of one reminder list, opened from its row on the screen of a unit (reminderListsHeader), at any time, also while a checklist is in progress
- Arnaud: ok (chat, 2026-12-25)

### Text TX671
- Key: reminderListLoading
- Text: "Opening the reminder list…"
  - Origin: PROPOSED
- Shown: Reminder lists: with a progress circle while the screen of a reminder list reads it
- Arnaud: ok (chat, 2026-12-25)

### Text TX672
- Key: reminderListReadFailed
- Text: "This reminder list could not be read."
  - Origin: PROPOSED
- Shown: Reminder lists: when the screen of a reminder list could not read it, with a button that tries again
- Arnaud: ok (chat, 2026-12-25)

### Text TX673
- Key: reminderListGone
- Text: "This reminder list can no longer be shown: the application no longer has it, or its unit was deleted."
  - Origin: PROPOSED
- Shown: Reminder lists: alone on the screen of a reminder list that the installed application no longer has, or whose unit was deleted
- Arnaud: ok (chat, 2026-12-25)

### Text TX674
- Key: reminderListSectionNotDecided
- Text: "Section title not decided yet"
  - Origin: PROPOSED
- Shown: Reminder lists: in place of the title of a section of a reminder list that its content sheet leaves undecided; on the screen of a reminder list and, under the closing lines, on the screen after a completion
- Arnaud: ok (chat, 2026-12-25)

### Text TX675
- Key: reminderListTextNotDecided
- Text: "Text not decided yet"
  - Origin: PROPOSED
- Shown: Reminder lists: in place of a part of the text of a row of a reminder list, or of an application text shown with that row, that its content sheet leaves undecided; on the screen of a reminder list and, under the closing lines, on the screen after a completion
- Arnaud: ok (chat, 2026-12-25)

### Text TX676
- Key: reminderListNumbered
- Text: "{number}. {text}"
  - Origin: PROPOSED
  - Origin: REQ "A reminder list is text only in the first version: it has no ticks and nothing is recorded for it."
- Shown: Reminder lists: a row of kind reminder that has a number, on the screen of a reminder list and, under the closing lines, on the screen after a completion; a row with no number, or of another kind, is shown by its text alone
- Placeholder {number}: the number of the row, as the run screen numbers the rows of a list
- Placeholder {text}: the text of the row in the language of the list, its parts one after the other, with reminderListTextNotDecided for a part not decided
- Arnaud: ok (chat, 2026-12-25)

### Text TX677
- Key: reminderListAppliesNotDecided
- Text: "Whether this line applies to this unit is not decided yet."
  - Origin: PROPOSED
- Shown: Reminder lists: in a box with no level under a row of a reminder list whose hardware its content sheet leaves undecided, the row itself being shown; on the screen of a reminder list and, under the closing lines, on the screen after a completion
- Arnaud: ok (chat, 2026-12-25)

### Text TX678
- Key: reminderListsHeader
- Text: "Reminder lists"
  - Origin: PROPOSED
  - Origin: REQ "It is shown after the checklist is completed, and it can be shown at any time from the unit."
- Shown: Reminder lists: on the screen of a unit, under its checklists, the heading of the rows that open its reminder lists, one row per list by its title; not shown while they are read, nor when its model has none
- Arnaud: ok (chat, 2026-12-25)

### Text TX679
- Key: reminderListsReadFailed
- Text: "The reminder lists could not be read."
  - Origin: PROPOSED
- Shown: Reminder lists: in a box with no level, with the button commonTryAgain under it, on the screen of a unit when its reminder lists could not be read, and on the screen after a completion when the reminder lists that follow the completed list could not be read
- Arnaud: ok (chat, 2026-12-25)

### Text TX680
- Key: reminderListTimerHeader
- Text: "Timer"
  - Origin: PROPOSED
  - Origin: REQ "A timer is offered with the reminders, as a general tool: the diver can start it from the reminder screen, it is not tied to a step and nothing is recorded."
- Shown: Reminder lists: the heading of the timer, under the reminder list on its screen, and under the reminder lists on the screen after a completion when a reminder list follows the completed list
- Arnaud: ok (chat, 2026-12-25)

### Text TX681
- Key: reminderListTimerNote
- Text: "This timer is not tied to a step, and nothing of it is recorded."
  - Origin: PROPOSED
  - Origin: REQ "A timer is offered with the reminders, as a general tool: the diver can start it from the reminder screen, it is not tied to a step and nothing is recorded."
- Shown: Reminder lists: under reminderListTimerHeader, wherever the timer is shown
- Arnaud: ok (chat, 2026-12-25)

### Text TX682
- Key: reminderListTimerStart
- Text: "Start"
  - Origin: PROPOSED
  - Origin: REQ "A timer is offered with the reminders, as a general tool: the diver can start it from the reminder screen, it is not tied to a step and nothing is recorded."
- Shown: Reminder lists: the button of the timer before a start and after a reset; a touch starts counting up from zero
- Arnaud: ok (chat, 2026-12-25)

### Text TX683
- Key: reminderListTimerStop
- Text: "Stop"
  - Origin: PROPOSED
  - Origin: REQ "A timer is offered with the reminders, as a general tool: the diver can start it from the reminder screen, it is not tied to a step and nothing is recorded."
- Shown: Reminder lists: the button of the timer while it runs, at the place of reminderListTimerStart; a touch stops it and keeps the time shown
- Arnaud: ok (chat, 2026-12-25)

### Text TX684
- Key: reminderListTimerReset
- Text: "Reset"
  - Origin: PROPOSED
  - Origin: REQ "A timer is offered with the reminders, as a general tool: the diver can start it from the reminder screen, it is not tied to a step and nothing is recorded."
- Shown: Reminder lists: the button of the timer after a stop, on the line under the place of reminderListTimerStop, at the other side; a touch puts the time back to zero
- Arnaud: ok (chat, 2026-12-25)

### Text TX685
- Key: reminderListTimerElapsed
- Text: "{time} elapsed"
  - Origin: PROPOSED
  - Origin: REQ "A timer is offered with the reminders, as a general tool: the diver can start it from the reminder screen, it is not tied to a step and nothing is recorded."
- Shown: Reminder lists: the time of the timer, large, under reminderListTimerNote, wherever the timer is shown
- Placeholder {time}: the time since the touch on reminderListTimerStart, from the clock of the phone, in whole seconds, written minutes and seconds (m:ss), or hours, minutes and seconds (h:mm:ss) from one hour; at a stop, the time at the stop; 0:00 before a start
- Arnaud: ok (chat, 2026-12-25)

### Text TX686
- Key: closingNotSavedTimersStopped
- Text: "Could not be saved: the checklist is not aborted. The timers that were running are stopped, and their time is saved."
  - Origin: PROPOSED
- Shown: Closing: a line in neutral colours, in place, in the confirmation of an abort opened from the menu of the run screen, when the abort could not be saved after the timers that were running were stopped, their time saved and their alerts taken off (also when the checklist could not be read just before they were stopped, or could not be read or was no longer found just after: what was stopped is then not known, and the alerts are taken off all the same); said again at each later touch of the same confirmation whose abort fails; back on the checklist, the diver finds those timers stopped with their time held; nothing is tried again by itself
- Arnaud: ok (chat, 2026-12-25)

### Text TX687
- Key: closingTimersPartlySaved
- Text: "The checklist is not closed. The timers whose time could be saved are stopped. At least one timer could not be saved. Try again."
  - Origin: PROPOSED
- Shown: Closing: a line in neutral colours, in place, when, before a closing, the time held of at least one timer still running was saved and the save of another failed: under the big button of the run screen (TX4), after that touch; in the confirmation of an abort opened from the menu of the bar of the run screen, after that touch and after each later touch of the same confirmation that fails while a timer may still run (the save of a timer failed again, or the checklist could not be read before the timers were stopped); nothing is completed or aborted; the timers whose time held was saved are stopped, and the alerts of those stopped before their end are taken off; the time held of the timer whose save failed is not changed, and that timer keeps its alert; nothing is tried again by itself
- Arnaud: ok (chat, 2026-12-25)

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
