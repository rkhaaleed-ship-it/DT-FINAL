import 'patient_profile.dart';
import 'patient_twin_metrics.dart';

extension PatientProfileJson on PatientProfile {
  Map<String, dynamic> toJson() => {
        'name': name,
        'id': id,
        'age': age,
        'stage': stage,
        'is_stable': isStable,
        'phone': phone,
        'avatar': avatar,
        'egfr': egfr,
        'hba1c': hba1c,
        'bp': bp,
        'adherence': adherence,
        'last_sync': lastSync,
        'twin': twin.toJson(),
      };

  PatientProfile copyWith({
    String? name,
    String? id,
    int? age,
    String? stage,
    bool? isStable,
    String? phone,
    String? avatar,
    int? egfr,
    double? hba1c,
    String? bp,
    int? adherence,
    String? lastSync,
    PatientTwinMetrics? twin,
  }) {
    return PatientProfile(
      name: name ?? this.name,
      id: id ?? this.id,
      age: age ?? this.age,
      stage: stage ?? this.stage,
      isStable: isStable ?? this.isStable,
      phone: phone ?? this.phone,
      avatar: avatar ?? this.avatar,
      egfr: egfr ?? this.egfr,
      hba1c: hba1c ?? this.hba1c,
      bp: bp ?? this.bp,
      adherence: adherence ?? this.adherence,
      lastSync: lastSync ?? this.lastSync,
      twin: twin ?? this.twin,
    );
  }

  static PatientProfile fromJson(Map<String, dynamic> json) {
    return PatientProfile(
      name: json['name']?.toString() ?? '',
      id: json['id']?.toString() ?? json['patient_id']?.toString() ?? '',
      age: (json['age'] as num?)?.toInt() ?? 0,
      stage: json['stage']?.toString() ?? '',
      isStable: json['is_stable'] == true || json['isStable'] == true,
      phone: json['phone']?.toString() ?? '',
      avatar: json['avatar']?.toString() ?? '',
      egfr: (json['egfr'] as num?)?.toInt() ?? 0,
      hba1c: (json['hba1c'] as num?)?.toDouble() ?? 0,
      bp: json['bp']?.toString() ?? '',
      adherence: (json['adherence'] as num?)?.toInt() ?? 0,
      lastSync: json['last_sync']?.toString() ?? json['lastSync']?.toString() ?? '',
      twin: json['twin'] is Map
          ? PatientTwinMetricsJson.fromJson(
              Map<String, dynamic>.from(json['twin'] as Map),
            )
          : const PatientTwinMetrics(
              gender: '',
              heartRateBpm: 0,
              heartRateTrend: '',
              glucoseMgDl: 0,
              glucoseTrend: '',
              weightKg: 0,
              weightTrend: '',
              temperatureC: 36.5,
              tempTrendLabel: '',
              spo2: 0,
              spo2Trend: '',
              overallRiskScore: 0,
              nextCheckup: '',
              aiStabilityPercent: 0,
              riskCardio: 0,
              riskKidney: 0,
              riskMetabolic: 0,
              riskDiabetes: 0,
              glucoseWeek7: [],
              medications: [],
              lifestyleTips: [],
              todayTasks: [],
            ),
    );
  }
}

extension PatientTwinMetricsJson on PatientTwinMetrics {
  Map<String, dynamic> toJson() => {
        'gender': gender,
        'heart_rate_bpm': heartRateBpm,
        'glucose_mg_dl': glucoseMgDl,
        'weight_kg': weightKg,
        'temperature_c': temperatureC,
        'spo2': spo2,
        'overall_risk_score': overallRiskScore,
        'risk_cardio': riskCardio,
        'risk_kidney': riskKidney,
        'risk_metabolic': riskMetabolic,
        'risk_diabetes': riskDiabetes,
        'ai_stability_percent': aiStabilityPercent,
        'medications': medications
            .map(
              (m) => {
                'name': m.name,
                'dose': m.dose,
                'schedule': m.schedule,
                'done': m.done,
              },
            )
            .toList(),
      };

  static PatientTwinMetrics fromJson(Map<String, dynamic> json) {
    return PatientTwinMetrics(
      gender: json['gender']?.toString() ?? '',
      heartRateBpm: (json['heart_rate_bpm'] as num?)?.toInt() ?? 0,
      heartRateTrend: json['heart_rate_trend']?.toString() ?? '',
      glucoseMgDl: (json['glucose_mg_dl'] as num?)?.toInt() ?? 0,
      glucoseTrend: json['glucose_trend']?.toString() ?? '',
      weightKg: (json['weight_kg'] as num?)?.toDouble() ?? 0,
      weightTrend: json['weight_trend']?.toString() ?? '',
      temperatureC: (json['temperature_c'] as num?)?.toDouble() ?? 36.5,
      tempTrendLabel: json['temp_trend_label']?.toString() ?? '',
      spo2: (json['spo2'] as num?)?.toInt() ?? 0,
      spo2Trend: json['spo2_trend']?.toString() ?? '',
      overallRiskScore: (json['overall_risk_score'] as num?)?.toInt() ?? 0,
      nextCheckup: json['next_checkup']?.toString() ?? '',
      aiStabilityPercent: (json['ai_stability_percent'] as num?)?.toInt() ?? 0,
      riskCardio: (json['risk_cardio'] as num?)?.toInt() ?? 0,
      riskKidney: (json['risk_kidney'] as num?)?.toInt() ?? 0,
      riskMetabolic: (json['risk_metabolic'] as num?)?.toInt() ?? 0,
      riskDiabetes: (json['risk_diabetes'] as num?)?.toInt() ?? 0,
      glucoseWeek7: (json['glucose_week7'] as List?)
              ?.map((e) => (e as num).toInt())
              .toList() ??
          const [],
      medications: const [],
      lifestyleTips: (json['lifestyle_tips'] as List?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      todayTasks: const [],
    );
  }
}
