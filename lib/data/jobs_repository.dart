import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'job_dto.dart';
import '../models/job.dart';

part 'jobs_repository.g.dart';

@riverpod
Dio dio(Ref ref) {
  // 10.0.2.2 is the Android emulator's alias for your machine's localhost.
  // Override at run time with:
  // flutter run --dart-define=API_BASE_URL=http://10.0.2.2:5234
  const baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://10.0.2.2:5234',
  );

  final dio = Dio(
    BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
    ),
  );

  dio.interceptors.add(
    LogInterceptor(requestHeader: false, requestBody: true, responseBody: true),
  );

  return dio;
}

@riverpod
JobsRepository jobsRepository(Ref ref) {
  final dio = ref.watch(dioProvider);
  return JobsRepository(dio);
}

/// No Riverpod imports here on purpose — only knows about Dio.
class JobsRepository {
  final Dio _dio;

  JobsRepository(this._dio);

  Future<List<Job>> getJobs() async {
    final response = await _dio.get('/api/v1/jobs');
    final data = response.data as Map<String, dynamic>;
    // PagedResponse<T> wraps items in "Data" (confirmed from your C# record)
    final items = data['data'] as List<dynamic>;

    return items
        .map((json) => JobDto.fromJson(json as Map<String, dynamic>))
        .map(Job.fromDto)
        .toList();
  }
}
