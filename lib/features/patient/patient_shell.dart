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
      color: Colors.white,
      child: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(
            top: BorderSide(color: PatientBrand.cardBorder, width: 0.5),
          ),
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
                              color: i == activeIndex
                                  ? PatientBrand.navActive
                                  : Colors.transparent,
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
            ColoredBox(
              color: headerBackgroundColor ?? PatientBrand.surface,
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
          Expanded(child: body),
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
  });

  final int score;
  final int maxScore;

  @override
  Widget build(BuildContext context) {
    final t = score / maxScore;
    return SizedBox(
      width: 100,
      height: 100,
      child: CustomPaint(
        painter: _DonutPainter(progress: t),
        child: Center(
          child: Text(
            '$score',
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w800,
              color: PatientBrand.textPrimary,
            ),
          ),
        ),
      ),
    );
  }
}

class _DonutPainter extends CustomPainter {
  _DonutPainter({required this.progress});

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    final r = size.shortestSide / 2;
    const stroke = 9.0;

    final track = Paint()
      ..color = const Color(0xFFE5E7EB)
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;

    final arc = Paint()
      ..color = PatientBrand.moderateAmber
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(c, r - stroke / 2, track);

    const start = -3.14159 / 2;
    final sweep = 2 * 3.14159 * progress;
    canvas.drawArc(
      Rect.fromCircle(center: c, radius: r - stroke / 2),
      start,
      sweep,
      false,
      arc,
    );
  }

  @override
  bool shouldRepaint(covariant _DonutPainter oldDelegate) {
    return oldDelegate.progress != progress;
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
        const Color(0xFFC2410C),
        PatientBrand.moderateAmber,
      ),
      _ => (
        'Higher risk'.tr(),
        const Color(0xFFFFF1F2),
        const Color(0xFFB91C1C),
        const Color(0xFFFECACA),
      ),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: border.withValues(alpha: .45)),
      ),
      child: Text(
        label,
        style: TextStyle(color: fg, fontWeight: FontWeight.w800, fontSize: 11),
      ),
    );
  }
}
