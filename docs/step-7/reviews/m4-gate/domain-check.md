## Domain check of the M4 gate: cell ages, warnings, reminders and the level editor

**Verdict:** from the domain side, nothing stops the M4 gate. Every age limit, level, day and hour the code computes matches REQUIREMENTS.md or a main-session decision. One text tells the diver more than its source says (D1 below). An earlier review already raised it and the handoff keeps it for the content-drafter. I count it again because Arnaud reads it today. Every row of the cell types sheet is a **draft**: none of them carries an `Arnaud:` answer.

### What I checked
- **Checkout:** I did not run `git checkout --detach e6d13c5`, because my hard rules forbid any checkout. I read HEAD `8f2f92c` instead. `git diff --stat e6d13c5 HEAD` lists only `docs/step-7/decisions.md` (+1 line) and `tools/workflows/m4-gate-review.js`. Every file I read (code, sheets, arb, tests) is therefore the same as at e6d13c5. The worktree status is clean.
- **Sheets:**
  - `docs/content/cell-types.md`: 0 rows answered by Arnaud, generated `"state": "draft"`.
  - `docs/content/app-texts.md`: none of the M4 texts is on it except TX8, which has no `Arnaud:` answer.
  - `docs/content/VALIDATIONS.md` does not exist, so no sheet is sealed.
- **Items:** 13 age values, 140 arb keys (the M4 screens and the notification), 13 reminder days from the probe, and the editor rules.

### Scripts
| Command | Result |
|---|---|
| `python3 -I -B tools/content/sheet.py check docs/content/cell-types.md` | no output, exit 0 |
| `python3 -I -B tools/content/sheet.py check docs/content/app-texts.md` | 5 "info: check 17" lines (Q2, Q3, Q4, Q11, Q14: an answered question quotes an older sentence of REQUIREMENTS.md), exit 0 |
| `python3 -I -B tools/content/generate.py folder docs/content <scratch>/gen` | 3 files written, exit 0 |
| Probe `probe_m4_domain_test.dart` (in one copy of the checkout, with the generated JSON in `assets/checklists/`; `flutter test`) | "All tests passed!"; the output is quoted in the tables below. The copy is deleted. |
| `<scratch>/tr.py`: placeholders, digits and units of 140 keys, en against fr/de/es/pl | 63 lines flagged. I read every one by eye: they are plural-branch words (`=1{1 month}` against `one{{count} mois}`) and the date letters written in each language (AAAA-MM-JJ, JJJJ-MM-TT, RRRR-MM-DD). None is a real difference. |

Totals:
- 1 differs (D1)
- 0 no source on a domain value
- **matches (source document only):** 1, the Sidewinder 3 cells
- **decisions of the main session, not requirements:** 09:00 (D40), month-end days (D35), only the number of a level can be edited (D40 (i))
- **domain values:** everything else matches a requirement
- **texts:** all draft new wording

---

### 1. The age limits of a cell
Generated `cell-types.json` against `cell-types.md` against REQUIREMENTS.md, then `judgeCellAge` and `ageLimitDates` on cells I chose. None of these sheet rows is validated by Arnaud.

| Item | Generated / sheet | REQUIREMENTS.md | What the probe computed | Status |
|---|---|---|---|---|
| LV1, galvanic, from installation | warning at or above 12 months | L146: "The limit is 12 months from the date of installation by default"; L179: "a warning (orange) at the limit" | installed 2026-01-15: info from 2026-12-15, warning from 2027-01-15; nothing on 2026-12-14 | matches (requirement), draft row |
| LV2, galvanic, from manufacture | warning at or above 18 months | L147: "a second warning at 18 months from the date of manufacture" | made 2025-06 (no day): counts from 2025-06-28; info from 2026-11-28, warning from 2026-12-28 | matches (requirement), draft row |
| LV7, solid state, from installation | warning at or above 5 years | L151: "a 5 year limit, counted from the date of installation… past its limit is a warning" | installed 2026-01-15: info from 2030-12-15, warning from 2031-01-15 | matches (requirement), draft row |
| LV8, solid state, from manufacture | `undecided: Q2` | L147 sits under "Galvanic cells"; Q2 is open | no warning; "not judged, WaitsFor Q2"; no date and no reminder | matches (open question shown as open) |
| GR4, time before the limit | 1 month | L179: "It starts 1 month before the limit" | as above; installed 2026-03-31: info from 2027-02-28, limit 2027-03-31 (D35, a decision) | matches (requirement) |
| GR5, level of that month | info | L179: "an info (blue) during that month" | `cellAgeNearing info` on every day of that month | matches (requirement) |
| Level at the limit | warning | L179: "then a warning (orange) at the limit" | `cellAge warning` from the limit day on; one year later still a warning | matches (requirement) |
| GR6, manufacture date with no day | day 28 | L135: "the limit counts from the 28 of that month" | 2025-06 counts from 2025-06-28; 2025-02 from 2025-02-28; 2027-02 from 2027-02-28 | matches (requirement) |
| Manufacture date with its day | — | L135 | 2025-06-10: limit 2026-12-10, info from 2026-11-10 | matches (requirement) |
| GR7, no manufacture date | info, for as long as it is empty | L135: "It is an info (blue)" | `GR7 cellManufactureDateMissing info`, also on a solid state sensor (Q4 open, kept: README D51) | matches (requirement) |
| GR12, no installation date | info | L135: "A cell without an installation date gets a warning that says so. It is an info (blue)" | `GR12 cellInstallationDateMissing info` | matches (requirement) |
| Hardware option | no level has one | L90 is about checklist items, not cells | the options {x, rms} change nothing on any case | matches (nothing asks for a change) |
| Cell type | CT1 has LV1 and LV2; CT2 has LV7 and LV8 | L144–151 | galvanic and solid state give the dates above | matches (requirement) |
| Date before the start of the age (also a run in the past) | — | — | a run on 2025-12-01 for a cell installed on 2026-01-15: nothing | present behaviour; R4 (past runs) is open |

