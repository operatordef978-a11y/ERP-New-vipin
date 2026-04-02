import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/colors.dart';
import '../../data/models/user_model.dart';
import '../../data/providers/auth_provider.dart';
import '../../data/providers/dashboard_data_provider.dart';
import '../shared/widgets/widgets.dart';
import '../shared/widgets/admin_mock_data_sheet.dart';
import 'widgets/leave_request_form.dart';
import 'widgets/fees_checkout_form.dart';

class StudentDashboardScreen extends ConsumerStatefulWidget {
  const StudentDashboardScreen({super.key});

  @override
  ConsumerState<StudentDashboardScreen> createState() =>
      _StudentDashboardScreenState();
}

class _StudentDashboardScreenState extends ConsumerState<StudentDashboardScreen>
    with SingleTickerProviderStateMixin {
  int _currentIndex = 0;
  int _prevIndex = 0;
  bool _showProfile = false;
  bool _showHostel = false;

  // -- helpers --
  String _initials(String? name) {
    if (name == null || name.isEmpty) return 'S';
    final parts = name.trim().split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return parts[0][0].toUpperCase();
  }

  void _switchTab(int index, {bool showProfile = false}) {
    HapticFeedback.lightImpact();
    setState(() {
      _prevIndex = _currentIndex;
      _currentIndex = index;
      _showProfile = showProfile;
      _showHostel = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authStateProvider);
    final user = authState.value;
    final isCollege = user?.institutionType == 'college';
    final dashState = ref.watch(dashboardProvider);

    final bool goForward = _currentIndex >= _prevIndex;

    return Scaffold(
      extendBody: true,
      backgroundColor: AppColors.warmWhite,
      appBar: AppTopBar(
        title: user?.institutionName ?? 'RiseAcademy',
        notificationCount: 2,
        onAvatarTap: () => _switchTab(4, showProfile: true),
      ),
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 320),
        switchInCurve: Curves.easeOutCubic,
        switchOutCurve: Curves.easeInCubic,
        transitionBuilder: (child, anim) {
          final dir = goForward ? 1.0 : -1.0;
          return FadeTransition(
            opacity: anim,
            child: SlideTransition(
              position: Tween(
                begin: Offset(0.08 * dir, 0),
                end: Offset.zero,
              ).animate(anim),
              child: child,
            ),
          );
        },
        child: KeyedSubtree(
          key: ValueKey(_currentIndex),
          child: _tabBody(user, isCollege, dashState),
        ),
      ),
      bottomNavigationBar: AppBottomNavBar(
        currentIndex: _currentIndex,
        role: 'student',
        onTap: (idx) => _switchTab(idx),
      ),
    );
  }

  Widget _tabBody(UserModel? user, bool isCollege, DashboardState ds) {
    switch (_currentIndex) {
      case 0:
        return _homeTab(user, isCollege, ds);
      case 1:
        return _academicsTab(ds);
      case 2:
        return _feesTab(ds);
      case 3:
        return _leaveTab(ds);
      default:
        return _moreTab(user, isCollege);
    }
  }

  // ── HOME TAB ─────────────────────────────────────────────
  Widget _homeTab(UserModel? user, bool isCollege, DashboardState ds) {
    final idLabel = isCollege ? 'ID 2024CS01' : 'Roll 24';
    final acLabel = isCollege ? 'B.Tech - 4th Sem' : 'Class X-A';

    return RefreshIndicator(
      onRefresh: () =>
          ref.read(dashboardProvider.notifier).fetchStudentDashboard(),
      color: AppColors.amberGold,
      backgroundColor: AppColors.primaryDark,
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(
          parent: BouncingScrollPhysics(),
        ),
        slivers: [
          // ── DARK HERO SECTION ────────────────────────────
          SliverToBoxAdapter(
            child: Container(
              color: AppColors.primaryDark,
              padding: const EdgeInsets.fromLTRB(24, 28, 24, 44),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Welcome back,',
                    style: GoogleFonts.inter(
                      color: Colors.white.withOpacity(0.7),
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          user?.name ?? 'Student',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.poppins(
                            color: Colors.white,
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Text('⚡', style: TextStyle(fontSize: 22)),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '$acLabel • $idLabel',
                      style: GoogleFonts.inter(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // ── WHITE CONTENT ────────────────────────────────
          SliverToBoxAdapter(
            child: Transform.translate(
              offset: const Offset(0, -28),
              child: Container(
                decoration: const BoxDecoration(
                  color: AppColors.warmWhite,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
                ),
                child: Column(
                  children: [
                    const SizedBox(height: 20),

                    // BENTO TOP ROW
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 300),
                        child: ds.isLoading
                            ? const Row(
                                children: [
                                  Expanded(
                                    child: Skeleton(
                                      height: 140,
                                      borderRadius: 16,
                                    ),
                                  ),
                                  SizedBox(width: 12),
                                  Expanded(
                                    child: Skeleton(
                                      height: 140,
                                      borderRadius: 16,
                                    ),
                                  ),
                                ],
                              )
                            : Row(
                                children: [
                                  Expanded(
                                    flex: 6,
                                    child: _bentoCell(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          _label('ATTENDANCE'),
                                          const SizedBox(height: 12),
                                          _attendanceRing(
                                            ds.attendancePercentage.toDouble(),
                                          ),
                                          const SizedBox(height: 12),
                                          Text(
                                            '142 of 173 days',
                                            style: GoogleFonts.inter(
                                              fontSize: 11,
                                              color: AppColors.textSecondary,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    flex: 5,
                                    child: _bentoCell(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              _label('ACADEMICS'),
                                              const SizedBox(height: 12),
                                              Text(
                                                '8.8 CGPA',
                                                style: GoogleFonts.poppins(
                                                  fontSize: 22,
                                                  fontWeight: FontWeight.bold,
                                                  color: AppColors.academicBlue,
                                                ),
                                              ),
                                              Text(
                                                'Top 5% in class',
                                                style: GoogleFonts.inter(
                                                  fontSize: 11,
                                                  color:
                                                      AppColors.textSecondary,
                                                ),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 20),
                                          _actionBtn(
                                            'Analytics →',
                                            () => _switchTab(1),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                      ),
                    ),

                    const SizedBox(height: 24),

                    // QUICK ACTIONS
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          QuickActionButton(
                            icon: Icons.account_balance_wallet_outlined,
                            label: 'Pay Fees',
                            onTap: () => _openSheet(const FeesCheckoutForm()),
                          ),
                          QuickActionButton(
                            icon: Icons.event_note_outlined,
                            label: 'Apply Leave',
                            onTap: () => _openSheet(const LeaveRequestForm()),
                          ),
                          QuickActionButton(
                            icon: Icons.description_outlined,
                            label: 'Results',
                            onTap: () => _switchTab(1),
                          ),
                          QuickActionButton(
                            icon: Icons.calendar_month_outlined,
                            label: 'Timetable',
                            onTap: () => context.push('/timetable'),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 32),

                    // TODAY'S CLASSES
                    SectionHeader(
                      title: "Today's Schedule",
                      actionLabel: 'Full View',
                      onActionTap: () => context.push('/timetable'),
                    ),
                    _classesRow(ds),

                    const SizedBox(height: 28),

                    // HOMEWORK
                    const SectionHeader(title: 'Active Homework'),
                    _homeworkList(ds),

                    const SizedBox(height: 28),

                    // NOTICES
                    SectionHeader(
                      title: 'School Notices',
                      actionLabel: 'See All',
                      onActionTap: () => context.push('/notices'),
                    ),
                    _noticesList(ds),

                    const SizedBox(height: 100),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── ACADEMICS TAB ─────────────────────────────────────────
  Widget _academicsTab(DashboardState ds) {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.only(bottom: 120),
      child: Column(
        children: [
          const SizedBox(height: 20),
          const SectionHeader(title: 'Performance Overview'),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            child: ds.isLoading
                ? const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16),
                    child: Skeleton(height: 180, borderRadius: 20),
                  )
                : const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16),
                    child: PerformanceCurve(
                      data: [7.8, 8.2, 8.0, 8.5, 8.8],
                      labels: ['Sem 1', 'Sem 2', 'Sem 3', 'Sem 4', 'Current'],
                    ),
                  ),
          ),
          const SizedBox(height: 24),
          const SectionHeader(title: 'Attendance Analytics'),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            child: ds.isLoading
                ? const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16),
                    child: Skeleton(height: 200, borderRadius: 20),
                  )
                : const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16),
                    child: AttendanceHeatmap(),
                  ),
          ),
          const SizedBox(height: 100),
        ],
      ),
    );
  }

  // ── FEES TAB ─────────────────────────────────────────────
  Widget _feesTab(DashboardState ds) {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.only(bottom: 120),
      child: Column(
        children: [
          const SizedBox(height: 20),
          SectionHeader(
            title: 'Fee Summary',
            actionLabel: 'Pay Now',
            onActionTap: () => _openSheet(const FeesCheckoutForm()),
          ),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 280),
            child: ds.isLoading
                ? const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16),
                    child: Skeleton(height: 120, borderRadius: 20),
                  )
                : InfoCard(
                    child: Column(
                      children: [
                        _feeRow('Total Amount', ds.totalFees),
                        const Divider(height: 1),
                        _feeRow('Paid', ds.paidFees),
                        const Divider(height: 1),
                        _feeRow('Outstanding', ds.dueFees, isHighlight: true),
                      ],
                    ),
                  ),
          ),
          const SizedBox(height: 24),
          const SectionHeader(title: 'Recent Payments'),
          const Column(
            children: [
              _HistoryItem(
                title: 'Term Fees - Q3',
                subtitle: 'Jan 10, 2024',
                trailing: '₹ 4,500',
                isPaid: true,
              ),
              _HistoryItem(
                title: 'Bus Fees - Jan',
                subtitle: 'Jan 05, 2024',
                trailing: '₹ 1,200',
                isPaid: true,
              ),
            ],
          ),
          const SizedBox(height: 100),
        ],
      ),
    );
  }

  // ── LEAVE TAB ────────────────────────────────────────────
  Widget _leaveTab(DashboardState ds) {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.only(bottom: 120),
      child: Column(
        children: [
          const SizedBox(height: 20),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton.icon(
                onPressed: () => _openSheet(const LeaveRequestForm()),
                icon: const Icon(Icons.add, size: 20),
                label: Text(
                  'Request New Leave',
                  style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryDark,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 28),
          const SectionHeader(title: 'My Applications'),
          Column(
            children: ds.leaves.map((leave) => _HistoryItem(
              title: leave.title,
              subtitle: leave.date,
              trailing: leave.status == LeaveStatus.approved ? 'APPROVED' : (leave.status == LeaveStatus.rejected ? 'REJECTED' : 'PENDING'),
              isStatus: true,
              status: leave.status,
            )).toList(),
          ),
          const SizedBox(height: 100),
        ],
      ),
    );
  }

  // ── MORE TAB ─────────────────────────────────────────────
  Widget _moreTab(UserModel? user, bool isCollege) {
    if (_showProfile) return _profileView(user, isCollege);
    if (_showHostel) {
      return HostelView(onBack: () => setState(() => _showHostel = false));
    }

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 120),
      child: Column(
        children: [
          _menuItem(
            icon: Icons.hotel_outlined,
            title: 'My Hostel',
            subtitle: 'Room, Attendance & Leave',
            onTap: () => setState(() => _showHostel = true),
          ),
          _menuItem(
            icon: Icons.person_outline,
            title: 'Profile Details',
            subtitle: 'Academic & Personal Info',
            onTap: () => setState(() => _showProfile = true),
          ),
          _menuItem(
            icon: Icons.admin_panel_settings_outlined,
            title: 'Mock Data Hub',
            subtitle: 'Inject test sequences',
            onTap: () => _openSheet(const AdminMockDataSheet()),
          ),
          _menuItem(
            icon: Icons.logout_rounded,
            title: 'Logout',
            subtitle: 'Sign out of RiseAcademy',
            color: Colors.redAccent,
            onTap: () async {
              await ref.read(authStateProvider.notifier).logout();
              if (mounted) context.go('/login');
            },
          ),
        ],
      ),
    );
  }

  Widget _profileView(UserModel? user, bool isCollege) {
    return Container(
      color: AppColors.warmWhite,
      child: Column(
        children: [
          // Header with distinct back button
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 8, 16, 8),
            child: Row(
              children: [
                _backBtn(() => setState(() => _showProfile = false)),
                const SizedBox(width: 4),
                Text(
                  'My Profile',
                  style: GoogleFonts.poppins(
                    fontWeight: FontWeight.bold,
                    fontSize: 20,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 120),
              child: Column(
                children: [
                  // Premium Avatar Section
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 32),
                    decoration: BoxDecoration(
                      color: AppColors.primaryDark,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: AppColors.premiumShadow,
                    ),
                    child: Column(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                                color: AppColors.amberGold.withOpacity(0.5),
                                width: 2),
                          ),
                          child: CircleAvatar(
                            radius: 54,
                            backgroundColor: AppColors.amberGold,
                            child: Text(
                              _initials(user?.name),
                              style: GoogleFonts.poppins(
                                fontSize: 36,
                                fontWeight: FontWeight.bold,
                                color: AppColors.primaryDark,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          user?.name ?? 'Student',
                          style: GoogleFonts.poppins(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        Text(
                          user?.email ?? 'student@riseacademy.com',
                          style: GoogleFonts.inter(
                            color: Colors.white.withOpacity(0.7),
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Info Bento Grid
                  Row(
                    children: [
                      Expanded(
                        child: _profileBentoCard(
                          label: 'STUDENT ID',
                          value: user?.enrollmentId ?? '2024CS01',
                          icon: Icons.badge_outlined,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _profileBentoCard(
                          label: isCollege ? 'SEMESTER' : 'CLASS',
                          value: isCollege ? '4th Sem' : 'X - A',
                          icon: Icons.school_outlined,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  InfoCard(
                    child: Column(
                      children: [
                        _profileDetailRow('Institution',
                            user?.institutionName ?? 'RiseAcademy'),
                        const Divider(height: 1),
                        _profileDetailRow('Phone', '+91 98765 43210'),
                        const Divider(height: 1),
                        _profileDetailRow('Blood Group', 'O+'),
                      ],
                    ),
                  ),

                  const SizedBox(height: 32),

                  // Actions Section
                  _actionTile(
                    label: 'Sync Data',
                    icon: Icons.sync,
                    onTap: () {},
                  ),
                  _actionTile(
                    label: 'Sign Out',
                    icon: Icons.logout_rounded,
                    color: Colors.redAccent,
                    onTap: () async {
                      await ref.read(authStateProvider.notifier).logout();
                      if (mounted) context.go('/login');
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _profileBentoCard({
    required String label,
    required String value,
    required IconData icon,
  }) =>
      Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: AppColors.premiumShadow,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 20, color: AppColors.amberGold),
            const SizedBox(height: 12),
            Text(
              label,
              style: GoogleFonts.inter(
                fontSize: 10,
                fontWeight: FontWeight.w800,
                color: AppColors.textSecondary,
                letterSpacing: 1.1,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: GoogleFonts.poppins(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
      );

  Widget _profileDetailRow(String label, String value) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label,
                style: GoogleFonts.inter(
                    color: AppColors.textSecondary, fontSize: 13)),
            Text(value,
                style: GoogleFonts.inter(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                    color: AppColors.textPrimary)),
          ],
        ),
      );

  Widget _actionTile({
    required String label,
    required IconData icon,
    required VoidCallback onTap,
    Color? color,
  }) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: _ScaleTouch(
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: (color ?? AppColors.primaryDark).withOpacity(0.05),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                Icon(icon, size: 20, color: color ?? AppColors.primaryDark),
                const SizedBox(width: 12),
                Text(
                  label,
                  style: GoogleFonts.poppins(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                    color: color ?? AppColors.textPrimary,
                  ),
                ),
                const Spacer(),
                Icon(Icons.chevron_right,
                    size: 18, color: (color ?? AppColors.textSecondary)),
              ],
            ),
          ),
        ),
      );

  Widget _backBtn(VoidCallback onTap) => Container(
        margin: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: AppColors.primaryDark.withOpacity(0.05),
          shape: BoxShape.circle,
        ),
        child: IconButton(
          visualDensity: VisualDensity.compact,
          icon: const Icon(Icons.arrow_back_ios_new, size: 18),
          color: AppColors.textPrimary,
          onPressed: onTap,
        ),
      );

  // ── HELPERS ──────────────────────────────────────────────

  Widget _bentoCell({required Widget child}) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      boxShadow: AppColors.premiumShadow,
    ),
    child: child,
  );

  Widget _label(String text) => Text(
    text,
    style: GoogleFonts.inter(
      fontSize: 10,
      fontWeight: FontWeight.w800,
      color: AppColors.textSecondary,
      letterSpacing: 1.1,
    ),
  );

  Widget _attendanceRing(double pct) {
    final color = pct < 75 ? AppColors.error : AppColors.amberGold;
    return Stack(
      alignment: Alignment.center,
      children: [
        SizedBox(
          width: 60,
          height: 60,
          child: CircularProgressIndicator(
            value: pct / 100,
            strokeWidth: 7,
            backgroundColor: AppColors.warmGrey,
            valueColor: AlwaysStoppedAnimation(color),
            strokeCap: StrokeCap.round,
          ),
        ),
        Text(
          '${pct.toInt()}%',
          style: GoogleFonts.poppins(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
      ],
    );
  }

  Widget _actionBtn(String label, VoidCallback onTap) => GestureDetector(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.amberGold,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: GoogleFonts.poppins(
          fontSize: 11,
          fontWeight: FontWeight.bold,
          color: AppColors.primaryDark,
        ),
      ),
    ),
  );

  Widget _classesRow(DashboardState ds) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.only(left: 16, bottom: 8),
      physics: const BouncingScrollPhysics(),
      child: Row(
        children: ds.isLoading
            ? List.generate(
                3,
                (_) => const Padding(
                  padding: EdgeInsets.only(right: 12),
                  child: Skeleton(height: 156, width: 200, borderRadius: 20),
                ),
              )
            : ds.classes.asMap().entries.map((e) {
                return _Staggered(
                  delay: Duration(milliseconds: 60 * e.key),
                  child: TodayClassCard(
                    subject: e.value.subject,
                    time: e.value.time,
                    teacher: e.value.teacher,
                    accentColor: e.value.accentColorHex != null
                        ? Color(int.parse(e.value.accentColorHex!))
                        : AppColors.primaryDark,
                  ),
                );
              }).toList(),
      ),
    );
  }

  Widget _homeworkList(DashboardState ds) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 300),
      child: ds.isLoading
          ? const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Skeleton(height: 72, borderRadius: 16),
            )
          : const Column(
              children: [
                HomeworkCard(
                  title: 'Physics Lab Report',
                  dueDate: 'Tomorrow',
                  status: 'PENDING',
                ),
                HomeworkCard(
                  title: 'History Essay',
                  dueDate: '15 Mar',
                  status: 'UPCOMING',
                ),
              ],
            ),
    );
  }

  Widget _noticesList(DashboardState ds) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 300),
      child: ds.isLoading
          ? const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Skeleton(height: 64, borderRadius: 14),
            )
          : Column(
              children: ds.notices.take(2).map((n) {
                return NoticeItem(
                  title: n.title,
                  content: n.content,
                  date: n.date,
                  onTap: () {},
                );
              }).toList(),
            ),
    );
  }

  Widget _menuItem({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    Color? color,
  }) => _ScaleTouch(
    onTap: onTap,
    child: Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: AppColors.premiumShadow,
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: (color ?? AppColors.primaryDark).withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 20, color: color ?? AppColors.primaryDark),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.poppins(
                    fontWeight: FontWeight.w600,
                    fontSize: 15,
                  ),
                ),
                Text(
                  subtitle,
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const Icon(
            Icons.chevron_right,
            color: AppColors.textSecondary,
            size: 18,
          ),
        ],
      ),
    ),
  );

  Widget _feeRow(String label, String value, {bool isHighlight = false}) =>
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: GoogleFonts.inter(fontSize: 14)),
            Text(
              value,
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.bold,
                fontSize: 15,
                color: isHighlight ? AppColors.error : AppColors.textPrimary,
              ),
            ),
          ],
        ),
      );

  void _openSheet(Widget content) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.warmWhite,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (_) => content,
    );
  }
}

