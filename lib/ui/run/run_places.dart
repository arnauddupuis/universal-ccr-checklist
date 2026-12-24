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

import 'dart:async';

import '../../data/settings/settings_repository.dart';

/// Where a checklist was left: the row the diver changed last, so that the
/// screen of the run reopens there (REQUIREMENTS.md, "When a checklist is
/// reopened after a long pause, [...] it reopens where it was left"; rule
/// R3.8 of docs/step-5/research/uiux.md). A place of the screen, not a
/// value of the checklist: it is never kept in the data of the run (map of
/// M5, C.2, item 9).
///
/// THE IDENTIFIER OF A RUN IS USED AGAIN after a cancel (decision D65 (d);
/// docs/step-7/reviews/m5/wave-2-review-r-data.md): the place of a run is
/// never applied to another run. The run screen [forget]s the place of its
/// run as soon as it reads that run closed or gone, and once more when it
/// is left (it reads the run again then: a closing ends before the screen
/// is left, decision D65 (l)); so the next run that takes the identifier
/// finds no place, and opens at its first step not answered.
abstract interface class RunPlaces {
  /// The key of the row of the run [runId] that the diver changed last, or
  /// null when none is known. Never throws.
  Future<String?> lastChanged(int runId);

  /// Keeps [rowKey] as the row of the run [runId] changed last. Never
  /// throws: a place that cannot be kept only makes the screen open at the
  /// first step not answered. Nobody waits for it: a save of the diver
  /// never waits for the place.
  Future<void> keep(int runId, String rowKey);

  /// Forgets the place of the run [runId], and only of that run: it is
  /// closed or gone, and its identifier may be given to the next run. Never
  /// throws.
  Future<void> forget(int runId);
}

/// [RunPlaces] in the settings of the phone (the key
/// `SettingKey.runLastChangedRow`): the place is found again after the
/// application was stopped (decision D65 (k)). ONE place is kept, that of
/// the run changed last: there is never more than one run in progress
/// (REQUIREMENTS.md, "One checklist at a time").
///
/// The writes of this object are made one after the other, in the order
/// they were asked; a place equal to the one this object kept last is not
/// written again (a number field saves at every character).
final class SettingsRunPlaces implements RunPlaces {
  /// The places kept in [settings].
  SettingsRunPlaces(this._settings);

  final SettingsRepository _settings;

  /// The end of the last write asked.
  Future<void> _writes = Future<void>.value();

  /// What this object kept last, when it knows it.
  String? _kept;

  static String _placeOf(int runId, String rowKey) => '$runId:$rowKey';

  /// The row of [place] when it is a place of the run [runId], else null.
  static String? _rowOf(String? place, int runId) {
    final prefix = '$runId:';
    if (place == null || !place.startsWith(prefix)) return null;
    final row = place.substring(prefix.length);
    return row.isEmpty ? null : row;
  }

  /// Runs [write] after every write asked before it.
  Future<void> _then(Future<void> Function() write) {
    final done = _writes.then((_) => write());
    _writes = done.catchError((Object _) {});
    return _writes;
  }

  @override
  Future<String?> lastChanged(int runId) async {
    await _writes;
    return _rowOf(await _settings.runLastChangedRow(), runId);
  }

  @override
  Future<void> keep(int runId, String rowKey) {
    final place = _placeOf(runId, rowKey);
    return _then(() async {
      if (place == _kept) return;
      if (await _settings.setRunLastChangedRow(place)) {
        _kept = place;
      } else {
        _kept = null;
      }
    });
  }

  @override
  Future<void> forget(int runId) => _then(() async {
    final place = await _settings.runLastChangedRow();
    if (place == null || _rowOf(place, runId) == null) return;
    _kept = null;
    await _settings.setRunLastChangedRow(null);
  });
}

/// [RunPlaces] in memory, for the tests of the screen and for a screen
/// given no places: the place is found again by the screens that share this
/// object, never after the application was stopped.
final class MemoryRunPlaces implements RunPlaces {
  /// No place kept.
  MemoryRunPlaces();

  final Map<int, String> _rows = {};

  @override
  Future<String?> lastChanged(int runId) async => _rows[runId];

  @override
  Future<void> keep(int runId, String rowKey) async => _rows[runId] = rowKey;

  @override
  Future<void> forget(int runId) async => _rows.remove(runId);
}
