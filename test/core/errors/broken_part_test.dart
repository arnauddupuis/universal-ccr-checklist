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
