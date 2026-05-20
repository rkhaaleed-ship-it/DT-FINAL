import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';

import 'ckm_repository.dart';
import 'patient_twin_metrics.dart';

/// Per-patient derived UI data — charts, triad, chat, 3D labels.
abstract final class PatientDataHelpers {
  static const glucoseDays = <String>[
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat',
    'Sun',
  ];

  static const doctorName = 'Dr. Sarah Ahmed';
  static const doctorSpecialty = 'Cardiology';
  static const doctorPhone = '+201012345678';

  static List<double> chartSeries(PatientProfile p, int index) {
    final t = p.twin;
    switch (index) {
      case 0:
        return t.glucoseWeek7.map((e) => e.toDouble()).toList();
      case 1:
        return bpSysWeek7(p.bp, p.id);
      case 2:
        return hrWeek7(t);
      default:
        return spo2Week7(t);
    }
  }

  static List<double> bpSysWeek7(String bp, String patientId) {
    final parts = bp.split('/');
    final sys = double.tryParse(parts[0].trim()) ?? 120.0;
    final seed = patientId.hashCode.abs() % 7;
    return List<double>.generate(7, (i) {
      final wave = (i - 3) * (0.5 + (seed % 3) * 0.15);
      final jitter = ((seed + i * 2) % 5 - 2) * 0.4;
      return sys + wave + jitter;
    });
  }

  static List<double> hrWeek7(PatientTwinMetrics t) {
    final base = t.heartRateBpm.toDouble();
    return List<double>.generate(7, (i) {
      final g = t.glucoseWeek7[i];
      final delta = (g - t.glucoseMgDl) / 18.0;
      return (base + delta + (i - 3) * 0.6).clamp(52, 115);
    });
  }

  static List<double> spo2Week7(PatientTwinMetrics t) {
    final base = t.spo2.toDouble();
    return List<double>.generate(7, (i) {
      final stress = (t.riskCardio - 50) / 120.0;
      return (base - stress + (i % 3) * 0.05 - 0.05).clamp(88, 100);
    });
  }

  static String kidneyFunctionLabel(int egfr) {
    if (egfr >= 90) return 'Function: Optimal'.tr();
    if (egfr >= 60) return 'Function: Mild reduction'.tr();
    if (egfr >= 45) return 'Function: Monitor closely'.tr();
    return 'Function: Needs attention'.tr();
  }

  static String perfusionIndex(int spo2) {
    final pi = ((spo2 - 90) * 0.45 + 1.8).clamp(1.0, 5.0);
    return 'Perfusion Index: ${pi.toStringAsFixed(1)}';
  }

  static String heartVarianceLabel(PatientTwinMetrics t) {
    final v = (t.heartRateTrend.replaceAll(RegExp(r'[^0-9.]'), ''));
    final n = double.tryParse(v) ?? 1.2;
    final status = n.abs() <= 2 ? 'Stable' : 'Variable';
    return 'Variance: ±${n.toStringAsFixed(1)}% | $status';
  }

  static String stabilityOutlook(PatientProfile p) {
    return 'Focusing on CKM synergy can lead to {percent}% health stability.'
        .tr(namedArgs: {'percent': '${p.twin.aiStabilityPercent}'});
  }

  static List<
      ({
        IconData icon,
        String title,
        String badge,
        String body,
        Color badgeBg,
        Color badgeFg,
      })> ckmTriadFor(PatientProfile p) {
    final t = p.twin;
    String badge(int risk) =>
        risk >= 65 ? 'Critical'.tr() : risk >= 45 ? 'Attention'.tr() : 'Stable'.tr();
    Color badgeBg(int risk) => risk >= 65
        ? const Color(0xFFE11D48)
        : risk >= 45
            ? const Color(0xFFF59E0B)
            : const Color(0xFF10B981);
    Color badgeFg(int risk) =>
        risk >= 45 && risk < 65 ? const Color(0xFF78350F) : Colors.white;

    return [
      (
        icon: LucideIcons.flaskConical,
        title: 'Sugar & Diabetes'.tr(),
        badge: badge(t.riskDiabetes),
        body:
            'Glucose {value} mg/dL · HbA1c {a1c}% — metabolic load affects kidney and heart.'
                .tr(namedArgs: {
          'value': '${t.glucoseMgDl}',
          'a1c': '${p.hba1c}',
        }),
        badgeBg: badgeBg(t.riskDiabetes),
        badgeFg: badgeFg(t.riskDiabetes),
      ),
      (
        icon: LucideIcons.activity,
        title: 'Kidney Protection'.tr(),
        badge: badge(t.riskKidney),
        body: 'eGFR {egfr} ml/min — renal stress linked to BP {bp} and glucose control.'
            .tr(namedArgs: {'egfr': '${p.egfr}', 'bp': p.bp}),
        badgeBg: badgeBg(t.riskKidney),
        badgeFg: badgeFg(t.riskKidney),
      ),
      (
        icon: LucideIcons.heart,
        title: 'Heart Stability'.tr(),
        badge: badge(t.riskCardio),
        body:
            'Cardio risk {score}% · resting HR {hr} bpm with SpO₂ {spo2}%.'.tr(
          namedArgs: {
            'score': '${t.riskCardio}',
            'hr': '${t.heartRateBpm}',
            'spo2': '${t.spo2}',
          },
        ),
        badgeBg: badgeBg(t.riskCardio),
        badgeFg: badgeFg(t.riskCardio),
      ),
    ];
  }

  static List<({String text, bool fromPatient, String time})> chatSeed(
    PatientProfile p,
  ) {
    final first = p.name.split(' ').first;
    final t = p.twin;
    return [
      (
        text:
            'Hello {name}, your twin shows glucose {glucose} mg/dL and risk {risk}%. How do you feel?'
                .tr(namedArgs: {
          'name': first,
          'glucose': '${t.glucoseMgDl}',
          'risk': '${t.overallRiskScore}',
        }),
        fromPatient: false,
        time: '09:12 AM',
      ),
      (
        text: p.isStable
            ? 'Feeling okay today, slight fatigue after lunch.'.tr()
            : 'I feel a bit dizzy and my readings seem high.'.tr(),
        fromPatient: true,
        time: '09:14 AM',
      ),
      (
        text:
            'Noted. Rest 30 min, recheck BP, and follow your {stage} plan. Adherence is {adherence}%.'
                .tr(namedArgs: {
          'stage': p.stage,
          'adherence': '${p.adherence}',
        }),
        fromPatient: false,
        time: '09:16 AM',
      ),
    ];
  }

  static List<({String title, String body, String time})> notificationsFor(
    PatientProfile p,
  ) {
    final t = p.twin;
    return [
      (
        title: 'Twin sync complete'.tr(),
        body: '{name} · risk {risk}% · last sync {sync}'.tr(namedArgs: {
          'name': p.name,
          'risk': '${t.overallRiskScore}',
          'sync': p.lastSync,
        }),
        time: p.lastSync,
      ),
      (
        title: 'Medication reminder'.tr(),
        body: t.medications
            .where((m) => !m.done)
            .map((m) => '${m.name} ${m.schedule}')
            .join(' · ')
            .ifEmpty('All doses logged for today'.tr()),
        time: 'Today'.tr(),
      ),
      (
        title: 'Lab insight'.tr(),
        body: 'eGFR {egfr} · HbA1c {a1c}%'.tr(namedArgs: {
          'egfr': '${p.egfr}',
          'a1c': '${p.hba1c}',
        }),
        time: 'Yesterday'.tr(),
      ),
    ];
  }
}

extension _StringExt on String {
  String ifEmpty(String fallback) => isEmpty ? fallback : this;
}
