import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../features/patient/patient_brand.dart';

/// Per-patient digital-twin readouts for patient app + doctor views (mock / replace with API).
class PatientTwinMetrics {
  const PatientTwinMetrics({
    required this.gender,
    required this.heartRateBpm,
    required this.heartRateTrend,
    required this.glucoseMgDl,
    required this.glucoseTrend,
    required this.weightKg,
    required this.weightTrend,
    required this.temperatureC,
    required this.tempTrendLabel,
    required this.spo2,
    required this.spo2Trend,
    required this.overallRiskScore,
    required this.nextCheckup,
    required this.aiStabilityPercent,
    required this.riskCardio,
    required this.riskKidney,
    required this.riskMetabolic,
    required this.riskDiabetes,
    required this.glucoseWeek7,
    required this.medications,
    required this.lifestyleTips,
    required this.todayTasks,
  });

  final String gender;
  final int heartRateBpm;
  final String heartRateTrend;
  final int glucoseMgDl;
  final String glucoseTrend;
  final double weightKg;
  final String weightTrend;
  final double temperatureC;

  /// e.g. "Stable" or "+0.1"
  final String tempTrendLabel;
  final int spo2;
  final String spo2Trend;
  final int overallRiskScore;
  final String nextCheckup;
  final int aiStabilityPercent;
  final int riskCardio;
  final int riskKidney;
  final int riskMetabolic;
  final int riskDiabetes;
  final List<int> glucoseWeek7;
  final List<PatientMedRow> medications;
  final List<String> lifestyleTips;
  final List<PatientTodayTask> todayTasks;
}

class PatientTodayTask {
  const PatientTodayTask({
    required this.title,
    required this.subtitle,
    required this.bar,
    required this.icon,
    required this.iconBg,
    required this.done,
    required this.showChevron,
  });

  final String title;
  final String subtitle;
  final Color bar;
  final IconData icon;
  final Color iconBg;
  final bool done;
  final bool showChevron;
}

class PatientMedRow {
  const PatientMedRow({
    required this.name,
    required this.dose,
    required this.schedule,
    required this.done,
  });

  final String name;
  final String dose;
  final String schedule;
  final bool done;
}

/// UI helpers derived from [PatientTwinMetrics] + profile (shared by `patient_screens`).
abstract final class PatientUiDerived {
  static List<
    ({String label, String value, String unit, String trend, IconData icon})
  >
  vitalsGrid(PatientTwinMetrics m, String bpDisplay) {
    return [
      (
        label: 'Heart Rate'.tr(),
        value: '${m.heartRateBpm}',
        unit: 'bpm'.tr(),
        trend: m.heartRateTrend.tr(),
        icon: LucideIcons.heart,
      ),
      (
        label: 'Blood Pressure'.tr(),
        value: bpDisplay,
        unit: '',
        trend: _bpTrend(m).tr(),
        icon: LucideIcons.heartPulse,
      ),
      (
        label: 'Glucose'.tr(),
        value: '${m.glucoseMgDl}',
        unit: 'mg/dL'.tr(),
        trend: m.glucoseTrend,
        icon: LucideIcons.droplets,
      ),
      (
        label: 'Weight'.tr(),
        value: m.weightKg.toStringAsFixed(1),
        unit: 'kg'.tr(),
        trend: m.weightTrend,
        icon: LucideIcons.scale,
      ),
      (
        label: 'Temperature'.tr(),
        value: m.temperatureC.toStringAsFixed(1),
        unit: 'C'.tr(),
        trend: m.tempTrendLabel.tr(),
        icon: LucideIcons.thermometer,
      ),
      (
        label: 'SpO2'.tr(),
        value: '${m.spo2}',
        unit: '%'.tr(),
        trend: m.spo2Trend.tr(),
        icon: LucideIcons.activity,
      ),
    ];
  }

  static String _bpTrend(PatientTwinMetrics m) {
    final avg = (m.riskCardio + m.riskMetabolic) / 2;
    if (avg >= 70) return '+4';
    if (avg >= 55) return '-2';
    return 'Stable';
  }

  static List<({int score, Color color, String label})> riskBreakdown(
    PatientTwinMetrics m,
  ) {
    return [
      (
        score: m.riskCardio,
        color: PatientBrand.riskCardio,
        label: 'Cardiovascular'.tr(),
      ),
      (
        score: m.riskKidney,
        color: PatientBrand.riskKidney,
        label: 'Kidney Disease'.tr(),
      ),
      (
        score: m.riskMetabolic,
        color: PatientBrand.riskKidney,
        label: 'Metabolic'.tr(),
      ),
      (
        score: m.riskDiabetes,
        color: PatientBrand.riskDiabetes,
        label: 'Diabetes Comp.'.tr(),
      ),
    ];
  }
}
