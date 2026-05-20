import 'package:easy_localization/easy_localization.dart';

/// Clinical abbreviations and drug names kept in English across locales.
abstract final class MedicalTerms {
  static const ckm = 'CKM';
  static const ckd = 'CKD';
  static const htn = 'HTN';
  static const dm = 'DM';
  static const hba1c = 'HbA1c';
  static const egfr = 'eGFR';
  static const spo2 = 'SpO₂';
  static const cvd = 'CVD';
  static const sglt2 = 'SGLT2';
  static const glp1 = 'GLP-1';
  static const mgDl = 'mg/dL';
  static const mmHg = 'mmHg';
  static const bpm = 'bpm';
}

/// UI label + fixed medical unit (unit stays untranslated).
String labeledUnit(String labelKey, String unit) => '${labelKey.tr()} ($unit)';
