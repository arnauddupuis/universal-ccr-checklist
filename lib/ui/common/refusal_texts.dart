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

import '../../data/repositories/units_repository.dart'
    show DiverRefusal, DiverRowKind;
import '../../l10n/app_localizations.dart';

/// What a screen says when a write is refused for [refusal]: one sentence
/// for each refusal, shared by every screen, so that the same refusal reads
/// the same everywhere. The switch has no default: a new refusal does not
/// compile until it has its sentence.
///
/// [DiverRefusal.valuesPointToCell] says two things by the write that was
/// refused (`diver_refusal.dart`: "The screen chooses the sentence by the
/// write it made"): give [deletingACell] true for the deletion of a cell.
String refusalText(
  AppLocalizations texts,
  DiverRefusal refusal, {
  bool deletingACell = false,
}) => switch (refusal) {
  DiverRefusal.runInProgress => texts.refusalRunInProgress,
  DiverRefusal.valuesPointToCell =>
    deletingACell
        ? texts.refusalValuesPointToCellDelete
        : texts.refusalValuesPointToCell,
  DiverRefusal.recordedRuns => texts.refusalRecordedRuns,
  DiverRefusal.archivedUnit => texts.refusalArchivedUnit,
  DiverRefusal.secondInstalledCell => texts.refusalSecondInstalledCell,
  DiverRefusal.cellBeyondCount => texts.refusalCellBeyondCount,
  DiverRefusal.removalBeforeInstallation =>
    texts.refusalRemovalBeforeInstallation,
  DiverRefusal.cellsOverlap => texts.refusalCellsOverlap,
  DiverRefusal.levelNotShipped => texts.refusalLevelNotShipped,
  DiverRefusal.levelNotDecided => texts.refusalLevelNotDecided,
  DiverRefusal.emptyName => texts.refusalEmptyName,
  DiverRefusal.textNotStorable => texts.refusalTextNotStorable,
  DiverRefusal.cellCountNotAllowed => texts.refusalCellCountNotAllowed,
  DiverRefusal.optionNotOfModel => texts.refusalOptionNotOfModel,
  DiverRefusal.modelRetired => texts.refusalModelRetired,
  DiverRefusal.cellTypeNotOffered => texts.refusalCellTypeNotOffered,
  DiverRefusal.notWholeCount => texts.refusalNotWholeCount,
  DiverRefusal.numberNotStorable => texts.refusalNumberNotStorable,
  DiverRefusal.levelsOutOfOrder => texts.refusalLevelsOutOfOrder,
};

/// What a screen says when a row that it named is gone: deleted meanwhile
/// (decision D45 (f)).
String goneText(AppLocalizations texts, DiverRowKind kind) => switch (kind) {
  DiverRowKind.unit => texts.commonGoneUnit,
  DiverRowKind.cell => texts.commonGoneCell,
  DiverRowKind.model => texts.commonGoneModel,
  DiverRowKind.level => texts.commonGoneLevel,
};
