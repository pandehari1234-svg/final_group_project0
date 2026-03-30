import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Material app smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Text('Smart Meeting Assistant'),
        ),
      ),
    );

    expect(find.text('Smart Meeting Assistant'), findsOneWidget);
  });
}
