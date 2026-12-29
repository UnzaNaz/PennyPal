import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// v4 palette — magenta + royal blue is now the CORE identity color
/// (used for primary, icons, focus states, links, gradients) instead of
/// being limited to buttons. Lavender is gone. Baby pink and matte gold
/// remain as warm/money accent colors layered on top.
class AppColors {
  static const Color magenta = Color(0xFFE0219C);
  static const Color royalBlue = Color(0xFF3B3FE0);

  static const Color primary = magenta;
  static const Color primaryDark = Color(0xFF2A2EB0); // deep blue-violet, gradient/shadow stop
  static const Color secondary = royalBlue;

  static const Color blush = Color(0xFFFFC2D1); // baby pink accent
  static const Color blushSoft = Color(0xFFFFF0F4);

  static const Color gold = Color(0xFFD9B463); // matte gold, coin motif
  static const Color goldSoft = Color(0xFFFBF1DD);

  static const Color rose = Color(0xFFE38AA0); // expenses/danger
  static const Color roseSoft = Color(0xFFFCE9EE);
  static const Color coral = rose; // alias — older screens reference AppColors.coral

  static const Color background = Color(0xFFFDFBFF); // near-white canvas; color comes from decor blobs
  static const Color surface = Colors.white;
  static const Color textPrimary = Color(0xFF241C38);
  static const Color textSecondary = Color(0xFF8A7D9E);

  static const Color danger = rose;
  static const Color success = primary;
  static const Color warning = gold;
}

class AppGradients {
  /// The app-wide signature gradient — used for buttons, the balance
  /// card, the logo badge, and anywhere else a "hero" element needs color.
  static const LinearGradient primary = LinearGradient(
    colors: [AppColors.magenta, AppColors.primaryDark],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  /// Alias kept so GradientButton's default param name stays readable.
  static const LinearGradient button = primary;

  static const LinearGradient gold = LinearGradient(
    colors: [Color(0xFFF3D998), AppColors.gold],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient blush = LinearGradient(
    colors: [AppColors.blush, Color(0xFFFFA6C1)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // pasting new code here
  static const LinearGradient rose = LinearGradient(
    colors: [AppColors.rose, Color(0xFFB5486A)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

}

class AppRadius {
  static const double sm = 10;
  static const double md = 18;
  static const double lg = 28;
  static const double pill = 100;
}

class AppSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
}

class AppTheme {
  static ThemeData get lightTheme {
    final base = ThemeData.light();
    return base.copyWith(
      scaffoldBackgroundColor: AppColors.background,
      colorScheme: base.colorScheme.copyWith(
        primary: AppColors.primary,
        secondary: AppColors.royalBlue,
        tertiary: AppColors.gold,
        error: AppColors.rose,
      ),
      textTheme: GoogleFonts.poppinsTextTheme(base.textTheme).copyWith(
        headlineMedium: GoogleFonts.poppins(
          fontSize: 26,
          fontWeight: FontWeight.w700,
          color: AppColors.textPrimary,
          letterSpacing: -0.5,
        ),
        titleLarge: GoogleFonts.poppins(
          fontSize: 18,
          fontWeight: FontWeight.w600,
          color: AppColors.textPrimary,
        ),
        bodyMedium: GoogleFonts.poppins(
          fontSize: 14,
          color: AppColors.textSecondary,
          height: 1.4,
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        iconTheme: const IconThemeData(color: AppColors.textPrimary),
        titleTextStyle: GoogleFonts.poppins(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: AppColors.textPrimary,
        ),
      ),
      cardTheme: CardThemeData(
        color: AppColors.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
        margin: EdgeInsets.zero,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          minimumSize: const Size(double.infinity, 54),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.pill),
          ),
          textStyle: GoogleFonts.poppins(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
          elevation: 0,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.blushSoft.withOpacity(0.6),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.md,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: const BorderSide(color: AppColors.magenta, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: const BorderSide(color: AppColors.rose),
        ),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: Colors.white,
        selectedItemColor: AppColors.primary,
        unselectedItemColor: AppColors.textSecondary,
        type: BottomNavigationBarType.fixed,
        showUnselectedLabels: true,
        elevation: 8,
      ),
    );
  }
}
