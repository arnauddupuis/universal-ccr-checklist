# Content sheets: where they are and how they are written

Format version 3, of 2026-12-06. It grows version 2 (2026-12-05, corrected the same day after a trial on the hardest items of the real printed forms, a review of the first script and the decisions of the main session that followed) for the answers of Arnaud on the Sidewinder sheet: decision D47 of [docs/step-7/decisions.md](../step-7/decisions.md), mapped in [docs/step-7/reviews/format-growth-1/map.md](../step-7/reviews/format-growth-1/map.md). Version 3 adds:

- a unit that follows the Metric or Imperial setting, `m or ft` and `kg or lb`, on a typed number only ("Values and their limits");
- the type `hours and minutes`, and the type `cell age from installation`, a value that the application fills and the diver never types ("Values and their limits");
- the types that a part can hold, a list of their own (`HOLDS`, "Tables of keys");
- a limit that decides its side while the value exactly on its number stays a question: `at ? (Qn) or above`, `at ? (Qn) or below` ("Limits");
- the limits and the printed limits of a column of a worksheet that has a definition ("Worksheets");
- a placeholder that names a value of a header of the same list ("Blanks in a sentence");
- a removed block named by an answered question, and the words of Arnaud on a removed block ("Who may change a sheet", "Questions");
- check 29 (`limit-unit`): a limit is in the unit of what it judges.

After the review of version 3 (decision D50 (a), [docs/step-7/reviews/format-growth-1/](../step-7/reviews/format-growth-1/)), still version 3, the checks hold three rules that were text only: a limit with a number on a type that holds no number (check 29, `number-limit`), a limit with a number on a value whose unit follows the setting (check 29, `setting-limit`), and a placeholder of a value that the application fills (check 18, `filled-by-application`).

