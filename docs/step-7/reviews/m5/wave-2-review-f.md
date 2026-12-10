# Review of task F of wave 2 (decision D91): the hours and minutes of row R22

**Verdict: merge.** The stored form is exactly what D91 (a) to (c) says, on the real run screen and down to the character. The canonical value entry is candidate A, and the hash verifies. Every stored form that D91 (d) calls unreadable is shown as "cannot be read", never as a duration. Nothing else a run stores or judges changed. Nothing qualifies as "Must be corrected". There are seven "Should" points. Four of them are test gaps: 4 of my 8 planted faults pass every test.

## 1. What I reviewed
- Commit `119081e4445f1fca5fafb30cf3e9458fc0421f39`, branch `worktree-wf_cb0ab63d-cbe-1`, cut from main at `5b86f82`.
- Detached checkout `/home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_cb0ab63d-cbe-2`:
  - `git rev-parse --show-toplevel` gives that path.
  - `git rev-parse HEAD` gives `119081e…`.
- I read the whole diff: 29 files, +2139/−17.
- I read the code around it: `_saveValue`, `_entryOf`, the worksheet column slots, `valuePresent`, the write queue, `RunNumberField`, and the hash form in `run_hash.dart`.
- I also read D91, the map `docs/step-7/reviews/m5/wave-2-map-f.md`, the brief (constant F) and the implementer's report.

## 2. Checks

| Check | Result |
|---|---|
| `git status --short` before `tools/check.sh` | empty |
| `tools/check.sh` (run once, in my checkout) | **exit 0** |
| `git status --short` after it | empty (no tracked file changed) |
| `python3 -I tools/gate.py M5` (read only) | "M5: 27 requirements, 1 not proven" (CHK-32, not this task); CHK-07 now lists `test/ui/run/run_duration_field_test.dart` |
| Device part of the gate | **not run**: I start no device (see "For the device tester") |

Last lines of `tools/check.sh`:
- "06:24 +7446 ~1: All tests passed!"
- "test report: 242 suites, 1 skipped test(s), 1 allowed"
- "coverage: 18659 of 19208 lines = 97.14% (minimum 85%), 188 files under lib/, 8 excluded"
- integration tests on the Linux target: "02:54 +10: All tests passed!", then "PASS"

My probes ran in one copy of the project in my scratch folder, which I have since deleted. Logs are kept in `/tmp/claude-1000/s/999080772659/scratchpad/rv-wave2-f/`.

## 3. My lens, point by point

### (1) The stored form

**Typed on the real run screen** (PROBE 1):
- Setup: the shipped Sidewinder list, seeded on a real database file, run screen opened by its route, 412 x 915 at 100% and at 200%.
- After typing each case I read `number_unscaled, number_scale, text_value` of the `sidewinder.V15` row with sqlite3.
- The results were identical at both text sizes:

| Hours, minutes typed | Columns stored | Sentence of the row |
|---|---|---|
| "1", "30" | (90, 0, NULL) | "…: 1 h 30 min" |
| "2", "" | (120, 0, NULL) | "2 h 0 min" |
| "", "45" | (45, 0, NULL) | "0 h 45 min" |
| "0", "0" | (0, 0, NULL) | "0 h 0 min" |
| "01", "05" | (65, 0, NULL); the fields stay "01" and "05" | "1 h 5 min" |
| "1", "75" | (NULL, NULL, "1:75") | blank; "Optional" and "The minutes go from 0 to 59." shown once unfocused |
| "", "75" | (NULL, NULL, ":75") | blank, same lines |
| "", "" | (NULL, NULL, NULL), the row kept | blank, "Optional" |
| "999", "59" | (59999, 0, NULL) | "999 h 59 min" |
| "000", "00" | (0, 0, NULL) | "0 h 0 min" |

**(c) is cleared as a number is** (PROBE 1b, repository):
- An emptied number field (`sidewinder.V1`) leaves its row as `["sidewinder.R4","sidewinder.V1",null,null,null,null,null,null,null,null]`.
- An emptied V15 leaves `["sidewinder.R22","sidewinder.V15",null,…,null,null,null]`: the same treatment.

**The hash** (PROBE 2): the run is completed with 1 h 30.
- Its canonical value entry is `["sidewinder.R22","sidewinder.V15",null,null,null,null,null,90,0,null]`, exactly candidate A of the map.
- `verifyRunHash` returns null, and the record says `RunHashCheck.matches`.
- With "1:75" (PROBE 2b) the entry is `[…,null,null,"1:75"]`, and that hash verifies too.

**Untouched:**
- `git diff --stat 5b86f82 HEAD -- lib/data/db lib/rules drift_schemas test/data/db assets input_data tools` is empty: no schema, fingerprint, kept file, rule or input data changed.
- The kept files `closed_runs_v1/v2.sqlite` are verified by the migration and open-file tests inside `tools/check.sh`, which passed.

