enum JobType { fullTime, partTime, contract, internship }

JobType _parseJobType(dynamic value) {
  if (value is int) return JobType.values[value];
  if (value is String) {
    return JobType.values.firstWhere(
      (t) => t.name.toLowerCase() == value.toLowerCase(),
      orElse: () => JobType.fullTime,
    );
  }
  return JobType.fullTime;
}

class JobDto {
  final String id;
  final String title;
  final String description;
  final String companyName;
  final String location;
  final JobType type;
  final double? salaryMin;
  final double? salaryMax;
  final DateTime postedAt;
  final String salaryDisplay;
  final DateTime closingDate;
  final int applicationCount;

  JobDto({
    required this.id,
    required this.title,
    required this.description,
    required this.companyName,
    required this.location,
    required this.type,
    this.salaryMin,
    this.salaryMax,
    required this.postedAt,
    required this.salaryDisplay,
    required this.closingDate,
    required this.applicationCount,
  });

  factory JobDto.fromJson(Map<String, dynamic> json) {
    return JobDto(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      companyName: json['companyName'] as String,
      location: json['location'] as String,
      type: _parseJobType(json['type']),
      salaryMin: (json['salaryMin'] as num?)?.toDouble(),
      salaryMax: (json['salaryMax'] as num?)?.toDouble(),
      postedAt: DateTime.parse(json['postedAt'] as String),
      salaryDisplay: json['salaryDisplay'] as String,
      closingDate: DateTime.parse(json['closingDate'] as String),
      applicationCount: json['applicationCount'] as int,
    );
  }
}
