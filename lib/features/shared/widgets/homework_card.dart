import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/colors.dart';

class HomeworkCard extends StatelessWidget {
  final String title;
  final String dueDate;
  final String status; // 'PENDING', 'SUBMITTED'
  final Color statusColor;

  const HomeworkCard({
    super.key,
    required this.title,
    required this.dueDate,
    required this.status,
    this.statusColor = const Color(0xFFFFEAEA), // Default light red for pending
  });

  @override
  Widget build(BuildContext context) {
    final isPending = status.toUpperCase() == 'PENDING';
    final tagBg = isPending ? const Color(0xFFFFEAEA) : const Color(0xFFE8F5E9);
    final tagText = isPending
        ? const Color(0xFFE57373)
        : const Color(0xFF43A047);

    return Container(
      margin: const EdgeInsets.only(bottom: 12, left: 16, right: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.warmWhite,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.warmGrey, width: 0.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: GoogleFonts.poppins(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Due: $dueDate',
                style: GoogleFonts.inter(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: tagBg,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              status,
              style: GoogleFonts.inter(
                fontSize: 10,
                fontWeight: FontWeight.w800,
                color: tagText,
                letterSpacing: 0.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
