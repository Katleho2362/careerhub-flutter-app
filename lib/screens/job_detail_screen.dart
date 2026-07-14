// import 'package:flutter/material.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import '../providers/job_providers.dart';

// class JobDetailScreen extends ConsumerWidget {
//   final String jobId;

//   const JobDetailScreen({super.key, required this.jobId});

//   @override
//   Widget build(BuildContext context, WidgetRef ref) {
//     // Look at the complete job list, ignoring whatever filter is currently active." This is a deliberate choice — see below
//     final jobsAsync = ref.watch(jobsProvider);
//     final colorScheme = Theme.of(context).colorScheme;
//     final textTheme = Theme.of(context).textTheme;

//     return Scaffold(
//       appBar: AppBar(title: const Text('Job Details')),
//       body: jobsAsync.when(
//         loading: () => const Center(child: CircularProgressIndicator()),

//         error: (error, stackTrace) => Center(
//           child: Padding(
//             padding: const EdgeInsets.all(24),
//             child: Column(
//               mainAxisSize: MainAxisSize.min,
//               children: [
//                 Icon(
//                   Icons.error_outline_rounded,
//                   size: 48,
//                   color: colorScheme.error,
//                 ),
//                 const SizedBox(height: 12),
//                 Text(
//                   'Couldn\'t load this job.',
//                   textAlign: TextAlign.center,
//                   style: TextStyle(color: colorScheme.onSurface),
//                 ),
//                 const SizedBox(height: 16),
//                 FilledButton(
//                   onPressed: () => ref.invalidate(jobsProvider),
//                   child: const Text('Retry'),
//                 ),
//               ],
//             ),
//           ),
//         ),
//         // Search the full list for the one job whose ID matches. If nothing matches (bad link, deleted job, etc.),
//         // show a polite message instead of crashing the app
//         data: (jobs) {
//           final matches = jobs.where((job) => job.id == jobId);

//           if (matches.isEmpty) {
//             return Center(
//               child: Text(
//                 'This job could not be found.',
//                 style: TextStyle(color: colorScheme.onSurface),
//               ),
//             );
//           }

//           final job = matches.first;

//           return SingleChildScrollView(
//             padding: const EdgeInsets.all(20),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 // Print out every important detail about this one job — salary, type, whether it's open,
//                 // and its closing date if it has one
//                 Text(
//                   job.title,
//                   style: textTheme.titleLarge?.copyWith(
//                     color: colorScheme.onSurface,
//                   ),
//                 ),
//                 const SizedBox(height: 6),
//                 Text(
//                   '${job.company} · ${job.location}',
//                   style: textTheme.bodyLarge?.copyWith(
//                     color: colorScheme.onSurfaceVariant,
//                   ),
//                 ),
//                 const SizedBox(height: 16),

//                 _DetailRow(
//                   icon: Icons.payments_rounded,
//                   label: job.displaySalary,
//                 ),
//                 _DetailRow(
//                   icon: Icons.work_outline_rounded,
//                   label: job.employmentType,
//                 ),
//                 _DetailRow(
//                   icon: job.canApply
//                       ? Icons.check_circle_outline
//                       : Icons.cancel_outlined,
//                   label: job.canApply
//                       ? 'Open for applications'
//                       : 'Applications closed',
//                 ),
//                 if (job.closingDate != null)
//                   _DetailRow(
//                     icon: Icons.event_rounded,
//                     label:
//                         'Closes ${job.closingDate!.day}/${job.closingDate!.month}/${job.closingDate!.year}',
//                   ),

//                 const SizedBox(height: 20),
//                 Text(
//                   'Description',
//                   style: textTheme.titleMedium?.copyWith(
//                     color: colorScheme.onSurface,
//                   ),
//                 ),
//                 const SizedBox(height: 8),
//                 Text(
//                   job.description,
//                   style: textTheme.bodyMedium?.copyWith(
//                     color: colorScheme.onSurface,
//                   ),
//                 ),

//                 const SizedBox(height: 24),
//                 if (job.canApply)
//                   SizedBox(
//                     width: double.infinity,
//                     child: FilledButton(
//                       onPressed: () {},
//                       child: const Text('Apply Now'),
//                     ),
//                   ),
//               ],
//             ),
//           );
//         },
//       ),
//     );
//   }
// }

// class _DetailRow extends StatelessWidget {
//   final IconData icon;
//   final String label;

//   const _DetailRow({required this.icon, required this.label});

//   @override
//   Widget build(BuildContext context) {
//     final colorScheme = Theme.of(context).colorScheme;

//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 4),
//       child: Row(
//         children: [
//           Icon(icon, size: 18, color: colorScheme.onSurfaceVariant),
//           const SizedBox(width: 8),
//           Expanded(
//             child: Text(
//               label,
//               overflow: TextOverflow.ellipsis,
//               style: TextStyle(color: colorScheme.onSurface),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/jobs_notifier.dart';

class JobDetailScreen extends ConsumerWidget {
  final String jobId;

  const JobDetailScreen({super.key, required this.jobId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Look at the complete job list, ignoring whatever filter is currently active." This is a deliberate choice — see below
    final jobsAsync = ref.watch(jobsNotifierProvider);
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Job Details')),
      body: jobsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),

        error: (error, stackTrace) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.error_outline_rounded,
                  size: 48,
                  color: colorScheme.error,
                ),
                const SizedBox(height: 12),
                Text(
                  'Couldn\'t load this job.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: colorScheme.onSurface),
                ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: () => ref.invalidate(jobsNotifierProvider),
                  child: const Text('Retry'),
                ),
              ],
            ),
          ),
        ),
        // Search the full list for the one job whose ID matches. If nothing matches (bad link, deleted job, etc.),
        // show a polite message instead of crashing the app
        data: (jobs) {
          final matches = jobs.where((job) => job.id == jobId);

          if (matches.isEmpty) {
            return Center(
              child: Text(
                'This job could not be found.',
                style: TextStyle(color: colorScheme.onSurface),
              ),
            );
          }

          final job = matches.first;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Print out every important detail about this one job — salary, type, whether it's open,
                // and its closing date if it has one
                Text(
                  job.title,
                  style: textTheme.titleLarge?.copyWith(
                    color: colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '${job.company} · ${job.location}',
                  style: textTheme.bodyLarge?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 16),

                _DetailRow(
                  icon: Icons.payments_rounded,
                  label: job.displaySalary,
                ),
                _DetailRow(
                  icon: Icons.work_outline_rounded,
                  label: job.employmentType,
                ),
                _DetailRow(
                  icon: job.canApply
                      ? Icons.check_circle_outline
                      : Icons.cancel_outlined,
                  label: job.canApply
                      ? 'Open for applications'
                      : 'Applications closed',
                ),
                if (job.closingDate != null)
                  _DetailRow(
                    icon: Icons.event_rounded,
                    label:
                        'Closes ${job.closingDate!.day}/${job.closingDate!.month}/${job.closingDate!.year}',
                  ),

                const SizedBox(height: 20),
                Text(
                  'Description',
                  style: textTheme.titleMedium?.copyWith(
                    color: colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  job.description,
                  style: textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSurface,
                  ),
                ),

                const SizedBox(height: 24),
                if (job.canApply)
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: () {},
                      child: const Text('Apply Now'),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final IconData icon;
  final String label;

  const _DetailRow({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, size: 18, color: colorScheme.onSurfaceVariant),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              label,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: colorScheme.onSurface),
            ),
          ),
        ],
      ),
    );
  }
}
