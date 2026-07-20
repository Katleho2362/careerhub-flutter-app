import 'package:isar_community/isar.dart';

part 'job_cache.g.dart';

/// This class is the Isar representation of a job. It is not the domain
/// model (Job) and it is not the DTO (JobDto) — it exists purely so
/// Isar can store and reconstruct a Job on-device, without a network call.
///
/// All fields are `late`, not `final`, because Isar's generated code
/// builds a blank instance first and assigns each field afterward as it
/// decodes bytes — this is incompatible with Job's const-factory,
/// all-fields-final Freezed structure, which is exactly why this needs
/// to be a third class rather than annotating Job or JobDto directly.
@collection
class JobCache {
  Id id = Isar.autoIncrement;

  late String jobId; // Job.id — kept separate from Isar's own `id`
  late String title;
  late String company;
  late String location;
  late String employmentType; // already a plain String on Job, not an enum
  late bool isOpen;
  late String description;

  String? salary;
  DateTime? closingDate;
}
