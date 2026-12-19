import 'package:flutter/material.dart';

/// Kampüs Ring (NÖHÜ Merkez Yerleşke) — Ortak renk paleti.
/// Bu dosya Faz 0 ortak sözleşmesidir; paralel çalışmada değiştirilmemelidir.
class AppColors {
  static const Color navy = Color(0xFF1B365D);
  static const Color teal = Color(0xFF0F766E);
  static const Color tealLight = Color(0xFFCCFBF1);

  // Gerçek kroki hat renkleri
  static const Color entryGreen = Color(0xFF16A34A); // Yeşil Hat — Kampüse Giriş
  static const Color entryGreenBg = Color(0xFFDCFCE7);
  static const Color exitMaroon = Color(0xFF881337); // Bordo Hat — Kampüsten Çıkış
  static const Color exitMaroonBg = Color(0xFFFFE4E6);
  static const Color dolumPurple = Color(0xFF7C3AED); // Eğitim Fak. Tek Dolum Noktası
  static const Color dolumPurpleBg = Color(0xFFEDE9FE);

  // Doluluk renk standardı
  static const Color occupancyLow = Color(0xFF16A34A); // %0–40 Rahat
  static const Color occupancyLowBg = Color(0xFFDCFCE7);
  static const Color occupancyMid = Color(0xFFD97706); // %41–75 Orta
  static const Color occupancyMidBg = Color(0xFFFEF3C7);
  static const Color occupancyHigh = Color(0xFFDC2626); // %76–100 Yoğun
  static const Color occupancyHighBg = Color(0xFFFEE2E2);

  // Yüzeyler
  static const Color surfaceLight = Color(0xFFF1F5F9);
  static const Color surfaceDark = Color(0xFF0F172A);
  static const Color cardDark = Color(0xFF1E293B);
  static const Color mutedText = Color(0xFF64748B);
  static const Color borderLight = Color(0xFFCBD5E1);

  static Color occupancyColor(int percent) {
    if (percent <= 40) return occupancyLow;
    if (percent <= 75) return occupancyMid;
    return occupancyHigh;
  }

  static Color occupancyBgColor(int percent) {
    if (percent <= 40) return occupancyLowBg;
    if (percent <= 75) return occupancyMidBg;
    return occupancyHighBg;
  }
}

class AppTheme {
  static ThemeData get lightTheme {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: AppColors.navy,
      primary: AppColors.navy,
      secondary: AppColors.teal,
      brightness: Brightness.light,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.surfaceLight,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.navy,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: AppColors.borderLight),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: Colors.white,
        indicatorColor: AppColors.tealLight,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            color: isSelected ? AppColors.teal : AppColors.mutedText,
          );
        }),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.borderLight),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.borderLight),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.teal, width: 1.6),
        ),
      ),
    );
  }

  static ThemeData get darkTheme {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: AppColors.teal,
      primary: const Color(0xFF5EEAD4),
      secondary: const Color(0xFF93C5FD),
      brightness: Brightness.dark,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.surfaceDark,
      appBarTheme: const AppBarTheme(
        backgroundColor: Color(0xFF0B1220),
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: AppColors.cardDark,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: Color(0xFF334155)),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: const Color(0xFF0B1220),
        indicatorColor: AppColors.teal.withValues(alpha: 0.35),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.cardDark,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFF334155)),
        ),
      ),
    );
  }
}
