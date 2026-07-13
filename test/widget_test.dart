import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:careerhub_flutter_project/main.dart';

void main() {
  testWidgets(
    'CareerHub shows loading, then job cards, nav bar, and reacts to filters',
    (WidgetTester tester) async {
      await tester.pumpWidget(const ProviderScope(child: CareerHubApp()));

      // Extra pump: MaterialApp.router resolves its initial route through
      // GoRouter's delegate rather than a hardcoded `home` widget — this
      // lets that resolution settle before we assert on the tree.
      await tester.pump();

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

      // --- NavigationBar destinations (new in 1.4) ---
      expect(find.text('Jobs'), findsOneWidget);
      expect(find.text('Saved'), findsOneWidget);

      // --- Filter interaction ---
      await tester.tap(find.text('Remote'));
      await tester.pump();

      expect(find.text('DevOps Engineer'), findsOneWidget);
      expect(find.text('Flutter Developer'), findsNothing);

      await tester.tap(find.text('All'));
      await tester.pump();

      expect(find.text('Flutter Developer'), findsOneWidget);
      expect(find.text('DevOps Engineer'), findsOneWidget);
    },
  );
}
