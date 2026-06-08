import 'package:flutter/material.dart';

import 'ckm_clinical_schema.dart';

/// Doctor clinical snapshot sent to Firebase / Azure (no vitals_12h from Flutter).
class CkmPatientSnapshot {
  const CkmPatientSnapshot({
    required this.patientId,
    required this.displayName,
    required this.mrn,
    required this.age,
    required this.gender,
    required this.heightCm,
    required this.weightKg,
    required this.egfr,
    required this.ckmStage,
    required this.ldl,
    required this.triglycerides,
    required this.smokingStatus,
    required this.currentMedications,
    required this.allergies,
    required this.contactPhone,
    required this.labs,
    required this.vitals,
    required this.history,
    this.onInsulin = false,
    this.onOralHypoglycemic = false,
    this.onAceArb = false,
  });

  final String patientId;
  final String displayName;
  final String mrn;
  final int age;
  final String gender;
  final double heightCm;
  final double weightKg;
  final int egfr;
  final String ckmStage;
  final String ldl;
  final String triglycerides;
  final String smokingStatus;
  final String currentMedications;
  final String allergies;
  final String contactPhone;
  final Map<String, String> labs;
  final Map<String, String> vitals;
  final Map<String, String> history;
  final bool onInsulin;
  final bool onOralHypoglycemic;
  final bool onAceArb;

  Map<String, dynamic> toFirebaseJson() => {
        ...toApiJson(),
        'display_name': displayName,
        'mrn': mrn,
        'ldl': ldl,
        'triglycerides': triglycerides,
        'smoking_status': smokingStatus,
        'current_medications': currentMedications,
        'allergies': allergies,
        'contact_phone': contactPhone,
        'history': history,
        'updated_at': DateTime.now().toUtc().toIso8601String(),
      };

  /// Payload for POST /api/snapshot (SQL ingestion).
  Map<String, dynamic> toApiJson() {
    final bp = vitals['bp'] ?? '';
    final bpParts = bp.split('/');
    final sbp = bpParts.isNotEmpty ? bpParts.first.trim() : '';
    final dbp = bpParts.length > 1 ? bpParts[1].trim() : '';

    final apiLabs = <String, dynamic>{};
    for (final f in ckmLaboratoryFields) {
      final v = labs[f.key];
      if (v != null && v.isNotEmpty) {
        apiLabs['lab_${f.key}'] = _parseNum(v) ?? v;
      }
    }

    return {
      'patient_id': patientId,
      'full_name': displayName,
      'age': age,
      'gender': gender,
      'height': heightCm,
      'weight': weightKg,
      'has_hypertension': hxTriToFlag(history['htn'] ?? history['has_hypertension']),
      'has_diabetes': hxTriToFlag(history['dm'] ?? history['has_diabetes']),
      'has_ckd': hxTriToFlag(history['ckd'] ?? history['has_ckd']),
      'on_dialysis': hxTriToFlag(history['dialysis'] ?? history['on_dialysis']),
      'vital_sbp': _parseNum(sbp),
      'vital_dbp': _parseNum(dbp),
      'vital_heart_rate': _parseNum(vitals['heartRate']),
      'vital_spo2': _parseNum(vitals['spo2']),
      'vital_resp_rate': _parseNum(vitals['rr']),
      'vital_temp_c': _parseNum(vitals['temperature']),
      'vital_blood_glucose': _parseNum(vitals['glucose']),
      'egfr': egfr,
      'ckm_stage': ckmStage,
      'on_insulin': onInsulin ? 1 : 0,
      'on_oral_hypoglycemic': onOralHypoglycemic ? 1 : 0,
      'on_ace_arb': onAceArb ? 1 : 0,
      ...apiLabs,
    };
  }

