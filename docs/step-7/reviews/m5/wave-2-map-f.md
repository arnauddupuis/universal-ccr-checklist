# Map of task F: the hours and minutes of row R22, and the setting of the delay of the offer to redo the positive check

I changed no file. The only commands I ran were read-only, including `python3 -I tools/gate.py M5`. Line numbers are for the tree at `db205c8`.

**The short answer.** Store the duration as a **whole number of minutes, scale 0, in `answer_values.number_unscaled` / `number_scale`**. `text_value` holds only a duration that is not complete yet, as typed. This is candidate A below.
- It needs no schema change, no change to the format, and no change to the canonical form of the hash.
- The rules already treat a present value of this type as "a number" (`completion.dart` L234-236).
- It is the convention already used for depth: a canonical unit, no unit stored (D61 (c)).
- Today no run holds a value of V15, so nothing already stored has to be read again.

The delay setting is a setting of the phone, by decision D41 (e): a new key in `shared_preferences`. It is never stored in the run.

---

## How a run stores a value today

**The schema** (`lib/data/db/schema.drift`, version 2, closed):
- Every table is STRICT and no column is REAL (L6-9): "a typed value is an exact decimal kept as a scaled integer and its scale".
- Dates are `YYYY-MM-DD` texts, a time of day is `HH:MM`, an instant is whole milliseconds since 1970 UTC.
- A closed run cannot be changed: the triggers at L799-907 refuse it, with messages starting "closed run is immutable".

| What the screen saves | Repository method (`runs_repository.dart`) | Implementation (`database_runs_repository.dart`) | Table and columns | Type and unit | What is refused |
|---|---|---|---|---|---|
| A number (number, the two millivolt types, battery) | `saveNumber(runId, target, {number, typedText, typedIn})` L182-198 | L357-389, then `_saveValue` L435-454, then the layer's `saveValue` (`drift_local_database.dart` L993-1051) | `answer_values.number_unscaled` INTEGER (L336), `number_scale` INTEGER ≥ 0 (L337), CHECK both null or both set (L339). `text_value` TEXT (L338) holds a number that is "not a number yet", exactly as typed, with no number (D61 (b): "A number being typed that is not yet a number is stored as its text with no number, and judged as missing") | A scaled integer and its scale (1.50 and 1.5 differ: database.md L240). A depth is stored in metres, a weight in kilograms (D61 (c); repository L52-68 and L374-386). A number typed while Metric/Imperial is not chosen is stored as text (L378-383) | A number and a text together throw (L365-371). A number that does not fit 64 bits throws `ArgumentError` "does not fit the database" (`_scaled`, layer L3082-3087), which becomes `SaveRefusedNotStorable` (L468) |
| A text value | `saveText` L200-201 | L391-401: empty is stored as null | `answer_values.text_value` | A text | Half of a character, or a leading U+FEFF: `ArgumentError`, then `SaveRefusedNotStorable` (database.md L187) |
| A choice | `saveChoice` L203-209 | L403-408 | `text_value` = the option identifier | A text | As for a text. No field draws it today (`run_rows.dart` L1037-1052) |
| A date value | **none** | `_entryOf` reads `ValueType.date` as text (L1586-1587) | `text_value` | A text | No field draws it today (L1037-1052) |
| The date and time of the run | `saveDateTime(runId, date, time?)` L161-170 | L319-340: refused with `RefusedCellsAtDate` when a value would move to another cell | `runs.run_date` (L264-268) and `runs.run_time` (L269-274) | `YYYY-MM-DD`, and `HH:MM` below `24:00` | The CHECK refuses a date or time that does not exist |
| Run texts (diver, location, buddy, notes) | `saveRunText` L156-159 | L307-317 | `runs.diver_name`, `location`, `buddy` (non-empty or NULL), `notes` (L275-279) | A text | As for a text |
| The state of a step | `saveStepState` L172-180 | L342-355 | `answers.state` (L314): `not_answered`, `passed`, `failed`, `skipped` | A word | The CHECK |
| The time held of a timer | `saveTimer(runId, stepKey, {startedAt, held})` L211-225 | L410-429: a negative `held` throws (L417-419) | `answers.timer_started_at` INTEGER, `answers.held_ms` INTEGER ≥ 0 (L315-316) | Milliseconds | The CHECK refuses negative |

