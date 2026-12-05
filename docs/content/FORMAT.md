# Content sheets: where they are and how they are written

Format version 2, of 2026-12-05. Not used for a sheet yet. It replaces version 1, which three reviews found insufficient.

`tools/content/sheet.py` is not written yet: it is written before the first sheet goes to Arnaud. The section "What the script checks" is its specification. It is first run on a small hand-made sample that uses every key. Until it exists, no script checks a sheet, and a draft says so in its report.

A content sheet is the document in which Arnaud validates, line by line, what a diver will read. It is the first of the three gates of [the plan](../step-5/plan.md) ("Gate 1: nothing a diver reads is in the public release before Arnaud has validated it"). This file says where the sheets are, what a sheet contains and how it is checked. It decides no content.

The examples show the syntax. They are fragments, their numbers do not follow from one to the next, and they propose no content. A text in an example is copied from a transcription or from REQUIREMENTS.md, or it is "…".

## The sheets

All in `docs/content/`:

| File | What it holds |
|---|---|
| `sidewinder.md`, `o2ptima-cm.md`, `symbios-cm.md`, `fx-ccr.md`, `jj-ccr.md`, `revo.md` | One sheet per unit: its model, its worksheets, every list of the unit, every row of every list. In the order proposed by the plan. |
| `cell-types.md` | The cell types and their levels, the definition of the linearity worksheet, and the general rules: the values the application needs and that belong to no unit. |
| `app-texts.md` | The texts the application writes itself and that have no source document: those named by gate 1 of the plan (the disclaimer, the warning on the linearity worksheet, the warning on re-used absorbent, the final question, the two closing lines), and every other text of the interface that Arnaud asks to validate line by line. |
| `VALIDATIONS.md` | Not a sheet: one line per validation of a sheet (see "Validation"). |

Translations are not in these sheets. Their files are defined when the first translation is due.

## Who writes what

1. The `content-drafter` agent drafts a sheet from its sources. It never validates.
2. The `domain-checker` agent, which did not draft the sheet, checks every value and every text against its source. It reports only.
3. Arnaud reads the sheet. He writes on the `Arnaud:` line of a block, or answers in the chat by identifier (R12, V3, Q3).
4. The main session copies his chat answers onto the `Arnaud:` lines. His corrections are applied with his exact words.
5. When every block is accepted and every question is answered, the main session seals the sheet (see "Validation").
6. The file the application ships is generated from the sealed sheet by a script, written with the file format in milestone M2. Nobody writes it by hand.

Who may change a sheet:

| State of the sheet | `content-drafter` | Main session |
|---|---|---|
| Before Arnaud's first answer: every `Arnaud:` line is empty | Everything, except the `Arnaud:` lines, the `History:` lines and the part `## Validation`. | The same. |
| After his first answer, not sealed | Only what its task names, and only in blocks whose `Arnaud:` line is empty. It adds a row only to a list whose `Arnaud:` line is empty. For any other block it reports the change needed. | Copies his answers. Before a block with a filled `Arnaud:` line changes, moves his words to a `History:` line and empties the `Arnaud:` line. Does the same on a list before a row of it is added, removed or moved. |
| Sealed | Nothing. It reports the change needed. | See "Changing a sealed sheet". |

Arnaud may change anything at any time. The `domain-checker` changes nothing. No agent writes, changes or removes an `Arnaud:` line, a `History:` line or the part `## Validation`.

## Syntax of every sheet

### Lines and blocks

A sheet is a Markdown file made of blocks. A block is a heading, which carries an identifier for most kinds of blocks, followed by key lines. There are four kinds of lines and no other:

- an empty line;
- a heading;
- a key line: `- Key: value`, or `- Key V1: value` when the key names an identifier;
- a sub-line: two spaces, then `- Key: value`. It belongs to the key line above it. The only sub-line keys are `Origin`, `Hardware` and `Quote`.

One key is one line: a value is never continued on the next line. The keys of each block, their order and their grammar are in the tables at the end of this document. The script refuses anything else, so that nothing on a sheet escapes the reading.

### Texts, `?` and `none`

- **A text a diver reads is between double quotes,** exactly as the application will show it in English.
- **A line holds at most one quoted string.** It runs from the first double quote of the line to the last one, and nothing follows it. A double quote inside a text needs no escape. Curly quotes are ordinary characters.
- **What is not decided is written `?` followed by the number of its question:** `? (Q4)`. It replaces a whole value or one part of a value, for example the level of a limit. An agent never replaces a `?` by a guess. A `?` is replaced by a value only after its question is answered, and the value then has the origin `ANSWER Q4`.
- **`none` is a value.** It says that something was looked at and is absent. A key that the tables mark as required is never left out.
- **Numbers** are digits, then optionally a point and digits: `60`, `0.18`, `1.00`. Never `.18`, never a comma, never a sign.
- `Question`, `Why`, `What`, `Shown`, `Page` and `Placeholder` hold free text in plain words. The script reads nothing in it, and the rule of one quoted string does not apply to it. The `Arnaud:` line is free in the same way.

### Origins

Nothing is written in round brackets at the end of a value. The origin of a value is on sub-lines under the key it justifies, one line per origin:

```
- Value V1: battery B1, V, optional
  - Origin: REQ "The Sidewinder checklist gets a real field for the computer battery voltage (for statistics purposes). Ticking the box is mandatory and recording the measured voltage is optional."
```

The first word of an origin is one of five:

| Origin | Meaning | What the script checks |
|---|---|---|
| `REQ "<text>"` | A sentence, or several that follow each other, of REQUIREMENTS.md. | The text is found, character for character, in one line of REQUIREMENTS.md. |
| `ANSWER A25`, `ANSWER A26 b` | An answer of Arnaud recorded in the plan: its number, then its letter if it has one. | `docs/step-5/plan.md` holds, after the heading `## Answers from Arnaud`, a line that starts with `- **A25.`. With a letter: a line that starts with `- **A26.` and holds `(b)`, or a line that starts with `- **A26 (b).**`. |
| `ANSWER P30` | A proposed default of the plan, which Arnaud accepted. | The table "Proposed defaults" of the plan has a line that starts with `\| P30 \|`. |
| `ANSWER Q4` | His answer to a question of this sheet. | The block Q4 exists and its `Arnaud:` line is not empty. |
| `ANSWER R12 2026-12-08` | His words kept in the history of a block of this sheet. | The block has a `History:` line that starts with this date. |
| `ANSWER PROTEC "<text>"` | An answer of his recorded in the transcription of a source. | The text is found in the part `## Answers from Arnaud` of that transcription. |
| `PRINTED <address>` | Printed in a source document. | The address resolves (see "Source addresses"). |
| `MANUAL M1` | A sentence of a manual, kept in a Quote block. | The block M1 exists. |
| `PROPOSED` | New wording, or a proposal of the drafter. No source gives it. | Nothing: Arnaud accepts it or changes it. |

An origin says where a value comes from. Whether the source really says what the line says is checked by the `domain-checker` and by Arnaud, not by the script.

A short text that is not the text of a row (a label, an option, a title, a name) has its origin on sub-lines too. When it has no `PROPOSED` line, the script checks that the text equals the text of one of its `PRINTED` or `MANUAL` origins, or is found inside the quote of one of its `REQ` origins. When a printed text was changed, the line has `PROPOSED`, the `PRINTED` origin that shows the printed text, and the `REQ` or `ANSWER` origin that asks for the change.

### Source addresses

