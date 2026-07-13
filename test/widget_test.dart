import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:careerhub_flutter_project/main.dart';

void main() {
  testWidgets(
    'CareerHub shows loading, then job cards, then reacts to filters',
    (WidgetTester tester) async {
      await tester.pumpWidget(const ProviderScope(child: CareerHubApp()));

      // --- Loading state ---
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text('Flutter Developer'), findsNothing);

      // Advance fake time past the simulated network delay.
      await tester.pump(const Duration(milliseconds: 1600));

      // --- Data state ---
      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(find.text('Flutter Developer'), findsOneWidget);
      expect(find.text('Backend Engineer'), findsOneWidget);
      expect(find.text('UX Designer'), findsOneWidget);
      expect(find.text('DevOps Engineer'), findsOneWidget);

      // TODO: replace with your JobCard's real status/fit-type badge text
      // e.g. expect(find.text('Open'), findsNWidgets(3));
      //      expect(find.text('Closed'), findsOneWidget);

      // --- Filter interaction ---
      await tester.tap(find.text('Remote'));
      await tester.pump();

      expect(find.text('DevOps Engineer'), findsOneWidget);
      expect(find.text('Flutter Developer'), findsNothing);

      // --- Restore full list ---
      await tester.tap(find.text('All'));
      await tester.pump();

      expect(find.text('Flutter Developer'), findsOneWidget);
      expect(find.text('DevOps Engineer'), findsOneWidget);
    },
  );
}
