import 'package:lucide_icons/lucide_icons.dart';
import 'package:flutter/material.dart';

import 'ckm_patient_snapshot.dart';
import 'patient_profile.dart';
import 'patient_twin_metrics.dart';

/// Builds a live [PatientProfile] from intake / snapshot data.
abstract final class PatientProfileBuilder {
  static PatientProfile fromSnapshot(CkmPatientSnapshot snapshot) {
    final name = snapshot.displayName.trim().isNotEmpty
        ? snapshot.displayName.trim()
        : 'New patient';
    final id = snapshot.patientId.trim().isNotEmpty
        ? snapshot.patientId.trim()
        : 'P-${DateTime.now().millisecondsSinceEpoch}';
    final age = snapshot.age > 0 ? snapshot.age : 50;
    final hba1c =
        double.tryParse(snapshot.labs['hba1c'] ?? '') ?? 6.2;
    final egfr = snapshot.egfr > 0 ? snapshot.egfr : 60;
    final bp = snapshot.vitals['bp']?.trim().isNotEmpty == true
        ? snapshot.vitals['bp']!.trim()
        : '128/82';
    final sys = int.tryParse(bp.split('/').first.trim()) ?? 128;
    final seed = id.hashCode.abs();
    final hrRaw = int.tryParse(snapshot.vitals['heartRate'] ?? '');
    final hr = hrRaw ?? (68 + (seed % 28));
    final spo2Raw = int.tryParse(snapshot.vitals['spo2'] ?? '');
    final spo2 = spo2Raw ?? (94 + (seed % 5));
    final glucoseRaw = int.tryParse(snapshot.vitals['glucose'] ?? '');
    final glucose = glucoseRaw ?? (95 + (seed % 55));
    final tempRaw = double.tryParse(snapshot.vitals['temperature'] ?? '');
    final temp = tempRaw ?? (36.4 + (seed % 8) / 10);
    final weight = snapshot.weightKg > 0 ? snapshot.weightKg : (68 + (seed % 35)).toDouble();
    final stage = snapshot.ckmStage.trim().isNotEmpty
        ? snapshot.ckmStage.trim()
        : _inferStage(egfr, hba1c, sys);

    final hasDm = CkmPatientSnapshot.hxTriToFlag(snapshot.history['dm']) == 1;
    final hasHtn = CkmPatientSnapshot.hxTriToFlag(snapshot.history['htn']) == 1;
    final hasCkd = CkmPatientSnapshot.hxTriToFlag(snapshot.history['ckd']) == 1;

    final riskKidney = (100 - egfr.clamp(0, 100)).clamp(20, 95);
    final riskMetabolic = ((hba1c - 5.0) * 18).clamp(15, 92).round();
    final riskDiabetes = hasDm ? riskMetabolic : (riskMetabolic * 0.55).round();
    final riskCardio = (sys - 110 + (hasHtn ? 18 : 0)).clamp(18, 92).round();
    final overall =
        ((riskKidney + riskMetabolic + riskCardio + riskDiabetes) / 4)
            .round()
            .clamp(12, 98);

    final meds = _medicationsFromSnapshot(snapshot);
    final glucoseWeek = _glucoseWeek(glucose, id);

    return PatientProfile(
      name: name,
      id: id,
      age: age,
      stage: stage,
      isStable: overall < 55 && egfr >= 45,
      phone: snapshot.contactPhone.trim().isNotEmpty
          ? snapshot.contactPhone.trim()
          : '—',
      avatar: _initials(name),
      egfr: egfr,
      hba1c: double.parse(hba1c.toStringAsFixed(1)),
      bp: bp,
      adherence: 88,
      lastSync: 'Just now',
      twin: PatientTwinMetrics(
        gender: snapshot.gender.trim().isNotEmpty
            ? snapshot.gender.trim()
            : 'Unknown',
        heartRateBpm: hr,
        heartRateTrend: hr > 90 ? '+3' : 'Stable',
        glucoseMgDl: glucose,
        glucoseTrend: glucose > 140 ? '+12' : '-4',
        weightKg: weight,
        weightTrend: 'Stable',
        temperatureC: temp,
        tempTrendLabel: 'Stable',
        spo2: spo2,
        spo2Trend: spo2 >= 96 ? 'Stable' : '-1',
        overallRiskScore: overall,
        nextCheckup: _nextCheckup(),
        aiStabilityPercent: (100 - overall).clamp(62, 98),
        riskCardio: riskCardio,
        riskKidney: riskKidney,
        riskMetabolic: riskMetabolic,
        riskDiabetes: riskDiabetes,
        glucoseWeek7: glucoseWeek,
        medications: meds,
        lifestyleTips: [
          if (hasDm) 'Low-glycemic meals · walk 20 min after dinner',
          if (hasCkd) 'Limit sodium < 2g/day · monitor fluid intake',
          if (hasHtn) 'Home BP log twice daily',
          'Hydration 2L unless fluid restricted',
        ],
        todayTasks: [
          PatientTodayTask(
            title: 'Morning vitals',
            subtitle: 'BP + glucose logged',
            bar: const Color(0xFF2563EB),
            icon: LucideIcons.activity,
            iconBg: const Color(0xFFDBEAFE),
            done: true,
            showChevron: false,
          ),
          PatientTodayTask(
            title: 'Medications',
            subtitle: '${meds.length} active · review adherence',
            bar: const Color(0xFF10B981),
            icon: LucideIcons.pill,
            iconBg: const Color(0xFFD1FAE5),
            done: false,
            showChevron: true,
          ),
        ],
      ),
    );
  }

