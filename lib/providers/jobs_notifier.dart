import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../data/api_result.dart';
import '../data/jobs_repository.dart';
import '../models/job.dart';

part 'jobs_notifier.g.dart';

@riverpod
class JobsNotifier extends _$JobsNotifier {
  @override
  Future<List<Job>> build() async {
    final repository = ref.read(jobsRepositoryProvider);

    // Step 1 — cache first. If we have anything cached, show it
    // immediately: this is what makes cold-boot-offline feel instant
    // instead of showing a spinner the user has to wait through.
    final cachedJobs = await repository.getCachedJobs();
    if (cachedJobs.isNotEmpty) {
      state = AsyncData(cachedJobs);
    }

    // Step 2 — network, always attempted regardless of cache result.
    final result = await repository.getJobs();

    // Step 3 — resolve to whatever build() ultimately returns.
    return switch (result) {
      Success(:final data) => data,
      Failure(:final message) =>
        cachedJobs.isNotEmpty ? cachedJobs : throw Exception(message),
    };
  }

  Future<void> refresh() async {
    ref.invalidateSelf();
    await future;
  }
}
