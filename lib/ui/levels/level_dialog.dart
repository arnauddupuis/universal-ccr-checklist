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
import '../../core/numbers/exact_decimal.dart';
import '../../core/numbers/typed_decimal_parser.dart';
import '../../data/format/format_values.dart' show maxDecimalCharacters;
import '../../data/repositories/level_editor.dart';
import '../../l10n/app_localizations.dart';
import '../../startup/application_data.dart';
import '../../theme/field_sizes.dart';
import '../common/decimal_mark.dart';
import '../common/notice_box.dart';
import '../common/reading_view_model.dart';
import '../common/refusal_texts.dart';
import '../common/write_outcome.dart';
import 'level_texts.dart';
import 'levels_view_model.dart';

/// The largest number of decimals that the field of a level takes: decision
/// D21, "A typed number accepts up to two decimals whatever its unit, unless
/// its value in the checklist file gives another largest number of
/// decimals". A level of the cell types file gives none.
const int levelTypedDecimals = 2;

/// Opens the dialog that changes the number of the level [levelId] (decision
/// D44 (n): a dialog with "Save" and "Cancel"). Its view model reads that
/// level alone ([LevelViewModel]).
Future<void> showLevelDialog(BuildContext context, int levelId) =>
    showDialog<void>(
      context: context,
      builder: (dialogContext) => ChangeNotifierProvider<LevelViewModel>(
        create: (c) {
          final model = LevelViewModel(
            diver: c.read<DiverData>(),
            levelId: levelId,
            day: c.read<AppDay>(),
            log: c.read<AppLog>(),
          );
          unawaited(model.start());
          return model;
        },
        child: LevelDialog(levelId: levelId),
      ),
    );

/// The dialog of one level: the limit that applies now, the shipped value,
/// and a field for the diver's number, with its unit outside the field
/// (rule R3.16). "Save" writes it through the editor; "Cancel" leaves it as
/// it was. Back, or a touch outside, with a number typed and not saved asks
/// first (decision D44 (z)). While a save runs, nothing else is taken: no
/// second save, no "Cancel", no way back, and "Save" says that the save runs
/// (decision D58 (c)); a save that fails is said in the dialog (decision D56
/// (e)).
class LevelDialog extends StatefulWidget {
  /// The dialog of the level [levelId].
  const LevelDialog({super.key, required this.levelId});

  /// The level.
  final int levelId;

  @override
  State<LevelDialog> createState() => _LevelDialogState();
}

