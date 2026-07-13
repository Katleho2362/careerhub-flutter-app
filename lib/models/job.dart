class Job {
  final int id; // ADD THIS
  final String title;
  final String company;
  final String location;
  final String employmentType;
  final bool isOpen;
  final String description;
  final String? salary;
  final DateTime? closingDate;

  const Job({
    required this.id, // ADD THIS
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
    required this.id, // ADD THIS
    required this.title,
    required this.company,
    required this.location,
    this.salary,
    required this.employmentType,
    required this.description,
  }) : isOpen = false,
       closingDate = null;

  Job.remote({
    required this.id, // ADD THIS
    required this.title,
    required this.company,
    this.salary,
    required this.employmentType,
    required this.isOpen,
    this.closingDate,
    required this.description,
  }) : location = 'Remote';

  bool get canApply => isOpen;
  String get displaySalary => salary ?? 'Market-related';

  @override
  String toString() {
    return 'Job(id: $id, title: $title, company: $company, location: $location, '
        'isOpen: $isOpen, salary: ${salary ?? "none"}, '
        'closingDate: ${closingDate?.toIso8601String() ?? "none"})';
  }
}
