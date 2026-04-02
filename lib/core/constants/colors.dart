import 'package:flutter/material.dart';

class AppColors {
  static const Color primaryDark = Color(0xFF1A1A1A);
  static const Color amberGold = Color(0xFFD4A017);
  static const Color warmWhite = Color(0xFFF5F4F0);
  static const Color warmGrey = Color(0xFFF0EFEB);
  static const Color textPrimary = Color(0xFF1A1A1A);
  static const Color textSecondary = Color(0xFF8A8880);

  // Categorical Premium Colors
  static const Color academicBlue = Color(0xFF2D5AF0);
  static const Color noticeOrange = Color(0xFFFF8C00);
  static const Color feePurple = Color(0xFF9B51E0);
  static const Color leaveGreen = Color(0xFF219653);
  static const Color sportRed = Color(0xFFEB5757);

  static const Color success = Color(0xFF27AE60);
  static const Color error = Color(0xFFE74C3C);

  // Liquid Glass Tokens
  static const Color glassWhite = Color(0xCCFFFFFF); // 80% white
  static const Color glassBlack = Color(0x1A000000); // 10% black
  static final List<BoxShadow> premiumShadow = [
    BoxShadow(
      color: Colors.black.withOpacity(0.04),
      blurRadius: 16,
      offset: const Offset(0, 8),
    ),
  ];
}
