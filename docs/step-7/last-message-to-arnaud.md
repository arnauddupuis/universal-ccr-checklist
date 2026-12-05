# The last message to Arnaud on the sheet of the application's texts (2026-12-05)

Kept so that a session that starts without memory can show it again. It was sent after his first answers on `docs/content/app-texts.md` were recorded. The links are written from the root of the repository.

---

Your answers are recorded, and the questions now show only what is still open.

**Where to read**

- The reading copy: [docs/step-7/views/app-texts.view.md](docs/step-7/views/app-texts.view.md). It now lists the 11 open questions first, then your 6 answered ones in a short table.
- The sheet: [docs/content/app-texts.md](docs/content/app-texts.md). The answered questions stay in it with your words, because a changed text cites them. You can answer on the `Arnaud:` line of a question, on the line of a text as you did, or here by label.

**How I read your answers (closed)**

Tell me if one is wrong.

- **Q1:** the disclaimer keeps its four statements; nothing is added.
- **Q3:** "Do not show anymore", with a capital D.
- **Q8:** the notice on translations is a warning when the language is selected, and a toast that can be dismissed on the main screen when the application uses the language of the phone.
- **Q11:** the two closing lines are not shown for a scanned sheet or a past checklist typed by hand, except "if the manual sheet is dated from the same day".
- **Q12:** the final question is written above the buttons of the final confirmation.

These answers changed the "Shown" column of TX1, TX4, TX5, TX6 and TX9, and the text of TX2. Your words moved to a history line of each block, and each of these blocks needs your ok on what it says now.

**One reading to confirm**

- **Q2 and U10 (TX1):** you wrote: "No. It shows when the application starts and it remains on until the diver click on "Accept". But it does not show every time the app loose focus and comes back from the background." The application was left in the background for hours and comes back, still running: is the disclaimer shown again? Yes or no. I read "no", and TX1 says so now. One checker read "not every time" as "sometimes".

**Still open on the sheet**

- **Q4 (TX4):** you asked about "depends". Yes: in English it is "your life depends on it". Which text do you want: (a) as written; (b) with "depends" only; (c) with "checked" and "depends"? If it changes, is line 171 of REQUIREMENTS.md corrected the same way?
- **Q5 (same as F7):** you answered on TX7 to TX13 one by one. Do you validate these texts on this sheet, line by line? Yes or no.
- **Q6 (TX7):** you wrote "I think it's the only place". Which words are shown (a) on the control that aborts a checklist and on its second confirmation; (b) on an aborted checklist in the list of past checklists: "Aborted / Do not dive", or other words?
- **Q7 (TX8):** you wrote "I'm not sure". Is your doubt about the screens, about the words of the notice, or both? For the screens, yes or no for each: (a) the screen of the unit; (b) the top of every checklist of that unit while it runs; (c) its reminders; (d) its past checklists.
- **Q9 (TX10, TX11):** (a) Is TX10 also shown with the two tables of the FX CCR? (b) Your "yes" on TX11: yes to "also shown with the FX CCR tables", yes to "I validate this text", or both? (c) "A small line below the table": is that decided? (d) Is it plain text, or in the colour of a level (blue, orange)?
- **Q10 (TX12):** you wrote "validated". (a) So TX12 is shown on both the JJ and the FX CCR, and no sentence of their manuals in its place: yes or no? (b) Plain text, or the colour of a level?
- **Q13 (TX13):** you asked where and why it would be shown. Where: anywhere, in place of one part of a screen. Why: a bug of ours. Example: on a statistics screen, the code that builds one chart fails. Without this text, the diver sees an empty grey area in place of the chart. With it, the diver reads this sentence there, the rest of the screen still works, and the error goes to the local log. Keep the sentence, change its words, or show only the grey area?
- **Q14 (TX5, TX6):** you wrote "Always know your PO2!" with an exclamation mark. REQUIREMENTS.md has none. Does the line end with "!"? And "Always perform a bubble check"?
- **Q15 (TX5, TX6):** your exception. (a) "dated from the same day": the same day as what? (b) "the manual sheet": a past checklist typed by hand, a scanned paper sheet, or both?
- **Q16 (TX4):** the question is now above the buttons, so default P11 of the plan ("The big button shows the question; a second touch completes") changes. (a) Which button is the big button, and which words are on it? (b) Does "a second touch completes" still hold?
- **Q17 (TX9):** (a) once the toast is dismissed, is it shown again at the next start, or never again? (b) The warning when the language is selected: a line of text under the choice, or a window to close? (c) Plain text, or the colour of a level? The toast depends on U1 (does the application follow the language of the phone?), which is still open on your list.

**Two new general questions**

- **F20:** you wrote "validated" on TX3 and TX12. The script reads only `ok (2026-12-05)` as your acceptance of a block. May I write it in that form where you write "validated" or "ok"? Or do you type `ok (date)` yourself?
- **W5:** four of your answers are not in REQUIREMENTS.md: the capital letter at the start of every sentence, the disclaimer not shown again from the background, the two closing lines with their same-day exception, and the question above the buttons. Do you want them written into REQUIREMENTS.md in your words, for you to read in the diff? Or do they stay on the sheet only?

**How it was done**

Your lines are in git exactly as you typed them (`de98ec9`). A script copied each one under its question, word for word. One agent applied the clear answers to the texts, and two others checked the result: one against the sources, one against your own words. They found 29 points. Most were questions of mine that said more than you wrote. One fault of mine to tell you: I had added a copy of your TX1 answer on your own line of Q2. The checker caught it, and your line is back as you wrote it.

What I did not apply, and why:

- TX1 keeps my reading of Q2; it is the question to confirm above.
- TX13 has no sentence of yours behind it. That is Q13 itself, so nothing changes until you answer.
- Q4 still says that "depends" is the correct English, because you asked.
- Two points I did not turn into questions: whether your rule on the capital letter also covers labels and buttons that are not sentences, and the translations; and whether "do" after the colon in "Draft, not validated: do not use it for a dive" starts a sentence. Tell me if one matters to you.

The corrections made after the two checks were not checked a second time by an agent. I read them myself, and the script check passes.

The rest of Part 1 of your list has not changed: [docs/step-7/questions-for-arnaud.md](docs/step-7/questions-for-arnaud.md).
