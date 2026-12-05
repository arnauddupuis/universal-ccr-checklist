# Content sheet: Sample cell types, invented for the tests of tools/content/sheet.py

- Sheet: cell types
- Format: 2
- Last numbers: CT3 LV5 WD1 WP5 GR6 Q2
- Removed: none

## Cell types

### Cell type CT1
- Name: "Sample cell type one"
  - Origin: PROPOSED
- Kind: galvanic
  - Origin: PROPOSED
- Arnaud: ok (2026-12-05)

### Cell type CT2
- Name: ? (Q1)
  - Origin: PROPOSED
- Kind: solid state
  - Origin: PROPOSED
- Arnaud:

### Cell type CT3
- Name: "Sample cell type three"
  - Origin: PROPOSED
- Kind: ? (Q1)
- Arnaud:

## Levels

### Level LV1
- Cell type: CT1
- Quantity: millivolts in air
- Limit: info when below 7 mV
  - Origin: PROPOSED
- Arnaud:

### Level LV2
- Cell type: all
- Quantity: age from installation
- Limit: warning when at or above 11 months
  - Origin: PROPOSED
- Arnaud:

### Level LV3
- Cell type: ? (Q1)
- Quantity: age from manufacture
- Limit: ? (Q1) when above 17 years
  - Origin: PROPOSED
- Arnaud:

### Level LV4
- Cell type: CT2
- Quantity: millivolts in oxygen
- Limit: ? (Q1)
- Arnaud:

### Level LV5
- Cell type: all
- Quantity: linearity
- Limit: critical when at or below 41 %
  - Origin: PROPOSED
- Questions: Q1
- Arnaud:

## Worksheet definition WD1
- What: a sample worksheet definition, invented for the tests
- Shows: TX1
- Arnaud:

### Part WP1
- Filled: by the diver
  - Origin: PROPOSED
- Holds: number, mV, required
- Arnaud:

### Part WP2
- Filled: by the application
  - Origin: PROPOSED
- Holds: number, mV
- Formula: WP1 divided by 7
  - Origin: PROPOSED
- Shown: 1 decimals, rounded
  - Origin: PROPOSED
- Arnaud:

### Part WP3
- Filled: ? (Q2)
- Holds: number, ? (Q2), ? (Q2)
- Arnaud:

### Part WP4
- Filled: by the application
  - Origin: PROPOSED
- Holds: linearity, %
- Formula: WP2 divided by WP1
  - Origin: PROPOSED
- Shown: ? (Q2) decimals, cut
  - Origin: PROPOSED
- Limit: critical when below 41 %
  - Origin: PROPOSED
- Limit: ? (Q2)
- Arnaud:

### Part WP5
- Filled: by the application
  - Origin: PROPOSED
- Holds: ? (Q2)
- Formula: ? (Q2)
- Arnaud:

## General rules

### General rule GR1
- What: a sample default duration, invented for the tests
- Value: 17 min
  - Origin: PROPOSED
- Kind: minimum
  - Origin: PROPOSED
- Default for: negative check
- Arnaud:

### General rule GR2
- What: a second sample default duration, invented for the tests
- Value: 23 s
  - Origin: PROPOSED
- Kind: maximum
  - Origin: PROPOSED
- Default for: positive check
- Arnaud:

### General rule GR3
- What: a sample level, invented for the tests
- Value: warning
  - Origin: PROPOSED
- Arnaud:

### General rule GR4
- What: a sample number, invented for the tests
- Value: 43
  - Origin: PROPOSED
- Arnaud:

### General rule GR5
- What: a sample open value, invented for the tests
- Value: ? (Q2)
- Kind: ? (Q2)
- Arnaud:

### General rule GR6
- What: a sample delay, invented for the tests
- Value: 7 h
  - Origin: PROPOSED
- Arnaud:

## Questions for Arnaud

### Q1
- About: CT2, CT3, LV3, LV4, LV5
- Question: Sample question one, invented for the tests?
  - Quote: REQ "The name under the icon is "CCR Checklist"."
- Arnaud: Sample answer, invented for the tests.

### Q2
- About: WP3, WP4, WP5, GR5
- Question: Sample question two, invented for the tests?
- Arnaud:
