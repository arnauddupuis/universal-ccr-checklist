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

import '../../core/log/app_log.dart';
import '../../data/repositories/units_repository.dart'
    show
        DiverRefusal,
        DiverRefusedException,
        DiverRowGoneException,
        DiverRowKind;
import '../../startup/application_data.dart';

/// How a write of a screen ended. A write never changes what a screen shows
/// by itself: the change signal of the database brings the read that shows
/// it (`ReadingViewModel`).
sealed class WriteOutcome<T> {
  const WriteOutcome();
}

/// The write is kept; [value] is what it returned (the number of a new unit
/// or cell, or null for a write that returns nothing).
final class WriteDone<T> extends WriteOutcome<T> {
  /// Kept, with [value].
  const WriteDone(this.value);

  /// What the write returned.
  final T value;
}

/// The repository refused the write, for [refusal]: nothing was written.
/// The screen says why with `refusalText`.
final class WriteRefused<T> extends WriteOutcome<T> {
  /// Refused for [refusal].
  const WriteRefused(this.refusal);

  /// Why.
  final DiverRefusal refusal;
}

/// The row that the write named is gone: deleted meanwhile (decision D45
/// (f)). The screen says so with `goneText` and reads again; it keeps no
/// number across a deletion (decision D48 (d)).
final class WriteGone<T> extends WriteOutcome<T> {
  /// The row [id] of [kind] is gone.
  const WriteGone(this.kind, this.id);

  /// What kind of row.
  final DiverRowKind kind;

  /// Its number.
  final int id;
}

/// The write failed for another reason: the database failed, or the data
/// could not be opened. Logged; the screen says that the change could not
/// be saved.
final class WriteFailed<T> extends WriteOutcome<T> {
  /// Failed.
  const WriteFailed();
}

/// Runs [write] and says how it ended. Never throws.
///
/// A refusal and a row that is gone are answers that a screen explains,
/// not failures: they are not logged. An [ApplicationDataException] was
/// logged where it happened. Any other error is logged once with [failure],
/// a fixed sentence with no value of the diver in it, and the error (its
/// type, never its text: decision D7).
Future<WriteOutcome<T>> runWrite<T>(
  Future<T> Function() write, {
  required AppLog log,
  required String failure,
}) async {
  try {
    return WriteDone<T>(await write());
  } on DiverRefusedException catch (refused) {
    return WriteRefused<T>(refused.refusal);
  } on DiverRowGoneException catch (gone) {
    return WriteGone<T>(gone.kind, gone.id);
  } on ApplicationDataException {
    return WriteFailed<T>();
  } on Object catch (error, stackTrace) {
    log.log(LogLevel.error, failure, error: error, stackTrace: stackTrace);
    return WriteFailed<T>();
  }
}
