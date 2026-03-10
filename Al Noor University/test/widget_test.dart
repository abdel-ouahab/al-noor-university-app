import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:Al_Noor_University/main.dart';

void main() {
  testWidgets('App launches and shows splash screen', (WidgetTester tester) async {
    await tester.pumpWidget(const UniversityApp());

    // Splash screen should show the university name
    expect(find.text('جامعة النور'), findsOneWidget);
  });

  testWidgets('Splash screen has loading indicator', (WidgetTester tester) async {
    await tester.pumpWidget(const UniversityApp());

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('App is wrapped in RTL Directionality', (WidgetTester tester) async {
    await tester.pumpWidget(const UniversityApp());

    final directionality = tester.widget<Directionality>(find.byType(Directionality).first);
    expect(directionality.textDirection, TextDirection.rtl);
  });
}