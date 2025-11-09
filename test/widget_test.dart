import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:assignment2/main.dart';

void main() {
  testWidgets('App loads without crashing', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    // Verifikasi bahwa halaman login muncul.
    expect(find.text('Login'), findsOneWidget);
    expect(find.text("Let's get started"), findsOneWidget);
  });
}
