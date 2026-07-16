import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/application_status.dart';
import 'application_status_badge.dart';

class ApplicationCard extends StatelessWidget {
  const ApplicationCard({
    super.key,
    required this.jobTitle,
    required this.companyName,
    required this.dateApplied,
    required this.status,
    this.onTap,
  });

  final String jobTitle;
  final String companyName;
  final DateTime dateApplied;
  final ApplicationStatus status;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        onTap: onTap,
        title: Text(jobTitle),
        subtitle: Text('$companyName · ${DateFormat.yMMMd().format(dateApplied)}'),
        trailing: ApplicationStatusBadge(status: status),
      ),
    );
  }
}