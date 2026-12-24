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
import '../../data/format/format_model.dart' show ListKind, SourceDocument;
import '../../data/format/format_values.dart';
import '../../data/repositories/catalogue_repository.dart';
import '../../l10n/app_localizations.dart';
import '../../startup/application_data.dart';
import '../common/draft_notice.dart';
import '../common/localized_text.dart';
import '../common/reading_body.dart';
import '../common/screen_bar.dart';
import 'about_view_model.dart';

/// The "About" tab of one shipped list (REQUIREMENTS.md, line 223:
/// "Versions are our own for every checklist: we do not use the
/// manufacturer's versioning. The version is only shown in an "About" or
/// "Info" tab of the checklist. That tab also names the manufacturer's
/// document and revision the checklist was made from."; decision D86 (c)),
/// opened by a touch on the row of the list on the home screen.
///
/// From top to bottom: the title of the list; what kind of list it is, in
/// the words of the home screen; the notice of a draft when its model is
/// not validated, as the home screen shows it; "Version" with our own
/// version of the list; under a heading, each document the list was made
/// from, by its name as its file gives it, with its revision, or a line
/// that says that the document prints none. A name or a revision that its
/// sheet leaves open is said "not decided yet", never guessed.
///
/// Nothing can be changed here. It is the ONE screen that shows the version
/// of a list (test/ui/about/version_only_on_about_test.dart).
///
/// Built with `Scaffold`, the shared [ScreenBar] and `SafeArea` (rule R8.14
/// of `docs/step-5/research/uiux.md`).
class AboutScreen extends StatefulWidget {
  /// The "About" tab of the list of the stored definition [definitionId].
  const AboutScreen({super.key, required this.definitionId});

  /// The stored definition of the list.
  final int definitionId;

  @override
  State<AboutScreen> createState() => _AboutScreenState();
}

class _AboutScreenState extends State<AboutScreen> {
  late final AboutViewModel _model;

  @override
  void initState() {
    super.initState();
    _model = AboutViewModel(
      data: context.read<ApplicationData>(),
      diver: context.read<DiverData>(),
      definitionId: widget.definitionId,
      day: context.read<AppDay>(),
      log: context.read<AppLog>(),
    )..addListener(_changed);
    unawaited(_model.start());
  }

  void _changed() => setState(() {});

  @override
  void dispose() {
    _model
      ..removeListener(_changed)
      ..dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    return Scaffold(
      appBar: ScreenBar(
        title: texts.aboutTitle,
        titleKey: const Key('aboutTitle'),
      ),
      // The list ends above the navigation bar of the system (decision D72
      // (d)).
      body: SafeArea(
        child: ReadingBody<ListAbout?>(
          state: _model.state,
          loading: texts.aboutLoading,
          readFailed: texts.aboutReadFailed,
          gone: texts.aboutGone,
          onRetry: () => unawaited(_model.retry()),
          ready: (context, about) => about == null
              ? GoneView(text: texts.aboutGone)
              : _AboutList(about: about),
        ),
      ),
    );
  }
}

/// The lines of the tab.
class _AboutList extends StatelessWidget {
  const _AboutList({required this.about});

  final ListAbout about;

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final title = about.title.valueOrNull;
    return ListView(
      key: const Key('aboutList'),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
      children: [
        Semantics(
          // A node of its own: a heading never takes the lines under it.
          container: true,
          header: true,
          child: Text(
            title == null
                ? texts.homeTitleNotDecided
                : inLanguage(context, title, about.defaultLanguage),
            key: const Key('aboutListTitle'),
            style: theme.textTheme.titleLarge,
          ),
        ),
        // The space between two lines is the padding of a line, never a
        // child of its own: a child of the list is a node that a screen
        // reader stops on, and a spacer would be one with nothing to say.
        _Line(
          key: const Key('aboutKind'),
          top: 4,
          text: switch (about.kind.valueOrNull) {
            ListKind.checklist => texts.homeKindChecklist,
            ListKind.reminder => texts.homeKindReminder,
            null => texts.homeKindNotDecided,
          },
        ),
        if (about.showsDraftNotice)
          const DraftNotice(
            key: Key('aboutDraftNotice'),
            margin: EdgeInsets.only(top: 8, bottom: 8),
          ),
        _Line(
          key: const Key('aboutVersion'),
          top: 8,
          // Our own version, written as a plain number: never grouped by
          // the language of the phone.
          text: texts.aboutVersion('${about.version}'),
        ),
        Padding(
          padding: const EdgeInsets.only(top: 24, bottom: 8),
          child: Semantics(
            container: true,
            header: true,
            child: Text(
              texts.aboutMadeFromHeader,
              key: const Key('aboutMadeFromHeader'),
              style: theme.textTheme.titleMedium,
            ),
          ),
        ),
        if (about.sources.isEmpty)
          _Line(key: const Key('aboutNoDocument'), text: texts.aboutNoDocument),
        for (final (index, source) in about.sources.indexed)
          _Source(
            key: ValueKey('aboutSource.$index'),
            source: source,
            defaultLanguage: about.defaultLanguage,
          ),
      ],
    );
  }
}

/// One line of the tab: a node of its own, read once, [top] under the line
/// before it.
class _Line extends StatelessWidget {
  const _Line({super.key, required this.text, this.top = 0});

  final String text;
  final double top;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(top: top),
    child: Semantics(
      container: true,
      child: Text(text, style: Theme.of(context).textTheme.bodyLarge),
    ),
  );
}

/// One document the list was made from: its name, then its revision, read
/// as ONE line by a screen reader.
class _Source extends StatelessWidget {
  const _Source({
    super.key,
    required this.source,
    required this.defaultLanguage,
  });

  final SourceDocument source;
  final String defaultLanguage;

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final name = switch (source.document) {
      Known(:final value) => inLanguage(context, value, defaultLanguage),
      Undecided() => texts.aboutDocumentNotDecided,
    };
    final revision = switch (source.revision) {
      Known(value: null) => texts.aboutNoRevision,
      Known(:final LocalizedText value) => texts.aboutRevision(
        inLanguage(context, value, defaultLanguage),
      ),
      Undecided() => texts.aboutRevisionNotDecided,
    };
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: MergeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              name,
              key: const Key('aboutDocument'),
              style: theme.textTheme.bodyLarge?.copyWith(
                fontWeight: FontWeight.w500,
              ),
            ),
            Text(
              revision,
              key: const Key('aboutRevision'),
              style: theme.textTheme.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }
}