### 2. The words: `lib/l10n/app_en.arb`
Every key below says "Draft, not validated by Arnaud" in its description, and none is on `app-texts.md` except TX8, which is not validated. A status of **MATCHES** means the text matches its source.

| Key | English text | Where | Source | Status |
|---|---|---|---|---|
| homeDraftNotice | "Draft, not validated: do not use it for a dive" | home screen, unit, cell screens | L32; TX8 (not validated) | MATCHES |
| warningLevelInfo / Warning / Critical | "Info" / "Warning" / "Critical warning" | the first word of every warning | L89 | MATCHES |
| warningLine | "{level}: {text}" | warnings, notification | new wording | NO SOURCE needed (frame), draft |
| warningAtLeastLine | "{level}, or higher: not decided yet. {text}" | warnings of an open level | D37 (c), D40 (k) | draft; states no diving fact |
| ageMonths / ageYears | "{count} months" / "{count} years" | inside the age sentences | the number comes from the file | MATCHES |
| cellAgeNearingInstallation | "Nearing its end of life: on {date} it reaches {limit} from its installation." | home, unit, cell | L179 "nearing their end of life", L145 | MATCHES for galvanic; for a solid state sensor see D1 |
| cellAgeNearingManufacture | "Nearing its end of life: on {date} it reaches {limit} from its manufacture." | same | L147 "purely argumentative", L145 "The date of installation drives the end of life" | **SAYS MORE THAN ITS SOURCE (D1)** |
| cellAgeNearingInstallationNoDate / ManufactureNoDate | "Nearing its end of life: it nears {limit} from its …" | same, when the day is open | same as above | same as the two lines above |
| cellAgeNearingNoLimit | "Nearing its end of life." | same | L179 | MATCHES (galvanic) |
| cellAgeReachedInstallation / Manufacture | "Age limit reached: {limit} from its …" | same | L146 "past its age limit is a warning", L147, L179 | MATCHES |
| cellAgeReachedNoLimit | "Age limit reached." | same | L146 | MATCHES |
| cellManufactureDateMissing | "Its manufacture date is missing: the warning from the manufacture date cannot be shown." | same | L135, almost word for word | MATCHES (for a solid state sensor: Q4 open, kept) |
| cellInstallationDateMissing | "Its installation date is missing." | same | L135 "gets a warning that says so" | MATCHES |
| cellEditedLevel | "(edited)" | beside an edited limit | D40 (i), D44 (h) | draft, decision |
| cellWarningOther, cellAgeCannotBeJudged(All), cannotJudge* (5), cellNotDecidedYet | states of the application | cell screen, cards | D43 (n) (o), D40 (k) | NO SOURCE needed; no diving fact |
| cellDatesHeader, cellAgeHeader, cellDatesFrom*, cellDatesAtLeastFrom, cellDatesDayNotDecided, cellDatesLevelNotDecided, cellDatesNoDay, cellDatesUntil, cellDatesEveryDay, cellDatesNoInstallation, cellDatesNoManufacture, cellDatesNotRead, cellDatesFrom*Edited | the headings and lines of the "Age limits" list | cell screen | the dates of R13; L179 | draft; numbers and levels come from the rules |
| reminderChannelName | "Cell age reminders" | Android settings | new wording | draft |
| reminderChannelDescription | "A notification when an O2 cell nears one of its age limits." | Android settings | L179 | MATCHES |
| reminderTitle | "{unit}: cell {position} nears an age limit" | notification title | L179; D62 (c) | MATCHES |
| reminderNearingInstallation / Manufacture | "On {date} it reaches its age limit from its installation/manufacture." | notification text, after "Info: " | L179 | MATCHES |
| reminderNearing…NoDate | "It nears its age limit from its …" | same, day open | L179; D41 (h) | MATCHES |
| reminderEditedLine | "{text} (limit edited by you)" | notification | D40 (i), D62 (c) | draft, decision |
| reminderPermissionText, settingsRemindersText | "…notify you when a cell nears one of its age limits… without them, the warnings stay on the home screen and in the checklist." | unit screen, settings | L179 "home screen, during the checklist and as a notification"; D40 (l), D78 (a) | MATCHES (the checklist does show them: `run_rows.dart` L1222 `CellAgeWarnings`) |
| settingsReminders* (Allowed, NotAllowed, Refused, OpenSettings, SettingsFailed, Allow, Asking) | states of the permission | settings | D43 (ad), D78 | NO SOURCE needed, draft |
| settingsLevelsLink, levelsTitle | "Levels of the cell types", "Cell levels" | settings | L139 | MATCHES |
| levelsIntro | "Only the number of a level can be changed…; a checklist in progress keeps the levels it started with." | editor | D40 (h) (i), decisions | draft; no diving fact |
| levelsQuantity* (5) | "Age from installation", "…manufacture", "Millivolts in air", "Millivolts in oxygen", "Linearity" | editor | L146–150 | MATCHES |
| levelsAtOrAbove*, levelsBelow*, levelsAbove*, levelsAtOrBelow* | condition after the level word | editor | sheet LV1–LV7 grammar | MATCHES the draft sheet |
| levelsValueMillivolts / Percent | "{value} mV" / "{value}%" | editor | L148–150 | MATCHES |
| levelsPartNotEditable | "Set by the linearity worksheet: it cannot be changed for now." | under 75% | D40 (i), Q1 open | draft |
| levelsShippedValue / levelsChanged / levelsSetAside / levelsNotDecided / refusalLevelNotDecided / refusalNotWholeCount / levelsNumber* | editor states | editor | D40 (i), D41 (d), D44 (l) (m), D21 | draft, decisions |
| cellKindGalvanic / cellKindSolidState | "Galvanic cell" / "Solid state sensor" | cell form | L138; sheet CT1/CT2 (draft) | MATCHES |
| cellManufactureLabel / Hint | "Manufacture date, optional" / "YYYY-MM or YYYY-MM-DD" | cell form | L135 | MATCHES |
| cellInstallationLabel | "Installation date, optional" | cell form | L135, L179 | MATCHES |
| cellChangeExplanation | "The cell in place is recorded as removed on this date, and the new cell as installed on the same date." | change screen | L132, D40 (e) | MATCHES |
| unitCellCount | "{count} cells", from the model file | unit | Sidewinder 3: sheet "ANSWER PROTEC", MANUAL M3 (draft); L137 "the vast majority… have 3" | matches (source document only) |
| Other M4 keys (unit, cell and settings chrome: buttons, errors, loading) | — | — | new wording | NO SOURCE needed; marked draft |

