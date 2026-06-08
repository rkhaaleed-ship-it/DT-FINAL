import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class CKMColors {
  /// Primary actions / links (Clinic Pro references ≈ #0084FF)
  static const primary = Color(0xFF0084FF);
  static const primaryDark = Color(0xFF0066CC);
  static const primarySoft = Color(0xFFE6F2FF);
  static const primaryGlow = Color(0xFF4DA6FF);
  static const secondary = Color(0xFF09A982);
  static const secondarySoft = Color(0xFFE6FAF4);

  /// Web dashboard canvas (very light, screenshots)
  static const background = Color(0xFFF4F8FC);
  static const backgroundElevated = Color(0xFFFAFCFF);
  static const backgroundTint = Color(0xFFE8F2FC);
  static const foreground = Color(0xFF0A1121);
  static const muted = Color(0xFF6B7280);
  static const mutedLight = Color(0xFF9CA3AF);
  static const border = Color(0xFFE5E7EB);
  static const borderLight = Color(0xFFF1F5F9);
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

/// Premium visual tokens — shadows, gradients, depth (UI only).
abstract final class CKMVisual {
  static const double cardRadius = CKMRadius.lg;
  static const double controlRadius = CKMRadius.md;

  static LinearGradient get primaryGradient => const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [CKMColors.primary, CKMColors.primaryDark],
      );

  static LinearGradient get primarySoftGradient => LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          CKMColors.primarySoft,
          CKMColors.primarySoft.withValues(alpha: 0.55),
        ],
      );

  static LinearGradient get heroHeaderGradient => const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF0A4B84), Color(0xFF0066CC), Color(0xFF0084FF)],
        stops: [0.0, 0.55, 1.0],
      );

  static LinearGradient get dashboardCanvasGradient => const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Color(0xFFEEF5FC),
          Color(0xFFF8FBFE),
          Color(0xFFF0F6FB),
          Color(0xFFF5F9FD),
        ],
        stops: [0.0, 0.35, 0.72, 1.0],
      );

  static LinearGradient get sidebarGradient => const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Color(0xFF0A1121),
          Color(0xFF0F2744),
          Color(0xFF111827),
          Color(0xFF0A1628),
        ],
        stops: [0.0, 0.38, 0.72, 1.0],
      );

  static LinearGradient get mobileCanvasGradient => LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          CKMColors.primarySoft.withValues(alpha: 0.55),
          CKMColors.background,
          const Color(0xFFF6FAFE),
        ],
        stops: const [0.0, 0.28, 1.0],
      );

  static LinearGradient get navBarGradient => LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Colors.white,
          CKMColors.backgroundTint.withValues(alpha: 0.4),
        ],
      );

  static LinearGradient get cardShineGradient => LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Colors.white,
          CKMColors.backgroundTint.withValues(alpha: 0.42),
          CKMColors.primarySoft.withValues(alpha: 0.18),
        ],
        stops: const [0.0, 0.5, 1.0],
      );

  static LinearGradient cardSurfaceGradient(Color tint) => LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Colors.white,
          tint.withValues(alpha: 0.06),
          CKMColors.backgroundTint.withValues(alpha: 0.35),
        ],
        stops: const [0.0, 0.55, 1.0],
      );

  static LinearGradient get sidebarActiveGradient => LinearGradient(
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
        colors: [
          CKMColors.clinicAccentBlue.withValues(alpha: 0.38),
          CKMColors.primaryGlow.withValues(alpha: 0.14),
        ],
      );

  static List<BoxShadow> cardShadow({Color? tint, double elevation = 1}) {
    final base = tint ?? CKMColors.primary;
    return [
      BoxShadow(
        color: CKMColors.foreground.withValues(alpha: 0.03),
        blurRadius: 1,
        offset: const Offset(0, 1),
      ),
      BoxShadow(
        color: base.withValues(alpha: 0.06 + elevation * 0.02),
        blurRadius: 16 + elevation * 6,
        offset: Offset(0, 6 + elevation * 2),
        spreadRadius: -2,
      ),
      BoxShadow(
        color: CKMColors.foreground.withValues(alpha: 0.04),
        blurRadius: 32 + elevation * 8,
        offset: Offset(0, 14 + elevation * 4),
        spreadRadius: -8,
      ),
    ];
  }

  static List<BoxShadow> glowShadow(Color color, {double intensity = 0.22}) => [
        BoxShadow(
          color: color.withValues(alpha: intensity),
          blurRadius: 20,
          offset: const Offset(0, 8),
          spreadRadius: -4,
        ),
      ];

  static Border cardBorder({Color? color, double width = 1}) => Border.all(
        color: color ?? CKMColors.border.withValues(alpha: 0.85),
        width: width,
      );

  static BorderRadius get radiusMd => BorderRadius.circular(CKMRadius.md);
  static BorderRadius get radiusLg => BorderRadius.circular(CKMRadius.lg);
  static BorderRadius get radiusPill => BorderRadius.circular(99);

  /// Rich accent gradient for icons / KPI chips (same brand hues).
  static LinearGradient accentGradient(Color color) {
    if (color == CKMColors.secondary || color == CKMColors.success) {
      return const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF14D4A8), CKMColors.secondary],
      );
    }
    if (color == CKMColors.destructive) {
      return const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFFFF5C72), CKMColors.destructive],
      );
    }
    if (color == CKMColors.warning) {
      return const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFFFBBF24), CKMColors.warning],
      );
    }
    if (color == CKMColors.doctorMobileHeaderBlue) {
      return heroHeaderGradient;
    }
    return LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [CKMColors.primaryGlow, color],
    );
  }

  static LinearGradient softTintGradient(Color color) => LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          color.withValues(alpha: 0.18),
          color.withValues(alpha: 0.06),
        ],
      );

  static LinearGradient metricValueGradient(Color color) => LinearGradient(
        colors: [color, Color.lerp(color, CKMColors.foreground, 0.25)!],
      );

  /// Soft mesh orbs for page canvases (dashboard + mobile + patient).
  static Widget canvasMesh({Color? accent, Color? accent2}) {
    final c = accent ?? CKMColors.primary;
    final c2 = accent2 ?? CKMColors.secondary;
    return IgnorePointer(
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            right: -70,
            top: -50,
            child: _meshOrb(c, 240, 0.13),
          ),
          Positioned(
            left: -50,
            top: 180,
            child: _meshOrb(c2, 200, 0.09),
          ),
          Positioned(
            right: 60,
            bottom: -30,
            child: _meshOrb(c, 170, 0.07),
          ),
          Positioned(
            left: 40,
            bottom: 120,
            child: _meshOrb(
              CKMColors.primaryGlow,
              130,
              0.06,
            ),
          ),
        ],
      ),
    );
  }

  static Widget _meshOrb(Color color, double size, double alpha) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [
            color.withValues(alpha: alpha),
            color.withValues(alpha: 0.0),
          ],
        ),
      ),
    );
  }

  /// Decorative header orbs (mobile + dashboard).
  static Widget headerOrbs({Color? accent}) {
    final c = accent ?? CKMColors.primary;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned(
          right: -30,
          top: -40,
          child: Container(
            width: 140,
            height: 140,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  c.withValues(alpha: 0.22),
                  c.withValues(alpha: 0.0),
                ],
              ),
            ),
          ),
        ),
        Positioned(
          left: -20,
          bottom: -50,
          child: Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  Colors.white.withValues(alpha: 0.12),
                  Colors.white.withValues(alpha: 0.0),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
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
        letterSpacing: -0.8,
      ),
      displayMedium: GoogleFonts.spaceGrotesk(
        fontSize: 24,
        fontWeight: FontWeight.w800,
        color: CKMColors.foreground,
        letterSpacing: -0.5,
      ),
      titleLarge: GoogleFonts.spaceGrotesk(
        fontSize: 20,
        fontWeight: FontWeight.w800,
        color: CKMColors.foreground,
        letterSpacing: -0.35,
        height: 1.15,
      ),
      titleMedium: GoogleFonts.inter(
        fontSize: 15,
        fontWeight: FontWeight.w700,
        color: CKMColors.foreground,
        letterSpacing: -0.15,
        height: 1.25,
      ),
      titleSmall: GoogleFonts.inter(
        fontSize: 13,
        fontWeight: FontWeight.w700,
        color: CKMColors.foreground,
        letterSpacing: -0.05,
      ),
      bodyLarge: GoogleFonts.inter(
        fontSize: 15,
        fontWeight: FontWeight.w500,
        color: CKMColors.foreground,
        height: 1.45,
      ),
      bodyMedium: GoogleFonts.inter(
        fontSize: 13,
        fontWeight: FontWeight.w500,
        color: CKMColors.muted,
        height: 1.4,
      ),
      bodySmall: GoogleFonts.inter(
        fontSize: 12,
        fontWeight: FontWeight.w500,
        color: CKMColors.mutedLight,
        height: 1.35,
      ),
      labelLarge: GoogleFonts.inter(
        fontSize: 13,
        fontWeight: FontWeight.w800,
        letterSpacing: 0.2,
      ),
      labelMedium: GoogleFonts.inter(
        fontSize: 12,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.15,
      ),
      labelSmall: GoogleFonts.inter(
        fontSize: 11,
        fontWeight: FontWeight.w800,
        letterSpacing: 0.35,
      ),
    );

    final shapeMd = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(CKMRadius.md),
    );

    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: CKMColors.background,
      textTheme: textTheme,
      fontFamily: GoogleFonts.inter().fontFamily,
      splashFactory: InkSparkle.splashFactory,
      colorScheme: ColorScheme.light(
        primary: CKMColors.primary,
        onPrimary: Colors.white,
        secondary: CKMColors.secondary,
        onSecondary: Colors.white,
        surface: CKMColors.card,
        onSurface: CKMColors.foreground,
        error: CKMColors.destructive,
        onError: Colors.white,
        outline: CKMColors.border,
        surfaceContainerHighest: CKMColors.backgroundElevated,
      ),
      dividerTheme: const DividerThemeData(
        color: CKMColors.border,
        thickness: 1,
        space: 1,
      ),
      iconTheme: const IconThemeData(
        color: CKMColors.foreground,
        size: 22,
      ),
      appBarTheme: AppBarTheme(
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        backgroundColor: CKMColors.background,
        foregroundColor: CKMColors.foreground,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: textTheme.titleLarge,
      ),
      cardTheme: CardThemeData(
        color: CKMColors.card,
        elevation: 0,
        margin: EdgeInsets.zero,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(CKMRadius.lg),
          side: BorderSide(color: CKMColors.border.withValues(alpha: 0.9)),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: CKMColors.primary,
          foregroundColor: Colors.white,
          elevation: 0,
          shadowColor: CKMColors.primary.withValues(alpha: 0.35),
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 15),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(CKMRadius.md),
          ),
          textStyle: textTheme.labelLarge,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: CKMColors.primary,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: shapeMd,
          textStyle: textTheme.labelLarge,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: CKMColors.foreground,
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
          side: BorderSide(color: CKMColors.border.withValues(alpha: 0.95)),
          shape: shapeMd,
          textStyle: textTheme.labelLarge?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: CKMColors.primary,
          textStyle: textTheme.labelLarge?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        hintStyle: textTheme.bodyMedium?.copyWith(color: CKMColors.mutedLight),
        labelStyle: textTheme.labelMedium?.copyWith(color: CKMColors.muted),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 15,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(CKMRadius.md),
          borderSide: BorderSide(color: CKMColors.border.withValues(alpha: 0.95)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(CKMRadius.md),
          borderSide: BorderSide(color: CKMColors.border.withValues(alpha: 0.95)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(CKMRadius.md),
          borderSide: const BorderSide(color: CKMColors.primary, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(CKMRadius.md),
          borderSide: BorderSide(
            color: CKMColors.destructive.withValues(alpha: 0.65),
          ),
        ),
      ),
      dropdownMenuTheme: DropdownMenuThemeData(
        textStyle: textTheme.bodyLarge,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: CKMColors.primarySoft,
        labelStyle: textTheme.labelSmall!.copyWith(color: CKMColors.primary),
        side: BorderSide(color: CKMColors.primary.withValues(alpha: 0.2)),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(99),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        elevation: 8,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(CKMRadius.md),
        ),
        contentTextStyle: textTheme.labelLarge?.copyWith(color: Colors.white),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: Colors.white,
        elevation: 12,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(CKMRadius.lg),
        ),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(CKMRadius.lg)),
        ),
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: CKMColors.primary,
        linearTrackColor: CKMColors.primarySoft,
      ),
      scrollbarTheme: ScrollbarThemeData(
        radius: const Radius.circular(8),
        thickness: WidgetStateProperty.all(5),
        thumbColor: WidgetStateProperty.all(
          CKMColors.primary.withValues(alpha: 0.35),
        ),
      ),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: CupertinoPageTransitionsBuilder(),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.windows: FadeUpwardsPageTransitionsBuilder(),
          TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.linux: FadeUpwardsPageTransitionsBuilder(),
        },
      ),
    );
  }
}
