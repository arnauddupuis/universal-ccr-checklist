## Domain check of task F, wave 2 (decision D91): the hours and minutes of row R22 of the Sidewinder list

Nothing in the task contradicts the sheet, Arnaud's recorded answers or decision D91, so it can be merged. One thing to keep in mind: the Sidewinder sheet is not sealed. Its R22 rows match Arnaud's recorded answers Q19, Q10 and Q44, but no part of this list matches a sheet he has validated.

### 1. What I checked
- **Commit:** `119081e4445f1fca5fafb30cf3e9458fc0421f39` (branch `worktree-wf_cb0ab63d-cbe-1`), compared with its base `5b86f82`. I read everything with `git show` and `git diff` and checked nothing out.
- **The task's files:** 29 files changed. The ones I read are:
  - `lib/data/repositories/{database_runs_repository,run_view,runs_repository}.dart`
  - `lib/ui/run/{run_duration_field,run_fields,run_rows}.dart`
  - the five files `lib/l10n/app_*.arb`
  - `docs/step-7/{database,rules,checklist-format}.md`
  - `test/completion/completion_check_test.dart`
  - the header and the R22 passages of `test/ui/run/run_duration_field_test.dart`
- **Sources:**
  - `/home/arnaud/Code/universal-ccr-checklist/docs/content/sidewinder.md`: R22 (lines 550-569), Q10 (1103-1107), Q19 (1170-1175), Q44 (1363-1368)
  - `/home/arnaud/Code/universal-ccr-checklist/docs/content/FORMAT.md`: lines 545, 551, 554, 615
  - `/home/arnaud/Code/universal-ccr-checklist/docs/step-7/decisions.md`: D91 (line 99), D5 (line 13)
  - `REQUIREMENTS.md`: lines 74, 78, 84-86 and 167
  - `lib/rules/completion.dart` at that commit: lines 243-253 and 468-482
- **Generated file:** `assets/checklists/` is ignored by git (`.gitignore:48`), so the commit does not hold it. I did not regenerate it. I read the copy the implementer left in his worktree, `/home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/wf_cb0ab63d-cbe-1/assets/checklists/sidewinder.json`:
  - The worktree's HEAD is `119081e`.
  - The file says `"sheet": {"state": "draft"}`.
  - The task did not change the sheet (`git diff --stat 5b86f82 119081e -- docs/content` is empty).
- **Count:** 29 items, all checked.
  - the row: 8 (text, kind, step optional, value id, type, unit, required, limit)
  - the screen: 4 (sentence, two fields, "Optional", "Value" label)
  - the judging: 3 (no limit, rules untouched, completion)
  - storage: 5 worked durations, plus the not-yet-a-duration and empty cases
  - texts: 8 keys in 5 languages, plus 1 changed description
  - item 5: 1
  - item 6: 1

**Is the sheet a validated source?** No:
- `docs/content/VALIDATIONS.md` does not exist (`head: cannot open 'docs/content/VALIDATIONS.md'`).
- The sheet carries no seal, and the `Arnaud:` line of R22 (line 569) is empty.
- So by my rules the sheet is a draft, not a validated sheet. What it holds for R22 comes from Arnaud's recorded answers Q19, Q10 and Q44, which I quote below. That is why the matches below are "agrees with the draft sheet and his recorded answers", not "matches (validated sheet)".

### 2. Totals
- **differs:** 0
- **not sourced:** 0 domain values. There is one engineering bound without a domain source (the hours field takes at most 3 digits), listed in the remarks.
- **agrees with the sheet and the recorded answers (sheet not sealed):** the row's items under 1, and items 2 and 5.
- **agrees with decision D91:** the storage under 3.
- **agrees with existing app texts:** the units under 4. These are remarks only; the translations are drafts.

### 3. The six points, one by one