**Translations (fr, de, es, pl), numbers and units only, compared with the English text:** every placeholder ({count}, {date}, {limit}, {level}, {text}, {unit}, {position}, {value}, {question}) is in all five files. The units "mV" and "%" are the same. No translation adds a digit. The date hints use the letters of each language with the same YYYY-MM-DD order (L39). Status: matches English, for numbers and units only.

### 3. The day and the words of a reminder
Planner run on the probe cells (`planCellReminders`, permission granted, nothing remembered).

| Cell (fixture) | Limit | Day of the reminder | Hour | Limit day | Status |
|---|---|---|---|---|---|
| galvanic, installed 2026-01-15 | LV1 | 2026-12-15 | 09:00 | 2027-01-15 | matches L179 "when the month before the limit starts" |
| galvanic, made 2025-06 | LV2 | 2026-11-28 | 09:00 | 2026-12-28 | matches L179 + L135 (day 28) |
| galvanic, installed 2026-03-31 | LV1 | 2027-02-28 | 09:00 | 2027-03-31 | matches; the month-end day is D35 (decision) |
| galvanic, made 2025-02 | LV2 | 2026-07-28 | 09:00 | 2026-08-28 | matches |
| galvanic, made 2025-06-10 | LV2 | 2026-11-10 | 09:00 | 2026-12-10 | matches; a pass on the limit day sends nothing (the limit is reached) |
| solid state, installed 2026-01-15 | LV7 | 2030-12-15 | 09:00 | 2031-01-15 | matches L151 + L179 |
| solid state | LV8 | none | — | — | matches (Q2 open) |
| cell with no date | — | none | — | — | matches (the info stays on screen) |

