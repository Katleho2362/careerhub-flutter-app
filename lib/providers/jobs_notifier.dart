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
    final result = await repository.getJobs();

    return switch (result) {
      // hand the job list to the screen.
      Success(:final data) => data,
      // turn the friendly error message into something the screen can show the user.
      Failure(:final message) => throw Exception(message),
    };
  }

  /// Invalidates this provider's cached state and waits for the
  /// rebuild (a fresh build()) to complete before returning.
  Future<void> refresh() async {
    ref.invalidateSelf();
    await future;
  }
}
