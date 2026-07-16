import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:isar_community/isar.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/job.dart';
import 'jobs_notifier.dart';

// ── Infrastructure placeholders — overridden in main() ────────────────

final isarProvider = Provider<Isar>((ref) {
  throw UnimplementedError('isarProvider must be overridden in main()');
});

final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('sharedPreferencesProvider must be overridden in main()');
});

final dioProvider = Provider<Dio>((ref) {
  return Dio(BaseOptions(baseUrl: 'http://10.0.2.2:5234')); // adjust to your API base URL
});

// ── Jobs feature state ─────────────────────────────────────────────────

final selectedFilterProvider = StateProvider<String>((ref) => 'All');

/// The set of job IDs the user has bookmarked. StateProvider is the right
/// fit: it's a single piece of state that gets wholesale-replaced on each
/// toggle, and both JobCard (writer) and SavedScreen (reader) need to
/// share the same source of truth rather than each keeping their own copy.
final savedJobIdsProvider = StateProvider<Set<String>>((ref) => {});

final filteredJobsProvider = Provider<AsyncValue<List<Job>>>((ref) {
  final jobsAsync = ref.watch(jobsProvider);
  final filter = ref.watch(selectedFilterProvider);

  // if no specific filter, just hand back everything
  return jobsAsync.whenData((jobs) {
    if (filter == 'All') return jobs;

    // A specific filter chip ("Remote", "Full-time") implies "jobs I could
    // actually apply to right now" — closed listings are excluded from
    // those views and only ever visible under "All".
    final openJobs = jobs.where((job) => job.isOpen).toList();

    if (filter == 'Remote') {
      return openJobs.where((job) => job.location == 'Remote').toList();
    }

    return openJobs.where((job) => job.employmentType == filter).toList();
  });
});