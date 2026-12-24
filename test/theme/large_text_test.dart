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

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:universal_ccr_checklist/theme/field_sizes.dart';
import 'package:universal_ccr_checklist/theme/warning_level_colours.dart';

import 'four_themes.dart';

// Test fixtures: placeholder texts for a sample screen. No text a diver reads
// comes from here; they only fill the widgets with long enough lines.
const _title = 'Sample screen title, long enough to wrap';
const _step =
    'Sample step text that is long enough to wrap over several lines on a '
    'small phone';
const _fieldLabel = 'Sample value';
const _finalButton = 'Sample final button';
const _levelWords = ['Sample level one', 'Sample level two', 'Sample level 3'];
const _message = 'Sample message shown under a step, long enough to wrap';

/// A screen made only of themed widgets, laid out the way the run screen of
/// milestone M5 will need: a list that scrolls, rows that wrap, the warning
/// levels with their icon and word, a field and the big final button.
class _SampleScreen extends StatelessWidget {
  const _SampleScreen();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final sizes = theme.extension<FieldSizes>()!;
    final levels = theme.extension<WarningLevelColours>()!;
    return Scaffold(
      appBar: AppBar(title: const Text(_title, maxLines: 2)),
      body: SafeArea(
        child: ListView(
          padding: EdgeInsets.all(sizes.touchTargetSpacing),
          children: [
            Row(
              children: [
                SizedBox.square(
                  dimension: sizes.runScreenTouchTarget,
                  child: Checkbox(value: false, onChanged: (_) {}),
                ),
                SizedBox(width: sizes.touchTargetSpacing),
                Expanded(
                  child: Text(
                    _step,
                    style: theme.textTheme.bodyLarge!.copyWith(
                      fontSize: sizes.runScreenTextSize,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: sizes.touchTargetSpacing),
            const TextField(
              decoration: InputDecoration(labelText: _fieldLabel),
            ),
            for (final (index, level) in levels.all.indexed) ...[
              SizedBox(height: sizes.touchTargetSpacing),
              DecoratedBox(
                decoration: BoxDecoration(
                  color: level.container,
                  border: Border(
                    left: BorderSide(
                      color: level.accent,
                      width: sizes.touchTargetSpacing,
                    ),
                  ),
                ),
                child: Padding(
                  padding: EdgeInsets.all(sizes.touchTargetSpacing),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(level.icon, color: level.accent),
                      SizedBox(width: sizes.touchTargetSpacing),
                      Expanded(
                        child: Text(
                          '${_levelWords[index]}: $_message',
                          style: theme.textTheme.bodyLarge!.copyWith(
                            color: level.onContainer,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
            SizedBox(height: sizes.opposedActionSpacing),
            ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: sizes.finalButtonMinimumHeight,
                minWidth: double.infinity,
              ),
              child: FilledButton(
                onPressed: () {},
                child: const Text(_finalButton, textAlign: TextAlign.center),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

void main() {
  for (final MapEntry(key: name, value: theme) in themes.entries) {
    testWidgets('$name theme: a sample screen does not overflow at text scale '
        '2.0 on a small phone', (tester) async {
      // Rule R8.13 of docs/step-5/research/uiux.md: "widget tests on a small
      // phone size (for example 360x640 dp) with textScaleFactorTestValue =
      // 2.0 report no overflow". Default P14: "text follows the phone's size
      // up to 200%".
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

      await tester.pumpWidget(
        MaterialApp(theme: theme, home: const _SampleScreen()),
      );
      expect(tester.takeException(), isNull);

      // Scroll to the end, so that every row is laid out once.
      await tester.drag(find.byType(ListView), const Offset(0, -2000));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text(_finalButton), findsOneWidget);
      // The sample sizes its final button itself, from
      // FieldSizes.finalButtonMinimumHeight: the theme does not size any
      // button. This only shows that the themed FilledButton keeps that
      // height at text scale 2.0; the run screen of M5 must size its own
      // button and test it.
      expect(
        tester.getSize(find.byType(FilledButton)).height,
        greaterThanOrEqualTo(FieldSizes.standard.finalButtonMinimumHeight),
      );
    });
  }
}
