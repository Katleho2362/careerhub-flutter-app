import 'package:freezed_annotation/freezed_annotation.dart';
import '../data/job_dto.dart';

part 'job.freezed.dart';

@freezed
abstract class Job with _$Job {
  const Job._();

  const factory Job({
    required String id,
    required String title,
    required String company,
    required String location,
    required String employmentType,
    required bool isOpen,
    required String description,
    String? salary,
    DateTime? closingDate,
  }) = _Job;

  /// Translation layer: every field-name mismatch from README Q1 is
  /// resolved here, in exactly one place.
  static Job fromDto(JobDto dto) {
    return Job(
      id: dto.id,
      title: dto.title,
      company: dto.companyName, // API: companyName -> company
      location: dto.location,
      salary: dto.salaryDisplay, // API: salaryDisplay -> salary
      employmentType: _employmentTypeLabel(dto.type),
      isOpen: dto.closingDate.isAfter(
        DateTime.now(),
      ), // derived, not sent by API
      closingDate: dto.closingDate,
      description: dto.description,
    );
  }

  static String _employmentTypeLabel(JobType type) => switch (type) {
    JobType.fullTime => 'Full-time',
    JobType.partTime => 'Part-time',
    JobType.contract => 'Contract',
    JobType.internship => 'Internship',
  };

  static Job closed({
    required String id,
    required String title,
    required String company,
    required String location,
    String? salary,
    required String employmentType,
    required String description,
  }) => Job(
    id: id,
    title: title,
    company: company,
    location: location,
    salary: salary,
    employmentType: employmentType,
    isOpen: false,
    closingDate: null,
    description: description,
  );

  static Job remote({
    required String id,
    required String title,
    required String company,
    String? salary,
    required String employmentType,
    required bool isOpen,
    DateTime? closingDate,
    required String description,
  }) => Job(
    id: id,
    title: title,
    company: company,
    location: 'Remote',
    salary: salary,
    employmentType: employmentType,
    isOpen: isOpen,
    closingDate: closingDate,
    description: description,
  );

  bool get canApply => isOpen;
  String get displaySalary => salary ?? 'Market-related';
}
