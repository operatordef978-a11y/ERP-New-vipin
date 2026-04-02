import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/colors.dart';
import '../../../data/providers/dashboard_data_provider.dart';

class AdminMockDataSheet extends ConsumerStatefulWidget {
  const AdminMockDataSheet({super.key});

  @override
  ConsumerState<AdminMockDataSheet> createState() => _AdminMockDataSheetState();
}

class _AdminMockDataSheetState extends ConsumerState<AdminMockDataSheet> {
  final TextEditingController _noticeController = TextEditingController();
  final TextEditingController _classSubjectController = TextEditingController();
  final TextEditingController _classTeacherController = TextEditingController();
  final TextEditingController _attendanceController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
        left: 24,
        right: 24,
        top: 24,
      ),
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Add Mock Data',
                  style: GoogleFonts.poppins(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // 1. ADD NOTICE
            Text(
              'Add Notice',
              style: GoogleFonts.inter(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _noticeController,
                    decoration: InputDecoration(
                      hintText: 'Notice Title',
                      filled: true,
                      fillColor: AppColors.warmGrey,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: () {
                    if (_noticeController.text.trim().isEmpty) return;
                    ref
                        .read(dashboardProvider.notifier)
                        .addNotice(
                          _noticeController.text.trim(),
                          'This is a user generated notice content. Please check the notice board for details.',
                          'Just Now',
                        );
                    _noticeController.clear();
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Notice Added!'),
                        backgroundColor: AppColors.success,
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.amberGold,
                    foregroundColor: AppColors.primaryDark,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: const Text('Add'),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // 2. ADD CLASS
            Text(
              'Add Today\'s Class',
              style: GoogleFonts.inter(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _classSubjectController,
              decoration: InputDecoration(
                hintText: 'Subject Name',
                filled: true,
                fillColor: AppColors.warmGrey,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _classTeacherController,
                    decoration: InputDecoration(
                      hintText: 'Teacher Name',
                      filled: true,
                      fillColor: AppColors.warmGrey,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: () {
                    if (_classSubjectController.text.trim().isEmpty ||
                        _classTeacherController.text.trim().isEmpty)
                      return;
                    ref
                        .read(dashboardProvider.notifier)
                        .addClass(
                          _classSubjectController.text.trim(),
                          '10:15 AM - 11:00 AM', // Dummy slot
                          _classTeacherController.text.trim(),
                          color: '0xFF81C784', // Greenish mock color
                        );
                    _classSubjectController.clear();
                    _classTeacherController.clear();
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Class Added!'),
                        backgroundColor: AppColors.success,
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryDark,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: const Text('Add'),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // 3. EDIT ATTENDANCE
            Text(
              'Update Attendance',
              style: GoogleFonts.inter(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _attendanceController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      hintText: 'e.g. 50, 85, 95',
                      filled: true,
                      fillColor: AppColors.warmGrey,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: () {
                    final val = int.tryParse(_attendanceController.text.trim());
                    if (val == null || val < 0 || val > 100) return;
                    ref.read(dashboardProvider.notifier).updateAttendance(val);
                    _attendanceController.clear();
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Attendance Updated!'),
                        backgroundColor: AppColors.success,
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryDark,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: const Text('Update'),
                ),
              ],
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}