A sheet copies its texts from the transcriptions, never from the PDF and never from memory. An address names a place in the transcription of a source. `<KEY>` is the key of a Source block. An item is a block `### S<digits>.<digits>` of the file named by the `Transcription:` line of that source; no other heading is an item.

| Address | What it names | Where the script looks |
|---|---|---|
| `PROTEC S1.2` | The whole text of an item. | The `- Text:` line of the item. |
| `KISS S2.4 part "<text>"` | A piece of the text of an item. | The text must be found in the text of the item. |
| `FXCCR S1.4 sub "<text>"` | One sub-item of an item. | The text must equal one line of the `Sub-items` of the item. |
| `PROTEC S1.2 "<text>"` | A string printed somewhere in an item: a limit, a label beside a blank, a cell of a table under the item. | The text must be found in the block of the item. |
| `PROTEC header "<text>"` | A field of the top of the form. | The part `## Header fields`. |
| `SYMBIOS section "<text>"` | A printed section title. | A heading line that starts with `## Section:`. |
| `PROTEC table "<title>"` | A printed table with a title. | A line that starts with `Table` and holds the title between double quotes. The table is the run of lines starting with `\|` that follows. |
| `KISS other "<text>"` | Any other printed text: a title, a footer, a warning, a note. | The lines before the first `## Section:` heading, except `## Header fields`; the lines between a `## Section:` heading and its first item; the parts `## Printed calculations` and `## Other printed text`. |
| `M1` | A sentence of a manual. | The `Text` of the Quote block M1. |

A quoted string must be found character for character. Nothing is normalised, with one exception: the backticks of a transcription are removed before any comparison. The transcriptions use them only to keep Markdown from changing underscores and asterisks, and they are not printed (for example `docs/step-5/research/sidewinder/kiss-predive-checklist.md`, "Transcription conventions").

A piece of an item (`part`) is used when a row takes only some of the sentences of an item. What the rows leave out of an item is never silent: it is listed under "Source items that are not a row" with its own `part` address, and the script fails while a character of the item is on no row and in no such block.

`docs/step-5/sidewinder-merge-worksheet.md` names the same items with another letter: its P1.2 is item S1.2 of the Protec sheet and its K1.13 is item S1.13 of the KISS checklist. A sheet writes them with the key of the source, as in the examples here: `PROTEC S1.2`, `KISS S1.13`.

### Identifiers

An identifier is a letter code and a number. Every block has one, except the head, the Model part and the Validation part. In a unit sheet:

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
- A source key is at least three capital letters (`PROTEC`, `KISS`), so that it cannot look like an identifier.
- In the shipped file, the identifier of a step or of a value is the identifier of the model, a point, and the `R` or `V`: `sidewinder.R12`, `sidewinder.V4`.

### The `Arnaud:` line and `History:`

Every block that Arnaud validates ends with an `Arnaud:` line.

- **A block is accepted only when its line is `ok` and a date:** `- Arnaud: ok (2026-12-08)` when he wrote it in the file, `- Arnaud: ok (chat, 2026-12-08)` when the main session copied an `ok` he gave in the chat for a block he named.
- **Anything else on the line is an open answer:** a correction, a remark, a question back. It accepts nothing.
- **An empty line accepts nothing.** Silence is never an acceptance.
- **A block that still holds a `?` cannot be accepted.**
- **Only the main session copies a chat answer onto the line,** word for word, between double quotes, followed by `(chat, 2026-12-08)`.
- **When an answered block changes,** for any reason, the main session first moves his words to a `History:` line of the block and empties the `Arnaud:` line. He says `ok` again on what he reads now. `History:` lines are never removed.

```
- History: 2026-12-08, … , Arnaud: "…"
- Arnaud:
```

A `History:` line is: the date of his words, a comma, what changed after them (free text without double quotes), a comma, `Arnaud:` and his words between double quotes.

What each `Arnaud:` line accepts: the keys of its own block. Two blocks accept more:

- **A list:** its title, its kind and the order of its rows. Its line is emptied when a row of the list is added, removed or moved.
- **A question:** its `Arnaud:` line holds his answer, in his words, not an `ok`. A question is answered when this line is filled and no `? (Qn)` with its number is left in the sheet.

## A unit sheet

The parts come in this order: the head, `## Sources`, `## Model`, the worksheets, the lists, `## Source items that are not a row`, `## Questions for Arnaud`, and `## Validation` once the sheet is sealed. The two parts before `## Validation` are always written, also when they are empty.

### Head

```
# Content sheet: Sidewinder

- Sheet: unit
- Format: 2
- Last numbers: L1 S1 R14 V3 Q5 O0 B1 W1 C4 M1 N2
- Removed: none
```

`Sheet` is `unit`, `cell types` or `application texts`. `Last numbers` gives every kind of the sheet, in the order of the table of identifiers, with `0` when none was given yet. `Removed` is `none` or the removed identifiers, separated by commas. The head has no key that says whether the sheet is validated: only the part `## Validation` says it.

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
- Document: "…"
  - Origin: PROPOSED
- Revision: "MSL 72.161 Jetsam/Orca Spirit manual R.5"
  - Origin: PRINTED KISS other "MSL 72.161 Jetsam/Orca Spirit manual R.5"
- Address: https://www.kissrebreathers.com/_files/ugd/813ebd_201f8e67b65d4ed59bc9d910ecf28a0b.pdf
- SHA-256: f9688b000549637f8033f3def4219fce0762538802ba2c619b91efa56317264f
- Transcription: docs/step-5/research/sidewinder/kiss-predive-checklist.md
- Arnaud:
```

- `Document` and `Revision` are what the "About" tab of a checklist shows (REQUIREMENTS.md: "That tab also names the manufacturer's document and revision the checklist was made from."). They are texts a diver reads, so the block has an `Arnaud:` line. `Revision` is a quoted text with its origin, or `none printed`. `none printed` is not a text: what the tab shows then is a text of `app-texts.md`.
- A document that is in the repository has `File`. A document that is not has `Address` and `SHA-256` in its place, as the evidence files of step 3 do.
- **A source counts as present when its transcription is in the repository.** A row can only cite a source that has a transcription, or a Quote block.

One Quote block per sentence of a manual that the sheet uses and that is not an item of a transcription:

```
### Quote M1
- From: KISS
- Page: PDF page 24
- Text: "(Longer is not necessary and will damage the diaphragm.)"
- Evidence: claims sidewinder
```

`Evidence` says what the text is checked against:

- `claims <slug>`: the verified claims of `docs/step-3/evidence/claims.json`. The script looks in the entry whose `slug` is given, among the `result.claims` whose `quote_found` is true, for a `quote` that contains the text, character for character. It prints the `source_id` and the `locator` of the claim it found, for the `domain-checker` to compare with `From` and `Page`.
- `transcription`: the text is found in the transcription of the source named by `From`.

A Quote block has no `Arnaud:` line: he validates the row that shows the sentence.

### Model

```
## Model
- Id: o2ptima-cm
- Name: "O2ptima CM"
  - Origin: REQ "The O2ptima CM exists with 3 or 4 cells: we support both, as both exist in the real world."
- Cells allowed: 3, 4
  - Origin: REQ "The user chooses 3 or 4 cells when creating the unit, and with 4 the checklist shows a fourth millivolt blank."
- Cells by default: ? (Q1)
- Arnaud:

### Option O1
- Name: "…"
  - Origin: PROPOSED
- Arnaud:

### Battery B1
- Name: "…"
  - Origin: PROPOSED
