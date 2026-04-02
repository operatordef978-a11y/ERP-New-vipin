import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'data/services/auth_service.dart';
import 'core/navigation/app_router.dart';
import 'core/constants/colors.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Hive
  await AuthService.init();

  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'ERP',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        primaryColor: AppColors.primaryDark,
        scaffoldBackgroundColor: AppColors.warmWhite,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.amberGold,
          primary: AppColors.primaryDark,
          secondary: AppColors.amberGold,
        ),
        textTheme: GoogleFonts.interTextTheme(Theme.of(context).textTheme)
            .copyWith(
              displayLarge: GoogleFonts.poppins(
                textStyle: Theme.of(context).textTheme.displayLarge,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
              displayMedium: GoogleFonts.poppins(
                textStyle: Theme.of(context).textTheme.displayMedium,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
              displaySmall: GoogleFonts.poppins(
                textStyle: Theme.of(context).textTheme.displaySmall,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
              headlineLarge: GoogleFonts.poppins(
                textStyle: Theme.of(context).textTheme.headlineLarge,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
              headlineMedium: GoogleFonts.poppins(
                textStyle: Theme.of(context).textTheme.headlineMedium,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
              headlineSmall: GoogleFonts.poppins(
                textStyle: Theme.of(context).textTheme.headlineSmall,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
      ),
      routerConfig: AppRouter.router,
    );
  }
}
