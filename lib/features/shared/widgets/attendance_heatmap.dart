import 'package:flutter/material.dart';
import '../../../core/constants/colors.dart';

class AttendanceHeatmap extends StatelessWidget {
  const AttendanceHeatmap({super.key});

  @override
  Widget build(BuildContext context) {
    // Generate mock data for last 30 days
    final List<bool?> attendanceData = List.generate(30, (index) {
      if (index % 7 == 0) return null; // Weekend/Holiday
      return index % 5 != 0; // Random absent days
    });

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: AppColors.premiumShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Attendance Heatmap',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              Text(
                'Last 30 Days',
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 11,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 10,
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
            ),
            itemCount: attendanceData.length,
            itemBuilder: (context, index) {
              final status = attendanceData[index];
              Color color;
              if (status == null) {
                color = AppColors.warmGrey;
              } else if (status) {
                color = AppColors.success.withOpacity(0.7);
              } else {
                color = AppColors.error.withOpacity(0.7);
              }

              return Container(
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(6),
                  boxShadow: status == true
                      ? [
                          BoxShadow(
                            color: AppColors.success.withOpacity(0.2),
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          ),
                        ]
                      : null,
                ),
              );
            },
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              _legendItem(AppColors.success.withOpacity(0.7), 'Present'),
              const SizedBox(width: 12),
              _legendItem(AppColors.error.withOpacity(0.7), 'Absent'),
              const SizedBox(width: 12),
              _legendItem(AppColors.warmGrey, 'Holliday'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _legendItem(Color color, String label) => Row(
    children: [
      Container(
        width: 10,
        height: 10,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(3),
        ),
      ),
      const SizedBox(width: 4),
      Text(
        label,
        style: const TextStyle(fontSize: 10, color: AppColors.textSecondary),
      ),
    ],
  );
}
