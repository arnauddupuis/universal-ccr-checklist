# Handoff

State of the project for a session that starts with no memory of the previous ones. Read [CLAUDE.md](../CLAUDE.md) and [REQUIREMENTS.md](../REQUIREMENTS.md) first; this file only adds what they do not say.

Last updated: 2026-12-05 (the clock of this machine, US Pacific time), in step 7: milestone M0 has met its gate and keeps it; Arnaud answered the sheet of the application's texts in four rounds and REQUIREMENTS.md follows his answers; 4 questions of the sheet, W7 and U12 wait for him, and every text waits for his `ok`; then the Sidewinder sheet, M1 and M2.

## Do this first

1. Run `git status`, `git diff`, `git log --oneline -15`, `git worktree list` and `git branch`. **Arnaud edits `docs/content/app-texts.md` himself,** and he may have edited `docs/step-7/questions-for-arnaud.md` too. Read his changes with `git diff`, never overwrite them, and do not commit a file he is editing before he says he has finished. A detached checkout under a scratch folder is a leftover of a reviewer: remove it with `git worktree remove` (see "Pending").
2. Read, whole: CLAUDE.md, REQUIREMENTS.md, and the plan, [step-5/plan.md](step-5/plan.md). The plan is longer than one read: read it in two parts, so that you do not miss its end, where "Validation", "Open" and "Corrections of 2026-12-05" are (that last part has a second paragraph, added after his answers on the sheet).
3. Read [step-7/last-message-to-arnaud.md](step-7/last-message-to-arnaud.md): it is the last message he got, with the six questions that are open (Q22 to Q25 of the sheet, W7, U12). If he has not answered, show it to him again and ask where his answers stand. Do not ask again anything that is in "Answers from Arnaud" of the plan or that is already on his list.
4. Read the rest of this file, then go on with "Next". Tell Arnaud in a few lines what you start with and how many agents you launch.

### The sheet of the application's texts: four rounds of answers are in

All on 2026-12-05. `git log --oneline -- docs/content/app-texts.md` shows each step.

- **Round 1, in the file** (`de98ec9`, his lines exactly as typed). He wrote on the `Arnaud:` lines of the texts, not of the questions: **he answers on the line of a text the question attached to it.** He wrote "validated", not `ok (date)`.
- **Rounds 2 to 4, in the chat, from his phone.** His messages, and the messages of ours that he answered, are kept whole in [step-7/chat-2026-12-05-app-texts.md](step-7/chat-2026-12-05-app-texts.md) and in the history of `docs/step-7/last-message-to-arnaud.md`: **a chat answer exists in no other file, so keep each chat round there**, with the message he answered.
- Each round: the main session records his words by script; one `content-drafter` applies them, in blocks whose `Arnaud:` line is empty; `domain-checker` agents check, one for the sources, one for his words against what was recorded; the drafter corrects its lines once and the main session the question blocks. The questions the main session writes after a check are not checked by an agent: the next round's checkers read them.
- **The sheet now:** 19 texts (TX14 to TX19 are the abort control, from his "that's perfect" on six proposed texts). **Open: Q22, Q23, Q24, Q25.** F7 is answered: he validates every text the application writes. **No text has an `ok`:** every block changed after his word on it, TX3 included (the sentence of REQUIREMENTS.md that it quotes changed). F20: his "validated" or "ok" may be written as `ok (date)` on a block that has not changed since.
- He left the position of the draft notice on each screen to the main session until he can try the application: record the choice in `docs/step-7/decisions.md` when it is made. His answer puts that notice on the screen of the unit, its reminders and its past checklists, and **not** at the top of a running checklist; he was told the consequence.

