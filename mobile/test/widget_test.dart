// This is a basic Flutter widget test for MaintenancePro app.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:maintenance_pro/main.dart';

void main() {
  testWidgets('MaintenanceProApp smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const MaintenanceProApp());

    // Verify that our app displays the correct title and elements.
    expect(find.text('Maintenance Pro'), findsOneWidget);
    expect(find.text('FACAM Maintenance'), findsOneWidget);
    expect(find.text('Application prête !'), findsOneWidget);
    expect(find.byIcon(Icons.settings), findsOneWidget);
  });
}

