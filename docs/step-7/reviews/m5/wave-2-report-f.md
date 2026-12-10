## Task F of wave 2 (decision D91): typing the hours and minutes of row R22

The value of row R22 can now be typed in two fields, hours and minutes. It is stored exactly as D91 (a) to (d) says. The run screen and the record show "1 h 30 min". `tools/check.sh` exits 0 on my last commit `119081e`, and the tree is clean.

### `tools/check.sh`
- **Before any change: exit 1, but every test passed.** All 7301 unit and widget tests passed. The run failed only at `tools/test_report.py`: "not run: test/data/repositories/runs_repository_duration_test.dart is not a suite of the report". I created my premise test file while the check was running, so it appeared mid-run. For about a minute during that run I also had uncommitted edits in `lib/data/repositories/`; I took them back out with `patch -R` before the run ended. Because the run stopped there, the coverage step and the integration tests did not run on the base.
- **On my last commit `119081e`, clean tree: exit 0.** Last lines:
  - "06:17 +7446 ~1: All tests passed!"
  - "test report: 242 suites, 1 skipped test(s), 1 allowed"
  - "coverage: 18659 of 19208 lines = 97.14% (minimum 85%)"
  - integration tests on Linux: "02:47 +10: All tests passed!", then "PASS"

### Worktree, branch, commits
- Worktree `/home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_cb0ab63d-cbe-1`, branch `worktree-wf_cb0ab63d-cbe-1`.
- Started at `5b86f82`; `5b86f82` is an ancestor of HEAD. `main` has since moved to `704b517`, which only changes `docs/HANDOFF.md`, so `main` is not an ancestor of my branch.
- My commits, in order:
  - `cbd6813` the premise test
  - `485521a` the seams, the field, the texts
  - `68afc64` the repository tests
  - `81c9fb1` the completion test
  - `7da15e9` the screen tests
  - `80d6fd4` the record test and the screen cases
  - `57b3554` the pictures
  - `8b41410` the documents and the comment of `RunJudgements`
  - `119081e` one assertion in `run_fields_test`
- `git status --short`: empty.

### The premises I checked (none was false)
- **The premise test passed before any change to `lib/`.** `runs_repository_duration_test.dart` runs on a real database through the layer: `fx.store.saveValue(id, r22, v15, number: 90)` reads back as (90, 0, NULL) from raw SQLite. The run completes and `verifyRunHash` returns null.
- **Completion:** `lib/rules/completion.dart` L243-253, `valuePresent`, has `Known<ValueType>() => number != null`, and its doc says "a duration in hours and minutes: a number". I changed nothing there.
- **Schema:** `answer_values` has `number_unscaled`, `number_scale` (CHECK ≥ 0, and both null or both set) and `text_value`. The layer's `saveValue` (`drift_local_database.dart` L993-1051) writes `number?.scale`. Neither the schema nor the file format changed.
- **The switches on kinds of entry:**
  - The compiler checks only `_placeholderValue` (`run_rows.dart`) and, in tests, `_entry` in `runs_repository_seams_test.dart`.
  - The ones with a default branch: `run_fields.dart` `_stored()` (`_ => ''`), `_sameEntry` (`_ => a == b`), `entry is RunEntryNumber`, `if (slot.entry case RunEntryTyping)`; `run_rows.dart` `RunTextField stored` (`_ => null`) and `entry is! RunEntryCellAge`.
  - None of these ever gets a value in hours and minutes, because `_slot` sends that type to the new field. If one did, the new kinds would give '' or null: never a number.
  - `parts/**`, `history/**` and `run_closing/**` never switch on an entry.
- **The map was wrong on one point:** the key `runDurationMinutes` already exists (the "{number} min" of a timed step). My first draft wrote that key twice; I renamed my keys `runDurationHoursWord` and `runDurationMinutesWord`.