- **One per cell and per limit:** the probe planned one step per cell and per limit. A pass inside the month shows it at once (`ShowNow`). This matches L179.
- **The hour 09:00** is decision D40 (l) of the main session. No source gives it, and the code says so (`cell_reminder_facts.dart` L35–36).
- **Title and text:** "U: cell 1 nears an age limit" / "Info: On 2027-01-15 it reaches its age limit from its installation." (put together by eye from the arb). They match L179, as in the section 2 table.

### 4. The editor of the levels
| Item | Behaviour | Source | Status |
|---|---|---|---|
| Ages LV1, LV2, LV7 | number editable, whole months or years | L139 "configuration option that the user can edit"; L146 "configurable setting"; L147 "one general setting" | matches (requirement) |
| mV in air and in O2, LV3–LV6 | number editable, up to 2 decimals, not negative | L139, L148 "the levels are configurable" | matches (requirement) |
| Linearity 75% (LV9 / WP4) | shown, not editable | L150; Q1 open; D40 (i) | matches (open question) |
| LV8 | "Not decided yet": cannot be edited | Q2 | matches |
| The level (info, warning, critical) and the side | not editable | D40 (i), a decision; REQUIREMENTS.md does not restrict it | decision, not reopened |
| GR4 (1 month), GR6 (day 28), GR5, GR7, GR12 | not shown, not editable | L135, L179 do not call them configurable | matches |
| Shipped value beside an edited one | "Shipped value: {value}" and "Changed by you", "Back to the shipped value" | D40 (i) | decision, draft text |
| Draft notice on the editor | none (D44 (s), F8). The units, cells and home screens show TX8 because `showsDraftNoticeOf` reads the cell types file. | L32 | decision |

---

### Differences
- **D1. The words "Nearing its end of life" on a limit that no source calls an end of life.** Already raised in `wave-4-last-round-review-j.md` item 5 and kept for the content-drafter in `docs/HANDOFF.md` §6. I restate it because Arnaud reads it today on the home, unit and cell screens.
  - **What the diver reads:** "Info: Nearing its end of life: on 2026-12-28 it reaches 18 months from its manufacture." For a solid state sensor: "…on 2031-01-15 it reaches 5 years from its installation."
  - **What the sources say:** L145: "The date of installation drives the end of life". L147, on the manufacture date: "The point is purely argumentative, because the checks tell if the cell behaves correctly". L179 speaks of "the galvanic cells… nearing their end of life". L151 gives the solid state sensor "a 5 year limit".
  - **Why it matters:** D62 (c) already made the notification title neutral for this exact reason ("nears an age limit").
  - **Correction I recommend:** give `cellAgeNearingManufacture` and `cellAgeNearingManufactureNoDate`, and the line shown for a solid state sensor, the neutral words of the reminder: "Nearing an age limit: on {date} it reaches {limit} from its manufacture." Keep "end of life" only for the galvanic limit from installation. Do the same in fr, de, es and pl.

### No source
None for a domain value. The texts are new wording, marked "Draft, not validated by Arnaud" in every description, and none of them is on `app-texts.md` yet (D44 (a), kept for the content-drafter).

### Points for the main session (not differences)
- The gate line "for a run in the past" is met by a test that records present behaviour: the run is judged on its own date. That behaviour rests on R4 (`questions-for-arnaud.md`), which Arnaud has not answered. The test says so (`warning_dates_test.dart` L21–24).
- Every age value and level shown on M4 comes from `cell-types.md`, which has no row answered by Arnaud. They match REQUIREMENTS.md, but the sheet is a draft.
- R9 (a solid state sensor offered on the Sidewinder) and Q4 (the missing manufacture date info on a solid state sensor) are already asked and still open.

### Not checked
- Pictures of the screens; the device test; the plugin.
- Run-screen texts outside M4.
- Whether the meaning of each translation is right (only its numbers, units and placeholders).

### Questions for Arnaud
None. Q1, Q2, Q4, R4 and R9 already cover the open diving points.

Scratch: `/tmp/claude-1000/s/999080772659/scratchpad/gate-m4-domain` (`gen/`, `probe_a.txt`, `tr.py`, `keys.txt`; the copy of the checkout is deleted).
