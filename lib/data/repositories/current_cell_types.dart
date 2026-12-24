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

/// The cell types file as it judges now, outside any run: what the rules
/// need to judge a cell on the home screen and in the notifications
/// (milestone M4: `judgeCellAge` of lib/rules, with the date of today).
///
/// Pure Dart: no Flutter import.
library;

import '../db/local_database.dart';
import '../format/format_model.dart';
import '../format/shared_decoders.dart';
import '../seeding/frozen_copies.dart';
import '../seeding/shipped_content.dart';

/// Gives the cell types file as it would judge a run started now: the
/// shipped levels, each with the user's edit where the edit applies, the
/// worksheet definitions and the general rules of the installed
/// application (docs/step-7/seeding.md, "Which read judges a value").
abstract interface class CurrentCellTypes {
  /// The file, read again at each call: an edit of a level made since the
  /// last call is in it. Throws a [FrozenCopiesException] when it cannot
  /// be built, as starting a run would.
  Future<CellTypesFile> asTheyApplyNow();
}

/// [CurrentCellTypes] from the levels of [database] and the shipped
/// [content].
class DatabaseCurrentCellTypes implements CurrentCellTypes {
  /// Reads [database], with the shipped [content] of this start.
  const DatabaseCurrentCellTypes({
    required this._database,
    required this._content,
  });

  /// Where the levels and their edits are.
  final LocalDatabase _database;

  /// The shipped files, read and decoded at this start.
  final ShippedContent _content;

  /// Exactly the copy that a run started now would freeze, decoded as the
  /// run would decode it (`frozenCopiesOf`, then the decoder of the cell
  /// types file): one builder for both, so that what a screen shows of the
  /// levels outside a run is what judges the next run.
  @override
  Future<CellTypesFile> asTheyApplyNow() async {
    final copies = frozenCopiesOf(
      _content,
      await _database.currentLevels(),
      await _database.cellTypes(),
    );
    // frozenCopiesOf has decoded the text already, and throws when it does
    // not decode.
    return decodeCellTypesFileText(copies.cellTypesJson).file!;
  }
}