### The seams I changed (additions only; nothing existing changed)
- **`runs_repository.dart`:**
  ```dart
  Future<SaveOutcome> saveHoursAndMinutes(int runId, RunValueTarget target, {required int? minutes, required String? typedText});
  ```
  - It refuses as `saveNumber` does: `RunAlreadyClosed`, `RunGone`, `SaveRefusedNotStorable`.
  - It throws an `ArgumentError`, with nothing written, for a negative `minutes`, for `minutes` with a text, and for a text that is not of the form (b).
  - The real repository and the fake both implement it. The fake records `saveHoursAndMinutes(runId, step, value, subject, minutes, text)` and has a new `FakeRunWrite.saveHoursAndMinutes`.
- **`run_view.dart`, two new kinds of entry:**
  - `RunEntryHoursAndMinutes(int minutes)`, a complete duration. It carries the field bounds `hoursDigits = 3` (an engineering bound of the field, D5), `minutesDigits = 2` and `minutesPerHour = 60`, and `typedOf(text)`, which reads the form of (b) and (d): `^[0-9]{0,3}:[0-9]{0,2}$`.
  - `RunEntryUnreadable()`, with no content. **Why a second kind:** no existing kind can carry the unreadable case of (d) safely. `RunEntryNumber` gets printed as a number, `RunEntryTyping` puts its text in the sentence, and `RunEntryEmpty` would lose the line that says the value cannot be read.
  - The text of (b) is carried by the existing `RunEntryTyping`.
- **`database_runs_repository.dart`:** the new method, and a case `hoursAndMinutes` in `_entryOf` that applies (d).

### Each part of the task: all done
1. **The seams**, as above (`485521a`).
2. **The field: `lib/ui/run/run_duration_field.dart`.**
   - Two fields, hours then minutes, digits only, numeric keyboard, at most 3 and 2 digits, at least the height of the run screen's touch targets, the unit beside each field.
   - The action key of the hours field moves to the minutes field.
   - Every change saves through the queue of the screen.
   - A read is never written into either field while either has the focus or a save runs, nor when the fields already mean the same value ("01" and "05" stay as typed).
   - The line "The minutes go from 0 to 59." shows once neither field has the focus.
   - The requirement word follows `requirementText` (decision D76 (b)).
   - Read only: "Value: 1 h 30 min", or "nothing entered", or the unreadable line.
   - The sentence of the row shows `runDurationShown`; `run_rows.dart` places the field.
3. **Tests:** 13 repository tests, 1 completion test, 9 screen tests, 1 record test, 5 screen cases.

**The faults**, each planted alone in a scratch copy of the project. Every one made tests fail:

| Fault | What failed |
|---|---|
| F1: minutes stored as hours x 100 + minutes | 4 tests fail. "Expected (120, null) Actual (200, null)"; "Expected …[60] Actual …[100]" |
| F2: the text of (b) stored as a number | 5 tests fail. "Expected RunEntryTyping[1:75] Actual RunEntryHoursAndMinutes[135]" |
| F3a: the focus guard taken out | 1 test fails ("a read never writes into either field…"): "Expected '' Actual '1'" |
| F3b: every read written into the fields, as a naive field would | 5 tests fail, including the test of the read between the two fields |
| F4: "not a duration yet" shown while a field has the focus | 1 test fails. "Expected: not contains 'The minutes go from 0 to 59.'" |
| F5: a stored scale of 1 shown as a duration | 2 tests fail. "Expected RunEntryUnreadable Actual RunEntryHoursAndMinutes[15]" |
| F6: the duration printed as a bare number in the sentence | 2 tests fail, one of them the record test. "Actual: '14. Note surface interval before this dive: 90'" |
| F7: no save sent when the minutes field changes | 4 tests fail. "Expected …[90] Actual …[60]" |

**F3a against F3b.** With only the focus guard removed, the test of the read between the two fields still passes. That read brings 60 minutes, which is already what the fields mean, so the "same value" check keeps it out. That test fails on the naive field (F3b). F3a is caught by the separate test "a read never writes into either field while either has the focus".

