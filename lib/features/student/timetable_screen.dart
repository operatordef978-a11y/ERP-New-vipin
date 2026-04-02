import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/colors.dart';
import '../shared/widgets/app_top_bar.dart';
import '../shared/widgets/widgets.dart'; // Depending on what's available

class TimetableScreen extends StatelessWidget {
  const TimetableScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColors.warmWhite,
        body: Column(
          children: [
            AppTopBar(
              title: 'Timetable',
              showBack: true,
              onBack: () => context.pop(),
              showNotification: false,
            ),
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 24,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildDaySelector(),
                    const SizedBox(height: 24),
                    const SectionHeader(title: 'Monday\'s Schedule'),
                    const SizedBox(height: 16),
                    _buildTimeSlot(
                      time: '08:30 AM',
                      endTime: '09:15 AM',
                      subject: 'Mathematics',
                      teacher: 'Mr. Sharma',
                      room: 'Room 201',
                      color: AppColors.amberGold,
                    ),
                    _buildTimeSlot(
                      time: '09:15 AM',
                      endTime: '10:00 AM',
                      subject: 'Physics',
                      teacher: 'Mrs. Gupta',
                      room: 'Lab 2',
                      color: const Color(0xFF90CAF9),
                    ),
                    _buildBreakSlot(),
                    _buildTimeSlot(
                      time: '10:30 AM',
                      endTime: '11:15 AM',
                      subject: 'Chemistry',
                      teacher: 'Dr. Khanna',
                      room: 'Lab 1',
                      color: const Color(0xFF81C784),
                    ),
                    _buildTimeSlot(
                      time: '11:15 AM',
                      endTime: '12:00 PM',
                      subject: 'English Lit.',
                      teacher: 'Ms. Davis',
                      room: 'Room 105',
                      color: const Color(0xFFE57373),
                    ),
                    const SizedBox(height: 100),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDaySelector() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      child: Row(
        children: [
          _dayBubble('Mon', '12', true),
          _dayBubble('Tue', '13', false),
          _dayBubble('Wed', '14', false),
          _dayBubble('Thu', '15', false),
          _dayBubble('Fri', '16', false),
          _dayBubble('Sat', '17', false),
        ],
      ),
    );
  }

  Widget _dayBubble(String day, String date, bool isSelected) {
    return Container(
      margin: const EdgeInsets.only(right: 12),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: BoxDecoration(
        color: isSelected ? AppColors.primaryDark : Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: !isSelected
            ? [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ]
            : null,
      ),
      child: Column(
        children: [
          Text(
            day,
            style: GoogleFonts.inter(
              color: isSelected ? AppColors.amberGold : AppColors.textSecondary,
              fontWeight: FontWeight.w600,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            date,
            style: GoogleFonts.poppins(
              color: isSelected ? Colors.white : AppColors.textPrimary,
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTimeSlot({
    required String time,
    required String endTime,
    required String subject,
    required String teacher,
    required String room,
    required Color color,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 80,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  time,
                  style: GoogleFonts.poppins(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                    color: AppColors.textPrimary,
                  ),
                ),
                Text(
                  endTime,
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Container(
            width: 4,
            height: 60,
            margin: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  subject,
                  style: GoogleFonts.poppins(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      teacher,
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    Row(
                      children: [
                        const Icon(
                          Icons.location_on_outlined,
                          size: 14,
                          color: AppColors.textSecondary,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          room,
                          style: GoogleFonts.inter(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBreakSlot() {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      child: Row(
        children: [
          Expanded(child: Divider(color: AppColors.warmGrey, thickness: 2)),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              '10:00 AM - Break',
              style: GoogleFonts.inter(
                color: AppColors.textSecondary,
                fontWeight: FontWeight.w600,
                fontSize: 12,
              ),
            ),
          ),
          Expanded(child: Divider(color: AppColors.warmGrey, thickness: 2)),
        ],
      ),
    );
  }
}