- Arnaud:
```

- `Id` is permanent: small ASCII letters, digits and hyphens, starting with a letter. It is never shown to the diver.
- `Cells allowed` lists the numbers of cells a unit of this model may have. `Cells by default` is one of them.
- An Option block is one piece of hardware that a unit has or has not. Its name is read by the diver when a unit is created. `Hardware` lines cite it.
- A Battery block is one battery of the unit (REQUIREMENTS.md: "A battery has no identity: a series of voltages per battery of the unit is enough."). A battery value cites it, so that the same battery read in two lists is one series.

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
- There is one Column block per column or per line of the table: the direction that is not the cells. The block is called Column in both cases.
- `Label` is what the diver reads. With a `PRINTED` origin that is a `table` address, the script checks that the label equals one cell of that table.
- With a definition, each column names the part of the definition it shows: `Part: WP1`. What the part holds and how it is computed is in `cell-types.md`, once.
- With `printed table`, each column defines itself with the keys of a part (`Filled`, `Holds`, `Formula`, `Shown`, `Limit`, see "The cell types sheet"), and the Worksheet block may hold `Rule` lines that compare two columns.
- A linearity that no form prints (REQUIREMENTS.md: "Where both readings exist, the linearity is computed.") is a Worksheet block whose labels have the origin `PROPOSED`.
- `Shows` names a text of `app-texts.md` shown with the worksheet, for example a warning.

A step says which columns are filled at that step with `Fills` (see "Rows"). The numbers are then not written again as values.

### Lists

A unit has one or several lists, in the order in which the application shows them (default P22 of the plan).

```
## List L1
- Title: "…"
  - Origin: PROPOSED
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

Every list has at least one section. A list whose source prints no section title has one section with `Title: none`: `none` is the only title that is not a quoted text.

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
- Label V1: "…"
  - Origin: PROPOSED
- Printed limit: PROTEC S1.2 "(>1.25V)"
- Limit V1: ? (Q1) when ? (Q1) 1.25 V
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
  - Origin: PRINTED PROTEC S1.11 part "Perform negative check on air"
- Value: none
- Printed limit: PROTEC S1.11 "(should hold .18/.19)"
- Limit: ? (Q3)
- Duration: 60 s, maximum, keep going no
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
| `sub-step` | A line printed under a step (REQUIREMENTS.md: "They are shown under their step."). It names the row above it with `Parent`. |
| `note` | Printed text that is not a step (REQUIREMENTS.md, "Printed notes"), or a sentence shown with a step. With `Parent`, it is shown with that row. |
| `reminder` | A step shown without a tick (REQUIREMENTS.md: "A reminder that is one step inside a checklist, such as the FX CCR pre-jump drill, is shown in place, without a tick."). Every step of a reminder list is a `reminder`. |
| `header` | A field of the top of the form. It is written under the list, before its first section. |
| `worksheet` | The place where a whole worksheet is shown. It has no text of its own: `Worksheet: W1`. |

`Parent` names a row that comes before in the same section. The parent of a `sub-step` may be a `step`, a `reminder`, a `note` or another `sub-step`.

A `header` row has `Field`: `diver`, `date`, `location` or `buddy` for the four fields that the application keeps for every checklist (REQUIREMENTS.md: "pre-fill user data (name, date, time)"; ""Dive Location" and "Dive Buddy" are optional fields that any checklist can have"), or `other`. With `other` the row has one `Value` line. The `Text` of a header row is its label.

#### Text and source

`Text` is what the diver reads. `Source` says where it comes from: one `Source` line per item the row stands for, each with a status.

| `Source` | Meaning | The script |
|---|---|---|
| `as printed, <address>` | The text of the row is the text of this address. | Compares the two, character for character. |
| `changed, <address>` | The row stands for this item, and its words come from it, with a difference: a corrected spelling, another style, an adapted word. | Asks for a `Printed` line and a `Why`. |
| `merged, <address>` | This item is the same step as the row, and the row keeps the words of another item. | Asks for a `Printed` line and a `Why` whose origin is a `REQ` or an `ANSWER`: two steps of two documents are the same step only where Arnaud said so. |
| `new` | The row comes from no source item. | Asks for a `Why`. No other `Source` line is allowed. |

- A row has at most one `as printed` line. A row that merges two documents keeps one `as printed` line, so the words kept from one document are still compared with it.
- **`changed` against `new`:** a source item written again in other words is `changed`, however different the words. `new` is only for a row that no source item stands behind, for example a step that REQUIREMENTS.md adds.
- After a `changed` or `merged` line that cites a whole item comes a `Printed` line with the same address and the printed text, so that Arnaud reads both texts. With another form of address the printed text is already in the address.
- `Why` says in plain words what differs, or why the row exists. Its origins are the sentence of REQUIREMENTS.md or the answer that asks for it; if there is none, `PROPOSED`. Every difference and all new wording is a proposal for Arnaud.
- A row that takes only some sentences of an item cites them with `part`. The status is still `as printed`, `changed` or `merged`.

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

- `{V7}` is a value of the row. `{V7.2}` is the second cell of a value that is `per cell`, in the order of the dive computer. `{C1}` and `{C1.2}` are the same for a worksheet column that the row fills.
- A placeholder may be written more than once when several printed blanks are one value.
- In a `sub-step`, a placeholder may name a value of the step above it.
- A value that has no placeholder is a field of the row, with its label.
- A text made of several printed cells (the transcriptions write the cell boundary as ` | `) is written cell by cell, one `Text` line per cell, in order. The script joins the lines with ` | ` before it compares.

The format does not decide whether the application shows a field inside the sentence or under it.

#### Step and role

`Step` is `mandatory` or `optional` (REQUIREMENTS.md: "a checklist can be completed with a step left unanswered if and only if that step is marked optional"; "A step that is not optional cannot be skipped."). `mandatory` is the general case and needs no origin. `optional` needs one.

`Role` marks a step to which REQUIREMENTS.md gives a behaviour of its own. It has an origin.

| `Role` | The behaviour, in REQUIREMENTS.md |
|---|---|
| `negative check` | "the default is 60 seconds for the negative check, as a maximum" |
| `positive check` | "We can offer to redo the positive check"; "on every checklist that has a positive check" |
| `pre-breathe` | "The step can stay unticked when the checklist is completed" |

A row has no `Role` line, or one line per role: a step that holds two tests has two. The format has no link between a row where a test starts and a later row where it is confirmed: each row is written for itself.

#### Values

`Value: none` says that the step has no value of its own: it is a tick only, or a tick with worksheet columns when it has a `Fills` line. Otherwise the row has one `Value` line per value, each with a permanent identifier:

```
- Value V1: <type>, <unit>, <required | optional>
- Value V2: <type>, <unit>, <required | optional>, per cell
```

| Type | Answer type of the plan ("Data model") | Unit |
|---|---|---|
| `number` | number with a unit | one of the list below, or `none` |
| `choice` | choice | `none` |
| `text` | text | `none` |
| `date` | date | `none` |
| `cell millivolts in air`, `cell millivolts in oxygen` | cell value | `mV` |
| `battery B1` | battery value, for the battery B1 of the Model part | `V` or `%` |
| any type with `per cell` | cell value | as above |
| `Value: none`, no `Fills` line | tick | |
| a `Fills` line, with `Value: none` or with values | worksheet, beside the values if any | |