**One value per subject.** There is one value per (answer, value key, cell, battery): the unique index `answer_values_one_per_subject` (L348-349). So one value cannot be split over two rows (hours, minutes) without a fake subject. I reject that.

**Which columns can hold a duration without a schema change:**
- `number_unscaled` + `number_scale` as whole minutes, scale 0. This is exact and is a plain decimal integer. Decision D1 ("typed values are exact decimals stored as scaled integers") is kept. Decision D21 ("up to two decimals ... stored exactly as typed") concerns a typed number with decimals; minutes have none.
- `text_value` holding a text form (`1:30`, `PT1H30M`). Exact, but it is a text that every reader must parse.
- Hours as a decimal in `number_*` is **not exact**: 1 h 20 is 1.333… h. That breaks D1 ("Exact decimals"), so it is rejected.
- Seconds or milliseconds in `number_*` would be exact too. They are finer than anything the diver types.

---

## The hash

**Code and document:** `lib/data/db/run_hash.dart` (`HashedValue` L118-160) and `docs/step-7/database.md`, "The hash of a closed run" (L181-275).
- The bytes are `["universal-ccr-checklist closed run",1,[run],[answers],[values],[warnings]]` (L197).
- Each value is the list (`value.answer` = the step key, `valueKey`, `cellId`, `cellPosition`, `cellTypeKey`, `cellTechnology`, `batteryName`, `numberUnscaled`, `numberScale`, `text`) (L232-241).
- It is read "word for word as stored" from the columns by `_hashedRun` (L195).
- L195 also says: "a change of the form is a version 2 beside it, and version 1 is never changed".

What the value list of V15 would be for the **invented example 1 h 30**. The step key `sidewinder.R22` and the value key `sidewinder.V15` follow the id scheme of `assets/checklists/sidewinder.json` (`sidewinder.R37`; format-growth-1/map.md L141 `"id": "sidewinder.V15"`).

