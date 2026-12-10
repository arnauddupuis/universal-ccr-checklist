## Domain check of round K13 at commit fa69b8d

The rule (decision D100 (c) (1)) is applied on the home, unit and cell screens. In a checklist it is not: a galvanic cell nearing its installation limit reads "Nearing an age limit…", not "end of life". That is the one difference. It says less than the sources, not more. All placeholders, numbers and units match the English.

**How I read the commit.** My rules forbid `git checkout`, so I read commit fa69b8d without checking it out. I extracted its files with `git archive fa69b8d` into my scratch folder and used `git diff` to compare with a800901. I did not call the advisor, changed no file of the repository, and started no build or device.

To generate the cell types file I ran the generator in my worktree (HEAD e584d50). `git diff --stat e584d50 fa69b8d -- docs/content tools/content docs/step-5 docs/step-7/questions-for-arnaud.md input_data docs/step-1 docs/step-3` printed nothing, so those inputs are the same as in fa69b8d.

**Scope.** 8 English keys (5 added, 3 kept with new descriptions), 2 removed keys, the 8 matching keys in fr, de, es and pl (40 texts in all), the choice in `lib/widgets/cell_age/cell_age_warnings.dart` and its 4 call sites plus `run_texts.dart`, and 4 age limits of the generated cell types file.

## Totals
- **differs:** 1 (row X1)
- **no source:** 0
- **matches (source document only):** 0
- **matches (requirement):** 8 English keys (none was validated by Arnaud; each is a draft)
- **translations:** 32 texts; numbers, units and placeholders match the English
- **cell type limits:** 4 rows; 3 checked against REQUIREMENTS.md, 1 undecided (cell-types.Q2)

`docs/content/cell-types.md` is a draft. Every "Arnaud:" line is empty and `docs/content/VALIDATIONS.md` does not exist. So nothing below is "matches (validated sheet)".

## Differences

**X1. A checklist never says "end of life".**
- **Where:**
  - row R10 of a run (`lib/ui/run/run_rows.dart:1222`): `CellAgeWarnings` gets no `kind:`, so `_endOfLife` is always false;
  - every warning of a run, in progress or recorded (`lib/ui/run/run_texts.dart:158-162`): it now uses `cellAgeNearingLimitNoLimit`.
- **What a diver reads** for a galvanic cell (CT1) inside the month before its 12-month limit from installation (LV1):
  - row R10: "Info: Nearing an age limit: on {date} it reaches 12 months from its installation."
  - each run warning: "Nearing an age limit."
  - The home, unit and cell screens say "Nearing its end of life: …" for the same cell.
- **What the source says:**
  - D100 (c) (1): "\"end of life\" stays for a galvanic cell from its installation".
  - REQUIREMENTS.md line 179: "We need to display a warning when the galvanic cells are nearing their end of life. The warning is shown on the home screen, during the checklist and as a notification."
- **Why:** the run line knows no kind of cell, and `RunEntryCellAge` (a seam) has no kind field. The implementer says so too.
- **Not unsafe:** the neutral words are true and say less than the source. The warning still shows, at the same level (Info), with the same date and limit. The difference is only the wording between screens and against D100 (c) (1). Whether to add a kind to `RunEntryCellAge` is a decision for the main session.

## (1) Keys added or changed in `lib/l10n/app_*.arb` (`git diff a800901 fa69b8d -- lib/l10n`)

### Quotes in the descriptions, checked with `grep -nF` on REQUIREMENTS.md of fa69b8d

| Quote | Line | Result |
|---|---|---|
| "The date of installation drives the end of life" | 145 | word for word |
| "We need to display a warning when the galvanic cells are nearing their end of life." | 179 | word for word |
| "It starts 1 month before the limit" | 179 | word for word |
| "It applies to the three age limits (installation, manufacture, solid state)." | 179 | word for word |
| "purely argumentative" | 147 | word for word |
| "a 5 year limit" | 151 | word for word |
| "a second warning at 18 months from the date of manufacture" (old description) | 147 | word for word |

- The description also says line 151 "says nothing of an end of life". `grep -niE "end of life"` on REQUIREMENTS.md finds only lines 145 and 179, so that holds. Line 151 says "No manufacturer gives a lifetime".
- The description cites D62 (c) for "nears an age limit". `docs/step-7/decisions.md`, D62 (c), says: "the title says that the cell \"nears an age limit\" … the neutral words hold for the three limits". The English `reminderTitle` (app_en.arb line 517) is "{unit}: cell {position} nears an age limit".

### English texts (app_en.arb at fa69b8d)