**REQUIREMENTS.md follows his answers** (`973e00d`, one commit, with his yes to the five sentences of W6): the disclaimer ("Do not show anymore", it remains until "Accept", not shown again from the background), the language of the phone, the capital letter rule (on line 105, so that no line number moved: W7 asks him whether that place is right), the final question in correct English, the two closing lines and past sheets. In the same commit: the reading (357 rows; INT-12, INT-13, PLAT-36, FIELD-56, CHK-47 to CHK-49 are new), the coverage, a new test for INT-13 and the names of INT-12 and PLAT-36 beside their tests (M0 has 19 requirements, all proven), the sheet, a second paragraph under "Corrections of 2026-12-05" in the plan. His answer to W6 (b): the grammar and the spelling of his sentences are corrected "only what divers can read", so the rest of REQUIREMENTS.md keeps his words as they are.

- The checker of sheets reads a `REQ` quote of an **answered** question as a record: when its sentence has since been corrected it prints an info line (Q2, Q3, Q4, Q11, Q14 today), not a failure.
- **Pending when this was written:** a `reviewer` was reading the tests and the checker change of `973e00d` in a detached checkout under the scratch folder of that session (`git worktree list` shows it). If decision D17 of `docs/step-7/decisions.md` does not record its result, run it again; then remove the checkout.
- Not done, for later: decision D13 keeps only the fall back to English, until he answers U12; the plan's milestone M7 and default P11 are corrected in the second paragraph of its "Corrections of 2026-12-05", and P12 waits for Q24 (Q24 proposes a whole flow to him, against the rule below on proposing an answer inside a question: it was deliberate, because three sources had to be put together and he was on his phone; it is labelled as a proposal); the button "Mark as completed" is on no sheet and may not exist (Q24); what the "About" tab shows when a document prints no revision is still a text to draft, now that F7 is answered.

What the checkers taught, to apply at every round of answers:

- **A question of ours must not say more than his words.** Quote his line and ask. Do not write "the text is validated", do not define a word he left open ("the same day" as what), do not propose the answer inside the question. A hedged line ("I think", "I'm not sure", "I'm thinking of") decides nothing. A bare "no" to an either-or question decides nothing either.
- **Never add words to a line he wrote,** in the sheet or in the general list. A reading of ours goes on a line of its own, marked as ours.
- **One of his lines can answer two questions,** and an answer can rest on a misunderstanding (Q16: "my misunderstanding"; Q7: his question back, "until a checklist is completed, correct?", suggests that he read "not validated" as about the diver, which is our reading, asked of him, not a fact). When an answer does not fit its question, explain with a concrete case and ask again.
- **An answer can overrule a default of the plan or add to REQUIREMENTS.md.** Name it in the question, and ask before REQUIREMENTS.md follows.
- **On his phone he cannot read the files.** A message then carries the exact words he must judge, with letters he can answer by.
- Kept for the import milestone, in Part 3 of the general list: three points that Q15 raised.

**When his next answers are in:** read [content/FORMAT.md](content/FORMAT.md), "The `Arnaud:` line and `History:`", before touching the sheet. Commit his lines first when he wrote in the file. Record, then one `content-drafter`, then the checks, then the reading copy (`python3 -I -B tools/content/sheet.py view docs/content/app-texts.md docs/step-7/views/app-texts.view.md`; it lists the open questions first, decision D16), `tools/check.sh`, and one commit. Do not start an implementer or cut a worktree while `tools/check.sh` fails. The texts of the build (`lib/l10n/app_*.arb`) are drafts marked as such; they follow the sheet only once he has validated it. The sheet holds English only.

### Milestone M0: where it stands

Done and committed on the local `main`:

