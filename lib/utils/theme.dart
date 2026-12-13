import 'package:flutter/material.dart';

import '../models/transaction_model.dart';

/// Palet utama aplikasi: hijau segar + lime ceria.
const Color brandGreen = Color(0xFF89D957);
const Color brandLime = Color(0xFFC9E256);
const Color brandDeep = Color(0xFF2C6E3F);
const Color inkGreen = Color(0xFF1B3B24);
const Color backgroundLight = Color(0xFFF5FBED);
const Color surfaceWhite = Color(0xFFFFFFFF);
const Color successGreen = Color(0xFF2E9E5B);
const Color errorRed = Color(0xFFEF5350);
const Color warningOrange = Color(0xFFF59E0B);
const Color infoBlue = Color(0xFF3B82F6);
const Color accentPurple = Color(0xFF8B5CF6);
const Color textMuted = Color(0xFF64806A);
const Color borderSoft = Color(0xFFE3EEDA);
const Color softGreen = Color(0xFFEAF7DC);

/// Gradasi linier 90 derajat (kiri ke kanan) sesuai identitas aplikasi.
const LinearGradient brandGradient = LinearGradient(
  colors: [brandGreen, brandLime],
  begin: Alignment.centerLeft,
  end: Alignment.centerRight,
);

/// Gradasi diagonal untuk kartu besar agar terlihat lebih hidup.
const LinearGradient brandGradientDiagonal = LinearGradient(
  colors: [brandGreen, brandLime],
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
);

/// Gradasi lembut untuk latar/elemen pendukung.
const LinearGradient softGreenGradient = LinearGradient(
  colors: [Color(0xFFF0FAE3), Color(0xFFF9FDF2)],
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
);

/// Gaya teks nominal uang: tebal dan memakai tabular figures agar rata.
const TextStyle numberTextStyle = TextStyle(
  fontWeight: FontWeight.w800,
  fontFeatures: [FontFeature.tabularFigures()],
  letterSpacing: -0.2,
);

ThemeData buildLightTheme() {
  final colorScheme = ColorScheme.fromSeed(
    seedColor: brandGreen,
    brightness: Brightness.light,
  ).copyWith(
    primary: brandDeep,
    onPrimary: Colors.white,
    secondary: brandLime,
    onSecondary: inkGreen,
    surface: surfaceWhite,
    onSurface: inkGreen,
    error: errorRed,
  );

  final base = ThemeData(useMaterial3: true, colorScheme: colorScheme);

  return base.copyWith(
    scaffoldBackgroundColor: backgroundLight,
    textTheme: base.textTheme
        .apply(bodyColor: inkGreen, displayColor: inkGreen)
        .copyWith(
          headlineSmall: const TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w800,
            color: inkGreen,
            letterSpacing: -0.4,
          ),
          titleLarge: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w800,
            color: inkGreen,
            letterSpacing: -0.2,
          ),
          titleMedium: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: inkGreen,
          ),
          bodyMedium: const TextStyle(
            fontSize: 14,
            height: 1.45,
            color: inkGreen,
          ),
          bodySmall: const TextStyle(
            fontSize: 12,
            height: 1.4,
            color: textMuted,
          ),
        ),
    appBarTheme: const AppBarThemeData(
      backgroundColor: Colors.transparent,
      foregroundColor: inkGreen,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      centerTitle: false,
    ),
    cardTheme: CardThemeData(
      color: surfaceWhite,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      hintStyle: const TextStyle(color: Color(0xFF9AAE9C)),
      labelStyle: const TextStyle(color: textMuted),
      floatingLabelStyle: const TextStyle(color: brandDeep),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: borderSoft),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: borderSoft),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: brandGreen, width: 1.8),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: errorRed),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: errorRed, width: 1.8),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: brandDeep,
        foregroundColor: Colors.white,
        minimumSize: const Size.fromHeight(52),
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: brandDeep,
        textStyle: const TextStyle(fontWeight: FontWeight.w700),
      ),
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: brandDeep,
      foregroundColor: Colors.white,
      elevation: 4,
    ),
    snackBarTheme: const SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: inkGreen,
      contentTextStyle:
          TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
    ),
    dividerTheme: const DividerThemeData(
      color: borderSoft,
      thickness: 1,
      space: 1,
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: surfaceWhite,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
    ),
    progressIndicatorTheme: const ProgressIndicatorThemeData(color: brandDeep),
    iconTheme: const IconThemeData(color: inkGreen),
  );
}

/// Ikon yang mewakili setiap kategori transaksi.
IconData categoryIcon(TransactionCategory category) {
  switch (category) {
    case TransactionCategory.uangSaku:
      return Icons.card_giftcard;
    case TransactionCategory.beasiswa:
      return Icons.school;
    case TransactionCategory.jajan:
      return Icons.fastfood;
    case TransactionCategory.transport:
      return Icons.directions_bus;
    case TransactionCategory.tugasBuku:
      return Icons.menu_book;
    case TransactionCategory.nabung:
      return Icons.savings;
    case TransactionCategory.lainnya:
      return Icons.category;
  }
}

/// Warna aksen yang mewakili setiap kategori transaksi.
Color categoryColor(TransactionCategory category) {
  switch (category) {
    case TransactionCategory.uangSaku:
      return brandDeep;
    case TransactionCategory.beasiswa:
      return infoBlue;
    case TransactionCategory.jajan:
      return warningOrange;
    case TransactionCategory.transport:
      return accentPurple;
    case TransactionCategory.tugasBuku:
      return const Color(0xFF5C6BC0);
    case TransactionCategory.nabung:
      return successGreen;
    case TransactionCategory.lainnya:
      return const Color(0xFF78909C);
  }
}

/// Latar lembut (14% opacity) dari warna aksen kategori.
Color categoryTint(TransactionCategory category) =>
    categoryColor(category).withValues(alpha: 0.14);
