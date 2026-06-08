/// Laboratory + vitals schema for CKM digital twin intake (units match clinical profile).
class CkmLabField {
  const CkmLabField({
    required this.key,
    required this.label,
    required this.unit,
    required this.example,
  });

  final String key;
  final String label;
  final String unit;
  final String example;
}

class CkmVitalField {
  const CkmVitalField({
    required this.key,
    required this.label,
    required this.unit,
    required this.example,
  });

  final String key;
  final String label;
  final String unit;
  final String example;
}

/// Laboratory Data (Clinical Profile)
const ckmLaboratoryFields = <CkmLabField>[
  CkmLabField(
    key: 'creatinine',
    label: 'Creatinine',
    unit: 'mg/dL',
    example: '1.1',
  ),
  CkmLabField(
    key: 'bun',
    label: 'BUN (Urea Nitrogen)',
    unit: 'mg/dL',
    example: '15',
  ),
  CkmLabField(
    key: 'potassium',
    label: 'Potassium',
    unit: 'mEq/L',
    example: '4.2',
  ),
  CkmLabField(key: 'sodium', label: 'Sodium', unit: 'mEq/L', example: '140'),
  CkmLabField(
    key: 'hemoglobin',
    label: 'Hemoglobin',
    unit: 'g/dL',
    example: '14.5',
  ),
  CkmLabField(key: 'albumin', label: 'Albumin', unit: 'g/dL', example: '4.2'),
  CkmLabField(
    key: 'hdl',
    label: 'HDL Cholesterol',
    unit: 'mg/dL',
    example: '50',
  ),
  CkmLabField(key: 'hba1c', label: 'HbA1c', unit: '%', example: '5.8'),
  CkmLabField(
    key: 'ldl',
    label: 'LDL Cholesterol',
    unit: 'mg/dL',
    example: '110',
  ),
  CkmLabField(
    key: 'triglycerides',
    label: 'Triglycerides',
    unit: 'mg/dL',
    example: '145',
  ),
  CkmLabField(key: 'alt', label: 'ALT', unit: 'U/L', example: '28'),
  CkmLabField(key: 'ast', label: 'AST', unit: 'U/L', example: '24'),
  CkmLabField(key: 'bnp', label: 'BNP', unit: 'pg/mL', example: '85'),
  CkmLabField(
    key: 'troponin',
    label: 'Troponin',
    unit: 'ng/mL',
    example: '0.01',
  ),
  CkmLabField(key: 'crp', label: 'CRP', unit: 'mg/L', example: '2.1'),
];

/// Vital Signs (hourly tracker in production; here single snapshot for intake)
const ckmVitalFields = <CkmVitalField>[
  CkmVitalField(
    key: 'heartRate',
    label: 'Heart Rate',
    unit: 'bpm',
    example: '75',
  ),
  CkmVitalField(
    key: 'bp',
    label: 'Blood Pressure (SBP/DBP)',
    unit: 'mmHg',
    example: '120/80',
  ),
  CkmVitalField(
    key: 'spo2',
    label: 'Oxygen Saturation (SpO2)',
    unit: '%',
    example: '98',
  ),
  CkmVitalField(
    key: 'rr',
    label: 'Respiratory Rate',
    unit: 'breaths/min',
    example: '16',
  ),
  CkmVitalField(
    key: 'temperature',
    label: 'Body Temperature',
    unit: '°C',
    example: '37.2',
  ),
  CkmVitalField(
    key: 'glucose',
    label: 'Blood Glucose',
    unit: 'mg/dL',
    example: '105',
  ),
];