- **Personas probed.** All six run on `claude-opus-5-5` (read from the `agent-*.meta.json` records). Called through the Agent tool, the implementer gets its own worktree and branch, started from the local `main`. In a workflow, pass `isolation: 'worktree'` with `agentType: 'implementer'`. To send an implementer back into an existing worktree (a correction round), call it from a workflow with `agentType: 'implementer'` and no isolation, give it the path, and first merge `main` into that branch yourself: its first check stops it when `main` is not an ancestor of its branch.
- **CLAUDE.md, the rule on commits:** "A sub-agent may commit only on the branch of its own git worktree. Only the main session commits on `main` and merges into it." (Arnaud, 2026-12-05: "do it".)
- **`.claude/settings.json`:** `worktree.baseRef` "head"; the allow list of [step-5/research/build-test.md](step-5/research/build-test.md), 7.4 (Arnaud, 2026-12-05: "yes, add the list"); deny rules for `gh` and for edits under `input_data/`.
- **`.gitignore`**, **`.genymotion.json`** (10 cloud devices), and `.env` ignored (Arnaud added that line himself).
- **The new reading of REQUIREMENTS.md:** [step-7/requirements-reading.md](step-7/requirements-reading.md), generated from `step-7/requirements-reading.json` by `tools/requirements-reading/reading.py`. 357 requirements since the change of REQUIREMENTS.md of 2026-12-05 (350 before it), each with the exact quotes of REQUIREMENTS.md behind it; the numbers of 2026-12-02 are kept (202 unchanged, 4 reworded, 12 corrected, 3 changed, 136 new). Two agents read the file without seeing each other, the main session merged them, two more checked the 350 rows. [step-5/requirements-coverage.md](step-5/requirements-coverage.md) is regenerated from it; the milestone of each new requirement is in `tools/step5-plan/generate.py` (the table `NEW`). **When REQUIREMENTS.md changes, `tools/check.sh` fails until the reading follows:** change the JSON file (new quotes, new rows), render, regenerate.
- **The findings of that reading:** [step-7/requirements-findings.md](step-7/requirements-findings.md): 7 questions for Arnaud (R1 to R7), 4 sentences of REQUIREMENTS.md that are stale or unclear (W1 to W4), 22 points for the content sheets (S1 to S22, to give to each `content-drafter` call), 10 decisions of later milestones (M-1 to M-10, to read when each milestone starts), and the status today of the 60 gaps and contradictions of 2026-12-02. The plan got three corrections of wording from it (its section "Corrections of 2026-12-05").
- **The Flutter project** at the root of the repository: Android and Linux (Linux only as a test target), no `ios` folder; application ID and namespace `io.github.arnauddupuis.universalccrchecklist`, label "CCR Checklist", `minSdk` 34, `targetSdk` 36, `compileSdk` 37. The Dart package is `universal_ccr_checklist`. A debug Android package was built from `main` on 2026-12-05 and `aapt2` shows those values. Nothing has run on a device yet.
- **`tools/check.sh`**, the only meaning of "it passes": project facts (application ID, SDK levels, label, licence, predictive back flag), Flutter 3.50.1 with Dart 3.14.0, the reading and the generated documents, packages exactly as `pubspec.lock`, translations, format, analysis, tests, coverage at 85% (`tools/coverage.py`, exclusions in `tools/coverage-exclusions.txt`; a file of `lib/` that no test loads fails it), and the integration tests on the Linux target when `integration_test/` exists. It takes no option.
- **Wave 1 of the code, merged:** exact decimals and the strict parser of typed numbers (`lib/core/numbers`, pure Dart), dates as YYYY-MM-DD, a time of day and our date field (`lib/core/dates`, `lib/widgets/date_field`), the four themes with the colours of the three warning levels and the field sizes (`lib/theme`), the local log and the error handlers (`lib/core/log`, `lib/core/errors`), the five languages with the hand-built list of delegates (`l10n.yaml`, `lib/l10n`, `lib/app.dart`). Each part was written by an implementer in its worktree, reviewed by an agent that did not write it, corrected, and the correction read by a second reviewer. 390 tests, 4 of them skipped on purpose (`test/theme/theme_contrast_test.dart`: they wait for Arnaud's answer on the palette, U5 and U6).
- **Wave 2 of the code, merged:** the start-up (`lib/main.dart`, `lib/startup`: the log first, then the error handlers, the application runs before the log directory is known), the settings store (`lib/data/settings`, the only code that touches `shared_preferences`), the disclaimer (`lib/ui/disclaimer`: it sits above the Navigator, so no screen, dialog or sheet can show before "Accept"; it remembers for which version of its text "do not show anymore" was chosen), an empty home screen and the navigation (`lib/ui/home`, `lib/navigation`), and an integration test on the Linux target. Reviewed by two agents with different lenses, corrected, and the correction read by a third. To add a screen: a name in `AppRoutes` and a builder in `AppNavigation.screens`. To add a setting: a `SettingKey` and typed methods in `SettingsRepository`. A test that starts the application must put the error handlers back in a `finally`, or a failing expectation hangs and hides its reason.
- **The gate of M0 is met (2026-12-05):** `tools/check.sh` exits 0 on `main` (484 tests, one skipped on purpose for the palette, every line of `lib/` covered, two integration tests on Linux), `python3 -I tools/gate.py M0` showed its 16 requirements proven (19 since the change of REQUIREMENTS.md of the same day, all proven), and the application ran on an Android 16 cloud device ([step-7/m0-device-run.md](step-7/m0-device-run.md)). M0 is in `tools/gates-done.txt`. **Left over from M0, not blocking its gate:** the proposal of the disclaimer text (it comes with the sheet of the application's texts), and the answers of Arnaud on Part 1 of his list.
- **The gate of every milestone as commands:** [step-7/gates.md](step-7/gates.md). `tools/gate.py <milestone>` fails when a requirement of the milestone is named by no test: every test writes the number of the requirement it proves beside the sentence it quotes.
- **Decisions of the main session** on tooling and presentation: [step-7/decisions.md](step-7/decisions.md), D1 to D15. An agent that meets one must know it is not a requirement.
- **One list of the open questions for Arnaud:** [step-7/questions-for-arnaud.md](step-7/questions-for-arnaud.md), with labels that do not change. Part 1 is needed now. Read it before asking him anything. A picture of the four themes for question U5 is [step-7/themes-preview.png](step-7/themes-preview.png).
- **M1, the two photos of 2026-12-04:** read twice, and **confirmed by Arnaud on 2026-12-05**: [step-7/m1-new-sheets-readings.md](step-7/m1-new-sheets-readings.md) holds the values and his words. One point is still asked (N2.12, a decimal mark). They are not yet in `docs/step-2/scans-reference-readings.json`: add them there, in a shape that also fits the O2ptima form, when the harness of M1 is written.
- **`tools/gh-perso.sh`:** runs `gh` as Arnaud's personal GitHub account with the token of the ignored `.env` (see "What waits for Arnaud").

In progress when this was written (check each before relying on it; `git worktree list` and `git branch` show what exists):

- **The content sheets, started.** The format is [content/FORMAT.md](content/FORMAT.md), version 2, corrected after a trial on the hardest real forms. Its script is `tools/content/sheet.py`: `check` (run by `tools/check.sh` on every sheet of `docs/content/`), `view` (writes a compact reading copy of a sheet: **this is what Arnaud reads**; it refuses to write inside `docs/content/`), `seal` and `unseal` (main session only, when he has validated a whole sheet; the ledger is `docs/content/VALIDATIONS.md`). 294 tests and a mutation script (the mutation script covers the failure reports of `check` only, not `view`). It was reviewed twice by agents that tried to defeat it. **The grammar is not to be tuned again before Arnaud has read one real view.** Known limits, to solve when a sheet needs them, not before: a level raised by a choice (a colour, a word), a value that depends on the brand of the cells or on a type of battery, a blank that exists only after a choice, the link between the row where a test starts and the row where it is confirmed, units for depth and weight.
- **The first sheet, [content/app-texts.md](content/app-texts.md), has had four rounds of Arnaud's answers** (see "Do this first"). One point for the O2ptima sheet came out of its first check: the Dive Rite manual is recorded as saying "Granular absorbent should never be reused." (`docs/step-3/evidence/o2ptima-cm.md`), while REQUIREMENTS.md names only the JJ and the FX CCR for the warning on re-used absorbent. One point for the FX CCR sheet: TX10 and TX11 are shown with its two tables (Q9, Q20), and Q25 asks him to confirm that their words stay there.
- **The tooling of the main session was reviewed** by two agents on 2026-12-05 (planted faults; the milestone of each new requirement) and corrected: `tools/check.sh`, `tools/coverage.py`, `tools/gate.py`, `tools/test_report.py` (a skipped or renamed test fails; `tools/skipped-tests-allowed.txt` names the one allowed), `tools/requirements-reading/reading.py`. **After any change of REQUIREMENTS.md:** read its diff, correct the rows and quotes of `docs/step-7/requirements-reading.json`, run `python3 -I tools/requirements-reading/reading.py stamp docs/step-7/requirements-reading.json`, render, regenerate the coverage (`python3 -I tools/step5-plan/generate.py`), give a milestone to each new row in the table `NEW`, and name it in a test if its milestone is in `tools/gates-done.txt`; put all of it in ONE commit, and cut no agent worktree in between, because `main` fails its check until it is whole.
- **Lessons on running agents, learned today.** A sub-agent of a session still receives the CLAUDE.md and the persona text that the session had when it started: repeat in each brief the rules that changed (today: a sub-agent may commit on its own worktree branch; the content personas follow FORMAT.md). Give a `device-tester` a detached checkout of the commit to test (`git worktree add --detach`), as reviewers get, and commit nothing into it while it runs. A reviewer that runs mutations can leave files behind: look at `git status` of the checkout it used.

### Next

1. **The content sheets (MC).** First his next answers on the sheet of the application's texts ("Do this first"); the Sidewinder sheet does not wait for them. Then the Sidewinder sheet, then the cell types sheet: one `content-drafter` per sheet, then one `domain-checker`, then one correction, then the view to Arnaud; no more rounds than that before he has read it. Give each drafter the points of [step-7/requirements-findings.md](step-7/requirements-findings.md), section 4, for its sheet, and check first that every general question it will meet is on Arnaud's list (F1, F2, F6, F16, F17, F18 are; the kind of the 3 minute default of the positive check is asked on the cell types sheet).
2. **M1, the measurement of the import** (gate 3): a throwaway harness on a device with the two candidate engines, scored on the confirmed sheets (the six of step 2 and the two of 2026-12-04). First put the two new sheets into the reference data. Dismiss the lock screen of a cloud device before any test (`adb shell wm dismiss-keyguard`, `svc power stayon true`): the first device run lost a test to it.
3. **M2, the data layer.** Read "Decisions of a later milestone" of the findings (M-1 to M-10) and Part 2 of the questions for Arnaud first: R2 and R3 are needed there.

The application ID is `io.github.arnauddupuis.universalccrchecklist` (A35 a). It is permanent after the first upload to Play; `tools/check.sh` checks it.

### What starts beside M0

- **MC, the content sheets.** The first sheet is the Sidewinder: the merged checklist is drafted from Arnaud's rules (A25 to A27, A26 c, A30) with the `content-drafter` persona, every row traced to the Protec sheet or to the KISS checklist, and he validates it line by line. He does not fill [step-5/sidewinder-merge-worksheet.md](step-5/sidewinder-merge-worksheet.md): it is the starting point. His rules collide at one place at least: per part B4 of [step-5/research/sidewinder/side-by-side.md](step-5/research/sidewinder/side-by-side.md), the KISS order puts the positive test before the oxygen is opened, while the Protec step checks that the cells stay "above 1.00" after the oxygen flush. The draft marks such places as questions on the sheet and resolves none.
- **M1, the measurement of the import.** After the two photos are confirmed: a throwaway harness on a device with the two candidate engines (gate 3). At the end of M1 a build is made that he tests on a real phone (A24 b). He sets the limits and the scope of the import after the measurement.

### What waits for Arnaud during step 7

The full list, with labels, is [step-7/questions-for-arnaud.md](step-7/questions-for-arnaud.md). In short:

- **`gh`, the token and pushes: answered on 2026-12-05 (K1 to K4, his words are in the list).** His personal GitHub account is `arnauddupuis`; his professional one is `adupuis`, and the plain `gh` of this machine is logged in on it. Never run a plain `gh`: CLAUDE.md now says so, the settings deny it, and they give it an invalid `GH_TOKEN` so that it cannot log in. Use `tools/gh-perso.sh`, which reads the token of his personal account from the ignored `.env` (he replaced the token he had pasted in the chat by a new, scoped one). His `~/.gitconfig` uses `gh` as the credential helper for github.com and the remote is HTTPS, so inside a session a plain `git push` gets the invalid token and fails: a push needs the token of `.env` in `GH_TOKEN` for that one command, without printing it (a small wrapper beside `tools/gh-perso.sh` is to be written the first time he asks for a push). **No push without his request**; he agreed to that.
- **Part 1 of the list is needed now (K1 to K4, U1, U10, F7, F20, W5 and W6 are answered; W7 and U12 are new):** R1 (may a build go out with a disclaimer text he has not validated), U1 to U9 (language at first start, time format, spaces and units in typed numbers, the calendar header, the palette, the red of a wrong entry, the back gesture on the disclaimer, the word for "rebreather", a disclaimer whose text changes), F12, F6, F2, F10, F11 (how he validates a sheet, and general rules of the sheets).
- **The Play account.** Its recovery is still pending (his answer of 2026-12-05). The plan assumes it counts as a new one: 12 testers for 14 days before production (A32). Ask again when the first build with the disclaimer exists.
- **Every content sheet,** line by line (gate 1). Nothing a diver reads is in the public release before he validated it.
- **The disclaimer:** he validates a proposal (A33). The build shows today only his own sentence of REQUIREMENTS.md, as a draft.
- **Signing: decided, to apply before the first upload to Play.** Both versions have the same signature ("Yes for the signing key, same signature for both", 2026-12-05): we generate our own app signing key and give a copy to Google when Play App Signing is configured ([step-5/research/build-test.md](step-5/research/build-test.md), 6.3). The key must never be in the repository nor given to an agent's worktree; where it is kept is his to say when it is generated.
- **The limits and the scope of the import,** after M1 (gate 3).

## Where the project stands

The steps are the numbered ones in REQUIREMENTS.md.

| Step | State | Result |
|---|---|---|
| 1. Analyse the checklist templates | Done | [step-1/checklist-templates-analysis.md](step-1/checklist-templates-analysis.md) and one verbatim transcription per source in [step-1/templates/](step-1/templates/) |
| 2. Analyse the hand-filled sheets | Done, readings confirmed by Arnaud | [step-2/scanned-checklists-analysis.md](step-2/scanned-checklists-analysis.md) and [step-2/scans-reference-readings.json](step-2/scans-reference-readings.json) |
| 3. Report with sourced research | Done | [step-3/report.md](step-3/report.md) and the quotes behind it in [step-3/evidence/](step-3/evidence/) |
| 4. Arnaud validates the report | Done, validated on 2026-12-02 | "Answers from Arnaud" in the report |
| 5. Plan | Done | [step-5/plan.md](step-5/plan.md), with its research in [step-5/research/](step-5/research/) |
| 6. Arnaud validates the plan | Done, validated on 2026-12-04 | "Answers from Arnaud" in the plan; REQUIREMENTS.md updated |
| 7. Development | **In progress: M0 has met its gate; MC, M1 and M2 are next** | See "Milestone M0: where it stands" and "Next" above |
| 8. First version reported | Not started | |

What is committed is listed under "Milestone M0: where it stands"; the rest of that section is in progress. Nothing has been pushed by an agent, and Arnaud has not asked for a push. The local `main` is far ahead of `origin/main`.

## Where decisions are recorded

- **REQUIREMENTS.md** holds his decisions in his own voice, and wins over every other file.
- **The plan,** section "Answers from Arnaud", holds each answer to its 37 questions and to the follow-ups, by number, with what he first said where he changed his mind. Its table "Proposed defaults" holds P1 to P31. He accepted them with the plan, P19 as amended above; P28 had been withdrawn, and P6 and P31 had already been decided by his answers A3 and A11 (c). The defaults are not copied into REQUIREMENTS.md; its section "Open points" points to them.
- **The step 3 report,** section "Answers from Arnaud", holds the answers of step 4.
- Working files of the plan, in `docs/step-5/`: `question-map.md`, `requirements-coverage.md` and `sidewinder-merge-worksheet.md` are generated by `python3 -I tools/step5-plan/generate.py`. Change the script, not the files. Since 2026-12-05 the coverage table is made from the reading of step 7 (`docs/step-7/requirements-reading.json`), which follows REQUIREMENTS.md as it stands; the reading of 2026-12-02 stays as the record the plan cites.

## Agent personas

Written on 2026-12-04 at Arnaud's request. He asked that the implementation and review agents run on Opus 5.5, then that the device tester and the documenter do too.

- **Six files in `.claude/agents/`:** `implementer`, `reviewer`, `domain-checker`, `content-drafter`, `device-tester`, `documenter`, all with `model: claude-opus-5-5`. Read a file before the first use of its persona: it says what the task must give, and the persona stops when an input is missing.
- **How they were made.** Drafted and criticised by two workflows: three critics on the drafts, two on the final text. The corrections of the last two were applied and not reviewed again.
- **Callers pass no model** (Agent tool `model`, workflow `agent()` `model`): a model passed in the call overrides the one in the file.
- **What a probe showed on 2026-12-04** (`tools/workflows/agent-personas-probe.js`). The models come from the session's records: the field `model` of each `agent-*.meta.json` under `~/.claude/projects/-home-arnaud-Code-universal-ccr-checklist/<session id>/subagents/workflows/<run id>/`. The tools, the skill and the working directory come from each agent's own answer. Never take an agent's word for its model.
  - All six are found by name. New or changed files were picked up by the session only after some minutes.
  - The reviewer and the domain-checker have Read and Bash only. No persona has a tool that starts sub-agents. The device-tester has Monitor and gets the genymotion skill at start. Grep and Glob are not separate tools in this harness.
  - `implementer`, `reviewer`, `domain-checker` and `content-drafter` ran on `claude-opus-5-5`. `device-tester` and `documenter` ran on `claude-fable-5-2`. Their files had been changed to Opus 5.5 seconds before the probe, which is the likely cause and is not proven: probe these two again.
  - **Called from a workflow by agent type, the implementer got no worktree:** it ran in the main checkout on `main`. Its own first check stops it in that case. In a workflow, pass `isolation: 'worktree'` in the `agent()` call.
- **What the documentation says** about these files is in [step-5/research/claude-code-subagents.md](step-5/research/claude-code-subagents.md), with the points it could not find.
- **Duties that stay with the main session:** it gives the reviewer a separate checkout of the commit to review; after every `device-tester` call, whatever the outcome, it lists the Genymotion Cloud instances and stops any that the call started; it merges, one branch at a time, and reruns `tools/check.sh` after each merge; it keeps this handoff current; it alone talks to Arnaud.
- **No persona for translations.** Gate 1 of the plan gives the procedure for Spanish, German and Polish (three agents: translate, translate back, compare). Write those roles when the first translation is due.

## How step 7 is run

The plan has a section with this title; read it. In short, and with what was learned since:

- **One script decides.** `tools/check.sh`, written in M0, is the only meaning of "it passes". No agent reports "done" without its output.
- **Many agents, as Arnaud wants.** Implementers in parallel, each in its own worktree; then a reviewer and a domain-checker that did not write the work; then the main session merges. Say how many agents a workflow runs before or as it starts.
- **`ultracode`.** Arnaud used this keyword on 2026-12-04 and said he defers to the main session on how it works. When a session has it on, substantive work runs as workflows.
- **Nothing from memory,** for every agent: an unanswered domain question comes back in a list "Questions for Arnaud", never as a default.
- **Always stop the Genymotion Cloud instances,** also when tests fail.

## How Arnaud works

Things learned over the sessions that are not written elsewhere.

- **He answers numbered lists by number.** Keep the numbering stable between a question list and his reply. Give every question and every reading a label when you first show it: he noticed a label he had never seen and asked whether he had missed a question.
- **A validation is said, not inferred.** "Before we start" was not one. Ask it as its own question. Silence on a proposal is not an acceptance.
- **He answers in several messages** and says when the rest comes later. Record what he gave and wait.
- **He wants the project to use many agents.** He said so on 2026-12-01 ("heavily multi agents").
- **He edits documents directly.** He answered the Sidewinder questions inside [step-1/templates/sidewinder.md](step-1/templates/sidewinder.md). Check `git diff` when he says he answered something in a file. He also adds files to `input_data` and says "done".
- **He makes slips and says so.** When an answer contradicts an earlier one or the evidence, show both and ask before recording it; do not pick one silently. Several of his first answers changed once he saw a source or a consequence.
- **He is the source for domain facts, and the sources can still disagree with him.** Show both and ask.
- **He asks back when a question is unclear.** Explain with a concrete case, then ask again.
- **Record his words, not an improved version.** REQUIREMENTS.md is written in his voice. Where an answer had to be interpreted, say so in the chat and let him confirm.
- **English is not his first language.** Keep questions short and concrete.

## Methods used so far, to reuse

- **Transcribing a printed checklist:** one agent transcribes it into `docs/step-1/templates/`, a second reads the same PDF without seeing the first one's work, a script compares the two, and `tools/analysis/strict_check.py` searches every quoted string in the PDF text. The workflow is `tools/workflows/step1-transcribe-templates.js`. For the KISS checklist the two readings were compared with `tools/step5-sidewinder/compare_readings.py`.
- **Reading hand-filled sheets:** two blind readings per photo on upright, full-resolution tiles (`tools/workflows/step2-read-scans.js`), then an arithmetic cross-check. Two readings by the same model can share a mistake, so Arnaud confirms the values.
- **Sourced research:** agents download the documents and quote from the downloaded text; `tools/analysis/verify_quotes.py` checks each quote against its document (`tools/workflows/step3-sourced-research.js`). The verified claims are in [step-3/evidence/claims.json](step-3/evidence/claims.json); `tools/analysis/q.py` searches them and `tools/analysis/report_check.py` checks that every quotation in a report exists in them.
- **After editing the step 3 report,** rerun `python3 -I tools/analysis/report_check.py docs/step-3/evidence/claims.json docs/step-3/report.md` from the repository root. Its remaining misses should only be section titles and phrases of ours in quotation marks.
- **Reviewing a document before it goes to Arnaud:** fresh agents that did not write it, each with one lens (coverage, domain claims against their sources, feasibility), then one more that compares the record of his answers with what was written.
- **Measuring the import on a desktop:** the scripts of `tools/step5-import-measure/`, described in [step-5/research/paper-import.md](step-5/research/paper-import.md), section 5.
- **The downloaded manuals are not kept.** Each evidence file lists the address and the SHA-256 of every document, so they can be downloaded again with `curl`. The KISS manual and the iQsub manual of the FX CCR are in this case.
- **The workflow scripts contain absolute paths** of Arnaud's machine and of old scratch directories. Pass new paths when reusing them.

## Facts about this machine

- Flutter 3.50.1 and Dart 3.14.0 are in `/home/arnaud/Local_Installs/flutter/bin/`, not on PATH. Android platforms 35, 36 and 37 are installed in `/home/arnaud/Android/Sdk`.
- `gmsaas` now uses the same Android SDK as Flutter, `/home/arnaud/Android/Sdk` (A37 a). Arnaud says his Genymotion Desktop licence is permanent (A37 b); `gmtool license info` still printed an expiry date two days ahead on 2026-12-04, which a licence server renews. Check it before using the local device.
- Research builds of 2026-12-02 installed things in that SDK: CMake 3.22.1, platform android-35 and NDK 28.2.13676358. Arnaud was told about CMake that day, and about the two others on 2026-12-04; he did not ask to remove them.
- More in [step-5/research/build-test.md](step-5/research/build-test.md), section 0, written on 2026-12-02: where it differs from this list, this list is newer.