- **`per cell`** means one value per cell of the unit, in the order of the dive computer (REQUIREMENTS.md: "The cells are entered in the order of the dive computer."). The number of cells comes from the unit, never from the sheet. The two millivolt types are always `per cell`. `number` and `date` may be.
- **`required` or `optional`** is about the value. It is separate from `Step`, which is about the tick.
- **The units** are a closed list. A unit that is not on it is written `? (Qn)`; the list grows only with a new version of this format.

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

Each value has a `Label` line: the text the diver reads beside the field, with its origin, or `none` when the field has no label of its own. A `choice` has one `Option` line per option, each a quoted text with its origin:

```
- Value V3: choice, none, ? (Q2)
  - Origin: PROPOSED
- Label V3: none
- Option V3.a: "…"
  - Origin: PROPOSED
- Option V3.b: "…"
  - Origin: PROPOSED
```

#### Limits

The printed words and the machine form are two lines.

`Printed limit` keeps what the form prints, with its address. It is checked against the transcription. It is written also when no machine limit follows.

`Limit` is what the application applies. It names the value it judges and says, in plain words, which values raise the level:

```
- Limit V1: <level> when <word> <number> <unit>
```

| Word | The level is raised when the value is |
|---|---|
| `below` | smaller than the number. The number itself does not raise it. |
| `at or below` | smaller than the number, or equal to it. |
| `above` | larger than the number. The number itself does not raise it. |
| `at or above` | larger than the number, or equal to it. |

- The level is `info`, `warning` or `critical` (REQUIREMENTS.md: "there are three levels, info (in blue for example), warning (in orange) and critical warning (in red)").
- A range is two lines, one per end. Each end then has its own word and its own origin.
- **The drafter never turns a printed limit round by guessing.** A form prints a sign or a word beside a number, for example "(>1.25V)". The machine form needs the side that raises the level. If no source says which values raise the level, or whether the printed number itself does, that part is `? (Qn)`.
- Each part of the line may be `? (Qn)`: the level, the word, the number, the unit.
- **`none` is a decision and is written.** Every value has at least one `Limit` line: `- Limit V2: none` when it has no limit. A row with `Value: none` has `- Limit: none`. When the row has a `Printed limit` line, `none` needs an origin: the printed limit then stays a text to confirm.
- `none` means no limit of this checklist. The levels of the cell type still apply to a cell value (REQUIREMENTS.md: "When a checklist gives its own range for a value and the cell type has its own levels, the most conservative of the two applies.").
- A `Limit` line always names a value. A printed limit on a row with no value is `Printed limit` and `- Limit: none` with its origin, or `- Limit: ? (Qn)`.

#### Rule between two answers

For a comparison of two values of the same run (plan, "Data model"):

```
- Rule: <level> when <identifier> <word> <identifier>
- Rule: <level> when <identifier> more than <number> <unit> from <identifier>
- Rule: <level> when <identifier> <number> <unit> or more from <identifier>
```

The words are those of a limit; the first identifier is compared with the second. The two last forms are a tolerance: the level is raised when the two differ by more than the number, or by the number or more. The identifiers are values, or columns of one worksheet. A rule on values is written on the row of the value named first, a rule on columns in its Worksheet block. Every rule has an origin. Each part may be `? (Qn)`.

#### Durations

`Printed duration` keeps what the form prints, like `Printed limit`. `Duration` is what the application applies:

```
- Duration: <number> <s | min>, <minimum | maximum>, keep going <yes | no>
- Duration: default, <minimum | maximum>, keep going <yes | no>
- Duration: none
```

- `minimum`: the test lasts at least this long. `maximum`: the timer stops at this value.
- `keep going` says whether the diver may let the timer run on. **A maximum never offers it** (REQUIREMENTS.md: "Where a duration is a maximum, the possibility to keep going is not offered."): the script refuses `maximum, keep going yes`.
- **`default` carries no number.** It is allowed only on a row whose `Role` is `negative check` or `positive check`. The number is written once, in the general rules of `cell-types.md`, in the block whose `Default for` is that role. The kind written on the row must be the kind of that block.
- The origin says where the duration comes from: `PRINTED` (the form), `MANUAL`, `REQ` or `ANSWER` (Arnaud), `PROPOSED`.
- Each part may be `? (Qn)`.
- A row has one `Duration` line. A row with several roles may have one `Duration` line per role instead: each then ends with `, for <role>`.
- `Duration: none` needs an origin when the row has a `Printed duration` line.

#### Hardware

`Hardware` says for which units the row exists: `always`, the identifier of an option (`O1`), or `not O1`. It is checked against the Option blocks.

The same key, as a sub-line, limits one value or one limit to an option:

```
- Limit V2: ? (Q6) when ? (Q6) 6.5 V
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

**One rule for a value, a limit, a rule, a duration or a role printed inside a sub-item: it is written on the row that holds the tick.** Start from the row where it is printed and go up through `Parent` to the first row whose `Step` is `mandatory` or `optional`. A sub-step whose `Step` is `none` or `?` therefore carries no `Role`, `Value`, `Label`, `Option`, `Printed limit`, `Limit`, `Rule`, `Printed duration`, `Duration` or `Fills` line. The `Printed limit` and `Printed duration` lines of the step keep the printed words, and the same words are in the text of the sub-step row, so their place is not lost. A sub-step with its own tick is written like a step.

#### Worksheet columns and application texts

- `Fills: W1 C1, C2` names the worksheet and the columns that are filled at this step, by the diver or by the application (REQUIREMENTS.md: "The worksheet needs to be shown at the relevant steps of the checklist: it cannot be filled in one go."). The row then has no `Value` line for these numbers: a step that only fills columns has `Value: none`, `Limit: none` and its `Fills` line.
- A `worksheet` row only marks where the whole table is shown. A list may have none.
- `Shows: TX4` names a text of `app-texts.md` that the application shows with the row, for example a warning. A sentence of a source shown with a row is a `note` row with `Parent`, as R12 above.
- `Questions: Q3, Q7` lists the questions about the row that no `? (Qn)` of the row shows, for example whether the row is kept. Every block with an `Arnaud:` line may have this key.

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
- Question: …
  - Quote: PRINTED PROTEC S1.2 "(>1.25V)"
- Arnaud:
```

`About` lists the blocks the question is about, by identifier (`Model` for the Model part), and may add values. `Quote` sub-lines give the sentences the question rests on; they are written and checked like origins, without `PROPOSED`.

## The cell types sheet

`cell-types.md` has the head of every sheet, then four parts in this order: `## Cell types`, `## Levels`, the worksheet definitions, `## General rules`; then `## Questions for Arnaud` and `## Validation`.

### Cell types and levels

```
## Cell types

### Cell type CT1
- Name: "…"
  - Origin: PROPOSED
- Kind: galvanic
  - Origin: REQ "Some cells are galvanic, others are solid state sensors."
- Arnaud:

## Levels

### Level LV1
- Cell type: CT1
- Quantity: millivolts in air
- Limit: info when below 10 mV
  - Origin: REQ "mV in air: below 10 mV is an info, below 9.5 mV is a warning and below 9 mV is a critical warning."
- Arnaud:
```

- `Kind` is `galvanic` or `solid state`.
- One Level block per level. `Cell type` is the identifier of a cell type, or `all`.
- `Limit` has the grammar of a limit of a unit sheet, without a value identifier: the quantity is what it judges. Each part may be `? (Qn)`.
- `Quantity` is one of a closed list, taken from the section "O2 cells" of REQUIREMENTS.md:

| `Quantity` | In REQUIREMENTS.md | Units |
|---|---|---|
| `age from installation` | "The limit is 12 months from the date of installation by default, and it is a configurable setting." | `months`, `years` |
| `age from manufacture` | "a second warning at 18 months from the date of manufacture" | `months`, `years` |
| `millivolts in air` | "mV in air: below 10 mV is an info, below 9.5 mV is a warning and below 9 mV is a critical warning." | `mV` |
| `millivolts in oxygen` | "mV in O2: we don't want to dive with cells below 35 mV." | `mV` |
| `linearity` | "Linearity: below 75% is a critical warning." | `%` |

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
- Shown: 2 decimals, cut
  - Origin: REQ "That value is cut, not rounded: 74.996 is shown as 74.99 and raises the critical warning."
- Limit: critical when below 75 %
  - Origin: REQ "I wouldn't dive with a number below 75%: it is a critical warning."
- Arnaud:
```

A definition has one Part block per thing noted or computed for each sensor (REQUIREMENTS.md, "Linearity worksheet", "For each sensor"). The constants of the worksheet and its limit are lines of its parts, each with its origin.

- `Filled` is `by the diver`, `by the application`, or `printed` for a line that the form prints already filled.
- `Holds` says what the part is: a type and a unit as for a value, and `required` or `optional` when the diver fills it. One more type exists here: `linearity`, the result that the levels of quantity `linearity` judge.
- `Formula`, only when the application fills the part, is `<identifier> divided by <identifier>` or `<identifier> divided by <number>`. No other operation exists (REQUIREMENTS.md: "A general formula editor is not wanted for now").
- `Shown` is `<whole number> decimals, <cut | rounded>`.
- `Limit` as in a Level block.
- `Shows` on the definition names a text of `app-texts.md` shown with every worksheet of this definition.

### General rules

One block per value that the application needs and that belongs to no unit and to no cell type. REQUIREMENTS.md gives them, for example: the default durations of the negative and positive checks, the delay before the offer to redo the positive check, the month before a cell limit, the day used when a manufacture date has no day, the level of a failed step.

```
## General rules

### General rule GR1
- What: duration of the negative check when neither the checklist nor the manual gives one
- Value: 60 s
  - Origin: REQ "When neither the checklist nor the manufacturer's manual gives a duration for the negative or the positive check, the default is 60 seconds for the negative check, as a maximum, and 3 minutes for the positive check."
- Kind: maximum
  - Origin: REQ "the default is 60 seconds for the negative check, as a maximum"
- Default for: negative check
- Arnaud:
```

- `What` says in plain words what the value is. The diver does not read it.
- `Value` is a number and a unit, a number alone, or a level (`info`, `warning`, `critical`). It may be `? (Qn)`.
- `Kind`, only for a duration, is `minimum` or `maximum`.
- `Default for`, only for the two default durations, is `negative check` or `positive check`. It is what a `Duration: default` line of a unit sheet resolves to.

The numbers are in `cell-types.md` only. They are not repeated on a unit sheet and not in this document, except inside quoted sentences.

## The application texts sheet

`app-texts.md` has the head of every sheet, then `## Texts`, `## Questions for Arnaud` and `## Validation`. One Text block per text that the application writes itself:

```
## Texts

### Text TX1
- Text: "Always perform a bubble check"
  - Origin: REQ "When the checklist is validated, we show these 2 lines, for every CCR: "Always perform a bubble check" and "Always know your PO2"."
- Shown: after a checklist is completed, not after an abort
- Arnaud:
```

- `Text` follows the rule of a short text: with no `PROPOSED` origin, it must be found inside the quote of one of its `REQ` origins. A text that REQUIREMENTS.md does not give word for word is `PROPOSED`, with the `REQ` or `ANSWER` origin that asks for it.
- `Shown` says in plain words on which screen and at which moment the diver reads it.
- A value that the application puts in the text is a placeholder between braces with a name in small letters: `{limit}`. Each has a line `- Placeholder {limit}: <what the application puts there>`.
- The identifier is what the unit sheets cite with `Shows`, and what the code names.

## Validation

### Sealing

Only the main session seals a sheet, with `python3 -I tools/content/sheet.py seal`, when Arnaud has said that he validates the sheet. A validation is said, never inferred.

`seal` refuses a sheet that:

- fails a check;
- holds a `?`;
- has an `Arnaud:` line that is not an `ok` with its date, on a block that is not a question;
- has a question whose `Arnaud:` line is empty;
- already has a part `## Validation`.

It then writes the last part of the sheet:

```
## Validation

- Validated by Arnaud on: 2026-12-20
- His words: "…"
- Fingerprint: sha256:…
```

**The fingerprint** is the SHA-256 of the bytes of the file, from its first byte to the byte before the line `## Validation`. So that the same text always gives the same bytes, a sheet has no carriage return, no space at the end of a line and no byte order mark, and nothing follows the three keys of the part.

**Every seal is also one line of `docs/content/VALIDATIONS.md`,** added by `seal` and changed by nobody but the main session:

```
- sidewinder.md, 2026-12-20, sha256:…, L1=1, "…"
```

The line gives the sheet, the date, the fingerprint, the version of each list (separated by spaces; `-` for a sheet without lists) and his words. Lines are added at the end and never removed. `check` compares a sealed sheet with the last line of its name: the date, the words, the fingerprint and the versions must be the same, and the fingerprint must be that of the file. A sheet whose seal was written again by hand, or whose validation part was changed, no longer matches. This makes a change visible in a review; it does not make it impossible.

`tools/check.sh` (not written yet) runs `check` on every sheet and fails if one fails. `FORMAT.md` and `VALIDATIONS.md` are not sheets and are not checked this way.

### Drafts

A sheet that is not sealed can only produce a file marked as a draft. For a unit, the application then shows the notice that REQUIREMENTS.md asks for in "Platform and distribution"; its text is a block of `app-texts.md`. A public release is built only from sealed sheets (plan, gate 1).

The generator is specified with the file format, in M2. This document does not say what a draft file holds where the sheet has a `?`, nor how a shipped file is tied to the fingerprint of its sheet: both belong to that specification.

### Changing a sealed sheet

1. Arnaud asks for the change, or agrees to it.
2. The main session removes the part `## Validation`. The line of `VALIDATIONS.md` stays.
3. In each block that changes, his `ok` moves to a `History:` line and the `Arnaud:` line is emptied. The blocks that do not change keep their `ok`.
4. The `Version` of each list that changes goes up by one. A list changes when one of its blocks changes, or a block that it shows: a worksheet, an option, a battery, a source.
5. The change is made and checked. Arnaud says `ok` on each changed block, then validates the sheet again.
6. The main session seals. `seal` refuses a sheet whose fingerprint differs from its last line of `VALIDATIONS.md` while no list has a higher version, and a list whose version went down.

Between the two seals the sheet is a draft again.

## What the script checks

`python3 -I tools/content/sheet.py check docs/content/<sheet>.md` runs every check below and prints one line per failure: the file, the line, the number of the check and what is wrong. Its exit code is 0 only when no check fails. It writes nothing.

In every check, "the text of an address" is the string the address names (see "Source addresses"), with the backticks of the transcription removed. In a transcription, a quoted string runs from a double quote to the next one.

**The file**

