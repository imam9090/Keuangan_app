import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:keuangan_app/main.dart';

void main() {
  testWidgets('App loads without crashing', (WidgetTester tester) async {
    await tester.pumpWidget(const KeuanganApp());
    expect(find.text('Keuangan Saya'), findsOneWidget);
  });
}
