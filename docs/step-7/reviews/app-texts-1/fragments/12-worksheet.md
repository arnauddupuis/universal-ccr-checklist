### Text TX551
- Key: worksheetCellHeader
- Text: "Cell"
  - Origin: PROPOSED
- Shown: Worksheet: the heading of the first column of a worksheet drawn as a table (where the width holds every column), the column of the cells; on the run screen and in a record of History
- Arnaud:

### Text TX552
- Key: worksheetCellName
- Text: "Cell {position}"
  - Origin: PROPOSED
- Shown: Worksheet: the name of the cell of each line of a worksheet, in the order of the dive computer, as a table or cell by cell; also inside the lines under the worksheet and in what a screen reader reads for each cell (TX553); on the run screen and in a record of History
- Placeholder {position}: the position of the cell in the unit, from 1, in the order of the dive computer
- Arnaud:

### Text TX553
- Key: worksheetFieldLabel
- Text: "{cell}, column {column}"
  - Origin: PROPOSED
- Shown: Worksheet: not drawn; the name of each cell of a worksheet for a screen reader, and the label given to the number field of a typed cell; on the run screen and in a record of History
- Placeholder {cell}: the name of the cell of that position, in the words of TX552
- Placeholder {column}: the label of the column as the frozen checklist file gives it, in the language of the list, or the words of TX563 when its sheet has not decided it
- Arnaud:

### Text TX554
- Key: worksheetValueLabel
- Text: "{label}: {value}"
  - Origin: PROPOSED
- Shown: Worksheet: not drawn; what a screen reader reads for a computed cell that shows a number, and for a cell printed by the form; on the run screen and in a record of History
- Placeholder {label}: the name of the cell and its column, in the words of TX553
- Placeholder {value}: what the cell shows: the computed number, with its unit in the words of TX559, TX560 or TX561 when the column has a unit of the checklist file; or the printed text of the cell
- Arnaud:

### Text TX555
- Key: worksheetEmptyLabel
- Text: "{label}: empty"
  - Origin: PROPOSED
- Shown: Worksheet: not drawn; what a screen reader reads for a computed cell that waits for a reading, which draws nothing; on the run screen and in a record of History
- Placeholder {label}: the name of the cell and its column, in the words of TX553
- Arnaud:

### Text TX556
- Key: worksheetNotShownLabel
- Text: "{label}: not shown"
  - Origin: PROPOSED
- Shown: Worksheet: not drawn; what a screen reader reads for a computed cell that is not shown, where the dash of TX558 is drawn; on the run screen and in a record of History
- Placeholder {label}: the name of the cell and its column, in the words of TX553
- Arnaud:

### Text TX557
- Key: worksheetNoField
- Text: "{label}: nothing can be entered"
  - Origin: PROPOSED
- Shown: Worksheet: not drawn; what a screen reader reads for a typed cell of a position where no value can be entered (no cell, several cells, or a cell that takes no value) or where nothing can be saved; on the run screen and in a record of History
- Placeholder {label}: the name of the cell and its column, in the words of TX553
- Arnaud:

### Text TX558
- Key: worksheetDash
- Text: "—"
  - Origin: PROPOSED
- Shown: Worksheet: drawn in a computed cell that is not shown; a line under the worksheet says why (TX564, TX565 or TX566); on the run screen and in a record of History
- Arnaud:

### Text TX559
- Key: worksheetValueMillivolts
- Text: "{value} mV"
  - Origin: PROPOSED
- Shown: Worksheet: a computed number of a column whose unit in the checklist file is millivolts, in its cell; on the run screen and in a record of History
- Placeholder {value}: the computed number as the rules give it, with all its decimals, never rounded, and the decimal mark of the phone's region
- Arnaud:

### Text TX560
- Key: worksheetValuePercent
- Text: "{value}%"
  - Origin: PROPOSED
  - Origin: REQ "The coefficient is shown as a percentage with 2 decimals (more is useless)."
- Shown: Worksheet: a computed number of a column whose unit in the checklist file is the percent, in its cell; on the run screen and in a record of History
- Placeholder {value}: the computed number as the rules give it, with all its decimals, never rounded, and the decimal mark of the phone's region
- Arnaud:

### Text TX561
- Key: worksheetValueOther
- Text: "{value} {unit}"
  - Origin: PROPOSED
- Shown: Worksheet: a computed number of a column whose unit in the checklist file is neither millivolts nor the percent, in its cell; on the run screen and in a record of History
- Placeholder {value}: the computed number as the rules give it, with all its decimals, never rounded, and the decimal mark of the phone's region
- Placeholder {unit}: the symbol of the unit of the column as the checklist file writes it
- Arnaud:

### Text TX562
- Key: worksheetUnitNotDecided
- Text: "Unit not decided yet ({question})"
  - Origin: PROPOSED