**(1) THE ROW: agrees** (draft sheet plus Arnaud's recorded answers)

What the sheet says (`sidewinder.md`, lines 550-569) and the answers it cites:
- The row: `- Text: "Note surface interval before this dive: {V15}"`, `- Step: optional` (Origin: ANSWER Q44), `- Value V15: hours and minutes, none, optional` (Origin: ANSWER Q19, ANSWER Q10), `- Limit V15: none`.
- Q19 (line 1175): "a) duration in hours and minutes."
- Q10 (line 1107), which makes the value optional: "Optional: R4, R5, R6, R16, R22, R23. The others are mandatory."
- Q44 (line 1368), which makes the step's tick optional. Asked "May the ticks of R22 and R23 also stay empty when the checklist is completed?", he answered "Yes".

What the generated file holds (`lists[0].sections[0].rows[14]`):
- `"id": "sidewinder.R22"`, `"kind": "step"`
- text `"Note surface interval before this dive: {sidewinder.V15}"`
- `"tick": "optional"`
- value `{"id": "sidewinder.V15", "type": "hoursAndMinutes", "unit": null, "required": false, "label": null}`
- no limits key

That is the same text, an optional step, the type hours and minutes, no unit, not required and no limit.

What the run screen shows (from the code and the tests):
- **Where the field is placed:** `run_rows.dart`, `RunValue`, case `ValueType.hoursAndMinutes`, builds a `RunDurationField` and saves through `saveHoursAndMinutes`. The old note "cannot be entered" no longer applies to this type.
- **The sentence:** `_placeholderValue` puts `durationShown(...)`, that is "1 h 30 min", in place of the blank, and the blank otherwise.
- **Test of the sentence:** `run_duration_field_test.dart` runs on the shipped list and a real database. It expects the sentence to contain `'Note surface interval before this dive: ' + runDurationShown('1','30')`, and expects no `runOptional` once a duration is held.
- **The word "Optional":** `requirementText` (`run_fields.dart`, lines 118-133) gives `Known(false)` => `texts.runOptional`, and nothing when `holdsValue`.
- **The step number:** rows 0 to 14 of the generated file hold one note (R50), so R22 is step 14. This agrees with "14." in the implementer's pictures.

**(2) NOTHING IS JUDGED ON IT: agrees**
- **No limit:** the sheet says "Limit V15: none" and the generated row carries no limit.
- **Rules untouched:** `git diff --stat 5b86f82 119081e -- lib/rules lib/data/database lib/data/format assets tools docs/content` gives 0 lines.
- **Completion never stopped by it on the Sidewinder:**
  - `completion.dart`, lines 470-473: `Known<bool>(value: true) => _Need.required, Known<bool>() => _Need.none`, and `if (need.kind == null) return;`. V15 has `required: false`, so it can never block.
  - The tick is `optional`, so by REQUIREMENTS.md line 85 the step may be left unanswered.
- **The added completion test uses an invented required value:** "INVENTED: no shipped list has one; the Sidewinder V15 is optional".

**(3) WHAT IS STORED IS WHAT WAS TYPED: agrees with D91 (a) to (d)**

The code:
- To store: `durationOfFields` (`run_duration_field.dart`) gives `h*60+m` when the minutes are 59 or less, and the text `"$hours:$minutes"` when they are 60 or more. An empty field beside one holding digits counts as 0.
- The save writes `ExactDecimal.fromInt(minutes)`, which is `fromScaledInt(value, 0)` (`lib/core/numbers/exact_decimal.dart`, line 35), so the scale is 0.
- To read back: `_hoursAndMinutesOf` accepts a number only when its scale is 0 and it is not negative. `hours = minutes ~/ 60` and `minutesOfHour = minutes % 60`.
- To show: `runDurationShown('$hours','$minutesOfHour')`.

Five durations I invented, worked by hand:

| Typed (h, min) | Stored: `number_unscaled` / `scale` / `text` | Read back | Fields shown | Text shown (en) |
|---|---|---|---|---|
| 0, 0 | 0 / 0 / NULL | `RunEntryHoursAndMinutes(0)` | "0", "0" | "0 h 0 min" |
| 0, 59 | 59 / 0 / NULL | 59 = 0 x 60 + 59 | "0", "59" | "0 h 59 min" |
| 24, 0 | 1440 / 0 / NULL | 1440 = 24 x 60 + 0 | "24", "0" | "24 h 0 min" |
| 100, 5 | 6005 / 0 / NULL | 6005 = 100 x 60 + 5 | "100", "5" | "100 h 5 min" |
| 2, 17 | 137 / 0 / NULL | 137 = 2 x 60 + 17 | "2", "17" | "2 h 17 min" |

Edge cases:
- **"1" and "75":** not a duration yet. Stored as NULL / NULL / "1:75". It reads back as `RunEntryTyping`, the sentence keeps the blank, and the value is judged missing (D91 (b)).
- **Both fields empty:** all three columns NULL (D91 (c)).
- **"01" and "05":** stored as 65 and shown after a restart as "1" and "5". That is the same duration, as D91 (a) says ("zeros in front change nothing").

Each value I typed comes back unchanged.

**(4) EVERY SENTENCE A DIVER READS: agrees** (remarks only for the languages; all translations are marked drafts)

What the English texts say:
- `runDurationShown` "{hours} h {minutes} min", `runDurationHoursUnit` "h", `runDurationMinutesUnit` "min".
- `runDurationHoursWord` "hours", `runDurationMinutesWord` "minutes", `runDurationSpoken` "1 hour / {n} hours, 1 minute / {n} minutes".
- `runDurationMinutesRange` "The minutes go from 0 to 59."
- `runDurationNotReadable` "The value stored here cannot be read by this version of the application."
- None states anything about a surface interval, about diving, or about what a duration should be. The range sentence states only a property of the unit (60 minutes in an hour), not a domain limit.

The units against texts the app already has (`redoHours`, `timerMinutes`, at the same commit):
- Hours: en, fr and es "h"; de "Std."; pl "godz.". These are the words of each language's `redoHours`.
- Minutes: "min" in all five, the same as each `timerMinutes`.

The four translations (numbers and units only, against the English):
- `runDurationShown` keeps the same two placeholders and the same units in all of them.
- The range line keeps "0" and "59" in de, es, fr and pl.
- The not-readable line adds no number.
- Remark (I can read French but cannot judge the other languages): fr says the same as en. de, es and pl look like plain renderings, but are left to the translation reviewers.
- Remark on the plural forms of `runDurationSpoken`: fr uses `one`, which covers 0 and 1 ("0 heure", "0 minute"). pl has `=1`, `few`, `many` and `other`.

The one other changed text is the English description of `runCannotBeTyped`. It is not read by divers, and its text is unchanged.

**(5) THE OTHER VALUE OF THE KIND ON THE SHEETS: agrees, there is none**
- In `docs/content`, the type "hours and minutes" appears only at `sidewinder.md:561` (V15). The other hits are Q19 and `FORMAT.md`.
- `cell-types.json` and `app-texts.json` hold no `hoursAndMinutes`; `sidewinder.json` holds it once.
- V12 ("Check that absorbent has been used for {V12} hours") is of type `number` with unit `h`, a different type.
- Does the code assume there is only one? No:
  - The code works per type and per slot: the case `ValueType.hoursAndMinutes` in `RunValue` and `_placeholderValue`, keyed by value.
  - The fixed widget keys `runDurationHours` and `runDurationMinutes` would repeat across two rows. Flutter only requires keys to be unique among siblings, so the screen would still work, but `find.byKey` in tests would no longer find a single field.
  - `FORMAT.md:551` says this type is never per cell.

**(6) STATEMENTS ABOUT REBREATHERS, CELLS, DIVES OR PROCEDURES WITH NO SOURCE: none found**
- I searched the added lines of the diff (PNG files excluded) for dive, diving, cell, oxygen, surface, rebreather, CNS, nitrogen and decompress.
- The only hits are the row's own text, quoted from the sheet; "a reading of a cell with two decimals", cited to D72 (b); and test code.

### 4. Differences
None.

Remarks, none of which blocks the merge:
- **The hours field takes at most 3 digits** (`RunEntryHoursAndMinutes.hoursDigits = 3`, so at most 999 h 59 min). No domain source gives this; the code calls it an engineering bound under D5. D5 says "The value per field is not decided: it comes with each field", and D91 does not set it. It does not judge the value ("Limit V15: none" is kept), but a surface interval longer than about 41 days cannot be typed. The value is optional, so the diver can leave it empty. The main session can decide whether this needs his word.
- **Wrong line in a code comment.** The doc comment of `RunDurationField` cites "REQUIREMENTS.md, line 169" for "every time a field is changed, we need to save the current state". That sentence is on line 167 (checked at the commit). The tests quote line 167 correctly. The implementer flagged this himself. It is not a domain value.
- **The sheet is a draft** (not sealed, no `VALIDATIONS.md`). R22 is still subject to Arnaud's validation of the sheet.

### 5. Scripts
- `cd /home/arnaud/Code/universal-ccr-checklist && python3 -I -B tools/content/sheet.py check docs/content/sidewinder.md`
  - **Exit code:** 0.
  - **Output:** 11 info lines only:
    - check 12 [M1] to [M10]: each found in the claims of sidewinder.
    - line 1097: "check 17 [Q9]: a sentence that this answered question quotes is not in REQUIREMENTS.md; the quote is kept as the record of what he was asked".
- I read the generated file with an inline `python3 -I` script, which only reads.
- **Not run:** no comparison script between the sheet and the generated file is named for this check. The row comparison above was done by eye against the printed JSON. No test suite was run, as the task asked.

### 6. What I did not check
- The committed pictures (`docs/step-7/trip-device-run/wave2-f-r22-*.png`).
- Most of the 593 lines of `run_duration_field_test.dart` (only the header and the R22 and "Optional" assertions), and the other changed test files beyond their R22 assertions.
- Whether the de, es and pl texts are correct in those languages.
- That the worktree's generated `sidewinder.json` is byte-identical to what a fresh generation from the sheet at `5b86f82` would give. The sheet is unchanged in the diff, but I did not regenerate the file.
- The parts of the sheet other than R22, Q10, Q19 and Q44, the fingerprint of the sheet, and the git history of `ok` blocks. The sheet has no seal and R22 has no `ok`.

### Questions for Arnaud
none
