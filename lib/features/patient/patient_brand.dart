import 'package:flutter/material.dart';

/// Visual tokens for the **patient** mobile app (reference UI: teal header, soft cards).
abstract final class PatientBrand {
  static const headerTeal = Color(0xFF006D5B);
  static const headerTealDeep = Color(0xFF005A4F);
  static const loginAccent = Color(0xFF26A69A);
  static const navActive = Color(0xFF0D9488);
  static const navInactive = Color(0xFF94A3B8);
  static const surface = Color(0xFFF5F7FA);
  static const cardBorder = Color(0xFFE5E7EB);
  static const textPrimary = Color(0xFF111827);
  static const textMuted = Color(0xFF6B7280);
  static const blueAccent = Color(0xFF2563EB);
  static const moderateAmber = Color(0xFFF59E0B);
  static const moderateSoft = Color(0xFFFFFBEB);
  static const triadPinkBg = Color(0xFFFFF1F2);
  static const triadPinkBorder = Color(0xFFFFE4E6);
  static const outlookBlueBg = Color(0xFFF0F7FF);
  static const outlookBlueBorder = Color(0xFFE1F0FF);
  static const lifestyleMint = Color(0xFFE0F2F1);

  static const canvasGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFFE4F3F1),
      Color(0xFFF5F7FA),
      Color(0xFFEEF2F7),
      Color(0xFFF8FAFC),
    ],
    stops: [0.0, 0.38, 0.72, 1.0],
  );

  static const headerGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFF004D43),
      Color(0xFF006D5B),
      Color(0xFF0D9488),
      Color(0xFF2DD4BF),
    ],
    stops: [0.0, 0.35, 0.72, 1.0],
  );

  static const navBarGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      Colors.white,
      Color(0xFFE8F5F3),
    ],
  );

  // Risk gauge & breakdown — clear clinical semantics (green / amber / red)
  static const riskLow = Color(0xFF10B981);
  static const riskLowDeep = Color(0xFF059669);
  static const riskModerate = Color(0xFFF59E0B);
  static const riskModerateDeep = Color(0xFFD97706);
  static const riskHigh = Color(0xFFEF4444);
  static const riskHighDeep = Color(0xFFDC2626);
  static const riskCardio = Color(0xFFE11D48);
  static const riskCardioDeep = Color(0xFFBE123C);
  static const riskKidney = Color(0xFFF59E0B);
  static const riskKidneyDeep = Color(0xFFEA580C);
  static const riskDiabetes = Color(0xFF3B82F6);
  static const riskDiabetesDeep = Color(0xFF2563EB);
  static const riskTrack = Color(0xFFE5E7EB);
}

/// Score-tier colors for gauges, pills, and risk cards (visual only).
abstract final class PatientRiskVisual {
  static ({
    Color primary,
    Color deep,
    Color softBg,
    Color border,
    Color glow,
  })
  tier(int score) {
    if (score < 40) {
      return (
        primary: PatientBrand.riskLow,
        deep: PatientBrand.riskLowDeep,
        softBg: const Color(0xFFECFDF5),
        border: const Color(0xFF6EE7B7),
        glow: PatientBrand.riskLow,
      );
    }
    if (score < 68) {
      return (
        primary: PatientBrand.riskModerate,
        deep: PatientBrand.riskModerateDeep,
        softBg: PatientBrand.moderateSoft,
        border: const Color(0xFFFCD34D),
        glow: PatientBrand.riskModerate,
      );
    }
    return (
      primary: PatientBrand.riskHigh,
      deep: PatientBrand.riskHighDeep,
      softBg: const Color(0xFFFEF2F2),
      border: const Color(0xFFFECACA),
      glow: PatientBrand.riskHigh,
    );
  }

  static (Color primary, Color deep) barGradient(Color base) {
    if (base == PatientBrand.riskCardio ||
        base == PatientBrand.riskHigh ||
        base == const Color(0xFFE11D48)) {
      return (PatientBrand.riskCardio, PatientBrand.riskCardioDeep);
    }
    if (base == PatientBrand.riskDiabetes ||
        base == PatientBrand.blueAccent ||
        base == const Color(0xFF2563EB)) {
      return (PatientBrand.riskDiabetes, PatientBrand.riskDiabetesDeep);
    }
    if (base == PatientBrand.riskKidney ||
        base == PatientBrand.moderateAmber ||
        base == const Color(0xFFF59E0B)) {
      return (PatientBrand.riskKidney, PatientBrand.riskKidneyDeep);
    }
    return (base, Color.lerp(base, Colors.black, 0.12)!);
  }
}
