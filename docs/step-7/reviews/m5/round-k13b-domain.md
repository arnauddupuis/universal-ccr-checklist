## Domain check of round K13b at commit be2ad37

**X1 is closed.** A checklist in progress now shows the same line as the home screen for every age limit that can be neared. This holds in all five languages. I found no difference.

**How I read the commit:**
- I used `git show be2ad37:<path>` and one copy made with `git archive be2ad37` into my scratch folder. I did no checkout.
- I ran no build of the application, started no device, changed no file of the repository and did not call the advisor.
- The copy is deleted. My worktree's `git status --short` is empty.
- Scratch folder: `/tmp/claude-1000/s/999080772659/scratchpad/dc-trip-k13b`.
- `git log` shows be2ad37 → 6c2d188 → 32d1eec → fa69b8d.

**The sources quoted:**
- REQUIREMENTS.md line 179: "We need to display a warning when the galvanic cells are nearing their end of life. The warning is shown on the home screen, during the checklist and as a notification. … It applies to the three age limits (installation, manufacture, solid state)."
- D100 (c) (1): "'end of life' stays for a galvanic cell from its installation". The other limits "take the neutral words … 'Nearing an age limit: …'".
- D101 (a): "`RunEntryCellAge` GAINS the kind of the cell (… read where its judgement is read, from the frozen cell types of the run …), and the row of a checklist in progress hands it to the widget: the same words as the home screen".
- D101 (b): "the bare sentence of a warning of a run, in progress or recorded ('Nearing an age limit.'), stays neutral: a recorded warning carries neither the kind nor the origin of its limit".

`docs/content/cell-types.md` is still a draft: no validation by Arnaud is recorded. So no status below is "matches (validated sheet)".

## (1) Is X1 closed?

### Where the kind comes from (code read at be2ad37, by eye)

**On the home screen:**
- `lib/widgets/cell_age/unit_positions.dart:107-111` passes `kind: cell.cell.kind`.
- That kind comes from `lib/data/repositories/units_repository.dart:1067-1077` (`kind: shipped?.kind`): the cell type of the shipped cell types file, looked up by the type key.

**In a checklist:**
- `lib/data/repositories/database_runs_repository.dart` `_cellAgeEntry` (about line 1679) sets `kind:` from `frozen.cellTypes.cellTypes.where((t) => t.id == typeKey).firstOrNull?.kind`. The type key is the type of the cell the run gives the position at its date (`_cellsById[at.cellId]`).
- It is null when `_closed`, the same condition as `judged`.
- `lib/data/repositories/run_view.dart` adds `final Decided<CellKind>? kind` to `RunEntryCellAge`, and to its `props`.
- `lib/ui/run/run_rows.dart:1222-1227` hands it on: `CellAgeWarnings(age: judged, dates: entry.dates, mode: CellAgeMode.cell, kind: entry.kind)`.
- This is what D101 (a) asks for: the kind is read where the judgement is read, from the frozen cell types of the run.

**How the widget picks the words:**
- `lib/widgets/cell_age/cell_age_warnings.dart` `_endOfLife` is unchanged: `kind?.valueOrNull == CellKind.galvanic && limit?.quantity == Quantity.ageFromInstallation`.
- It is the only path to the three "end of life" keys (lines 161-163 and 178-180).
- So both screens now give the same kind and the same limit to the same function.

**Generated file:**
- Command: `python3 -I -B tools/content/generate.py folder docs/content <scratch>/gen`. Exit 0; it wrote app-texts.json, cell-types.json and sidewinder.json.
- `git diff --stat HEAD be2ad37 -- docs/content tools/content docs/step-5 input_data` was empty.
- The generated cell-types.json is byte-identical (`cmp`) to the one generated inside the be2ad37 copy.

### The table: the words a diver reads inside the month before each limit

These are English Info lines. "{date}" is the day the limit is reached.

| Cell type (kind) | Limit | Counted from | Home screen | Row "Check age of sensors" of a checklist in progress | Equal | Status |
|---|---|---|---|---|---|---|
| CT1 "Galvanic cell" (galvanic) | LV1: 12 months, warning | installation | "Info: Nearing its end of life: on {date} it reaches 12 months from its installation." | the same line | yes | matches (requirement): line 179 and D100 (c) (1) |
| CT1 (galvanic) | LV2: 18 months, warning | manufacture | "Info: Nearing an age limit: on {date} it reaches 18 months from its manufacture." | the same line | yes | matches (requirement): line 179 "three age limits", D100 (c) (1) |
| CT2 "Solid state sensor" (solidState) | LV7: 5 years, warning | installation | "Info: Nearing an age limit: on {date} it reaches 5 years from its installation." | the same line, plus a grey box "Not decided yet (question cell-types.Q2)." | yes for the warning line | matches (requirement): line 179, D100 (c) (1) |
| CT2 (solidState) | LV8: undecided (cell-types.Q2) | manufacture | no nearing line | no nearing line | yes | sheet open. `lib/rules/cell_age.dart` (about line 302) turns `UndecidedLimit` into `LimitUnjudged(WaitsFor(question))` and never into `cellAgeNearing`. This closes a point I left untraced in K13. |

**The other forms, by code reading (not run):**
- "NoDate" forms: same kind and same `_endOfLife`, so the same family of words on both screens.
- "NoLimit" forms: same reasoning.

