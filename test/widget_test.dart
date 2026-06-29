import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('renders a basic MaterialApp', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Text('Firestore Todo App'),
        ),
      ),
    );

    expect(find.text('Firestore Todo App'), findsOneWidget);
  });
}
