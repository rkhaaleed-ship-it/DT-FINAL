import 'package:easy_localization/easy_localization.dart';

import '../../data/ckm_repository.dart';
import 'twin_organ_hotspot.dart';

/// Two short lines for “why” the twin risk looks this way (mock rules → API later).
List<String> explainabilityLinesFor(PatientProfile p) {
  final t = p.twin;
  final lines = <String>[];
  if (p.hba1c > 7.5) {
    lines.add(
      'HbA1c ${p.hba1c}% is above target — adds metabolic load with BP ${p.bp}.',
    );
  } else {
    lines.add(
      'Glycemia in range; main drivers are BP ${p.bp} and eGFR ${p.egfr}.',
    );
  }
  if (p.egfr < 45) {
    lines.add(
      'eGFR ${p.egfr} limits kidney reserve — risk rises when glucose/BP are suboptimal.',
    );
  } else {
    lines.add(
      'eGFR ${p.egfr} still offers room to align BP and glucose to protect kidney/cardio axis.',
    );
  }
  if (lines.length < 2) {
    lines.add(
      'Scores: cardio ${t.riskCardio}, kidney ${t.riskKidney}, metabolism ${t.riskMetabolic}, diabetes ${t.riskDiabetes}.',
    );
  }
  return lines.take(2).toList();
}

/// Organ-specific insight bullets for the detail sheet.
List<String> explainabilityLinesForOrgan(
  PatientProfile p,
  TwinOrgan organ,
) {
  final t = p.twin;
  return switch (organ) {
    TwinOrgan.heart => [
      'BP {bp} with cardiovascular risk {risk}% — heart–kidney axis load.'.tr(
        namedArgs: {'bp': p.bp, 'risk': '${t.riskCardio}'},
      ),
      'Heart rate {hr} bpm ({trend}).'.tr(
        namedArgs: {
          'hr': '${t.heartRateBpm}',
          'trend': t.heartRateTrend,
        },
      ),
    ],
    TwinOrgan.diabetes => [
      'Diabetes risk {risk}% — HbA1c {hba1c}%, glucose {glucose} mg/dL.'.tr(
        namedArgs: {
          'risk': '${t.riskDiabetes}',
          'hba1c': '${p.hba1c}',
          'glucose': '${t.glucoseMgDl}',
        },
      ),
      'Diabetes score {diabetes}% with metabolic load {metabolic}%.'.tr(
        namedArgs: {
          'diabetes': '${t.riskDiabetes}',
          'metabolic': '${t.riskMetabolic}',
        },
      ),
    ],
    TwinOrgan.lungs => [
      'SpO₂ {spo2}% ({trend}) — oxygenation reserve.'.tr(
        namedArgs: {'spo2': '${t.spo2}', 'trend': t.spo2Trend},
      ),
      'Respiratory stress {stress}% with cardiac load {cardio}%.'.tr(
        namedArgs: {
          'stress': '${TwinOrganHotspot.respiratoryStress(t)}',
          'cardio': '${t.riskCardio}',
        },
      ),
    ],
    TwinOrgan.kidneys => [
      'eGFR {egfr} — renal risk {risk}%.'.tr(
        namedArgs: {'egfr': '${p.egfr}', 'risk': '${t.riskKidney}'},
      ),
      p.egfr < 45
          ? 'Reduced reserve — align BP and glucose to protect kidneys.'.tr()
          : 'Kidney reserve supports current BP and glucose targets.'.tr(),
    ],
  };
}

/// AI confidence badge — higher when overall risk is lower and data is complete.
int aiConfidencePercentFor(PatientProfile p) {
  final stableBoost = p.isStable ? 6 : 0;
  final base = (100 - p.twin.overallRiskScore * 0.12).round();
  return (base + stableBoost).clamp(82, 98);
}

String aiDiagnosisSummaryFor(PatientProfile p) {
  final stageNum = p.stage.replaceAll(RegExp(r'[^0-9]'), '');
  final t = p.twin;
  final drivers = <String>[];
  if (p.hba1c >= 6.5) drivers.add('Type 2 Diabetes');
  if (int.tryParse(p.bp.split('/').first.trim()) != null &&
      int.parse(p.bp.split('/').first.trim()) >= 130) {
    drivers.add('Hypertension');
  }
  if (p.egfr < 60) drivers.add('CKD progression');
  final driverText = drivers.isEmpty
      ? 'metabolic and cardiovascular overlap'
      : drivers.join(', ');
  return 'CKM Syndrome ${stageNum.isEmpty ? '—' : stageNum} — '
      '$driverText with cardio risk ${t.riskCardio}% and renal risk ${t.riskKidney}%.';
}

