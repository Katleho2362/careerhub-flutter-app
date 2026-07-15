// import 'package:dio/dio.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:riverpod_annotation/riverpod_annotation.dart';
// import 'job_dto.dart';
// import '../models/job.dart';

// part 'jobs_repository.g.dart';

// @riverpod
// Dio dio(Ref ref) {
//   // 10.0.2.2 is the Android emulator's alias for your machine's localhost.
//   // Override at run time with:
//   // flutter run --dart-define=API_BASE_URL=http://10.0.2.2:5234
//   const baseUrl = String.fromEnvironment(
//     'API_BASE_URL',
//     defaultValue: 'http://10.0.2.2:5234',
//   );

//   final dio = Dio(
//     BaseOptions(
//       baseUrl: baseUrl,
//       connectTimeout: const Duration(seconds: 10),
//       receiveTimeout: const Duration(seconds: 10),
//     ),
//   );

//   dio.interceptors.add(
//     LogInterceptor(requestHeader: false, requestBody: true, responseBody: true),
//   );

//   return dio;
// }

// @riverpod
// JobsRepository jobsRepository(Ref ref) {
//   final dio = ref.watch(dioProvider);
//   return JobsRepository(dio);
// }

// /// No Riverpod imports here on purpose — only knows about Dio.
// class JobsRepository {
//   final Dio _dio;

//   JobsRepository(this._dio);

//   Future<List<Job>> getJobs() async {
//     final response = await _dio.get('/api/v1/jobs');
//     final data = response.data as Map<String, dynamic>;

//     final (jobs: jobs, totalCount: _) = _parseJobsResponse(data);
//     return jobs;
//   }

//   ({List<Job> jobs, int totalCount}) _parseJobsResponse(
//     Map<String, dynamic> data,
//   ) {
//     final items = data['data'] as List<dynamic>;
//     final totalCount = data['totalCount'] as int? ?? items.length;
//     final jobs = items
//         .map((json) => JobDto.fromJson(json as Map<String, dynamic>))
//         .map(Job.fromDto)
//         .toList();
//     return (jobs: jobs, totalCount: totalCount);
//   }
// }

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'job_dto.dart';
import 'api_result.dart';
import '../models/job.dart';

part 'jobs_repository.g.dart';

@riverpod
Dio dio(Ref ref) {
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

class JobsRepository {
  final Dio _dio;

  JobsRepository(this._dio);

  Future<ApiResult<List<Job>>> getJobs() async {
    try {
      final response = await _dio.get('/api/v1/jobs');
      final data = response.data as Map<String, dynamic>;
      final (jobs: jobs, totalCount: _) = _parseJobsResponse(data);
      return Success(jobs);
    } on DioException catch (e) {
      return Failure(_dioErrorMessage(e), statusCode: e.response?.statusCode);
    } catch (e) {
      return Failure('An unexpected error occurred while loading jobs.');
    }
  }

  ({List<Job> jobs, int totalCount}) _parseJobsResponse(
    Map<String, dynamic> data,
  ) {
    final items = data['data'] as List<dynamic>;
    final totalCount = data['totalCount'] as int? ?? items.length;
    final jobs = items
        .map((json) => JobDto.fromJson(json as Map<String, dynamic>))
        .map(Job.fromDto)
        .toList();
    return (jobs: jobs, totalCount: totalCount);
  }

  String _dioErrorMessage(DioException e) => switch (e.type) {
    DioExceptionType.connectionTimeout ||
    DioExceptionType.sendTimeout ||
    DioExceptionType.receiveTimeout =>
      'The connection timed out. Check your network and try again.',
    DioExceptionType.connectionError =>
      'Could not connect to the server. Is the API running?',
    DioExceptionType.badResponse =>
      'The server responded with an error (${e.response?.statusCode}).',
    DioExceptionType.cancel => 'The request was cancelled.',
    _ => 'Something went wrong while loading jobs.',
  };
}
