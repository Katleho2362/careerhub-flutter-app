import 'package:careerhub_flutter_project/providers/jobs_notifier.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/job_providers.dart';
import '../widgets/job_card.dart';

class SavedScreen extends ConsumerWidget {
  const SavedScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final jobsAsync = ref.watch(jobsNotifierProvider);
    final savedIds = ref.watch(savedJobIdsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Saved Jobs')),
      body: jobsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Couldn\'t load jobs.'),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: () =>
                    ref.invalidate(jobsNotifierProvider), // ✅ was jobsProvider
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
        // Go through every job, and keep only the ones whose ID number is in my bookmarked list.
        data: (jobs) {
          final saved = jobs.where((job) => savedIds.contains(job.id)).toList();

          // If nothing's bookmarked, show a friendly message instead of a blank screen
          if (saved.isEmpty) {
            return const Center(child: Text('Jobs you save will appear here.'));
          }

          return ListView.builder(
            padding: const EdgeInsets.symmetric(vertical: 8),
            itemCount: saved.length,
            itemBuilder: (context, index) {
              final job = saved[index];
              return JobCard(
                job: job,
                // Note: /jobs/:id belongs to the Jobs branch, so pushing
                // it from the Saved tab will switch the visible tab to
                // Jobs — same behavior as tapping a search result that
                // lives in a different tab on most apps.
                onTap: () => context.push('/jobs/${job.id}'),
              );
            },
          );
        },
      ),
    );
  }
}