// ── SCALE-TOUCH WRAPPER ──────────────────────────────────
class _ScaleTouch extends StatefulWidget {
  final Widget child;
  final VoidCallback onTap;
  const _ScaleTouch({required this.child, required this.onTap});

  @override
  State<_ScaleTouch> createState() => _ScaleTouchState();
}

class _ScaleTouchState extends State<_ScaleTouch>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 100),
    );
    _scale = Tween<double>(begin: 1.0, end: 0.97).animate(_ctrl);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTapDown: (_) => _ctrl.forward(),
    onTapUp: (_) {
      _ctrl.reverse();
      widget.onTap();
    },
    onTapCancel: () => _ctrl.reverse(),
    child: ScaleTransition(scale: _scale, child: widget.child),
  );
}

// ── STAGGERED ENTRANCE ──────────────────────────────────
class _Staggered extends StatefulWidget {
  final Widget child;
  final Duration delay;
  const _Staggered({required this.child, required this.delay});

  @override
  State<_Staggered> createState() => _StaggeredState();
}

class _StaggeredState extends State<_Staggered>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<Offset> _slide;
  late Animation<double> _fade;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _slide = Tween<Offset>(
      begin: const Offset(0, 0.1),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOutCubic));
    _fade = _ctrl;

    Future.delayed(widget.delay, () {
      if (mounted) _ctrl.forward();
    });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FadeTransition(
    opacity: _fade,
    child: SlideTransition(position: _slide, child: widget.child),
  );
}

// ── HISTORY ITEM ──────────────────────────────────────────
class _HistoryItem extends StatelessWidget {
  final String title;
  final String subtitle;
  final String trailing;
  final bool isPaid;
  final bool isStatus;
  final LeaveStatus? status;

  const _HistoryItem({
    required this.title,
    required this.subtitle,
    required this.trailing,
    this.isPaid = false,
    this.isStatus = false,
    this.status,
  });

  @override
  Widget build(BuildContext context) {
    return InfoCard(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: GoogleFonts.inter(fontWeight: FontWeight.bold),
              ),
              Text(
                subtitle,
                style: GoogleFonts.inter(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
          if (isStatus && status != null)
            LeaveStatusBadge(status: status!)
          else
            Text(
              trailing,
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.bold,
                color: isPaid ? AppColors.success : AppColors.textPrimary,
              ),
            ),
        ],
      ),
    );
  }
}
