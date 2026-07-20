import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../core/app_providers.dart'; // <-- changed

part 'filter_notifier.g.dart';

@riverpod
class FilterNotifier extends _$FilterNotifier {
  @override
  String build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    return prefs.getString('selected_filter') ?? 'All';
  }

  void select(String value) {
    final prefs = ref.read(sharedPreferencesProvider);
    prefs.setString('selected_filter', value);
    state = value;
  }
}
