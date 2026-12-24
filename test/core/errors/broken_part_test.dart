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

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:universal_ccr_checklist/core/errors/broken_part.dart';

void main() {
  // Test fixture: the caller gives the text; this one is not shipped.
  const message = 'fixture message';

  testWidgets('shows the given text with nothing above it', (tester) async {
    await tester.pumpWidget(const BrokenPart(message: message));
    expect(find.text(message), findsOneWidget);
    final text = tester.widget<Text>(find.text(message));
    expect(text.textAlign, TextAlign.center);
    final direction = tester.widget<Directionality>(
      find.byType(Directionality).last,
    );
    expect(direction.textDirection, TextDirection.ltr);
  });

  testWidgets('follows the text direction of its context', (tester) async {
    await tester.pumpWidget(
      const Directionality(
        textDirection: TextDirection.rtl,
        child: BrokenPart(message: message),
      ),
    );
    final direction = tester.widget<Directionality>(
      find.byType(Directionality).last,
    );
    expect(direction.textDirection, TextDirection.rtl);
  });

  testWidgets('uses the direction and style it is given', (tester) async {
    const style = TextStyle(fontSize: 20);
    await tester.pumpWidget(
      const BrokenPart(
        message: message,
        textDirection: TextDirection.rtl,
        style: style,
      ),
    );
    final direction = tester.widget<Directionality>(
      find.byType(Directionality).last,
    );
    expect(direction.textDirection, TextDirection.rtl);
    expect(tester.widget<Text>(find.text(message)).style, style);
  });
}