| Key (line) | Text | Shown for (code) | Source | Status |
|---|---|---|---|---|
| cellAgeNearingInstallation (416, kept, description changed) | "Nearing its end of life: on {date} it reaches {limit} from its installation." | galvanic cell, limit from installation, day known | REQUIREMENTS.md 145 and 179 (quotes above); D100 (c) (1) | matches (requirement); draft wording |
| cellAgeNearingInstallationNoDate (428, kept, description changed) | "Nearing its end of life: it nears {limit} from its installation." | same, day not decided | same | matches (requirement); draft |
| cellAgeNearingNoLimit (437, kept, description changed) | "Nearing its end of life." | galvanic installation limit whose number is not whole months or years (`_count` gives null, `_endOfLife` is true) | same; the description says exactly this, and the code at lines 158-162 matches it | matches (requirement); draft |
| cellAgeNearingLimitInstallation (441, new) | "Nearing an age limit: on {date} it reaches {limit} from its installation." | any cell not known to be galvanic (solid state, kind left open, kind not given), limit from installation | REQUIREMENTS.md 179 "It applies to the three age limits (installation, manufacture, solid state)."; 151 "a 5 year limit, counted from the date of installation"; D100 (c) (1) "those lines take the neutral words … \"Nearing an age limit: …\"" | matches (requirement); draft |
| cellAgeNearingLimitManufacture (453, new) | "Nearing an age limit: on {date} it reaches {limit} from its manufacture." | any cell, limit from manufacture | REQUIREMENTS.md 147 "a second warning at 18 months from the date of manufacture … purely argumentative"; 179; D100 (c) (1) | matches (requirement); draft |
| cellAgeNearingLimitInstallationNoDate (465, new) | "Nearing an age limit: it nears {limit} from its installation." | same as 441, day not decided | same as 441 | matches (requirement); draft |
| cellAgeNearingLimitManufactureNoDate (474, new) | "Nearing an age limit: it nears {limit} from its manufacture." | same as 453, day not decided | same as 453 | matches (requirement); draft |
| cellAgeNearingLimitNoLimit (483, new) | "Nearing an age limit." | limit or origin unknown; every warning of a run (`run_texts.dart:162`) | REQUIREMENTS.md 179; D100 (c) (1) | matches (requirement); draft. On the run screen it is part of X1 |
| cellAgeNearingManufacture (removed) | was "Nearing its end of life: on {date} it reaches {limit} from its manufacture." | nothing: `grep` finds no use in lib/ or test/ | D100 (c) (1) asked for its removal | removal matches D100 (c) |
| cellAgeNearingManufactureNoDate (removed) | was "Nearing its end of life: it nears {limit} from its manufacture." | nothing | same | removal matches D100 (c) |

### Translations (numbers and units only, compared with the English; checked by script)

The script compares the placeholders of each text with the English, looks for any digit, and reads the character before each French colon.
- In all 40 texts (8 keys × 5 languages): placeholders are the same as the English ({date} and {limit}, or {limit}, or none).
- No language adds a digit.
- No language adds a unit word: the unit comes only through {limit}.
- Every French colon follows U+00A0, a non-breaking space.

