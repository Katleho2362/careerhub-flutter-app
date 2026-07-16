enum ApplicationStatus {
  pending,
  reviewed,
  accepted,
  rejected;

  String get displayLabel => switch (this) {
        ApplicationStatus.pending => 'Pending',
        ApplicationStatus.reviewed => 'Reviewed',
        ApplicationStatus.accepted => 'Accepted',
        ApplicationStatus.rejected => 'Rejected',
      };
}