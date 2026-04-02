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
import '../student/widgets/leave_request_form.dart';
import '../student/widgets/fees_checkout_form.dart';

class ParentDashboardScreen extends ConsumerStatefulWidget {
  const ParentDashboardScreen({super.key});

  @override
  ConsumerState<ParentDashboardScreen> createState() =>
      _ParentDashboardScreenState();
}

class _ParentDashboardScreenState extends ConsumerState<ParentDashboardScreen>
    with SingleTickerProviderStateMixin {
  int _currentIndex = 0;
  int _prevIndex = 0;
  int _selectedChildIndex = 0;
  bool _showProfile = false;
  bool _showHostel = false;

  final List<Map<String, String>> _children = [
    {'name': 'Rahul'},
    {'name': 'Priya'},
  ];

  // -- helpers --
  String _initials(String? name) {
    if (name == null || name.isEmpty) return 'P';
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
        notificationCount: 3,
        onAvatarTap: () => _switchTab(4, showProfile: true),
      ),
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 320),
        switchInCurve: Curves.easeOutCubic,
        switchOutCurve: Curves.easeInCubic,
        transitionBuilder: (child, anim) {
          final dir = goForward ? 1.0 : -1.0;
          final slide = Tween(
            begin: Offset(0.06 * dir, 0),
            end: Offset.zero,
          ).animate(anim);
          return FadeTransition(
            opacity: anim,
            child: SlideTransition(position: slide, child: child),
          );
        },
        child: KeyedSubtree(
          key: ValueKey(_currentIndex),
          child: _tabBody(user, isCollege, dashState),
        ),
      ),
      bottomNavigationBar: AppBottomNavBar(
        currentIndex: _currentIndex,
        role: 'parent',
        onTap: (idx) => _switchTab(idx),
      ),
    );
  }

  Widget _tabBody(UserModel? user, bool isCollege, DashboardState ds) {
    switch (_currentIndex) {
      case 0:
        return _homeTab(user, isCollege, ds);
      case 1:
        return _myChildTab(isCollege, ds);
      case 2:
        return _feesTab(ds);
      case 3:
        return _leaveTab(ds);
      default:
        return _moreTab(user);
    }
  }

  // ── HOME TAB ─────────────────────────────────────────────
  Widget _homeTab(UserModel? user, bool isCollege, DashboardState ds) {
    final idLabel = isCollege ? 'Student ID' : 'Roll No';
    final acLabel = isCollege ? 'B.Tech - 4th Sem' : 'Class X-A';
    final childName = '${_children[_selectedChildIndex]['name']!} Sharma';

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
          // ── DARK GREETING ────────────────────────────────
          SliverToBoxAdapter(
            child: Container(
              color: AppColors.primaryDark,
              padding: const EdgeInsets.fromLTRB(24, 28, 24, 40),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Hello,',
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
                          user?.name ?? 'Parent',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.poppins(
                            color: Colors.white,
                            fontSize: 26,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Text('👋', style: TextStyle(fontSize: 22)),
                    ],
                  ),
                  const SizedBox(height: 20),
                  ChildSelector(
                    children: _children,
                    selectedIndex: _selectedChildIndex,
                    onSelected: (i) => setState(() => _selectedChildIndex = i),
                  ),
                ],
              ),
            ),
          ),

          // ── WHITE SHEET ───────────────────────────────────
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

                    // CHILD SUMMARY
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 300),
                      child: ds.isLoading
                          ? const Padding(
                              padding: EdgeInsets.symmetric(horizontal: 16),
                              child: Skeleton(height: 100, borderRadius: 20),
                            )
                          : ChildSummaryCard(
                              key: ValueKey(childName),
                              name: childName,
                              details: '$acLabel • $idLabel 24',
                              attendance: '${ds.attendancePercentage}% ATTEND',
                              feesDue: ds.dueFees.replaceAll('₹ ', ''),
                              nextExam: '12D EXAM',
                            ),
                    ),

                    const SizedBox(height: 20),

                    // ── BENTO STATUS ROW ─────────────────────
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 300),
                        child: ds.isLoading
                            ? const Row(
                                children: [
                                  Expanded(
                                    child: Skeleton(
                                      height: 120,
                                      borderRadius: 16,
                                    ),
                                  ),
                                  SizedBox(width: 12),
                                  Expanded(
                                    child: Skeleton(
                                      height: 120,
                                      borderRadius: 16,
                                    ),
                                  ),
                                ],
                              )
                            : Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Attendance cell
                                  Expanded(
                                    flex: 6,
                                    child: _bentoCard(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          _label('ATTENDANCE'),
                                          const SizedBox(height: 10),
                                          _attendanceRing(
                                            ds.attendancePercentage.toDouble(),
                                          ),
                                          const SizedBox(height: 10),
                                          Text(
                                            '142 / 173 Days',
                                            style: GoogleFonts.inter(
                                              fontSize: 11,
                                              color: AppColors.textSecondary,
                                            ),
                                          ),
                                          if (ds.attendancePercentage < 75)
                                            _warningChip(),
                                        ],
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  // Fee cell
                                  Expanded(
                                    flex: 5,
                                    child: _bentoCard(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          _label('FEES DUE'),
                                          const SizedBox(height: 10),
                                          Text(
                                            ds.dueFees,
                                            style: GoogleFonts.poppins(
                                              fontSize: 20,
                                              fontWeight: FontWeight.bold,
                                              color: AppColors.error,
                                            ),
                                          ),
                                          Text(
                                            'by 10 Nov',
                                            style: GoogleFonts.inter(
                                              fontSize: 11,
                                              color: AppColors.textSecondary,
                                            ),
                                          ),
                                          const SizedBox(height: 12),
                                          _payButton(),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                      ),
                    ),

                    const SizedBox(height: 24),

                    // QUICK ACTIONS 2×2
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
                            icon: Icons.notifications_none_rounded,
                            label: 'Notices',
                            onTap: () => context.push('/notices'),
                          ),
                          QuickActionButton(
                            icon: Icons.hotel_outlined,
                            label: 'Hostel',
                            onTap: () {
                              _switchTab(4);
                              setState(() => _showHostel = true);
                            },
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 28),

                    // TODAY'S CLASSES
                    const SectionHeader(title: "Today's Classes"),
                    _classesRow(ds),

                    const SizedBox(height: 28),

                    // NOTICES
                    SectionHeader(
                      title: 'Notices',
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

  // Bento card container
  Widget _bentoCard({required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(10),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );
  }

  // Section label
  Widget _label(String text) => Text(
    text,
    style: GoogleFonts.inter(
      fontSize: 10,
      fontWeight: FontWeight.w800,
      color: AppColors.textSecondary,
      letterSpacing: 1.2,
    ),
  );

  // Custom arc-based attendance ring (no LinearProgressIndicator)
  Widget _attendanceRing(double pct) {
    final color = pct < 75 ? AppColors.error : AppColors.amberGold;
    return Stack(
      alignment: Alignment.center,
      children: [
        SizedBox(
          width: 64,
          height: 64,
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
            color: color,
          ),
        ),
      ],
    );
  }

  Widget _warningChip() => Padding(
    padding: const EdgeInsets.only(top: 8),
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFFFFEAEA),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        '⚠ LOW',
        style: GoogleFonts.inter(
          fontSize: 9,
          fontWeight: FontWeight.w800,
          color: AppColors.error,
        ),
      ),
    ),
  );

  Widget _payButton() => GestureDetector(
    onTap: () => _openSheet(const FeesCheckoutForm()),
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: AppColors.amberGold,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        'Pay Now →',
        style: GoogleFonts.poppins(
          fontSize: 11,
          fontWeight: FontWeight.bold,
          color: AppColors.primaryDark,
        ),
      ),
    ),
  );

  // Staggered class cards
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
                  child: Skeleton(height: 150, width: 180, borderRadius: 16),
                ),
              )
            : ds.classes.asMap().entries.map((e) {
                final delay = Duration(milliseconds: 60 * e.key);
                return _StaggeredCard(
                  delay: delay,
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

  // Notices list with AnimatedSwitcher
  Widget _noticesList(DashboardState ds) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 300),
      child: ds.isLoading
          ? Column(
              children: List.generate(
                2,
                (_) => const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  child: Skeleton(height: 60, borderRadius: 12),
                ),
              ),
            )
          : Column(
              children: ds.notices.take(2).map((n) {
                return NoticeItem(
                  title: n.title,
                  content: n.content,
                  date: n.date,
                  onTap: () => _navigateNotice(n.title, n.content, n.date),
                );
              }).toList(),
            ),
    );
  }

  // ── MY CHILD TAB ──────────────────────────────────────────
  Widget _myChildTab(bool isCollege, DashboardState ds) {
    final idLabel = isCollege ? 'Student ID' : 'Roll No';
    final acLabel = isCollege ? '4th Sem' : 'X - A';

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.only(bottom: 120),
      child: Column(
        children: [
          const SizedBox(height: 20),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 280),
            child: ds.isLoading
                ? const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16),
                    child: Skeleton(height: 280, borderRadius: 20),
                  )
                : InfoCard(
                    child: Column(
                      children: [
                        _detailRow(
                          'Full Name',
                          '${_children[_selectedChildIndex]['name']!} Sharma',
                        ),
                        const Divider(height: 1),
                        _detailRow(isCollege ? 'Semester' : 'Class', acLabel),
                        const Divider(height: 1),
                        _detailRow(idLabel, isCollege ? '2024CS01' : '24'),
                        const Divider(height: 1),
                        _detailRow('Hostel', 'Block B, Room 202'),
                        const Divider(height: 1),
                        _detailRow('Bus Route', 'Green Route - Stop 4'),
                        const Divider(height: 1),
                        _detailRow('Class Teacher', 'Mr. Vivek Sharma'),
                      ],
                    ),
                  ),
          ),
          const SizedBox(height: 100),
        ],
      ),
    );
  }

  // ── FEES TAB ──────────────────────────────────────────────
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
                    child: Skeleton(height: 140, borderRadius: 16),
                  )
                : InfoCard(
                    child: Column(
                      children: [
                        _feeRow('Total Fees', ds.totalFees),
                        const Divider(height: 1),
                        _feeRow('Total Paid', ds.paidFees),
                        const Divider(height: 1),
                        _feeRow('Remaining Dues', ds.dueFees, isPending: true),
                      ],
                    ),
                  ),
          ),
          const SizedBox(height: 16),
          const SectionHeader(title: 'Transaction History'),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 280),
            child: ds.isLoading
                ? Column(
                    children: List.generate(
                      2,
                      (_) => const Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 6,
                        ),
                        child: Skeleton(height: 72, borderRadius: 14),
                      ),
                    ),
                  )
                : const Column(
                    children: [
                      _FeeTxItem(
                        title: 'Tuition Fees - Q3',
                        child: 'Rahul',
                        amount: '₹ 12,000',
                        date: '10 Jan 2024',
                      ),
                      _FeeTxItem(
                        title: 'Tuition Fees - Q3',
                        child: 'Priya',
                        amount: '₹ 10,000',
                        date: '08 Jan 2024',
                      ),
                    ],
                  ),
          ),
          const SizedBox(height: 100),
        ],
      ),
    );
  }

  // ── LEAVE TAB ─────────────────────────────────────────────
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
                icon: const Icon(Icons.add, size: 18),
                label: Text(
                  'Apply Child Leave',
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
          const SizedBox(height: 20),
          const SectionHeader(title: 'Recent Requests'),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 280),
            child: ds.isLoading
                ? Column(
                    children: List.generate(
                      2,
                      (_) => const Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 6,
                        ),
                        child: Skeleton(height: 72, borderRadius: 14),
                      ),
                    ),
                  )
                : Column(
                    children: ds.leaves.map((leave) => _ParentLeaveItem(
                      childName: 'Rahul', // Mock child name
                      reason: leave.title,
                      dates: leave.date,
                      status: leave.status,
                    )).toList(),
                  ),
          ),
          const SizedBox(height: 100),
        ],
      ),
    );
  }

  // ── MORE TAB ──────────────────────────────────────────────
  Widget _moreTab(UserModel? user) {
    if (_showProfile) {
      return AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        child: _profileView(user),
      );
    }
    if (_showHostel) {
      return AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        child: HostelView(
          isParent: true,
          onBack: () => setState(() => _showHostel = false),
        ),
      );
    }

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 120),
      child: Column(
        children: [
          _menuItem(
            icon: Icons.hotel_outlined,
            title: 'Child Hostel',
            subtitle: 'Room, Attendance & Leave',
            onTap: () => setState(() => _showHostel = true),
          ),
          _menuItem(
            icon: Icons.person_outline,
            title: 'My Profile',
            subtitle: 'Personal & Contact Details',
            onTap: () => setState(() => _showProfile = true),
          ),
          _menuItem(
            icon: Icons.settings_outlined,
            title: 'Settings',
            subtitle: 'Notifications & Security',
            onTap: () => ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Settings coming soon!')),
            ),
          ),
          _menuItem(
            icon: Icons.admin_panel_settings_outlined,
            title: 'Add Mock Data',
            subtitle: 'Inject test data',
            onTap: () => _openSheet(const AdminMockDataSheet()),
          ),
          _menuItem(
            icon: Icons.logout_rounded,
            title: 'Logout',
            subtitle: 'Sign out of your account',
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

  Widget _profileView(UserModel? user) {
    final initials = _initials(user?.name);
    return Column(
      children: [
        // Back header
        SizedBox(
          height: 56,
          child: Row(
            children: [
              _iconBtn(
                Icons.arrow_back,
                () => setState(() => _showProfile = false),
              ),
              Text(
                'My Profile',
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.only(bottom: 60),
            child: Column(
              children: [
                const SizedBox(height: 20),
                // Amber monogram avatar
                CircleAvatar(
                  radius: 48,
                  backgroundColor: AppColors.amberGold,
                  child: Text(
                    initials,
                    style: GoogleFonts.poppins(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primaryDark,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  user?.name ?? 'Parent',
                  style: GoogleFonts.poppins(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  user?.email ?? 'parent@riseacademy.com',
                  style: GoogleFonts.inter(
                    color: AppColors.textSecondary,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 24),
                InfoCard(
                  child: Column(
                    children: [
                      _detailRow('Parent ID', user?.enrollmentId ?? 'N/A'),
                      const Divider(height: 1),
                      _detailRow(
                        'Institution',
                        user?.institutionName ?? 'RiseAcademy',
                      ),
                      const Divider(height: 1),
                      _detailRow('Role', user?.role.toUpperCase() ?? 'PARENT'),
                      const Divider(height: 1),
                      _detailRow('Mobile', '+91 98765 43210'),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // ── SHARED HELPERS ────────────────────────────────────────

  Widget _menuItem({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    Color? color,
  }) {
    return _ScalePress(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(10),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            // 44×44 icon container
            SizedBox(
              width: 44,
              height: 44,
              child: Center(
                child: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: (color ?? AppColors.primaryDark).withAlpha(20),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    icon,
                    size: 20,
                    color: color ?? AppColors.primaryDark,
                  ),
                ),
              ),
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
              size: 20,
            ),
          ],
        ),
      ),
    );
  }

  // 44dp back button
  Widget _iconBtn(IconData icon, VoidCallback onTap) => SizedBox(
    width: 48,
    height: 48,
    child: IconButton(
      icon: Icon(icon, color: AppColors.textPrimary),
      onPressed: onTap,
    ),
  );

  Widget _detailRow(String label, String value) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 10),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: GoogleFonts.inter(
            color: AppColors.textSecondary,
            fontSize: 13,
          ),
        ),
        Text(value, style: GoogleFonts.inter(fontWeight: FontWeight.w600)),
      ],
    ),
  );

  Widget _feeRow(String label, String value, {bool isPending = false}) =>
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: GoogleFonts.inter(fontSize: 14)),
            Text(
              value,
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.bold,
                fontSize: 15,
                color: isPending ? AppColors.error : AppColors.textPrimary,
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

  void _navigateNotice(String title, String content, String date) {
    Navigator.of(context).push(
      PageRouteBuilder(
        pageBuilder: (_, __, ___) =>
            NoticeDetailScreen(title: title, content: content, date: date),
        transitionsBuilder: (_, anim, __, child) =>
            FadeTransition(opacity: anim, child: child),
      ),
    );
  }
}

// ── STAGGERED CARD ─────────────────────────────────────────
class _StaggeredCard extends StatefulWidget {
  final Widget child;
  final Duration delay;
  const _StaggeredCard({required this.child, required this.delay});

  @override
  State<_StaggeredCard> createState() => _StaggeredCardState();
}

class _StaggeredCardState extends State<_StaggeredCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _fade;
  late final Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 380),
    );
    _fade = CurvedAnimation(parent: _ctrl, curve: Curves.easeOut);
    _slide = Tween(
      begin: const Offset(0, 0.12),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOutCubic));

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

// ── SCALE-PRESS WRAPPER ────────────────────────────────────
class _ScalePress extends StatefulWidget {
  final Widget child;
  final VoidCallback onTap;
  const _ScalePress({required this.child, required this.onTap});

  @override
  State<_ScalePress> createState() => _ScalePressState();
}

class _ScalePressState extends State<_ScalePress>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 120),
      lowerBound: 0.97,
      upperBound: 1.0,
      value: 1.0,
    );
    _scale = _ctrl;
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTapDown: (_) => _ctrl.reverse(),
    onTapUp: (_) {
      _ctrl.forward();
      widget.onTap();
    },
    onTapCancel: () => _ctrl.forward(),
    child: AnimatedBuilder(
      animation: _scale,
      builder: (_, child) => Transform.scale(scale: _scale.value, child: child),
      child: widget.child,
    ),
  );
}

// ── FEE TX ITEM ───────────────────────────────────────────
class _FeeTxItem extends StatelessWidget {
  final String title;
  final String child;
  final String amount;
  final String date;

  const _FeeTxItem({
    required this.title,
    required this.child,
    required this.amount,
    required this.date,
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
                'Child: $child',
                style: GoogleFonts.inter(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                amount,
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.bold,
                  color: AppColors.success,
                ),
              ),
              Text(
                date,
                style: GoogleFonts.inter(
                  fontSize: 10,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ── PARENT LEAVE ITEM ─────────────────────────────────────
class _ParentLeaveItem extends StatelessWidget {
  final String childName;
  final String reason;
  final String dates;
  final LeaveStatus status;

  const _ParentLeaveItem({
    required this.childName,
    required this.reason,
    required this.dates,
    required this.status,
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
                '$childName — $reason',
                style: GoogleFonts.inter(fontWeight: FontWeight.bold),
              ),
              Text(
                dates,
                style: GoogleFonts.inter(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
          LeaveStatusBadge(status: status),
        ],
      ),
    );
  }
}
