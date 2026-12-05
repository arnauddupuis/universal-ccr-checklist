# The last message to Arnaud on the sheet of the application's texts (2026-12-05, third round)

Kept so that a session that starts without memory can show it again. It was sent after his two chat messages of 2026-12-05 were recorded; he was on his phone, so it does not rely on any file.

---

Your answers are recorded and applied, except the six abort texts, which two agents are still adding and checking. Six questions are left on the sheet, and one on REQUIREMENTS.md.

**Decided by your answers**

- **Q2:** the disclaimer is never shown again when the application comes back from the background.
- **Q6 and Q18:** "Aborted / Do not dive" marks an aborted checklist in the list. The six texts of the abort control are accepted as proposed; they are being added to the sheet as TX14 to TX19.
- **Q9:** TX10 is a small blue line below every table, the FX CCR tables included. TX11 is also shown with the FX CCR tables.
- **Q10:** TX12 is shown on both the JJ and the FX CCR, in blue, with no sentence of the manuals.
- **Q13:** "This part of the screen could not be shown." is kept.
- **Q14:** "Always perform a bubble check." and "Always know your PO2!"
- **Q15:** the two lines are also shown for a scanned paper list dated the same day as the scan.
- **Q17:** the translation notice is a line of text under the choice of the language, in the colour of the info level. The application follows the language of the phone.
- **F20:** your "validated" on TX3 is written as `ok (2026-12-05)`.

**One text to confirm now (TX4)**

> Are you certain that you correctly checked everything (need I remind you that your life depends on it)?

You asked for the correct English and did not pick a letter. I took "checked" and "depends". Ok, or your words?

**Still open on the sheet (6)**

- **Q5 (same as F7):** the plan names five texts that you validate line by line. The sheet has others (the draft notice, the translation notice, the failed-screen sentence, later the cell age warnings). (a) You validate each one, like the five. (b) You do not, and you say who or what checks them. a or b?
- **Q7 (the draft notice):** the position is mine to choose until you try the application; noted. You asked whether (a) means "on the screen of the unit until a checklist is completed". No, in case you read it that way: "not validated" in this notice is about you, not about the diver. The notice is on a unit whose checklists you have not validated yet, and it stays until you validate that unit, whatever the diver completes. With that meaning: (a) on the screen of the unit, yes or no? You wrote "b) no. c) yes. d) yes." for (b) the top of every running checklist of that unit, (c) its reminders, (d) its past checklists: answer "same" if they stand.
- **Q19 (TX4):** "keep the original plan" brings back two defaults that can be read in two ways. (a) The question is written on the big button, and a second touch on the same button completes. (b) The question is written above two buttons, "Mark as completed" and "Aborted / Do not dive", and "Mark as completed" is the big button. (c) Something else.
- **Q20 (TX10, TX11):** both are now shown with the FX CCR tables, which give a tolerance, not a linearity. (a) "The linearity worksheet assumes a correct calibration of the O2 sensors.": do these words stay there, or other words? (b) "This result is the linearity of the cell up to 1.0 bar at the surface.": the same question. (c) Is TX11 shown like TX10, a small blue line below the table?
- **Q21 (the toast):** (a) your "no": a dismissed toast never comes back, yes or no? (b) Is the toast blue too?
- **Q22:** is "Aborted / Do not dive" also shown when one aborted checklist is opened? Yes or no.

**W6: the words for REQUIREMENTS.md**

You said yes to W5. I have not changed the file yet, because three of these go beyond the four points you approved. The sentences I propose:

1. The disclaimer: "Do not show anymore", and: "It remains on until the diver clicks on "Accept". It is not shown again when the application loses focus and comes back from the background, even hours later."
2. A new line: "Wording of the application: a sentence always starts with a capital letter, in the whole application."
3. The final question, as TX4 above, and: "When the user clicks it, we mark the checklist as completed."
4. The two closing lines with "." and "!", and: "They are not shown when a scanned sheet or a past checklist typed by hand is validated: it is a past sheet. The exception is a scanned paper list dated the same day as the scan."
5. "The application follows the language of the phone." On a phone set to a language we do not have, is the application in English?

(a) Yes to the five, or which one changes? (b) "Correct all the grammar and spelling mistakes I made": only in the texts a diver reads, or also in the rest of REQUIREMENTS.md? The second is a larger change: every sentence that another document quotes must follow.

**For when you are at your computer**

Every text that changed waits for your `ok` in [docs/step-7/views/app-texts.view.md](docs/step-7/views/app-texts.view.md): TX1, TX2, TX4 to TX7, TX9 to TX13, and the new TX14 to TX19. Only TX3 has it today.

**How it was done**

The first two rounds each had one agent that applies and two independent agents that check: 29, then 26 findings. By script, the second check found your 14 chat answers recorded character for character. Each finding was corrected, turned into one of the questions above, or kept for later:

- three points that came out of Q15 (pictures picked from the gallery, which date is compared, past checklists typed by hand) wait for the import milestone;
- for TX13, the code also decides two things nobody asked you: the sentence is not shown in a debug build, and it is in English where no language is known. They stay with U8 of your list.

Not checked by an agent: the corrections made after each check, the questions I wrote after the second check (Q5, Q7, Q18 to Q22) and W6. The third round, the six abort texts, is still running; I will tell you its result.

---

Sent after it, when the third round had reported:

The six abort texts are on the sheet as TX14 to TX19, checked by an agent that did not write them. Its check raised one more question:

- **Q23:** there are two ways to abort. During the checklist, the button "Abort / Do not dive" opens the confirmation "Abort this checklist?". At the end, the final confirmation has a button "Aborted / Do not dive". Does touching that last button abort at once, or does it also open "Abort this checklist?" with its reason field?

Q5 now also covers these six texts. The chat messages of today are kept whole in docs/step-7/chat-2026-12-05-app-texts.md.
