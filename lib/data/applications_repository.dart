import 'package:dio/dio.dart';
import 'package:isar_community/isar.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../models/application_status.dart';
import '../models/job_application.dart';
import '../core/app_providers.dart';
import 'api_result.dart';
import 'application_dto.dart';
import 'job_application_isar.dart';

part 'applications_repository.g.dart';

class ApplicationsRepository {
  ApplicationsRepository(this._dio, this._isar);

  final Dio _dio;
  final Isar _isar;

  Future<List<JobApplication>> readCached() async {
    final rows = await _isar.jobApplicationIsars.where().findAll();
    return rows.map(_fromIsar).toList();
  }

  Future<ApiResult<List<JobApplication>>> fetchAndCache() async {
    try {
      final response = await _dio.get('/applications');
      final dtos = (response.data as List).map(
        (j) => ApplicationDto.fromJson(j as Map<String, dynamic>),
      );
      final applications = dtos.map(JobApplication.fromDto).toList();

      await _isar.writeTxn(() async {
        await _isar.jobApplicationIsars.clear();
        await _isar.jobApplicationIsars.putAll(
          applications.map(_toIsar).toList(),
        );
      });

      return Success(applications);
    } on DioException catch (e) {
      return Failure(
        e.message ?? 'Network error',
        statusCode: e.response?.statusCode,
      );
    } catch (e) {
      return Failure(e.toString());
    }
  }

  JobApplication _fromIsar(JobApplicationIsar r) => JobApplication(
    id: r.applicationId,
    jobTitle: r.jobTitle,
    companyName: r.companyName,
    dateApplied: r.dateApplied,
    status: ApplicationStatus.values.firstWhere(
      (s) => s.name == r.status,
      orElse: () => ApplicationStatus.pending,
    ),
  );

  JobApplicationIsar _toIsar(JobApplication a) => JobApplicationIsar()
    ..applicationId = a.id
    ..jobTitle = a.jobTitle
    ..companyName = a.companyName
    ..dateApplied = a.dateApplied
    ..status = a.status.name;
}

@riverpod
ApplicationsRepository applicationsRepository(Ref ref) {
  return ApplicationsRepository(
    ref.watch(dioProvider),
    ref.watch(isarProvider),
  );
}
