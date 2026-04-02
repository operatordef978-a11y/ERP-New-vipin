import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../features/shared/widgets/leave_status_badge.dart';

// Models
class NoticeRecord {
  final String title;
  final String content;
  final String date;
  NoticeRecord({
    required this.title,
    required this.content,
    required this.date,
  });
}

class ClassRecord {
  final String subject;
  final String time;
  final String teacher;
  final String? accentColorHex;
  ClassRecord({
    required this.subject,
    required this.time,
    required this.teacher,
    this.accentColorHex,
  });
}

class LeaveRecord {
  final String title;
  final String date;
  final LeaveStatus status;
  LeaveRecord({required this.title, required this.date, required this.status});
}

class DashboardState {
  final List<ClassRecord> classes;
  final List<NoticeRecord> notices;
  final List<LeaveRecord> leaves;
  final String totalFees;
  final String paidFees;
  final String dueFees;
  final int attendancePercentage;
  final bool isLoading;

  DashboardState({
    required this.classes,
    required this.notices,
    required this.leaves,
    required this.totalFees,
    required this.paidFees,
    required this.dueFees,
    required this.attendancePercentage,
    this.isLoading = false,
  });

  DashboardState copyWith({
    List<ClassRecord>? classes,
    List<NoticeRecord>? notices,
    List<LeaveRecord>? leaves,
    String? totalFees,
    String? paidFees,
    String? dueFees,
    int? attendancePercentage,
    bool? isLoading,
  }) {
    return DashboardState(
      classes: classes ?? this.classes,
      notices: notices ?? this.notices,
      leaves: leaves ?? this.leaves,
      totalFees: totalFees ?? this.totalFees,
      paidFees: paidFees ?? this.paidFees,
      dueFees: dueFees ?? this.dueFees,
      attendancePercentage: attendancePercentage ?? this.attendancePercentage,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

class DashboardNotifier extends StateNotifier<DashboardState> {
  DashboardNotifier()
    : super(
        DashboardState(
          classes: [
            ClassRecord(
              subject: 'Mathematics',
              time: '08:30 AM - 09:15 AM',
              teacher: 'Mr. Sharma',
            ),
            ClassRecord(
              subject: 'Physics',
              time: '09:15 AM - 10:00 AM',
              teacher: 'Mrs. Gupta',
              accentColorHex: '0xFF90CAF9',
            ),
          ],
          notices: [
            NoticeRecord(
              title: 'Annual Sports Meet',
              content: 'Registrations are now open for all track and field...',
              date: 'Oct 2',
            ),
            NoticeRecord(
              title: 'Diwali Holidays',
              content: 'School will remain closed from Oct 22 to Oct 26.',
              date: 'Sep 28',
            ),
          ],
          leaves: [
            LeaveRecord(
              title: 'Medical Checkup',
              date: 'Mar 12, 2024',
              status: LeaveStatus.approved,
            ),
            LeaveRecord(
              title: 'Family Function',
              date: 'Mar 20 - 22',
              status: LeaveStatus.pending,
            ),
          ],
          totalFees: '₹ 45,000',
          paidFees: '₹ 40,500',
          dueFees: '₹ 4,500',
          attendancePercentage: 82,
        ),
      );

  Future<void> fetchStudentDashboard() async {
    state = state.copyWith(isLoading: true);
    await Future.delayed(const Duration(milliseconds: 1500));
    state = state.copyWith(isLoading: false);
  }

  void addNotice(String title, String content, String date) {
    state = state.copyWith(notices: [
      NoticeRecord(title: title, content: content, date: date),
      ...state.notices,
    ]);
  }

  void addLeave(String title, String date) {
    state = state.copyWith(leaves: [
      LeaveRecord(title: title, date: date, status: LeaveStatus.pending),
      ...state.leaves,
    ]);
  }

  void addClass(String subject, String time, String teacher, {String? color}) {
    state = state.copyWith(classes: [
      ...state.classes,
      ClassRecord(
        subject: subject,
        time: time,
        teacher: teacher,
        accentColorHex: color,
      ),
    ]);
  }

  void processFeePayment() {
    // Mock processing: move due to paid
    state = state.copyWith(paidFees: state.totalFees, dueFees: '₹ 0');
  }

  void updateFees(String total, String paid, String due) {
    state = state.copyWith(totalFees: total, paidFees: paid, dueFees: due);
  }

  void updateAttendance(int percentage) {
    state = state.copyWith(attendancePercentage: percentage);
  }
}

final dashboardProvider =
    StateNotifierProvider<DashboardNotifier, DashboardState>((ref) {
      return DashboardNotifier();
    });