### (2) D91 (d), by hand on a real database (PROBE 3)
Method: I typed 1 h 30, wrote the columns by hand, opened a new run screen, and read what it showed.

**The four forms of the decision, plus five of my own, all show the unreadable case:**
- The decision's forms: scale 1 (15/1); a negative number (−90/0); the text "soon"; a number and a text (90/0/"1:30").
- My forms: 0 at scale 2; 90/0 with an empty text; " 1:75" with a leading space; "1234:75"; "1:075".
- For each one:
  - the view gives `RunEntryUnreadable`;
  - the fields are empty;
  - the sentence keeps its blank;
  - ONE line reads "The value stored here cannot be read by this version of the application." (plus "Optional").
- No duration is ever shown.

**Read only** (PROBE 11, completed run on the fake):
- Unreadable: "Value: The value stored here cannot be read by this version of the application."
- "1:75": "Value: 1:75", then "The minutes go from 0 to 59."
- 0 minutes: "Value: 0 h 0 min"
- Empty: "Value: nothing entered"

**At repository level:** a record whose V15 was written at scale 1 before completion reads as `RunEntryUnreadable`, and its hash matches (the implementer's test, which I re-ran inside the check).

**Two edge forms are not read as unreadable** (Should 1 below):
- "1:30", a text with no number: the fields show "1" and "30", with neither "Optional" nor the minutes line, the sentence blank, and the value judged missing.
- ":": the fields are empty, with no line.

### (3) Nothing else changed
**Repository:** every hunk of `database_runs_repository.dart` is an addition:
- the method `saveHoursAndMinutes`;
- a `case ValueType.hoursAndMinutes` placed before `case _`;
- `_hoursAndMinutesOf`.

`saveNumber`, `saveText`, `saveChoice`, `saveTimer`, `saveStepState` and `_saveValue` are unchanged. The worksheet columns (`_columnSlot`) are untouched; per the format, a duration is never per cell.

**Existing tests:** only three were changed, with no assertion weakened (see point 8).

**Completion** (`lib/rules/completion.dart`, untouched): `valuePresent` gives `Known<ValueType>() => number != null`.
- Shipped Sidewinder: "1:75" gives no blocker (PROBE 2b, implementer test), and a duration completes (PROBE 2). V15 is optional: sheet R22 "Value V15: hours and minutes, none, optional"; Q10 "Optional: R4, R5, R6, R16, R22, R23."
- Invented mandatory value: the new test in `completion_check_test.dart` shows "1:75" stops the completion, 90 does not, and an emptied value stops it again.

### (4) The field
**The read that arrives between the two fields** (PROBE 5, fake repository with the real views, 100% and 200%):
- Steps: hours "1", then the read held; action key to minutes, then "3"; then the held read of 60 minutes released while minutes has the focus and holds "3".
- Result: the fields stay "1" and "3". After "0" they show "1" and "30", and the saves were exactly `60, 63, 90`.
- The action key of the hours field moved the focus to minutes; that of minutes moved it on to the next field.

**Ten fast keystrokes, real database** (PROBE 10): "305", then minutes "99", emptied, then "58". The database ends at (18358, 0, NULL) = 305 h 58 min, and the fields show "305" "58".

**The same keystrokes on the fake** (PROBE 9): the saves are recorded in order: 4, 184, 1804, 18304, 18300, 18309, "305:99", 18300, 18305, 18358.

**A transient:** while writes are in flight, the sentence lags the fields (it showed "30 h 0 min", then "305 h 0 min", then "305 h 58 min"). The sentence is drawn from the view. It catches up once the writes land.

**Kill** (screen popped between two keystrokes, new screen on the same data): "12" in hours and "4" in minutes end as (724, 0, NULL), and the new screen shows "12" and "4".

**When the two lines show:**
- "The minutes go from 0 to 59." shows only once neither field has the focus (PROBE 6: absent while focused, present once unfocused).
- The requirement word ("Optional") shows only while there is no duration.

### (5) The seams
**Additions:** one method in `RunsRepository`, and two entry kinds, `RunEntryHoursAndMinutes` and `RunEntryUnreadable`. The second kind is justified in the report, and the brief allowed it ("or add what is needed and say why"). No existing signature changed.

**Every use of the `RunEntry*` kinds in `lib/` (my own grep):**

| Place | What it does for the new kinds |
|---|---|
| `database_runs_repository.dart` `_entryOf` | `hoursAndMinutes` goes to `_hoursAndMinutesOf` |
| `database_runs_repository.dart` `_columnSlot` | never a duration (per cell) |
| `run_rows.dart` `_placeholderValue` | exhaustive; guarded first by the value type; a duration gives `durationShown`, anything else the blank |
| `run_rows.dart` `RunTextField stored` | `_ => null` |
| `run_rows.dart` `entry is! RunEntryCellAge` | cell age only |
| `run_fields.dart` `_stored`, `_sameEntry`, `entry is RunEntryNumber`, `slot.entry case RunEntryTyping` | used by `RunNumberField` only; the `hoursAndMinutes` type never reaches it, because `_slot` sends that type to `RunDurationField` |
| `run_closing/closing_texts.dart` | reads slots only for their judgements, prints no entry |

No path prints a bare number of minutes.

**The fake:** it validates exactly as the real method does (negative, number with text, a text not of the form), then records the call. Like every save of the fake, it does not change the view it holds.

### (6) The record and the history
**A run completed with a duration:**
- `history_real_test` checks the record: "…: 1 h 30 min", "Value: 1 h 30 min", no field, hash matches.
- The picture `wave2-f-r22-record.png` shows the same.

**A run completed with V15 never typed** (PROBE 7, the state of every run already on Arnaud's phone):
- The V15 row is absent, `verifyRunHash` returns null, the record says matches, and the entry is `RunEntryEmpty`.
- The stored data and hash are unchanged.
- The read-only row now shows "Value: nothing entered". Before this task it showed the label and "This value cannot be entered in this version of the application: the free notes can hold it." This is a change of display only.

### (7) The texts
- The new sentences are units, "hours" and "minutes", the duration, "The minutes go from 0 to 59." and "The value stored here cannot be read by this version of the application." None says anything about surface intervals, diving, or what a duration should be.
- The diacritics are present in each language: fr "à", "enregistrée", "l'application"; es "versión", "aplicación"; pl "mają", "odczytać".
- Plural forms a screen reader hears:
  - en and es use `=1` and `other`;
  - fr uses `one` and `other` (CLDR "one" covers 0 and 1: "0 heure", grammatical);
  - de uses `=1` and `other`;
  - pl uses `=1`, `few`, `many` and `other` ("1 godzina", "2 godziny", "5 godzin", "21 godzin").
- The descriptions say "Draft, not validated by Arnaud".

### (8) Task E's files and existing tests
**Task E:** none of its files are touched (`lib/ui/reminder_lists/**`, `unit_screen.dart`, `completed_screen.dart`, `lib/navigation/**`, `all_cases.dart`).

**Every removed line of an existing test:**
- `runs_repository_seams_test.dart`: the expected list of kinds is extended with the two new kinds, which the exhaustive switch requires.
- `run_fields_test.dart`: the "cannot be entered" test moved from hours and minutes to an invented choice step (`fixture.R94`), and now also asserts that R22 draws a `RunDurationField`. The reason is the intended change of behaviour.
- `run_fixtures.dart`: the R22 slot now takes its entry from the fixture maps; the default is unchanged.

**Changed but not weakened:** `history_real_test.dart` only adds lines, but its shared setup now saves V15 = 90 for every test of that file. No assertion was weakened. As a result, no test there covers an old record with V15 empty (see Should 6).

### (9) Eight faults of my own, each planted alone
The tests run each time were the repository duration, field, history_real, run_fields, completion_check and seams tests.

| Fault | Result |
|---|---|
| F1: a number AND a text read as a duration | caught: "…stored by hand as a number with a text reads as 'cannot be read'" |
| F2: 60 minutes read as a duration (`>` for `>=`) | caught: "what the two fields give…" |
| F3: the text of (b) printed in the sentence | caught: "D91 (b): '1' and '75' is saved as the text…" |
| F4: an unreadable value shown read only as "nothing entered" | **none fails** |
| F5: no unreadable line in a run in progress | **none fails** |
| F6: hours and minutes swapped in what a screen reader hears | **none fails** (the test uses 1 h 1 min, which is symmetric) |
| F7: the stale-read guard (`_superseded`) removed | **none fails** |
| F8: a duration stored at scale 1 | caught: 4+ repository tests fail |

### The pictures (I looked at each one)
- `wave2-f-r22-empty.png`:
  - "14. Note surface interval before this dive: ____ / Not answered (optional step)";
  - the label "Value"; two boxes on one line, "h" and "min" inside at the right; "Optional";
  - R15 and R16 below. Nothing is cut.
- `wave2-f-r22-filled.png`: the sentence ends "1 h 30 min", the boxes show "1" and "30", and "Optional" is gone.
- `wave2-f-r22-not-a-duration.png`: the boxes show "1" and "75"; the sentence shows "____"; "Optional" is shown, then a (?) icon with "The minutes go from 0 to 59."
- `wave2-f-r22-200.png`: German at 200%:
  - the title wraps;
  - "Wert", then the box "1 Std." stacked above the box "75 min";
  - "Optional", then "Die Minuten gehen von 0 bis 59." on two lines, cleanly. Nothing overflows.
- `wave2-f-r22-record.png`:
  - "14. Note surface interval before this dive: 1 h 30 min / Skipped / not applicable (optional step) / Value: 1 h 30 min", with no field;
  - R15 shows "Value: nothing entered";
  - R16 shows "Value: 3 kg".

## Must be corrected before the merge
None.

## Should be corrected (later)
1. **D91 (d) for a text of the form of (b) whose minutes are below 60** (`lib/ui/run/run_duration_field.dart` L253 and L262):
   - `notADurationYet` and the requirement word are computed from the fields, not from what is stored. A stored text "1:30" with no number therefore shows the fields "1" and "30", with no "not a duration yet" line and no "Optional", while the run judges the value missing and the sentence shows the blank (PROBE 3).
   - D91 (d) asks for "the two fields as typed, and the line that says it is not a duration yet".
   - This is reachable only by a hand edit, since the field never writes such a text.
   - Correction: show the line, and the requirement word, whenever the stored entry is a `RunEntryTyping`, or read a form-(b) text whose minutes are below 60 as unreadable.
2. **The save accepts texts that D91 (b) never produces** (`database_runs_repository.dart` L426 and the fake). PROBE 8: `saveHoursAndMinutes(typedText:)` stores "1:30", ":", "1:" and "000:5" as `Saved`. Correction: refuse with an `ArgumentError` any text whose minutes are not two digits worth 60 or more, as the contract says ("while it is not a duration yet").
3. **No screen test for the unreadable line.** Faults F4 and F5 pass every test. Correction: add a widget test that the line shows once in a run in progress (fields empty) and in place of the value read only.
4. **No test of the order of hours and minutes in what a screen reader hears.** F6 passes because the test uses 1 h 1 min. Correction: test, for example, `runDurationSpoken(2, 5)` and the semantics of a closed run holding 125 minutes.
5. **No test of the stale-read guard.** F7 passes. Correction: a test where an older read (60) arrives after the screen has shown 90 while unfocused.
   - PROBE 5 shows what the guard is against: without it the fields would show "1" "0" while the run holds 90.
   - With FIFO reads on one connection this ordering should not happen. `RunNumberField` has the same guard.
6. **No test of a Sidewinder record with V15 never typed.** This is the state of every record already on the phone. It is now shown as "Value: nothing entered" instead of the old note (PROBE 7 and 11 verify it by hand). Correction: one history test without the shared V15 = 90.
7. **Values present for the completion versus unreadable for the screen.** `valuePresent` (lib/rules, not this task's to change) counts a number at scale 1, a negative number, or a number with a text as present, while the screen calls them unreadable. The app never writes these forms (the implementer says so too). It is for a later rules task.

Notes for the main session:
- `docs/step-7/database.md` and the brief cite REQUIREMENTS.md "line 169" for "every time a field is changed…"; the sentence is on line 167. The tests quote L167.
- At the merge with task E, the `.arb` files conflict textually. Any exhaustive `switch` on `RunEntry` that task E adds must handle the two new kinds, or it will not compile.

## Requirements without a test, and gaps of the trace
- M5: CHK-32 is the one requirement not proven (not this task).
- CHK-07 is now proven also for the two fields.
- FIELD-01 is named by the new tests but belongs to no milestone in the coverage table.
- In section 4 of the requirements trace, only G12 (the end of timers) mentions a duration. It does not concern this task.

## What I did not review
- Anything on a device (see below).
- The other 37 pictures the implementer made but did not commit.
- The wording quality of the de, es and pl texts beyond their marks and plural forms (they are drafts marked for independent review).

## For the device tester
On the Pixel 8a (Android 16), at 100% and 200%, with the package installed over the current one, which holds a closed Sidewinder run and a run in progress:
1. **Old record:** open it. Step 14 shows "Value: nothing entered" (no longer the "cannot be entered" note), and the fingerprint check says it matches.
2. **Run in progress, step 14:**
   - The two boxes use the numeric keyboard.
   - The keyboard's action key moves the cursor from h to min.
   - Type 1 and 30: the sentence reads "1 h 30 min".
3. **Kill between two keystrokes:** type 1, 2, the action key, then 4, and kill the app from the recents screen. On reopening, the boxes show 12 and 4.
4. **Closing the keyboard with Back:** with 75 in min, close the keyboard with the Back gesture. Flutter usually keeps the focus, so check whether "The minutes go from 0 to 59." appears. It should appear only once neither box has the cursor, for example after tapping elsewhere.
5. **TalkBack:** "Step 14, Value, hours, Optional"; and, in a record, "1 hour 30 minutes", in that order.
6. **Fast typing:** while typing fast, the sentence may lag the boxes by a moment, then match them.
7. **200% text:** the boxes stack and no text is cut.

## Questions for Arnaud
none
