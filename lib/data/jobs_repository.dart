import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isar_community/isar.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'job_dto.dart';
import 'job_cache.dart';
import 'api_result.dart';
import '../models/job.dart';
import '../core/app_providers.dart';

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
  final isar = ref.watch(isarProvider); // <-- new: repository now needs Isar
  return JobsRepository(dio, isar: isar);
}

class JobsRepository {
  final Dio _dio;
  final Isar _isar;

  // Isar is now a required named constructor parameter.
  const JobsRepository(this._dio, {required Isar isar}) : _isar = isar;

  Future<ApiResult<List<Job>>> getJobs() async {
    try {
      final response = await _dio.get('/api/v1/jobs');
      final data = response.data as Map<String, dynamic>;
      final (jobs: jobs, totalCount: _) = _parseJobsResponse(data);

      // Cache-refresh step: wipe stale rows, write the fresh list.
      // This happens on every successful network response, so the
      // cache always reflects the most recent thing we actually saw.
      await _isar.writeTxn(() async {
        await _isar.jobCaches.clear();
        await _isar.jobCaches.putAll(jobs.map(_jobToCache).toList());
      });

      return Success(jobs);
    } on DioException catch (e) {
      return Failure(_dioErrorMessage(e), statusCode: e.response?.statusCode);
    } catch (e) {
      return Failure('An unexpected error occurred while loading jobs.');
    }
  }

  /// Reads every cached row from Isar and reconstructs Job objects.
  /// No network call is made here — this is the offline path.
  Future<List<Job>> getCachedJobs() async {
    final cachedRows = await _isar.jobCaches.where().findAll();
    return cachedRows.map(_cacheToJob).toList();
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

  // Private conversion: Job -> JobCache (for writing to Isar).
  JobCache _jobToCache(Job job) {
    return JobCache()
      ..jobId = job.id
      ..title = job.title
      ..company = job.company
      ..location = job.location
      ..employmentType = job.employmentType
      ..isOpen = job.isOpen
      ..description = job.description
      ..salary = job.salary
      ..closingDate = job.closingDate;
  }

  // Private conversion: JobCache -> Job (for reading from Isar).
  Job _cacheToJob(JobCache cache) {
    return Job(
      id: cache.jobId,
      title: cache.title,
      company: cache.company,
      location: cache.location,
      employmentType: cache.employmentType,
      isOpen: cache.isOpen,
      description: cache.description,
      salary: cache.salary,
      closingDate: cache.closingDate,
    );
  }
}