- Shown: Worksheet: under the label of a column, in the heading of a worksheet drawn as a table, when the content sheet has not decided the unit of the column; on the run screen and in a record of History
- Placeholder {question}: the identifier of the question of the content sheet that the unit waits for, as the frozen checklist file writes it; empty when the unit is not decided for a reason that is not a question
- Arnaud:

### Text TX563
- Key: worksheetTextNotDecided
- Text: "Not decided yet (question {question})."
  - Origin: PROPOSED
- Shown: Worksheet: in the place of the title of a worksheet, of the label of a column, of a text printed in a cell, or of an application text shown under the worksheet (TX10, TX11), when its content sheet has not decided it; on the run screen and in a record of History
- Placeholder {question}: the identifier of the question of the content sheet that the value waits for, as the frozen checklist file writes it
- Arnaud:

### Text TX564
- Key: worksheetColumnNotDecided
- Text: "This version of the application does not show the values of column {column} yet."
  - Origin: PROPOSED
- Shown: Worksheet: one neutral line under the worksheet for each column whose computed cells wait for a question of the content sheet, each such cell showing the dash of TX558; the line names no question; on the run screen and in a record of History; also the line written for such a column by the plain drawing of a worksheet in the rows of the run, which the route of the application does not use
- Placeholder {column}: the label of the column as the frozen checklist file gives it, in the language of the list, or the words of TX563 when its sheet has not decided it
- Arnaud:

### Text TX565
- Key: worksheetZeroDivisor
- Text: "Column {column}, {cell}: cannot be computed: it would divide by zero."
  - Origin: PROPOSED
- Shown: Worksheet: one neutral line under the worksheet for each computed cell that cannot be computed because its formula would divide by zero; the cell shows the dash of TX558; on the run screen and in a record of History
- Placeholder {column}: the label of the column as the frozen checklist file gives it, in the language of the list, or the words of TX563 when its sheet has not decided it
- Placeholder {cell}: the name of the cell of that position, in the words of TX552
- Arnaud:

### Text TX566
- Key: worksheetNotComputed
- Text: "Column {column}, {cell}: cannot be computed by this version."
  - Origin: PROPOSED
- Shown: Worksheet: one neutral line under the worksheet for each computed cell that this version cannot compute for another reason of the rules; the cell shows the dash of TX558; on the run screen and in a record of History
- Placeholder {column}: the label of the column as the frozen checklist file gives it, in the language of the list, or the words of TX563 when its sheet has not decided it
- Placeholder {cell}: the name of the cell of that position, in the words of TX552
- Arnaud:

### Text TX567
- Key: worksheetNoCell
- Text: "{cell}: no cell is installed at this position at the date of the checklist, and this version cannot record a value without one."
  - Origin: PROPOSED
- Shown: Worksheet: a neutral line under the worksheet for a position of the unit with no cell installed at the date of the checklist; no field is drawn at that position; on the run screen and in a record of History
- Placeholder {cell}: the name of the cell of that position, in the words of TX552
- Arnaud:

### Text TX568
- Key: worksheetCellsAtPosition
- Text: "{cell}: several cells are installed at this position at the date of the checklist: nothing can be entered."
  - Origin: PROPOSED
- Shown: Worksheet: a neutral line under the worksheet for a position of the unit with two cells or more installed at the date of the checklist; no field is drawn at that position; on the run screen and in a record of History
- Placeholder {cell}: the name of the cell of that position, in the words of TX552
- Arnaud:

### Text TX569
- Key: worksheetCellNotDecided
- Text: "{cell}: its cell type is not decided yet (question {question}): nothing can be entered."
  - Origin: PROPOSED
- Shown: Worksheet: a neutral line under the worksheet for a cell whose cell type has a kind that its content sheet has not decided; no field is drawn at that position; on the run screen and in a record of History
- Placeholder {cell}: the name of the cell of that position, in the words of TX552
- Placeholder {question}: the identifier of the question of the content sheet that the kind of the cell type waits for, as the frozen file writes it
- Arnaud:

### Text TX570
- Key: worksheetCellTakesNoValue
- Text: "{cell}: nothing can be entered for this cell."
  - Origin: PROPOSED
- Shown: Worksheet: a neutral line under the worksheet for a cell that takes no value for a reason that is not a question; no field is drawn at that position; on the run screen and in a record of History
- Placeholder {cell}: the name of the cell of that position, in the words of TX552
- Arnaud:

### Text TX571
- Key: worksheetColumnHeading
- Text: "{column}:"
  - Origin: PROPOSED
- Shown: Worksheet: on a phone where the worksheet is drawn cell by cell, the heading of each column that the row does not fill, before its value on the same line; not read by a screen reader, which reads the value; on the run screen and in a record of History
- Placeholder {column}: the label of the column as the frozen checklist file gives it, in the language of the list, or the words of TX563 when its sheet has not decided it
- Arnaud:
