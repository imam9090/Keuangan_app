import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Palet warna aplikasi — nuansa "buku besar keuangan":
/// emerald tua untuk identitas utama, emas untuk tabungan,
/// terracotta untuk pengeluaran/peringatan.
class AppColors {
  AppColors._();

  static const Color primary = Color(0xFF0F6B5C); // emerald tua
  static const Color primaryDark = Color(0xFF0A4A40);
  static const Color primaryLight = Color(0xFFE3F1EE);

  static const Color gold = Color(0xFFC69434); // tabungan
  static const Color goldLight = Color(0xFFF6ECD9);

  static const Color income = Color(0xFF2E8B57); // hijau pemasukan
  static const Color incomeLight = Color(0xFFE4F3E9);

  static const Color expense = Color(0xFFB3492F); // terracotta pengeluaran
  static const Color expenseLight = Color(0xFFFBEAE6);

  static const Color background = Color(0xFFF6F8F7); // putih kehijauan pucat
  static const Color surface = Color(0xFFFFFFFF);

  static const Color textPrimary = Color(0xFF1C2B27);
  static const Color textSecondary = Color(0xFF6B7A76);
  static const Color divider = Color(0xFFE3E8E6);
}

ThemeData buildAppTheme() {
  final base = ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      primary: AppColors.primary,
      secondary: AppColors.gold,
      error: AppColors.expense,
      surface: AppColors.surface,
    ),
    scaffoldBackgroundColor: AppColors.background,
    textTheme: GoogleFonts.plusJakartaSansTextTheme(),
  );

  return base.copyWith(
    appBarTheme: AppBarTheme(
      centerTitle: true,
      backgroundColor: AppColors.background,
      foregroundColor: AppColors.textPrimary,
      elevation: 0,
      titleTextStyle: GoogleFonts.plusJakartaSans(
        color: AppColors.textPrimary,
        fontSize: 19,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.3,
      ),
    ),
    cardTheme: CardThemeData(
      color: AppColors.surface,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: AppColors.divider),
      ),
      margin: EdgeInsets.zero,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(vertical: 14),
        textStyle: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
      ),
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: AppColors.primary,
      foregroundColor: Colors.white,
      extendedTextStyle: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.background,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.divider),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.divider),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.primary, width: 1.6),
      ),
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: SegmentedButton.styleFrom(
        selectedBackgroundColor: AppColors.primary,
        selectedForegroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    ),
    dividerTheme: const DividerThemeData(color: AppColors.divider),
    textTheme: GoogleFonts.plusJakartaSansTextTheme(base.textTheme).apply(
      bodyColor: AppColors.textPrimary,
      displayColor: AppColors.textPrimary,
    ),
  );
}