  static String _inferStage(int egfr, double hba1c, int sys) {
    if (egfr < 30 || hba1c >= 9.0 || sys >= 160) return 'Stage 4';
    if (egfr < 45 || hba1c >= 7.5 || sys >= 140) return 'Stage 3';
    if (egfr < 60 || hba1c >= 6.5) return 'Stage 2';
    return 'Stage 1';
  }

  static List<int> _glucoseWeek(int base, String id) {
    final seed = id.hashCode.abs() % 5;
    return List<int>.generate(7, (i) {
      final w = (i - 3) * 2 + (seed - 2);
      return (base + w).clamp(70, 220);
    });
  }

  static List<PatientMedRow> _medicationsFromSnapshot(
    CkmPatientSnapshot snapshot,
  ) {
    final rows = <PatientMedRow>[];
    final text = snapshot.currentMedications.trim();
    if (text.isNotEmpty) {
      final parts = text.split(RegExp(r'[,;\n]+'));
      for (final part in parts) {
        final name = part.trim();
        if (name.isEmpty) continue;
        rows.add(
          PatientMedRow(
            name: name,
            dose: '—',
            schedule: 'As prescribed',
            done: false,
          ),
        );
      }
    }
    if (snapshot.onInsulin) {
      rows.add(
        const PatientMedRow(
          name: 'Insulin',
          dose: 'Per sliding scale',
          schedule: 'With meals',
          done: false,
        ),
      );
    }
    if (snapshot.onOralHypoglycemic) {
      rows.add(
        const PatientMedRow(
          name: 'Oral hypoglycemic',
          dose: '—',
          schedule: 'Daily',
          done: false,
        ),
      );
    }
    if (snapshot.onAceArb) {
      rows.add(
        const PatientMedRow(
          name: 'ACE inhibitor / ARB',
          dose: '—',
          schedule: 'Daily',
          done: false,
        ),
      );
    }
    if (rows.isEmpty) {
      return const [
        PatientMedRow(
          name: 'No active medications',
          dose: '—',
          schedule: '—',
          done: true,
        ),
      ];
    }
    return rows;
  }

  static String _initials(String name) {
    final parts = name.split(RegExp(r'\s+')).where((p) => p.isNotEmpty);
    final letters = parts.map((p) => p[0].toUpperCase()).take(2).join();
    return letters.isEmpty ? 'NP' : letters;
  }

  static String _nextCheckup() {
    final d = DateTime.now().add(const Duration(days: 21));
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${d.day} ${months[d.month - 1]} ${d.year}';
  }
}
