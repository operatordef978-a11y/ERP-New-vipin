import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/colors.dart';

enum LeaveStatus { pending, approved, rejected }

class LeaveStatusBadge extends StatelessWidget {
  final LeaveStatus status;

  const LeaveStatusBadge({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    Color bgColor;
    Color textColor;
    String text;

    switch (status) {
      case LeaveStatus.pending:
        bgColor = const Color(0xFFFFF7E6);
        textColor = AppColors.amberGold;
        text = 'PENDING';
        break;
      case LeaveStatus.approved:
        bgColor = const Color(0xFFEFFFFA);
        textColor = AppColors.success;
        text = 'APPROVED';
        break;
      case LeaveStatus.rejected:
        bgColor = const Color(0xFFFFEAEA);
        textColor = AppColors.error;
        text = 'REJECTED';
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        text,
        style: GoogleFonts.inter(
          fontSize: 10,
          fontWeight: FontWeight.w800,
          color: textColor,
        ),
      ),
    );
  }
}
