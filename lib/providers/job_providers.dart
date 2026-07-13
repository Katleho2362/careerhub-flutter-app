import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/job.dart';

/// The full list of jobs, loaded asynchronously.
///
/// FutureProvider is the right fit here: this is a one-shot asynchronous
/// read (simulating a network call) that produces a single List<Job>.
/// We don't mutate it in place — a "retry" is just re-running the future
/// via ref.invalidate(jobsProvider), which FutureProvider supports for free.
final jobsProvider = FutureProvider<List<Job>>((ref) async {
  // Simulated network delay — long enough to be clearly visible on screen,
  // per the assignment's "at least one second" requirement.
  await Future.delayed(const Duration(milliseconds: 1500));

  return [
    Job(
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
      title: 'Backend Engineer',
      company: 'DataWorks',
      location: 'Cape Town',
      employmentType: 'Contract',
      isOpen: true,
      description: 'Work on our payments API.',
    ),
    Job.closed(
      title: 'UX Designer',
      company: 'PixelCraft',
      location: 'Pretoria',
      salary: 'R20 000 – R35 000 per month',
      employmentType: 'Full-time',
      description: 'Design flows for our mobile app.',
    ),
    Job.remote(
      title: 'DevOps Engineer',
      company: 'CloudNine',
      employmentType: 'Full-time',
      isOpen: true,
      description: 'Manage our CI/CD pipelines.',
    ),
  ];
});

/// The label of the currently selected filter chip.
///
/// StateProvider is the right fit: a single small piece of UI state that
/// gets wholesale-replaced on each tap, with no derivation or async work
/// involved.
final selectedFilterProvider = StateProvider<String>((ref) => 'All');

/// The filtered list — derived from jobsProvider and selectedFilterProvider.
///
/// Provider (not StateProvider) is the right fit: this value is never set
/// directly by anyone, it only ever exists as a pure function of the other
/// two providers. Riverpod recomputes it automatically whenever either
/// dependency changes, so it can never drift out of sync with them —
/// this is what avoids the manual-sync bug described in Question 2.
final filteredJobsProvider = Provider<AsyncValue<List<Job>>>((ref) {
  final jobsAsync = ref.watch(jobsProvider);
  final filter = ref.watch(selectedFilterProvider);

  // whenData maps over the success case only, and transparently forwards
  // loading/error states through unchanged — so the widget watching this
  // provider still gets a proper AsyncValue with all three states intact.
  return jobsAsync.whenData((jobs) {
    if (filter == 'All') return jobs;

    if (filter == 'Remote') {
      return jobs.where((job) => job.location == 'Remote').toList();
    }

    // Matches against the real employmentType field on Job — e.g. 'Full-time'.
    return jobs.where((job) => job.employmentType == filter).toList();
  });
});
