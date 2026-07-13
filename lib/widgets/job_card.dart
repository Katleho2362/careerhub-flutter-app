import 'package:flutter/material.dart';
import '../models/job.dart';
import 'job_status_badge.dart';

class JobCard extends StatefulWidget {
  final Job job;

  const JobCard({super.key, required this.job});

  @override
  State<JobCard> createState() => _JobCardState();
}

class _JobCardState extends State<JobCard> {
  // Only used for the hover lift effect on web/desktop.
  // No business logic here — purely a visual state flag.
  bool _isHovered = false;
  bool _isSaved = false; // visual-only bookmark toggle, like the filter chips

  @override
  Widget build(BuildContext context) {
    final job = widget.job;
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      cursor: SystemMouseCursors.click,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        curve: Curves.easeOut,
        margin: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        // Slight upward lift on hover — purely cosmetic transform.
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
            // Gives touch devices a proper ripple; harmless no-op tap target.
            onTap: () {},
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

                          // --- Action row: modern card footer ---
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
                                  isSaved: _isSaved,
                                  onTap: () =>
                                      setState(() => _isSaved = !_isSaved),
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

// Small circular outline button for the bookmark/save action.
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
        // Expanded + ellipsis is the actual fix: the text now takes
        // whatever space is left in the row instead of its natural
        // width, and truncates instead of overflowing when it's still
        // too long (e.g. in the 319px-wide grid cells).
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
