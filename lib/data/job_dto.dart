import 'package:freezed_annotation/freezed_annotation.dart';

part 'job_dto.freezed.dart';
part 'job_dto.g.dart';

enum JobType { fullTime, partTime, contract, internship }

// Same guard-clause logic from Part 3, now used as the fromJson
// converter for the `type` field below.
JobType _jobTypeFromJson(dynamic value) => switch (value) {
  int index when index >= 0 && index < JobType.values.length =>
    JobType.values[index],
  String name => JobType.values.firstWhere(
    (t) => t.name.toLowerCase() == name.toLowerCase(),
    orElse: () => JobType.fullTime,
  ),
  _ => JobType.fullTime,
};

int _jobTypeToJson(JobType type) => JobType.values.indexOf(type);

@freezed
abstract class JobDto with _$JobDto {
  const factory JobDto({
    required String id,
    required String title,
    required String description,
    required String companyName,
    required String location,
    @JsonKey(fromJson: _jobTypeFromJson, toJson: _jobTypeToJson)
    required JobType type,
    double? salaryMin,
    double? salaryMax,
    required DateTime postedAt,
    required String salaryDisplay,
    required DateTime closingDate,
    required int applicationCount,
  }) = _JobDto;

  factory JobDto.fromJson(Map<String, dynamic> json) => _$JobDtoFromJson(json);
}
