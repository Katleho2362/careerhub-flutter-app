// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import '../models/job.dart';

// final jobsProvider = FutureProvider<List<Job>>((ref) async {
//   await Future.delayed(const Duration(milliseconds: 1500));

//   return [
//     Job(
//       id: '1',
//       title: 'Flutter Developer',
//       company: 'CareerHub',
//       location: 'Johannesburg',
//       salary: 'R30 000 – R45 000 per month',
//       employmentType: 'Full-time',
//       isOpen: true,
//       closingDate: DateTime(2026, 8, 1),
//       description: 'Build and maintain our Flutter app.',
//     ),
//     const Job(
//       id: '2',
//       title: 'Backend Engineer',
//       company: 'DataWorks',
//       location: 'Cape Town',
//       employmentType: 'Contract',
//       isOpen: true,
//       description: 'Work on our payments API.',
//     ),
//     Job.closed(
//       id: '3',
//       title: 'UX Designer',
//       company: 'PixelCraft',
//       location: 'Pretoria',
//       salary: 'R20 000 – R35 000 per month',
//       employmentType: 'Full-time',
//       description: 'Design flows for our mobile app.',
//     ),
//     Job.remote(
//       id: '4',
//       title: 'DevOps Engineer',
//       company: 'CloudNine',
//       employmentType: 'Full-time',
//       isOpen: true,
//       description: 'Manage our CI/CD pipelines.',
//     ),
//   ];
// });

// final selectedFilterProvider = StateProvider<String>((ref) => 'All');

// final savedJobIdsProvider = StateProvider<Set<String>>(
//   (ref) => {},
// ); // CHANGED: was Set<int>

// final filteredJobsProvider = Provider<AsyncValue<List<Job>>>((ref) {
//   final jobsAsync = ref.watch(jobsProvider);
//   final filter = ref.watch(selectedFilterProvider);

//   return jobsAsync.whenData((jobs) {
//     if (filter == 'All') return jobs;

//     final openJobs = jobs.where((job) => job.isOpen).toList();

//     if (filter == 'Remote') {
//       return openJobs.where((job) => job.location == 'Remote').toList();
//     }

//     return openJobs.where((job) => job.employmentType == filter).toList();
//   });
// });

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/job.dart';
import '../providers/jobs_notifier.dart';

final selectedFilterProvider = StateProvider<String>((ref) => 'All');

/// The set of job IDs the user has bookmarked. StateProvider is the right
/// fit: it's a single piece of state that gets wholesale-replaced on each
/// toggle, and both JobCard (writer) and SavedScreen (reader) need to
/// share the same source of truth rather than each keeping their own copy.
final savedJobIdsProvider = StateProvider<Set<String>>((ref) => {});

final filteredJobsProvider = Provider<AsyncValue<List<Job>>>((ref) {
  final jobsAsync = ref.watch(jobsNotifierProvider);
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
