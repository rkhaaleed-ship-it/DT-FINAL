import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../core/clinical/twin_explainability.dart';
import '../../core/clinical/twin_organ_hotspot.dart';
import '../../core/clinical/twin_organ_labels.dart';
import '../../core/clinical/twin_risk_palette.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/pro_widgets.dart';
import '../../data/ckm_repository.dart';

/// Organ drill-down sheet opened from a twin pulse tap.
abstract final class TwinOrganDetailSheet {
  static void show(
    BuildContext context, {
    required TwinOrgan organ,
    required PatientProfile patient,
    required int score,
  }) {
    final title = TwinOrganLabels.name(organ);
    final color = TwinRiskPalette.colorForScore(score);
    final tier = TwinRiskPalette.tierLabel(
      score,
      high: 'High'.tr(),
      medium: 'Medium'.tr(),
      low: 'Low'.tr(),
    );
    final detail = _organDetail(organ, patient);
    final metrics = _organMetrics(organ, patient, score);
    final insights = explainabilityLinesForOrgan(patient, organ);

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.62,
          minChildSize: 0.42,
          maxChildSize: 0.88,
          builder: (context, scrollController) {
            return SingleChildScrollView(
              controller: scrollController,
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: TwinRiskPalette.softBackground(score),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: color.withValues(alpha: 0.35),
                          ),
                        ),
                        child: Icon(
                          _organIcon(organ),
                          color: color,
                          size: 22,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              title,
                              style: Theme.of(ctx)
                                  .textTheme
                                  .titleLarge
                                  ?.copyWith(fontWeight: FontWeight.w900),
                            ),
                            Text(
                              '${'Risk level'.tr()}: $tier',
                              style: Theme.of(ctx)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(
                                    color: CKMColors.muted,
                                    fontWeight: FontWeight.w700,
                                  ),
                            ),
                          ],
                        ),
                      ),
                      PillBadge(label: '$score%', color: color),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _RiskBar(score: score, color: color),
                  const SizedBox(height: 20),
                  Text(
                    'RISK BREAKDOWN'.tr(),
                    style: Theme.of(ctx).textTheme.labelSmall?.copyWith(
                          letterSpacing: 1,
                          fontWeight: FontWeight.w900,
                          color: CKMColors.muted,
                        ),
                  ),
                  const SizedBox(height: 10),
                  ProCard(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 4,
                    ),
                    child: Column(
                      children: [
                        for (var i = 0; i < metrics.length; i++) ...[
                          if (i > 0)
                            const Divider(height: 1, color: CKMColors.border),
                          _MetricRow(
                            label: metrics[i].$1,
                            value: metrics[i].$2,
                            trend: metrics[i].$3,
                            color: color,
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    'AI Twin Summary'.tr(),
                    style: Theme.of(ctx).textTheme.labelSmall?.copyWith(
                          letterSpacing: 1,
                          fontWeight: FontWeight.w900,
                          color: CKMColors.muted,
                        ),
                  ),
                  const SizedBox(height: 10),
                  ProCard(
                    color: const Color(0xFFF8FAFC),
                    child: Text(
                      detail,
                      style: Theme.of(ctx)
                          .textTheme
                          .bodyMedium
                          ?.copyWith(height: 1.5),
                    ),
                  ),
                  const SizedBox(height: 14),
                  for (final line in insights)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            LucideIcons.sparkles,
                            size: 14,
                            color: color.withValues(alpha: 0.85),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              line,
                              style: Theme.of(ctx)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(height: 1.45),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  static IconData _organIcon(TwinOrgan organ) {
    return switch (organ) {
      TwinOrgan.heart => LucideIcons.heart,
      TwinOrgan.diabetes => LucideIcons.activity,
      TwinOrgan.lungs => LucideIcons.wind,
      TwinOrgan.kidneys => LucideIcons.droplets,
    };
  }

  static String _organDetail(TwinOrgan organ, PatientProfile p) {
    final t = p.twin;
    return switch (organ) {
      TwinOrgan.heart => 'Cardiovascular risk is {risk}% with BP {bp} and heart rate {hr} bpm. Elevated load on the heart–kidney axis increases CKM progression risk.'
          .tr(namedArgs: {
        'risk': '${t.riskCardio}',
        'bp': p.bp,
        'hr': '${t.heartRateBpm}',
      }),
      TwinOrgan.diabetes =>
        'Diabetes risk is {risk}% (HbA1c {hba1c}%, glucose {glucose} mg/dL). Glucose drift affects the cardiometabolic and renal axis in CKM.'
            .tr(namedArgs: {
        'risk': '${t.riskDiabetes}',
        'hba1c': '${p.hba1c}',
        'glucose': '${t.glucoseMgDl}',
      }),
      TwinOrgan.lungs =>
        'SpO₂ is {spo2}%. Respiratory stress index {stress}% — oxygenation and cardio load together inform pulmonary reserve in CKM.'
            .tr(namedArgs: {
        'spo2': '${t.spo2}',
        'stress': '${TwinOrganHotspot.respiratoryStress(t)}',
      }),
      TwinOrgan.kidneys =>
        'Renal risk {risk}% with eGFR {egfr}. Kidney reserve modulates BP and glucose targets across the CKM syndrome.'
            .tr(namedArgs: {
        'risk': '${t.riskKidney}',
        'egfr': '${p.egfr}',
      }),
    };
  }

  static List<(String, String, String?)> _organMetrics(
    TwinOrgan organ,
    PatientProfile p,
    int score,
  ) {
    final t = p.twin;
    return switch (organ) {
      TwinOrgan.heart => [
        ('Blood Pressure'.tr(), p.bp, null),
        ('Heart Rate'.tr(), '${t.heartRateBpm} bpm', t.heartRateTrend),
        (TwinOrganLabels.riskLabel(organ), '$score%', null),
      ],
      TwinOrgan.diabetes => [
        ('HbA1c'.tr(), '${p.hba1c}%', null),
        ('Glucose'.tr(), '${t.glucoseMgDl} mg/dL', t.glucoseTrend),
        ('Type 2 Diabetes'.tr(), '${t.riskDiabetes}%', null),
        (TwinOrganLabels.riskLabel(organ), '$score%', null),
      ],
      TwinOrgan.lungs => [
        ('SpO2'.tr(), '${t.spo2}%', t.spo2Trend),
        ('Respiratory stress'.tr(), '${TwinOrganHotspot.respiratoryStress(t)}%', null),
        (TwinOrganLabels.riskLabel(organ), '$score%', null),
      ],
      TwinOrgan.kidneys => [
        ('eGFR'.tr(), '${p.egfr}', null),
        ('Blood Pressure'.tr(), p.bp, null),
        (TwinOrganLabels.riskLabel(organ), '$score%', null),
      ],
    };
  }
}

class _RiskBar extends StatelessWidget {
  const _RiskBar({required this.score, required this.color});

  final int score;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final pct = score.clamp(0, 100) / 100.0;
    return ClipRRect(
      borderRadius: BorderRadius.circular(99),
      child: LinearProgressIndicator(
        value: pct,
        minHeight: 8,
        backgroundColor: CKMColors.border,
        color: color,
      ),
    );
  }
}

class _MetricRow extends StatelessWidget {
  const _MetricRow({
    required this.label,
    required this.value,
    required this.trend,
    required this.color,
  });

  final String label;
  final String value;
  final String? trend;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: CKMColors.muted,
                  ),
            ),
          ),
          Text(
            value,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w900,
                ),
          ),
          if (trend != null) ...[
            const SizedBox(width: 8),
            Text(
              trend!,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: CKMColors.secondary,
                    fontWeight: FontWeight.w800,
                  ),
            ),
          ],
        ],
      ),
    );
  }
}
