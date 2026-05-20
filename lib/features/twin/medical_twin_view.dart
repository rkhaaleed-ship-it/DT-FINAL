import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../core/clinical/twin_body_frame.dart';
import '../../core/clinical/twin_organ_hotspot.dart';
import '../../core/clinical/twin_organ_labels.dart';
import '../../core/clinical/twin_risk_palette.dart';
import '../../core/widgets/pulsing_indicator.dart';
import '../../data/ckm_repository.dart';
import '../../data/patient_data_helpers.dart';
import '../../features/patient/patient_brand.dart';
import 'body_gltf_viewer.dart';
import 'twin_organ_detail_sheet.dart';

enum TwinViewMode {
  standard,
  compact,
  overview,
  dashboardRail,
  overviewEmbedded,
  patientBody,
}

/// GLTF body + pulsing organ hotspots driven by twin metrics.
class MedicalTwinView extends StatelessWidget {
  const MedicalTwinView({
    super.key,
    required this.patient,
    this.compact = false,
    this.mode,
    this.hotspots = TwinOrganHotspot.defaultLayout,
    this.onExpand,
  });

  final PatientProfile patient;
  final bool compact;
  final TwinViewMode? mode;
  final List<TwinOrganHotspot> hotspots;
  final VoidCallback? onExpand;

  TwinViewMode get _mode =>
      mode ?? (compact ? TwinViewMode.compact : TwinViewMode.standard);

  bool get _isCompactPulse =>
      _mode == TwinViewMode.compact ||
      _mode == TwinViewMode.overview ||
      _mode == TwinViewMode.dashboardRail ||
      _mode == TwinViewMode.overviewEmbedded;

  bool get _isEmbeddedOverview => _mode == TwinViewMode.overviewEmbedded;

  bool get _isPatientBody => _mode == TwinViewMode.patientBody;

  double? get _fixedHeight => switch (_mode) {
        TwinViewMode.compact => 520,
        TwinViewMode.standard => 620,
        TwinViewMode.overview => 520,
        TwinViewMode.overviewEmbedded => 380,
        TwinViewMode.patientBody => null,
        TwinViewMode.dashboardRail => null,
      };

  @override
  Widget build(BuildContext context) {
    final isFemale = patient.twin.gender.toLowerCase() == 'female';
    final currentGender = isFemale ? PatientGender.female : PatientGender.male;
    final currentGenderColor = TwinStageColors.getAccent(currentGender);

    final twinStack = LayoutBuilder(
      builder: (context, constraints) {
        final size = Size(constraints.maxWidth, constraints.maxHeight);
        return TwinBodyStage(
          gender: currentGender,
          minimal: _isEmbeddedOverview || _isPatientBody,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Positioned.fill(
                child: BodyGltfViewer(
                  key: ValueKey(currentGender),
                  compact: _isCompactPulse,
                  gender: currentGender,
                  enableSciHotspots: hotspots.isEmpty,
                  metrics: patient.twin,
                  egfr: patient.egfr,
                  kidneyFooter:
                      PatientDataHelpers.kidneyFunctionLabel(patient.egfr),
                  perfusionLabel:
                      PatientDataHelpers.perfusionIndex(patient.twin.spo2),
                  heartFooter:
                      PatientDataHelpers.heartVarianceLabel(patient.twin),
                ),
              ),
              for (final spot in hotspots)
                _HotspotLayer(
                  spot: spot,
                  patient: patient,
                  compact: _isCompactPulse,
                  size: size,
                ),
            ],
          ),
        );
      },
    );

    if (_isPatientBody) {
      return ClipRect(
        clipBehavior: Clip.hardEdge,
        child: twinStack,
      );
    }

    if (_isEmbeddedOverview) {
      return SizedBox(
        height: _fixedHeight,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          clipBehavior: Clip.hardEdge,
          child: twinStack,
        ),
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: TwinStageColors.canvasGrayDeep,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: TwinStageColors.hudLine),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.35),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(
              14,
              12,
              10,
              _mode == TwinViewMode.dashboardRail ? 8 : 0,
            ),
            child: Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: TwinStageColors.canvasGray.withValues(alpha: 0.5),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: currentGenderColor.withValues(alpha: 0.4),
                    ),
                  ),
                  child: Icon(
                    LucideIcons.personStanding,
                    size: 17,
                    color: currentGenderColor,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Digital Twin Body'.tr(),
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w900,
                              color: Colors.white,
                            ),
                      ),
                      if (_mode != TwinViewMode.dashboardRail)
                        Text(
                          '${'Drag to rotate · scroll to zoom'.tr()} · ${'Tap a pulse for organ details'.tr()}',
                          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                color: TwinStageColors.accentSoft.withValues(
                                  alpha: 0.75,
                                ),
                                fontWeight: FontWeight.w600,
                              ),
                        ),
                    ],
                  ),
                ),
                if (onExpand != null)
                  IconButton(
                    tooltip: 'Expand twin view'.tr(),
                    visualDensity: VisualDensity.compact,
                    onPressed: onExpand,
                    icon: Icon(
                      LucideIcons.maximize2,
                      size: 18,
                      color: Colors.white.withValues(alpha: 0.85),
                    ),
                  ),
              ],
            ),
          ),
          if (_fixedHeight != null)
            SizedBox(height: _fixedHeight, child: twinStack)
          else
            Expanded(child: twinStack),
        ],
      ),
    );
  }
}

