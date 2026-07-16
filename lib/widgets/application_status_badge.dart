import 'package:flutter/material.dart';

import '../models/application_status.dart';

class ApplicationStatusBadge extends StatelessWidget {
  const ApplicationStatusBadge({super.key, required this.status});

  final ApplicationStatus status;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    final (bg, fg) = switch (status) {
      ApplicationStatus.pending => (scheme.secondaryContainer, scheme.onSecondaryContainer),
      ApplicationStatus.reviewed => (scheme.tertiaryContainer, scheme.onTertiaryContainer),
      ApplicationStatus.accepted => (scheme.primaryContainer, scheme.onPrimaryContainer),
      ApplicationStatus.rejected => (scheme.errorContainer, scheme.onErrorContainer),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(16)),
      child: Text(status.displayLabel, style: TextStyle(color: fg, fontSize: 12)),
    );
  }
}