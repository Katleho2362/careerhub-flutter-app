import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/job.dart';
import '../widgets/job_card.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  static final List<Job> _jobs = [
    Job(
      title: 'Flutter Developer',
      company: 'CareerHub',
      location: 'Johannesburg',
      salary: 'R30 000 – R45 000 per month',
      employmentType: 'Full-time',
      isOpen: true,
      closingDate: DateTime(2026, 8, 1),
      description: 'Build and maintain our Flutter app.',
    ),
    const Job(
      title: 'Backend Engineer',
      company: 'DataWorks',
      location: 'Cape Town',
      employmentType: 'Contract',
      isOpen: true,
      description: 'Work on our payments API.',
    ),
    Job.closed(
      title: 'UX Designer',
      company: 'PixelCraft',
      location: 'Pretoria',
      salary: 'R20 000 – R35 000 per month',
      employmentType: 'Full-time',
      description: 'Design flows for our mobile app.',
    ),
    Job.remote(
      title: 'DevOps Engineer',
      company: 'CloudNine',
      employmentType: 'Full-time',
      isOpen: true,
      description: 'Manage our CI/CD pipelines.',
    ),
  ];

  static const List<String> _filters = ['All', 'Remote', 'Full-time'];

  // Shared between ListView.builder and GridView.builder so neither
  // layout duplicates the itemBuilder logic. Both call this exact
  // same method — only the surrounding scroll widget differs.
  Widget _buildCard(BuildContext context, int index) {
    return JobCard(job: _jobs[index]);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('CareerHub'), centerTitle: false),
      body: Column(
        children: [
          // Filter chip row — stays outside the LayoutBuilder entirely,
          // per the assignment: it must remain pinned above BOTH layouts.
          // --- The filter chip row ---
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: _filters
                    .map(
                      (label) => Padding(
                        padding: const EdgeInsets.only(right: 10),
                        child: _FilterChip(
                          label: label,
                          selected: label == 'All',
                        ),
                      ),
                    )
                    .toList(),
              ),
            ),
          ),

          // LayoutBuilder wraps ONLY the scrollable content, as required.
          // It fires every time its available constraints change —
          // including on device rotation — and rebuilds using whichever
          // branch matches the current width.
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final isWide = constraints.maxWidth >= 600;

                if (isWide) {
                  // >= 600px: two-column grid.
                  return GridView.builder(
                    padding: const EdgeInsets.all(8),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          // From Q2: derived from a ~183px cell width and a
                          // ~166px worst-case card height at this breakpoint.
                          childAspectRatio: 1.1,
                          crossAxisSpacing: 8,
                          mainAxisSpacing: 8,
                        ),
                    itemCount: _jobs.length,
                    itemBuilder: _buildCard,
                  );
                } else {
                  // < 600px: single-column list (unchanged from Part 2).
                  return ListView.builder(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    itemCount: _jobs.length,
                    itemBuilder: _buildCard,
                  );
                }
              },
            ),
          ),
        ],
      ),
    );
  }
}

// A cleaner, more modern pill than the default ChoiceChip —
// generous padding so text never clips, clearer selected state.
class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;

  const _FilterChip({required this.label, required this.selected});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Material(
      color: selected ? colorScheme.primary : colorScheme.surface,
      borderRadius: BorderRadius.circular(24),
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: () {}, // visual only for now — filtering is Day 3
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: selected ? Colors.transparent : colorScheme.outlineVariant,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (selected) ...[
                Icon(
                  Icons.check_rounded,
                  size: 16,
                  color: colorScheme.onPrimary,
                ),
                const SizedBox(width: 6),
              ],
              Text(
                label,
                style: textTheme.bodyMedium?.copyWith(
                  color: selected
                      ? colorScheme.onPrimary
                      : colorScheme.onSurface,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
