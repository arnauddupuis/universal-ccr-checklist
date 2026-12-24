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

/// The checks of what a file names in another file: the worksheet
/// definitions and parts of the cell types file, the texts of the
/// application texts file, and the default durations.
///
/// Each file is decoded alone first; these checks run on decoded files.
///
/// Pure Dart: no Flutter import.
library;

import 'format_error.dart';
import 'format_parts.dart' show limitUnit;
import 'format_model.dart';
import 'format_reader.dart';
import 'format_values.dart' show Known;

/// The errors of [model] against the [cellTypes] and [appTexts] files the
/// application holds. The paths are those of the model file.
List<FormatError> checkModelReferences(
  ModelFile model, {
  required CellTypesFile cellTypes,
  required AppTextsFile appTexts,
}) {
  final errors = <FormatError>[];
  final texts = {for (final t in appTexts.texts) t.id};
  final definitions = {for (final d in cellTypes.definitions) d.id: d};
  void missing(String path, FormatMessage message, String what, String id) =>
      errors.add(
        FormatError(
          path,
          message,
          '${showValue(id)} names no $what of the files of the application.',
        ),
      );
  void shows(List<String> ids, String path) {
    for (var i = 0; i < ids.length; i++) {
      if (!texts.contains(ids[i])) {
        missing(
          '$path.shows[$i]',
          FormatMessage.textMissingAcross,
          'application text',
          ids[i],
        );
      }
    }
  }

  for (var i = 0; i < model.worksheets.length; i++) {
    final w = model.worksheets[i];
    final path = '\$.worksheets[$i]';
    shows(w.shows, path);
    final id = w.definition.valueOrNull;
    final definition = id == null ? null : definitions[id];
    if (id != null && definition == null) {
      missing(
        '$path.definition',
        FormatMessage.definitionMissingAcross,
        'worksheet definition',
        id,
      );
      continue;
    }
    final parts = {
      for (final p in definition?.parts ?? const <WorksheetPart>[])
        p.id: p.body,
    };
    for (var j = 0; j < w.columns.length; j++) {
      final column = w.columns[j];
      final part = column.part?.valueOrNull;
      if (id != null && part != null && !parts.containsKey(part)) {
        missing(
          '$path.columns[$j].part',
          FormatMessage.partMissingAcross,
          'part of ${cutText(id)}',
          part,
        );
        continue;
      }
      if (column.limits.isNotEmpty) {
        errors.addAll(
          _columnLimits(column, parts[part], '$path.columns[$j].limits'),
        );
      }
    }
  }
  final defaults = {
    for (final rule in cellTypes.generalRules)
      if (rule.defaultFor != null) rule.defaultFor!: rule,
  };
  for (var i = 0; i < model.lists.length; i++) {
    final list = model.lists[i];
    final rows = [
      for (var k = 0; k < list.headers.length; k++)
        (list.headers[k], '\$.lists[$i].headers[$k]'),
      for (var j = 0; j < list.sections.length; j++)
        for (var k = 0; k < list.sections[j].rows.length; k++)
          (list.sections[j].rows[k], '\$.lists[$i].sections[$j].rows[$k]'),
    ];
    for (final (row, path) in rows) {
      shows(row.shows, path);
      for (var d = 0; d < row.durations.length; d++) {
        final duration = row.durations[d];
        if (duration is! DefaultDuration) continue;
        final dp = '$path.durations[$d]';
        final roles = duration.forRole != null
            ? [duration.forRole!]
            : [
                for (final r in row.roles)
                  if (r.valueOrNull == StepRole.negativeCheck ||
                      r.valueOrNull == StepRole.positiveCheck)
                    r.valueOrNull!,
              ];
        for (final role in roles) {
          final rule = defaults[role];
          if (rule == null) {
            errors.add(
              FormatError(
                dp,
                FormatMessage.defaultMissingAcross,
                'The cell types file has no default duration for '
                '"${role.wire}".',
              ),
            );
          } else if (rule.kind?.valueOrNull == DurationKind.maximum &&
              duration.keepGoing.valueOrNull == true) {
            errors.add(
              FormatError(
                '$dp.keepGoing',
                FormatMessage.defaultKeepsGoingAcross,
                'The default duration of "${role.wire}" is a maximum, and a '
                    'maximum never offers "keep going". Write "keepGoing": false.',
              ),
            );
          }
        }
      }
    }
  }
  return errors;
}

/// The errors of the limits of [column], a column of a worksheet with a
/// definition, against [body], the part it shows (null when its part or the
/// definition of its worksheet is undecided). A column has limits of its own
/// only where the diver fills its part, and they are in the unit of the
/// part (decision D47). A unit that the part leaves undecided is
/// not compared, as for the limits of a part itself.
List<FormatError> _columnLimits(
  WorksheetColumn column,
  PartBody? body,
  String path,
) {
  if (body == null || body.filled != const Known(FilledBy.diver)) {
    return [
      FormatError(
        path,
        FormatMessage.columnLimitNotDiverAcross,
        'A column has limits of its own only when the part it shows is '
        'filled by the diver; ${showValue(column.id)} shows '
        '${body == null ? 'a part that is not decided' : 'a part that '
                  'the diver does not fill, or not known to be'}.',
      ),
    ];
  }
  final unit = body.holds?.valueOrNull?.unit;
  if (unit == null || !unit.isKnown) return const [];
  return [
    for (var k = 0; k < column.limits.length; k++)
      if (limitUnit(column.limits[k]) case final lu?
          when lu != unit.valueOrNull)
        FormatError(
          '$path[$k].unit',
          FormatMessage.columnLimitUnitAcross,
          unit.valueOrNull == null
              ? 'The limit is in ${lu.wire}, but the part that the column '
                    'shows holds a number without unit: a limit judges a '
                    'number in its own unit.'
              : 'The limit is in ${lu.wire}, but the part that the column '
                    'shows holds ${unit.valueOrNull!.wire}: write the limit in '
                    'the unit of what it judges.',
        ),
  ];
}

/// The errors of [cellTypes] against the [appTexts] file. The paths are
/// those of the cell types file.
List<FormatError> checkCellTypesReferences(
  CellTypesFile cellTypes, {
  required AppTextsFile appTexts,
}) {
  final texts = {for (final t in appTexts.texts) t.id};
  return [
    for (var i = 0; i < cellTypes.definitions.length; i++)
      for (var j = 0; j < cellTypes.definitions[i].shows.length; j++)
        if (!texts.contains(cellTypes.definitions[i].shows[j]))
          FormatError(
            '\$.worksheetDefinitions[$i].shows[$j]',
            FormatMessage.definitionTextMissingAcross,
            '${showValue(cellTypes.definitions[i].shows[j])} names no '
                'application text of the files of the application.',
          ),
  ];
}
