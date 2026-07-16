import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../data/api_result.dart';
import '../data/applications_repository.dart';
import '../models/job_application.dart';

part 'applications_notifier.g.dart';

@riverpod
class ApplicationsNotifier extends _$ApplicationsNotifier {
  @override
  Future<List<JobApplication>> build() async {
    final repository = ref.watch(applicationsRepositoryProvider);

    final cached = await repository.readCached();
    if (cached.isNotEmpty) {
      state = AsyncData(cached);
    }

    final result = await repository.fetchAndCache();

    return switch (result) {
      Success(data: final data) => data,
      Failure() when cached.isNotEmpty => cached,
      Failure(message: final message) => throw Exception(message),
    };
  }
}