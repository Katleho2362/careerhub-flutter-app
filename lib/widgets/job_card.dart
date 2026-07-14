import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/job.dart';
import '../providers/job_providers.dart';
import 'job_status_badge.dart';

class JobCard extends ConsumerStatefulWidget {
  final Job job;
  final VoidCallback? onTap;

  const JobCard({super.key, required this.job, this.onTap});

  @override
  ConsumerState<JobCard> createState() => _JobCardState();
}

class _JobCardState extends ConsumerState<JobCard> {
  // Only used for the hover lift effect on web/desktop.
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final job = widget.job;
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    // watch: this card must rebuild if its saved status changes from
    // anywhere — including being unsaved from the Saved tab itself.
    final savedIds = ref.watch(savedJobIdsProvider);
    final isSaved = savedIds.contains(job.id);

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      cursor: SystemMouseCursors.click,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        curve: Curves.easeOut,
        margin: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        transform: Matrix4.translationValues(0, _isHovered ? -2 : 0, 0),
        decoration: BoxDecoration(
          color: colorScheme.surface,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: colorScheme.shadow.withOpacity(_isHovered ? 0.12 : 0.05),
              blurRadius: _isHovered ? 20 : 12,
              offset: Offset(0, _isHovered ? 8 : 4),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: widget.onTap,
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    width: 5,
                    color: job.canApply
                        ? colorScheme.primary
                        : colorScheme.outlineVariant,
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  job.title,
                                  overflow: TextOverflow.ellipsis,
                                  maxLines: 1,
                                  style: textTheme.titleMedium,
                                ),
                              ),
                              JobStatusBadge(isOpen: job.canApply),
                            ],
                          ),
                          const SizedBox(height: 10),

                          _IconRow(
                            icon: Icons.business_rounded,
                            text: '${job.company} · ${job.location}',
                          ),
                          const SizedBox(height: 5),
                          _IconRow(
                            icon: Icons.payments_rounded,
                            text: job.displaySalary,
                            bold: true,
                          ),
                          const SizedBox(height: 5),
                          _IconRow(
                            icon: Icons.work_outline_rounded,
                            text: job.employmentType,
                          ),

                          if (job.closingDate != null) ...[
                            const SizedBox(height: 5),
                            _IconRow(
                              icon: Icons.event_rounded,
                              text:
                                  'Closes ${job.closingDate!.day}/${job.closingDate!.month}/${job.closingDate!.year}',
                              muted: true,
                            ),
                          ],

                          const SizedBox(height: 14),
                          Divider(
                            height: 1,
                            color: colorScheme.outlineVariant.withOpacity(0.5),
                          ),
                          const SizedBox(height: 12),

                          Row(
                            children: [
                              if (job.canApply) ...[
                                Expanded(
                                  child: FilledButton(
                                    onPressed: () {},
                                    style: FilledButton.styleFrom(
                                      backgroundColor: colorScheme.primary,
                                      foregroundColor: colorScheme.onPrimary,
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 10,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                    ),
                                    child: const Text('Apply Now'),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                _SaveIconButton(
                                  isSaved: isSaved,
                                  onTap: () {
                                    // read: one-shot action inside a
                                    // callback — see Assignment 1.3, Q1.
                                    final current = ref.read(
                                      savedJobIdsProvider,
                                    );
                                    final updated = Set<String>.from(current);
                                    if (isSaved) {
                                      updated.remove(job.id);
                                    } else {
                                      updated.add(job.id);
                                    }
                                    ref
                                            .read(savedJobIdsProvider.notifier)
                                            .state =
                                        updated;
                                  },
                                ),
                              ] else
                                Expanded(
                                  child: Text(
                                    'Applications closed',
                                    overflow: TextOverflow.ellipsis,
                                    maxLines: 1,
                                    style: textTheme.bodySmall?.copyWith(
                                      color: colorScheme.onSurfaceVariant,
                                      fontStyle: FontStyle.italic,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SaveIconButton extends StatelessWidget {
  final bool isSaved;
  final VoidCallback onTap;

  const _SaveIconButton({required this.isSaved, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return OutlinedButton(
      onPressed: onTap,
      style: OutlinedButton.styleFrom(
        shape: const CircleBorder(),
        padding: const EdgeInsets.all(10),
        side: BorderSide(color: colorScheme.outlineVariant),
        foregroundColor: colorScheme.primary,
      ),
      child: Icon(
        isSaved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
        size: 18,
      ),
    );
  }
}

class _IconRow extends StatelessWidget {
  final IconData icon;
  final String text;
  final bool bold;
  final bool muted;

  const _IconRow({
    required this.icon,
    required this.text,
    this.bold = false,
    this.muted = false,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final baseStyle = bold ? textTheme.bodyMedium : textTheme.bodySmall;

    return Row(
      children: [
        Icon(icon, size: 15, color: colorScheme.onSurfaceVariant),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            text,
            overflow: TextOverflow.ellipsis,
            maxLines: 1,
            style: baseStyle?.copyWith(
              fontWeight: bold ? FontWeight.w600 : FontWeight.w400,
              color: muted
                  ? colorScheme.onSurfaceVariant
                  : colorScheme.onSurface,
            ),
          ),
        ),
      ],
    );
  }
}