1. The bytes are valid UTF-8. There is no byte order mark, no carriage return, no tab and no space at the end of a line. The file ends with one line feed.
2. Every line is empty, a heading, a key line or a sub-line. A sub-line comes after a key line or after another sub-line.
3. The parts come in the order given for the kind of sheet. Every heading has the form given in this document. Every block has all its required keys and no other key than those of its table, in the order of the table. A key is repeated only where the table says so.
4. Every value has the grammar of its table. Outside the free text keys, a line has at most one quoted string, from its first to its last double quote, and nothing follows it, and every `?` is followed by ` (Q<number>)`.
5. `Sheet` is `cell types` in `cell-types.md`, `application texts` in `app-texts.md` and `unit` in any other sheet. `Format` is `2`.

**Identifiers**

6. No identifier heads two blocks or two `Value` lines. No two Source blocks have the same key. A source key is three capital letters or more.
7. For each kind of identifier: the numbers used in the sheet and the numbers listed in `Removed` have nothing in common, and together they are every number from 1 to the number given in `Last numbers`. For the options of a choice: the letters used and the letters removed have nothing in common, and together they are every letter from `a` to the last one.
8. Every identifier that a line cites exists in the sheet: `Parent`, `Worksheet`, `Fills`, `Hardware`, a battery in a `Value`, the value of a `Label`, `Option`, `Limit` or `Rule`, a placeholder, `Made from`, `Shown after`, `From`, `About`, `Questions`, `Cell type`, the identifiers of a `Formula`, an `ANSWER` or `MANUAL` origin, a source key in an address.
9. Every identifier of another sheet exists there: `Definition` and `Part` in `cell-types.md`, `Shows` in `app-texts.md`. When the other sheet does not exist yet, the script prints "not checked" for the line and does not fail.

**Sources and texts**

10. In each Source block, the file of `Transcription` exists. The block has `File`, and that file exists, or it has `Address` and `SHA-256` (64 hexadecimal digits). The script downloads nothing.
11. Every address resolves, as the table of addresses says. For a `sub` address, the text equals the quoted string of one line of the `Sub-items` of the item: a line that follows the line starting with `- Sub-items`, before the next line starting with `- `, and that starts, after its spaces, with `- "`.
12. For each Quote block, the `Evidence` holds the `Text`, as "Sources" says.
13. For each row with an `as printed` line: the `Text` lines of the row, joined with ` | `, are compared with the text of the address. A pattern is made from the joined text: each placeholder stands for one or more underscores, every other character for itself. The pattern must match the whole text of the address, and the number of placeholders must be the number of runs of underscores in it.
14. Each `Printed` line of a row or of an N block has the address of the `Source` or `Item` line before it, and its quoted string equals the text of that address.
15. A row has `new` alone, or one or more lines with an address, of which at most one is `as printed`. Each `changed` or `merged` line that cites a whole item is followed by its `Printed` line. A row with a `changed`, `merged` or `new` line has a `Why` with at least one origin. For `merged`, one of them is a `REQ` or an `ANSWER`.
16. For each `Document`, `Revision`, `Name`, `Title`, `Label`, `Option` and, in `app-texts.md`, `Text` that is a quoted text: it has at least one origin. If none is `PROPOSED`, the text equals the text of one of its `PRINTED` or `MANUAL` origins, or is found in the quote of one of its `REQ` origins. With a `PRINTED` origin that is a `table` address, the text equals the title of the table or one of its cells, the spaces at both ends of a cell removed.
17. Every origin and every `Quote` sub-line passes the check of its kind (table of "Origins"). An origin is present where the tables ask for one.
18. Every placeholder of a `Text` names a value of the row, a value of the step above for a `sub-step`, or a column named by the `Fills` of the row. `{V7.2}` and `{C1.2}` are allowed only for a value that is `per cell` and for a worksheet column.

**Nothing dropped**

19. Each item of each transcription named in `## Sources` is cited as a whole exactly once, by a `Source` line of a row or by the `Item` line of an N block; or it is cited only by `part` addresses of such lines, and then, once the first place of each cited piece is marked in the text of the item, every character left is a space. An item cited both as a whole and by a piece fails. `Printed limit`, `Printed duration`, origins and quotes do not count.
20. Each label of the part `## Header fields` of each transcription (the first quoted string of each line that starts with `- "`) is the text of a `header` address in a `Source` line or in an `Item` line. Each sub-item (check 11) of an item that a row cites is the text of a `sub` address in a `Source` line or in an `Item` line.
21. Printed limits. For each item that a `step` row cites, the script reads the line `- Printed limits:` of the item (`- Accepted range in the page script:` where the transcription has that line instead). The line has no entry when its value starts with `none`. It has one entry when its value is not empty. Otherwise each line under it that starts with two spaces and `- ` is one entry. For each entry, a `Printed limit` line of the sheet cites this item and its quoted string is found in the entry. And on a row with a `Printed limit` line, the `Limit` lines are not all `none` without an origin.
22. Printed durations. The same with `- Printed durations:`, `Printed duration` and `Duration`.
23. Values to write. The same reading of `- Values to write:`. When the item has at least one entry, the rows that cite it have a `Value` line with an identifier or a `Fills` line; or one of them has `Value: none` with an origin.

**Rows**

24. Each row has the keys that the table allows for its `Kind`. In a `reminder` list, every row is a `reminder`, a `note` or a `sub-step`, and has none of the keys that "Lists" forbids there. `header` rows are under their list, before its first section, and no other row is. A `reminder` row never has `Step`, `Role`, `Value`, `Label`, `Option`, `Printed limit`, `Limit`, `Rule`, `Printed duration`, `Duration` or `Fills`.
25. Every `step` row has `Step`, `Value`, `Limit`, `Duration` and `Hardware`.
26. `Parent` names a row of the same section that comes before. Every `sub-step` has one. A `sub-step` whose top parent is a `step` has `Step`; any other `sub-step` has none.
27. A `sub-step` whose `Step` is `none` or `? (Qn)` has no `Role`, `Value`, `Label`, `Option`, `Printed limit`, `Limit`, `Rule`, `Printed duration`, `Duration` or `Fills` line. A `sub-step` whose `Step` is `mandatory` or `optional` passes check 25.
28. Values. A row has `Value: none`, or `Value: ? (Qn)`, or `Value` lines with identifiers, never a mix. Each value has one `Label` line, except on a `header` row, where it has none. A `choice` has two `Option` lines or more; no other type has one. The unit is one that the table of types allows. The two millivolt types are `per cell`; `choice`, `text` and `battery` never are. A `header` row has a `Value` line only with `Field: other`, and then exactly one.
29. Limits. A row with `Value: none` or `Value: ? (Qn)` has `Limit: none` or `Limit: ? (Qn)`, once. Otherwise each value of the row has at least one `Limit` line with its identifier, and the row has no `Limit` line without one. A `header` row never has a `Limit`, `Rule` or `Duration` line. A `Limit` line that is neither `none` nor a whole `? (Qn)` has an origin. A `Printed limit` line comes before the `Limit` lines.
30. Rules. Both identifiers are values, or both are columns of the worksheet whose block holds the rule. A rule on values is on the row of the first one. Every rule has an origin.
31. Durations and roles. `maximum` never comes with `keep going yes`. `default` needs a `Role` `negative check` or `positive check` on the row; `cell-types.md` has exactly one General rule block whose `Default for` is that role, and its `Kind` is the kind of the line. When `cell-types.md` does not exist yet, the script prints "not checked" for the line and does not fail. A `step` row, and a `sub-step` with its own tick, has one `Duration` line without `, for <role>`; or it has several, each ending with `, for <role>`, each for a different `Role` line of the row. A `Duration` that is neither `none` nor a whole `? (Qn)` has an origin. Each `Role` has an origin. `Step: optional` has an origin.
32. Hardware. Each `Hardware`, as a key or as a sub-line, is `always`, an option of the Model part, `not` and an option, or `? (Qn)`.
33. Worksheets. Each `Fills` names a worksheet and columns of that worksheet. Each column is named by at least one `Fills` line of the sheet, unless its own `Filled` is `printed`. A column has `Part`, when the worksheet has a definition, or `Filled` and `Holds`, when it is a `printed table`, never both. A part filled `by the application` has a `Formula`; no other part has one. A `worksheet` row names a worksheet.
34. Place. For each list and each source: take the rows of the list that have no `Place` line, in the order of the file, and for each the first `as printed` or `changed` line that cites an item of that source. From one row to the next, the items never go back in the order of the transcription. `Place: moved` has an origin.
35. Lists. Each list has at least one section and each section at least one row. `Made from` names Source blocks, and every source that a row of the list cites is in it. `Shown after` is on `reminder` lists only and names `checklist` lists. `Cells by default` is one of `Cells allowed`.

