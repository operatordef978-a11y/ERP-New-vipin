import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/colors.dart';
import 'glass_box.dart';

class AppTopBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final bool showNotification;
  final bool showBack;
  final int notificationCount;
  final Widget? leadingWidget;
  final VoidCallback? onNotificationTap;
  final VoidCallback? onAvatarTap;
  final VoidCallback? onBack;

  const AppTopBar({
    super.key,
    required this.title,
    this.showNotification = true,
    this.showBack = false,
    this.notificationCount = 0,
    this.leadingWidget,
    this.onNotificationTap,
    this.onAvatarTap,
    this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: GlassBox(
        blur: 15,
        color: const Color.fromARGB(255, 13, 13, 13),
        opacity: 0.1,
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(2)),
        child: Container(
          padding: EdgeInsets.only(
            top: MediaQuery.of(context).padding.top + 10,
            left: 20,
            right: 20,
            bottom: 12,
          ),
          child: Row(
            children: [
              // Left: User Profile Icon / Back Button
              GestureDetector(
                onTap: showBack ? onBack : onAvatarTap,
                child:
                    leadingWidget ??
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.1),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppColors.amberGold.withOpacity(0.3),
                          width: 1,
                        ),
                      ),
                      child: Center(
                        child: Icon(
                          showBack ? Icons.arrow_back : Icons.person_outline,
                          color: AppColors.amberGold,
                          size: 24,
                        ),
                      ),
                    ),
              ),
              const SizedBox(width: 12),

              // Center: App Title / Page Title
              Expanded(
                child: Text(
                  title.toUpperCase(),
                  style: GoogleFonts.poppins(
                    color: AppColors.amberGold,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.5,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),

              // Right: Notification Icon
              if (showNotification)
                GestureDetector(
                  onTap: onNotificationTap,
                  child: Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.08),
                      shape: BoxShape.circle,
                    ),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        const Icon(
                          Icons.notifications_none_rounded,
                          color: AppColors.warmWhite,
                          size: 26,
                        ),
                        if (notificationCount > 0)
                          Positioned(
                            top: 10,
                            right: 12,
                            child: Container(
                              width: 10,
                              height: 10,
                              decoration: BoxDecoration(
                                color: AppColors.amberGold,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: AppColors.primaryDark,
                                  width: 2,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                )
              else
                const SizedBox(width: 44),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(100);
}
