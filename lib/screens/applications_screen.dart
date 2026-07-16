import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/applications_notifier.dart';
import '../providers/filtered_applications_provider.dart';
import '../widgets/application_card.dart';
import '../widgets/filter_chips_row.dart';
import '../widgets/offline_banner.dart';

class ApplicationsScreen extends ConsumerWidget {
  const ApplicationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filtered = ref.watch(filteredApplicationsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Applications')),
      body: Column(
        children: [
          const OfflineBanner(),
          const FilterChipsRow(),
          Expanded(
            child: filtered.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, _) => Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('Could not load applications: $err'),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: () => ref.invalidate(applicationsProvider),
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
              data: (apps) {
                if (apps.isEmpty) {
                  return const Center(child: Text('No applications match this filter'));
                }
                return LayoutBuilder(
                  builder: (context, constraints) {
                    if (constraints.maxWidth >= 600) {
                      return GridView.builder(
                        padding: const EdgeInsets.all(12),
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          mainAxisExtent: 96,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                        ),
                        itemCount: apps.length,
                        itemBuilder: (context, i) => ApplicationCard(
                          jobTitle: apps[i].jobTitle,
                          companyName: apps[i].companyName,
                          dateApplied: apps[i].dateApplied,
                          status: apps[i].status,
                        ),
                      );
                    }
                    return ListView.builder(
                      padding: const EdgeInsets.all(12),
                      itemCount: apps.length,
                      itemBuilder: (context, i) => ApplicationCard(
                        jobTitle: apps[i].jobTitle,
                        companyName: apps[i].companyName,
                        dateApplied: apps[i].dateApplied,
                        status: apps[i].status,
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}