**Questions and answers**

36. For every `? (Qn)` in a block: the block Qn exists and its `About` names the block. For every question named in a `Questions` line: it exists and its `About` names the block. Every identifier of an `About` exists.
37. Each `Arnaud:` line of a block that is not a question is empty, or `ok (<date>)`, or `ok (chat, <date>)`, or other words. A block that holds a `? (Qn)` has no `ok`. Each `History:` line has the form given in "The `Arnaud:` line and `History:`", and comes before the `Arnaud:` line of its block.

**The seal**

38. A sheet with a part `## Validation`: the part has its three keys and nothing after them. The fingerprint equals the SHA-256 of the bytes before the line `## Validation`. The sheet passes what `seal` asks: no `?`, every `Arnaud:` line an `ok`, every question answered.
39. A sheet with a part `## Validation`: the last line of `docs/content/VALIDATIONS.md` that starts with its file name has the same date, fingerprint, list versions and words.

`python3 -I tools/content/sheet.py seal docs/content/<sheet>.md --date <date> --words "<his words>"`:

40. refuses a sheet that already has a part `## Validation`;
41. runs checks 1 to 37 and refuses a sheet that fails one, or for which a check printed "not checked";
42. refuses a sheet that holds a `?`, an `Arnaud:` line that is not an `ok` on a block that is not a question, or a question whose `Arnaud:` line is empty;
43. when `VALIDATIONS.md` has a line for this sheet: refuses a list whose `Version` is lower than in the last such line, and refuses a sheet whose fingerprint differs from that line while no list has a higher `Version`;
44. writes the part `## Validation` at the end of the sheet and adds the line to `VALIDATIONS.md`.

**What the script cannot check.** The `domain-checker` and Arnaud check it:

- that an origin really says what its line says, and that two items called `merged` are the same step;
- that printed text with no identifier of its own is on the sheet: the tables, the notes and the other printed text of a transcription. The script checks only that what the sheet cites exists;
- that every printed limit, duration and blank of an item is on the sheet when the transcription lists several on one line: checks 21 to 23 count lines;
- that a block did not change after its `ok`. The script keeps no memory of a sheet. The main session commits a sheet after each round of answers, and the `domain-checker` compares the blocks that carry an `ok` with the commit in which the `ok` was given (`git log -p`).

## Tables of keys

"Required" means that the key is always written. "Origin" says whether the line needs at least one `Origin` sub-line. `QM` is `? (Q<number>)`; a key or a part marked "or QM" may be replaced by it. The keys of a block come in the order of its table.

Shared grammar:

```
NUMBER   = digits, then optionally a point and digits
DATE     = YYYY-MM-DD
UNIT     = mV | V | bar | % | s | min | h | months | years
LEVEL    = info | warning | critical
WORD     = below | at or below | above | at or above
LIMIT    = LEVEL when WORD NUMBER UNIT            (each part or QM)
ROLE     = negative check | positive check | pre-breathe
TYPE     = number | choice | text | date | cell millivolts in air
         | cell millivolts in oxygen | battery B<n>
VALUE    = TYPE, UNIT or none, required | optional[, per cell]      (each part or QM)
HOLDS    = TYPE or linearity, UNIT or none[, required | optional]   (each part or QM)
HARDWARE = always | O<n> | not O<n>
ADDRESS  = <KEY> S<n>.<n>
         | <KEY> S<n>.<n> part "<text>"
         | <KEY> S<n>.<n> sub "<text>"
         | <KEY> S<n>.<n> "<text>"
         | <KEY> header "<text>"
         | <KEY> section "<text>"
         | <KEY> table "<title>"
         | <KEY> other "<text>"
         | M<n>
ORIGIN   = REQ "<text>"
         | ANSWER A<n> | ANSWER A<n> <letter> | ANSWER P<n> | ANSWER Q<n>
         | ANSWER <block identifier> DATE | ANSWER <KEY> "<text>"
         | PRINTED ADDRESS
         | MANUAL M<n>
         | PROPOSED
```

Sub-lines:

| Key | Under | Value |
|---|---|---|
| `Hardware` | `Value` with an identifier, `Limit` | `HARDWARE` or QM. Written before the `Origin` sub-lines. |
| `Origin` | any key line that the tables mark | `ORIGIN`. Repeated as needed. |
| `Quote` | `Question` | `ORIGIN` without `PROPOSED`. Repeated as needed. |

Head, in every sheet. Heading: `# Content sheet: <words>`.

| Key | Required | Value |
|---|---|---|
| `Sheet` | yes | `unit`, `cell types` or `application texts` |
| `Format` | yes | `2` |
| `Last numbers` | yes | every code of the sheet with its last number, separated by spaces, in the order of "Identifiers": `L S R V Q O B W C M N` for a unit sheet, `CT LV WD WP GR Q` for `cell-types.md`, `TX Q` for `app-texts.md` |
| `Removed` | yes | `none`, or identifiers separated by commas |

Source. Heading: `### Source <KEY>`, under `## Sources`.

| Key | Required | Origin | Value |
|---|---|---|---|
| `Document` | yes | yes | quoted text |
| `Revision` | yes | when quoted | quoted text, or `none printed` |
| `File` | this, or the two next | no | path from the root of the repository |
| `Address` | with `SHA-256`, in place of `File` | no | URL |
| `SHA-256` | with `Address` | no | 64 hexadecimal digits |
| `Transcription` | yes | no | path from the root of the repository |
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
| `Name` | yes | yes | quoted text |
| `Cells allowed` | yes | yes, unless QM | whole numbers separated by commas, or QM |
| `Cells by default` | yes | yes, unless QM | one whole number, or QM |
| `Questions`, `History`, `Arnaud` | | | |

Option and Battery. Headings: `### Option O<n>` and `### Battery B<n>`, under `## Model`, options first.

| Key | Required | Origin | Value |
|---|---|---|---|
| `Name` | yes | yes | quoted text, or QM |
| `Questions`, `History`, `Arnaud` | | | |

Worksheet. Heading: `## Worksheet W<n>`.

| Key | Required | Origin | Value |
|---|---|---|---|
| `Title` | yes | when quoted | quoted text, `none`, or QM |
| `Definition` | yes | no | `WD<n>`, `printed table`, or QM |
| `Rule` | no, repeated; only with `printed table` | yes | see "Rule between two answers"; identifiers are columns |
| `Shows` | no | no | `TX<n>`, several separated by commas |
| `Questions`, `History`, `Arnaud` | | | |

