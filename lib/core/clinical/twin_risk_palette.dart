import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Maps twin risk scores (0–100) to clinical traffic-light colors.
abstract final class TwinRiskPalette {
  static Color colorForScore(int score) {
    final s = score.clamp(0, 100);
    if (s >= 70) return const Color(0xFFEF4444);
    if (s >= 40) return const Color(0xFFF59E0B);
    return const Color(0xFF10B981);
  }

  static Color softBackground(int score) {
    return colorForScore(score).withValues(alpha: 0.10);
  }

  static Color glowColor(int score) {
    return colorForScore(score).withValues(alpha: 0.35);
  }

  static String tierLabel(
    int score, {
    required String high,
    required String medium,
    required String low,
  }) {
    final s = score.clamp(0, 100);
    if (s >= 70) return high;
    if (s >= 40) return medium;
    return low;
  }
}