### `tools/gate.py M5`
- Before: "M5: 27 requirements, 1 not proven" (CHK-32), and CHK-07 had 3 test files.
- After: "M5: 27 requirements, 1 not proven" (CHK-32, not this task), and CHK-07 has 4 test files (`run_duration_field_test.dart` added).
- FIELD-01, which my tests also name, belongs to no milestone in the coverage table.

### The pictures
Made at 412 x 915 in Roboto from the SDK, on views of the real shipped list read by the real repository. I made 42 of them (five languages, 100% and 200%) and looked at the ones listed below. In those, no text is cut or squeezed and the targets are whole and apart. Committed in `docs/step-7/trip-device-run/`:
- `wave2-f-r22-empty.png`: "14. Note surface interval before this dive: ____", the label "Value", fields [ h ] [ min ] on one line, and "Optional".
- `wave2-f-r22-filled.png`: the sentence ends "…: 1 h 30 min", the fields show 1 and 30, and "Optional" is gone.
- `wave2-f-r22-not-a-duration.png`: 1 and 75, the blank stays in the sentence, "Optional" and the line "The minutes go from 0 to 59." are shown.
- `wave2-f-r22-200.png`: German at 200%. The fields stack ("1 Std." above "75 min") and the line wraps cleanly.
- `wave2-f-r22-record.png`: "14. … 1 h 30 min / Skipped / not applicable (optional step) / Value: 1 h 30 min", with no field.

At 200% in Polish the fields also stack ("godz.", "min"). At 100% in Polish the sentence wraps as "1 godz. 30 / min", which reads correctly.

### Tests of the guidelines
`test/ui/run/run_screen_guidelines_test.dart` already walks the row kind 'step in hours and minutes' (`fixture.R22`) and covers the two fields:
- the four themes at 800 px wide: contrast of `Text` at 7:1, and every tappable semantics node in the list at least `runScreenTouchTarget` on its short side;
- 360 x 640 at 100%: each row kind scrolled into view, targets of 64 dp and contrast 7:1;
- 360 x 640 at 200% in the five languages: targets at least `runScreenTouchTarget`.

The text fields are tappable nodes, so they are measured. All pass.

### Existing tests I corrected
- `test/ui/run/run_fields_test.dart`: the test "a value this version cannot take (hours and minutes)…" now checks the note `runCannotBeTyped` on an invented choice step (`fixture.R94`). It also checks that the row in hours and minutes draws a `RunDurationField`. Reason: that type no longer shows the note.
- `test/data/repositories/runs_repository_seams_test.dart`: the exhaustive switch `_entry` gets the two new kinds, and its expected list gets them too. Reason: it would not compile otherwise; nothing was weakened.
- `test/ui/run/run_fixtures.dart`: the R22 slot now takes `entry`, `blocksCompletion` and `judgements` from the fixture maps. The default is still empty, so other tests are unaffected.
- `test/history/history_real_test.dart`: the shared setup saves V15 = 90 before filling the completed run, and one test is added. All earlier tests pass.

### New and changed texts (five files of `lib/l10n`, all drafts)
All are placed after `runDurationMinutes`. In de, es and pl the description says "to be reviewed by independent agents".

| Key | en | fr | de | es | pl |
|---|---|---|---|---|---|
| `runDurationHoursUnit` | h | h | Std. | h | godz. |
| `runDurationMinutesUnit` | min | min | min | min | min |
| `runDurationHoursWord` | hours | heures | Stunden | horas | godziny |
| `runDurationMinutesWord` | minutes | minutes | Minuten | minutos | minuty |
| `runDurationShown` | {hours} h {minutes} min | {hours} h {minutes} min | {hours} Std. {minutes} min | {hours} h {minutes} min | {hours} godz. {minutes} min |
| `runDurationSpoken` | 1 hour / {n} hours, 1 minute / {n} minutes | heure, heures (one/other) | Stunde, Stunden | hora, horas | godzina, godziny, godzin; minuta, minuty, minut |
| `runDurationMinutesRange` | The minutes go from 0 to 59. | (translated) | (translated) | (translated) | (translated) |
| `runDurationNotReadable` | The value stored here cannot be read by this version of the application. | (translated) | (translated) | (translated) | (translated) |

