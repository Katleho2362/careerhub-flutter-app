import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:careerhub_flutter_project/main.dart';
import 'package:careerhub_flutter_project/models/job.dart';
import 'package:careerhub_flutter_project/providers/jobs_notifier.dart';
import 'package:careerhub_flutter_project/core/app_providers.dart';

/// Test double for JobsNotifier. Extends the SAME generated base class
/// the real notifier extends, so Riverpod treats it as a drop-in
/// replacement. build() returns the same hardcoded jobs the original
/// FutureProvider used to return, after the same delay, so the
/// loading-state assertion (pump, then advance 1600ms) still holds.
class _FakeJobsNotifier extends JobsNotifier {
  @override
  Future<List<Job>> build() async {
    await Future.delayed(const Duration(milliseconds: 1500));

    return [
      Job(
        id: '1',
        title: 'Flutter Developer',
        company: 'CareerHub',
        location: 'Johannesburg',
        salary: 'R30 000 – R45 000 per month',
        employmentType: 'Full-time',
        isOpen: true,
        closingDate: DateTime(2026, 8, 1),
        description: 'Build and maintain our Flutter app.',
      ),
      const Job(
        id: '2',
        title: 'Backend Engineer',
        company: 'DataWorks',
        location: 'Cape Town',
        employmentType: 'Contract',
        isOpen: true,
        description: 'Work on our payments API.',
      ),
      Job.closed(
        id: '3',
        title: 'UX Designer',
        company: 'PixelCraft',
        location: 'Pretoria',
        salary: 'R20 000 – R35 000 per month',
        employmentType: 'Full-time',
        description: 'Design flows for our mobile app.',
      ),
      Job.remote(
        id: '4',
        title: 'DevOps Engineer',
        company: 'CloudNine',
        employmentType: 'Full-time',
        isOpen: true,
        description: 'Manage our CI/CD pipelines.',
      ),
    ];
  }
}

void main() {
  testWidgets(
    'CareerHub shows loading, then job cards, nav bar, and reacts to filters',
    (WidgetTester tester) async {
      // NEW: filterNotifierProvider (watched by HomeScreen) depends on
      // sharedPreferencesProvider. In production this is overridden in
      // main.dart with a real SharedPreferences instance obtained during
      // async startup. This test never runs main(), so without this
      // override sharedPreferencesProvider still points at its
      // UnimplementedError placeholder, and HomeScreen throws the instant
      // it tries to read the current filter.
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            jobsProvider.overrideWith(() => _FakeJobsNotifier()),
            sharedPreferencesProvider.overrideWithValue(prefs),
          ],
          child: const CareerHubApp(),
        ),
      );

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
