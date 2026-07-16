import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../models/job_application.dart';
import 'applications_filter_notifier.dart';
import 'applications_notifier.dart';

part 'filtered_applications_provider.g.dart';

@riverpod
AsyncValue<List<JobApplication>> filteredApplications(Ref ref) {
  final applicationsAsync = ref.watch(applicationsProvider);
final filter = ref.watch(applicationsFilterProvider);
  return applicationsAsync.whenData((apps) {
    if (filter == null) return apps;
    return apps.where((a) => a.status == filter).toList();
  });
}