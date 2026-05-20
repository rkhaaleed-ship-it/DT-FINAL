import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:provider/provider.dart';

import '../../core/clinical/twin_organ_hotspot.dart';
import '../../core/clinical/twin_organ_labels.dart';
import '../../core/clinical/twin_risk_palette.dart';
import '../../core/session/app_state.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/pro_widgets.dart';
import '../../data/ckm_repository.dart';
import 'medical_twin_view.dart';
import 'body_gltf_viewer.dart';

/// Bottom-right 3D twin panel for Live Monitoring tab.
class LiveMonitoringTwinPanel extends StatelessWidget {
  const LiveMonitoringTwinPanel({
    super.key,
    required this.patient,
  });

  final PatientProfile patient;

  @override
  Widget build(BuildContext context) {
    final isFemale = patient.twin.gender.toLowerCase() == 'female';
    final accent = TwinStageColors.getAccent(
      isFemale ? PatientGender.female : PatientGender.male,
    );

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: CKMColors.border),
        boxShadow: [
          BoxShadow(
            color: accent.withValues(alpha: 0.05),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.fromLTRB(14, 12, 10, 10),
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(color: CKMColors.border.withValues(alpha: 0.7)),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 4,
                    height: 36,
                    decoration: BoxDecoration(
                      color: accent,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Icon(LucideIcons.personStanding, size: 18, color: accent),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'DIGITAL TWIN'.tr(),
                          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                letterSpacing: 1.1,
                                fontWeight: FontWeight.w900,
                                color: CKMColors.muted,
                              ),
                        ),
                        Text(
                          patient.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w900,
                              ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Expand twin view'.tr(),
                    visualDensity: VisualDensity.compact,
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => MedicalTwinScreen(patient: patient),
                        ),
                      );
                    },
                    icon: const Icon(LucideIcons.maximize2, size: 17),
                    color: CKMColors.primary,
                  ),
                ],
              ),
            ),
            ClipRect(
              child: MedicalTwinView(
                key: ValueKey('${patient.id}-${patient.twin.gender}'),
                patient: patient,
                mode: TwinViewMode.overviewEmbedded,
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
              child: Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final (label, score) in [
                    (
                      TwinOrganLabels.name(TwinOrgan.heart),
                      patient.twin.riskCardio,
                    ),
                    (
                      TwinOrganLabels.name(TwinOrgan.lungs),
                      TwinOrganHotspot.respiratoryStress(patient.twin),
                    ),
                    (
                      TwinOrganLabels.name(TwinOrgan.diabetes),
                      patient.twin.riskDiabetes,
                    ),
                    (
                      TwinOrganLabels.name(TwinOrgan.kidneys),
                      patient.twin.riskKidney,
                    ),
                  ])
                    _OverviewRiskChip(label: label, score: score),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Persistent right rail: selected patient + interactive 3D digital twin.
class DashboardTwinRail extends StatelessWidget {
  const DashboardTwinRail({super.key, this.width = 380});

  final double width;

  @override
  Widget build(BuildContext context) {
    return Consumer<AppState>(
      builder: (context, app, _) {
        final patient = _patientForRail(app);
        return SizedBox(
          width: width,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ProCard(
                padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
                child: Row(
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: CKMColors.primarySoft,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(
                        LucideIcons.personStanding,
                        size: 18,
                        color: CKMColors.primary,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            patient.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context)
                                .textTheme
                                .titleSmall
                                ?.copyWith(fontWeight: FontWeight.w900),
                          ),
                          Text(
                            '${patient.stage} · ${patient.twin.overallRiskScore}/100',
                            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                  color: CKMColors.muted,
                                  fontWeight: FontWeight.w700,
                                ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Expanded(
                child: MedicalTwinView(
                  key: ValueKey('${patient.id}-${patient.twin.gender}'),
                  patient: patient,
                  mode: TwinViewMode.dashboardRail,
                  onExpand: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => MedicalTwinScreen(patient: patient),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 10),
              _QuickRiskStrip(patientId: patient.id),
            ],
          ),
        );
      },
    );
  }

  PatientProfile _patientForRail(AppState app) {
    final focusId = app.doctorDashboardFocusPatientId;
    if (focusId != null) {
      for (final p in CKMRepository.patients) {
        if (p.id == focusId) return p;
      }
    }
    return CKMRepository.selectedPatient;
  }
}

class _QuickRiskStrip extends StatelessWidget {
  const _QuickRiskStrip({required this.patientId});

  final String patientId;

  @override
  Widget build(BuildContext context) {
    final p = CKMRepository.patients.firstWhere(
      (e) => e.id == patientId,
      orElse: () => CKMRepository.selectedPatient,
    );
    final t = p.twin;
    final items = [
      (TwinOrganLabels.name(TwinOrgan.heart), t.riskCardio),
      (
        TwinOrganLabels.name(TwinOrgan.lungs),
        TwinOrganHotspot.respiratoryStress(t),
      ),
      (TwinOrganLabels.name(TwinOrgan.diabetes), t.riskDiabetes),
      (TwinOrganLabels.name(TwinOrgan.kidneys), t.riskKidney),
    ];
    return ProCard(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: Wrap(
        spacing: 8,
        runSpacing: 6,
        children: [
          for (final (label, score) in items)
            _RiskChip(label: label, score: score),
        ],
      ),
    );
  }
}

class _RiskChip extends StatelessWidget {
  const _RiskChip({required this.label, required this.score});

  final String label;
  final int score;

  @override
  Widget build(BuildContext context) {
    final color = TwinRiskPalette.colorForScore(score);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Text(
        '$label $score%',
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w800,
          color: color,
        ),
      ),
    );
  }
}

