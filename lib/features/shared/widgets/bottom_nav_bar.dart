import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/colors.dart';
import 'glass_box.dart';

class AppBottomNavBar extends StatelessWidget {
  final int currentIndex;
  final String role; // 'student' or 'parent'
  final Function(int) onTap;

  const AppBottomNavBar({
    super.key,
    required this.currentIndex,
    required this.role,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final List<_NavItem> items;

    if (role == 'student') {
      items = [
        _NavItem(
          icon: Icons.home_outlined,
          activeIcon: Icons.home,
          label: 'Home',
        ),
        _NavItem(
          icon: Icons.auto_stories_outlined,
          activeIcon: Icons.auto_stories,
          label: 'Academics',
        ),
        _NavItem(
          icon: Icons.account_balance_wallet_outlined,
          activeIcon: Icons.account_balance_wallet,
          label: 'Fees',
        ),
        _NavItem(
          icon: Icons.event_note_outlined,
          activeIcon: Icons.event_note,
          label: 'Leave',
        ),
        _NavItem(
          icon: Icons.menu_rounded,
          activeIcon: Icons.menu_rounded,
          label: 'More',
        ),
      ];
    } else {
      items = [
        _NavItem(
          icon: Icons.home_outlined,
          activeIcon: Icons.home,
          label: 'Home',
        ),
        _NavItem(
          icon: Icons.face_outlined,
          activeIcon: Icons.face,
          label: 'My Child',
        ),
        _NavItem(
          icon: Icons.account_balance_wallet_outlined,
          activeIcon: Icons.account_balance_wallet,
          label: 'Fees',
        ),
        _NavItem(
          icon: Icons.event_note_outlined,
          activeIcon: Icons.event_note,
          label: 'Leave',
        ),
        _NavItem(
          icon: Icons.menu_rounded,
          activeIcon: Icons.menu_rounded,
          label: 'More',
        ),
      ];
    }

    // Use SafeArea bottom padding for correct alignment
    final bottomPadding = MediaQuery.of(context).padding.bottom;

    return Container(
      margin: EdgeInsets.fromLTRB(
        16, // Reduced from 24
        0,
        16, // Reduced from 24
        bottomPadding > 0 ? bottomPadding : 16,
      ),
      child: GlassBox(
        blur: 24,
        opacity: 0.95,
        color: AppColors.primaryDark,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: Colors.white.withAlpha(25), width: 0.8),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
          child: Row(
            children: List.generate(items.length, (index) {
              final isSelected = currentIndex == index;
              final item = items[index];

              return Expanded(
                flex: isSelected ? 12 : 10, // More balanced flex
                child: GestureDetector(
                  onTap: () {
                    HapticFeedback.lightImpact();
                    onTap(index);
                  },
                  behavior: HitTestBehavior.opaque,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 400),
                    curve: Curves.easeOutQuart,
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppColors.amberGold.withAlpha(35)
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          isSelected ? item.activeIcon : item.icon,
                          color: isSelected
                              ? AppColors.amberGold
                              : AppColors.textSecondary.withAlpha(160),
                          size: 20,
                        ),
                        if (isSelected) ...[
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              item.label.toUpperCase(),
                              maxLines: 1,
                              style: GoogleFonts.poppins(
                                fontSize: 9,
                                fontWeight: FontWeight.w900,
                                color: AppColors.amberGold,
                                letterSpacing: 0.8,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}

class _NavItem {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  _NavItem({required this.icon, required this.activeIcon, required this.label});
}