| Key | fr | de | es | pl | Status (numbers and units only) |
|---|---|---|---|---|---|
| cellAgeNearingLimitInstallation | Approche d'une limite d'âge : le {date}, elle atteint {limit} depuis son installation. | Nähert sich einer Altersgrenze: Sie erreicht am {date} {limit} seit ihrem Einbau. | Se acerca a un límite de edad: el {date} alcanza {limit} desde su instalación. | Zbliża się do limitu wieku: {date} upłynie {limit} od jego instalacji. | matches the English |
| cellAgeNearingLimitManufacture | Approche d'une limite d'âge : le {date}, elle atteint {limit} depuis sa fabrication. | Nähert sich einer Altersgrenze: Sie erreicht am {date} {limit} seit ihrer Herstellung. | Se acerca a un límite de edad: el {date} alcanza {limit} desde su fabricación. | Zbliża się do limitu wieku: {date} upłynie {limit} od jego produkcji. | matches the English |
| cellAgeNearingLimitInstallationNoDate | Approche d'une limite d'âge : elle approche {limit} depuis son installation. | Nähert sich einer Altersgrenze: Sie nähert sich {limit} seit ihrem Einbau. | Se acerca a un límite de edad: se acerca a {limit} desde su instalación. | Zbliża się do limitu wieku: zbliża się {limit} od jego instalacji. | matches the English |
| cellAgeNearingLimitManufactureNoDate | Approche d'une limite d'âge : elle approche {limit} depuis sa fabrication. | Nähert sich einer Altersgrenze: Sie nähert sich {limit} seit ihrer Herstellung. | Se acerca a un límite de edad: se acerca a {limit} desde su fabricación. | Zbliża się do limitu wieku: zbliża się {limit} od jego produkcji. | matches the English |
| cellAgeNearingLimitNoLimit | Approche d'une limite d'âge. | Nähert sich einer Altersgrenze. | Se acerca a un límite de edad. | Zbliża się do limitu wieku. | matches the English |
| cellAgeNearingInstallation (kept, unchanged) | Approche de sa fin de vie : le {date}, elle atteint {limit} depuis son installation. | Nähert sich dem Ende ihrer Lebensdauer: Sie erreicht am {date} {limit} seit ihrem Einbau. | Se acerca al final de su vida útil: el {date} alcanza {limit} desde su instalación. | Zbliża się koniec jego żywotności: {date} upłynie {limit} od jego instalacji. | matches the English |
| cellAgeNearingInstallationNoDate (kept, unchanged) | Approche de sa fin de vie : elle approche {limit} depuis son installation. | Nähert sich dem Ende ihrer Lebensdauer: Sie nähert sich {limit} seit ihrem Einbau. | Se acerca al final de su vida útil: se acerca a {limit} desde su instalación. | Zbliża się koniec jego żywotności: zbliża się {limit} od jego instalacji. | matches the English |
| cellAgeNearingNoLimit (kept, unchanged) | Approche de sa fin de vie. | Nähert sich dem Ende ihrer Lebensdauer. | Se acerca al final de su vida útil. | Zbliża się koniec jego żywotności. | matches the English |

**Same opening words as elsewhere in each file (by eye, from `grep`):**
- **Neutral form:** each language's new keys open with the words of its own `reminderTitle` (line 339 in fr, de, es and pl):
  - fr "approche d'une limite d'âge"
  - de "nähert sich einer Altersgrenze"
  - es "se acerca a un límite de edad"
  - pl "zbliża się do limitu wieku"
  
  The five new keys of a language all share one opening.
- **"End of life" form:** in each language the kept keys keep their own opening, the same in all three:
  - fr "Approche de sa fin de vie"
  - de "Nähert sich dem Ende ihrer Lebensdauer"
  - es "Se acerca al final de su vida útil"
  - pl "Zbliża się koniec jego żywotności"
- **The rest of each new text:** after the opening it matches the removed or kept "end of life" text of its language word for word. For example, fr "le {date}, elle atteint {limit} depuis sa fabrication." is the old cellAgeNearingManufacture.

**Meaning (my own reading, not a source):**
- French: I can judge it. It says the same as the English.
- Spanish and German: I read them as the same meaning, with lower confidence.
- Polish: I cannot judge it reliably. Only the structure matches the existing Polish keys.

All de, es and pl descriptions say "to be reviewed by independent agents".

## (2) The choice in the code (`lib/widgets/cell_age/cell_age_warnings.dart`)

**How the words are chosen:**
- `_endOfLife(limit)` is `kind?.valueOrNull == CellKind.galvanic && limit?.quantity == Quantity.ageFromInstallation`. It names no cell type and no number.
- `kind` comes from `CellView.kind`. `units_repository.dart:1077` sets it as `kind: shipped?.kind`, the cell type of the shipped cell types file.

**What each screen passes as `kind`:**
- home screen: `unit_positions.dart:111`, `kind: cell.cell.kind`
- unit screen: `unit_screen.dart:451`, `kind: cell.cell.kind`
- cell screen: `cell_screen.dart:205`, `kind: cell.kind`
- run row R10: `run_rows.dart:1222`, no `kind:` (null)

**Generated file.** Command: `python3 -I -B tools/content/generate.py folder docs/content /tmp/claude-1000/s/999080772659/scratchpad/dc-trip-k13/gen`. Exit 0: it wrote app-texts.json, cell-types.json and sidewinder.json. The table below was read from `gen/cell-types.json`.