/// Overview right column: patient picker + transparent 3D twin (content below stays).
class OverviewTwinColumn extends StatelessWidget {
  const OverviewTwinColumn({super.key});

  static PatientProfile _patientFor(AppState app) {
    final focusId = app.doctorDashboardFocusPatientId;
    if (focusId != null) {
      for (final p in CKMRepository.patients) {
        if (p.id == focusId) return p;
      }
    }
    return CKMRepository.selectedPatient;
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AppState>(
      builder: (context, app, _) {
        final patient = _patientFor(app);
        final isFemale = patient.twin.gender.toLowerCase() == 'female';
        final accent = TwinStageColors.getAccent(
          isFemale ? PatientGender.female : PatientGender.male,
        );

        void selectPatient(PatientProfile p) {
          CKMRepository.selectPatient(p);
          app.focusDoctorDashboardPatient(patientId: p.id);
        }

        final riskScore = patient.twin.overallRiskScore.clamp(0, 100);
        final riskColor = TwinRiskPalette.colorForScore(riskScore);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: CKMColors.border),
                boxShadow: [
                  BoxShadow(
                    color: accent.withValues(alpha: 0.06),
                    blurRadius: 20,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Container(width: 4, color: accent),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(14, 12, 8, 12),
                          child: Row(
                            children: [
                              Container(
                                width: 38,
                                height: 38,
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                    colors: [
                                      accent.withValues(alpha: 0.22),
                                      accent.withValues(alpha: 0.08),
                                    ],
                                  ),
                                  borderRadius: BorderRadius.circular(11),
                                  border: Border.all(
                                    color: accent.withValues(alpha: 0.4),
                                  ),
                                ),
                                child: Icon(
                                  LucideIcons.personStanding,
                                  size: 19,
                                  color: accent,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'ACTIVE DIGITAL TWIN'.tr(),
                                      style: Theme.of(context)
                                          .textTheme
                                          .labelSmall
                                          ?.copyWith(
                                            letterSpacing: 1.2,
                                            fontWeight: FontWeight.w900,
                                            color: CKMColors.muted,
                                          ),
                                    ),
                                    const SizedBox(height: 6),
                                    PopupMenuButton<PatientProfile>(
                                      tooltip: 'Switch patient'.tr(),
                                      offset: const Offset(0, 40),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      onSelected: selectPatient,
                                      itemBuilder: (ctx) => [
                                        for (final p in CKMRepository.patients)
                                          PopupMenuItem(
                                            value: p,
                                            child: Row(
                                              children: [
                                                Expanded(
                                                  child: Text(
                                                    p.name,
                                                    maxLines: 1,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                    style: TextStyle(
                                                      fontWeight: p.id ==
                                                              patient.id
                                                          ? FontWeight.w800
                                                          : FontWeight.w600,
                                                    ),
                                                  ),
                                                ),
                                                if (p.id == patient.id)
                                                  Icon(
                                                    LucideIcons.check,
                                                    size: 16,
                                                    color: accent,
                                                  ),
                                              ],
                                            ),
                                          ),
                                      ],
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 6,
                                        ),
                                        decoration: BoxDecoration(
                                          color: CKMColors.primarySoft
                                              .withValues(alpha: 0.55),
                                          borderRadius:
                                              BorderRadius.circular(10),
                                          border: Border.all(
                                            color: CKMColors.primary
                                                .withValues(alpha: 0.12),
                                          ),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Flexible(
                                              child: Text(
                                                patient.name,
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: Theme.of(context)
                                                    .textTheme
                                                    .titleMedium
                                                    ?.copyWith(
                                                      fontWeight:
                                                          FontWeight.w900,
                                                      color: CKMColors
                                                          .foreground,
                                                    ),
                                              ),
                                            ),
                                            const SizedBox(width: 6),
                                            Icon(
                                              LucideIcons.chevronDown,
                                              size: 16,
                                              color: CKMColors.primary,
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      '${patient.stage} · ${patient.twin.gender}',
                                      style: Theme.of(context)
                                          .textTheme
                                          .labelSmall
                                          ?.copyWith(
                                            color: CKMColors.muted,
                                            fontWeight: FontWeight.w600,
                                          ),
                                    ),
                                  ],
                                ),
                              ),
                              Column(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: riskColor.withValues(alpha: 0.1),
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(
                                        color: riskColor.withValues(alpha: 0.35),
                                      ),
                                    ),
                                    child: Text(
                                      '$riskScore',
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w900,
                                        color: riskColor,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  IconButton(
                                    tooltip: 'Expand twin view'.tr(),
                                    visualDensity: VisualDensity.compact,
                                    padding: EdgeInsets.zero,
                                    constraints: const BoxConstraints(
                                      minWidth: 32,
                                      minHeight: 32,
                                    ),
                                    onPressed: () {
                                      Navigator.of(context).push(
                                        MaterialPageRoute<void>(
                                          builder: (_) => MedicalTwinScreen(
                                            patient: patient,
                                          ),
                                        ),
                                      );
                                    },
                                    icon: const Icon(
                                      LucideIcons.maximize2,
                                      size: 17,
                                    ),
                                    color: CKMColors.primary,
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 6),
            ClipRect(
              child: MedicalTwinView(
                key: ValueKey('${patient.id}-${patient.twin.gender}'),
                patient: patient,
                mode: TwinViewMode.overviewEmbedded,
              ),
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: CKMColors.border),
              ),
              child: Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final (label, score) in [
                    (
                      TwinOrganLabels.name(TwinOrgan.heart),
                      patient.twin.riskCardio,
                    ),
                    (
                      TwinOrganLabels.name(TwinOrgan.lungs),
                      TwinOrganHotspot.respiratoryStress(patient.twin),
                    ),
                    (
                      TwinOrganLabels.name(TwinOrgan.diabetes),
                      patient.twin.riskDiabetes,
                    ),
                    (
                      TwinOrganLabels.name(TwinOrgan.kidneys),
                      patient.twin.riskKidney,
                    ),
                  ])
                    _OverviewRiskChip(label: label, score: score),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _OverviewRiskChip extends StatelessWidget {
  const _OverviewRiskChip({required this.label, required this.score});

  final String label;
  final int score;

  @override
  Widget build(BuildContext context) {
    final color = TwinRiskPalette.colorForScore(score);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.28)),
      ),
      child: Text(
        '$label $score%',
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w800,
          color: color,
        ),
      ),
    );
  }
}

/// Inline twin when the global rail is hidden (narrow screens).
class OverviewTwinSection extends StatelessWidget {
  const OverviewTwinSection({super.key});

  PatientProfile _patientForOverview(AppState app) {
    final focusId = app.doctorDashboardFocusPatientId;
    if (focusId != null) {
      for (final p in CKMRepository.patients) {
        if (p.id == focusId) return p;
      }
    }
    return CKMRepository.selectedPatient;
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AppState>(
      builder: (context, app, _) {
        final patient = _patientForOverview(app);
        return MedicalTwinView(
          patient: patient,
          mode: TwinViewMode.overview,
          onExpand: () {
            Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => MedicalTwinScreen(patient: patient),
              ),
            );
          },
        );
      },
    );
  }
}
