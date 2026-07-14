import '../data/job_dto.dart';

class Job {
  final String id; // CHANGED: Guid from the API, not a sequential int
  final String title;
  final String company;
  final String location;
  final String employmentType;
  final bool isOpen;
  final String description;
  final String? salary;
  final DateTime? closingDate;

  const Job({
    required this.id,
    required this.title,
    required this.company,
    required this.location,
    this.salary,
    required this.employmentType,
    required this.isOpen,
    this.closingDate,
    required this.description,
  });

  Job.closed({
    required this.id,
    required this.title,
    required this.company,
    required this.location,
    this.salary,
    required this.employmentType,
    required this.description,
  }) : isOpen = false,
       closingDate = null;

  Job.remote({
    required this.id,
    required this.title,
    required this.company,
    this.salary,
    required this.employmentType,
    required this.isOpen,
    this.closingDate,
    required this.description,
  }) : location = 'Remote';

  /// Translation layer: every field-name mismatch from README Q1 is
  /// resolved here, in exactly one place.
  factory Job.fromDto(JobDto dto) {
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

  static String _employmentTypeLabel(JobType type) {
    switch (type) {
      case JobType.fullTime:
        return 'Full-time';
      case JobType.partTime:
        return 'Part-time';
      case JobType.contract:
        return 'Contract';
      case JobType.internship:
        return 'Internship';
    }
  }

  bool get canApply => isOpen;
  String get displaySalary => salary ?? 'Market-related';

  @override
  String toString() {
    return 'Job(id: $id, title: $title, company: $company, location: $location, '
        'isOpen: $isOpen, salary: ${salary ?? "none"}, '
        'closingDate: ${closingDate?.toIso8601String() ?? "none"})';
  }
}