  /// `patient_static` subset for simulation backend.
  Map<String, dynamic> toPatientStatic() => {
        'age': age,
        'has_diabetes': hxTriToFlag(history['dm'] ?? history['has_diabetes']),
        'has_hypertension': hxTriToFlag(history['htn'] ?? history['has_hypertension']),
        'has_ckd': hxTriToFlag(history['ckd'] ?? history['has_ckd']),
        'on_dialysis': hxTriToFlag(history['dialysis'] ?? history['on_dialysis']),
        'creatinine': _parseNum(labs['creatinine']),
        'egfr': egfr.toDouble(),
        'potassium': _parseNum(labs['potassium']),
      };

  factory CkmPatientSnapshot.fromFirebaseJson(Map<String, dynamic> json) {
    final historyRaw = json['history'];
    final history = historyRaw is Map
        ? historyRaw.map((k, v) => MapEntry(k.toString(), v?.toString() ?? ''))
        : <String, String>{};

    final labs = <String, String>{};
    for (final f in ckmLaboratoryFields) {
      final v = json['lab_${f.key}'] ?? json[f.key];
      if (v != null) labs[f.key] = v.toString();
    }

    final vitals = <String, String>{};
    if (json['vital_sbp'] != null || json['vital_dbp'] != null) {
      vitals['bp'] = '${json['vital_sbp']}/${json['vital_dbp']}';
    }
    for (final key in ['heartRate', 'glucose', 'spo2', 'temperature', 'rr']) {
      final mapped = switch (key) {
        'heartRate' => json['vital_heart_rate'],
        'glucose' => json['vital_blood_glucose'],
        'spo2' => json['vital_spo2'],
        'temperature' => json['vital_temp_c'],
        'rr' => json['vital_resp_rate'],
        _ => null,
      };
      if (mapped != null) vitals[key] = mapped.toString();
    }

    return CkmPatientSnapshot(
      patientId: json['patient_id']?.toString() ?? json['patientId']?.toString() ?? '',
      displayName: json['display_name']?.toString() ?? json['full_name']?.toString() ?? '',
      mrn: json['mrn']?.toString() ?? '',
      age: (json['age'] as num?)?.toInt() ?? 0,
      gender: json['gender']?.toString() ?? '',
      heightCm: (json['height'] as num?)?.toDouble() ?? 0,
      weightKg: (json['weight'] as num?)?.toDouble() ?? 0,
      egfr: (json['egfr'] as num?)?.toInt() ?? 60,
      ckmStage: json['ckm_stage']?.toString() ?? '',
      ldl: json['ldl']?.toString() ?? labs['ldl'] ?? '',
      triglycerides: json['triglycerides']?.toString() ?? labs['triglycerides'] ?? '',
      smokingStatus: json['smoking_status']?.toString() ?? '',
      currentMedications: json['current_medications']?.toString() ?? '',
      allergies: json['allergies']?.toString() ?? '',
      contactPhone: json['contact_phone']?.toString() ?? '',
      labs: labs,
      vitals: vitals,
      history: history,
      onInsulin: json['on_insulin'] == 1 || json['on_insulin'] == true,
      onOralHypoglycemic:
          json['on_oral_hypoglycemic'] == 1 || json['on_oral_hypoglycemic'] == true,
      onAceArb: json['on_ace_arb'] == 1 || json['on_ace_arb'] == true,
    );
  }

  factory CkmPatientSnapshot.fromJson(Map<String, dynamic> json) =>
      CkmPatientSnapshot.fromFirebaseJson(json);

  static int hxTriToFlag(String? value) {
    if (value == null) return 0;
    final v = value.toLowerCase();
    if (v == 'yes' || v == '1' || v == 'true') return 1;
    return 0;
  }

  static num? _parseNum(String? raw) {
    if (raw == null || raw.trim().isEmpty) return null;
    return num.tryParse(raw.trim().replaceAll(',', '.'));
  }
}

