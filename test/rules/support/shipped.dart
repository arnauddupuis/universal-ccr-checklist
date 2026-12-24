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

// The generated cell types file of assets/checklists/, decoded as shipped,
// and an invented run that it judges. The run is a TEST FIXTURE, INVENTED:
// the model "trial" of docs/step-7/rules.md, section 3, with its worksheet
// pointed at the parts of the shipped worksheet definition; its readings
// and dates are made up. No number of the shipped file is written here: the
// tests read it from the file or from REQUIREMENTS.md.

import 'dart:io';

import 'package:universal_ccr_checklist/data/format/format_model.dart';
import 'package:universal_ccr_checklist/data/format/format_values.dart';
import 'package:universal_ccr_checklist/data/format/shared_decoders.dart';
import 'package:universal_ccr_checklist/rules/run_input.dart';

import 'trial.dart';

/// The generated cell types file, decoded as shipped.
CellTypesFile shippedCellTypes() {
  const path = 'assets/checklists/cell-types.json';
  final decoded = decodeCellTypesFileText(File(path).readAsStringSync());
  if (decoded.file == null) {
    throw StateError('$path does not decode: ${decoded.errors}');
  }
  return decoded.file!;
}

/// The identifier of the cell type of [kind] in [file]: exactly one.
String typeOfKind(CellTypesFile file, CellKind kind) =>
    file.cellTypes.singleWhere((t) => t.kind.valueOrNull == kind).id;

/// Whether [level] applies to the cell type [type]: it names it, or every
/// type.
bool appliesTo(CellLevel level, String type) =>
    level.cellType == Known<String?>(type) ||
    level.cellType == const Known<String?>(null);

/// The parts of the one worksheet definition of [file], by what they hold.
class ShippedParts {
  ShippedParts(CellTypesFile file)
    : definition = file.definitions.single,
      air = _holding(file, PartType.cellMillivoltsInAir),
      oxygen = _holding(file, PartType.cellMillivoltsInOxygen),
      linearity = _holding(file, PartType.linearity),
      theoretical = file.definitions.single.parts.singleWhere(
        (p) =>
            p.body.formula?.valueOrNull?.dividend ==
            _holding(file, PartType.cellMillivoltsInAir).id,
      );

  final WorksheetDefinition definition;
  final WorksheetPart air;
  final WorksheetPart oxygen;
  final WorksheetPart linearity;
  final WorksheetPart theoretical;

  static WorksheetPart _holding(CellTypesFile file, PartType type) => file
      .definitions
      .single
      .parts
      .singleWhere((p) => p.body.holds?.valueOrNull?.type.valueOrNull == type);
}

/// The invented model "trial", without the limits of its own values, its
/// worksheet W1 pointed at the parts of [file]: C1 the reading in air, C2
/// the theoretical value, C3 the reading in oxygen, C4 the linearity.
Trial probeTrial(CellTypesFile file) {
  final parts = ShippedParts(file);
  return Trial()
    ..v1Limits = []
    ..w1Definition = Known(parts.definition.id)
    ..w1Columns = {
      'trial.C1': Known(parts.air.id),
      'trial.C2': Known(parts.theoretical.id),
      'trial.C3': Known(parts.oxygen.id),
      'trial.C4': Known(parts.linearity.id),
    };
}

/// The input of [run] on the invented model [t], judged with [file] in
/// place of the invented cell types file.
RunJudgementInput inputWith(Run run, Trial t, CellTypesFile file) {
  final input = run.input(t);
  return RunJudgementInput(
    list: input.list,
    model: input.model,
    cellTypes: file,
    date: input.date,
    hardwareOptions: input.hardwareOptions,
    answers: input.answers,
    values: input.values,
    cells: input.cells,
  );
}