class AiComplicationInsight {
  const AiComplicationInsight({
    required this.title,
    required this.body,
    required this.severityHigh,
  });

  final String title;
  final String body;
  final bool severityHigh;
}

List<AiComplicationInsight> aiComplicationsFor(PatientProfile p) {
  final t = p.twin;
  return [
    AiComplicationInsight(
      title: 'Heart',
      body: t.riskCardio >= 60
          ? 'Elevated CVD load (${t.riskCardio}%) with BP ${p.bp} — heart–kidney axis under strain.'
          : 'Cardiovascular risk ${t.riskCardio}% — monitor BP ${p.bp} and metabolic drivers.',
      severityHigh: t.riskCardio >= 60,
    ),
    AiComplicationInsight(
      title: 'Kidneys',
      body: p.egfr < 45
          ? 'eGFR ${p.egfr} suggests advanced CKD risk (${t.riskKidney}%) — progression likely within 12 months without intervention.'
          : 'Renal reserve eGFR ${p.egfr} — kidney risk ${t.riskKidney}% tied to BP and glycemic control.',
      severityHigh: p.egfr < 45 || t.riskKidney >= 55,
    ),
    AiComplicationInsight(
      title: 'Metabolic',
      body: p.hba1c >= 7.0
          ? 'HbA1c ${p.hba1c}% above target — metabolic risk ${t.riskMetabolic}% amplifies CKD/CVD progression.'
          : 'Glycemia HbA1c ${p.hba1c}% within range — metabolic score ${t.riskMetabolic}% still influences twin trajectory.',
      severityHigh: p.hba1c >= 7.0,
    ),
  ];
}

class AiProjectionMetric {
  const AiProjectionMetric({
    required this.label,
    required this.valuePct,
    required this.delta,
  });

  final String label;
  final int valuePct;
  final String delta;
}

List<AiProjectionMetric> aiProjectionsFor(PatientProfile p) {
  final t = p.twin;
  String delta(int v) => v >= 50 ? '+${(v * 0.12).round()}%' : '+${(v * 0.06).round()}%';
  return [
    AiProjectionMetric(
      label: 'Glycemic Instability',
      valuePct: t.riskMetabolic.clamp(18, 92),
      delta: delta(t.riskMetabolic),
    ),
    AiProjectionMetric(
      label: 'Cardiac Stress Index',
      valuePct: t.riskCardio.clamp(12, 88),
      delta: delta(t.riskCardio),
    ),
    AiProjectionMetric(
      label: 'Renal Decline Risk',
      valuePct: t.riskKidney.clamp(15, 90),
      delta: delta(t.riskKidney),
    ),
  ];
}

String aiForesightFor(PatientProfile p) {
  if (p.hba1c >= 8.0) {
    return 'HbA1c may exceed ${(p.hba1c + 0.8).toStringAsFixed(1)}% within 6 months without SGLT2i/GLP-1 intensification.';
  }
  if (p.egfr < 45) {
    return 'eGFR could fall below 30 mL/min within 18 months if BP stays at ${p.bp} without ACEi/ARB optimization.';
  }
  if (p.twin.riskCardio >= 65) {
    return '10-year CVD probability remains ${p.twin.riskCardio}% — prioritize BP ${p.bp} and statin adherence.';
  }
  return 'Twin trajectory stable — maintain HbA1c ${p.hba1c}% and eGFR ${p.egfr} with current care plan.';
}

class AiCorrelationMetric {
  const AiCorrelationMetric({required this.label, required this.valuePct});

  final String label;
  final int valuePct;
}

List<AiCorrelationMetric> aiCorrelationsFor(PatientProfile p) {
  final t = p.twin;
  return [
    AiCorrelationMetric(
      label: 'Diabetes <> CKD',
      valuePct: ((t.riskDiabetes + t.riskKidney) / 2).round().clamp(28, 95),
    ),
    AiCorrelationMetric(
      label: 'Hypertension <> CVD',
      valuePct: t.riskCardio.clamp(22, 92),
    ),
    AiCorrelationMetric(
      label: 'Metabolic <> CKD',
      valuePct: ((t.riskMetabolic + t.riskKidney) / 2).round().clamp(20, 90),
    ),
  ];
}