class _HotspotLayer extends StatelessWidget {
  const _HotspotLayer({
    required this.spot,
    required this.patient,
    required this.compact,
    required this.size,
  });

  final TwinOrganHotspot spot;
  final PatientProfile patient;
  final bool compact;
  final Size size;

  @override
  Widget build(BuildContext context) {
    final name = TwinOrganLabels.name(spot.organ);
    final score = spot.riskScore(patient.twin);
    final color = TwinRiskPalette.colorForScore(score);
    final inset = PulsingIndicator.centerInset(compact);
    final anchor = TwinBodyFrame.anchor(spot.vx, spot.vy, size);

    return Positioned(
      left: anchor.dx - inset,
      top: anchor.dy - inset,
      child: PulsingIndicator(
        color: color,
        label: name,
        accessibilityLabel: '$name ${score.clamp(0, 100)}%',
        compact: compact,
        showNameTag: true,
        onTap: () => TwinOrganDetailSheet.show(
          context,
          organ: spot.organ,
          patient: patient,
          score: score,
        ),
      ),
    );
  }
}

/// Full-screen twin explorer.
class MedicalTwinScreen extends StatelessWidget {
  const MedicalTwinScreen({super.key, this.patient});

  final PatientProfile? patient;

  @override
  Widget build(BuildContext context) {
    final p = patient ?? CKMRepository.selectedPatient;
    return Scaffold(
      backgroundColor: TwinStageColors.canvasGrayDeep,
      appBar: AppBar(
        backgroundColor: TwinStageColors.canvasGrayDark,
        foregroundColor: Colors.white,
        title: Text('Digital Twin Body'.tr()),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          MedicalTwinView(patient: p, compact: false),
          const SizedBox(height: 16),
          Text(
            'RISK BREAKDOWN'.tr(),
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  letterSpacing: 1.1,
                  fontWeight: FontWeight.w900,
                  color: TwinStageColors.accentSoft.withValues(alpha: 0.8),
                ),
          ),
          const SizedBox(height: 10),
          _TwinMetricChip(
            label: TwinOrganLabels.name(TwinOrgan.heart),
            score: p.twin.riskCardio,
            organ: TwinOrgan.heart,
            patient: p,
          ),
          _TwinMetricChip(
            label: TwinOrganLabels.name(TwinOrgan.lungs),
            score: TwinOrganHotspot.respiratoryStress(p.twin),
            organ: TwinOrgan.lungs,
            patient: p,
          ),
          _TwinMetricChip(
            label: TwinOrganLabels.name(TwinOrgan.diabetes),
            score: p.twin.riskDiabetes,
            organ: TwinOrgan.diabetes,
            patient: p,
          ),
          _TwinMetricChip(
            label: TwinOrganLabels.name(TwinOrgan.kidneys),
            score: p.twin.riskKidney,
            organ: TwinOrgan.kidneys,
            patient: p,
          ),
        ],
      ),
    );
  }
}

class _TwinMetricChip extends StatelessWidget {
  const _TwinMetricChip({
    required this.label,
    required this.score,
    required this.organ,
    required this.patient,
  });

  final String label;
  final int score;
  final TwinOrgan organ;
  final PatientProfile patient;

  @override
  Widget build(BuildContext context) {
    final color = TwinRiskPalette.colorForScore(score);
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => TwinOrganDetailSheet.show(
          context,
          organ: organ,
          patient: patient,
          score: score,
        ),
        child: Container(
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: TwinStageColors.canvasGrayDark,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: TwinStageColors.hudLine),
          ),
          child: Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  label,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
              ),
              Text(
                '$score%',
                style: TextStyle(
                  fontWeight: FontWeight.w900,
                  color: color,
                ),
              ),
              const SizedBox(width: 6),
              Icon(
                LucideIcons.chevronRight,
                size: 16,
                color: Colors.white.withValues(alpha: 0.4),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Patient-facing digital twin hero on the mobile home screen.
class PatientOwnedTwinSection extends StatelessWidget {
  const PatientOwnedTwinSection({super.key, required this.patient});

  final PatientProfile patient;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'YOUR DIGITAL TWIN'.tr(),
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w900,
              letterSpacing: 1.2,
              color: PatientBrand.textMuted,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Your personalized 3D body — synced with your sensors and vitals'
                .tr(),
            style: const TextStyle(
              fontSize: 12,
              color: PatientBrand.textMuted,
              height: 1.35,
            ),
          ),
          const SizedBox(height: 12),
          MedicalTwinView(
            key: ValueKey('${patient.id}-${patient.twin.gender}'),
            patient: patient,
            compact: true,
            onExpand: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => MedicalTwinScreen(patient: patient),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
