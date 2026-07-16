import 'package:isar_community/isar.dart';

part 'job_application_isar.g.dart';

@collection
class JobApplicationIsar {
  Id id = Isar.autoIncrement;

  late String applicationId;
  late String jobTitle;
  late String companyName;
  late DateTime dateApplied;
  late String status; // stored as a string, per spec
}