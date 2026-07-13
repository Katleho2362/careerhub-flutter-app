import 'lib/models/job.dart';

void main() {
  final job1 = Job(
    id: 1,
    title: 'Flutter Developer',
    company: 'CareerHub',
    location: 'Johannesburg',
    salary: 'R30 000 – R45 000 per month',
    employmentType: 'Full-time',
    isOpen: true,
    closingDate: DateTime(2026, 8, 1),
    description: 'Build and maintain our Flutter app.',
  );

  final job2 = Job(
    id: 2,
    title: 'Backend Engineer',
    company: 'DataWorks',
    location: 'Cape Town',
    employmentType: 'Contract',
    isOpen: true,
    description: 'Work on our payments API.',
  );

  final job3 = Job.closed(
    id: 3,
    title: 'UX Designer',
    company: 'PixelCraft',
    location: 'Pretoria',
    employmentType: 'Full-time',
    description: 'Design flows for our mobile app.',
  );

  final job4 = Job.remote(
    id: 4,
    title: 'DevOps Engineer',
    company: 'CloudNine',
    employmentType: 'Full-time',
    isOpen: true,
    description: 'Manage our CI/CD pipelines.',
  );

  for (final job in [job1, job2, job3, job4]) {
    print(job);
    print('  canApply: ${job.canApply}');
    print('  displaySalary: ${job.displaySalary}');
    print('---');
  }
}
