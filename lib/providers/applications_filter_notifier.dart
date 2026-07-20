import 'package:collection/collection.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../models/application_status.dart';
import '../core/app_providers.dart';

part 'applications_filter_notifier.g.dart';

const _filterKey = 'applications_filter';

@riverpod
class ApplicationsFilterNotifier extends _$ApplicationsFilterNotifier {
  @override
  ApplicationStatus? build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    final saved = prefs.getString(_filterKey);
    if (saved == null) return null;
    return ApplicationStatus.values.firstWhereOrNull((s) => s.name == saved);
  }

  void select(ApplicationStatus? status) {
    final prefs = ref.read(sharedPreferencesProvider);
    if (status == null) {
      prefs.remove(_filterKey);
    } else {
      prefs.setString(_filterKey, status.name);
    }
    state = status;
  }
}
