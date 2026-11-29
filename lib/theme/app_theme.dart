import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  static const Color deepPurple = Color(0xFF3B0764);
  static const Color royalPurple = Color(0xFF5B21B6);
  static const Color primaryPurple = Color(0xFF7C3AED);
  static const Color vibrantPink = Color(0xFFEC4899);
  static const Color rosePink = Color(0xFFF43F5E);
  static const Color softBlush = Color(0xFFFDF2F8);
  static const Color softLavender = Color(0xFFF5F3FF);
  static const Color borderLight = Color(0xFFE9D5FF);
  static const Color darkPlum = Color(0xFF160828);
  static const Color darkSurface = Color(0xFF241042);

  static const Color textPrimary = Color(0xFF1E1033);
  static const Color textSecondary = Color(0xFF6B5B84);

  static const Color onlineGreen = Color(0xFF10B981);
  static const Color busyAmber = Color(0xFFF59E0B);
  static const Color offlineGrey = Color(0xFF9CA3AF);
}

class AppGradients {
  AppGradients._();

  static const LinearGradient primary = LinearGradient(
    colors: [AppColors.primaryPurple, AppColors.vibrantPink],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient deepHero = LinearGradient(
    colors: [Color(0xFF3B0764), Color(0xFF6D28D9), Color(0xFFDB2777)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient callBackdrop = LinearGradient(
    colors: [Color(0xFF140726), Color(0xFF3B0764), Color(0xFF831843)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static const LinearGradient softSurface = LinearGradient(
    colors: [Color(0xFFF5F3FF), Color(0xFFFDF2F8)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}

class AppTheme {
  AppTheme._();

  static ThemeData get lightTheme {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: AppColors.primaryPurple,
      primary: AppColors.primaryPurple,
      secondary: AppColors.vibrantPink,
      surface: Colors.white,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: const Color(0xFFFAF7FD),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        foregroundColor: AppColors.textPrimary,
        titleTextStyle: TextStyle(
          color: AppColors.textPrimary,
          fontSize: 20,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.3,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.borderLight),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.borderLight),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.vibrantPink, width: 1.6),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primaryPurple,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: Colors.white,
        indicatorColor: AppColors.vibrantPink.withOpacity(0.14),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            color: isSelected ? AppColors.primaryPurple : AppColors.textSecondary,
          );
        }),
      ),
    );
  }
}
