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

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/dates/app_day.dart';
import '../../core/log/app_log.dart';
import '../../data/format/format_values.dart';
import '../../data/repositories/level_editor.dart';
import '../../l10n/app_localizations.dart';
import '../../startup/application_data.dart';
import '../../theme/field_sizes.dart';
import '../common/localized_text.dart';
import '../common/decimal_mark.dart';
import '../common/notice_box.dart';
import '../common/reading_body.dart';
import '../common/refusal_texts.dart';
import '../common/screen_bar.dart';
import '../common/write_outcome.dart';
import 'level_dialog.dart';
import 'level_texts.dart';
import 'levels_view_model.dart';

/// The editor of the levels with its view model, as its route builds it;
/// [levelId] is the level to show first, or null.
Widget levelsRoute({int? levelId}) => ChangeNotifierProvider<LevelsViewModel>(
  create: (context) {
    final model = LevelsViewModel(
      diver: context.read<DiverData>(),
      day: context.read<AppDay>(),
      log: context.read<AppLog>(),
    );
    unawaited(model.start());
    return model;
  },
  child: LevelsScreen(levelId: levelId),
);

/// The editor of the levels of the cell types (REQUIREMENTS.md, line 139:
/// "The rules live in the cell type. They are a configuration option that
/// the user can edit, with 3 limiting factors").
///
/// Each level is shown as the files and the diver give it, never with a
/// number of the code: what it judges, its limit with the word and the
/// colours of its level (`NoticeBox`), and what the diver's edit does now.
/// Only the number of a bound of a decided level can be changed (decision
/// D40 (i)): in a dialog with "Save" and "Cancel" (decision D44 (n)). A
/// level changed by the diver says so and offers to go back to the shipped
/// value, on a row of its own (rule R1.5). The limit of the linearity is
/// shown with its number, read from the files, and cannot be changed
/// (decision D44 (s)); a level that the sheet left undecided cannot be
/// changed (decision D44 (l)). No draft notice: present behaviour, tied to
/// question F8 (decision D44 (s)). The general rules are not shown.
class LevelsScreen extends StatelessWidget {
  /// The editor; [levelId] is the level to show first, or null.
  const LevelsScreen({super.key, this.levelId});

  /// The level to show first, or null.
  final int? levelId;

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final model = context.watch<LevelsViewModel>();
    return Scaffold(
      appBar: ScreenBar(
        title: texts.levelsTitle,
        titleKey: const Key('levelsTitle'),
      ),
      body: SafeArea(
        child: ReadingBody<LevelsView>(
          state: model.state,
          loading: texts.levelsLoading,
          readFailed: texts.levelsReadFailed,
          onRetry: () => unawaited(model.retry()),
          ready: (context, view) => _LevelsList(view: view, levelId: levelId),
        ),
      ),
    );
  }
}

class _LevelsList extends StatefulWidget {
  const _LevelsList({required this.view, required this.levelId});

  final LevelsView view;
  final int? levelId;

  @override
  State<_LevelsList> createState() => _LevelsListState();
}

class _LevelsListState extends State<_LevelsList> {
  final GlobalKey _first = GlobalKey();

  @override
  void initState() {
    super.initState();
    if (widget.levelId != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final target = _first.currentContext;
        if (target != null && target.mounted) {
          unawaited(Scrollable.ensureVisible(target));
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final mark = phoneDecimalMark(context);
    // Every row is built, so that the level to show first can be scrolled
    // to; the list is short (the levels of the shipped file).
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: Text(
              texts.levelsIntro,
              key: const Key('levelsIntro'),
              style: theme.textTheme.bodyLarge,
            ),
          ),
          if (widget.view.isEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
              child: Text(texts.levelsNone, style: theme.textTheme.bodyLarge),
            ),
          for (final group in widget.view.groups) ...[
            _Header(text: _groupName(context, group)),
            for (final row in group.levels)
              _LevelRow(
                key: row.id == widget.levelId
                    ? _first
                    : ValueKey('level:${row.id}'),
                row: row,
                mark: mark,
              ),
          ],
        ],
      ),
    );
  }

  String _groupName(BuildContext context, LevelGroup group) {
    final texts = AppLocalizations.of(context);
    return switch (group.kind) {
      LevelGroupKind.cellType => switch (group.cellType?.name) {
        Known(:final value) => inLanguage(context, value, null),
        Undecided() => texts.homeNameNotDecided,
        null => texts.homeCellTypeNotShipped,
      },
      LevelGroupKind.all => texts.levelsGroupAll,
      LevelGroupKind.typeNotDecided => texts.levelsGroupTypeNotDecided,
      LevelGroupKind.notShipped => texts.levelsGroupNotShipped,
    };
  }
}