**Probe, run by script:**
- I ran `flutter test` in the copy, on the implementer's test with two `print` lines added. Exit 0, `+5: All tests passed!`.
- It used a real database seeded from the shipped files, the day 2026-12-07, and each limit reached on 2026-12-21.
- Home lines and run lines per position, exactly as printed:
  - en: home `[Info: Nearing its end of life: on 2026-12-21 it reaches 12 months from its installation., Info: Nearing an age limit: on 2026-12-21 it reaches 18 months from its manufacture., Info: Nearing an age limit: on 2026-12-21 it reaches 5 years from its installation.]`; run `{1: [same line 1], 2: [same line 2], 3: [same line 3, Not decided yet (question cell-types.Q2).]}`
  - fr: home and run both "Information : Approche de sa fin de vie : le 2026-12-21, elle atteint 12 mois depuis son installation." / "… Approche d'une limite d'âge : … 18 mois depuis sa fabrication." / "… Approche d'une limite d'âge : … 5 ans depuis son installation."
  - de, es, pl: the run lines equal the home lines word for word, with "end of life" words only at position 1: "Nähert sich dem Ende ihrer Lebensdauer", "Se acerca al final de su vida útil", "Zbliża się koniec jego żywotności".
- For translations, only the numbers and units were compared with the English: 12 / 18 months and 5 years, the same day, in every language.

**Picture, by eye:** `docs/step-7/trip-device-run/k13b-run-ages-100.png` at be2ad37 shows the same three lines under "3. Check age of sensors".

## (2) The bare sentence of a warning of a run and of a record

**Where it comes from:**
- `lib/ui/run/run_texts.dart:162`: `WarningCause.cellAgeNearing => texts.cellAgeNearingLimitNoLimit`.
- In `app_en.arb:483` that text is "Nearing an age limit.". It is unchanged.
- It is used for every warning of a run, in progress or recorded.

**Which limits it can stand for** (only a bound high limit raises `cellAgeNearing`, `lib/rules/cell_age.dart` about lines 355-390): LV1, LV2 and LV7. LV8 cannot raise it, see above.

**Is it true of each?** It is true of all three: each is an age limit, and line 179 says "It applies to the three age limits (installation, manufacture, solid state)".

**It says less than its source for LV1:**
- LV1 is the galvanic cell and its limit from installation.
- Line 179 says "the galvanic cells are nearing their end of life".
- Line 145 says "The date of installation drives the end of life".
- D101 (b) records this choice. It keeps the sentence neutral for every warning of a run "in progress or recorded", because "a recorded warning carries neither the kind nor the origin of its limit, and nothing is added to what a run records for a wording".
- So it is not a difference.

**Two wordings on the same screen:**
- In a checklist in progress the same galvanic cell can show "Nearing its end of life: …" in the cell age row and "Nearing an age limit." next to its millivolt value.
- That is what D101 (a) together with D101 (b) gives. Not a difference.

**The test:** `test/ui/run/run_warning_nearing_words_test.dart` passed in my copy, together with the two other new tests: exit 0, `+12: All tests passed!`, and 0 lines "already been closed".

## (3) Nothing else moved in the words

- `GIT_OPTIONAL_LOCKS=0 git diff fa69b8d be2ad37 -- lib/l10n docs/content | wc -c` gave `0`: empty. So the 8 English keys and the 32 translations I checked in K13 are unchanged.
- `git diff fa69b8d be2ad37 -- lib/` changes no string and no translation key. It changes:
  - the field and its read (`database_runs_repository.dart`, `run_view.dart`);
  - one argument (`run_rows.dart`);
  - one doc comment (`cell_age_warnings.dart`).
- `_endOfLife`, `_ageSentence` and `run_texts.dart` are untouched.

## Differences

None.

**Seen, not counted as a difference:**
- The cell age row of a checklist shows the grey box "Not decided yet (question cell-types.Q2)." under a solid state sensor. A diver reads a question identifier there.
- It comes from `mode: CellAgeMode.cell`, which was already drawn at fa69b8d. It does not depend on the kind, and the implementer says so too.
- No decision I read covers it. It is a matter of presentation for the main session, not a domain value.

## Scripts and commands

1. `python3 -I -B tools/content/generate.py folder docs/content <scratch>/gen`: exit 0, three files written.
2. `git archive be2ad37` into one copy, then in that copy:
   - generate.py into assets/checklists;
   - `flutter pub get --offline`;
   - `dart run drift_dev schema steps …`;
   - `dart run build_runner build`: exit 0.
3. In the copy, `flutter test test/ui/cells/cell_age_words_on_data_test.dart test/ui/run/run_warning_nearing_words_test.dart test/data/repositories/runs_repository_cell_kind_test.dart`: exit 0, `+12: All tests passed!`.
4. A probe, `test/ui/cells/probe_words_test.dart`: the words test with two `print` lines, in the copy only. Exit 0, `+5`. Its output is quoted in (1).
5. `git diff fa69b8d be2ad37 -- lib/l10n docs/content`: 0 bytes.

The copy is deleted at the end. No script the plan names was missing for this check.

## Not checked

- The whole `tools/check.sh`.
- The fault runs F1 to F3 the implementer reports.
- The pictures at 200%.
- The notification.
- The meaning of the de, es and pl words beyond their numbers and units.
- A run dated in the past, where the row judges at the run's date and the home screen judges today: I did not compare the two screens on different days.

## Questions for Arnaud

None.
