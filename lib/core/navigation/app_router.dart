import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../features/splash/splash_screen.dart';
import '../../features/auth/login_screen.dart';

import '../../features/student/dashboard_screen.dart';
import '../../features/student/timetable_screen.dart';
import '../../features/student/notices_screen.dart';
import '../../features/parent/dashboard_screen.dart';

class AppRouter {
  // Navigation strategy:
  // 1. Initial location is /splash
  // 2. SplashScreen handles initial auth check via Riverpod and redirects
  // 3. Login/Signup screens handle their own transitions

  static final router = GoRouter(
    initialLocation: '/splash',
    routes: [
      GoRoute(
        path: '/splash',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),

      GoRoute(
        path: '/student-dashboard',
        builder: (context, state) => const StudentDashboardScreen(),
      ),
      GoRoute(
        path: '/parent-dashboard',
        builder: (context, state) => const ParentDashboardScreen(),
      ),
      GoRoute(
        path: '/timetable',
        builder: (context, state) => const TimetableScreen(),
      ),
      GoRoute(
        path: '/notices',
        builder: (context, state) => const NoticesScreen(),
      ),
    ],
  );
}
