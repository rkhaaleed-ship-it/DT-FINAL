import '../../data/ckm_repository.dart';
import '../api/ckm_drug_parser.dart';

/// Clinician-facing warnings derived from patient twin + proposed drugs.
class ClinicalWarning {
  const ClinicalWarning({
    required this.message,
    this.severity = ClinicalWarningSeverity.moderate,
  });

  final String message;
  final ClinicalWarningSeverity severity;
}

enum ClinicalWarningSeverity { info, moderate, critical }

abstract final class ClinicalWarnings {
  static List<ClinicalWarning> forPatient(PatientProfile p) {
    final warnings = <ClinicalWarning>[];
    final t = p.twin;

    final bp = p.bp.split('/');
    final sys = int.tryParse(bp.isNotEmpty ? bp.first.trim() : '') ?? 0;
    final dia = bp.length > 1 ? int.tryParse(bp[1].trim()) ?? 0 : 0;
    if (sys >= 180 || dia >= 120) {
      warnings.add(
        const ClinicalWarning(
          message: 'Critical blood pressure detected. Patient may require urgent clinical review.',
          severity: ClinicalWarningSeverity.critical,
        ),
      );
    } else if (sys >= 140 || dia >= 90) {
      warnings.add(
        const ClinicalWarning(
          message: 'Elevated blood pressure — verify targets before treatment changes.',
          severity: ClinicalWarningSeverity.moderate,
        ),
      );
    }

    if (t.spo2 > 0 && t.spo2 < 92) {
      warnings.add(
        const ClinicalWarning(
          message: 'Low SpO₂ detected. Consider respiratory and perfusion assessment.',
          severity: ClinicalWarningSeverity.critical,
        ),
      );
    }

    if (t.glucoseMgDl < 54) {
      warnings.add(
        const ClinicalWarning(
          message: 'Blood glucose is critically low. Verify sensor readings and hypoglycemia protocol.',
          severity: ClinicalWarningSeverity.critical,
        ),
      );
    } else if (t.glucoseMgDl > 300) {
      warnings.add(
        const ClinicalWarning(
          message: 'Blood glucose value appears outside the safe clinical range.',
          severity: ClinicalWarningSeverity.critical,
        ),
      );
    } else if (t.glucoseMgDl > 180) {
      warnings.add(
        const ClinicalWarning(
          message: 'Hyperglycemia detected — align glycemic therapy with CKM stage.',
          severity: ClinicalWarningSeverity.moderate,
        ),
      );
    }

    if (t.heartRateBpm > 120) {
      warnings.add(
        const ClinicalWarning(
          message: 'Tachycardia detected — review cardiac status before acute drug titration.',
          severity: ClinicalWarningSeverity.moderate,
        ),
      );
    } else if (t.heartRateBpm > 0 && t.heartRateBpm < 45) {
      warnings.add(
        const ClinicalWarning(
          message: 'Bradycardia detected — verify rhythm and contributing medications.',
          severity: ClinicalWarningSeverity.moderate,
        ),
      );
    }

    if (t.overallRiskScore >= 75) {
      warnings.add(
        ClinicalWarning(
          message:
              'Severe CKM risk (${t.overallRiskScore}%) — intensify monitoring after regimen changes.',
          severity: ClinicalWarningSeverity.critical,
        ),
      );
    }

    if (p.egfr < 30) {
      warnings.add(
        const ClinicalWarning(
          message: 'Advanced CKD (eGFR < 30) — dose-adjust renally cleared agents.',
          severity: ClinicalWarningSeverity.critical,
        ),
      );
    }

    return warnings;
  }

  static List<ClinicalWarning> forDrugRegimen(List<String> drugs) {
    if (drugs.length < 2) return const [];

    final lower = drugs.map((d) => d.toLowerCase()).toList();
    final warnings = <ClinicalWarning>[];

    final hasAce = lower.any((d) => d.contains('losartan') || d.contains('lisinopril'));
    final hasKSparing = lower.any((d) => d.contains('spironolactone') || d.contains('eplerenone'));
    if (hasAce && hasKSparing) {
      warnings.add(
        const ClinicalWarning(
          message: 'Potential drug interaction: RAAS blocker with potassium-sparing agent — monitor K⁺.',
          severity: ClinicalWarningSeverity.critical,
        ),
      );
    }

    final acuteCount = drugs.where(CkmDrugParser.isAcuteDrug).length;
    if (acuteCount >= 2) {
      warnings.add(
        const ClinicalWarning(
          message:
              'Multiple acute-acting agents selected — review hemodynamic trajectory closely.',
          severity: ClinicalWarningSeverity.moderate,
        ),
      );
    }

    return warnings;
  }
}
