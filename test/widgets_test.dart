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

  testWidgets('phone field reports a parsed number', (tester) async {
    IraqiPhone? phone;
    await tester.pumpWidget(wrap(IraqiPhoneField(onChanged: (p) => phone = p)));
    await tester.enterText(find.byType(TextFormField), '٠٧٧٠١٢٣٤٥٦٧');
    expect(phone?.e164, '+9647701234567');
    await tester.enterText(find.byType(TextFormField), '077');
    expect(phone, isNull);
  });

  testWidgets('amount field formats and writes the words', (tester) async {
    int? amount;
    await tester.pumpWidget(wrap(IqdAmountField(onChanged: (v) => amount = v)));
    await tester.enterText(find.byType(TextFormField), '٢٥٠٠٠');
    await tester.pump();
    expect(amount, 25000);
    expect(find.text('25,000'), findsOneWidget);
    expect(find.text('فقط خمسة وعشرون ألف دينار لا غير'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField), '');
    await tester.pump();
    expect(amount, isNull);
  });
}