After decision D115 (c) of [docs/step-7/decisions.md](../step-7/decisions.md) (the wave of the application's texts, mapped in [docs/step-7/reviews/app-texts-1/map.md](../step-7/reviews/app-texts-1/map.md), option B2), still version 3, the application texts sheet can hold every text of the interface: a second part `## Interface texts`, which the generator does not carry; a `Key` line that names the key of `lib/l10n/app_en.arb` of a Text block; a text of that part written as an ICU message, as the ARB file writes it; and the checks that hold them: 3 (`required`, a block of that part without `Key`), 4 (`message`), 6 (`key-twice`), 9 (`key`, `interface-text`). See "The application texts sheet".

A sheet says `Format: 3`; check 5 refuses any other number. Version 2 replaced version 1, which three reviews found insufficient.

`tools/content/sheet.py` checks a sheet against this document. The section "What the script checks" is its specification: each numbered check is a function of the script, each part of a check (written `part-name` after its sentence) is one kind of failure the script prints, and each part has a test in `tools/content/tests` that fails when the part is removed. `tools/check.sh` runs the tests and checks every sheet of `docs/content/`.

A content sheet is the document in which Arnaud validates, line by line, what a diver will read. It is the first of the three gates of [the plan](../step-5/plan.md) ("Gate 1: nothing a diver reads is in the public release before Arnaud has validated it"). This file says where the sheets are, what a sheet contains and how it is checked. It decides no content and no domain value.

**The examples show the syntax only.** They are fragments, their identifiers do not follow from one to the next, and they propose no content. A text in an example is copied from a transcription or from REQUIREMENTS.md, between double quotes. Outside quoted strings, an example never writes a number of the domain: where the syntax needs one, the example writes `…` in its place (`- Limit V1: info when below … mV`). A real sheet never holds `…`: it holds the number, or `? (Qn)`.

## The sheets

All in `docs/content/`:

| File | What it holds |
|---|---|
| `sidewinder.md`, `o2ptima-cm.md`, `symbios-cm.md`, `fx-ccr.md`, `jj-ccr.md`, `revo.md` | One sheet per unit: its model, its worksheets, every list of the unit, every row of every list. In the order proposed by the plan. |
| `cell-types.md` | The cell types and their levels, the definition of the linearity worksheet, and the general rules: the values the application needs and that belong to no unit. |
| `app-texts.md` | The texts the application writes itself and that have no source document: those named by gate 1 of the plan (the disclaimer, the warning on the linearity worksheet, the warning on re-used absorbent, the final question, the two closing lines), and every other text of the interface that Arnaud asks to validate line by line. The texts of `lib/l10n` that the generated file does not hold are in its part `## Interface texts` (decision D115 (c)). |
| `VALIDATIONS.md` | Not a sheet: one line per validation of a sheet (see "Validation"). |

Translations are not in these sheets. Their files are defined when the first translation is due.

The script looks for `cell-types.md`, `app-texts.md` and `VALIDATIONS.md` in the folder of the sheet it checks, and for every other file (REQUIREMENTS.md, the plan, the transcriptions, `docs/step-3/evidence/claims.json`, `docs/step-7/questions-for-arnaud.md`, `lib/l10n/app_en.arb`) from the root of the repository.

## Who writes what

1. The `content-drafter` agent drafts a sheet from its sources. It never validates.
2. The `domain-checker` agent, which did not draft the sheet, checks every value and every text against its source. It reports only.
3. Arnaud reads the sheet, or its view (see "Reading a sheet"). He writes on the `Arnaud:` line of a block, or answers in the chat by identifier (R12, V3, Q3).
4. The main session copies his chat answers onto the `Arnaud:` lines. His corrections are applied with his exact words.
5. When every block is accepted and every question is answered, the main session seals the sheet (see "Validation").
6. The file the application ships is generated from the sealed sheet by a script, written with the file format in milestone M2. Nobody writes it by hand.

Who may change a sheet:

| State of the sheet | `content-drafter` | Main session |
|---|---|---|
| Before Arnaud's first answer: every `Arnaud:` line is empty | Everything, except the `Arnaud:` lines, the `History:` lines and the part `## Validation`. | The same. |
| After his first answer, not sealed | Only what its task names, and only in blocks whose `Arnaud:` line is empty. It adds a row only to a list whose `Arnaud:` line is empty. For any other block it reports the change needed. | Copies his answers. Before a block with a filled `Arnaud:` line changes, moves his words to a `History:` line and empties the `Arnaud:` line. Does the same on a list before a row of it is added, removed or moved. |
| Sealed | Nothing. It reports the change needed. | See "Changing a sealed sheet". |

**A block removed after his answer** (decision D47 (13), (14)): when a block is removed because Arnaud answered that it is the same as another row (it is merged into that row), the main session first moves his words on the `Arnaud:` line of the removed block, and his `History:` lines, to `History:` lines of the row it is merged into, in the form of "The `Arnaud:` line and `History:`", saying what changed: `- History: 2026-12-06, row R90 removed and merged into this row (Q90), Arnaud: "…"` (R90 and Q90 are invented). Its identifier then goes to `Removed` in the head. **No check of the script holds this move:** the main session does it, and the reviewer of the change reads it. A question that he answered keeps the removed identifier in its `About` (see "Questions").

Arnaud may change anything at any time. The `domain-checker` changes nothing. No agent writes, changes or removes an `Arnaud:` line, a `History:` line or the part `## Validation`.

## Questions that concern every unit

A question about a general rule, one whose answer is the same for every unit, is asked once, in `docs/step-7/questions-for-arnaud.md`, before the sheets are drafted. It is never written again on each sheet. Examples of such questions: whether a value exactly on a printed limit is inside it; whether a printed blank must be filled when no sentence says so; whether a printed sub-step has its own tick.

On a unit sheet, a row that depends on such a question:

- carries `? (Qn)` where the answer goes, as any undecided value;
- its question Qn of the sheet has the line `- Waits for: F2`, where `F2` is the label of the question in `docs/step-7/questions-for-arnaud.md`. Its `Question` line says what the row needs, in one sentence.

Once Arnaud answers F2 there (his line `- Arnaud:` under the label is filled):

- `check` prints, for each question that waits for F2 and whose `? (Qn)` is still written in the sheet, an `info` line that says that F2 is answered;
- the row is then written with the value his answer gives, and the origin `ANSWER GENERAL F2`;
- a question of the sheet that waits for an answered general question counts as answered for `seal`, even with an empty `Arnaud:` line.

`ANSWER GENERAL F2` passes only when the file has a line that starts with `**F2.` or `- **F2.**`, and the first `- Arnaud:` line after it, before the next label or heading, holds his answer: not empty, and not only `?`. A label that the file lists as a bullet with no `Arnaud:` line (part 3 of the file) exists, so a question may wait for it, but it is never answered until the main session gives it an `Arnaud:` line. The word `GENERAL` is reserved: it is never a source key.

The rule of F2 was decided on 2026-12-07 by Arnaud's answer "Rule a" to F25, and it is now the sentence of REQUIREMENTS.md, line 127, "A printed limit is read as it is written: ">" or "<" leaves the number itself outside the limit, and "between", "min", "max" or "x to y" keep it inside.": a limit that waited for F2 and whose printed words are one of the forms that the sentence names (">", "<", "between", "min", "max", "x to y") is written by reading them as they are written, with the origin `ANSWER GENERAL F25` (the label of the answer that decides it; `ANSWER GENERAL F2` also passes the checker, and is not written any more). Any OTHER printed form of a limit ("+/-", "above", "at least", "should hold", a bare number and the others listed in [the check of 2026-12-07](../step-7/reviews/requirements-w11/check.md)) is not decided by that sentence: it stays a question of its sheet, and nobody reads it by guesswork. "min" in "5 min" is minutes, not a limit.

## Syntax of every sheet

### Lines and blocks

A sheet is a Markdown file made of blocks. A block is a heading, which carries an identifier for most kinds of blocks, followed by key lines. There are four kinds of lines and no other:

- an empty line;
- a heading;
- a key line: `- Key: value`; `- Key V1: value` when the key names a value (`Value`, `Label`, `Limit`), `- Option V1.a: value` for an option, `- Placeholder {name}: value` for a placeholder of an application text;
- a sub-line: two spaces, then `- Key: value`. It belongs to the key line above it. The only sub-line keys are `Origin`, `Hardware` and `Quote`.

One key is one line: a value is never continued on the next line. The keys of each block, their order and their grammar are in the tables at the end of this document. The script refuses anything else, so that nothing on a sheet escapes the reading. An empty part is written as its heading alone.

### Texts, `?` and `none`

- **A text a diver reads is between double quotes,** exactly as the application will show it in English.
- **A line holds at most one quoted string.** It runs from the first double quote of the line to the last one, and nothing follows it. A double quote inside a text needs no escape. Curly quotes are ordinary characters.
- **A quoted string is never empty**, in a text, an origin, an address, a printed line, a label or an option.
- **A question mark inside a quoted string is text.** Printed forms hold question marks ("Negative test ok? Turn off shearwater"), and so does REQUIREMENTS.md.
- **What is not decided is written `? (Qn)`,** the number of its question: `? (Q4)`. It is recognised only outside quoted strings. It replaces a whole value or one part of a value, for example the level of a limit. An agent never replaces it by a guess. It is replaced by a value only after its question is answered, and the value then has the origin `ANSWER Q4` (or `ANSWER GENERAL F2`, see above).
- **A text not drafted yet is `? (Qn)`,** never `"…"`: a quoted string that is only an ellipsis is refused.
- **A whole `? (Qn)` has no origin.** Nothing is decided, so nothing has a source yet; its question holds the quotes it rests on. A value of which only a part is `? (Qn)` keeps the origins of the parts that are decided.
- **`none` is a value.** It says that something was looked at and is absent. A key that the tables mark as required is never left out.
- **Numbers** are digits, then optionally a point and digits, with no zero at the end of the decimals and no zero in front of a whole number. With numbers invented for this example: `7`, `0.3`, `12.75`; never `.3`, `7.0`, `12.50`, `07`, a comma or a sign. A form that prints "12.50" is written `12.5`: the printed words stay in the `Printed limit` line.
- `Question`, `Why`, `What`, `Page` and `Placeholder`, `Shown` in a Text block of `app-texts.md`, and `Arnaud` hold free text in plain words. A question mark in them is text, and the rule of one quoted string does not apply to them. A `? (Qn)` written in `Why`, `What`, `Page`, `Placeholder` or such a `Shown` is still a question marker, wherever it stands in the line, between quotes included: the script checks that Qn exists and names the block, and `seal` refuses it. In a `Question` line `? (Q4)` is never read as a marker. In `Arnaud` and `History` lines, which hold his words, only `seal` reads it, and only outside his quoted words.

### Origins

Nothing is written in round brackets at the end of a value. The origin of a value is on sub-lines under the key it justifies, one line per origin:

```
- Value V1: battery B1, V, optional
  - Origin: REQ "The Sidewinder checklist gets a real field for the computer battery voltage (for statistics purposes). Ticking the box is mandatory and recording the measured voltage is optional."
```

The first word of an origin is one of five:

| Origin | Meaning | What the script checks |
|---|---|---|
| `REQ "<text>"` | A sentence, or several that follow each other, of REQUIREMENTS.md. At least a whole clause: 15 characters or more. | The text is found, character for character, in one line of REQUIREMENTS.md, and has 15 characters or more. |
| `ANSWER A25`, `ANSWER A26 b` | An answer of Arnaud recorded in the plan: its number, then its letter if it has one. | `docs/step-5/plan.md` holds, after the heading `## Answers from Arnaud`, a line that starts with `- **A25.`. With a letter: a line that starts with `- **A26.` and holds `(b)`, or a line that starts with `- **A26 (b).**`. |
| `ANSWER P30` | A proposed default of the plan, which Arnaud accepted. | The table "Proposed defaults" of the plan has a line that starts with `\| P30 \|`. |
| `ANSWER Q4` | His answer to a question of this sheet. | The block Q4 exists and its `Arnaud:` line is neither empty nor only `?`. |
| `ANSWER GENERAL F2` | His answer to a question of `docs/step-7/questions-for-arnaud.md`. | See "Questions that concern every unit". |
| `ANSWER R12 2026-12-08` | His words kept in the history of a block of this sheet. It is told from the form before by its date. | The block named (R12) has a `History:` line that starts with this date. |
| `ANSWER PROTEC "<text>"` | An answer of his recorded in the transcription of a source. | The text is found in the part `## Answers from Arnaud` of that transcription. |
| `PRINTED <address>` | Printed in a source document. | The address resolves (see "Source addresses"). |
| `MANUAL M1` | A sentence of a manual, kept in a Quote block. | The block M1 exists. |
| `PROPOSED` | New wording, or a proposal of the drafter. No source gives it. | Nothing: Arnaud accepts it or changes it. |

An origin says where a value comes from. Whether the source really says what the line says is checked by the `domain-checker` and by Arnaud, not by the script.

A short text that is not the text of a row (a document, a revision, a name, a title, a label, an option, the content of a printed table line, a text of `app-texts.md`) has its origin on sub-lines too. When it has no `PROPOSED` line, the script checks that the text equals the text of one of its `PRINTED` or `MANUAL` origins, or is found inside the quote of one of its `REQ` origins. When a printed text was changed, the line has `PROPOSED`, the `PRINTED` origin that shows the printed text, and the `REQ` or `ANSWER` origin that asks for the change: the script refuses `PROPOSED` with a `PRINTED` origin whose text differs and no `REQ` or `ANSWER` origin.

### Source addresses

A sheet copies its texts from the transcriptions, never from the PDF and never from memory. An address names a place in the transcription of a source. `<KEY>` is the key of a Source block. An item is a block `### S<digits>.<digits>` of the file named by the `Transcription:` line of that source; no other heading is an item.

| Address | What it names | Where the script looks |
|---|---|---|
| `PROTEC S1.2` | The whole text of an item. | The `- Text:` line of the item. |
| `KISS S2.4 part "<text>"` | A piece of the text of an item that a row, or an N block, stands for. Only on `Source` and `Item` lines. | The text must be found in the text of the item. |
| `FXCCR S1.4 sub "<text>"` | One sub-item of an item. | The text must equal one line of the `Sub-items` of the item. |
| `PROTEC S1.2 "<text>"` | A string printed somewhere in an item: a limit, a label beside a blank, a piece of its text named by an origin. | The text must be found in the block of the item. |
| `PROTEC header "<text>"` | A field of the top of the form. | The part `## Header fields`. |
| `SYMBIOS section "<title>"` | A printed section title, whole. | A heading line that starts with `## Section: `: the title is what follows, without a final ` (page …)` or ` (pages …)`. |
| `PROTEC table "<title>"` | A printed table with a title, or one of its cells. | A line that starts with `Table` and holds the title between double quotes. The table is the run of lines starting with `\|` that follows, after empty lines. Its separator lines are not cells. |
| `KISS other "<text>"` | Any other printed text: a title, a footer, a warning, a note. | The lines before the first `## Section:` heading, except `## Header fields`; the lines between a `## Section:` heading and its first item; the parts `## Printed calculations` and `## Other printed text`. |
| `M1` | A sentence of a manual. | The `Text` of the Quote block M1. |

One way only:

- `part` is written only on `Source` and `Item` lines, where it says which piece of an item a row or an N block stands for. Everywhere else (origins, `Quote` sub-lines, `Printed limit` and `Printed duration` lines) a piece of an item is cited with the item-string form `PROTEC S1.11 "<text>"`.
- A text printed in a table, title or cell, is cited with its `table` address. The script refuses a short text that equals a cell of a table of its source and is cited with another address.

A quoted string must be found character for character. Nothing is normalised, with two exceptions: the backticks of a transcription are removed before any comparison (the transcriptions use them only to keep Markdown from changing underscores and asterisks, and they are not printed, for example `docs/step-5/research/sidewinder/kiss-predive-checklist.md`, "Transcription conventions"); and the white space of a claim (see "Sources").

A piece of an item (`part`) is used when a row takes only some of the sentences of an item. What the rows leave out of an item is never silent: it is listed under "Source items that are not a row" with its own `part` address, and the script fails while a character of the item is on no row and in no such block. A `Source` line with an item-string or a `sub` address accounts for nothing of the item's own text: the item is still cited whole or by `part` pieces.

`docs/step-5/sidewinder-merge-worksheet.md` names the same items with another letter: its P1.2 is item S1.2 of the Protec sheet and its K1.13 is item S1.13 of the KISS checklist. A sheet writes them with the key of the source, as in the examples here: `PROTEC S1.2`, `KISS S1.13`.

### Identifiers

An identifier is a letter code and a number. Every block has one, except the head, the Model part and the Validation part, and the Source block, which is named by its key (a question about a source names the key in its `About`). In a unit sheet:

| Code | Block |
|---|---|
| `L` | List |
| `S` | Section. `S3`, never `L1.S3`: a section keeps its identifier if it moves to another list. An item of a transcription always has a point and follows a source key (`PROTEC S1.3`), so the two cannot be mixed up. |
| `R` | Row |
| `V` | Value. The options of a choice are `V3.a`, `V3.b`. |
| `Q` | Question |
| `O` | Hardware option |
| `B` | Battery |
| `W` | Worksheet |
| `C` | Column or line of a worksheet |
| `M` | Quote of a manual |
| `N` | Source item that is not a row |

`cell-types.md` uses `CT` (cell type), `LV` (level), `WD` (worksheet definition), `WP` (part of a worksheet definition) and `GR` (general rule). `app-texts.md` uses `TX`. Both also use `Q`. An answer in the chat about `LV3` or `TX7` can then not be taken for a row of a unit sheet.

Rules:

- An identifier is unique in its sheet. It is given once and never changes. It is never given again, also after its block was removed.
- A new block takes the next number of its kind, wherever it is placed. The order shown to the diver is the order in the file, never the order of the numbers.
- A value that moves to another row keeps its `V`. A row that moves keeps its `R`.
- The head of the sheet records the last number given of each kind (`Last numbers`) and every identifier that was removed (`Removed`). The script can then refuse a number that is used twice.
- A source key is three capital letters or more, letters only (`PROTEC`, `KISS`, `PREFLIGHT`), and never `GENERAL`, so that it cannot look like an identifier.
- In the shipped file, the identifier of a step or of a value is the identifier of the model, a point, and the `R` or `V`: `sidewinder.R12`, `sidewinder.V4`.

### The `Arnaud:` line and `History:`

Every block that Arnaud validates ends with an `Arnaud:` line.

- **A block is accepted only when its line is `ok` and a date:** `- Arnaud: ok (2026-12-08)` when he wrote it in the file, `- Arnaud: ok (chat, 2026-12-08)` when the main session copied an `ok` he gave in the chat for a block he named. A line that starts with `ok (` and does not have this form with a real date is refused.
- **Anything else on the line is an open answer:** a correction, a remark, a question back. It accepts nothing.
- **An empty line accepts nothing.** Silence is never an acceptance.
- **A block that still holds a `? (Qn)` cannot be accepted.**
- **Only the main session copies a chat answer onto the line,** word for word, between double quotes, followed by `(chat, 2026-12-08)`.
- **When an answered block changes,** for any reason, the main session first moves his words to a `History:` line of the block and empties the `Arnaud:` line. He says `ok` again on what he reads now. `History:` lines are never removed.

```
- History: 2026-12-08, the label was changed, Arnaud: "…"
- Arnaud:
```

A `History:` line is: the date of his words, a comma, what changed after them (free text without double quotes), a comma, `Arnaud:` and his words between double quotes. It comes before the `Arnaud:` line of its block.

What each `Arnaud:` line accepts: the keys of its own block. Two blocks accept more:

- **A list:** its title, its kind and the order of its rows. Its line is emptied when a row of the list is added, removed or moved.
- **A question:** its `Arnaud:` line holds his answer, in his words, not an `ok`. A question is answered when this line holds his answer (not empty and not only `?`), or when it waits for a general question that is answered, and no `? (Qn)` with its number is left in the sheet.

### Reading a sheet

A sheet is long: a printed step of one line can need twenty lines of keys. Arnaud may read a compact view instead:

```
python3 -I tools/content/sheet.py view docs/content/<sheet>.md <out.md>
```

`view` writes a Markdown file. Its first line says that it is generated and from which sheet. Per list, one table row per row of the sheet: the identifier (a sub-step is marked `↳` once per level under its step), the kind with its tick, role and hardware, the text with its source, what is typed (values, labels, options, columns filled), the limits and durations in plain words, the questions the row raises, and its `Arnaud:` line. Then each worksheet as a table whose columns are its columns, the source items that are not a row, and the questions in two parts: first the questions that are still open, each with its quotes, then the answered ones as a table with his answer. A question is still open there when it is not answered (see "The `Arnaud:` line and `History:`"): its `Arnaud:` line holds no answer and it does not wait for an answered general question, or a `? (Qn)` with its number is still written in a block of the sheet, his own lines included, as `seal` reads them. An answered question is one table line: its identifier, the blocks it is about and his answer; its text and its quotes stay in the sheet. The view holds nothing that is not in the sheet, with one exception: whether a general question that a question waits for is answered, and that answer, are read in `docs/step-7/questions-for-arnaud.md`, so `view` is run from the root of the repository, as `check` is. Nothing ever reads a view back, and an answer is always given on the sheet or in the chat by identifier. `view` refuses to write inside `docs/content/`, so that a view can never be taken for a sheet. The forms of version 3 are said in plain words: a unit by the setting ("in m or ft, as the Metric or Imperial setting says"), a duration in hours and minutes, the age of the cells ("not typed: the application shows the age of each cell from its installation date"), a limit whose side alone is decided ("? (Q91) when above … mV (exactly … mV: ? (Q90))"), a placeholder of the value of a header ("shows {V1}, the value of the header R4"), and a removed block in the `About` of an answered question ("R39 (removed)"). The view of `app-texts.md` has one table per part, `## Texts` then `## Interface texts` (or "None." when the part has no block), with the `Key` of each block in a column of its own; under a text of `## Interface texts`, each form of a plural or a select is on a line of its own, its argument, its selector and its words as the text writes them (`{count} other: <the words of that form>`).

## A unit sheet

The parts come in this order: the head, `## Sources`, `## Model`, the worksheets, the lists, `## Source items that are not a row`, `## Questions for Arnaud`, and `## Validation` once the sheet is sealed. The two parts before `## Validation` are always written, also when they are empty.

### Head

```
# Content sheet: Sidewinder

- Sheet: unit
- Format: 3
- Last numbers: L1 S1 R14 V3 Q5 O0 B1 W1 C4 M1 N2
- Removed: none
```

The heading is `# Content sheet: ` and the name of the model; for a fragment or a trial, words may follow. `Sheet` is `unit`, `cell types` or `application texts`. `Last numbers` gives every kind of the sheet, in the order of the table of identifiers, with `0` when none was given yet. `Removed` is `none` or the removed identifiers, separated by commas. A sheet without lists (`cell-types.md`, `app-texts.md`) also has `Version`, a whole number that starts at 1 and goes up by one each time the sealed sheet changes, as the `Version` of a list does. The head has no key that says whether the sheet is validated: only the part `## Validation` says it.

### Sources

One Source block per source document. The key in the heading is what the addresses cite.

```
## Sources

### Source PROTEC
- Document: "Protec Sidewinder Checklist (Adapted from Edd Sorenson)"
  - Origin: PRINTED PROTEC other "Protec Sidewinder Checklist (Adapted from Edd Sorenson)"
- Revision: none printed
- File: input_data/checklists_templates/Sidewinder Checklist v4.pdf
- Transcription: docs/step-1/templates/sidewinder.md
- Arnaud:

### Source KISS
- Document: ? (Q3)
- Revision: "MSL 72.161 Jetsam/Orca Spirit manual R.5"
  - Origin: PRINTED KISS other "MSL 72.161 Jetsam/Orca Spirit manual R.5"
- Address: https://www.kissrebreathers.com/_files/ugd/813ebd_201f8e67b65d4ed59bc9d910ecf28a0b.pdf
- SHA-256: f9688b000549637f8033f3def4219fce0762538802ba2c619b91efa56317264f
- Transcription: docs/step-5/research/sidewinder/kiss-predive-checklist.md
- Arnaud:
```

- `Document` and `Revision` are what the "About" tab of a checklist shows (REQUIREMENTS.md: "That tab also names the manufacturer's document and revision the checklist was made from."). They are texts a diver reads, so the block has an `Arnaud:` line. `Revision` is a quoted text with its origin, `none printed`, or `? (Qn)`. `none printed` is not a text: what the tab shows then is a text of `app-texts.md`. A document that prints no title has `Document: ? (Qn)`.
- A document that is in the repository has `File`. A document that is not has `Address` and `SHA-256` in its place, as the evidence files of step 3 do.
- **A source counts as present when its transcription is in the repository.** `Transcription` is required, except on a source with `Address` and `SHA-256` that has no transcription: a manual of which only some sentences were verified. Such a source has no `Transcription` line. No address can cite its items: only its Quote blocks are cited (`M1`, `MANUAL M1`).

One Quote block per sentence of a manual that the sheet uses and that is not an item of a transcription:

```
### Quote M1
- From: KISS
- Page: PDF page …
- Text: "(Longer is not necessary and will damage the diaphragm.)"
- Evidence: claims sidewinder
```

`Evidence` says what the text is checked against:

- `claims <slug>`: the verified claims of `docs/step-3/evidence/claims.json`. The script looks in the entry whose `slug` is given, among the `result.claims` whose `quote_found` is true, for a `quote` that contains the text. For this evidence only, every run of white space, line feeds included, counts as one space, in the text and in the quote; nothing else is normalised. It prints the `source_id` and the `locator` of the claim it found, for the `domain-checker` to compare with `From` and `Page`.
- `transcription`: the text is found, character for character, in the transcription of the source named by `From`. A source without transcription uses `claims`.

A Quote block has no `Arnaud:` line: he validates the row that shows the sentence, or the line whose origin it is.

### Model

```
## Model
- Id: o2ptima-cm
- Name: "O2ptima CM"
  - Origin: REQ "The O2ptima CM exists with 3 or 4 cells: we support both, as both exist in the real world."
- Cells allowed: … , …
  - Origin: REQ "The user chooses 3 or 4 cells when creating the unit, and with 4 the checklist shows a fourth millivolt blank."
- Cells by default: ? (Q1)
- Arnaud:

### Option O1
- Name: ? (Q2)
- Arnaud:

### Battery B1
- Name: ? (Q2)
- Arnaud:
```

- `Id` is permanent: small ASCII letters, digits and hyphens, starting with a letter. It is never shown to the diver.
- `Cells allowed` lists the numbers of cells a unit of this model may have. `Cells by default` is one of them.
- An Option block is one piece of hardware that a unit has or has not. Its name is read by the diver when a unit is created. `Hardware` lines cite it.
- A Battery block is one battery of the unit (REQUIREMENTS.md: "A battery has no identity: a series of voltages per battery of the unit is enough."). A battery value cites it, so that the same battery read in two lists, or on two rows of one list, is one series.

### Worksheets

A worksheet is a table in which the application computes or compares (REQUIREMENTS.md: "Two checklists of `input_data` contain a calculation: the Sidewinder, with this linearity worksheet, and the FX CCR, with two tables that compare expected and measured values"). **Every other printed table is written as the values of its step,** each with its label. A table is then written in one way only.

```
## Worksheet W1
- Title: "Linearity Worksheet"
  - Origin: PRINTED PROTEC table "Linearity Worksheet"
- Definition: WD1
- Arnaud:

### Column C1
- Label: "MV"
  - Origin: PRINTED PROTEC table "Linearity Worksheet"
- Part: WP1
  - Origin: ANSWER PROTEC "Column 1 and 3 are milliVolts read on the dive computer."
- Arnaud:
```

- `Definition` is the identifier of a worksheet definition of `cell-types.md` (the linearity worksheet), or `printed table` for a table that only this unit has.
- There is one Column block per column or per line of the table: the direction that is not the cells. The block is called Column in both cases. The headers of the cell direction (for example "S1", "S2", "S3") are not written: the number of cells comes from the unit.
- `Label` is what the diver reads. With a `PRINTED` origin that is a `table` address, the script checks that the label equals the title or one cell of that table.
- With a definition, each column names the part of the definition it shows: `Part: WP1`. What the part holds and how it is computed is in `cell-types.md`, once.
- With `printed table`, each column defines itself with the keys of a part (`Filled`, `Content`, `Holds`, `Formula`, `Shown`, `Printed limit`, `Limit`, see "The cell types sheet"). A line that the form prints already filled is `Filled: printed`, and its `Content` is the printed text, quoted, with its `PRINTED` origin: a `table` address, so the script checks it against a cell of the table.
- **With a definition, a column may also carry limits of its own** on the part it shows: a range that the form or the manufacturer's manual of this unit gives for that column, while the definition belongs to every unit (decision D47 (8), (9)). Its `Limit` lines and `Printed limit` lines come after `Part`, as in a column of a printed table, and each `Limit` has its origin (`PRINTED`, `MANUAL`, `ANSWER`, `REQ`, `PROPOSED`). The column may have them only where the diver fills the part: its `Part` and the `Definition` of its worksheet are decided, and the part is `Filled: by the diver` in `cell-types.md` (check 33, `column-limit`). Their unit is the unit of the `Holds` of that part (check 29, `limit-unit`). The levels of the cell type still apply to the same reading; the rules keep the most conservative of the two (REQUIREMENTS.md: "When a checklist gives its own range for a value and the cell type has its own levels, the most conservative of the two applies."). A sentence of a manual that shows the range to the diver is a `note` row with `Parent`, as for any sentence of a manual.

  ```
  ### Column C90
  - Label: none
  - Part: WP90
    - Origin: PROPOSED
  - Limit: ? (Q91) when at ? (Q90) or above … mV
    - Origin: MANUAL M90
  - Arnaud:
  ```

  The identifiers are invented, and the level is the mark of a question: an example never shows the level of a range of a manual, which only Arnaud decides.
- **The printed limit of a worksheet line is written in the worksheet, never on a step row:** in its Column block, followed by the `Limit` lines of that column; or, when it compares two columns, in the Worksheet block, followed by the `Rule` lines that compare them. The script refuses a `Printed limit` on a row that has `Value: none` and a `Fills` line.
- A linearity that no form prints (REQUIREMENTS.md: "Where both readings exist, the linearity is computed.") is a Worksheet block whose labels have the origin `PROPOSED`.
- `Shows` names a text of `app-texts.md` shown with the worksheet, for example a warning.

A step says which columns are filled at that step with `Fills` (see "Rows"). The numbers are then not written again as values.

### Lists

A unit has one or several lists, in the order in which the application shows them (default P22 of the plan).

```
## List L1
- Title: ? (Q4)
- Kind: checklist
- Version: 1
- Made from: PROTEC, KISS
- Arnaud:
```

- `Kind` is `checklist` or `reminder`.
- `Version` is our own version of the list, a whole number that starts at 1 (REQUIREMENTS.md: "Versions are our own for every checklist: we do not use the manufacturer's versioning."). It goes up by one each time a sealed list changes (see "Changing a sealed sheet").
- `Made from` lists the sources that the "About" tab names.
- A `reminder` list also has `Shown after`: the lists it follows, separated by commas, or `? (Qn)`.

**A reminder list is text only** (REQUIREMENTS.md: "A reminder list is text only in the first version: it has no ticks and nothing is recorded for it."). Each of its rows is a `reminder`, a `note` or a `sub-step`. None carries `Step`, `Role`, `Value`, `Label`, `Option`, `Printed limit`, `Limit`, `Rule`, `Printed duration`, `Duration` or `Fills`: a limit or a duration printed there stays in the text.

### Sections

Every list has at least one section. A list whose source prints no section title has one section with `Title: none`: `none` is the only title that is not a quoted text. **A list made of one titled printed section** carries the printed title on the list, and its one section has `Title: none`: the script refuses a one-section list whose section repeats the title of the list.

```
### Section S1
- Title: none
- Arnaud:
```

### Rows

One block per row, in the order of the list. Examples:

```
#### R2
- Kind: step
- Text: "Check voltage of computer battery (>1.25V)"
- Source: as printed, PROTEC S1.2
- Step: mandatory
- Value V1: battery B1, V, optional
  - Origin: REQ "The Sidewinder checklist gets a real field for the computer battery voltage (for statistics purposes). Ticking the box is mandatory and recording the measured voltage is optional."
- Label V1: ? (Q1)
- Printed limit: PROTEC S1.2 "(>1.25V)"
- Limit V1: ? (Q1) when ? (Q1) … V
  - Origin: PRINTED PROTEC S1.2 "(>1.25V)"
- Duration: none
- Hardware: always
- Arnaud:

#### R11
- Kind: step
- Text: "Perform negative check on air (should hold .18/.19)"
- Source: as printed, PROTEC S1.11
- Step: mandatory
- Role: negative check
  - Origin: PRINTED PROTEC S1.11 "Perform negative check on air"
- Value: ? (Q3)
- Printed limit: PROTEC S1.11 "(should hold .18/.19)"
- Limit: ? (Q3)
- Duration: … s, maximum, keep going no
  - Origin: REQ "Its timer stops at 60 seconds, with no possibility to keep going, and the application shows that sentence."
  - Origin: MANUAL M1
- Hardware: always
- Arnaud:

#### R12
- Kind: note
- Parent: R11
- Text: "(Longer is not necessary and will damage the diaphragm.)"
- Source: as printed, M1
- Why: shown with the timer of the negative check
  - Origin: REQ "Its timer stops at 60 seconds, with no possibility to keep going, and the application shows that sentence."
- Arnaud:
```

#### Kinds of rows

| `Kind` | What it is |
|---|---|
| `step` | A step with a tick (REQUIREMENTS.md: "every step of a checklist becomes a tick in the application, also when the paper form prints no tick box"). |
| `sub-step` | A line printed under a step, a reminder or another sub-step (REQUIREMENTS.md: "They are shown under their step."). It names the row above it with `Parent`. |
| `note` | Printed text that is not a step (REQUIREMENTS.md, "Printed notes"), or a sentence shown with a row and not printed under it, such as a sentence of a manual. With `Parent`, it is shown with that row. |
| `reminder` | A step shown without a tick (REQUIREMENTS.md: "A reminder that is one step inside a checklist, such as the FX CCR pre-jump drill, is shown in place, without a tick."). Every step of a reminder list is a `reminder`. |
| `header` | A field of the top of the form. It is written under the list, before its first section. |
| `worksheet` | The place where a whole worksheet is shown. It has no text of its own: `Worksheet: W1`. |

`Kind` may be `? (Qn)` while the kind of a row is not decided. Such a row has none of the keys of a tick, of a header or of a worksheet row.

One way only:

- **A line printed under a step or a sub-step is a `sub-step`,** never a `note` with `Parent`. A row that cites a `sub` address is a `sub-step`.
- **A row whose kind needs a reason has a `Why`:** a `reminder` row in a `checklist` list, and a `note` that cites an item of a transcription, have a `Why` with the origin that makes them so. `Kind` never has an origin.

`Parent` names a row that comes before in the same section. The parent of a `sub-step` may be a `step`, a `reminder`, a `note` or another `sub-step`.

A `header` row has `Field`: `diver`, `date`, `location` or `buddy` for the four fields that the application keeps for every checklist (REQUIREMENTS.md: "pre-fill user data (name, date, time)"; ""Dive Location" and "Dive Buddy" are optional fields that any checklist can have"), or `other`. With `other` the row has one `Value` line. The `Text` of a header row is its label. A header field that a second source prints for the same field is `merged` on the header row once Arnaud said so (see "Text and source"), and an N block with `Kept: ? (Qn)` until then.

#### Text and source

`Text` is what the diver reads, or `? (Qn)` while it is not drafted. `Source` says where it comes from: one `Source` line per item the row stands for, each with a status.

| `Source` | Meaning | The script |
|---|---|---|
| `as printed, <address>` | The text of the row is the text of this address. | Compares the two, character for character. |
| `changed, <address>` | The row stands for this item, and its words come from it, with a difference: a corrected spelling, another style, an adapted word. | Asks for a `Printed` line and a `Why`. |
| `merged, <address>` | This item is the same step as the row, and the row keeps the words of another item. | Asks for a `Printed` line and a `Why` whose origin is a `REQ` or an `ANSWER`: two steps of two documents are the same step only where Arnaud said so. |
| `? (Qn), <address>` | The row stands for this item, and how (as printed, changed or merged) is not decided, for example a merge proposed to Arnaud. | Asks for a `Printed` line after a whole item. |
| `new` | The row comes from no source item. | Asks for a `Why`. No other `Source` line is allowed. |

- A row has at most one `as printed` line. A row that merges two documents keeps one `as printed` line, so the words kept from one document are still compared with it.
- **`changed` against `new`:** a source item written again in other words is `changed`, however different the words. `new` is for a row that no source item stands behind, for example a step that REQUIREMENTS.md adds. **A Quote block is cited `as printed` only:** a row whose words are new and whose content comes from a sentence of a manual is `new`, with a `Why` whose origins are the `REQ` that asks for the row and the `MANUAL` origin of the sentence.
- After a `changed`, `merged` or `? (Qn)` line that cites a whole item comes a `Printed` line with the same address and the printed text, so that Arnaud reads both texts. With another form of address the printed text is already in the address.
- `Why` says in plain words what differs, or why the row exists. Its origins are the sentence of REQUIREMENTS.md or the answer that asks for it; if there is none, `PROPOSED`. Every difference and all new wording is a proposal for Arnaud.
- A row that takes only some sentences of an item cites them with `part`. The status is still `as printed`, `changed`, `merged` or `? (Qn)`.

```
- Source: changed, PROTEC S1.1
- Printed: PROTEC S1.1 "Turn on computer, note millivolts and fill in coloumn 1 and 2 of Linearity Worksheet"
- Why: spelling of "coloumn"
  - Origin: REQ "the spelling mistakes of the paper forms are corrected."
```

A row is at the place its source gives it. When it is not, it says so with `Place: moved` and the origin of the move, or `Place: ? (Qn)`. The script checks, for each source of a list, that the rows without a `Place` line follow the order of the items of that source (default P13 of the plan: "A line is split or moved only by a decision of Arnaud on the content sheet.").

#### Blanks in a sentence

Many items are sentences with blanks to fill. In `Text`, a blank is a placeholder between braces that names a value of the row:

```
- Text: "The battery voltage on my computer is {V7}."
- Source: as printed, KISS S1.13
```

The transcription has `The battery voltage on my computer is ________.`, and the two are equal for the script. The comparison of an `as printed` text is exactly this:

1. The backticks of the transcription are removed.
2. Each run of underscores of the printed text matches the next placeholder of `Text`. There are as many placeholders as runs.
3. Every other character must be the same. Nothing else is normalised.

- `{V7}` is a value of the row. A value that is `per cell` is always written with its cell: `{V7.2}` is the second cell, in the order of the dive computer; `{V7}` alone is refused for it, and `{V7.2}` is refused for a value that is not `per cell`. `{C1}` and `{C1.2}` are the same for a worksheet column that the row fills.
- **A printed blank is a placeholder in the `Text` of the row that prints it.** A value has a field of its own, with no placeholder, only when no printed blank stands for it. One exception: a value `filled by the application` (the age of the cells) is shown in a field under the sentence, never inside it, also where a printed blank stands for it (decision D47 (7)); the `Text` of its row then does not hold that blank, and the row is `changed`, with the `Printed` line that keeps the printed words. A placeholder of such a value is refused (check 18, `filled-by-application`). Blanks printed on a line under a step (a sub-step) are placeholders of that sub-step that name values of the step.
- A placeholder may be written more than once when several printed blanks are one value that is not `per cell` (the two words of a printed choice).
- In a `sub-step`, a placeholder may name a value of a row above it, through `Parent`.
- **Any row may name the value of a header row of the same list** (decision D47 (2)): the header field and the step then show one value, typed once. A step whose printed blank is that header field writes `Value: none` with the origin that says so (check 23), and its placeholder names the value of the header: `- Text: "… {V1}"`, where `…` stands for the words of the row and `V1` is the `Value` of a header row of its list. A value of a header of another list, or of any other row, is refused (check 18).
- A text made of several printed cells (the transcriptions write the cell boundary as ` | `) is written cell by cell, one `Text` line per cell, in order. The script joins the lines with ` | ` before it compares.

The format does not decide whether the application shows a field inside the sentence or under it, nor where a field of a cell that the form does not print (a fourth cell when the form prints three blanks) stands: that is a question for Arnaud on the sheet.

#### Step and role

`Step` is `mandatory` or `optional` (REQUIREMENTS.md: "a checklist can be completed with a step left unanswered if and only if that step is marked optional"; "A step that is not optional cannot be skipped."). `mandatory` is the general case and needs no origin. `optional` needs one.

`Role` marks a step to which REQUIREMENTS.md gives a behaviour of its own. It has an origin.

| `Role` | The behaviour, in REQUIREMENTS.md |
|---|---|
| `negative check` | "the default is 60 seconds for the negative check, as a maximum" |
| `positive check` | "We can offer to redo the positive check"; "on every checklist that has a positive check" |
| `pre-breathe` | "The step can stay unticked when the checklist is completed" |

`Step` always says how the tick behaves: a row with `Role: pre-breathe` has `Step: optional` (or `? (Qn)`), since the sentence of its role is that its tick may stay empty; the script refuses `Step: mandatory` with that role.

A row has no `Role` line, or one line per role: a step that holds two tests has two. The format has no link between a row where a test starts and a later row where it is confirmed: each row is written for itself, and the link is a question for Arnaud.

#### Values and their limits

`Value: none` says that the step has no value of its own: it is a tick only, or a tick with worksheet columns when it has a `Fills` line. `Value: none` has an origin when an item it cites has values to write (check 23). Otherwise the row has one `Value` line per value, each with a permanent identifier.

**The lines of one value follow it, in this order:** its `Value` line, its `Label` line, its `Option` lines, then its limits: its `Limit` lines that no printed limit gives, and each `Printed limit` line that judges it, directly followed by the `Limit` lines of this value that decide it. Then the next value. After the last value come the printed limits that judge no typed number, each followed by its one `Limit` line without identifier, then the `Rule` lines.

```
- Value V1: <type>, <unit>, <required | optional>
- Label V1: <quoted text | none>
- Printed limit: <address>
- Limit V1: <level> when <word> <number> <unit>
- Value V2: <type>, <unit>, <required | optional>, per cell
- Label V2: <quoted text | none>
- Limit V2: none
- Printed limit: <address>
- Limit: none
```

| Type | Answer type of the plan ("Data model") | Unit |
|---|---|---|
| `number` | number with a unit | one of the list below, or `none` |
| `choice` | choice | `none` |
| `text` | text | `none` |
| `date` | date | `none` |
| `cell millivolts in air`, `cell millivolts in oxygen` | cell value | `mV` |
| `battery B1` | battery value, for the battery B1 of the Model part | `V` or `%` |
| `hours and minutes` | a duration typed in hours and minutes (Arnaud's answer Q19 (a) of the Sidewinder sheet; decision D47 (5)) | `none` |
| `cell age from installation` | the age of each cell from its installation date, shown by the application, never typed (decision D47 (6)) | `months` or `years` |
| any type with `per cell` | cell value | as above |
| `Value: none`, no `Fills` line | tick | |
| a `Fills` line, with `Value: none` or with values | worksheet, beside the values if any | |

- **`per cell`** means one value per cell of the unit, in the order of the dive computer (REQUIREMENTS.md: "The cells are entered in the order of the dive computer."). The number of cells comes from the unit, never from the sheet. The two millivolt types and `cell age from installation` are always `per cell`. `number` and `date` may be. `choice`, `text`, `battery` and `hours and minutes` never are.
- **`required` or `optional`** is about the value. It is separate from `Step`, which is about the tick. A `required` value belongs to its step: it is asked when the step is marked as passed. On an optional step that is failed, skipped or left unanswered, no value is asked (decision D46 (a); Arnaud's answer Q43 of the Sidewinder sheet; REQUIREMENTS.md, line 84: "A mandatory value of an optional step is needed only when the step is ticked."). On a MANDATORY step it is also asked when the step is marked as failed: line 84 exempts an optional step only, and line 99 says of the millivolts that "a tick is not enough, the value must be written" (decision D63 (a)); an abort is never refused.
- **`filled by the application`** takes the place of `required` or `optional` on a `cell age from installation`, and only there: the application shows the age of each cell under the row, from the installation date of the cell, and the diver types nothing (Arnaud's answer Q11 of the Sidewinder sheet; decision D47 (6), (7)). It is never required. Its limits are `none` or `? (Qn)` (check 29, `number-limit`): the age is judged by the levels of quantity `age from installation` of the cell types, never a second time. Example: `- Value V5: cell age from installation, months, filled by the application, per cell`.
- **`hours and minutes`** is a duration typed as hours and minutes, with no unit of the list (`none`) (Arnaud's answer Q19 (a) of the Sidewinder sheet: "duration in hours and minutes"; decision D47 (5)): `- Value V15: hours and minutes, none, optional`. Its limits are `none` or `? (Qn)` (check 29, `number-limit`).
- **The units** are a closed list. A unit that is not on it is written `? (Qn)`; the list grows only with a new version of this format.
- **A unit that follows the Metric or Imperial setting** is one of the two words of the second table below, in place of a unit, on a value of type `number` only (decision D47 (2) to (4)). The application shows and types the number in the unit of the setting. These words are never written in a limit, a level, a part, a general rule or a tolerance (check 4, `grammar`). **A limit of such a value is `none` or `? (Qn)`, and nothing else** (decision D50 (a)): a limit in a unit of the list is refused (check 29, `limit-unit`), and a limit with a number whose unit is `? (Qn)` is refused too (check 29, `setting-limit`), since no answer could ever be written in place of that unit. Example: `- Value V1: number, m or ft, required`.

| Unit | A sentence of REQUIREMENTS.md that uses it |
|---|---|
| `mV` | "mV in air: below 10 mV is an info" |
| `V` | "it is 2.6 V (checklist), not 2.5 V (sensor manual)" |
| `bar` | "In the first version every pressure is typed and shown in bar"; "PO2 is always in bar" |
| `%` | "The coefficient is shown as a percentage with 2 decimals" |
| `s` | "negative check for 30 seconds" |
| `min` | "pre-breathe for 5 minutes" |
| `h` | "The offer appears after 6 hours by default" |
| `months` | "The limit is 12 months from the date of installation by default" |
| `years` | "we start with a 5 year limit" |

| Unit by the setting | Metric | Imperial | Its source |
|---|---|---|---|
| `m or ft` | m | ft | REQUIREMENTS.md, line 37: "the Imperial setting only changes depths to feet and weights to pounds (lb)" |
| `kg or lb` | kg | lb | REQUIREMENTS.md, line 37: "the Imperial setting only changes depths to feet and weights to pounds (lb)", since Arnaud's yes to W9 (a) of [docs/step-7/questions-for-arnaud.md](../step-7/questions-for-arnaud.md) on 2026-12-07, which follows his answer Q9 (a) of the Sidewinder sheet, "by the Metric/Imperial setting", for the weight (decision D46 (h)) |

The application shows each of these values in the unit of the column of the setting, and the shipped file carries the word `depth` or `weight` for it, never a unit (docs/step-7/checklist-format.md, "Values": the same table).

Each value has a `Label` line: the text the diver reads beside the field, with its origin, `none` when the field has no label of its own, or `? (Qn)`. A header row has no `Label` line: its `Text` is the label. A `choice` has one `Option` line per option, each a quoted text with its origin, or `? (Qn)`:

```
- Value V3: choice, none, ? (Q2)
  - Origin: PROPOSED
- Label V3: none
- Option V3.a: ? (Q2)
- Option V3.b: ? (Q2)
- Limit V3: none
```

#### Limits

The printed words and the machine form are two lines.

`Printed limit` keeps what the form prints, with its address. It is checked against the transcription. It is written also when no machine limit follows.

`Limit` is what the application applies. It names the value it judges and says, in plain words, which values raise the level:

```
- Limit V1: <level> when <word> <number> <unit>
- Limit V1: <level> when more than <number> <unit> from <number> <unit>
- Limit V1: <level> when <number> <unit> or more from <number> <unit>
```

| Word | The level is raised when the value is |
|---|---|
| `below` | smaller than the number. The number itself does not raise it. |
| `at or below` | smaller than the number, or equal to it. |
| `above` | larger than the number. The number itself does not raise it. |
| `at or above` | larger than the number, or equal to it. |
| `at ? (Qn) or below` | smaller than the number; whether the number itself raises it is the question Qn. |
| `at ? (Qn) or above` | larger than the number; whether the number itself raises it is the question Qn. |

The two last words decide the side of a limit while the value exactly on its number stays a question (decision D47 (10)): an answer or a source that says "above …" without saying whether the number itself is inside. Writing the whole word `? (Qn)` would leave the side open too, and nothing would be judged. Example: `- Limit V1: ? (Q91) when at ? (Q90) or above … mV` (invented questions; the level of a range of a manual is never shown in an example). A `Rule` has no such word.
- The level is `info`, `warning` or `critical` (REQUIREMENTS.md: "there are three levels, info (in blue for example), warning (in orange) and critical warning (in red)").
- A range is two lines, one per end. Each end then has its own word and its own origin.
- **A centre and a tolerance printed as such** ("9.5 ± 0.5 bar") is one line, so that the two numbers on the sheet are the two printed numbers: `<level> when more than <tolerance> from <centre>` (a value exactly at the tolerance is inside), or `<level> when <tolerance> or more from <centre>` (a value exactly at the tolerance raises the level). The two units are the unit of the value. While the choice of the two is not decided, it is `? (Qn)`: `<level> when ? (Q4) <tolerance> from <centre>`. Nothing is computed from the printed numbers.
- **The unit of a limit is the unit of what it judges** (decision D47 (12); check 29, `limit-unit`): the unit of its value, of the `Holds` of its part or column, or, on a column that shows a part, of the `Holds` of that part in `cell-types.md`. On a value or a part without unit (`none`), or whose unit follows the setting, a limit in a unit of the list is refused. A limit with a number on a value of type `choice`, `text`, `date`, `hours and minutes` or `cell age from installation`, whose values hold no number that a limit judges, is refused (check 29, `number-limit`): their limits are `none` or `? (Qn)`. So is a limit with a number on a value whose unit follows the setting (check 29, `setting-limit`).
- **A limit printed in two units** is written in the unit of its value. The other printed figure stays in the text of the `Printed limit` line. If no sentence of REQUIREMENTS.md or of a source converts one unit into the other, the limit is `? (Qn)`.
- **The drafter never turns a printed limit round by guessing.** A form prints a sign or a word beside a number, for example "(>1.25V)". The machine form needs the side that raises the level. If no source says which values raise the level, or whether the printed number itself does, that part is `? (Qn)`. A question about the side of every printed limit is a general question (see "Questions that concern every unit").
- Each part of the line may be `? (Qn)`: the level, the word, the number, the unit.
- **`none` is a decision and is written.** Every value has at least one `Limit` line: `- Limit V2: none` when it has no limit. A row with `Value: none` or `Value: ? (Qn)` has one `- Limit: none` or `- Limit: ? (Qn)`, or, when it has `Printed limit` lines, exactly one such line directly after each of them.
- **Every `Printed limit` line is directly followed by its own decision lines,** so that the limit of another value can never stand for it: on a row, `Limit` lines of the value it judges, or one `Limit` line without identifier; in a Column block, `Limit` lines of the column; in a Worksheet block, `Rule` lines. A decision that is `none`, after a printed limit, has an origin: the printed limit then stays a text to confirm.
- **A printed limit that is not about a typed number** (a colour, a word, a state: "Yellow- … Red- …") keeps its `Printed limit` line and gets `Limit: none` with its origin, or `Limit: ? (Qn)`, without a value identifier, also on a row that has values. A level raised by a choice of the diver has no form in this version.
- `none` means no limit of this checklist. The levels of the cell type still apply to a cell value (REQUIREMENTS.md: "When a checklist gives its own range for a value and the cell type has its own levels, the most conservative of the two applies.").
- A `Limit` line without identifier on a row that has values exists only directly after a `Printed limit` line.

#### Rule between two answers

For a comparison of two values of the same run (plan, "Data model"):

```
- Rule: <level> when <identifier> <word> <identifier>
- Rule: <level> when <identifier> more than <number> <unit> from <identifier>
- Rule: <level> when <identifier> <number> <unit> or more from <identifier>
```

The words are those of a limit; the first identifier is compared with the second. The two last forms are a tolerance: the level is raised when the two differ by more than the number, or by the number or more; while that choice is not decided it is `? (Qn)` in place of `more than`, as for a limit. The identifiers are values, or columns of one worksheet. A rule on values is written on the row of the value named first, after the limits; a rule on columns in its Worksheet block, after the `Printed limit` line it decides when the form prints it. Every rule has an origin, unless it is a whole `? (Qn)`. Each part may be `? (Qn)`.

#### Durations

`Printed duration` keeps what the form prints, like `Printed limit`. `Duration` is what the application applies:

```
- Duration: <number> <s | min>, <minimum | maximum>, keep going <yes | no>
- Duration: default, keep going <yes | no>
- Duration: none
```

- `minimum`: the test lasts at least this long. `maximum`: the timer stops at this value.
- `keep going` says whether the diver may let the timer run on. **A maximum never offers it** (REQUIREMENTS.md: "Where a duration is a maximum, the possibility to keep going is not offered."): the script refuses `maximum, keep going yes`.
- **`default` is the general rule, and is written only so.** When the duration comes from the general rule (REQUIREMENTS.md: "When neither the checklist nor the manufacturer's manual gives a duration for the negative or the positive check, the default is …"), the row writes `default`, never the number. `default` carries no number and no kind: both are written once, in the general rule of `cell-types.md` whose `Default for` is the role of the row. It is allowed only on a row whose `Role` is `negative check` or `positive check`. When that general rule is a maximum, the script refuses `keep going yes`. A duration that a form, a manual or Arnaud gives for this unit is written with its number and that origin.
- The origin says where the duration comes from: `PRINTED` (the form), `MANUAL`, `REQ` or `ANSWER` (Arnaud), `PROPOSED`.
- Each part may be `? (Qn)`.
- A row has one `Duration` line. A row with several roles may have one `Duration` line per role instead: each then ends with `, for <role>`. A row with one `Duration` line never ends it with `, for <role>`.
- `Duration: none` needs an origin when the row has a `Printed duration` line.
- A printed minimum with a timer of another length (the form prints "1 minute min" and Arnaud gives a timer of another length): `Printed duration` keeps the printed words, `Duration` is the timer the application runs, with the origin that gives it.

#### Hardware

`Hardware` says for which units the row exists: `always`, the identifier of an option (`O1`), or `not O1`. It is checked against the Option blocks.

The same key, as a sub-line, limits one value or one limit to an option:

```
- Limit V2: ? (Q6) when ? (Q6) … V
  - Hardware: O1
  - Origin: PRINTED REVO S2.7 "(>1.25V/3.30V, >6.5V**)"
```

A step of which only a part of the text depends on the hardware cannot be written: splitting it is a decision of Arnaud, so its `Hardware` is `? (Qn)`. On a row that is not a `step`, `Hardware` may be left out: the row then follows its parent, or is `always`.

#### What a step always says

**On every `step` row, `Step`, `Value`, `Limit`, `Duration` and `Hardware` are always written.** A missing limit and a decided "no limit" must not look the same, because Arnaud validates what he sees.

The script also reads, in the transcription of every item that a step cites, the lines `Printed limits`, `Printed durations` and `Values to write`. Each printed limit must have its `Printed limit` line, each printed duration its `Printed duration` line, and an item that has values to write must have a value, a `Fills` line or a `Value: none` with its origin (see checks 21 to 23).

#### Sub-steps

Whether a sub-step has its own tick is not decided: REQUIREMENTS.md only says "They are shown under their step." The format carries both outcomes. On a `sub-step` whose top parent is a `step`, `Step` is:

- `none`: the sub-step is text under its step and has no tick;
- `mandatory` or `optional`: it has its own tick;
- `? (Qn)`: not decided.

**One rule for a value, a limit, a rule, a duration or a role printed inside a sub-item: it is written on the row that holds the tick.** Start from the row where it is printed and go up through `Parent` to the first row whose `Step` is `mandatory` or `optional`. A sub-step whose `Step` is `none` or `? (Qn)` therefore carries no `Role`, `Value`, `Label`, `Option`, `Printed limit`, `Limit`, `Rule`, `Printed duration` or `Duration` line. The `Printed limit` and `Printed duration` lines of the step keep the printed words, and the same words are in the text of the sub-step row, so their place is not lost. A sub-step with its own tick is written like a step.

A sub-step may carry `Fills`, with or without its own tick: it says at which line the diver fills the columns (for example the sub-step "Record mV & PO2 readings in air"), and needs no tick.

#### Worksheet columns and application texts

- `Fills: W1 C1, C2` names a worksheet and the columns of it that are filled at this row, by the diver or by the application (REQUIREMENTS.md: "The worksheet needs to be shown at the relevant steps of the checklist: it cannot be filled in one go."). A row that fills two worksheets has two `Fills` lines, one per worksheet. The row then has no `Value` line for these numbers: a step that only fills columns has `Value: none`, `Limit: none` and its `Fills` lines.
- A `worksheet` row only marks where the whole table is shown. A list may have none.
- `Shows: TX4` names a text of `app-texts.md` that the application shows with the row, for example a warning. A sentence of a source shown with a row is a `note` row with `Parent`, as R12 above.
- `Questions: Q3, Q7` lists the questions about the row that no `? (Qn)` of the row shows, for example whether the row is kept or merged, or its words. A question that a value of the row waits for is a `? (Qn)` in that place, and is not listed again in `Questions`: the script refuses a question named by both. Every block with an `Arnaud:` line may have this key.

### Source items that are not a row

Every item of every source is accounted for: it is a row, it is merged into a row, or it is listed here. So is every header field, every sub-item of an item that a row cites, and every piece of an item that the rows leave out. Nothing is dropped silently.

```
## Source items that are not a row

### N1
- Item: KISS header "PLANNED DEPTH:"
- Kept: ? (Q9)
- Arnaud:
```

`Item` is an address. When it is a whole item, a `Printed` line follows, as in a row. `Kept` is `? (Qn)`, or `no` with the origin that decides it, a `REQ` or an `ANSWER`: a drafter never drops a source item on its own.

### Questions

Numbered once, never renumbered. An answered question stays in the sheet with its answer.

```
## Questions for Arnaud

### Q1
- About: R2
- Question: Is a voltage exactly on the printed number a warning?
  - Quote: PRINTED PROTEC S1.2 "(>1.25V)"
- Waits for: F2
- Arnaud:
```

`About` lists the blocks the question is about, by identifier (`Model` for the Model part, the key for a Source block), and may add values. A block removed after Arnaud answered the question stays in its `About`, since the question is the record of what he was asked: an answered question may name an identifier listed in `Removed`. A question that is still open never does: it would ask him about a block he can no longer read (check 36, `about-removed`; decision D47 (13), (14)). `Quote` sub-lines give the sentences the question rests on; they are written and checked like origins, without `PROPOSED`. Once a question is answered, its quotes are a record of what Arnaud was asked and are never rewritten: when REQUIREMENTS.md is corrected afterwards, often by that very answer, a `REQ` quote of an answered question that is not found there is an `info` line of `check`, not a failure. Answered has here the meaning of "The `Arnaud:` line and `History:`": his answer, or the answer of the general question it waits for, and no `? (Qn)` with its number left in the sheet. A `REQ` quote of an open question, and every `REQ` origin, must still be found. The script cannot tell a sentence that was corrected from one that was never in REQUIREMENTS.md: the `domain-checker` compares each such info line with the file as it was when the question was answered (`git log -p -- REQUIREMENTS.md`). `Waits for` names a question of `docs/step-7/questions-for-arnaud.md` (see "Questions that concern every unit").

## The cell types sheet

`cell-types.md` has the head of every sheet, with `Version`, then four parts in this order: `## Cell types`, `## Levels`, the worksheet definitions, `## General rules`; then `## Questions for Arnaud` and `## Validation`.

### Cell types and levels

```
## Cell types

### Cell type CT1
- Name: ? (Q1)
- Kind: galvanic
  - Origin: REQ "Some cells are galvanic, others are solid state sensors."
- Arnaud:

## Levels

### Level LV1
- Cell type: CT1
- Quantity: millivolts in air
- Limit: info when below … mV
  - Origin: REQ "mV in air: below 10 mV is an info, below 9.5 mV is a warning and below 9 mV is a critical warning."
- Arnaud:

### Level LV5
- Cell type: all
- Quantity: linearity
- Limit: WP4
- Arnaud:
```

- `Kind` is `galvanic` or `solid state`.
- One Level block per level. `Cell type` is the identifier of a cell type, or `all`.
- `Limit` has the grammar of a limit of a unit sheet, without a value identifier: the quantity is what it judges. Each part may be `? (Qn)`.
- **The limit of the linearity is written once, in the part of the worksheet definition that holds the linearity.** A Level block of quantity `linearity` cites that part: `Limit: WP4`, with no origin of its own; the script checks that the part exists and has a `Limit` line. A Level block of another quantity never cites a part.
- `Quantity` is one of a closed list, taken from the section "O2 cells" of REQUIREMENTS.md:

| `Quantity` | In REQUIREMENTS.md | Units |
|---|---|---|
| `age from installation` | "The limit is 12 months from the date of installation by default, and it is a configurable setting." | `months`, `years` |
| `age from manufacture` | "a second warning at 18 months from the date of manufacture" | `months`, `years` |
| `millivolts in air` | "mV in air: below 10 mV is an info, below 9.5 mV is a warning and below 9 mV is a critical warning." | `mV` |
| `millivolts in oxygen` | "mV in O2: we don't want to dive with cells below 35 mV." | `mV` |
| `linearity` | "Linearity: below 75% is a critical warning." | `%` (in its part) |

### The linearity worksheet

```
## Worksheet definition WD1
- What: the linearity worksheet
- Arnaud:

### Part WP4
- Filled: by the application
  - Origin: REQ "Divide the actual millivolts by the theoretical value. This gives a coefficient that tells us how close to the theoretical value we are. (Computed by the application.)"
- Holds: linearity, %
- Formula: WP3 divided by WP2
  - Origin: REQ "Divide the actual millivolts by the theoretical value."
- Shown: … decimals, cut
  - Origin: REQ "That value is cut, not rounded: 74.996 is shown as 74.99 and raises the critical warning."
- Limit: critical when below … %
  - Origin: REQ "I wouldn't dive with a number below 75%: it is a critical warning."
- Arnaud:
```

A definition has one Part block per thing noted or computed for each sensor (REQUIREMENTS.md, "Linearity worksheet", "For each sensor"). The constants of the worksheet and its limit are lines of its parts, each with its origin.

- `Filled` is `by the diver`, `by the application`, or `printed` for a line that the form prints already filled.
- `Content`, only with `printed` and always with it, is the printed text, quoted, with its origin.
- `Holds` says what the part is: a type and a unit, and `required` or `optional` when the diver fills it. Its types are a list of their own (`HOLDS_TYPE`, decision D47 (18)): `number`, `text`, `date`, the two millivolt types, and `linearity`, the result that the levels of quantity `linearity` judge. A part never holds a `choice`, a battery, a duration in hours and minutes or the age of a cell, and its unit is never one that follows the setting. A `linearity` holds the quotient of its formula and is shown as a percentage (REQUIREMENTS.md: "The coefficient is shown as a percentage with 2 decimals"): its limit is written in `%`. A part that is not `printed` has `Holds`.
- `Formula`, when the application fills the part and only then, is `<identifier> divided by <identifier>` or `<identifier> divided by <number>`. No other operation exists (REQUIREMENTS.md: "A general formula editor is not wanted for now").
- `Shown` is `<whole number> decimals, <cut | rounded>`, or `? (Qn)`. A part filled by the application always has it.
- `Limit` as in a Level block. In a Column of a printed table, a `Printed limit` line comes before the `Limit` lines it decides.
- `Shows` on the definition names a text of `app-texts.md` shown with every worksheet of this definition.

### General rules

One block per value that the application needs and that belongs to no unit and to no cell type. One kind of general rule may name a kind of cell: the level of a warning whose event is not a number against a bound (a reading of exactly zero, a missing date), since a level block always judges a number against a bound (decision D39 of `docs/step-7/decisions.md`). REQUIREMENTS.md gives them, for example: the default durations of the negative and positive checks, the delay before the offer to redo the positive check, the month before a cell limit, the day used when a manufacture date has no day, the level of a failed step.

```
## General rules

### General rule GR1
- What: duration of the negative check when neither the checklist nor the manual gives one
- Value: … s
  - Origin: REQ "When neither the checklist nor the manufacturer's manual gives a duration for the negative or the positive check, the default is 60 seconds for the negative check, as a maximum, and 3 minutes for the positive check."
- Kind: maximum
  - Origin: REQ "the default is 60 seconds for the negative check, as a maximum"
- Default for: negative check
- Arnaud:
```

- `What` says in plain words what the value is. The diver does not read it.
- `Value` is a number and a unit, a number alone, or a level (`info`, `warning`, `critical`). It may be `? (Qn)`.
- `Default for` is `negative check` or `positive check`, on the two blocks of the default durations only. It is what a `Duration: default` line of a unit sheet resolves to.
- `Kind` is `minimum` or `maximum`, or `? (Qn)`. It is written on a block with `Default for`, and on no other: a delay or a limit of another general rule has no kind.
- A general rule holds one value. A rule of REQUIREMENTS.md that gives two values (a delay and the level during it) is two blocks.

The numbers are in `cell-types.md` only. They are not repeated on a unit sheet, and not in this document outside quoted sentences.

## The application texts sheet

`app-texts.md` has the head of every sheet, with `Version`, then `## Texts`, `## Interface texts`, `## Questions for Arnaud` and `## Validation`. `## Interface texts` may be left out while it holds no block, and may be written empty. One Text block per text that the application writes itself:

```
## Texts

### Text TX1
- Key: closingBubbleCheck
- Text: "Always perform a bubble check."
  - Origin: REQ "When the checklist is validated, we show these 2 lines, for every CCR: "Always perform a bubble check." and "Always know your PO2!"."
- Shown: after a checklist is completed, not after an abort
- Arnaud:

## Interface texts

### Text TX2
- Key: <a key of lib/l10n/app_en.arb>
- Text: "{count, plural, =…{…} other{…}}"
  - Origin: PROPOSED
- Shown: <the screen, the moment>
- Placeholder {count}: <what the application puts there>
- Arnaud:
```

- `Text` follows the rule of a short text: with no `PROPOSED` origin, it must be found inside the quote of one of its `REQ` origins. A text that REQUIREMENTS.md does not give word for word is `PROPOSED`, with the `REQ` or `ANSWER` origin that asks for it. A text not drafted yet is `? (Qn)`.
- `Shown` says in plain words on which screen and at which moment the diver reads it.
- A value that the application puts in the text is a placeholder between braces with a name in small letters: `{limit}`. Each has a line `- Placeholder {limit}: <what the application puts there>`.
- The identifier is what the unit sheets cite with `Shows`, and what the code names.

**The two parts** (decision D115 (c) of [docs/step-7/decisions.md](../step-7/decisions.md), option B2 of [its map](../step-7/reviews/app-texts-1/map.md)):

- **`## Texts`** holds the texts that the generator carries into the file of the application texts ([checklist-format.md](../step-7/checklist-format.md), "The generator" and "The application texts file"): the texts that a row or a worksheet definition shows with `Shows`, and the texts of gate 1 and of the answers of Arnaud written before the second part existed (TX1 to TX19).
- **`## Interface texts`** holds the texts of the interface that are keys of `lib/l10n/app_en.arb`, the English texts of the application, which the application reads from `lib/l10n`, never from that file: **the generator does not carry this part**, and the file of the application texts is the file of the sheet without it. One block per key (decision D115 (c) (2)): two keys with the same words are two blocks.
- The blocks of both parts have the same form and one numbering: a new block takes the next `TX` number, in either part (see "Identifiers"; `Last numbers` and check 7 count both parts). A block never moves from one part to the other.
- **`Key`**, the first line of a Text block, names one key of `lib/l10n/app_en.arb` (a small letter, then letters, digits and `_`, as the ARB file names its keys). It is required in `## Interface texts` (check 3, `required`) and optional in `## Texts`, where it is written on a block whose words the application also shows from that key. A key is named by one block at most in the whole sheet (check 6, `key-twice`) and is a key of the file (check 9, `key`; "not checked" when the file cannot be read). The script looks for the file from the root of the repository.
- **A text of `## Interface texts` is written exactly as `app_en.arb` writes its English text, an ICU message** (decision D115 (c) (3)): plain words, an argument `{name}`, or a plural or a select, `{name, plural, <selector>{<message>} … other{<message>}}` (also `select` and `selectordinal`), whose selectors are `=` and digits or a word, with a form `other` and no form twice. The forms are messages in their turn. An apostrophe is a plain character, as `flutter gen-l10n` reads `lib/l10n` (its `l10n.yaml` does not set `use-escaping`). A text that cannot be read so fails (check 4, `message`). **Its placeholders are the arguments of the message**, at whatever depth they stand, each once, named as the ARB file names them, and each has its `Placeholder` line (check 3, `placeholder-missing`, `placeholder-extra`): `{count, plural, … other{{count} …}}` has one placeholder, `count`. In `## Texts` nothing changes: every group of braces is a placeholder with a name in small letters, as the file and its decoder want it.
- **`Shows` names a block of `## Texts` only** (check 9, `interface-text`): the file of the application texts does not hold the other part, so a row or a worksheet definition could not show it.
- **The words of a block with a `Key` are the English text of its key, character for character, and its placeholders are those of the key.** No check of the script compares them: the test `tools/content/tests/test_app_texts_tie.py` does, on the real files, with an explicit list of the differences known today (each with its reason; an entry that no longer differs fails the test), and it holds that every key of `app_en.arb` is named by one block or listed in `tools/content/tests/app_texts_keys_without_block.txt`, the keys that have no block yet. So a round that changes an English text in `lib/l10n` changes its block too, and a round that adds a key adds its block; a changed block that carries his words follows "The `Arnaud:` line and `History:`".
- The view shows both parts and the key of each block (see "Reading a sheet").

## Validation

### Sealing

Only the main session seals a sheet, with `python3 -I tools/content/sheet.py seal docs/content/<sheet>.md --date <date> --words "<his words>"`, when Arnaud has said that he validates the sheet. A validation is said, never inferred.

`seal` refuses a sheet that (checks 40 to 44):

- already has a part `## Validation`;
- fails a check, or for which a check printed "not checked";
- holds a `? (Qn)` anywhere outside quoted strings, or anywhere in a free text line (between quotes included), except in a `Question` line;
- has an `Arnaud:` line that is not an `ok` with its date, on a block that is not a question;
- has a question that is not answered: its `Arnaud:` line is empty or only `?`, and it does not wait for an answered general question;
- would lower a version, or changed since its last line of `VALIDATIONS.md` while no version went up;
- is given a date that is not a date, is before the date of an `ok` of the sheet, or is after today; or words that are empty or on several lines.

It then writes the last part of the sheet:

```
## Validation

- Validated by Arnaud on: 2026-12-20
- His words: "…"
- Fingerprint: sha256:…
```

**The fingerprint** is the SHA-256 of the bytes of the file, from its first byte to the byte before the line `## Validation`. So that the same text always gives the same bytes, a sheet has no carriage return, no space at the end of a line and no byte order mark, and the part is exactly the lines above: the heading, one empty line, the three keys, nothing after them.

**Every seal is also one line of `docs/content/VALIDATIONS.md`,** added by `seal` and changed by nobody but the main session. When the file does not exist, `seal` creates it with this line only.

```
- sidewinder.md, 2026-12-20, sha256:…, L1=1 L2=1, "his words, as he wrote them"
- cell-types.md, 2026-12-20, sha256:…, sheet=1, "his words"
```

The line gives, separated by a comma and a space: the sheet, the date, the fingerprint, the versions, and his words last. The versions are `L<n>=<version>` for each list, separated by spaces, or `sheet=<version>` for a sheet without lists. His words run from the first double quote of the line to the last one, so they may hold double quotes and commas; the other fields hold none. Lines are added at the end and never removed. `check` compares a sealed sheet with the last line of its name: the date, the words, the fingerprint and the versions must be the same, and the fingerprint must be that of the file. A sheet whose seal was written again by hand, or whose validation part was changed, no longer matches. This makes a change visible in a review; it does not make it impossible.

**`seal` never leaves a sheet that `check` refuses:** after writing the two files it runs every check on the result, and if one fails it restores both files as they were (it deletes `VALIDATIONS.md` if it created it) and fails.

`tools/check.sh` runs `check` on every sheet of `docs/content/`, also after one fails, and fails if one failed. `FORMAT.md` and `VALIDATIONS.md` are not sheets and are not checked this way.

### Drafts

A sheet that is not sealed can only produce a file marked as a draft. For a unit, the application then shows the notice that REQUIREMENTS.md asks for in "Platform and distribution"; its text is a block of `app-texts.md`. A public release is built only from sealed sheets (plan, gate 1).

The generator is specified with the file format, in M2. This document does not say what a draft file holds where the sheet has a `?`, nor how a shipped file is tied to the fingerprint of its sheet: both belong to that specification.

### Changing a sealed sheet

1. Arnaud asks for the change, or agrees to it.
2. The main session, and only the main session, runs `python3 -I tools/content/sheet.py unseal docs/content/<sheet>.md`. It removes the part `## Validation` exactly, and nothing else: an unchanged sheet then seals again to the same fingerprint. The line of `VALIDATIONS.md` stays; every line of that file stays.
3. In each block that changes, his `ok` moves to a `History:` line and the `Arnaud:` line is emptied. The blocks that do not change keep their `ok`.
4. The `Version` of each list that changes goes up by one; in a sheet without lists, the `Version` of the head. A list changes when one of its blocks changes, or a block that it shows: a worksheet, an option, a battery, a source.
5. The change is made and checked. Arnaud says `ok` on each changed block, then validates the sheet again.
6. The main session seals.

Between the two seals the sheet is a draft again: `check` passes and prints an `info` line that says that `VALIDATIONS.md` holds an earlier seal of it.

## What the script checks

`python3 -I tools/content/sheet.py check docs/content/<sheet>.md` runs every check below and prints one line per failure: the file, the line, the number of the check and its part (`check 4.empty-quote`), the block, and what is wrong. Its exit code is 0 only when no check fails. It writes nothing. It also prints `info` lines, which fail nothing, and `not checked` lines (checks 9, 29, 31 and 33).

In every check, "the text of an address" is the string the address names (see "Source addresses"), with the backticks of the transcription removed. In a transcription, a quoted string runs from a double quote to the next one.

**One failure, one part.** Several checks name the same thing: the most specific one reports it and the general one stays silent. For example, the existence of a `Parent` is check 26, not check 8, and a line whose quoted string is broken (check 4, `after-quote`) is not also reported for its grammar. When one check cannot run because another failed (the text of an address that does not resolve), it is skipped. When check 1 or 2 fails, no other check runs.

**The file**

1. The bytes are valid UTF-8 (`utf8`). There is no byte order mark (`bom`), no carriage return (`cr`), no tab (`tab`) and no space at the end of a line (`trailing-space`). The file ends with one line feed (`final-lf`).
2. Every line is empty, a heading, a key line or a sub-line (`line`). A sub-line comes after a key line or after another sub-line (`sub-line`).
3. Every heading has a form given in this document (`heading`); no key line stands outside a block that has keys (`orphan`). The parts come in the order given for the kind of sheet (`parts`), every block is in its part (`outside-part`), the Quote blocks follow the Source blocks (`quote-order`) and the Battery blocks follow the Option blocks (`option-order`). Every key is in the table of its block (`unknown-key`) and has an identifier exactly when its table says so (`key-ident`). The keys come in the order of the table (`order`). A key is repeated only where the table says so (`repeated`). Every required key is there (`required`). A sub-line stands only under a key that allows it (`sub-line`), and a `Hardware` sub-line comes before the `Origin` sub-lines (`sub-order`). In the value part of a row: a `Label` directly follows its `Value` (`label-after-value`), an `Option` follows the `Label` of its value or another `Option` of it (`option-after-label`), a `Limit` of a value stands among the lines of that value (`limit-in-group`), and no `Value` line follows the printed limits that judge no value or the rules (`value-after-trailing`). A `reminder` list has `Shown after` (`shown-after`). An N block that cites a whole item has `Printed` (`n-printed`). A part that is not `printed` has `Holds` (`holds`). A general rule has `Kind` exactly when it has `Default for` (`grule-kind`). `Rule` and `Printed limit` stand in a Worksheet block only with `printed table` (`rule-printed-table`). Each placeholder of an application text has its `Placeholder` line (`placeholder-missing`), and each `Placeholder` line names a placeholder of the text (`placeholder-extra`); in `## Interface texts` the placeholders of a text are the arguments of its ICU message, and they are not read when it is not one (check 4, `message`). A Text block of `## Interface texts` has `Key` (`required`).
4. Every value has the grammar of its table (`grammar`). Outside the free text keys: a line has at most one quoted string, from its first to its last double quote, and nothing follows it (`after-quote`); a quoted string is not empty (`empty-quote`) and is not only an ellipsis (`ellipsis`); every `?` outside the quoted string starts ` ? (Q<number>)` (`question-mark`). Every `Origin` and `Quote` sub-line has a form of the table of origins (`origin-grammar`), a `Quote` is never `PROPOSED` (`quote-proposed`), and `part` is written only on `Source` and `Item` lines (`part-only-citing`). A `Hardware` sub-line has its grammar (`hardware-sub`). The two units of a tolerance are the same (`tolerance-units`). The unit of a level is a unit of its quantity (`level-unit`). A level of quantity `linearity` cites its part, and only it does (`level-linearity`). `Last numbers` gives the codes of the sheet in their order (`last-numbers`). A quoted `Text` of a block of `## Interface texts` is an ICU message, as "The application texts sheet" says (`message`).
5. `Sheet` is `cell types` in `cell-types.md`, `application texts` in `app-texts.md` and `unit` in any other sheet (`sheet`). `Format` is `3` (`format`). `Version` is in the head of `cell-types.md` and `app-texts.md`, and not in the head of a unit sheet (`version`).

**Identifiers**

6. No identifier heads two blocks (`block`) or two `Value` lines (`value`). No two Source blocks have the same key (`source-key`). A source key is three capital letters or more and is not `GENERAL` (`key-form`). No key of `lib/l10n/app_en.arb` is named by the `Key` lines of two Text blocks, in either part (`key-twice`).
7. For each kind of identifier: the numbers used in the sheet and the numbers listed in `Removed` have nothing in common (`used-and-removed`), and together they are every number from 1 to the number given in `Last numbers` (`not-every-number`). For the options of a choice: the letters used and the letters removed have nothing in common (`option-used-and-removed`), and together they are every letter from `a` to the last one (`option-letters`).
8. Every identifier that a line cites exists in the sheet, where no later check names it: a battery in a `Value` (`battery`), the value of a `Label`, `Option` or `Limit` (`value`), `From` (`from`), `Cell type` (`cell-type`), the identifiers of a `Formula` (`formula`), and the part that a linearity level cites, which has a `Limit` line (`level-part`). The others are named by their own checks: `Parent` by 26, `Hardware` by 32, `Fills` and `Worksheet` by 33, `Made from` and `Shown after` by 35, `About` and `Questions` by 36, the identifiers of a `Rule` by 30, placeholders by 18, `ANSWER` and `MANUAL` origins by 17, source keys in addresses by 11 and 17.
9. Every identifier of another sheet exists there: `Definition` and `Part` in `cell-types.md`, `Shows` in `app-texts.md` (`missing`). When the other sheet does not exist yet, the script prints "not checked" for the line and does not fail. A `Shows` names a Text block of the part `## Texts`, never one of `## Interface texts` (`interface-text`). Every `Key` of `app-texts.md` is a key of `lib/l10n/app_en.arb`, a key that does not start with `@` (`key`); when that file does not exist or is not a JSON object, the script prints "not checked" for the line and does not fail.

**Sources and texts**

10. In each Source block: `Transcription` is there, unless the block has `Address` and `SHA-256` (`transcription-missing`), and its file exists (`transcription-file`). The block has `File`, and that file exists (`file`), or it has `Address` and `SHA-256` (`no-file`), never both (`file-and-address`); `SHA-256` is 64 hexadecimal digits (`sha`). The script downloads nothing.
11. Every address of a `Source`, `Item`, `Printed limit` or `Printed duration` line resolves, as the table of addresses says (`resolve`), and never cites a source without transcription (`no-transcription`). For a `sub` address, the text equals the quoted string of one line of the `Sub-items` of the item: a line that follows the line starting with `- Sub-items`, before the next line starting with `- `, and that starts, after its spaces, with `- "`.
12. For each Quote block, the `Evidence` holds the `Text`, as "Sources" says: a verified claim of the slug (`claims`), or the transcription of `From` (`transcription`).
13. For each row with an `as printed` line: the `Text` lines of the row, joined with ` | `, are compared with the text of the address. A pattern is made from the joined text: each placeholder stands for one or more underscores, every other character for itself. The pattern must match the whole text of the address (`text`), and the number of placeholders must be the number of runs of underscores in it (`blanks`).
14. Each `Printed` line of a row or of an N block has the address of the `Source` or `Item` line before it (`address`), and its quoted string equals the text of that address (`text`).
15. A row has `new` alone (`new-alone`), or one or more lines with an address, of which at most one is `as printed` (`as-printed-once`). A Quote block is cited `as printed` only (`manual-status`). Each `changed`, `merged` or `? (Qn)` line that cites a whole item is followed by its `Printed` line (`printed-follows`). A row with a `changed`, `merged` or `new` line has a `Why` with at least one origin (`why`); for `merged`, one of them is a `REQ` or an `ANSWER` (`merged-origin`). A `reminder` row of a `checklist` list, and a `note` that cites an item, have a `Why` with an origin (`why-kind`).
16. For each `Document`, `Revision`, `Name`, `Title`, `Label`, `Option`, `Content` and, in `app-texts.md`, `Text` that is a quoted text: it has at least one origin (`no-origin`). If none is `PROPOSED`, the text equals the text of one of its `PRINTED` or `MANUAL` origins, or is found in the quote of one of its `REQ` origins (`not-found`); with a `PRINTED` origin that is a `table` address, the text equals the title of the table or one of its cells, the spaces at both ends of a cell removed. A text that equals a cell of a table of its source is cited by its `table` address (`table-cell`). A text with `PROPOSED` and a `PRINTED` origin whose text differs has a `REQ` or `ANSWER` origin (`changed-reason`).
17. Every origin and every `Quote` sub-line passes the check of its kind (table of "Origins"): `req`, `req-short`, `answer-plan`, `default-plan`, `answer-q`, `general`, `history`, `answer-key`, `printed` (which also fails on a source without transcription), `manual`. An origin is present where the tables ask for one and no other check names it (`needed`); `Kept: no` has a `REQ` or an `ANSWER` (`kept-no`). A whole `? (Qn)` has no origin (`origin-on-qm`).
18. Every placeholder of a `Text` is a value or a column (`form`). A value placeholder names a value of the row, of a row above it through `Parent` for a `sub-step`, or of a header row of the list of the row (`value`). `{V7.2}` names a value that is `per cell` (`per-cell`), and a value that is `per cell` is always written with its cell (`per-cell-index`). A column placeholder names a column of a `Fills` line of the row or of a row above it (`column`). A placeholder never names a value `filled by the application`, which is shown under the sentence (`filled-by-application`).

**Nothing dropped**

19. Each item of each transcription named in `## Sources` is cited as a whole exactly once, by a `Source` line of a row or by the `Item` line of an N block; or it is cited only by `part` addresses of such lines, and then, once the first place of each cited piece is marked in the text of the item, every character left is a space. An item cited both as a whole and by a piece fails (`whole-and-piece`), as does an item cited as a whole twice (`twice`), an item cited nowhere (`nowhere`), and a piece left on no row and in no N block (`left`). `Printed limit`, `Printed duration`, origins, quotes, and `Source` lines with an item-string or a `sub` address do not count.
20. Each label of the part `## Header fields` of each transcription (the first quoted string of each line that starts with `- "`) is the text of a `header` address in a `Source` line or in an `Item` line (`header`). Each sub-item (check 11) of an item that a row cites is the text of a `sub` address in a `Source` line or in an `Item` line (`sub`).
21. Printed limits. For each item that a `step` row cites, the script reads the line `- Printed limits:` of the item (`- Accepted range in the page script:` where the transcription has that line instead). The line has no entry when its value starts with `none`. It has one entry when its value is not empty. Otherwise each line under it that starts with two spaces and `- ` is one entry. For each entry, a `Printed limit` line of the sheet (of a row, a Column or a Worksheet block) cites this item and its quoted string is found in the entry (`entry`). Every `Printed limit` line is directly followed by its own decision lines, as "Limits" says (`decision-line`), and a decision that is `none` has an origin (`none-origin`).
22. Printed durations. The same reading of `- Printed durations:`, with `Printed duration` lines (`entry`). On a row with a `Printed duration` line, `Duration: none` has an origin (`none-origin`).
23. Values to write. The same reading of `- Values to write:`. When the item has at least one entry, the rows that cite it have a `Value` line with an identifier or a `Fills` line; or one of them has `Value: none` with an origin (`no-value`).

**Rows**

24. Each row has only the keys that the table allows for its `Kind` (`key-kind`), and those it requires (`required`). In a `reminder` list, every row is a `reminder`, a `note`, a `sub-step` or of a kind not decided (`reminder-list-kind`). `header` rows are under their list, before its first section (`header-place`), and no other row is (`not-in-section`). A row that cites a `sub` address is a `sub-step` (`sub-address-kind`). A `reminder` row never has `Step`, `Role`, `Value`, `Label`, `Option`, `Printed limit`, `Limit`, `Rule`, `Printed duration`, `Duration` or `Fills`.
25. Every `step` row has `Step`, `Value`, `Limit`, `Duration` and `Hardware` (`missing`).
26. `Parent` names a row of the same section that comes before (`parent`). Every `sub-step` has one (`no-parent`). A `sub-step` whose top parent is a `step` has `Step` (`step-missing`); any other `sub-step` has none (`step-extra`).
27. A `sub-step` whose `Step` is `none` or `? (Qn)` has no `Role`, `Value`, `Label`, `Option`, `Printed limit`, `Limit`, `Rule`, `Printed duration` or `Duration` line (`tick-key`); it may have `Fills`. A `sub-step` whose `Step` is `mandatory` or `optional` has what check 25 asks of a step (`like-step`).
28. Values. A row has `Value: none`, or `Value: ? (Qn)`, or `Value` lines with identifiers, never a mix (`mix`). Each value has one `Label` line (`label-count`), except on a `header` row, where it has none (`header-label`), and no row has the `Label` of a value of another row (`label-other-row`). A `choice` has two `Option` lines or more (`choice-options`); no other type has one (`options-not-choice`). The unit is one that the table of types allows (`unit`); a unit that follows the setting stands on a value whose type is decided (`setting-unit`). The two millivolt types are `per cell` (`mv-per-cell`); `choice`, `text`, `battery` and `hours and minutes` never are (`never-per-cell`); `cell age from installation` always is (`age-per-cell`). `filled by the application` is the third word of a `cell age from installation`, and that type has no other (`filled-by-application`). A `header` row has a `Value` line only with `Field: other` (`header-value`), and then exactly one (`header-one-value`).
29. Limits. A row with `Value: none` or `Value: ? (Qn)` has one `Limit: none` or `Limit: ? (Qn)`, or exactly one after each `Printed limit` line, and no `Limit` with an identifier (`plain-limit`). Otherwise each value of the row has at least one `Limit` line with its identifier (`value-limit`), and a `Limit` line without identifier stands only directly after a `Printed limit` line (`limit-without-id`). A `Limit` of a value that is neither `none` nor a whole `? (Qn)` has an origin (`limit-origin`). A `header` row never has a `Limit`, `Rule` or `Duration` line (`header`). The unit of a `Limit` is the unit of what it judges: the unit of its value, of the `Holds` of a part or of a column of a printed table, or of the `Holds` in `cell-types.md` of the part that a column shows; a unit that is `? (Qn)` on either side is not compared, nor are the two units of a tolerance that differ (check 4, `tolerance-units`) (`limit-unit`). A limit of a value that `limit-unit` does not refuse and that is neither `none` nor a whole `? (Qn)` (a limit with a number, its unit that of the value or `? (Qn)`) is refused on a value of type `choice`, `text`, `date`, `hours and minutes` or `cell age from installation` (`number-limit`), and on a value whose unit follows the setting (`setting-limit`). When `cell-types.md` does not exist yet, the script prints "not checked" for the limits of a column that shows a part, and the generator refuses such a limit (docs/step-7/checklist-format.md, "The generator").
30. Rules. Every rule that is not a whole `? (Qn)` has an origin (`origin`). On a row, both identifiers are values (`values`) and the rule is on the row of the first one (`first-row`). In a Worksheet block, both are columns of that worksheet (`columns`).
31. Durations and roles. Each `Role` has an origin (`role-origin`). `Step: optional` has an origin (`optional-origin`). A row with `Role: pre-breathe` does not have `Step: mandatory` (`pre-breathe`). `maximum` never comes with `keep going yes` (`max-keep-going`). A `Duration` that is neither `none` nor a whole `? (Qn)` has an origin (`duration-origin`). `default` needs a `Role` `negative check` or `positive check` on the row (`default-role`); `cell-types.md` has exactly one General rule block whose `Default for` is that role (`default-rule`), and when its `Kind` is `maximum` the line does not say `keep going yes` (`default-keep-going`); when `cell-types.md` does not exist yet, the script prints "not checked" for the line and does not fail. A `step` row, and a `sub-step` with its own tick, has one `Duration` line without `, for <role>` (`single-for`); or several, each ending with `, for <role>`, each for a different `Role` line of the row (`for-role`).
32. Hardware. Each `Hardware` of a row, as a key or as a sub-line, that names an option names an option of the Model part (`option`).
33. Worksheets. Each `Fills` names a worksheet (`fills-worksheet`) and columns of that worksheet (`fills-column`); two `Fills` lines of a row name two worksheets (`fills-twice`). Each column is named by at least one `Fills` line of the sheet, unless it is `printed` (`unfilled`). A column has `Part` when the worksheet has a definition (`part-missing`), or `Filled` and `Holds` when it is a `printed table` (`own-missing`), never both (`part-and-own`); the `Printed limit` and `Limit` lines of a column with `Part` are not keys of its own, unless its worksheet is a `printed table`. A column with `Part` has `Limit` lines only when its `Part` and the `Definition` of its worksheet are decided and the part is `Filled: by the diver` in `cell-types.md` (`column-limit`); when `cell-types.md` does not exist yet, the script prints "not checked". A part filled `by the application` has a `Formula`, and no other part has one (`formula`); it has `Shown` (`shown`). A part has `Content` exactly when it is `printed` (`content`). A `worksheet` row names a worksheet (`worksheet-row`). A row with `Value: none` and a `Fills` line has no `Printed limit` (`fills-printed-limit`).
34. Place. For each list and each source: take the rows of the list that have no `Place` line, in the order of the file, and for each the first `as printed` or `changed` line that cites an item of that source. From one row to the next, the items never go back in the order of the transcription (`order`). `Place: moved` has an origin (`moved-origin`).
35. Lists. Each list has at least one section (`no-section`) and each section at least one row (`empty-section`). The one section of a list does not repeat the title of the list (`one-section-title`). `Made from` names Source blocks (`made-from-source`), and every source that a row of the list cites is in it (`made-from-cited`). `Shown after` is on `reminder` lists only (`shown-after-kind`) and names `checklist` lists (`shown-after-list`). `Cells by default` is one of `Cells allowed` (`cells-default`).

**Questions and answers**

36. For every `? (Qn)` of a block (outside quoted strings; anywhere in a free text line; never in `Question`, `Arnaud` and `History` lines) and every question named in a `Questions` line: the block Qn exists (`missing-q`) and its `About` names the block (`about`). A `Questions` line does not name a question that a `? (Qn)` of the block already shows (`questions-and-marker`). Every identifier of an `About` exists (`about-exists`), or is listed in `Removed` and its question is answered (`about-removed`). `Waits for` names a question of `docs/step-7/questions-for-arnaud.md` (`waits-for`).
37. Each `Arnaud:` line of a block that is not a question is empty, `ok (<date>)`, `ok (chat, <date>)` with a real date, or other words that do not start with `ok (` (`ok-date`). A block that holds a `? (Qn)` has no `ok` (`ok-with-marker`). Each `History:` line has the form given in "The `Arnaud:` line and `History:`" (`history-form`), and comes before the `Arnaud:` line of its block (`history-after`).

**The seal**

38. A sheet with a part `## Validation`: the part has its three keys in order (`keys`) and is exactly what `seal` writes (`part-bytes`). The fingerprint equals the SHA-256 of the bytes before the line `## Validation` (`fingerprint`). The sheet passes what `seal` asks in check 42 (`refusal`).
39. A sheet with a part `## Validation`: `docs/content/VALIDATIONS.md` has a line for it (`no-line`); the last line that starts with `- ` and its file name has the form given in "Sealing" (`line-form`) and the same date, words, fingerprint and versions (`differs`).

`python3 -I tools/content/sheet.py seal docs/content/<sheet>.md --date <date> --words "<his words>"`:

40. refuses a sheet that already has a part `## Validation` (`sealed`);
41. runs checks 1 to 37 and refuses a sheet that fails one, or for which a check printed "not checked" (`checks`);
42. refuses a sheet that holds a `? (Qn)` outside quoted strings, or anywhere in a free text line, except in a `Question` line (`marker`), an `Arnaud:` line that is not an `ok` on a block that is not a question (`not-ok`), or a question that is not answered (`unanswered`);
43. when `VALIDATIONS.md` has a line for this sheet: refuses when that line does not have its form (`line-form`), when a version is lower than in that line (`down`), and when the fingerprint differs from that line while no version is higher (`unchanged-version`);
44. refuses a date that is not a date, before the last `ok` of the sheet or after today (`date`), and words that are empty or on several lines (`words`); writes the part `## Validation` at the end of the sheet and adds the line to `VALIDATIONS.md`; then runs every check on the result, and if one fails restores both files and refuses (`recheck`).

`python3 -I tools/content/sheet.py unseal docs/content/<sheet>.md` removes the part `## Validation` and refuses a sheet that has none. Only the main session runs it (see "Changing a sealed sheet").

`python3 -I tools/content/mutation.py`, which `tools/check.sh` does not run because it is slow, removes each failure report of the script in turn, in a copy, runs the tests against the copy, and lists every report whose removal no test notices.

**What the script cannot check.** The `domain-checker` and Arnaud check it:

- that an origin really says what its line says, and that two items called `merged` are the same step;
- that a short label found inside a longer quote of a `REQ` origin is sourced: a label of two words is found inside many sentences that do not give it ("rMS" inside a sentence that lists hardware); the `domain-checker` checks that the sentence gives the label;
- that an `other` or item-string address quotes the printed text the line means, and not a piece of it chosen to fit (a `section` address must name the whole title);
- that a duration written with a number does not come from the general rule, which is written `default`;
- that a limit in two units was converted by a sentence of the files;
- that printed text with no identifier of its own is on the sheet: the cells of a table, the notes and the other printed text of a transcription. The script checks only that what the sheet cites exists;
- that every printed limit, duration and blank of an item is on the sheet when the transcription lists several on one line: checks 21 to 23 count lines;
- that a `REQ` quote of an answered question which `check` reports as not found was in REQUIREMENTS.md when the question was asked;
- that a block did not change after its `ok`. The script keeps no memory of a sheet. The main session commits a sheet after each round of answers, and the `domain-checker` compares the blocks that carry an `ok` with the commit in which the `ok` was given (`git log -p`).

## Tables of keys

"Required" means that the key is always written. "Origin" says whether the line needs at least one `Origin` sub-line; a whole `QM` never has one. `QM` is `? (Q<number>)`; a key or a part marked "or QM" may be replaced by it. The keys of a block come in the order of its table; keys on one line of a table ("the value part") may alternate as their section says.

Shared grammar:

```
NUMBER   = digits; or digits, a point and digits that do not end with 0; no 0 in front of a whole number but 0 itself
DATE     = YYYY-MM-DD
UNIT     = mV | V | bar | % | s | min | h | months | years
SETTING  = m or ft | kg or lb                                         (a unit by the Metric or Imperial setting)
LEVEL    = info | warning | critical
WORD     = below | at or below | above | at or above
LIMIT    = LEVEL when (WORD | at QM or above | at QM or below) NUMBER UNIT
         | LEVEL when (more than | QM) NUMBER UNIT from NUMBER UNIT
         | LEVEL when NUMBER UNIT or more from NUMBER UNIT          (each part or QM; the two units are equal)
ROLE     = negative check | positive check | pre-breathe
TYPE     = number | choice | text | date | cell millivolts in air
         | cell millivolts in oxygen | battery B<n> | hours and minutes
         | cell age from installation
VALUE    = TYPE, UNIT or SETTING or none,
           required | optional | filled by the application[, per cell] (each part or QM)
HOLDS_TYPE = number | text | date | cell millivolts in air | cell millivolts in oxygen | linearity
HOLDS    = HOLDS_TYPE, UNIT or none[, required | optional]          (each part or QM)
HARDWARE = always | O<n> | not O<n>
TEXT     = a double quote, one character or more, a double quote; never only "…" or "..."
LABEL    = a capital letter and a number, with a point and a number after it if the label has one (F2, N2.12)
ADDRESS  = <KEY> S<n>.<n>
         | <KEY> S<n>.<n> part TEXT                                   (Source and Item lines only)
         | <KEY> S<n>.<n> sub TEXT
         | <KEY> S<n>.<n> TEXT
         | <KEY> header TEXT
         | <KEY> section TEXT
         | <KEY> table TEXT
         | <KEY> other TEXT
         | M<n>
ORIGIN   = REQ TEXT                                                   (15 characters or more between the quotes)
         | ANSWER A<n> | ANSWER A<n> <letter> | ANSWER P<n> | ANSWER Q<n>
         | ANSWER GENERAL LABEL
         | ANSWER <block identifier> DATE | ANSWER <KEY> TEXT
         | PRINTED ADDRESS (not part)
         | MANUAL M<n>
         | PROPOSED
VERSIONS = L<n>=<n>, several separated by spaces | sheet=<n>
```

In the examples of this document, `…` outside a quoted string stands for a number, and `"…"` for a text of Arnaud: neither is ever written on a sheet.

Sub-lines:

| Key | Under | Value |
|---|---|---|
| `Hardware` | `Value` with an identifier, `Limit` | `HARDWARE` or QM. Written before the `Origin` sub-lines. |
| `Origin` | any key line that the tables mark, and `Value: none` | `ORIGIN`. Repeated as needed. |
| `Quote` | `Question` | `ORIGIN` without `PROPOSED`. Repeated as needed. |

Head, in every sheet. Heading: `# Content sheet: <name of the model, or of the sheet>`, words may follow.

| Key | Required | Value |
|---|---|---|
| `Sheet` | yes | `unit`, `cell types` or `application texts` |
| `Format` | yes | `3` |
| `Version` | in `cell-types.md` and `app-texts.md` only | whole number, 1 or more |
| `Last numbers` | yes | every code of the sheet with its last number, separated by spaces, in the order of "Identifiers": `L S R V Q O B W C M N` for a unit sheet, `CT LV WD WP GR Q` for `cell-types.md`, `TX Q` for `app-texts.md` |
| `Removed` | yes | `none`, or identifiers separated by commas |

Source. Heading: `### Source <KEY>`, under `## Sources`.

| Key | Required | Origin | Value |
|---|---|---|---|
| `Document` | yes | when quoted | quoted text, or QM |
| `Revision` | yes | when quoted | quoted text, `none printed`, or QM |
| `File` | this, or the two next | no | path from the root of the repository |
| `Address` | with `SHA-256`, in place of `File` | no | URL |
| `SHA-256` | with `Address` | no | 64 hexadecimal digits |
| `Transcription` | yes, unless the block has `Address` and `SHA-256` and no transcription exists | no | path from the root of the repository |
| `Questions` | no | no | `Q<n>`, several separated by commas |
| `History` | no, repeated | no | see "The `Arnaud:` line and `History:`" |
| `Arnaud` | yes | no | see the same section |

Every block that has an `Arnaud:` line may have, just before `History`, a line `Questions`: `Q<n>`, several separated by commas. `Questions`, `History` and `Arnaud` are the same in every table below and are not described again.

Quote. Heading: `### Quote M<n>`, under `## Sources`, after the Source blocks.

| Key | Required | Value |
|---|---|---|
| `From` | yes | a source key |
| `Page` | yes | free text |
| `Text` | yes | quoted text |
| `Evidence` | yes | `claims <slug>`, or `transcription` |

Model. Heading: `## Model`.

| Key | Required | Origin | Value |
|---|---|---|---|
| `Id` | yes | no | small ASCII letters, digits and hyphens, starting with a letter |
| `Name` | yes | when quoted | quoted text, or QM |
| `Cells allowed` | yes | yes | whole numbers separated by commas, or QM |
| `Cells by default` | yes | yes | one whole number, or QM |
| `Questions`, `History`, `Arnaud` | | | |

Option and Battery. Headings: `### Option O<n>` and `### Battery B<n>`, under `## Model`, options first.

| Key | Required | Origin | Value |
|---|---|---|---|
| `Name` | yes | when quoted | quoted text, or QM |
| `Questions`, `History`, `Arnaud` | | | |

Worksheet. Heading: `## Worksheet W<n>`.

| Key | Required | Origin | Value |
|---|---|---|---|
| `Title` | yes | when quoted | quoted text, `none`, or QM |
| `Definition` | yes | no | `WD<n>`, `printed table`, or QM |
| `Printed limit`, `Rule` | no, repeated; only with `printed table`; each `Printed limit` directly followed by its `Rule` lines | `Rule`: yes | `Printed limit` as in a row; `Rule`: see "Rule between two answers", identifiers are columns |
| `Shows` | no | no | `TX<n>`, several separated by commas |
| `Questions`, `History`, `Arnaud` | | | |

Column. Heading: `### Column C<n>`, under its worksheet.

| Key | Required | Origin | Value |
|---|---|---|---|
| `Label` | yes | when quoted | quoted text, `none`, or QM |
| `Part` | when the worksheet has a definition | yes | `WP<n>`, or QM |
| `Filled`, `Content`, `Holds`, `Formula`, `Shown`, `Printed limit`, `Limit` | when the worksheet is a `printed table` | | as in a Part block; `Printed limit` as in a row, directly followed by its `Limit` lines; `Limit` may then be `none`, with an origin |
| `Printed limit`, `Limit` | no, repeated; after `Part`, on a column of a worksheet with a definition whose part the diver fills (check 33, `column-limit`) | `Limit`: yes, unless a whole QM | `Printed limit` as in a row, directly followed by its `Limit` lines; `Limit`: `LIMIT`, or QM, or `none` with an origin only directly after a `Printed limit`; in the unit of the part it shows |
| `Questions`, `History`, `Arnaud` | | | |

List. Heading: `## List L<n>`.

| Key | Required | Origin | Value |
|---|---|---|---|
| `Title` | yes | when quoted | quoted text, or QM |
| `Kind` | yes | no | `checklist` or `reminder`, or QM |
| `Version` | yes | no | whole number, 1 or more |
| `Made from` | yes | no | source keys separated by commas |
| `Shown after` | on a `reminder` list | yes | `L<n>`, several separated by commas, or QM |
| `Questions`, `History`, `Arnaud` | | | |

Section. Heading: `### Section S<n>`, under its list.

| Key | Required | Origin | Value |
|---|---|---|---|
| `Title` | yes | when quoted | quoted text, `none`, or QM |
| `Questions`, `History`, `Arnaud` | | | |

Row. Heading: `#### R<n>`, under its section; a `header` row under its list. The keys from `Value` to `Rule` are the value part: their order is given in "Values and their limits".

| Key | On which kinds | Required | Origin | Value |
|---|---|---|---|---|
| `Kind` | all | yes | no | `step`, `sub-step`, `note`, `reminder`, `header`, `worksheet`, or QM |
| `Parent` | `sub-step`, `note`, a row whose kind is QM | on a `sub-step` | no | `R<n>` |
| `Text` | all but `worksheet` | yes, repeated for a text of several cells | no | quoted text, or QM |
| `Source` | all but `worksheet` | yes, repeated | no | `as printed, ADDRESS`, `changed, ADDRESS`, `merged, ADDRESS`, `QM, ADDRESS`, or `new` |
| `Printed` | all but `worksheet` | directly after each `changed`, `merged` or `QM` line that cites a whole item | no | `<KEY> S<n>.<n> TEXT` |
| `Why` | all but `worksheet` | with `changed`, `merged` or `new`; on a `reminder` of a checklist; on a `note` that cites an item; allowed on any row | yes | free text |
| `Place` | all but `header` | when the row is not at the place of its source | when `moved` | `moved`, or QM |
| `Field` | `header` | yes | no | `diver`, `date`, `location`, `buddy`, `other` |
| `Step` | `step`; `sub-step` under a step | yes | when `optional` | `mandatory`, `optional`, QM; on a `sub-step` also `none` |
| `Role` | `step`; `sub-step` with its own tick | no, repeated | yes, unless QM | `ROLE`, or QM |
| `Value` | `step`; `sub-step` with its own tick; `header` with `Field: other` | yes on a `step` | when an item it cites has values to write | `none`, or QM |
| `Value V<n>` | the same | in place of `Value`, repeated | yes, unless a whole QM | `VALUE`, or QM |
| `Label V<n>` | the same | once per value, directly after its `Value` line; not on a `header` row | when quoted | quoted text, `none`, or QM |
| `Option V<n>.<letter>` | the same | two or more for a `choice`, after its `Label` line | when quoted | quoted text, or QM |
| `Printed limit` | `step`; `sub-step` with its own tick | no, repeated; directly followed by its decision lines | no | an `ADDRESS` that ends with a quoted string, except `part`, `table` and `section` |
| `Limit` | the same | when the row has no `Value` line with an identifier; on a row with values only directly after a `Printed limit` | when `none` after a `Printed limit` | `none`, or QM |
| `Limit V<n>` | the same | at least one per value, among the lines of its value | yes, unless `none` or a whole QM; for `none`, when directly after a `Printed limit` | `LIMIT`, `none`, or QM |
| `Rule` | the same | no, repeated; after the limits | yes, unless a whole QM | see "Rule between two answers"; identifiers are values |
| `Printed duration` | the same | no, repeated | no | as `Printed limit` |
| `Duration` | the same | yes on a `step`; repeated only with `, for ROLE` | yes, unless `none` or a whole QM; for `none`, when the row has a `Printed duration` | `NUMBER <s or min>, <minimum or maximum>, keep going <yes or no>`, each part or QM; or `default, keep going <yes or no or QM>`; either with `, for ROLE` at the end when the row has several; or `none`; or QM |
| `Hardware` | all but `header` | yes on a `step` | no | `HARDWARE`, or QM |
| `Fills` | `step`; `sub-step` | no, repeated, one per worksheet | no | `W<n> C<n>`, more columns separated by commas |
| `Worksheet` | `worksheet` | yes | no | `W<n>` |
| `Shows` | all but `header` | no | no | `TX<n>`, several separated by commas |
| `Questions`, `History`, `Arnaud` | all | | | |

Source item that is not a row. Heading: `### N<n>`, under `## Source items that are not a row`.

| Key | Required | Origin | Value |
|---|---|---|---|
| `Item` | yes | no | `ADDRESS`, except `M<n>` |
| `Printed` | when `Item` is a whole item | no | `<KEY> S<n>.<n> TEXT` |
| `Kept` | yes | when `no`: a `REQ` or an `ANSWER` | `no`, or QM |
| `Questions`, `History`, `Arnaud` | | | |

Question, in every sheet. Heading: `### Q<n>`, under `## Questions for Arnaud`.

| Key | Required | Value |
|---|---|---|
| `About` | yes | identifiers of blocks of the sheet, source keys, `Model`, and values, separated by commas |
| `Question` | yes | free text, with `Quote` sub-lines |
| `Waits for` | no | `LABEL` of a question of `docs/step-7/questions-for-arnaud.md` |
| `History` | no, repeated | |
| `Arnaud` | yes | empty, or his answer in his words |

Validation, in every sheet. Heading: `## Validation`. Written by `seal` only.

| Key | Required | Value |
|---|---|---|
| `Validated by Arnaud on` | yes | `DATE` |
| `His words` | yes | quoted text |
| `Fingerprint` | yes | `sha256:` and 64 hexadecimal digits |

Cell type. Heading: `### Cell type CT<n>`, under `## Cell types`.

| Key | Required | Origin | Value |
|---|---|---|---|
| `Name` | yes | when quoted | quoted text, or QM |
| `Kind` | yes | yes, unless QM | `galvanic`, `solid state`, or QM |
| `Questions`, `History`, `Arnaud` | | | |

Level. Heading: `### Level LV<n>`, under `## Levels`.

| Key | Required | Origin | Value |
|---|---|---|---|
| `Cell type` | yes | no | `CT<n>`, `all`, or QM |
| `Quantity` | yes | no | `age from installation`, `age from manufacture`, `millivolts in air`, `millivolts in oxygen`, `linearity` |
| `Limit` | yes | yes, unless a whole QM or `WP<n>` | `LIMIT`, or QM; `WP<n>` for the quantity `linearity`, and only for it |
| `Questions`, `History`, `Arnaud` | | | |

Worksheet definition. Heading: `## Worksheet definition WD<n>`.

| Key | Required | Value |
|---|---|---|
| `What` | yes | free text |
| `Shows` | no | `TX<n>`, several separated by commas |
| `Questions`, `History`, `Arnaud` | | |

Part. Heading: `### Part WP<n>`, under its worksheet definition. A Column block of a `printed table` has the same keys, and its identifiers are columns.

| Key | Required | Origin | Value |
|---|---|---|---|
| `Filled` | yes | yes, unless QM | `by the diver`, `by the application`, `printed`, or QM |
| `Content` | with `printed`, and only then | when quoted | quoted text, or QM |
| `Holds` | unless `printed` | no | `HOLDS`, or QM |
| `Formula` | when filled `by the application`, and only then | yes, unless QM | `<identifier> divided by <identifier>`, `<identifier> divided by NUMBER`, or QM |
| `Shown` | when filled `by the application` | yes, unless QM | `<whole number> decimals, <cut or rounded>`, each part or QM; or QM |
| `Limit` | no, repeated | yes, unless a whole QM | `LIMIT`, or QM; `none` only directly after a `Printed limit` of a Column |
| `Questions`, `History`, `Arnaud` | | | |

General rule. Heading: `### General rule GR<n>`, under `## General rules`.

| Key | Required | Origin | Value |
|---|---|---|---|
| `What` | yes | no | free text |
| `Value` | yes | yes, unless QM | `NUMBER UNIT`, `NUMBER`, `LEVEL`, or QM |
| `Kind` | with `Default for`, and only then | yes, unless QM | `minimum`, `maximum`, or QM |
| `Default for` | on the two default durations | no | `negative check` or `positive check` |
| `Questions`, `History`, `Arnaud` | | | |

Text of the application. Heading: `### Text TX<n>`, under `## Texts` or under `## Interface texts` (see "The application texts sheet").

| Key | Required | Origin | Value |
|---|---|---|---|
| `Key` | in `## Interface texts`; optional in `## Texts` | no | a key of `lib/l10n/app_en.arb`: a small letter, then letters, digits and `_`; one block per key in the sheet |
| `Text` | yes | when quoted | quoted text, or QM; in `## Interface texts`, an ICU message as `app_en.arb` writes it |
| `Shown` | yes | no | free text |
| `Placeholder {<name>}` | once per placeholder of the text (in `## Interface texts`, per argument of its message) | no | free text |
| `Questions`, `History`, `Arnaud` | | | |