| Cell type (kind) | Limit (level) | Counted from | Source of the limit | Home, unit and cell screens read | Run row R10 reads | Run warning reads |
|---|---|---|---|---|---|---|
| CT1 "Galvanic cell" (galvanic) | LV1: 12 months, warning | installation | REQUIREMENTS.md 146 "The limit is 12 months from the date of installation by default" | "Info: Nearing its end of life: on {date} it reaches 12 months from its installation." | "Info: Nearing an age limit: on {date} it reaches 12 months from its installation." (X1) | "Nearing an age limit." (X1) |
| CT1 (galvanic) | LV2: 18 months, warning | manufacture | REQUIREMENTS.md 147 "a second warning at 18 months from the date of manufacture" | "Info: Nearing an age limit: on {date} it reaches 18 months from its manufacture." | same | "Nearing an age limit." |
| CT2 "Solid state sensor" (solidState) | LV7: 5 years, warning | installation | REQUIREMENTS.md 151 "we start with a 5 year limit, counted from the date of installation" | "Info: Nearing an age limit: on {date} it reaches 5 years from its installation." | same | "Nearing an age limit." |
| CT2 (solidState) | LV8: undecided (cell-types.Q2) | manufacture | the sheet leaves it open | no number to near. I did not trace the rules to confirm that no nearing warning can arise. | — | — |

- Where the day is not decided, the "NoDate" form of the same family is used. The code is at lines 175-191.
- Where the limit or its origin is unknown, the screens read "Nearing an age limit." (`_endOfLife(null)` is false).

**Answer to the question:**
- No limit other than the galvanic limit from installation gets "end of life". The only "end of life" keys are reached through `_endOfLife`, at lines 161 and 178-179; `grep` finds no other use in lib/.
- The reverse does happen once: on the run screen and in run warnings, the galvanic limit from installation does not get "end of life" (X1).

The kinds of CT1 and CT2 come from REQUIREMENTS.md line 138, "Some cells are galvanic, others are solid state sensors.", found with `grep -F`. The sheet is a draft.

## (3) Every text that still says "end of life"

Commands: `grep -niE` for "end of life", "fin de vie", "Lebensdauer", "vida útil" and "żywotno" on the five .arb files, `docs/content/app-texts.md`, `docs/content/cell-types.md`, and `lib/**/*.dart` outside comments.

| Where | Text | Shown | Source | Status |
|---|---|---|---|---|
| app_en.arb 416, 428, 437 and the same keys at lines 287, 291 and 295 of fr, de, es and pl | the three kept keys above | home, unit and cell screens, only for a galvanic cell and its limit from installation | REQUIREMENTS.md 145 and 179 | matches (requirement) |
| docs/content/app-texts.md | none | — | — | — |
| docs/content/cell-types.md line 181 (GR4 "What") | "how long before each of the three age limits of a cell the warning that the cell nears its end of life starts" | Not on a screen, by `grep`: the `what` field of a general rule appears in lib/ only in data, encoder and rule code, not in lib/ui or lib/widgets. A remark: it applies "end of life" to all three limits, as the wording of line 179 does, and is wider than D100 (c). It is a draft sheet text. | REQUIREMENTS.md 179 | not shown to a diver; not counted |
| lib/**/*.dart | no string literal outside comments | — | — | — |

## Scripts
- `python3 -I -B tools/content/generate.py folder docs/content <scratch>/gen`, in the worktree: exit 0, three files written.
  - A first run on a partial `git archive` extract refused all three sheets, because input_data, the transcriptions and the plan were missing. I discarded that run and reran in the worktree, whose content inputs are the same as fa69b8d's.
- `python3 -I -B tools/content/sheet.py check docs/content/cell-types.md`: no output, exit 0.
- `python3 -I -B tools/content/sheet.py check docs/content/app-texts.md`: exit 0. It printed 5 info lines ("check 17 [Q2/Q3/Q4/Q11/Q14]: a sentence that this answered question quotes is not in REQUIREMENTS.md; the quote is kept as the record of what he was asked").
- A Python script of my own, which only reads: it compared placeholders, digits and the French colon over the 40 translated texts. No language differs from the English.
- `grep -nF` for each quote, as listed above.

## Not checked
- The fingerprint check of a sealed sheet: `docs/content/VALIDATIONS.md` does not exist and no sheet is sealed.
- The tests of the round, and whether the test suite passes (the implementer says it does). I ran no build.
- The pictures `docs/step-7/trip-device-run/k13-home-*.png`.
- Letters (b) to (g) of the round: they change no text a diver reads, apart from the `run_texts.dart` change covered in X1.
- Whether LV8 (undecided) can ever raise a nearing warning.
- The meaning of the Polish texts beyond their structure.

## Questions for Arnaud
None. X1 is a choice of wording and of a seam for the main session, not a diving question.

## Remark for the main session (not a difference)
REQUIREMENTS.md line 179 writes "the galvanic cells are nearing their end of life" and then "It applies to the three age limits (installation, manufacture, solid state)". D100 (c) reads "end of life" more narrowly. The neutral words used for the other limits do not go beyond either reading.
