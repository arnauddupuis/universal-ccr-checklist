## Round K5, part two: letters (b) to (f) of decision D73

All five letters are done and committed, and `tools/check.sh` exits 0 on my last commit (f6f3943) with a clean tree. I did not call the advisor tool.

### Seams I changed
None.
- `runs_repository.dart`, `run_view.dart`, `run_row_parts.dart`, `timer_alerts.dart`, the route arguments, and the constructors of `CompleteButton` and `RunClosingMenu` are untouched.
- No file of lib/ui imports `timer_model.dart`.
- Two changes that are not seams:
  - `RunNumberField` (run_fields.dart) has a new optional parameter `step` (`RunStepView?`, default null).
  - `requirementText` has a new optional named parameter `step`.

### tools/check.sh
- **On the branch as I found it (aee7d3b):** I did not run it. The task says it passed on that commit, and the first implementer's report gives exit 0 on 988e750.
- **On cf24b92**, my letters done: exit 0.
- **On my last commit f6f3943**, tree clean: exit 0. The last lines:
  ```
  04:33 +6405 ~1: All tests passed!
  01:49 +10: All tests passed!      (integration tests on Linux)
  PASS
  EXIT=0
  ```
- `python3 -I tools/gate.py M5 / M6 / M7`: 27 requirements with 3 not proven, 11 with 1, 35 with 11. These are the counts the first implementer reported; this round lowers none.

### Commits (on worktree-wf_03fec4da-de7-1, from aee7d3b)
- e54e4ac (b)
- 8831b9a (c)
- 3c280ef (d)
- a6e25e5 (e)
- ae6dde3 and cf24b92 (f)
- f6f3943: one more test for (b), and the four pictures

`git status --short`: empty.

### (b) A touch on what stops the completion leads to its step: done
**Reproduced first** in `test/ui/run/bring_back_real_test.dart`:
- the real shipped Sidewinder list, 412 x 915 with a 48 dp bar, the real routes;
- the final confirmation pushed over the run, then a touch on a card.

On the code before the correction:
- With nothing focused, the first step (R8) came into view: box at y 112.
- With the free notes typed and focused (what the device-tester did), the same touch left R8 at y −14865, with the list at its end (pixels 16053 of 16257).

**The cause, as proved:** the field that had the focus when the confirmation was pushed takes the focus back when the run screen is on top again. A text field that takes the focus brings itself into view after the frame (`EditableText._handleFocusChanged` calls `_scheduleShowCaretOnScreen`), so it wins over the row asked. It is not the place where the run was left: that place is applied only once, when the screen opens.

**The correction** (run_screen.dart, `_bringIntoView`): before bringing the row into view, the field that kept the focus lets it go (`FocusScope.of(context).focusedChild?.unfocus()`). What it holds is already saved, because every change is saved at once. The screen did not mark a row brought into view for a screen reader before, so none is added.

**Tests:** five, in bring_back_real_test.dart:
- early step (the first blocker), with the notes focused;
- a step in the middle (the first blocker more than 8 rows after the first worksheet), with the notes focused;
- the last blocker, with the first header field focused;
- a run left at its notes with its screen closed, then opened with a row asked: the row asked wins over the place;
- nothing focused.

The check is that the row's box is whole inside the list and above the bar.

**Faults:**
- F1a, the unfocus removed: 3 tests fail.
  - `Expected: a value greater than or equal to <104.0> Actual: <-15009.0>`
  - `Actual: <-9219.0>`
  - `Expected: a value less than or equal to <867.0> Actual: <15508.0>`
- F1b, the place where the run was left applied over the row asked (`_lastChanged ?? _askedRow ?? widget.focusStepKey`):
  - At first no test failed. I added the "screen closed" test above.
  - Now it fails with `Actual: <-15165.0>`.

### (c) A new run opens at its top: done
- `_openingRow` gives null (the very top) when no step is answered and no row is known as changed.
- Every change of the diver keeps its row as the place, so a value typed gives a place and the rule of before holds.
- **A bug of before, found by my test:** the place `run.notes` (the free notes) was never applied, because it is not a row of `view.rows`. It is now accepted. Before, a run left at its notes reopened at its first step not answered.

**Tests:** in `test/ui/run/run_opens_at_top_test.dart`, on the real list built through the real repository, 412 x 915.
- A new run is at offset 0 and its first header field is whole in the list.
- CHK-27: with one step passed, it opens at the next step, with the header above the view.
- CHK-27: a new run with only the notes typed reopens at the notes.

