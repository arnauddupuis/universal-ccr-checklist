# The last message to Arnaud (2026-12-05, the texts ready for his ok)

Kept so that a session that starts without memory can show it again. He was on his phone, so it does not rely on any file. The "Shown" lines below are those of the sheet at commit `f2ec67c`, with their references in brackets left out to keep the message short; the sheet and its reading copy have them.

---

The texts sheet is readable again. The "Shown" column is now short plain sentences; one agent rewrote the 19 lines, two others checked that no decision was added or lost (25 findings, corrected). Here are the 19 texts with where each is shown, for your `ok`.

- **TX1** "The application does not replace the manufacturer's procedures or proper rebreather training. Your life is in danger if a checklist is not completed correctly. The application warns of an out-of-range or failed item and records it; a critical warning does not prevent finishing a checklist. Whether you dive your unit or not is your responsibility."
  Shown: the disclaimer, shown when the application starts, with the checkbox of TX2 and the button of TX3: it stays on and blocks the application until the diver touches "Accept"; not shown again when the application comes back from the background still running, even hours later; shown again when the diver comes back after Android has stopped the application in the background, if "Do not show anymore" was not ticked; when Android closes only its screen and keeps the application in memory: asked in Q27
- **TX2** "Do not show anymore"
  Shown: the label of the checkbox of the disclaimer (TX1)
- **TX3** "Accept"
  Shown: the button of the disclaimer (TX1); it blocks the application until the diver touches it
- **TX4** "Are you certain that you correctly checked everything (need I remind you that your life depends on it)?"
  Shown: the final question, before the checklist is marked as completed; written on the big button at the end of the checklist; the first touch opens the final confirmation, listing the warnings, failed steps and skipped steps; warnings are those recorded; skipped steps include unanswered optional steps; under the list, the same big button and a button "Aborted / Do not dive"; with a critical warning, the confirmation says so and "Aborted / Do not dive" comes first; a second touch on the big button completes; no press-and-hold, no delay; no button "Mark as completed"; line 171 of REQUIREMENTS.md still says that one click completes: asked in W8 of the general list
- **TX5** "Always perform a bubble check."
  Shown: the first of the two closing lines, shown for every CCR when a checklist run in the application is completed; not after an abort; not when a scanned sheet or a past checklist typed by hand is validated, except a scanned paper list dated the same day as the scan
- **TX6** "Always know your PO2!"
  Shown: the second of the two closing lines, shown for every CCR when a checklist run in the application is completed; not after an abort; not when a scanned sheet or a past checklist typed by hand is validated, except a scanned paper list dated the same day as the scan
- **TX7** "Aborted / Do not dive"
  Shown: the name of the outcome; a button of the final confirmation, under its list, with the same big button (TX4); offered first when the checklist has a critical warning; touching it does not abort at once: it opens "Abort this checklist?" (TX15) with its reason field (TX17); shown on an aborted checklist in the list of past checklists; also when one aborted checklist is opened; the control that aborts a checklist and its second confirmation have other texts: TX14 to TX19
- **TX8** "Draft, not validated: do not use it for a dive"
  Shown: a visible notice on a unit that Arnaud has not validated yet, in the builds for the testers; shown on the screen of the unit, on its reminders and on its past checklists, also when one past checklist is opened; not at the top of a checklist of that unit while it runs; the main session chooses its position on each screen until Arnaud tries the application
- **TX9** "This translation was not checked by a human diver."
  Shown: only in Spanish, German and Polish; the application follows the language of the phone; when the diver selects the language: a line of text under the choice, in the colour of the info level; when the language of the phone is used: a toast that the diver can dismiss, on the main screen; the toast is blue; once dismissed, it never comes back
- **TX10** "The linearity worksheet assumes a correct calibration of the O2 sensors."
  Shown: a small line below the table, in blue; with every linearity worksheet, and, asked about the two tables of the FX CCR, "with every table whatever the model"; the words stay as they are with the FX CCR tables
- **TX11** "This result is the linearity of the cell up to 1.0 bar at the surface. It is not a proof that the cell will read a setpoint of 1.2 or 1.3 correctly during the dive: current limiting cannot be checked before the dive."
  Shown: with the result of each linearity worksheet; also with the tables of the FX CCR; as a small line below the table, in blue, like TX10; the words stay as they are with the FX CCR tables
- **TX12** "The manufacturer's manual forbids any re-use of the absorbent."
  Shown: with the scrubber time field of the JJ and FX CCR checklists, on both; no sentence of their manuals is shown in its place; in blue
- **TX13** "This part of the screen could not be shown."
  Shown: the sentence is kept; in place of a part of a screen that fails because of a bug of ours, and the error goes to the local log; no sentence of REQUIREMENTS.md asks for it, and an open question names it; from the code, not from Arnaud: in release builds, where a part of the screen fails to build; not in debug builds; in the language of the application, or in English if none is known
- **TX14** "Abort / Do not dive"
  Shown: the control that aborts a checklist, reachable during the whole checklist; the diver can abort at any moment; its second confirmation is TX15 to TX19, and REQUIREMENTS.md, line 173 asks for a second confirmation
- **TX15** "Abort this checklist?"
  Shown: the title of the second confirmation of the control that aborts (TX14); also opened by the button "Aborted / Do not dive" of the final confirmation (TX7)
- **TX16** "It is recorded as "Aborted / Do not dive" and can no longer be changed."
  Shown: a line of the second confirmation of the control that aborts, with its title (TX15); an aborted checklist is kept in the history and is immutable like a completed one; a completed one can be neither modified nor deleted, in the first version at least; "Aborted / Do not dive" in it is the name of the outcome (TX7)
- **TX17** "Reason (optional)"
  Shown: the reason field of the second confirmation of the control that aborts; also on the screen opened by the button "Aborted / Do not dive" of the final confirmation (TX7); the reason is optional
- **TX18** "Abort / Do not dive"
  Shown: one of the two buttons of the second confirmation of the control that aborts; by its words, the button that aborts
- **TX19** "Back to the checklist"
  Shown: one of the two buttons of the second confirmation of the control that aborts; by its words, the button that goes back to the checklist

**How to answer**

"ok" with the labels, for example "TX2, TX3, TX5 ok", or "all ok except TX9: ...". For this I need your answer to **F12** first: may I record an "ok" that you give here in the chat, or does only an `ok` typed in the file count?

Four blocks depend on a question that is still open, so their `ok` waits for it:

- **TX1** waits for **U14**: Android closes only the screen of the application and keeps the application in memory; coming back, the disclaimer is shown again if "Do not show anymore" was not ticked. Fine, as in U13? Yes or no.
- **TX16, TX18, TX19** (and TX7) wait for **Q26**: when "Aborted / Do not dive" of the final confirmation opens "Abort this checklist?", is it the same screen as during the checklist, whole, with its line and its two buttons? Yes or no.
- **TX4** waits for **W8**: line 171 of REQUIREMENTS.md still says "When the user clicks it, we mark the checklist as completed." I propose: "A first touch on it opens the final confirmation; a second touch marks the checklist as completed." Yes, or your words?

Two wordings to look at when you read: TX9 says the line under the language choice is "in the colour of the info level" and the toast is "blue", as you answered each; TX10 keeps your words "with every table whatever the model".

The Sidewinder sheet is still being drafted and checked; you get it when it passes.
