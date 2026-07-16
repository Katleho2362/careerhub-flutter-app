import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/application_status.dart';
import '../providers/applications_filter_notifier.dart';



class FilterChipsRow extends ConsumerWidget {
  const FilterChipsRow({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(applicationsFilterProvider);

    return SizedBox(
      height: 48,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        children: [
          ChoiceChip(
            label: const Text('All'),
            selected: selected == null,
            onSelected: (_) => ref.read(applicationsFilterProvider.notifier).select(null),
          ),
          const SizedBox(width: 8),
          for (final status in ApplicationStatus.values) ...[
            ChoiceChip(
              label: Text(status.displayLabel),
              selected: selected == status,
              onSelected: (_) => ref.read(applicationsFilterProvider.notifier).select(status),
            ),
            const SizedBox(width: 8),
          ],
        ],
      ),
    );
  }
}