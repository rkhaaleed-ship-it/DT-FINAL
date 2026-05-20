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
