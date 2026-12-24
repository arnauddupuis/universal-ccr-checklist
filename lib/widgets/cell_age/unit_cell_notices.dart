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

import 'package:material_ui/material_ui.dart';

import '../../data/format/format_model.dart' show CellKind, WarningLevel;
import '../../data/format/format_values.dart' show Decided;
import '../../data/repositories/solid_state_support.dart';
import '../../data/repositories/units_repository.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/common/notice_box.dart';

/// Whether a cell of the kind [kind] on [unit] shows the warning of a solid
/// state sensor on a model that does not officially support them (Arnaud's
/// answer R9, docs/step-7/questions-for-arnaud.md, line 326: "a) yes. b) a
/// warning."; decision D117 (b), T2).
///
/// True only for a kind that the cell types file gives as a solid state
/// sensor ([CellKind.solidState]; docs/content/cell-types.md, CT2, "Kind:
/// solid state"), never told by a name, on a unit whose model does not
/// officially support them ([modelOfficiallySupportsSolidStateSensors]: no
/// shipped model does today). A galvanic kind, a kind that its sheet leaves
/// open, and a type that is no longer shipped (null) warn nothing.
///
/// It blocks nothing and nothing of it is recorded in a run (decision D117
/// (b): not asked).
bool solidStateSensorWarns(Decided<CellKind>? kind, UnitSummary unit) =>
    kind?.valueOrNull == CellKind.solidState &&
    !modelOfficiallySupportsSolidStateSensors(unit);

/// The text of the warning of a solid state sensor on a model that does not
/// officially support them: the word of the level warning first (rule R3.20
/// of docs/step-5/research/uiux.md), then its sentence.
String solidStateWarningText(AppLocalizations texts) => texts.warningLine(
  levelWord(texts, WarningLevel.warning),
  texts.cellSolidStateNotSupported,
);

/// The warning of a solid state sensor on a model that does not officially
/// support them: a box of the level warning (REQUIREMENTS.md, line 89:
/// "warning (in orange)"), with its icon. Shown on the form where such a
/// cell is entered (the form of a cell, the change of a cell), and where a
/// cell shows its warnings (the screen of the cell, its line on the unit
/// and on the home screen).
class SolidStateWarning extends StatelessWidget {
  /// The warning.
  const SolidStateWarning({super.key});

  @override
  Widget build(BuildContext context) => NoticeBox(
    text: solidStateWarningText(AppLocalizations.of(context)),
    style: levelStyle(context, WarningLevel.warning),
  );
}

/// Whether NONE of the cells of a unit is entered: it has positions and no
/// cell is installed at any of them (Arnaud's answer R10,
/// docs/step-7/questions-for-arnaud.md, line 330: "a) yes. b) critical.";
/// decision D117 (b), T2).
///
/// A unit with SOME of its positions entered is false here: its level is
/// asked of Arnaud (follow-up FU3 of questions-for-arnaud.md), and nothing
/// changes for it in this round: its empty positions keep their neutral
/// line.
bool noCellEntered(List<PositionToday> positions) =>
    positions.isNotEmpty && positions.every((p) => p.cells.isEmpty);

/// The text of the critical warning of a unit with none of its cells
/// entered: the word of the level critical first, then its sentence.
String cellsNotEnteredText(AppLocalizations texts) => texts.warningLine(
  levelWord(texts, WarningLevel.critical),
  texts.homeCellsNotEntered,
);

/// The critical warning of a unit with none of its cells entered: a box of
/// the level critical (REQUIREMENTS.md, line 89: "critical warning (in
/// red)"), with its icon, in place of the neutral lines of its positions.
/// It blocks nothing, and nothing of it is recorded in a run.
class CellsNotEnteredWarning extends StatelessWidget {
  /// The warning.
  const CellsNotEnteredWarning({super.key});

  @override
  Widget build(BuildContext context) => NoticeBox(
    text: cellsNotEnteredText(AppLocalizations.of(context)),
    style: levelStyle(context, WarningLevel.critical),
  );
}
