import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class CKMColors {
  /// Primary actions / links (Clinic Pro references ≈ #0084FF)
  static const primary = Color(0xFF0084FF);
  static const primaryDark = Color(0xFF0066CC);
  static const primarySoft = Color(0xFFE6F2FF);
  static const secondary = Color(0xFF09A982);
  static const secondarySoft = Color(0xFFE6FAF4);

  /// Web dashboard canvas (very light, screenshots)
  static const background = Color(0xFFF5F7FA);
  static const foreground = Color(0xFF0A1121);
  static const muted = Color(0xFF6B7280);
  static const border = Color(0xFFE5E7EB);
  static const destructive = Color(0xFFFF2D45);
  static const destructiveSoft = Color(0xFFFFECEF);
  static const warning = Color(0xFFF59E0B);
  static const warningSoft = Color(0xFFFFF8E5);
  static const success = Color(0xFF10C783);

  /// Left sidebar & dark CTAs (≈ #0A1121)
  static const dashboardNavy = Color(0xFF0A1121);
  static const dashboardPanel = Color(0xFF1E293B);
  static const card = Colors.white;

  /// Active nav pill highlight (same family as primary)
  static const clinicAccentBlue = Color(0xFF0084FF);
  static const clinicRegisterButton = Color(0xFF0A1121);

  /// **Doctor mobile** — deep royal header + white canvas (product reference).
  static const doctorMobileHeaderBlue = Color(0xFF0A4B84);
  static const doctorMobileHeaderSubtitle = Color(0xFFACD0FA);
  static const doctorMobileCanvas = Color(0xFFFFFFFF);
  static const doctorMobileActionIcon = Color(0xFF1E6FD9);
  /// Teal/green: cohort delta, search accent, "low" risk.
  static const doctorMobileTeal = Color(0xFF0D9488);
  static const doctorMobileSuccessGreen = Color(0xFF0D9488);
  static const doctorMobileSectionTitle = Color(0xFF0A3A6A);
  static const doctorMobileSectionSubtitle = Color(0xFFEA580C);
  static const doctorMobileViewAllBg = Color(0xFFDCE9FA);
  static const doctorMobileViewAllFg = Color(0xFF0A4B84);
  static const doctorMobileAlertRed = Color(0xFFDC2626);
  static const doctorMobileNotificationRed = Color(0xFFEF4444);
  /// Risk list: teal = stable/low, amber = needs attention.
  static const doctorMobileRiskLow = Color(0xFF0D9488);
  static const doctorMobileRiskMedium = Color(0xFFF59E0B);
  static const Color doctorMobileCardBorder = Color(0xFFE2E8F0);
  /// Glass stat chips on the blue header.
  static const Color doctorMobileGlassCard = Color(0x40FFFFFF);
  static const Color doctorMobileGlassBorder = Color(0x59FFFFFF);
}

class CKMRadius {
  static const sm = 10.0;
  static const md = 16.0;
  static const lg = 22.0;
  static const xl = 34.0;
}

class CKMSpacing {
  static const xs = 6.0;
  static const sm = 10.0;
  static const md = 16.0;
  static const lg = 24.0;
  static const xl = 32.0;
}

class CKMTheme {
  static ThemeData get light {
    final textTheme = GoogleFonts.interTextTheme().copyWith(
      displayLarge: GoogleFonts.spaceGrotesk(
        fontSize: 34,
        fontWeight: FontWeight.w800,
        color: CKMColors.foreground,
        height: 1.05,
      ),
      displayMedium: GoogleFonts.spaceGrotesk(
        fontSize: 24,
        fontWeight: FontWeight.w800,
        color: CKMColors.foreground,
      ),
      titleLarge: GoogleFonts.spaceGrotesk(
        fontSize: 19,
        fontWeight: FontWeight.w800,
        color: CKMColors.foreground,
      ),
      titleMedium: GoogleFonts.inter(
        fontSize: 15,
        fontWeight: FontWeight.w700,
        color: CKMColors.foreground,
      ),
      bodyLarge: GoogleFonts.inter(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        color: CKMColors.foreground,
      ),
      bodyMedium: GoogleFonts.inter(
        fontSize: 12,
        color: CKMColors.muted,
        height: 1.32,
      ),
      labelLarge: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w800),
    );

    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: CKMColors.background,
      textTheme: textTheme,
      colorScheme: const ColorScheme.light(
        primary: CKMColors.primary,
        secondary: CKMColors.secondary,
        surface: CKMColors.card,
        error: CKMColors.destructive,
        onPrimary: Colors.white,
        onSecondary: Colors.white,
        onSurface: CKMColors.foreground,
      ),
      appBarTheme: AppBarTheme(
        elevation: 0,
        centerTitle: false,
        backgroundColor: CKMColors.background,
        foregroundColor: CKMColors.foreground,
        titleTextStyle: textTheme.titleLarge,
      ),
      cardTheme: CardThemeData(
        color: CKMColors.card,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(CKMRadius.lg),
          side: const BorderSide(color: CKMColors.border),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: CKMColors.primary,
          foregroundColor: Colors.white,
          elevation: 8,
          shadowColor: CKMColors.primary.withValues(alpha: .28),
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 15),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(CKMRadius.md),
          ),
          textStyle: textTheme.labelLarge,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        hintStyle: textTheme.bodyMedium,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(CKMRadius.md),
          borderSide: const BorderSide(color: CKMColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(CKMRadius.md),
          borderSide: const BorderSide(color: CKMColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(CKMRadius.md),
          borderSide: const BorderSide(color: CKMColors.primary, width: 1.5),
        ),
      ),
    );
  }
}