**What CHK-26 and CHK-27 prove now:**
- **CHK-26** (run_screen_test, "the earlier ticks stay as they are"): unchanged and still true.
- **CHK-27** in run_screen_test (place R42 in memory) and in run_places_test (across a stop of the application): unchanged and still true. The place kept wins over the top.
- **CHK-27**, my two new tests: the rule of before holds once something is answered or typed.

**Fault F2** (a new run opened at step 1): 4 tests fail, for example `Expected: <0> Actual: <1076.0>`.

### (d) A value of an optional step that is not passed is not called "Required": done
- `requirementText` in run_fields.dart is the one place that chooses these words.
- New case: a required value of a step whose tick is known optional and whose state is not passed gives `runRequiredOnceTicked`.
- "Required" stays for a mandatory step, a step whose tick is undecided, an optional step that is passed, and a header row.
- The row's step is passed:
  - through the parts' field builder (`RunRowsContext.partOf`, which also builds the bare field of the worksheet);
  - through the plain number field and the text field of `_slot`;
  - through the fallback of the worksheet.
- A screen reader hears the same words, through the same function.

**Tests:** `test/ui/run/run_requirement_words_test.dart` (FIELD-59, quoting line 84).
- The function, in every case (four states × two ticks, an undecided tick, a header, a value not required, a requirement undecided).
- On the screen: the number field and the text field of seven invented steps, drawn and heard.
- The bare worksheet fields at 412 dp: an optional failed step and a mandatory step.

**Fault F3:** 3 tests fail, for example `Expected: 'Required only when the step is ticked.' Actual: 'Required'`.

### (e) The line under a column whose display is not decided: done
- `worksheetColumnNotDecided` now has `{column}` only.
- The fallback of the run screen used `runWorksheetNotDone` + `runNotDecidedYet(question)`. For a column that waits for a question it now draws the same key once; the other reasons are unchanged.
- The dash per cell stays (D61 (i)).
- In worksheet_part.dart there is now one line per column that waits for a question.

**Tests:**
- New: `test/ui/run/run_no_question_ids_test.dart`, on the real list, 4 states × 5 languages. No drawn text contains "cell-types." or "(question", and the new line is drawn in the state "running".

**Fault F4** (the question appended again): 16 tests fail, for example `Expected: not contains 'cell-types.' Actual: 'This version of the application does not show the values of column / .21 yet. (question …'`.

### (f) The skipped steps while something stops the completion: done
In confirmation_screen.dart, while there are blockers:
- only the steps marked as skipped are listed;
- in place of `closingSkippedNote` and "None." it says `closingSkippedOnceUnblocked`.

With no blocker, it is as before.

**Tests:** `test/ui/run_closing/confirmation_skipped_test.dart` (FIELD-36, line 86), four cases:
- blocked with nothing marked;
- blocked with one step marked skipped;
- not blocked with steps to skip;
- not blocked with nothing to skip ("None.").

**Fault F5:** 2 tests fail.

### The pictures, and what I saw
**How they were made:** a test in my scratch folder, on the real list from the real repository, 412 x 915 with a 48 bar, Roboto of the SDK.

**Committed** in docs/step-7/trip-device-run/:
- **k5-screens-new-run-top.png:**
  - "0 / 34", Diver "Invented Diver", Date, Time, Dive Location, Planned Depth, Planned Set Point.
  - The header is in view.
- **k5-screens-failed-optional-value.png:**
  - Step 7 "Failed (optional step)", its Value field, "Required only when the step is ticked.", then the warning "This step failed."
  - Step 8, skipped, says "Optional". Its value is not required in the sheet, as on the device.
- **k5-screens-confirmation-skipped.png:**
  - "Skipped steps", then "The optional steps left unanswered will be listed here once nothing stops the completion.", then "Step 8: …".
  - No "None.".
  - Then "Aborted / Do not dive" above the bar.
- **k5-screens-back-at-blocker.png:**
  - The notes were typed and focused, then I touched the card of R13 (step 5).
  - The run came back with step 5 at the top of the list.

### Existing tests I corrected, each with its reason
- **test/ui/run/run_places_test.dart, 3 tests:** "cancelled, then a new run…", "cancelled and left before…", "a store that fails…".
  - They expected a run with nothing answered to open at its first step not answered. D73 (c) makes it open at its top.
  - I changed the names and the `_inView(_firstNotAnswered())` lines into `_atTop`, which also checks that the invented view answers nothing.
  - "Never where the cancelled one was left" is kept.
- **test/ui/run/parts/worksheet_part_test.dart**, "the second column, whose display is not decided": the line no longer names the question.
  - It now expects the new line.
  - It checks that the column does wait for a question and that its identifier is drawn nowhere. This is stricter.