class _LevelDialogState extends State<LevelDialog> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focus = FocusNode();
  String? _initial;
  String? _message;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _focus.addListener(_onFocus);
    _controller.addListener(_onText);
  }

  @override
  void dispose() {
    _focus.dispose();
    _controller.dispose();
    super.dispose();
  }

  bool get _changed => _initial != null && _controller.text != _initial;

  void _onText() => setState(() {});

  /// A number is checked when the field loses the focus (rule R3.18).
  void _onFocus() {
    if (!_focus.hasFocus && _controller.text.isNotEmpty) {
      setState(() => _message = _refusalOf(_parse()));
    }
  }

  /// The whole number in the field, or null: the unit beside the field
  /// takes its plural form (decision D56 (h)).
  int? _wholeTyped() {
    final value = _parse().value;
    return value == null ? null : _whole(value);
  }

  int? _whole(ExactDecimal number) =>
      number.fitsScaledInt(0) ? number.toScaledInt(0) : null;

  TypedDecimalResult _parse() => parseTypedDecimal(
    _controller.text,
    maxIntegerDigits: maxDecimalCharacters,
    maxDecimals: levelTypedDecimals,
    allowNegative: false,
  );

  String? _refusalOf(TypedDecimalResult result) {
    final texts = AppLocalizations.of(context);
    return switch (result.refusal) {
      null => null,
      TypedDecimalRefusal.empty ||
      TypedDecimalRefusal.digitMissing => texts.levelsNumberEmpty,
      TypedDecimalRefusal.invalidCharacter ||
      TypedDecimalRefusal.moreThanOneMark => texts.levelsNumberInvalid,
      TypedDecimalRefusal.tooManyDecimals => texts.levelsNumberTooManyDecimals(
        levelTypedDecimals,
      ),
      // What the format cannot store, as the editor says it.
      TypedDecimalRefusal.tooLarge || TypedDecimalRefusal.negativeNotAllowed =>
        refusalText(texts, DiverRefusal.numberNotStorable),
    };
  }

  Future<void> _save(LevelViewModel model) async {
    // A save runs: "Save" and the done key of the keyboard do nothing more
    // (decision D56 (e)).
    if (_saving) return;
    final result = _parse();
    final value = result.value;
    if (value == null) {
      setState(() => _message = _refusalOf(result));
      return;
    }
    setState(() => _saving = true);
    final outcome = await model.save(value);
    if (!mounted) return;
    final texts = AppLocalizations.of(context);
    setState(() {
      _saving = false;
      _message = switch (outcome) {
        WriteDone() => null,
        WriteRefused(:final refusal) => refusalText(texts, refusal),
        WriteGone(:final kind) => goneText(texts, kind),
        WriteFailed() => texts.commonWriteFailed,
      };
    });
    if (outcome is WriteDone) Navigator.of(context).pop();
  }

  Future<void> _askBeforeLeaving() async {
    final texts = AppLocalizations.of(context);
    final leave = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        scrollable: true,
        // Two opposed buttons stay 24 dp apart, also when a large text
        // stacks them (rule R1.5; decision D56 (d)).
        actionsOverflowButtonSpacing: Theme.of(c)
            .extension<FieldSizes>()!
            .opposedActionSpacing,
        content: Text(texts.levelsLeaveQuestion),
        actions: [
          TextButton(
            key: const Key('levelStay'),
            onPressed: () => Navigator.of(c).pop(false),
            child: Text(texts.levelsStay),
          ),
          SizedBox(
            width: Theme.of(c).extension<FieldSizes>()!.opposedActionSpacing,
          ),
          TextButton(
            key: const Key('levelLeave'),
            onPressed: () => Navigator.of(c).pop(true),
            child: Text(texts.levelsLeave),
          ),
        ],
      ),
    );
    if (leave == true && mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final model = context.watch<LevelViewModel>();
    // While a save runs, "Cancel" and the way back wait for its end, with
    // no question: the diver sees how it ended, and a number being written
    // is never left behind (decision D56 (e)).
    final cancel = TextButton(
      key: const Key('levelCancel'),
      onPressed: _saving ? null : () => Navigator.of(context).pop(),
      child: Text(texts.levelsCancel),
    );
    Widget plain(String text) =>
        AlertDialog(scrollable: true, content: Text(text), actions: [cancel]);
    return PopScope(
      canPop: !_changed && !_saving,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && !_saving) unawaited(_askBeforeLeaving());
      },
      child: switch (model.state) {
        ScreenLoading() => AlertDialog(
          content: const Center(child: CircularProgressIndicator()),
          actions: [cancel],
        ),
        ScreenOpenFailed() => plain(texts.dataFailureText),
        ScreenReadFailed() => plain(texts.levelsReadFailed),
        ScreenGone() => plain(goneText(texts, DiverRowKind.level)),
        ScreenReady(data: LevelGone()) => plain(
          goneText(texts, DiverRowKind.level),
        ),
        ScreenReady(data: LevelFound(:final level)) => _form(
          context,
          model,
          level,
          cancel,
        ),
      },
    );
  }

  Widget _form(
    BuildContext context,
    LevelViewModel model,
    EditableLevel level,
    Widget cancel,
  ) {
    final texts = AppLocalizations.of(context);
    final mark = phoneDecimalMark(context);
    final applying = applyingLimit(level);
    final shipped = level.shipped?.limit;
    final title = Text(
      quantityName(texts, level.shipped?.quantity ?? level.stored.quantity),
    );
    if (!level.editable || shipped is! BoundLevel || applying is! BoundLevel) {
      return AlertDialog(
        scrollable: true,
        title: title,
        content: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            LimitBox(limit: applying, mark: mark),
            NoticeBox(
              text: refusalText(texts, DiverRefusal.levelNotDecided),
              margin: const EdgeInsets.only(top: 8),
            ),
          ],
        ),
        actions: [cancel],
      );
    }
    if (_initial == null) {
      // The field starts with the number that applies now, shown back as the
      // field would take it (rule R8.17).
      // No field listens yet: it is built below, for the first time.
      final initial = levelNumber(applying.value, mark);
      _initial = initial;
      _controller
        ..removeListener(_onText)
        ..value = TextEditingValue(
          text: initial,
          selection: TextSelection.collapsed(offset: initial.length),
        )
        ..addListener(_onText);
    }
    final message = _message;
    final sizes = Theme.of(context).extension<FieldSizes>()!;
    return AlertDialog(
      scrollable: true,
      // Two opposed buttons stay 24 dp apart, also when a large text stacks
      // them (rule R1.5; decision D56 (d)).
      actionsOverflowButtonSpacing: sizes.opposedActionSpacing,
      title: title,
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LimitBox(limit: applying, mark: mark),
          Padding(
            padding: const EdgeInsets.fromLTRB(0, 0, 0, 16),
            child: Text(
              texts.levelsShippedValue(
                valueWithUnit(texts, shipped.value, shipped.unit, mark),
              ),
              key: const Key('levelDialogShipped'),
            ),
          ),
          // The field is one node with its message: a screen reader reads
          // the refusal with the field (decision D56 (g)).
          Semantics(
            container: true,
            hint: message,
            child: TextField(
              key: const Key('levelNumber'),
              controller: _controller,
              focusNode: _focus,
              autofocus: true,
              keyboardType: isCalendarUnit(shipped.unit)
                  ? TextInputType.number
                  : const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                // Read with its unit (rule R3.16; decision D56 (g)).
                label: Text(
                  texts.levelsNumberLabel,
                  semanticsLabel: numberFieldLabel(texts, shipped.unit),
                ),
                suffixText: unitSuffix(
                  texts,
                  shipped.unit,
                  _wholeTyped() ?? _whole(applying.value) ?? 0,
                ),
                border: const OutlineInputBorder(),
              ),
              onSubmitted: (_) => unawaited(_save(model)),
            ),
          ),
          if (message != null)
            // A live region: the refusal is said when it appears (decision
            // D56 (g)).
            Semantics(
              container: true,
              liveRegion: true,
              label: message,
              child: ExcludeSemantics(
                child: NoticeBox(
                  key: const Key('levelDialogMessage'),
                  text: message,
                  margin: const EdgeInsets.only(top: 8),
                ),
              ),
            ),
        ],
      ),
      actions: [
        cancel,
        SizedBox(width: sizes.opposedActionSpacing),
        // While the save runs, "Save" is disabled and says so, in words in
        // place of its label, read so by a screen reader (decision D58 (c);
        // rule R1.7 of docs/step-5/research/uiux.md). No time limit: decided
        // in wave 4.
        FilledButton(
          key: const Key('levelSave'),
          onPressed: _saving ? null : () => unawaited(_save(model)),
          child: _saving
              ? Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const ExcludeSemantics(child: Icon(Icons.hourglass_top)),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        texts.levelsSaving,
                        key: const Key('levelSaving'),
                      ),
                    ),
                  ],
                )
              : Text(texts.levelsSave),
        ),
      ],
    );
  }
}

/// The limit that applies now to [level]: the diver's number when the edit
/// applies, the shipped limit otherwise (an edit set aside never applies:
/// decision D41 (d)).
LevelLimit applyingLimit(EditableLevel level) => switch (level.edit) {
  LevelEdit.applies => level.stored.limit,
  LevelEdit.notEdited ||
  LevelEdit.setAside => level.shipped?.limit ?? level.stored.limit,
};
