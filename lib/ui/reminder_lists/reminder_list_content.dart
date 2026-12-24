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

import '../../data/format/format_model.dart' show RowKind;
import '../../data/format/format_values.dart';
import '../../data/repositories/catalogue_repository.dart';
import '../../l10n/app_localizations.dart';
import '../common/draft_notice.dart';
import '../common/localized_text.dart';
import '../common/notice_box.dart';

/// What a reminder list holds, as TEXT (REQUIREMENTS.md, line 100: "A
/// reminder list is text only in the first version: it has no ticks and
/// nothing is recorded for it."): its title as a heading, the notice of a
/// draft when its model is not validated (as every screen of a list shows
/// it), then each section, its title as a heading, and each of its rows, in
/// the order of the file, a row with a parent set in under it.
///
/// No row has a tick, a field or a button: nothing here takes a touch, and
/// nothing is folded, so that the whole list is read once it is shown
/// (line 100: "at that point of the pre-dive routine divers are fully
/// equipped and may not have their phone with them, and gloves can prevent
/// the use of a touch screen."). A text that the sheet of the list leaves
/// open is said to be not decided yet, never guessed.
///
/// The rows are drawn here, not by the rows of the run screen: those draw a
/// row of a RUN (`RunRowsContext` needs a `RunView`, with its answers and its
/// judgement), and a reminder list is never run.
class ReminderListContent extends StatelessWidget {
  /// The content of [list], [inset] from the sides of its parent.
  const ReminderListContent({super.key, required this.list, this.inset = 16});

  /// The list.
  final ReminderList list;

  /// The room left on each side: none where the parent already leaves it
  /// (the screen after a completion).
  final double inset;

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final title = list.title.valueOrNull;
    final depths = _depths(list);
    return Column(
      key: ValueKey('reminderList.${list.listKey}'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(inset, 16, inset, 8),
          child: Semantics(
            // A node of its own: a heading never takes the lines under it.
            container: true,
            header: true,
            child: Text(
              title == null
                  ? texts.homeTitleNotDecided
                  : inLanguage(context, title, list.defaultLanguage),
              key: const Key('reminderListTitle'),
              style: theme.textTheme.titleLarge,
            ),
          ),
        ),
        if (list.showsDraftNotice)
          DraftNotice(
            key: const Key('reminderListDraftNotice'),
            margin: EdgeInsets.fromLTRB(inset, 0, inset, 8),
          ),
        for (final section in list.sections) ...[
          if (_sectionTitle(context, texts, section, list.defaultLanguage)
              case final heading?)
            Padding(
              padding: EdgeInsets.fromLTRB(inset, 16, inset, 4),
              child: Semantics(
                container: true,
                header: true,
                child: Text(
                  heading,
                  key: ValueKey('reminderListSection.${section.key}'),
                  style: theme.textTheme.titleMedium,
                ),
              ),
            ),
          for (final row in section.rows)
            _Row(
              key: ValueKey('reminderListRow.${row.key}'),
              list: list,
              row: row,
              depth: depths[row.key] ?? 0,
              inset: inset,
            ),
        ],
      ],
    );
  }

  /// The heading of [section]: its title, a line that says that it is not
  /// decided, or none for a section with no title.
  static String? _sectionTitle(
    BuildContext context,
    AppLocalizations texts,
    ReminderListSection section,
    String language,
  ) => switch (section.title) {
    Known(value: null) => null,
    Known(:final LocalizedText value) => inLanguage(context, value, language),
    Undecided() => texts.reminderListSectionNotDecided,
  };

  /// How deep each row is set in: one level more than the row it is shown
  /// under, up to [maxDepth]; a row whose parent is not shown, or a loop of
  /// parents, is not set in further.
  static Map<String, int> _depths(ReminderList list) {
    final parents = <String, String?>{
      for (final section in list.sections)
        for (final row in section.rows) row.key: row.parentKey,
    };
    final depths = <String, int>{};
    for (final key in parents.keys) {
      var depth = 0;
      final seen = <String>{key};
      var parent = parents[key];
      while (parent != null &&
          parents.containsKey(parent) &&
          seen.add(parent)) {
        depth++;
        parent = parents[parent];
      }
      depths[key] = depth.clamp(0, maxDepth);
    }
    return depths;
  }

  /// The deepest level of nesting that is set in further, as on the run
  /// screen (`runNestingLevels`).
  static const int maxDepth = 2;

  /// How far a row is set in per level.
  static const double indent = 24;
}

/// One row: its number when it has one, its text, the application texts
/// shown with it, and the line of a hardware not decided. Text only.
class _Row extends StatelessWidget {
  const _Row({
    super.key,
    required this.list,
    required this.row,
    required this.depth,
    required this.inset,
  });

  final ReminderList list;
  final ReminderListRow row;
  final int depth;
  final double inset;

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final style = Theme.of(context).textTheme.bodyLarge;
    final text = [
      for (final part in row.text)
        switch (part) {
          Known(:final value) => inLanguage(
            context,
            value,
            list.defaultLanguage,
          ),
          Undecided() => texts.reminderListTextNotDecided,
        },
    ].join(' ');
    final number = row.number;
    // A row of kind reminder carries its number, as the run screen numbers
    // it; a note or a sub-step has none.
    final shown = number != null && row.kind == const Known(RowKind.reminder)
        ? texts.reminderListNumbered('$number', text)
        : text;
    return Padding(
      padding: EdgeInsetsDirectional.only(
        start: inset + depth * ReminderListContent.indent,
        end: inset,
        top: 6,
        bottom: 6,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            container: true,
            child: Text(
              shown,
              key: const Key('reminderListRowText'),
              style: style,
            ),
          ),
          for (final appText in row.shows)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Semantics(
                container: true,
                child: Text(switch (appText) {
                  Known(:final value) => inLanguage(
                    context,
                    value,
                    list.appTextsLanguage,
                  ),
                  Undecided() => texts.reminderListTextNotDecided,
                }, style: style),
              ),
            ),
          if (row.appliesNotDecided)
            NoticeBox(
              key: const Key('reminderListAppliesNotDecided'),
              text: texts.reminderListAppliesNotDecided,
              margin: const EdgeInsets.only(top: 4),
            ),
        ],
      ),
    );
  }
}