- The unit words are those the app already writes for hours and minutes (`redoHours`, `timerMinutes`).
- What each text follows: D91 (2) and (b) (citing D61 (b)) and D91 (d), with sheet R22 and Q19 a) quoted in the descriptions.
- Changed: the English description of `runCannotBeTyped` no longer lists a duration. Its text is unchanged.

### Documents
- `docs/step-7/database.md`: new section "What a value in hours and minutes holds", with D91 (a) to (d) word for word.
- `docs/step-7/checklist-format.md` L391 now points to that section.
- `docs/step-7/rules.md` 10.6: the presence of a duration is decided by D91.
- The doc of `RunJudgements` now says that a line of the worksheet sorts its boxes itself (D84; round-k9-review.md, "Should" 5).

### FOR THE DEVICE TESTER
1. Start a Sidewinder checklist and scroll to step 14, "Note surface interval before this dive: ____". Under "Value" there are two boxes, [ h ] and [ min ]. The old line "This value cannot be entered…" is gone.
2. Touch h and type 1. Press the keyboard's action key: the cursor goes to min. Type 30. The sentence reads "…: 1 h 30 min" and "Optional" disappears.
3. Close the app and reopen it: the boxes still show 1 and 30.
4. Change min to 75 and close the keyboard. "The minutes go from 0 to 59." appears, the sentence shows ____ again, and "Optional" comes back. While a box has the cursor, that line is not shown. Completing is still possible, because the value is optional.
5. Empty both boxes: the sentence shows ____ and "Optional" is back.
6. Type 1 and 30 again, then complete the run with step 14 left unticked. Open it from the history: step 14 reads "…: 1 h 30 min", "Skipped / not applicable (optional step)", "Value: 1 h 30 min", and has no box. The record's fingerprint check must say it matches.
7. TalkBack: the hours box says "Step 14, Value, hours, Optional" and the minutes box says "…, minutes, Optional". The record says "Value: 1 hour 30 minutes".
8. At 200% text, the two boxes stack one under the other.
9. Do not install an older package over this one after typing a value here (D91 (e)): an older package would show it as a bare number of minutes.

### Decisions taken (presentation and engineering, D20)
- The value's label ("Value") sits above the two boxes, like the worksheet fields. Each box has its unit drawn beside it, with no minimum width on the unit.
- The two boxes share one line only when each has room for five digits plus its unit. Otherwise they stack, and if even then a unit does not fit beside its box, the unit goes above it. Without this, the room test of the screen failed at 360 dp, at 100% and at 200%.
- The duration is written with both parts always: "0 h 45 min", "2 h 0 min". One form for every duration.
- A duration not complete yet, in a closed run or a record, shows its text as typed ("Value: 1:75") followed by the line about the minutes, as a number field shows a half-typed number.
- Messages to a screen reader: those about the whole value ("not saved", "cannot be read", "Missing") go on the hours box; "The minutes go from 0 to 59." goes on the minutes box.
- The save also throws for a text that is not of the form (b), so that the app never stores a form it would then read as unreadable.

### What I did not do
- The delay setting of the offer to redo the positive check (D91 (h)): out of scope.
- No integration test was added.
- No device was started and no Android build was made.
- The files of task E, `lib/rules/**`, the schema and `run_screen.dart` were not touched.
- **For the main session:**
  - The `.arb` files will conflict textually with task E. Resolve by keeping both sets of keys, then run `flutter gen-l10n`.
  - My brief gives line 169 of REQUIREMENTS.md for "every time a field is changed…"; the sentence is on line 167. My tests quote L167.
  - A value written by hand with a number at a scale other than 0 is shown as unreadable on the screen, but `valuePresent` in `lib/rules` still counts it as present. The app never writes such a value.

### Questions for Arnaud
none
