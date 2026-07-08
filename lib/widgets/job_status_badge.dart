import 'package:flutter/material.dart';

/// Displays a job's status as a small rounded pill — "Open" or "Closed".
///
/// Purely presentational: it has no knowledge of Job, JobCard, or any
/// business logic. It only needs to know whether the job is open, so
/// that's the only parameter it accepts — not the whole Job object.
class JobStatusBadge extends StatelessWidget {
  final bool isOpen;

  const JobStatusBadge({super.key, required this.isOpen});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    // Same theme roles as the Q3 colour audit: tertiaryContainer for
    // the "act now" open state, surfaceContainerHighest for the
    // muted/inactive closed state. No hardcoded colours.
    final backgroundColor = isOpen
        ? colorScheme.tertiaryContainer
        : colorScheme.surfaceContainerHighest;
    final textColor = isOpen
        ? colorScheme.onTertiaryContainer
        : colorScheme.onSurfaceVariant;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        isOpen ? 'Open' : 'Closed',
        style: textTheme.bodySmall?.copyWith(
          color: textColor,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