/// A heading of the editor.
class _Header extends StatelessWidget {
  const _Header({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
    child: Semantics(
      container: true,
      header: true,
      child: Text(text, style: Theme.of(context).textTheme.titleLarge),
    ),
  );
}

/// One level: what it judges, the limit that applies now, what the diver's
/// edit does, and its actions.
class _LevelRow extends StatefulWidget {
  const _LevelRow({super.key, required this.row, required this.mark});

  final LevelRowData row;
  final String mark;

  @override
  State<_LevelRow> createState() => _LevelRowState();
}

class _LevelRowState extends State<_LevelRow> {
  String? _message;

  Future<void> _backToShipped() async {
    final model = context.read<LevelsViewModel>();
    final outcome = await model.backToShipped(widget.row.id);
    if (!mounted) return;
    final texts = AppLocalizations.of(context);
    setState(
      () => _message = switch (outcome) {
        WriteDone() => null,
        WriteRefused(:final refusal) => refusalText(texts, refusal),
        WriteGone(:final kind) => goneText(texts, kind),
        WriteFailed() => texts.commonWriteFailed,
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final sizes = theme.extension<FieldSizes>()!;
    final level = widget.row.level;
    final mark = widget.mark;
    final shipped = level.shipped?.limit;
    final partLimits = widget.row.partLimits;
    final message = _message;
    final number = level.diversNumber;
    final stored = level.stored.limit;
    final quantity = quantityName(
      texts,
      level.shipped?.quantity ?? level.stored.quantity,
    );
    // What a screen reader reads after each button: the level it acts on
    // (decision D56 (g)).
    final limit = limitLine(texts, applyingLimit(level), mark);
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Text(quantity, style: theme.textTheme.titleMedium),
          ),
          if (partLimits != null) ...[
            PartLimitBoxes(limits: partLimits, mark: mark),
            _Line(text: texts.levelsPartNotEditable),
          ] else
            LimitBox(limit: applyingLimit(level), mark: mark),
          if (level.edit == LevelEdit.applies) ...[
            _Line(
              key: const Key('levelChanged'),
              text: texts.levelsChanged,
              style: theme.textTheme.labelLarge,
            ),
            if (shipped is BoundLevel)
              _Line(
                text: texts.levelsShippedValue(
                  valueWithUnit(texts, shipped.value, shipped.unit, mark),
                ),
              ),
          ],
          if (level.edit == LevelEdit.setAside &&
              number != null &&
              stored is BoundLevel)
            NoticeBox(
              key: const Key('levelSetAside'),
              // Set aside because the levels of its reading would be out of
              // order (Arnaud's answer R11 (b)), or because the level changed
              // in the application since (decision D41 (d)).
              text: level.outOfOrder
                  ? texts.levelsSetAsideOutOfOrder(
                      valueWithUnit(texts, number, stored.unit, mark),
                    )
                  : texts.levelsSetAside(
                      valueWithUnit(texts, number, stored.unit, mark),
                    ),
            ),
          if (level.editable)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton(
                  key: const Key('levelChange'),
                  onPressed: () =>
                      unawaited(showLevelDialog(context, widget.row.id)),
                  child: Text(
                    texts.levelsChange,
                    semanticsLabel: texts.levelsChangeLabel(quantity, limit),
                  ),
                ),
              ),
            ),
          if (level.edit != LevelEdit.notEdited)
            Padding(
              // On a row of its own, apart from "Change the number": it drops
              // the diver's number (rule R1.5).
              padding: EdgeInsets.fromLTRB(
                16,
                level.editable ? sizes.opposedActionSpacing : 0,
                16,
                0,
              ),
              child: OutlinedButton(
                key: const Key('levelBackToShipped'),
                onPressed: () => unawaited(_backToShipped()),
                child: Text(
                  texts.levelsBackToShipped,
                  semanticsLabel: texts.levelsBackToShippedLabel(
                    quantity,
                    limit,
                  ),
                ),
              ),
            ),
          if (message != null)
            NoticeBox(
              key: const Key('levelMessage'),
              text: message,
              margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            ),
        ],
      ),
    );
  }
}

/// A line of text of a level row.
class _Line extends StatelessWidget {
  const _Line({super.key, required this.text, this.style});

  final String text;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
    child: Text(text, style: style ?? Theme.of(context).textTheme.bodyLarge),
  );
}
