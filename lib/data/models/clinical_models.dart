class ClinicalAlert {
  const ClinicalAlert({
    required this.id,
    required this.patientId,
    required this.title,
    required this.message,
    required this.severity,
    required this.createdAt,
    this.acknowledged = false,
  });

  final String id;
  final String patientId;
  final String title;
  final String message;
  final AlertSeverity severity;
  final DateTime createdAt;
  final bool acknowledged;

  Map<String, dynamic> toJson() => {
        'id': id,
        'patient_id': patientId,
        'title': title,
        'message': message,
        'severity': severity.name,
        'created_at': createdAt.toUtc().toIso8601String(),
        'acknowledged': acknowledged,
      };

  factory ClinicalAlert.fromJson(Map<String, dynamic> json) {
    return ClinicalAlert(
      id: json['id']?.toString() ?? '',
      patientId: json['patient_id']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      message: json['message']?.toString() ?? '',
      severity: AlertSeverity.fromJson(json['severity']),
      createdAt: DateTime.tryParse(json['created_at']?.toString() ?? '') ??
          DateTime.now(),
      acknowledged: json['acknowledged'] == true,
    );
  }
}

enum AlertSeverity {
  info,
  moderate,
  high,
  critical;

  static AlertSeverity fromJson(Object? v) {
    final s = v?.toString().toLowerCase();
    return AlertSeverity.values.firstWhere(
      (e) => e.name == s,
      orElse: () => AlertSeverity.info,
    );
  }
}

class WhatIfDecision {
  const WhatIfDecision({
    required this.patientId,
    required this.drugs,
    required this.decision,
    required this.decidedAt,
    this.scenarioName,
    this.notes,
  });

  final String patientId;
  final List<String> drugs;
  final WhatIfDecisionType decision;
  final DateTime decidedAt;
  final String? scenarioName;
  final String? notes;

  Map<String, dynamic> toJson() => {
        'patient_id': patientId,
        'drugs': drugs,
        'decision': decision.name,
        'decided_at': decidedAt.toUtc().toIso8601String(),
        if (scenarioName != null) 'scenario_name': scenarioName,
        if (notes != null) 'notes': notes,
      };

  factory WhatIfDecision.fromJson(Map<String, dynamic> json) {
    return WhatIfDecision(
      patientId: json['patient_id']?.toString() ?? '',
      drugs: (json['drugs'] as List?)?.map((e) => e.toString()).toList() ?? [],
      decision: WhatIfDecisionType.fromJson(json['decision']),
      decidedAt: DateTime.tryParse(json['decided_at']?.toString() ?? '') ??
          DateTime.now(),
      scenarioName: json['scenario_name']?.toString(),
      notes: json['notes']?.toString(),
    );
  }
}

enum WhatIfDecisionType {
  accepted,
  rejected,
  pending;

  static WhatIfDecisionType fromJson(Object? v) {
    final s = v?.toString().toLowerCase();
    return WhatIfDecisionType.values.firstWhere(
      (e) => e.name == s,
      orElse: () => WhatIfDecisionType.pending,
    );
  }
}

class DoctorProfile {
  const DoctorProfile({
    required this.uid,
    required this.displayName,
    required this.email,
    this.specialty,
    this.clinicId,
    this.phone,
  });

  final String uid;
  final String displayName;
  final String email;
  final String? specialty;
  final String? clinicId;
  final String? phone;

  Map<String, dynamic> toJson() => {
        'uid': uid,
        'display_name': displayName,
        'email': email,
        if (specialty != null) 'specialty': specialty,
        if (clinicId != null) 'clinic_id': clinicId,
        if (phone != null) 'phone': phone,
      };

  factory DoctorProfile.fromJson(Map<String, dynamic> json) {
    return DoctorProfile(
      uid: json['uid']?.toString() ?? '',
      displayName: json['display_name']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      specialty: json['specialty']?.toString(),
      clinicId: json['clinic_id']?.toString(),
      phone: json['phone']?.toString(),
    );
  }
}
