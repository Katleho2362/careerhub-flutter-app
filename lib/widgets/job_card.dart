import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/job.dart';

class JobCard extends StatelessWidget {
  final Job job;

  const JobCard({super.key, required this.job});

  @override
  Widget build(BuildContext context) {
    // Status colours: amber = open (energetic, "act now"),
    // muted grey = closed (deliberately quiet, not alarming red).
    final statusColor = job.canApply
        ? const Color(0xFFF59E0B)
        : const Color(0xFF9CA3AF);
    final statusBg = job.canApply
        ? const Color(0xFFFEF3C7)
        : const Color(0xFFF3F4F6);
    final statusText = job.canApply
        ? const Color(0xFF92400E)
        : const Color(0xFF4B5563);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Signature element: a coloured accent rail that reads the
            // job's status before you even read a single word.
            Container(
              width: 5,
              color: job.canApply
                  ? const Color(0xFF4338CA)
                  : const Color(0xFFD1D5DB),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            job.title,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: statusBg,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            job.canApply ? 'Open' : 'Closed',
                            style: GoogleFonts.inter(
                              color: statusText,
                              fontWeight: FontWeight.w600,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),

                    _IconRow(
                      icon: Icons.business_rounded,
                      text: '${job.company} · ${job.location}',
                    ),
                    const SizedBox(height: 4),
                    _IconRow(
                      icon: Icons.payments_rounded,
                      text: job.displaySalary,
                      bold: true,
                    ),
                    const SizedBox(height: 4),
                    _IconRow(
                      icon: Icons.work_outline_rounded,
                      text: job.employmentType,
                    ),

                    // collection-if: only added to the tree when present.
                    if (job.closingDate != null) ...[
                      const SizedBox(height: 4),
                      _IconRow(
                        icon: Icons.event_rounded,
                        text:
                            'Closes ${job.closingDate!.day}/${job.closingDate!.month}/${job.closingDate!.year}',
                        muted: true,
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Small helper widget: icon + text row, reused for each detail line.
// Kept private to this file (the underscore) since it's only ever
// used inside JobCard.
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
    return Row(
      children: [
        Icon(icon, size: 15, color: const Color(0xFF6B7280)),
        const SizedBox(width: 6),
        Text(
          text,
          style: GoogleFonts.inter(
            fontSize: 13.5,
            fontWeight: bold ? FontWeight.w600 : FontWeight.w400,
            color: muted ? const Color(0xFF9CA3AF) : const Color(0xFF374151),
          ),
        ),
      ],
    );
  }
}
