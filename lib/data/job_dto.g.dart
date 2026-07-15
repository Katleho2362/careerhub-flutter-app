// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'job_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_JobDto _$JobDtoFromJson(Map<String, dynamic> json) => _JobDto(
  id: json['id'] as String,
  title: json['title'] as String,
  description: json['description'] as String,
  companyName: json['companyName'] as String,
  location: json['location'] as String,
  type: _jobTypeFromJson(json['type']),
  salaryMin: (json['salaryMin'] as num?)?.toDouble(),
  salaryMax: (json['salaryMax'] as num?)?.toDouble(),
  postedAt: DateTime.parse(json['postedAt'] as String),
  salaryDisplay: json['salaryDisplay'] as String,
  closingDate: DateTime.parse(json['closingDate'] as String),
  applicationCount: (json['applicationCount'] as num).toInt(),
);

Map<String, dynamic> _$JobDtoToJson(_JobDto instance) => <String, dynamic>{
  'id': instance.id,
  'title': instance.title,
  'description': instance.description,
  'companyName': instance.companyName,
  'location': instance.location,
  'type': _jobTypeToJson(instance.type),
  'salaryMin': instance.salaryMin,
  'salaryMax': instance.salaryMax,
  'postedAt': instance.postedAt.toIso8601String(),
  'salaryDisplay': instance.salaryDisplay,
  'closingDate': instance.closingDate.toIso8601String(),
  'applicationCount': instance.applicationCount,
};
