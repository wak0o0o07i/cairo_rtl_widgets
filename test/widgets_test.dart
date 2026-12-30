import 'package:cairo_rtl_widgets/cairo_rtl_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget wrap(Widget child) => MaterialApp(home: Scaffold(body: child));

void main() {
  testWidgets('button taps, and is disabled while loading', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      wrap(ArabicButton(label: 'حفظ', onPressed: () => taps++)),
    );
    await tester.tap(find.text('حفظ'));
    expect(taps, 1);
    await tester.pumpWidget(
      wrap(ArabicButton(label: 'حفظ', loading: true, onPressed: () => taps++)),
    );
    await tester.tap(find.byType(FilledButton));
    expect(taps, 1);
  });

  testWidgets('field shows its label', (tester) async {
    await tester.pumpWidget(wrap(const ArabicTextField(label: 'الاسم')));
    expect(find.text('الاسم'), findsOneWidget);
  });
}
