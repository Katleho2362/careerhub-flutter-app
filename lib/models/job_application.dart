import 'package:freezed_annotation/freezed_annotation.dart';

import '../data/application_dto.dart';
import 'application_status.dart';

part 'job_application.freezed.dart';

@freezed
abstract class JobApplication with _$JobApplication {
  const factory JobApplication({
    required String id,
    required String jobTitle,
    required String companyName,
    required DateTime dateApplied,
    required ApplicationStatus status,
  }) = _JobApplication;

  factory JobApplication.fromDto(ApplicationDto dto) => JobApplication(
        id: dto.id,
        jobTitle: dto.jobTitle,
        companyName: dto.companyName,
        dateApplied: DateTime.parse(dto.dateApplied),
        status: ApplicationStatus.values.firstWhere(
          (s) => s.name == dto.status,
          orElse: () => ApplicationStatus.pending,
        ),
      );
}