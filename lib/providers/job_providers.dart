import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

import '../models/job.dart';

import 'jobs_notifier.dart';
import 'filter_notifier.dart';

// isarProvider, sharedPreferencesProvider, dioProvider REMOVED from
// this file — they now live in ../core/app_providers.dart to avoid
// a circular import (filter_notifier.dart needs sharedPreferencesProvider,
// this file needs filterNotifierProvider — they can't import each other).

final savedJobIdsProvider = StateProvider<Set<String>>((ref) => {});

final filteredJobsProvider = Provider<AsyncValue<List<Job>>>((ref) {
  final jobsAsync = ref.watch(jobsProvider);
  final filter = ref.watch(filterProvider);

  return jobsAsync.whenData((jobs) {
    if (filter == 'All') return jobs;

    final openJobs = jobs.where((job) => job.isOpen).toList();

    if (filter == 'Remote') {
      return openJobs.where((job) => job.location == 'Remote').toList();
    }

    return openJobs.where((job) => job.employmentType == filter).toList();
  });
});
