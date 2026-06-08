import 'dart:math' as math;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../app/app_routes.dart';
import '../../core/navigation/ckm_nav.dart';
import '../../core/widgets/pro_widgets.dart';
import 'patient_brand.dart';

/// Bottom tabs: Home, Body, Risk, Meds, Settings — order must match [patientTabRoutes].
const patientTabRoutes = <String>[
  AppRoutes.patientHome,
  AppRoutes.patientBody,
  AppRoutes.patientRisk,
  AppRoutes.patientTreatment,
  AppRoutes.patientSettings,
];

class PatientBottomNav extends StatelessWidget {
  const PatientBottomNav({super.key, required this.activeIndex});

  final int activeIndex;

  static final _items = <(String, IconData)>[
    ('Home', LucideIcons.home),
    ('Body', LucideIcons.personStanding),
    ('Risk', LucideIcons.alertTriangle),
    ('Meds', LucideIcons.pill),
    ('Settings', LucideIcons.settings),
  ];

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: Container(
        decoration: BoxDecoration(
          gradient: PatientBrand.navBarGradient,
          border: Border(
            top: BorderSide(
              color: PatientBrand.headerTeal.withValues(alpha: 0.18),
              width: 0.5,
            ),
          ),
          boxShadow: [
            BoxShadow(
              color: PatientBrand.headerTeal.withValues(alpha: 0.1),
              blurRadius: 18,
              offset: const Offset(0, -6),
              spreadRadius: -4,
            ),
          ],
        ),
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: SafeArea(
          top: false,
          child: Row(
            children: [
              for (var i = 0; i < _items.length; i++)
                Expanded(
                  child: InkWell(
                    onTap: () {
                      if (i == activeIndex) return;
                      Navigator.pushNamedAndRemoveUntil(
                        context,
                        patientTabRoutes[i],
                        (route) => false,
                      );
                    },
                    child: Semantics(
                      label: _items[i].$1.tr(),
                      button: true,
                      selected: i == activeIndex,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            _items[i].$2,
                            size: 22,
                            color: i == activeIndex
                                ? PatientBrand.navActive
                                : PatientBrand.navInactive,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            _items[i].$1.tr(),
                            style: TextStyle(
                              fontSize: 9,
                              fontWeight: FontWeight.w800,
                              color: i == activeIndex
                                  ? PatientBrand.navActive
                                  : PatientBrand.navInactive,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Container(
                            height: 3,
                            width: 28,
                            decoration: BoxDecoration(
                              gradient: i == activeIndex
                                  ? const LinearGradient(
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                      colors: [
                                        Color(0xFFCCFBF1),
                                        Color(0xFF99F6E4),
                                      ],
                                    )
                                  : null,
                              color:
                                  i == activeIndex ? null : Colors.transparent,
                              borderRadius: BorderRadius.circular(99),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Shell for tabbed patient screens: optional app header + scrollable body + bottom nav.
class PatientScaffold extends StatelessWidget {
  const PatientScaffold({
    super.key,
    required this.body,
    required this.currentTab,
    this.title,
    this.showBack = true,
    this.onBack,
    this.trailing,
    this.floatingActionButton,
    this.headerBackgroundColor,
  });

  final Widget body;
  final int currentTab;
  final String? title;
  final bool showBack;
  final VoidCallback? onBack;
  final Widget? trailing;
  final Widget? floatingActionButton;
  final Color? headerBackgroundColor;

  @override
  Widget build(BuildContext context) {
    final isDarkHeader = headerBackgroundColor != null;
    return Scaffold(
      backgroundColor: PatientBrand.surface,
      floatingActionButton: floatingActionButton,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (title != null)
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: isDarkHeader
                    ? PatientBrand.headerGradient
                    : const LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Colors.white, Color(0xFFF0F7F5)],
                      ),
              ),
              child: SafeArea(
                bottom: false,
                child: AppScreenHeader(
                  title: title!,
                  showBack: showBack,
                  dark: isDarkHeader,
                  onBack: onBack ??
                      () => ckmPopOrNamed(context, AppRoutes.patientHome),
                  trailing: trailing,
                ),
              ),
            ),
          Expanded(
            child: GradientCanvas(
              gradient: PatientBrand.canvasGradient,
              meshAccent: PatientBrand.headerTeal,
              meshAccent2: PatientBrand.loginAccent,
              child: body,
            ),
          ),
        ],
      ),
      bottomNavigationBar: PatientBottomNav(activeIndex: currentTab),
    );
  }
}

class PatientRiskDonut extends StatelessWidget {
  const PatientRiskDonut({
    super.key,
    required this.score,
    required this.maxScore,
    this.compact = false,
  });

  final int score;
  final int maxScore;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final t = (score / maxScore).clamp(0.0, 1.0);
    final tier = PatientRiskVisual.tier(score);
    final size = compact ? 92.0 : 132.0;
    final stroke = compact ? 9.0 : 11.0;
    final fontSize = compact ? 26.0 : 34.0;

    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: tier.glow.withValues(alpha: 0.14),
                  blurRadius: compact ? 10 : 16,
                  spreadRadius: 0,
                ),
              ],
            ),
            child: CustomPaint(
              size: Size(size, size),
              painter: _DonutPainter(
                progress: t,
                stroke: stroke,
                arcStart: tier.primary,
                arcEnd: tier.deep,
              ),
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '$score',
                style: TextStyle(
                  fontSize: fontSize,
                  fontWeight: FontWeight.w800,
                  height: 1,
                  letterSpacing: -1.2,
                  color: tier.deep,
                ),
              ),
              if (!compact) ...[
                const SizedBox(height: 2),
                Text(
                  '/ $maxScore',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: PatientBrand.textMuted.withValues(alpha: 0.85),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _DonutPainter extends CustomPainter {
  _DonutPainter({
    required this.progress,
    required this.stroke,
    required this.arcStart,
    required this.arcEnd,
  });

  final double progress;
  final double stroke;
  final Color arcStart;
  final Color arcEnd;

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    final r = size.shortestSide / 2;
    final radius = r - stroke / 2;
    final rect = Rect.fromCircle(center: c, radius: radius);

    final track = Paint()
      ..color = PatientBrand.riskTrack
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(c, radius, track);

    if (progress <= 0) return;

    const start = -math.pi / 2;
    final sweep = 2 * math.pi * progress;

    final glow = Paint()
      ..color = arcStart.withValues(alpha: 0.16)
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke + 4
      ..strokeCap = StrokeCap.round
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);
    canvas.drawArc(rect, start, sweep, false, glow);

    final arc = Paint()
      ..shader = SweepGradient(
        startAngle: start,
        endAngle: start + sweep,
        colors: [arcStart, arcEnd, arcStart],
        stops: const [0.0, 0.72, 1.0],
        transform: GradientRotation(start),
      ).createShader(rect)
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect, start, sweep, false, arc);
  }

  @override
  bool shouldRepaint(covariant _DonutPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.arcStart != arcStart ||
        oldDelegate.arcEnd != arcEnd;
  }
}

/// Premium horizontal risk bar used on the patient Risk tab.
class PatientRiskBarRow extends StatelessWidget {
  const PatientRiskBarRow({
    super.key,
    required this.label,
    required this.score,
    required this.color,
    this.icon,
  });

  final String label;
  final int score;
  final Color color;
  final IconData? icon;

  static IconData _iconFor(String label) {
    final l = label.toLowerCase();
    if (l.contains('cardio') || l.contains('قلب')) {
      return LucideIcons.heartPulse;
    }
    if (l.contains('kidney') || l.contains('كلى')) {
      return LucideIcons.droplets;
    }
    if (l.contains('metabolic') || l.contains('استقلاب')) {
      return LucideIcons.flame;
    }
    if (l.contains('diabetes') || l.contains('سكري')) {
      return LucideIcons.activity;
    }
    return LucideIcons.circleDot;
  }

  @override
  Widget build(BuildContext context) {
    final t = (score / 100.0).clamp(0.0, 1.0);
    final (primary, deep) = PatientRiskVisual.barGradient(color);
    final ico = icon ?? _iconFor(label);

    return Container(
      padding: const EdgeInsets.fromLTRB(12, 11, 12, 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: primary.withValues(alpha: 0.22)),
        boxShadow: [
          BoxShadow(
            color: primary.withValues(alpha: 0.08),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      primary.withValues(alpha: 0.2),
                      deep.withValues(alpha: 0.1),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(11),
                  border: Border.all(color: primary.withValues(alpha: 0.25)),
                ),
                child: Icon(ico, size: 16, color: deep),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  label,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    color: PatientBrand.textPrimary,
                    fontSize: 13.5,
                    letterSpacing: -0.1,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                  color: primary.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(99),
                  border: Border.all(color: primary.withValues(alpha: 0.28)),
                ),
                child: Text(
                  '$score',
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    color: deep,
                    fontSize: 12,
                  ),
                ),
              ),
              Text(
                '/100',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: PatientBrand.textMuted.withValues(alpha: 0.75),
                  fontSize: 11,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          LayoutBuilder(
            builder: (context, constraints) {
              final barW = constraints.maxWidth;
              final fillW = barW * t;
              return Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    height: 10,
                    decoration: BoxDecoration(
                      color: PatientBrand.riskTrack,
                      borderRadius: BorderRadius.circular(99),
                      border: Border.all(
                        color: const Color(0xFFE2E8F0),
                        width: 0.5,
                      ),
                    ),
                  ),
                  Positioned(
                    left: 0,
                    top: 0,
                    width: fillW.clamp(10.0, barW),
                    child: Container(
                      height: 10,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [primary, deep],
                        ),
                        borderRadius: BorderRadius.circular(99),
                        boxShadow: [
                          BoxShadow(
                            color: primary.withValues(alpha: 0.2),
                            blurRadius: 4,
                            offset: const Offset(0, 1),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (t > 0.04)
                    Positioned(
                      left: (fillW - 5).clamp(0.0, barW - 10),
                      top: 1,
                      child: Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          border: Border.all(color: deep, width: 1.5),
                          boxShadow: [
                            BoxShadow(
                              color: primary.withValues(alpha: 0.15),
                              blurRadius: 3,
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class PatientSectionLabel extends StatelessWidget {
  const PatientSectionLabel(this.text, {super.key, this.trailing});

  final String text;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10, top: 4),
      child: Row(
        children: [
          Text(
            text,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.1,
              color: PatientBrand.textMuted,
            ),
          ),
          if (trailing != null) ...[const Spacer(), trailing!],
        ],
      ),
    );
  }
}

class ModerateRiskPill extends StatelessWidget {
  const ModerateRiskPill({super.key});

  @override
  Widget build(BuildContext context) {
    return const PatientRiskTierPill(score: 55);
  }
}

/// Overall risk score 0–100: label + colors for dashboard card.
class PatientRiskTierPill extends StatelessWidget {
  const PatientRiskTierPill({super.key, required this.score});

  final int score;

  @override
  Widget build(BuildContext context) {
    final (String label, Color bg, Color fg, Color border) = switch (score) {
      < 40 => (
        'Lower risk'.tr(),
        const Color(0xFFECFDF5),
        const Color(0xFF047857),
        const Color(0xFF6EE7B7),
      ),
      < 68 => (
        'Moderate risk'.tr(),
        PatientBrand.moderateSoft,
        const Color(0xFFB45309),
        const Color(0xFFFCD34D),
      ),
      _ => (
        'Higher risk'.tr(),
        const Color(0xFFFEF2F2),
        const Color(0xFFB91C1C),
        const Color(0xFFFECACA),
      ),
    };
    final icon = switch (score) {
      < 40 => LucideIcons.shieldCheck,
      < 68 => LucideIcons.alertCircle,
      _ => LucideIcons.alertTriangle,
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            bg,
            Color.lerp(bg, border, 0.35)!,
          ],
        ),
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: border.withValues(alpha: 0.55)),
        boxShadow: [
          BoxShadow(
            color: fg.withValues(alpha: 0.05),
            blurRadius: 6,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: fg),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(
              color: fg,
              fontWeight: FontWeight.w800,
              fontSize: 11,
              letterSpacing: 0.1,
            ),
          ),
        ],
      ),
    );
  }
}
