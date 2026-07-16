// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'application_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ApplicationDto _$ApplicationDtoFromJson(Map<String, dynamic> json) =>
    _ApplicationDto(
      id: json['id'] as String,
      jobTitle: json['jobTitle'] as String,
      companyName: json['companyName'] as String,
      dateApplied: json['dateApplied'] as String,
      status: json['status'] as String,
    );

Map<String, dynamic> _$ApplicationDtoToJson(_ApplicationDto instance) =>
    <String, dynamic>{
      'id': instance.id,
      'jobTitle': instance.jobTitle,
      'companyName': instance.companyName,
      'dateApplied': instance.dateApplied,
      'status': instance.status,
    };
