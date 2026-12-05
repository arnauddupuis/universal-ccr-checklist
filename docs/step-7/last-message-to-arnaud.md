# The last message to Arnaud on the sheet of the application's texts (2026-12-05, fourth round)

Kept so that a session that starts without memory can show it again. It was sent after his third chat message was recorded and applied, and after REQUIREMENTS.md was changed with his yes to W6. He was on his phone, so it does not rely on any file.

---

Your answers are applied, and REQUIREMENTS.md now holds the five sentences you approved. Six short questions are left.

**Decided by your answers**

- **TX4:** "Are you certain that you correctly checked everything (need I remind you that your life depends on it)?"
- **Q5 / F7:** you validate every text the application writes, not only the five of the plan.
- **Q7, the draft notice:** shown on the screen of the unit, on its reminders and on its past checklists; not at the top of a running checklist. So a diver who is running a checklist of a unit you have not validated sees no notice on that screen. I choose the position on each screen until you try the application.
- **Q19:** the question is written on the big button, and a second touch on the same button completes.
- **Q21:** a dismissed toast never comes back; the toast is blue too.
- **Q20 (c):** TX11 is a small blue line below the table, like TX10.

**REQUIREMENTS.md**

The five sentences are in, with two things to tell you:

- Your line labelled "Q22" was your answer to W6; I recorded it there.
- The sentence on capital letters is not a new line. I put it on the existing line "Wording: the spelling mistakes of the paper forms are corrected.", so that no line number of the file moves (many documents cite its lines by number). That is question W7 below.

Seven requirements are new. Three of them concern what is already built, and each has a test: the disclaimer stays until "Accept", it does not come back from the background, and the application follows the language of the phone.

**Still open (6)**

- **Q22:** (a) is "Aborted / Do not dive" also shown when one aborted checklist is opened? (b) Is the draft notice also shown when one past checklist of a draft unit is opened? Yes or no for each.
- **Q23:** at the end, the final confirmation has a button "Aborted / Do not dive". Does touching it abort at once, or does it also open "Abort this checklist?" with its reason field?
- **Q24:** with the question on the big button, here is how I would put the plan together. (1) At the end of the checklist: the big button, with your question on it. (2) First touch: the final confirmation opens, with the list of warnings, failed steps and skipped steps; under it the same big button, and a button "Aborted / Do not dive", which comes first when there is a critical warning. (3) Second touch on the big button: completed. No button named "Mark as completed". Yes, or what changes?
- **Q25:** to "do these words stay with the FX CCR tables, or other words?" you answered "yes" for TX10 and TX11. I read: the words stay as they are. Yes or no?
- **W7:** the capital-letter sentence on the "Wording" line, as said above: ok, or do you want it as its own line under "Languages"?
- **U12:** on a phone set to a language we do not have (Italian, for example), is the application in English? Today it is.

The rest of Part 1 of your general list has not changed (R1, U2 to U9, U11, F1, F2, F6, F10 to F12, F16 to F18, N2.12). One of them matters next: **F12**, may I record an "ok" that you give in the chat for a text you name, or does only an `ok` typed in the file count? It decides whether you can accept TX1 to TX19 from your phone.

**For when you are at your computer**

Every text of the sheet, TX1 to TX19, waits for your `ok` in [docs/step-7/views/app-texts.view.md](docs/step-7/views/app-texts.view.md). TX3 lost its `ok` because the sentence of REQUIREMENTS.md it quotes changed; its text, "Accept", did not. You can read the change of REQUIREMENTS.md with `git show 973e00d -- REQUIREMENTS.md`.

**How it was done**

Two agents applied (one for the reading of REQUIREMENTS.md, one for the sheet), three others checked (the sheet against its sources, your words against what was written, the reading against REQUIREMENTS.md), and each applier corrected once. The checkers' findings gave Q22 (b), Q24, Q25, W7 and U12. One more point is kept for the settings milestone, not asked now: whether a dismissed toast comes back when the language of the phone changes to another language that no diver checked. I wrote the three tests and the questions myself; a reviewer is reading the tests now, and I will tell you what it finds. The questions I wrote after the checks were not checked by an agent.

---

Sent after it, when the reviewer of the tests had reported:

The reviewer checked my three tests by breaking the application on purpose: the test of "not shown again from the background" does fail when the disclaimer comes back. Its findings are applied. One of them is a question for you:

- **U13:** the disclaimer is not shown again when the application comes back from the background, while it is still running. But when the application stays in the background for a long time, Android can stop it to free memory; coming back is then a new start, and the disclaimer is shown again if "Do not show anymore" was not ticked. (a) That is fine: a restart is a start. (b) It must not be shown again in that case either. a or b?

Kept for the settings milestone, not asked now: whether the application changes language at once when the language of the phone is changed while it runs.