Column. Heading: `### Column C<n>`, under its worksheet.

| Key | Required | Origin | Value |
|---|---|---|---|
| `Label` | yes | when quoted | quoted text, `none`, or QM |
| `Part` | when the worksheet has a definition | yes | `WP<n>`, or QM |
| `Filled`, `Holds`, `Formula`, `Shown`, `Printed limit`, `Limit` | when the worksheet is a `printed table` | | as in a Part block; `Printed limit` as in a row |
| `Questions`, `History`, `Arnaud` | | | |

List. Heading: `## List L<n>`.

| Key | Required | Origin | Value |
|---|---|---|---|
| `Title` | yes | when quoted | quoted text, or QM |
| `Kind` | yes | no | `checklist` or `reminder`, or QM |
| `Version` | yes | no | whole number, 1 or more |
| `Made from` | yes | no | source keys separated by commas |
| `Shown after` | on a `reminder` list | when not QM | `L<n>`, several separated by commas, or QM |
| `Questions`, `History`, `Arnaud` | | | |

Section. Heading: `### Section S<n>`, under its list.

| Key | Required | Origin | Value |
|---|---|---|---|
| `Title` | yes | when quoted | quoted text, `none`, or QM |
| `Questions`, `History`, `Arnaud` | | | |

Row. Heading: `#### R<n>`, under its section; a `header` row under its list.

| Key | On which kinds | Required | Origin | Value |
|---|---|---|---|---|
| `Kind` | all | yes | no | `step`, `sub-step`, `note`, `reminder`, `header`, `worksheet` |
| `Parent` | `sub-step`, `note` | on a `sub-step` | no | `R<n>` |
| `Text` | all but `worksheet` | yes, repeated for a text of several cells | no | quoted text |
| `Source` | all but `worksheet` | yes, repeated | no | `as printed, ADDRESS`, `changed, ADDRESS`, `merged, ADDRESS`, or `new` |
| `Printed` | all but `worksheet` | directly after each `changed` or `merged` line that cites a whole item | no | `<KEY> S<n>.<n> "<text>"` |
| `Why` | all but `worksheet` | with `changed`, `merged` or `new`; allowed on any row | yes | free text |
| `Place` | all but `header` | when the row is not at the place of its source | when `moved` | `moved`, or QM |
| `Field` | `header` | yes | no | `diver`, `date`, `location`, `buddy`, `other` |
| `Step` | `step`; `sub-step` under a step | yes | when `optional` | `mandatory`, `optional`, QM; on a `sub-step` also `none` |
| `Role` | `step`; `sub-step` with its own tick | no, repeated | yes, unless QM | `ROLE`, or QM |
| `Value` | `step`; `sub-step` with its own tick; `header` with `Field: other` | yes on a `step` | no | `none`, or QM |
| `Value V<n>` | the same | in place of `Value`, repeated | yes, unless a whole QM | `VALUE`, or QM |
| `Label V<n>` | the same | once per value, after its `Value` line; not on a `header` row | when quoted | quoted text, `none`, or QM |
| `Option V<n>.<letter>` | the same | two or more for a `choice`, after its `Label` line | yes | quoted text, or QM |
| `Printed limit` | `step`; `sub-step` with its own tick | no, repeated | no | an `ADDRESS` that ends with a quoted string, except `table` and `section` |
| `Limit` | the same | when the row has no `Value` line with an identifier | when `none` and the row has a `Printed limit` | `none`, or QM |
| `Limit V<n>` | the same | at least one per value | yes, unless `none` or a whole QM; for `none`, when the row has a `Printed limit` | `LIMIT`, `none`, or QM |
| `Rule` | the same | no, repeated | yes | see "Rule between two answers"; identifiers are values |
| `Printed duration` | the same | no, repeated | no | as `Printed limit` |
| `Duration` | the same | yes on a `step`; repeated only with `, for ROLE` | yes, unless `none` or a whole QM; for `none`, when the row has a `Printed duration` | `<NUMBER> <s or min>, <minimum or maximum>, keep going <yes or no>`, or the same with `default` in place of the number and unit, each part or QM; `, for ROLE` at the end when the row has several; or `none`; or QM |
| `Hardware` | all but `header` | yes on a `step` | no | `HARDWARE`, or QM |
| `Fills` | `step`; `sub-step` with its own tick | no | no | `W<n> C<n>`, more columns separated by commas |
| `Worksheet` | `worksheet` | yes | no | `W<n>` |
| `Shows` | all but `header` | no | no | `TX<n>`, several separated by commas |
| `Questions`, `History`, `Arnaud` | all | | | |

Source item that is not a row. Heading: `### N<n>`, under `## Source items that are not a row`.

| Key | Required | Origin | Value |
|---|---|---|---|
| `Item` | yes | no | `ADDRESS`, except `M<n>` |
| `Printed` | when `Item` is a whole item | no | `<KEY> S<n>.<n> "<text>"` |
| `Kept` | yes | when `no`: a `REQ` or an `ANSWER` | `no`, or QM |
| `Questions`, `History`, `Arnaud` | | | |

Question, in every sheet. Heading: `### Q<n>`, under `## Questions for Arnaud`.

| Key | Required | Value |
|---|---|---|
| `About` | yes | identifiers of blocks of the sheet, `Model`, and values, separated by commas |
| `Question` | yes | free text, with `Quote` sub-lines |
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
| `Name` | yes | yes | quoted text, or QM |
| `Kind` | yes | yes, unless QM | `galvanic`, `solid state`, or QM |
| `Questions`, `History`, `Arnaud` | | | |

Level. Heading: `### Level LV<n>`, under `## Levels`.

| Key | Required | Origin | Value |
|---|---|---|---|
| `Cell type` | yes | no | `CT<n>`, `all`, or QM |
| `Quantity` | yes | no | `age from installation`, `age from manufacture`, `millivolts in air`, `millivolts in oxygen`, `linearity` |
| `Limit` | yes | yes, unless a whole QM | `LIMIT`, or QM |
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
| `Holds` | unless `printed` | no | `HOLDS`, or QM |
| `Formula` | when filled `by the application` | yes, unless QM | `<identifier> divided by <identifier>`, `<identifier> divided by NUMBER`, or QM |
| `Shown` | no | yes, unless QM | `<whole number> decimals, <cut or rounded>`, each part or QM |
| `Limit` | no, repeated | yes, unless a whole QM | `LIMIT`, or QM |
| `Questions`, `History`, `Arnaud` | | | |

General rule. Heading: `### General rule GR<n>`, under `## General rules`.

| Key | Required | Origin | Value |
|---|---|---|---|
| `What` | yes | no | free text |
| `Value` | yes | yes, unless QM | `NUMBER UNIT`, `NUMBER`, `LEVEL`, or QM |
| `Kind` | for a duration | yes, unless QM | `minimum`, `maximum`, or QM |
| `Default for` | for the two default durations | no | `negative check` or `positive check` |
| `Questions`, `History`, `Arnaud` | | | |

Text of the application. Heading: `### Text TX<n>`, under `## Texts`.

| Key | Required | Origin | Value |
|---|---|---|---|
| `Text` | yes | yes | quoted text, or QM |
| `Shown` | yes | no | free text |
| `Placeholder {<name>}` | once per placeholder of the text | no | free text |
| `Questions`, `History`, `Arnaud` | | | |
