// Copyright 2026 Arnaud Dupuis
//
// Licensed under the Apache License, Version 2.0 (the "License");
// you may not use this file except in compliance with the License.
// You may obtain a copy of the License at
//
//     http://www.apache.org/licenses/LICENSE-2.0
//
// Unless required by applicable law or agreed to in writing, software
// distributed under the License is distributed on an "AS IS" BASIS,
// WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
// See the License for the specific language governing permissions and
// limitations under the License.

// Test fixtures of the number tests. Nothing here is shipped: no file of lib/
// imports this file, and no value here may be copied into lib/. Each value
// says where it comes from.

/// The five languages of REQUIREMENTS.md, "Platform and distribution":
/// "English by default, with translations for French, Spanish, German and
/// Polish." The parser takes no language: the loops over them show that
/// nothing in it depends on one.
const List<String> fiveLanguages = ['en', 'fr', 'es', 'de', 'pl'];

/// The marks a region may give to the display. Plan, default P4: "Numbers
/// are shown with the mark of the phone's region." The display accepts a
/// comma or a point, nothing else (decision of the main session, so that
/// what is shown can be typed back), so these are the two marks to test.
/// No region-to-mark table is written: no file gives one.
const List<String> regionDecimalMarks = [',', '.'];

/// The largest number of integer digits given to the parser by the tests. A
/// test input, not the limit of any field.
const int testMaxIntegerDigits = 6;

/// REQUIREMENTS.md, "Linearity worksheet", step 2: "Divide that number by
/// 0.21. This gives the theoretical value in O2."
const String linearityAirFraction = '0.21';

/// REQUIREMENTS.md, "Linearity worksheet": "I wouldn't dive with a number
/// below 75%: it is a critical warning." The limit, as a percentage.
const String linearityLimitPercent = '75';

/// REQUIREMENTS.md, "Linearity worksheet": "The coefficient is shown as a
/// percentage with 2 decimals (more is useless)."
const int linearityShownDecimals = 2;

/// The readings of docs/step-5/research/storage.md, section 8, observation 3:
/// "9.8 mV in air and 35.0 mV in oxygen give exactly 75%". Test values, not a
/// statement about any cell.
const String observation3AirMv = '9.8';

/// See [observation3AirMv].
const String observation3OxygenMv = '35.0';

/// docs/step-5/research/storage.md, section 8, observation 2: the FX CCR PO2
/// tolerance, "expected 1.00, typed 1.05", with the "+/- 0.05" of
/// REQUIREMENTS.md, "Linearity worksheet": "a tolerance (+/- 2 mV, +/- 0.05)".
const String observation2Expected = '1.00';

/// See [observation2Expected].
const String observation2TolerancePo2 = '0.05';

/// The two typed values on the edge of [observation2TolerancePo2] around
/// [observation2Expected] (storage.md, section 8, observation 2: "The same
/// happens for 0.95.").
const List<String> observation2OnTheEdge = ['1.05', '0.95'];

/// The FX CCR millivolt tolerance, "+/- 2 mV" (REQUIREMENTS.md, "Linearity
/// worksheet").
const String fxCcrToleranceMv = '2';

/// docs/step-5/research/storage.md, section 8, observation 1: limits of
/// REQUIREMENTS.md typed the same way on both sides. Used only as inputs.
const List<String> observation1Limits = [
  '8.5',
  '9.5',
  '9',
  '10',
  '2.6',
  '1.4',
  '3.4',
];

/// docs/step-5/research/storage.md, section 8, observation 4:
/// "`1.005.toStringAsFixed(2)` gives `1.00`."
const String observation4Value = '1.005';

/// REQUIREMENTS.md, "Linearity worksheet": "74.996 is shown as 74.99 and
/// raises the critical warning."
const String requirementsCutExample = '74.996';

/// See [requirementsCutExample].
const String requirementsCutExampleShown = '74.99';

/// The ranges of the loop over pairs of one-decimal readings, in tenths of a
/// millivolt. Our own test ranges: storage.md, section 8, observation 3
/// counts 27,511 pairs but does not give its ranges, so that count is not
/// asserted.
const int loopAirTenthsFrom = 50, loopAirTenthsTo = 150;

/// See [loopAirTenthsFrom].
const int loopOxygenTenthsFrom = 250, loopOxygenTenthsTo = 600;