/// Nine Azure twin onboarding fields (demographics / contact layer).
const ckmSnapshotExtraFields = <CkmSnapshotField>[
  CkmSnapshotField(key: 'mrn', label: 'MRN', hint: 'CKM-2026-0142'),
  CkmSnapshotField(key: 'egfr', label: 'eGFR', unit: 'mL/min/1.73m²', hint: '58'),
  CkmSnapshotField(
    key: 'ckm_stage',
    label: 'CKM Stage',
    hint: 'Stage 2 — Moderate',
  ),
  CkmSnapshotField(
    key: 'smoking_status',
    label: 'Smoking Status',
    hint: 'Choose status',
  ),
  CkmSnapshotField(
    key: 'current_medications',
    label: 'Current Medications',
    hint: 'Metformin, Losartan',
  ),
  CkmSnapshotField(key: 'allergies', label: 'Allergies', hint: 'NKDA'),
  CkmSnapshotField(key: 'contact_phone', label: 'Contact Phone', hint: '+20…'),
];

/// Medication flags required by POST /api/snapshot.
class CkmMedicationFlags {
  const CkmMedicationFlags({
    this.onInsulin = false,
    this.onOralHypoglycemic = false,
    this.onAceArb = false,
  });

  final bool onInsulin;
  final bool onOralHypoglycemic;
  final bool onAceArb;

  CkmMedicationFlags copyWith({
    bool? onInsulin,
    bool? onOralHypoglycemic,
    bool? onAceArb,
  }) {
    return CkmMedicationFlags(
      onInsulin: onInsulin ?? this.onInsulin,
      onOralHypoglycemic: onOralHypoglycemic ?? this.onOralHypoglycemic,
      onAceArb: onAceArb ?? this.onAceArb,
    );
  }
}

/// Builds [CkmPatientSnapshot] from intake/dashboard controller map.
CkmPatientSnapshot buildPatientSnapshotFromControllers({
  required Map<String, TextEditingController> ctl,
  String? patientIdOverride,
  Map<String, String>? history,
  CkmMedicationFlags medicationFlags = const CkmMedicationFlags(),
}) {
  final patientId = patientIdOverride ??
      ctl['snap_mrn']?.text.trim() ??
      'P-${DateTime.now().millisecondsSinceEpoch}';
  final labs = <String, String>{};
  for (final f in ckmLaboratoryFields) {
    labs[f.key] = ctl['lab_${f.key}']?.text.trim() ?? '';
  }
  final vitals = <String, String>{};
  for (final f in ckmVitalFields) {
    vitals[f.key] = ctl['vit_${f.key}']?.text.trim() ?? '';
  }
  return CkmPatientSnapshot(
    patientId: patientId,
    displayName: ctl['fullName']?.text.trim() ?? '',
    mrn: ctl['snap_mrn']?.text.trim() ?? patientId,
    age: int.tryParse(ctl['age']?.text.trim() ?? '') ?? 0,
    gender: ctl['gender']?.text.trim() ?? '',
    heightCm: double.tryParse(ctl['height']?.text.trim() ?? '') ?? 0,
    weightKg: double.tryParse(ctl['weight']?.text.trim() ?? '') ?? 0,
    egfr: int.tryParse(ctl['snap_egfr']?.text.trim() ?? '') ?? 60,
    ckmStage: ctl['snap_ckm_stage']?.text.trim() ?? '',
    ldl: ctl['lab_ldl']?.text.trim() ?? ctl['snap_ldl']?.text.trim() ?? '',
    triglycerides:
        ctl['lab_triglycerides']?.text.trim() ?? ctl['snap_triglycerides']?.text.trim() ?? '',
    smokingStatus: ctl['snap_smoking_status']?.text.trim() ?? '',
    currentMedications: ctl['snap_current_medications']?.text.trim() ?? '',
    allergies: ctl['snap_allergies']?.text.trim() ?? '',
    contactPhone: ctl['snap_contact_phone']?.text.trim() ?? '',
    labs: labs,
    vitals: vitals,
    history: history ?? const {},
    onInsulin: medicationFlags.onInsulin,
    onOralHypoglycemic: medicationFlags.onOralHypoglycemic,
    onAceArb: medicationFlags.onAceArb,
  );
}

class CkmSnapshotField {
  const CkmSnapshotField({
    required this.key,
    required this.label,
    this.unit,
    this.hint,
  });

  final String key;
  final String label;
  final String? unit;
  final String? hint;
}