| Candidate | `[values]` entry |
|---|---|
| A: minutes in the number | `["sidewinder.R22","sidewinder.V15",null,null,null,null,null,90,0,null]` |
| A': milliseconds in the number | `[...,null,5400000,0,null]` |
| B: text `H:MM` | `[...,null,null,null,"1:30"]` |
| C: text ISO 8601 | `[...,null,null,null,"PT1H30M"]` |
| A half-typed `1` h / `75` min (A, A', B, C alike) | `[...,null,null,null,"1:75"]` |

**Is version 1 of the canonical form touched?**
- No, for A, A', B and C. They use columns that are already in the form.
- Only a new column (schema version 3) would need a field the form does not have, and so a form version 2. That is candidate G.

**Does an older application still verify a run closed with such a value?**
- Yes, for every candidate. Verification reads columns, not meanings (`verifyRunHash`, L191).
- But an older build (the trip packages) would **show** it wrongly:
  - Its `_entryOf` (L1593-1604) turns a number of a `hoursAndMinutes` value into `RunEntryNumber`, and its placeholder code (`run_rows.dart` L186-198) writes it bare. The record sentence would read "Note surface interval before this dive: 90", and the field would say `runCannotBeTyped` (L1037-1052).
  - Under B it would read "…: 1:30", but `RunEntryTyping` with the line "not a number yet" (`run_fields.dart` L465-466).
- An older build only meets such a file on a downgrade, or through an import of milestone M11, which is not built yet. Whether Android lets an older package be installed over a newer one without wiping data: **not verified**.

**Does a newer application verify a run closed today?**
- Yes, with no change.
- No run closed today can hold a V15 value. The trip build has no field for it (D61 (k); `run_rows.dart` L1037-1052), and nothing else calls a save for it. I verified this by reading the code, not a phone's database.

---

## The format and the rules

**The format.**
- `format_model.dart` L214-216: "A duration typed in hours and minutes, with no unit of its own (decision D47). Not a number judged by limits." Its `isNumeric` is false (L228-233).
- The decoder:
  - L1114: `ValueType.hoursAndMinutes => u == null` (a unit is refused, `typeUnit`).
  - L1131-1136: never per cell (`neverPerCell`).
  - `maxDecimals` and limits with a number are refused for non-numeric types (format-growth-1/map.md L140).
- `checklist-format.md`:
  - L371: "`hoursAndMinutes`: `null`" (unit).
  - L379: limits "only `none` or undecided".
  - L218: a limit with a number on it is refused.
  - L391: "a duration typed in hours and minutes, with no unit (`"unit": null`), never per cell, no `maxDecimals`, no limit with a number. **How it is typed and stored is milestone M5's.**"
- `docs/content/FORMAT.md`:
  - L554: "`hours and minutes` is a duration typed as hours and minutes ... (Arnaud's answer Q19 (a) of the Sidewinder sheet: "duration in hours and minutes"; decision D47 (5))".
  - L615 and check 29 (L954): "A limit with a number on a value of type ... `hours and minutes` ... is refused".
- So **no limit can exist on it today**. Allowing one later is format growth (D31 allows growth only). With minutes stored as a number, a future limit in `min` or `h` compares exactly. With a text, the rules would first have to parse it.

**The rules today.**
- `judge_run.dart` L1095-1109: `_notComparedType` makes a rule between two answers "not judged, `unitsDiffer`" when either one is `hoursAndMinutes` (D50 (b); rules.md R9.32 and R9.36).
- `_judgeTyped` (L459-470) returns at once when the number is null. With a number it judges the value's limits (none) and the levels of a quantity, but `quantityOfValue(hoursAndMinutes)` is null (`test/rules/value_types_d47_test.dart` L18). So a stored number of minutes raises nothing.

**The completion.**
- `completion.dart` L230-254, `valuePresent`: "A number, the two millivolt types, a battery **and a duration in hours and minutes: a number**. A number half typed is stored as its text with no number, and is missing (decision D61 (b))". `Known<ValueType>() => number != null` (L251).
- `test/completion/completion_check_test.dart` L1345-1372 already asserts this for `hoursAndMinutes`.
- rules.md L1531 (10.6): "What counts as present for ... a duration in hours and minutes (a number) is a proposal to milestone M5, which stores them."
- For R22 itself:
  - V15 is optional: `required: false` (sheet L561 "Value V15: hours and minutes, none, optional"; Q10 at L1107: "Optional: R4, R5, R6, R16, R22, R23"). So `_value` (L466-481) gives `_Need.none` and V15 never blocks a completion.
  - The step is optional: "Step: optional", origin ANSWER Q44 (L557-558); Q44: "Yes" (L1365-1368). An unticked R22 is recorded as skipped at completion (L417-418), whatever is typed, exactly as for R23.
- Under candidate A, completion and judgement need **no change**. Under B or C, `valuePresent` must change for this type, along with its test and rules.md L1410 and L1531.

**Other sheets.**
- `grep` over `docs/content/` finds `hours and minutes` only on `sidewinder.md` (R22/V15) and in FORMAT.md.
- The Sidewinder absorbent time is a decimal **number in `h`**, not hours and minutes: "Value V12: number, h, optional" (L479).
- REQUIREMENTS.md L94 ("Scrubber time: in scope as an optional field") and L214 ("the minutes are the time already used", O2ptima) belong to sheets not written yet.
- `input_data/` holds PDFs and images. They are not searchable with grep, so whether another template prints a duration in hours and minutes is **not verified**. Whole minutes would hold any later duration in hours and minutes, including more than 24 h.

---

## The record

- The record screen draws the rows of the run screen in read-only mode. `lib/ui/history/record_screen.dart` imports `../run/run_rows.dart` and `../run/run_fields.dart` (L24-26) and builds a `RunRowsContext` (L184).
- So **one widget, with its `readOnly` branch, serves the run, the closed run and the record**. Like `RunNumberField` at L428-469, that branch shows "label: value", or `runNoValue` when empty, plus "not a number yet" for a half-typed entry.
- The sentence of the row shows the value through `_placeholderValue` (`run_rows.dart` L180-211). Today a number would print bare ("…: 90"). It needs a case for the new entry type.
- The history list (`history_screen.dart`) shows no value: nothing to do there.

**What the plan foresees:**
- M10 (plan L127): "Values per cell over time, time since a cell was changed, battery values over time". Nothing about the surface interval.
- M11 (plan L128): "Export of the whole database; import that replaces everything ... compares every run with its hash".
- Candidate A stays a plain integer that any SQLite query can sort or sum. It is typed by its frozen definition, exactly as a depth in metres is today.
- B and C need text parsing in any later statistic or export. None of them makes M11's hash check harder: the hash is computed over the columns as stored.
- `battery_values` (schema L400-409) filters on `battery_name`, so a duration never enters it.

---

## The screen

**How typed values are entered today** (`lib/ui/run/run_fields.dart`):
- `RunNumberField` (doc L176-201):
  - saves at every change through the queue of the screen (D34);
  - a text that is not a number is kept as typed and saved with no number;
  - "not a number yet" appears once the field loses the focus (uiux R3.18, L501: "A range check runs when the field loses focus ... not at each keystroke");
  - a read never overwrites what is being typed (L319-343);
  - the label is drawn inside the field and the unit beside it (uiux R3.16, L499: "The unit is shown beside the field ... and is also part of the field's accessibility label");
  - the minimum height is the target of the run screen (L139-171);
  - the screen reader name is `[spokenName, unit, requirement]` (L506);
  - the requirement words come from `requirementText` (L94-112; uiux R3.7, L490: "A mandatory value is marked as such before the diver touches it ... An optional value is marked "optional"");
  - judgements are shown only after focus loss.
- The engineering bound on digits is `runFieldIntegerDigits = 9`. Its doc says "an engineering bound of the field (decision D5), not a value of the domain" (L19-24).
- `RunTextField` (L554 onward) works the same for a text.
- `lib/widgets/time_field/time_field.dart` is a **time of day**: `HH:MM` on 24 hours (L9-24), two digits each (`clock_time.dart` L44), below 24:00, with the `datetime` keyboard (L159). It cannot hold a surface interval of 24 h or more. Q19 sets no upper end, and "Limit V15: none" (sheet L565). So it does not fit.

**Touch and keyboard rules that apply:**
- uiux R1.2 (L190): "The controls a diver touches with wet hands (... a number field ...) are at least 64 dp".
- R1.1 (L188): 48 × 48 dp everywhere.
- R1.7 (L201): every touch answers at once.
- R3.11 (L494): "a whole-number field asks for the plain numeric keyboard".
- R3.17 (L500): "Measured values are typed. There is no stepper-only entry".
- R3.19 (L502): "The typed value is kept as typed".
- REQUIREMENTS.md L169: "every time a field is changed, we need to save the current state".

**My recommendation, presentation only (D20, the main session decides):** two whole-number fields side by side on one line, `[ h ] [ min ]`.
- Each is at least the run target height, uses the plain numeric keyboard (`TextInputType.number`) with a digits-only formatter, and has its unit beside it.
- "next" moves from hours to minutes (`focusNextField`, as at L522).
- The hours field takes at most a few digits, as an engineering bound like D5, not a domain value. Minutes take two digits.

Why two fields rather than one `H:MM` field:
- No separator key is needed. Whether `:` is on the numeric keypad in the five languages is **not verified**.
- There is no ambiguity between `1.30`, `1,30` and `1h30` across en, fr, es, de and pl.
- A screen reader names each field alone ("…, hours, Optional" and "…, minutes").
- It mirrors his words "hours and minutes".

How the two fields save and read:
- **Both empty** clears the value.
- **One empty, the other a whole number:** the empty one counts as 0, and the value is saved as whole minutes.
- **Minutes from 60 to 99** are not a duration yet. They are saved as the text `"<hours typed>:<minutes typed>"` with no number: judged missing, and the line "not a duration yet: minutes go from 0 to 59" appears after focus loss.
  - This state **must** be saved. Otherwise a kill restores the last valid value (for example 1 h 7 on the way to 1 h 75), which the diver never meant.
  - This text is a stored form too. Once a run closes with it, it stays in that run's hash for ever, exactly as `"9,"` does for numbers today. Write it down in database.md.
- **The sentence of the row** shows "1 h 30 min" through a new localised text with two placeholders.
- **The screen reader** hears words ("1 hour 30 minutes"), through ICU plural forms. Polish needs its few/many forms; ICU in the `.arb` handles them.
- **Five languages:** new `.arb` keys in en, fr, es, de, pl:
  - the two unit labels (or reuse `timerMinutes` "{number} min", `app_en.arb` L1805);
  - the shown duration and its spoken form;
  - "not a duration yet".
  - The description of `runCannotBeTyped` (L2973-2976) must drop "a duration in hours and minutes". The key stays: choice and date still use it.
  - Every new text is a draft (D40 (o)).

---

## The candidates and a recommendation

**Seam shape common to A, A', B and C** (additive: no existing signature changes):

In `runs_repository.dart`, after `saveChoice`:
```dart
/// Saves a duration in hours and minutes (a value of type hoursAndMinutes):
/// [minutes], its whole number of minutes, with [typedText] null; or
/// [typedText], as left, with [minutes] null, while it is not a duration yet
/// (judged as missing, decision D61 (b)); both null to clear it. A negative
/// [minutes] is a programming error and throws.
Future<SaveOutcome> saveHoursAndMinutes(
  int runId,
  RunValueTarget target, {
  required int? minutes,
  required String? typedText,
});
```

In `run_view.dart`, a new subclass of the sealed `RunEntry`:
```dart
/// A duration in hours and minutes, complete: [minutes], its whole number of minutes.
final class RunEntryHoursAndMinutes extends RunEntry {
  const RunEntryHoursAndMinutes(this.minutes);
  final int minutes;
  @override
  List<Object?> get props => [minutes];
}
```

Why a new entry type rather than reusing `RunEntryNumber`:
- The compiler then flags every exhaustive switch on `RunEntry`. In `lib/` there is one: `_placeholderValue`, `run_rows.dart` L185-210. The `_` default branches (`run_fields.dart` L313-317, L1021-1024) do not.
- No place can silently print "90".
- Half-typed text keeps using `RunEntryTyping`.

Both implementers of the interface must add the method: `DatabaseRunsRepository` (L93) and `test/support/fake_runs_repository.dart` (L69, plus its `FakeRunWrite` enum, L46-53).

| | A (**recommended**): whole minutes in the number column, scale 0 | A': milliseconds (or seconds) in the number column | B: text `H:MM` in `text_value` | C: text ISO 8601 in `text_value` | D: decimal hours in the number column | F: minutes AND text | G: a new column (schema 3) |
|---|---|---|---|---|---|---|---|
| Stores for 1 h 30 | `number_unscaled=90, number_scale=0, text_value=NULL` | `5400000, 0, NULL` | `NULL, NULL, '1:30'` | `NULL, NULL, 'PT1H30M'` | `15, 1` (1.5): 1 h 20 cannot be stored exactly | `90, 0, '1:30'` | `duration_minutes=90` |
| Files touched | `runs_repository.dart`, `run_view.dart`, `database_runs_repository.dart` (method + an `_entryOf` case before L1593), the fake, `run_rows.dart`, `run_fields.dart` (or a new `run_duration_field.dart`), 5 `.arb` files, database.md (the stored form), checklist-format.md L391 (the pointer), rules.md L1531 (proposal confirmed), tests | same as A | as A, plus `completion.dart` `valuePresent` with its test and rules.md L1410 | as B | — | as A | `schema.drift`, migration, kept file v2, `run_hash.dart` form 2, everything |
| Rules or completion change | none | none | yes | yes | — | none, but two truths | yes |
| Cannot be undone | every later version reads `number_unscaled` of a `hoursAndMinutes` value as minutes, for ever: no stored marker says which convention a run used (like D61 (c) for metres) | the same, in ms | every later version parses that exact text for ever | the same, with ISO | — | both columns for ever | a closed schema reopened |
| If the choice proves wrong | a later wish for seconds would need a new type; for a surface interval no source asks for seconds | nothing: it holds seconds already, but invites values no field produces and reads oddly in SQL | an old app shows `1:30` (readable); a new reader must parse; a future limit compares text | as B, less readable | violates D1 | two truths can disagree inside a hashed record | violates "schema closed at version 2" |

**Recommendation: A.**
1. It matches what the code already commits to:
   - `completion.dart` L234-236 counts a duration as present when it has a number;
   - map-m5.md L165 ("`hoursAndMinutes` stored as total minutes; the text column holds only an incomplete or refused typed text"), L325 ("The record must be stored as minutes from the first day: do not store free text in the meantime") and L455 ("total minutes, scale 0").
2. It keeps D61 (b)'s single meaning of `text_value` for a non-text type: "not a value yet".
3. It is exact under D1 and needs no form version 2, no schema version 3 and no format change (D31).
4. It is consistent with "a depth is stored in metres" (D61 (c)): a canonical unit, typed by the frozen definition.
5. It suits a future limit and the M10/M11 work.

Its one cost is the misleading "…: 90" in a **downgraded** older build, which no supported path produces today.

---

## The tests and the device

**Requirement rows.**
- `docs/step-5/requirements-coverage.md` and `docs/step-7/requirements-reading.md` have no row with "surface interval" or "hours and minutes" (grep: no hit). after-trip-map.md L190 says the same.
- The nearest rows:
  - FIELD-01 (reading L128): "Every field has a label ..., and an answer, which has a type."
  - FIELD-03 (L130): mandatory values.
  - FIELD-15 (L166): free notes.
- `tools/gate.py M5` today reports 27 requirements, 1 not proven (CHK-32).
- Recommendation: name FIELD-01 and "sheet R22, Q19 a" in the new tests.

**Tests that exist for this type:**
- `test/data/format/format_decoder_test.dart` L1104-1108
- `test/rules/value_types_d47_test.dart` L18 and L53. Note: format-growth-1/review-rules.md L80 calls the `hoursAndMinutes` test there "vacuous".
- `test/rules/r09_answer_rules_test.dart` L521 and L631 (R9.32, R9.36)
- `test/rules/shipped_files_run_test.dart` L1344-1348 (V15 on the real file)
- `test/completion/completion_check_test.dart` L1345-1372
- `test/ui/run/run_fixtures.dart` L527-541 (`fixture.R22`)
- `test/ui/run/run_fields_test.dart` L382-389, which **asserts `runCannotBeTyped` for hours and minutes**. It must become a test on a choice or a date fixture.
- `test/ui/run/run_screen_guidelines_test.dart` L78 already walks 'step in hours and minutes': the tap-target and contrast checks then cover the new field.

**Tests to add (candidate A):**
- Repository, on a real database (`runs_repository_test.dart` style):
  - 1 h 30 stores `90/0/NULL`;
  - a half-typed entry stores `NULL/NULL/'1:75'`;
  - clearing stores nothing;
  - a closed run refuses (`RunAlreadyClosed`);
  - the record reads `RunEntryHoursAndMinutes(90)`;
  - `verifyRunHash` matches after completing with V15;
  - a negative value throws.
- Run screen, through the fake:
  - typing h and min saves the right call;
  - minutes 75 gives "not a duration yet" only after focus loss;
  - kill and reopen shows the half-typed text;
  - the sentence placeholder, the read-only/record rendering, and the semantics label.
- `history_real_test.dart`: the record of a completed Sidewinder run shows "1 h 30 min".
- Optionally, `integration_test/save_and_kill_test.dart`.

**What a device tester types and sees:**
1. Sidewinder run, row R22: type `1` in h and `30` in min. The sentence reads "Note surface interval before this dive: 1 h 30 min" (FR: in French). No "Optional" line once filled (D76 (b)).
2. Kill the app and reopen: 1 and 30 are still there.
3. Type `75` in min and leave the field: a neutral line "not a duration yet …". Correct it back.
4. Clear both fields: the blank `____` comes back in the sentence.
5. Complete the run, open it in the history: the record shows 1 h 30 min, the fingerprint check is fine, and no field can be typed.
6. TalkBack: hears "…, hours, Optional" and "…, minutes".
7. At 200% text the two fields wrap without overlap.
8. Installed over the package he has, with his data kept (D86 (e)): his trip runs still open and verify.

---

## The setting of the delay

**Where it lives.**
- D41 (e): "The settings of later milestones that the plan names (what the end of a timer does, M6; **the delay of the offer to redo the positive check, default P27**; forcing full brightness, default P14) **belong to the phone, like the theme: `shared_preferences`**."
- D40 (b): the database holds only "The diver's name, the default unit and Metric or Imperial", so that they travel with an export.
- `settings_store.dart` L15-19 says the same and reserves no key ("a storage name, once shipped, can never change").
- `diver_settings` (schema L178-185) has three columns. Adding a column would be schema version 3 ("Adding a schema version", database.md L360-393). It is not needed.

**What "by default" means.**
- REQUIREMENTS.md L169: "The offer appears after 6 hours by default".
- The plan: P27, "The delay before the offer to redo the positive check (6 hours) is a setting" (plan L251); P29, "count from the last change made in the checklist" (L253).
- The 6 h is general rule GR3 of the cell types file: `docs/content/cell-types.md` L172-177, "Value: 6 h", origins REQ, A12 c, P29. Today it reaches the screen through the run's frozen copy (`PositiveCheckRow.delay`, `redo_offer.dart` L118-130; wave-1b-report-b.md L6-14).
- Recommendation: **an absent key means GR3 of the run's frozen cell types**, so nothing changes for him until he sets it. A key that is present replaces GR3 for every run in progress, read when the screen opens and when the app comes back to the front.
- This is not a frozen copy and not part of the hash. The offer "changes nothing" (`redo_offer.dart` L20-23) and is never recorded, so decision D40 (h), "a run keeps the levels it started with", does not apply.
- The box sentence then shows the delay actually used. Today the "Not now" choice holds until the screen is opened again.

**Code.**
- `lib/rules/redo_offer.dart`:
  - `RedoDelay._` is private (L55). Add a public `RedoDelay? redoDelayOfHours(int hours)` built like `_delayOf`: whole, above zero, `Duration(hours:)`, no literal, so the lint `tools/lint/no_numeric_literals.py` is kept.
  - Give `redoOfferAt` (L188-203) an optional `RedoDelay? setting` that, when given, replaces each check's file delay. This includes a GR3 that is absent or undecided: the diver's own value is not a guess.
- `lib/data/settings/settings_store.dart`: a new `SettingKey`, for example `redoOfferDelayHours('run.redoOfferDelayHours')`, an int.
  - I recommend whole hours, to match GR3's unit and L169's "6 hours". Engineering choice.
- `settings_repository.dart`: read and write methods. A failed read, a wrong type or a value ≤ 0 reads as absent (the file's delay) with a warning in the log. Never throwing, per its class doc.
- `lib/ui/run/run_screen.dart`: read the setting before `_offerOn` (L313-323), at opening and on resume.
  - It arrives through a new **optional** `RunScreen` constructor parameter: a small interface like `RunPlaces` (`run_places.dart`), defaulting to "no setting" so the ~20 test files that build `RunScreen` (for example `run_screen_test.dart`, `redo_offer_test.dart`) compile unchanged.
  - Production wires it in `lib/navigation/routes/run_routes.dart` L36-52, next to `SettingsRunPlaces(context.read<SettingsRepository>())`: **one line in a route file**. E's brief lists only a new `reminder_list_routes.dart`, one line of `app_navigation.dart` and the route arguments (`tools/workflows/after-trip-wave-2-e.js` L44). So `run_routes.dart` does not collide with E's files. The main session should still confirm, or apply that line when E is on `main`.
- `redo_offer_box.dart`: unchanged, as long as the setting builds a `RedoDelay` in hours (`delayWords`, L54-70).

**The settings screen row** (`lib/ui/settings/settings_screen.dart`, `settings_view_model.dart`).
- Presentation, my recommendation: a section "Offer to redo the positive check" with two radio choices:
  - "The delay of the checklist" (default; key absent);
  - "After … h", with a whole-number field of at least 48 dp (R1.1).
- No number is written in the text. The screens cannot read GR3 today, because `DiverData` gives no cell types (`application_data.dart` L84-101).

**Bounds.**
- Whole hours of at least 1 is engineering:
  - the rule already refuses zero and decimals (`redo_offer.dart` L98-100), so a 0 would silently give no offer;
  - the hours unit follows GR3.
- The **largest delay, and whether a diver may turn the offer off**, decide whether a safety prompt can be removed. That is a diving question (below).
- Until he answers, a two-digit field (1 to 99 h) is an engineering bound of the field, like D5, explicitly not a domain value, with no "off".

**Tests.**
- `test/rules/redo_offer_test.dart`: the setting replaces GR3; it applies when GR3 is undecided; the rule refuses 0.
- `test/data/settings/settings_repository_test.dart` and `settings_store_test.dart`: the new key, absent, wrong type, failure.
- `test/ui/settings/settings_screen_test.dart` and `settings_view_model_test.dart`.
- `test/ui/run/redo_offer_test.dart`: with a setting of 2 h, the box comes at 2 h and says 2 h; with none, the file's delay. Name CHK-29 ("after 6 hours by default"), whose test already exists at L328-336.
- A screen case in `test/ui/screen_cases/settings_cases.dart`.

**Device.**
1. Set 1 h; open a run in progress; set the device clock one hour forward; reopen. The box says 1 h.
2. Set back to "the delay of the checklist": the box says 6 h, also at the 6 h mark.

---

## A proposed cut

**One worktree, two implementers one after the other** (as D47 (16) did), then one reviewer. Then a device-tester, with the package installed over his (D86 (e)).

**F1, the hours and minutes (medium).**
- `lib/data/repositories/runs_repository.dart`, `run_view.dart`, `database_runs_repository.dart`
- `test/support/fake_runs_repository.dart`
- `lib/ui/run/run_rows.dart` (the `_slot` case L1037-1052 and `_placeholderValue` L180-211)
- `lib/ui/run/run_fields.dart`, or a new `lib/ui/run/run_duration_field.dart`. Fix the doc of `RunJudgements` at L32, round-k9-review.md L107.
- The five `.arb` files, prefix `runDuration…`, and the generated `app_localizations*.dart`
- `docs/step-7/database.md` (the stored form), `checklist-format.md` L391, `rules.md` L1531
- Tests under `test/data/repositories/`, `test/ui/run/`, `test/history/`

**F2, the delay setting (small to medium).**
- `lib/rules/redo_offer.dart`
- `lib/data/settings/settings_store.dart`, `settings_repository.dart`
- `lib/ui/settings/settings_screen.dart`, `settings_view_model.dart`
- `lib/ui/run/run_screen.dart` (one optional parameter and the read)
- One line of `lib/navigation/routes/run_routes.dart` (to confirm, above)
- The five `.arb` files, prefix `settingsRedo…`
- Tests under `test/rules/`, `test/data/settings/`, `test/ui/settings/`, `test/ui/run/redo_offer_test.dart`

**Collisions.**
- F1 and F2 share only the `.arb` files and their generated Dart files. That is why I propose one after the other in one worktree.
- With E: E adds `reminderList…` keys to the same five `.arb` files, so a textual merge conflict there is likely and easy to resolve by regenerating.
- F touches none of `lib/ui/reminder_lists/**`, `lib/ui/units/unit_screen.dart`, `lib/ui/run_closing/completed_screen.dart`, the catalogue repository, `app_navigation.dart` or the route arguments.

**Order.** The stored form (A or another) is decided by the main session before F1 starts. F1's report says first which signature it added.

---

## Questions for Arnaud

1. **The delay of the offer to redo the positive check, as a setting (plan P27).**
   - REQUIREMENTS.md L169 says "The offer appears after 6 hours by default (or else we might bug the cave divers, who often have a long walk to their dive site)". No file says how far a diver may move it.
   - (a) Is there a largest delay a diver may set?
   - (b) May he turn the offer off altogether?
   - Until he answers, the field takes whole hours from 1 to 99, with no "off". That is an engineering bound of the field, not a diving value.

Nothing else. Hours and minutes (Q19 a), optional (Q10, Q44) and no limit ("Limit V15: none") are answered on the sheet. The rest is engineering or presentation (D20).

### Critical Files for Implementation
- /home/arnaud/Code/universal-ccr-checklist/lib/data/repositories/runs_repository.dart
- /home/arnaud/Code/universal-ccr-checklist/lib/data/repositories/database_runs_repository.dart
- /home/arnaud/Code/universal-ccr-checklist/lib/data/repositories/run_view.dart
- /home/arnaud/Code/universal-ccr-checklist/lib/ui/run/run_rows.dart
- /home/arnaud/Code/universal-ccr-checklist/lib/rules/redo_offer.dart

Also central: `/home/arnaud/Code/universal-ccr-checklist/lib/ui/run/run_fields.dart`, `/home/arnaud/Code/universal-ccr-checklist/lib/ui/run/run_screen.dart`, `/home/arnaud/Code/universal-ccr-checklist/lib/data/settings/settings_store.dart`, `/home/arnaud/Code/universal-ccr-checklist/lib/rules/completion.dart` (L230-254, unchanged under A), `/home/arnaud/Code/universal-ccr-checklist/docs/step-7/database.md` (L181-275, L360-393).