- **test/ui/run/run_fields_test.dart**, the fallback's worksheet test: same reason. It now expects `worksheetColumnNotDecided('Fixture computed one')`, and that 'fixture.Q3' is drawn nowhere.
- integration_test/outcomes_test.dart: not changed. Nothing it reads changed.

### New or changed texts (drafts; de, es and pl say "to be reviewed by independent agents")
- **runRequiredOnceTicked** (new, after runCellAgesFromToday; the description quotes line 84):
  - en: Required only when the step is ticked.
  - fr: Obligatoire seulement quand l'étape est cochée.
  - de: Nur erforderlich, wenn der Schritt abgehakt ist.
  - es: Obligatorio solo cuando el paso está marcado.
  - pl: Wymagane tylko wtedy, gdy krok jest odhaczony.
- **worksheetColumnNotDecided** (changed, the placeholder {question} removed). The English description says what changed and why, and keeps the question (cell-types.Q3) for us; the four others say "Changed by decision D73 (e)".
  - en: This version of the application does not show the values of column {column} yet.
  - fr: Cette version de l'application n'affiche pas encore les valeurs de la colonne {column}.
  - de: Diese Version der Anwendung zeigt die Werte der Spalte {column} noch nicht an.
  - es: Esta versión de la aplicación aún no muestra los valores de la columna {column}.
  - pl: Ta wersja aplikacji nie wyświetla jeszcze wartości kolumny {column}.
- **closingSkippedOnceUnblocked** (new, after closingBlockerHint; the description quotes line 86):
  - en: The optional steps left unanswered will be listed here once nothing stops the completion.
  - fr: Les étapes facultatives laissées sans réponse seront listées ici quand plus rien n'empêchera de terminer.
  - de: Die optionalen Schritte ohne Antwort werden hier aufgeführt, sobald nichts mehr den Abschluss verhindert.
  - es: Los pasos opcionales sin respuesta se mostrarán aquí cuando nada impida completarla.
  - pl: Kroki opcjonalne bez odpowiedzi zostaną tu wymienione, gdy nic nie będzie uniemożliwiać ukończenia.

### FOR THE DEVICE TESTER
1. **(c)** Start a new run. The screen must open with "Diver:", "Date:", "Time" in view, not step 1. Photograph it.
2. **(c)** Tick step 1, leave the run (back), and continue it from home. It must open at step 2, with the header above the view.
3. **(d)** Mark step 7 "Failed". Under its empty field: "Required only when the step is ticked.". Mark step 8 skipped: its field still says "Optional". Tick step 5: "Required". Photograph steps 5 to 8.
4. **(e)** Type the three readings in air (R11). Under the worksheet the line reads "This version of the application does not show the values of column / .21 yet.", with no "(question …)". Each cell of "/ .21" shows "—". Do the same in oxygen and in the record of a past checklist.
5. **(b)** Type a free note at the end of the list. With the keyboard still up, touch the big button. On the final confirmation, touch the card of step 9 (or any early step). The run must come back with that step at the top and the keyboard closed. Repeat with a step after the first worksheet and with the last card. Photograph each.
6. **(f)** With something stopping the completion and step 8 skipped, scroll the final confirmation to "Skipped steps". It must show the new line and step 8, and no "None.". Answer every blocker and come back: the old sentence returns, with the optional steps left unanswered (for example step 34) listed.

### Decisions taken (presentation, D20)
- **The row asked wins over the focus:** the field that had the focus lets it go, so its keyboard closes. This holds also when a timer alert brings a row back while the diver types. What was typed is already saved.
- **"New run":** no step answered and no row kept as changed. I did not inspect the header's values: the date and the time are filled at the start, so they cannot tell a typed value. The free notes now count as a place.
- **Wording:** "Required only when the step is ticked." follows line 84. The column line names the column's heading, for example "/ .21".
- **One line per column:** for a column that waits for a question, one line in the part and in the fallback, since the line names no question.
- **(f) layout:** the new line takes the place of the old sentence under the heading, then the steps marked as skipped follow.

### What I did not do
- I did not run check.sh at aee7d3b. My one copy has no .git, and check.sh calls git.
- No device, no Android build.
- I did not add a screen-reader focus on the row brought back: the screen marked none before.
- The points left for after the trip (D73) are untouched. That includes "Required" still drawn under a field that holds a value (on the device, point 1).

**Scratch:** `/tmp/claude-1000/s/999080772659/scratchpad/trip-k5b` holds:
- the copy, without build or .dart_tool;
- the pictures;
- `faults.py` and `faults.log`;
- `check1.log` and `check2.log`.

### Changes needed in shared files
None.

### Questions for Arnaud
None.
