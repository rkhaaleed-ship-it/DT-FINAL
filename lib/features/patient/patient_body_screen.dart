import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:provider/provider.dart';

import '../../app/app_routes.dart';
import '../../core/session/live_vitals_controller.dart';
import '../../core/widgets/connection_status_pill.dart';
import '../../data/clinical_data.dart';
import '../../core/widgets/pro_widgets.dart';
import '../../core/clinical/twin_organ_hotspot.dart';
import '../../core/clinical/twin_organ_labels.dart';
import '../../core/clinical/twin_risk_palette.dart';
import '../../data/ckm_repository.dart';
import '../../data/patient_twin_metrics.dart';
import '../twin/medical_twin_view.dart';
import '../twin/twin_organ_detail_sheet.dart';
import 'patient_brand.dart';
import 'patient_vitals_section.dart';
import 'patient_shell.dart';

/// Patient Body tab — 3D digital twin (doctor-style model) + regional CKM cards.
class PatientBodyScreen extends StatefulWidget {
  const PatientBodyScreen({super.key});

  @override
  State<PatientBodyScreen> createState() => _PatientBodyScreenState();
}

class _PatientBodyScreenState extends State<PatientBodyScreen> {
  bool _vitalsMode = false;

  static const _organs = [
    TwinOrgan.lungs,
    TwinOrgan.heart,
    TwinOrgan.diabetes,
    TwinOrgan.kidneys,
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context
          .read<LiveVitalsController>()
          .attach(patient: ClinicalData.selectedPatient);
    });
  }

  @override
  Widget build(BuildContext context) {
    final p = ClinicalData.selectedPatient;
    final t = p.twin;
    final stageNum = p.stage.replaceAll(RegExp(r'[^0-9]'), '');
    final overallRisk = t.overallRiskScore.clamp(0, 100);

    return Scaffold(
      backgroundColor: PatientBrand.surface,
      body: Column(
        children: [
          _BodyHeroHeader(
            patientName: p.name,
            overallRisk: overallRisk,
            onSettings: () =>
                Navigator.pushNamed(context, AppRoutes.patientSettings),
            onExpandTwin: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => MedicalTwinScreen(patient: p),
                ),
              );
            },
          ),
          Expanded(
            child: GradientCanvas(
              gradient: PatientBrand.canvasGradient,
              meshAccent: PatientBrand.headerTeal,
              meshAccent2: PatientBrand.loginAccent,
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _BodyStatsStrip(
                    age: p.age,
                    weightKg: t.weightKg,
                    stageLabel: stageNum.isEmpty
                        ? p.stage
                        : '${'CKM Stage'.tr()} $stageNum',
                  ),
                  const SizedBox(height: 18),
                  const PatientVitalsCompactStrip(),
                  const SizedBox(height: 20),
                  Text(
                    'CKM Risk By Body Region'.tr(),
                    style: const TextStyle(
                      color: PatientBrand.textPrimary,
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                      height: 1.25,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Tap any region to learn more'.tr(),
                    style: const TextStyle(
                      color: PatientBrand.textMuted,
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      height: 1.35,
                    ),
                  ),
                  const SizedBox(height: 14),
                  MedicalTwinView(
                    key: ValueKey('${p.id}-${t.gender}'),
                    patient: p,
                    compact: true,
                    onExpand: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => MedicalTwinScreen(patient: p),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'YOUR BODY REGIONS'.tr(),
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.1,
                      color: PatientBrand.textMuted,
                    ),
                  ),
                  const SizedBox(height: 10),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final wide = constraints.maxWidth >= 520;
                      return GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: wide ? 4 : 2,
                          mainAxisSpacing: 10,
                          crossAxisSpacing: 10,
                          childAspectRatio: wide ? 1.15 : 1.05,
                        ),
                        itemCount: _organs.length,
                        itemBuilder: (context, i) => _BodyRegionCard(
                          organ: _organs[i],
                          patient: p,
                          vitalsMode: _vitalsMode,
                          onTap: () {
                            final organ = _organs[i];
                            final score = switch (organ) {
                              TwinOrgan.heart => p.twin.riskCardio,
                              TwinOrgan.lungs =>
                                TwinOrganHotspot.respiratoryStress(p.twin),
                              TwinOrgan.diabetes => p.twin.riskDiabetes,
                              TwinOrgan.kidneys => p.twin.riskKidney,
                            };
                            TwinOrganDetailSheet.show(
                              context,
                              organ: organ,
                              patient: p,
                              score: score,
                            );
                          },
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 14),
                  _ModeToggle(
                    vitalsMode: _vitalsMode,
                    onChanged: (v) => setState(() => _vitalsMode = v),
                  ),
                  const SizedBox(height: 24),
                  const PatientGlucoseChartSection(),
                  const SizedBox(height: 16),
                ],
              ),
            ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: const PatientBottomNav(activeIndex: 1),
    );
  }
}

class _BodyHeroHeader extends StatelessWidget {
  const _BodyHeroHeader({
    required this.patientName,
    required this.overallRisk,
    required this.onSettings,
    required this.onExpandTwin,
  });

  final String patientName;
  final int overallRisk;
  final VoidCallback onSettings;
  final VoidCallback onExpandTwin;

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    final riskColor = TwinRiskPalette.colorForScore(overallRisk);

    return Container(
      padding: EdgeInsets.fromLTRB(18, top + 10, 12, 16),
      decoration: BoxDecoration(
        gradient: PatientBrand.headerGradient,
        boxShadow: [
          BoxShadow(
            color: PatientBrand.headerTeal.withValues(alpha: 0.3),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.22),
                  ),
                ),
                child: const Icon(
                  LucideIcons.personStanding,
                  color: Colors.white,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'RAQIB Body'.tr(),
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.82),
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.8,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      patientName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ],
                ),
              ),
              _ConnectedPill(),
              IconButton(
                onPressed: onExpandTwin,
                tooltip: 'Expand twin view'.tr(),
                icon: const Icon(
                  LucideIcons.maximize2,
                  color: Colors.white,
                  size: 20,
                ),
              ),
              IconButton(
                onPressed: onSettings,
                tooltip: 'Settings'.tr(),
                icon: Icon(
                  LucideIcons.settings,
                  color: Colors.white.withValues(alpha: 0.9),
                  size: 20,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.white.withValues(alpha: 0.18)),
            ),
            child: Row(
              children: [
                Icon(
                  LucideIcons.activity,
                  size: 16,
                  color: Colors.white.withValues(alpha: 0.85),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Your personalized 3D body — synced with your sensors'
                        .tr(),
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.88),
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      height: 1.35,
                    ),
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: riskColor.withValues(alpha: 0.22),
                    borderRadius: BorderRadius.circular(99),
                    border: Border.all(color: riskColor.withValues(alpha: 0.5)),
                  ),
                  child: Text(
                    '$overallRisk%',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w900,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ConnectedPill extends StatelessWidget {
  const _ConnectedPill();

  @override
  Widget build(BuildContext context) {
    final state = context.watch<LiveVitalsController>().connection;
    return Padding(
      padding: const EdgeInsetsDirectional.only(end: 4),
      child: ConnectionStatusPill(
        state: state,
        liveLabel: 'LIVE',
        connectedLabel: 'Connected',
      ),
    );
  }
}

class _BodyStatsStrip extends StatelessWidget {
  const _BodyStatsStrip({
    required this.age,
    required this.weightKg,
    required this.stageLabel,
  });

  final int age;
  final double weightKg;
  final String stageLabel;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: PatientBrand.cardBorder),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: IntrinsicHeight(
        child: Row(
          children: [
            _StatCell(value: '$age', label: 'Age'.tr()),
            _StatDivider(),
            _StatCell(
              value: weightKg.toStringAsFixed(0),
              label: 'kg'.tr(),
            ),
            _StatDivider(),
            Expanded(
              child: _StatCell(
                value: stageLabel,
                label: 'CKM'.tr(),
                compact: true,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatDivider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      margin: const EdgeInsets.symmetric(vertical: 6),
      color: PatientBrand.cardBorder,
    );
  }
}

class _StatCell extends StatelessWidget {
  const _StatCell({
    required this.value,
    required this.label,
    this.compact = false,
  });

  final String value;
  final String label;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      flex: compact ? 2 : 1,
      child: Column(
        children: [
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: PatientBrand.textPrimary,
              fontSize: compact ? 14 : 20,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: PatientBrand.textMuted,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _BodyRegionCard extends StatelessWidget {
  const _BodyRegionCard({
    required this.organ,
    required this.patient,
    required this.vitalsMode,
    required this.onTap,
  });

  final TwinOrgan organ;
  final PatientProfile patient;
  final bool vitalsMode;
  final VoidCallback onTap;

  IconData get _icon => switch (organ) {
        TwinOrgan.heart => LucideIcons.heart,
        TwinOrgan.lungs => LucideIcons.wind,
        TwinOrgan.diabetes => LucideIcons.droplet,
        TwinOrgan.kidneys => LucideIcons.filter,
      };

  @override
  Widget build(BuildContext context) {
    final t = patient.twin;
    final label = TwinOrganLabels.name(organ);
    final score = switch (organ) {
      TwinOrgan.heart => t.riskCardio,
      TwinOrgan.lungs => TwinOrganHotspot.respiratoryStress(t),
      TwinOrgan.diabetes => t.riskDiabetes,
      TwinOrgan.kidneys => t.riskKidney,
    };

    final (String value, String unit, String status, Color statusColor) =
        vitalsMode ? _vitalsFor(organ, t, patient) : _riskFor(score);

    return Semantics(
      button: true,
      label: '$label $value$unit $status',
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Container(
            padding: const EdgeInsets.fromLTRB(12, 11, 12, 10),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: statusColor.withValues(alpha: 0.28),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.06),
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        color: statusColor.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(_icon, size: 15, color: statusColor),
                    ),
                    const Spacer(),
                    Icon(
                      LucideIcons.chevronRight,
                      size: 16,
                      color: PatientBrand.textMuted.withValues(alpha: 0.65),
                    ),
                  ],
                ),
                const Spacer(),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: PatientBrand.textMuted,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                RichText(
                  text: TextSpan(
                    style: const TextStyle(
                      color: PatientBrand.textPrimary,
                      fontWeight: FontWeight.w900,
                      fontSize: 22,
                      height: 1.1,
                    ),
                    children: [
                      TextSpan(text: value),
                      if (unit.isNotEmpty)
                        TextSpan(
                          text: ' $unit',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: PatientBrand.textMuted,
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(99),
                  ),
                  child: Text(
                    status,
                    style: TextStyle(
                      color: statusColor,
                      fontSize: 10,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  (String, String, String, Color) _riskFor(int score) {
    final color = TwinRiskPalette.colorForScore(score);
    final status = score < 40
        ? 'Standard'.tr()
        : score < 65
            ? 'Watch'.tr()
            : 'High'.tr();
    return ('$score', '%', status, color);
  }

  (String, String, String, Color) _vitalsFor(
    TwinOrgan organ,
    PatientTwinMetrics t,
    PatientProfile p,
  ) {
    return switch (organ) {
      TwinOrgan.heart => (
          '${t.heartRateBpm}',
          'bpm',
          _vitalStatus(t.heartRateBpm, low: 50, high: 100),
          _vitalColor(t.heartRateBpm, low: 50, high: 100),
        ),
      TwinOrgan.lungs => (
          '${t.spo2}',
          '%',
          t.spo2 >= 95 ? 'Standard'.tr() : 'Watch'.tr(),
          t.spo2 >= 95
              ? PatientBrand.navActive
              : PatientBrand.moderateAmber,
        ),
      TwinOrgan.diabetes => (
          '${t.glucoseMgDl}',
          'mg/dL',
          t.glucoseMgDl <= 140 ? 'Standard'.tr() : 'High'.tr(),
          t.glucoseMgDl <= 140
              ? PatientBrand.navActive
              : const Color(0xFFE11D48),
        ),
      TwinOrgan.kidneys => (
          '${p.egfr}',
          'eGFR',
          p.egfr >= 60 ? 'Standard'.tr() : 'Watch'.tr(),
          p.egfr >= 60
              ? PatientBrand.navActive
              : PatientBrand.moderateAmber,
        ),
    };
  }

  String _vitalStatus(int v, {required int low, required int high}) {
    if (v >= low && v <= high) return 'Standard'.tr();
    if (v > high) return 'High'.tr();
    return 'Watch'.tr();
  }

  Color _vitalColor(int v, {required int low, required int high}) {
    if (v >= low && v <= high) return PatientBrand.navActive;
    if (v > high) return const Color(0xFFE11D48);
    return PatientBrand.moderateAmber;
  }
}

class _ModeToggle extends StatelessWidget {
  const _ModeToggle({required this.vitalsMode, required this.onChanged});

  final bool vitalsMode;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 50,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: PatientBrand.cardBorder),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: LayoutBuilder(
        builder: (context, c) {
          final half = (c.maxWidth - 8) / 2;
          return Stack(
            children: [
              AnimatedPositionedDirectional(
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOutCubic,
                start: vitalsMode ? half : 0,
                top: 0,
                bottom: 0,
                width: half,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: PatientBrand.loginAccent,
                    borderRadius: BorderRadius.circular(99),
                    boxShadow: [
                      BoxShadow(
                        color: PatientBrand.loginAccent.withValues(alpha: 0.35),
                        blurRadius: 10,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                ),
              ),
              Row(
                children: [
                  Expanded(
                    child: _ToggleSegment(
                      label: 'Risk %'.tr(),
                      selected: !vitalsMode,
                      onTap: () => onChanged(false),
                    ),
                  ),
                  Expanded(
                    child: _ToggleSegment(
                      label: 'Live Vitals'.tr(),
                      selected: vitalsMode,
                      onTap: () => onChanged(true),
                    ),
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}

class _ToggleSegment extends StatelessWidget {
  const _ToggleSegment({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(99),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              color: selected ? Colors.white : PatientBrand.textMuted,
              fontWeight: FontWeight.w900,
              fontSize: 13,
            ),
          ),
        ),
      ),
    );
  }
}
