import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';

import 'patient_twin_metrics.dart';

/// CKM digital twin profile (diabetes · BP · kidney triad).
class PatientProfile {
  const PatientProfile({
    required this.name,
    required this.id,
    required this.age,
    required this.stage,
    required this.isStable,
    required this.phone,
    required this.avatar,
    required this.egfr,
    required this.hba1c,
    required this.bp,
    required this.adherence,
    required this.lastSync,
    required this.twin,
  });

  final String name;
  final String id;
  final int age;
  final String stage;
  final bool isStable;
  final String phone;
  final String avatar;
  final int egfr;
  final double hba1c;
  final String bp;
  final int adherence;
  final String lastSync;
  final PatientTwinMetrics twin;
}

class DashboardMetric {
  const DashboardMetric({
    required this.label,
    required this.value,
    required this.caption,
    required this.icon,
    required this.color,
  });

  final String label;
  final String value;
  final String caption;
  final IconData icon;
  final Color color;
}

class TimelineItem {
  const TimelineItem(this.title, this.description, this.time);

  final String title;
  final String description;
  final String time;
}

class CKMRepository {
  static const patients = <PatientProfile>[
    _mohamedAli,
    _salmaHossam,
    _ahmedFarouk,
    _raniaElMasri,
    _tarekSoliman,
    _nadaSherif,
    _hanyAbdelRahman,
    _mariamShawky,
    _waleedFathy,
    _linaGaber,
    _hazemTalaat,
  ];

  // --- 1 ------------------------------------------------------------------
  static const _mohamedAli = PatientProfile(
    name: 'Mohamed Ali',
    id: 'P-1042',
    age: 56,
    stage: 'Stage 3',
    isStable: false,
    phone: '+201012345600',
    avatar: 'MA',
    egfr: 42,
    hba1c: 8.2,
    bp: '132/85',
    adherence: 82,
    lastSync: '2 min ago',
    twin: PatientTwinMetrics(
      gender: 'Male',
      heartRateBpm: 82,
      heartRateTrend: '+2',
      glucoseMgDl: 142,
      glucoseTrend: '-8',
      weightKg: 92.0,
      weightTrend: '-0.5',
      temperatureC: 36.8,
      tempTrendLabel: 'Stable',
      spo2: 97,
      spo2Trend: '+1',
      overallRiskScore: 62,
      nextCheckup: '15 Mar 2026',
      aiStabilityPercent: 94,
      riskCardio: 72,
      riskKidney: 58,
      riskMetabolic: 65,
      riskDiabetes: 48,
      glucoseWeek7: [148, 165, 152, 155, 140, 138, 142],
      medications: [
        PatientMedRow(
          name: 'Metformin',
          dose: '1000mg',
          schedule: '8 AM & 8 PM',
          done: true,
        ),
        PatientMedRow(
          name: 'Losartan',
          dose: '50mg',
          schedule: '8 AM',
          done: true,
        ),
        PatientMedRow(
          name: 'Atorvastatin',
          dose: '20mg',
          schedule: '9 PM',
          done: false,
        ),
        PatientMedRow(
          name: 'Empagliflozin',
          dose: '10mg',
          schedule: '7 AM',
          done: true,
        ),
      ],
      lifestyleTips: [
        'Follow DASH diet — low sodium',
        '30 min walk after dinner',
      ],
      todayTasks: [
        PatientTodayTask(
          title: 'Medication Alert',
          subtitle: 'Take Metformin with breakfast (8:00 AM)',
          bar: Color(0xFFE11D48),
          icon: LucideIcons.alertTriangle,
          iconBg: Color(0xFFFEE2E2),
          done: false,
          showChevron: true,
        ),
        PatientTodayTask(
          title: 'Drink Water',
          subtitle: 'Goal: 6/8 glasses (log each glass)',
          bar: Color(0xFF2563EB),
          icon: LucideIcons.droplets,
          iconBg: Color(0xFFDBEAFE),
          done: true,
          showChevron: false,
        ),
        PatientTodayTask(
          title: 'Daily Activity',
          subtitle: '15 min light walk (BP friendly)',
          bar: Color(0xFF10B981),
          icon: LucideIcons.activity,
          iconBg: Color(0xFFD1FAE5),
          done: false,
          showChevron: false,
        ),
      ],
    ),
  );

  // --- 2 ------------------------------------------------------------------
  static const _salmaHossam = PatientProfile(
    name: 'Salma Hossam',
    id: 'P-2011',
    age: 49,
      stage: 'Stage 2',
    isStable: true,
    phone: '+201012345611',
    avatar: 'SH',
    egfr: 68,
    hba1c: 6.8,
    bp: '126/80',
      adherence: 91,
    lastSync: '6 min ago',
    twin: PatientTwinMetrics(
      gender: 'Female',
      heartRateBpm: 74,
      heartRateTrend: 'Stable',
      glucoseMgDl: 118,
      glucoseTrend: '-3',
      weightKg: 68.5,
      weightTrend: '-0.2',
      temperatureC: 36.6,
      tempTrendLabel: 'Stable',
      spo2: 99,
      spo2Trend: 'Stable',
      overallRiskScore: 38,
      nextCheckup: '22 Mar 2026',
      aiStabilityPercent: 97,
      riskCardio: 44,
      riskKidney: 40,
      riskMetabolic: 42,
      riskDiabetes: 35,
      glucoseWeek7: [122, 118, 120, 119, 121, 117, 118],
      medications: [
        PatientMedRow(
          name: 'Metformin',
          dose: '500mg',
          schedule: '8 PM',
          done: true,
        ),
        PatientMedRow(
          name: 'Olmesartan',
          dose: '20mg',
          schedule: '7 AM',
          done: true,
        ),
        PatientMedRow(
          name: 'Aspirin',
          dose: '81mg',
          schedule: '9 AM',
          done: true,
        ),
        PatientMedRow(
          name: 'Vitamin D',
          dose: '1000 IU',
          schedule: '10 AM',
          done: false,
        ),
      ],
      lifestyleTips: [
        'Mediterranean-style plate 5 days/week',
        'Stretch 10 min before sleep',
      ],
      todayTasks: [
        PatientTodayTask(
          title: 'Log breakfast glucose',
          subtitle: 'Before 10 AM',
          bar: Color(0xFF2563EB),
          icon: LucideIcons.droplets,
          iconBg: Color(0xFFDBEAFE),
          done: true,
          showChevron: false,
        ),
        PatientTodayTask(
          title: 'BP check',
          subtitle: 'Home cuff — seated, rested',
          bar: Color(0xFF10B981),
          icon: LucideIcons.heartPulse,
          iconBg: Color(0xFFD1FAE5),
          done: false,
          showChevron: true,
        ),
        PatientTodayTask(
          title: 'Hydration',
          subtitle: 'Goal: 7/8 glasses',
          bar: Color(0xFF2563EB),
          icon: LucideIcons.droplets,
          iconBg: Color(0xFFDBEAFE),
          done: false,
          showChevron: false,
        ),
      ],
    ),
  );

  // --- 3 ------------------------------------------------------------------
  static const _ahmedFarouk = PatientProfile(
    name: 'Ahmed Farouk',
    id: 'CKM-3102',
    age: 63,
    stage: 'Stage 4',
    isStable: false,
    phone: '+201012345612',
    avatar: 'AF',
    egfr: 28,
    hba1c: 8.9,
    bp: '158/98',
    adherence: 64,
    lastSync: '11 min ago',
    twin: PatientTwinMetrics(
      gender: 'Male',
      heartRateBpm: 88,
      heartRateTrend: '+6',
      glucoseMgDl: 178,
      glucoseTrend: '+12',
      weightKg: 95.0,
      weightTrend: '+0.3',
      temperatureC: 36.9,
      tempTrendLabel: 'Stable',
      spo2: 94,
      spo2Trend: '-2',
      overallRiskScore: 78,
      nextCheckup: '8 Mar 2026',
      aiStabilityPercent: 68,
      riskCardio: 82,
      riskKidney: 88,
      riskMetabolic: 76,
      riskDiabetes: 71,
      glucoseWeek7: [165, 172, 168, 178, 180, 175, 178],
      medications: [
        PatientMedRow(
          name: 'Furosemide',
          dose: '40mg',
          schedule: '7 AM',
          done: true,
        ),
        PatientMedRow(
          name: 'Insulin glargine',
          dose: '24 U',
          schedule: '10 PM',
          done: true,
        ),
        PatientMedRow(
          name: 'Carvedilol',
          dose: '12.5mg',
          schedule: '8 AM & 8 PM',
          done: false,
        ),
        PatientMedRow(
          name: 'Sevelamer',
          dose: '800mg',
          schedule: 'With meals',
          done: true,
        ),
      ],
      lifestyleTips: [
        'Strict fluid limit per nephrology plan',
        'Elevate legs 15 min 2×/day',
      ],
      todayTasks: [
        PatientTodayTask(
          title: 'Nephrology alert',
          subtitle: 'Weigh self — same time daily',
          bar: Color(0xFFE11D48),
          icon: LucideIcons.alertTriangle,
          iconBg: Color(0xFFFEE2E2),
          done: false,
          showChevron: true,
        ),
        PatientTodayTask(
          title: 'Insulin',
          subtitle: 'Evening dose per sliding scale',
          bar: Color(0xFF7C3AED),
          icon: LucideIcons.pill,
          iconBg: Color(0xFFEDE9FE),
          done: false,
          showChevron: true,
        ),
        PatientTodayTask(
          title: 'Low-salt meal',
          subtitle: 'Target <2g sodium',
          bar: Color(0xFF10B981),
          icon: LucideIcons.apple,
          iconBg: Color(0xFFD1FAE5),
          done: true,
          showChevron: false,
        ),
      ],
    ),
  );

  // --- 4 ------------------------------------------------------------------
  static const _raniaElMasri = PatientProfile(
    name: 'Rania El-Masri',
    id: 'P-1844',
    age: 51,
    stage: 'Stage 2',
    isStable: true,
    phone: '+201012345613',
    avatar: 'RE',
    egfr: 72,
    hba1c: 6.5,
    bp: '120/78',
    adherence: 94,
    lastSync: '18 min ago',
    twin: PatientTwinMetrics(
      gender: 'Female',
      heartRateBpm: 70,
      heartRateTrend: '-1',
      glucoseMgDl: 102,
      glucoseTrend: 'Stable',
      weightKg: 64.0,
      weightTrend: 'Stable',
      temperatureC: 36.5,
      tempTrendLabel: 'Stable',
      spo2: 98,
      spo2Trend: 'Stable',
      overallRiskScore: 32,
      nextCheckup: '5 Apr 2026',
      aiStabilityPercent: 98,
      riskCardio: 38,
      riskKidney: 35,
      riskMetabolic: 36,
      riskDiabetes: 30,
      glucoseWeek7: [105, 102, 104, 101, 103, 100, 102],
      medications: [
        PatientMedRow(
          name: 'Metformin',
          dose: '850mg',
          schedule: '8 AM & 3 PM',
          done: true,
        ),
        PatientMedRow(
          name: 'Lisinopril',
          dose: '10mg',
          schedule: '8 AM',
          done: true,
        ),
        PatientMedRow(
          name: 'Rosuvastatin',
          dose: '5mg',
          schedule: '9 PM',
          done: true,
        ),
        PatientMedRow(
          name: 'Omega-3',
          dose: '1g',
          schedule: 'Lunch',
          done: true,
        ),
      ],
      lifestyleTips: [
        '150 min moderate activity / week',
        'Limit processed snacks',
      ],
      todayTasks: [
        PatientTodayTask(
          title: 'Aerobic block',
          subtitle: '25 min brisk walk',
          bar: Color(0xFF10B981),
          icon: LucideIcons.personStanding,
          iconBg: Color(0xFFD1FAE5),
          done: true,
          showChevron: false,
        ),
        PatientTodayTask(
          title: 'Fiber goal',
          subtitle: '25g — track in app',
          bar: Color(0xFFCA8A04),
          icon: LucideIcons.leaf,
          iconBg: Color(0xFFFEF9C3),
          done: false,
          showChevron: false,
        ),
        PatientTodayTask(
          title: 'Evening BP',
          subtitle: 'Before sleep',
          bar: Color(0xFF2563EB),
          icon: LucideIcons.heartPulse,
          iconBg: Color(0xFFDBEAFE),
          done: false,
          showChevron: true,
        ),
      ],
    ),
  );

  // --- 5 ------------------------------------------------------------------
  static const _tarekSoliman = PatientProfile(
    name: 'Tarek Soliman',
    id: 'CKM-4001',
    age: 58,
    stage: 'Stage 3',
    isStable: false,
    phone: '+201012345614',
    avatar: 'TS',
    egfr: 40,
    hba1c: 8.4,
    bp: '148/94',
    adherence: 69,
    lastSync: '24 min ago',
    twin: PatientTwinMetrics(
      gender: 'Male',
      heartRateBpm: 90,
      heartRateTrend: '+4',
      glucoseMgDl: 156,
      glucoseTrend: '+5',
      weightKg: 102.0,
      weightTrend: '+0.7',
      temperatureC: 36.7,
      tempTrendLabel: 'Stable',
      spo2: 96,
      spo2Trend: '-1',
      overallRiskScore: 65,
      nextCheckup: '12 Mar 2026',
      aiStabilityPercent: 85,
      riskCardio: 76,
      riskKidney: 62,
      riskMetabolic: 70,
      riskDiabetes: 55,
      glucoseWeek7: [150, 148, 152, 156, 154, 151, 156],
      medications: [
        PatientMedRow(
          name: 'Dapagliflozin',
          dose: '10mg',
          schedule: '7 AM',
          done: true,
        ),
        PatientMedRow(
          name: 'Telmisartan',
          dose: '40mg',
          schedule: '8 AM',
          done: true,
        ),
        PatientMedRow(
          name: 'Metformin',
          dose: '1000mg',
          schedule: '8 PM',
          done: false,
        ),
        PatientMedRow(
          name: 'Ezetimibe',
          dose: '10mg',
          schedule: '9 PM',
          done: true,
        ),
      ],
      lifestyleTips: [
        'Replace sugary drinks with water',
        'Stand & stretch every hour at work',
      ],
      todayTasks: [
        PatientTodayTask(
          title: 'SGLT2 check',
          subtitle: 'Confirm foot inspection today',
          bar: Color(0xFF7C3AED),
          icon: LucideIcons.personStanding,
          iconBg: Color(0xFFEDE9FE),
          done: false,
          showChevron: true,
        ),
        PatientTodayTask(
          title: 'Lunch log',
          subtitle: 'Carb estimate in diary',
          bar: Color(0xFFEA580C),
          icon: LucideIcons.apple,
          iconBg: Color(0xFFFFEDD5),
          done: true,
          showChevron: false,
        ),
        PatientTodayTask(
          title: 'Weight',
          subtitle: 'Same scale, morning, fasted',
          bar: Color(0xFF2563EB),
          icon: LucideIcons.scale,
          iconBg: Color(0xFFDBEAFE),
          done: false,
          showChevron: false,
        ),
      ],
    ),
  );

  // --- 6 ------------------------------------------------------------------
  static const _nadaSherif = PatientProfile(
    name: 'Nada Sherif',
    id: 'P-2209',
    age: 44,
    stage: 'Stage 1',
    isStable: true,
    phone: '+201012345615',
    avatar: 'NS',
    egfr: 88,
    hba1c: 6.2,
    bp: '118/76',
    adherence: 97,
    lastSync: '35 min ago',
    twin: PatientTwinMetrics(
      gender: 'Female',
      heartRateBpm: 78,
      heartRateTrend: '+2',
      glucoseMgDl: 96,
      glucoseTrend: '-1',
      weightKg: 59.0,
      weightTrend: 'Stable',
      temperatureC: 36.4,
      tempTrendLabel: 'Stable',
      spo2: 99,
      spo2Trend: 'Stable',
      overallRiskScore: 24,
      nextCheckup: '10 May 2026',
      aiStabilityPercent: 99,
      riskCardio: 28,
      riskKidney: 26,
      riskMetabolic: 25,
      riskDiabetes: 22,
      glucoseWeek7: [98, 97, 96, 99, 95, 97, 96],
      medications: [
        PatientMedRow(
          name: 'Metformin',
          dose: '500mg',
          schedule: '8 AM',
          done: true,
        ),
        PatientMedRow(name: 'None PRN', dose: '—', schedule: '—', done: true),
        PatientMedRow(
          name: 'Folic acid',
          dose: '400mcg',
          schedule: 'Morning',
          done: true,
        ),
        PatientMedRow(
          name: 'Multivitamin',
          dose: '1 tab',
          schedule: '8 AM',
          done: true,
        ),
      ],
      lifestyleTips: [
        'Protein at each meal (lean)',
        'Sleep 7+ hours — BP friendly',
      ],
      todayTasks: [
        PatientTodayTask(
          title: 'Gym / steps',
          subtitle: '8k steps or 20 min bike',
          bar: Color(0xFF10B981),
          icon: LucideIcons.activity,
          iconBg: Color(0xFFD1FAE5),
          done: true,
          showChevron: false,
        ),
        PatientTodayTask(
          title: 'Stress check-in',
          subtitle: '2 min breathing exercise',
          bar: Color(0xFF6366F1),
          icon: LucideIcons.brain,
          iconBg: Color(0xFFE0E7FF),
          done: false,
          showChevron: false,
        ),
        PatientTodayTask(
          title: 'Hydration',
          subtitle: '8/8 glasses',
          bar: Color(0xFF2563EB),
          icon: LucideIcons.droplets,
          iconBg: Color(0xFFDBEAFE),
          done: true,
          showChevron: false,
        ),
      ],
    ),
  );

  // --- 7 ------------------------------------------------------------------
  static const _hanyAbdelRahman = PatientProfile(
    name: 'Hany Abdel-Rahman',
    id: 'CKM-5120',
    age: 67,
      stage: 'Stage 4',
    isStable: false,
    phone: '+201012345616',
    avatar: 'HA',
      egfr: 24,
    hba1c: 9.2,
    bp: '162/102',
    adherence: 55,
    lastSync: '42 min ago',
    twin: PatientTwinMetrics(
      gender: 'Male',
      heartRateBpm: 92,
      heartRateTrend: '+8',
      glucoseMgDl: 195,
      glucoseTrend: '+15',
      weightKg: 88.0,
      weightTrend: '-1.0',
      temperatureC: 36.8,
      tempTrendLabel: 'Stable',
      spo2: 92,
      spo2Trend: '-3',
      overallRiskScore: 85,
      nextCheckup: '2 Mar 2026',
      aiStabilityPercent: 55,
      riskCardio: 88,
      riskKidney: 92,
      riskMetabolic: 84,
      riskDiabetes: 78,
      glucoseWeek7: [188, 192, 190, 195, 198, 193, 195],
      medications: [
        PatientMedRow(
          name: 'Insulin lispro',
          dose: 'per scale',
          schedule: 'Meals',
          done: true,
        ),
        PatientMedRow(
          name: 'Amlodipine',
          dose: '10mg',
          schedule: '8 AM',
          done: true,
        ),
        PatientMedRow(
          name: 'Hydralazine',
          dose: '25mg',
          schedule: '8 AM & 4 PM',
          done: false,
        ),
        PatientMedRow(
          name: 'Calcitriol',
          dose: '0.5mcg',
          schedule: '3×/week',
          done: true,
        ),
      ],
      lifestyleTips: [
        'Avoid NSAIDs — cleared with nephrology',
        'Record ankle swelling in diary',
      ],
      todayTasks: [
        PatientTodayTask(
          title: 'Urgent: labs',
          subtitle: 'K+ / creatinine check today',
          bar: Color(0xFFE11D48),
          icon: LucideIcons.alertTriangle,
          iconBg: Color(0xFFFEE2E2),
          done: false,
          showChevron: true,
        ),
        PatientTodayTask(
          title: 'Insulin pre-meal',
          subtitle: 'Log units + carbs',
          bar: Color(0xFF7C3AED),
          icon: LucideIcons.pill,
          iconBg: Color(0xFFEDE9FE),
          done: false,
          showChevron: true,
        ),
        PatientTodayTask(
          title: 'Sodium cap',
          subtitle: 'Meals <1500mg today',
          bar: Color(0xFFCA8A04),
          icon: LucideIcons.apple,
          iconBg: Color(0xFFFEF9C3),
          done: true,
          showChevron: false,
        ),
      ],
    ),
  );

  // --- 8 ------------------------------------------------------------------
  static const _mariamShawky = PatientProfile(
    name: 'Mariam Shawky',
    id: 'P-1993',
    age: 52,
    stage: 'Stage 3',
    isStable: true,
    phone: '+201012345617',
    avatar: 'MS',
    egfr: 48,
    hba1c: 7.4,
    bp: '136/86',
    adherence: 86,
    lastSync: '1 h ago',
    twin: PatientTwinMetrics(
      gender: 'Female',
      heartRateBpm: 80,
      heartRateTrend: 'Stable',
      glucoseMgDl: 128,
      glucoseTrend: '-4',
      weightKg: 78.0,
      weightTrend: '-0.4',
      temperatureC: 36.7,
      tempTrendLabel: 'Stable',
      spo2: 97,
      spo2Trend: 'Stable',
      overallRiskScore: 55,
      nextCheckup: '20 Mar 2026',
      aiStabilityPercent: 91,
      riskCardio: 62,
      riskKidney: 52,
      riskMetabolic: 58,
      riskDiabetes: 44,
      glucoseWeek7: [132, 128, 130, 129, 131, 127, 128],
      medications: [
        PatientMedRow(
          name: 'Semaglutide',
          dose: '0.5mg',
          schedule: 'Wed',
          done: true,
        ),
        PatientMedRow(
          name: 'Canagliflozin',
          dose: '100mg',
          schedule: '7 AM',
          done: true,
        ),
        PatientMedRow(
          name: 'Valsartan',
          dose: '80mg',
          schedule: '8 AM',
          done: true,
        ),
        PatientMedRow(
          name: 'Pitavastatin',
          dose: '2mg',
          schedule: '9 PM',
          done: false,
        ),
      ],
      lifestyleTips: [
        'Glycemic index log for 3 days',
        'Evening walk after insulin peak',
      ],
      todayTasks: [
        PatientTodayTask(
          title: 'GLP-1 day',
          subtitle: 'Nausea? Report in app',
          bar: Color(0xFF7C3AED),
          icon: LucideIcons.pill,
          iconBg: Color(0xFFEDE9FE),
          done: true,
          showChevron: true,
        ),
        PatientTodayTask(
          title: 'Foot check',
          subtitle: 'Visual + monofilament weekly',
          bar: Color(0xFF10B981),
          icon: LucideIcons.personStanding,
          iconBg: Color(0xFFD1FAE5),
          done: false,
          showChevron: false,
        ),
        PatientTodayTask(
          title: 'Water',
          subtitle: '7/8 (avoid with late GLP-1 if nauseous)',
          bar: Color(0xFF2563EB),
          icon: LucideIcons.droplets,
          iconBg: Color(0xFFDBEAFE),
          done: true,
          showChevron: false,
        ),
      ],
    ),
  );

  // --- 9 ------------------------------------------------------------------
  static const _waleedFathy = PatientProfile(
    name: 'Waleed Fathy',
    id: 'CKM-6008',
    age: 41,
      stage: 'Stage 1',
    isStable: true,
    phone: '+201012345618',
    avatar: 'WF',
    egfr: 92,
    hba1c: 5.9,
    bp: '114/72',
    adherence: 99,
    lastSync: '1 h ago',
    twin: PatientTwinMetrics(
      gender: 'Male',
      heartRateBpm: 68,
      heartRateTrend: 'Stable',
      glucoseMgDl: 91,
      glucoseTrend: 'Stable',
      weightKg: 81.0,
      weightTrend: '+0.2',
      temperatureC: 36.6,
      tempTrendLabel: 'Stable',
      spo2: 100,
      spo2Trend: 'Stable',
      overallRiskScore: 18,
      nextCheckup: '18 Jun 2026',
      aiStabilityPercent: 99,
      riskCardio: 24,
      riskKidney: 20,
      riskMetabolic: 22,
      riskDiabetes: 18,
      glucoseWeek7: [92, 90, 91, 89, 93, 90, 91],
      medications: [
        PatientMedRow(
          name: 'Lifestyle only',
          dose: '—',
          schedule: '—',
          done: true,
        ),
        PatientMedRow(
          name: 'Omega-3',
          dose: '1g',
          schedule: 'Lunch',
          done: true,
        ),
        PatientMedRow(
          name: 'PRN: Paracetamol',
          dose: '500mg',
          schedule: 'If pain',
          done: true,
        ),
        PatientMedRow(name: '—', dose: '—', schedule: '—', done: true),
      ],
      lifestyleTips: [
        'Maintain 10k steps on workdays',
        'Protein 1.2g/kg on training days',
      ],
      todayTasks: [
        PatientTodayTask(
          title: 'Workout',
          subtitle: 'Leg day — hydrate 500ml pre',
          bar: Color(0xFF10B981),
          icon: LucideIcons.zap,
          iconBg: Color(0xFFD1FAE5),
          done: true,
          showChevron: false,
        ),
        PatientTodayTask(
          title: 'Recovery HR',
          subtitle: 'Morning resting HR log',
          bar: Color(0xFF2563EB),
          icon: LucideIcons.heart,
          iconBg: Color(0xFFDBEAFE),
          done: false,
          showChevron: true,
        ),
        PatientTodayTask(
          title: 'Meal prep',
          subtitle: '3 balanced meals — photo log',
          bar: Color(0xFFEA580C),
          icon: LucideIcons.camera,
          iconBg: Color(0xFFFFEDD5),
          done: false,
          showChevron: false,
        ),
      ],
    ),
  );

  // --- 10 -----------------------------------------------------------------
  static const _linaGaber = PatientProfile(
    name: 'Lina Gaber',
    id: 'P-2766',
    age: 47,
    stage: 'Stage 3',
    isStable: false,
    phone: '+201012345619',
    avatar: 'LG',
    egfr: 45,
    hba1c: 8.0,
    bp: '144/92',
    adherence: 72,
    lastSync: '2 h ago',
    twin: PatientTwinMetrics(
      gender: 'Female',
      heartRateBpm: 86,
      heartRateTrend: '+5',
      glucoseMgDl: 162,
      glucoseTrend: '+6',
      weightKg: 88.0,
      weightTrend: 'Stable',
      temperatureC: 36.7,
      tempTrendLabel: 'Stable',
      spo2: 95,
      spo2Trend: '-1',
      overallRiskScore: 60,
      nextCheckup: '28 Mar 2026',
      aiStabilityPercent: 82,
      riskCardio: 70,
      riskKidney: 56,
      riskMetabolic: 64,
      riskDiabetes: 50,
      glucoseWeek7: [158, 160, 155, 162, 159, 161, 162],
      medications: [
        PatientMedRow(
          name: 'Metformin XR',
          dose: '2000mg',
          schedule: '8 AM',
          done: true,
        ),
        PatientMedRow(
          name: 'Spironolactone',
          dose: '25mg',
          schedule: '8 AM',
          done: true,
        ),
        PatientMedRow(
          name: 'Amlodipine',
          dose: '5mg',
          schedule: '8 PM',
          done: false,
        ),
        PatientMedRow(
          name: 'Fenofibrate',
          dose: '145mg',
          schedule: '9 PM',
          done: true,
        ),
      ],
      lifestyleTips: [
        'Screen time <2h after 9 PM (sleep/BP)',
        'Swap 1 sweet drink for tea',
      ],
      todayTasks: [
        PatientTodayTask(
          title: 'K+ watch',
          subtitle: 'If on spironolactone + ACE — log cramps',
          bar: Color(0xFFE11D48),
          icon: LucideIcons.alertTriangle,
          iconBg: Color(0xFFFEE2E2),
          done: false,
          showChevron: true,
        ),
        PatientTodayTask(
          title: 'Dinner carbs',
          subtitle: 'Target 45g — use scale',
          bar: Color(0xFFEA580C),
          icon: LucideIcons.apple,
          iconBg: Color(0xFFFFEDD5),
          done: true,
          showChevron: false,
        ),
        PatientTodayTask(
          title: 'Evening walk',
          subtitle: '20 min post-dinner',
          bar: Color(0xFF10B981),
          icon: LucideIcons.personStanding,
          iconBg: Color(0xFFD1FAE5),
          done: false,
          showChevron: false,
        ),
      ],
    ),
  );

  // --- 11 -----------------------------------------------------------------
  static const _hazemTalaat = PatientProfile(
    name: 'Hazem Talaat',
    id: 'CKM-7015',
    age: 55,
    stage: 'Stage 2',
    isStable: true,
    phone: '+201012345620',
    avatar: 'HT',
    egfr: 64,
    hba1c: 7.0,
    bp: '130/84',
    adherence: 84,
    lastSync: '3 h ago',
    twin: PatientTwinMetrics(
      gender: 'Male',
      heartRateBpm: 76,
      heartRateTrend: '-2',
      glucoseMgDl: 112,
      glucoseTrend: 'Stable',
      weightKg: 90.0,
      weightTrend: '-0.3',
      temperatureC: 36.6,
      tempTrendLabel: 'Stable',
      spo2: 98,
      spo2Trend: 'Stable',
      overallRiskScore: 42,
      nextCheckup: '4 Apr 2026',
      aiStabilityPercent: 95,
      riskCardio: 48,
      riskKidney: 44,
      riskMetabolic: 46,
      riskDiabetes: 38,
      glucoseWeek7: [115, 112, 114, 111, 113, 110, 112],
      medications: [
        PatientMedRow(
          name: 'Metformin',
          dose: '750mg',
          schedule: '8 AM & 6 PM',
          done: true,
        ),
        PatientMedRow(
          name: 'Irbesartan',
          dose: '150mg',
          schedule: '8 AM',
          done: true,
        ),
        PatientMedRow(
          name: 'Fenofibrate',
          dose: '48mg',
          schedule: '9 PM',
          done: true,
        ),
        PatientMedRow(
          name: 'Aspirin',
          dose: '75mg',
          schedule: '8 AM',
          done: true,
        ),
      ],
      lifestyleTips: [
        'Lunch: half plate non-starchy veg',
        'BP log 2×/week same cuff',
      ],
      todayTasks: [
        PatientTodayTask(
          title: 'Cuff calibration',
          subtitle: 'Compare with clinic value monthly',
          bar: Color(0xFF2563EB),
          icon: LucideIcons.heartPulse,
          iconBg: Color(0xFFDBEAFE),
          done: true,
          showChevron: true,
        ),
        PatientTodayTask(
          title: 'Snack plan',
          subtitle: 'Nuts 15g — pre-portioned',
          bar: Color(0xFFCA8A04),
          icon: LucideIcons.apple,
          iconBg: Color(0xFFFEF9C3),
          done: false,
          showChevron: false,
        ),
        PatientTodayTask(
          title: 'Steps',
          subtitle: '6.5k/8k so far',
          bar: Color(0xFF10B981),
          icon: LucideIcons.personStanding,
          iconBg: Color(0xFFD1FAE5),
          done: false,
          showChevron: false,
        ),
      ],
    ),
  );

  static PatientProfile _selectedPatient = patients.first;

  static PatientProfile get selectedPatient => _selectedPatient;

  static PatientProfile? patientById(String id) {
    final key = id.trim().toLowerCase();
    for (final p in patients) {
      if (p.id.toLowerCase() == key) return p;
    }
    return null;
  }

  /// Maps Firebase login id (email prefix) to a unique seeded patient profile.
  static PatientProfile resolvePatientForLogin(String loginId) {
    final key = loginId.trim().toLowerCase();
    if (key.isEmpty) return patients.first;

    final byId = patientById(key);
    if (byId != null) return byId;

    for (final p in patients) {
      final first = p.name.split(' ').first.toLowerCase();
      if (first == key || p.name.toLowerCase().contains(key)) return p;
    }

    const aliases = <String, String>{
      'rawan': 'P-2766',
      'demo': 'P-1042',
      'patient': 'P-2011',
      'test': 'P-1844',
    };
    final aliasId = aliases[key];
    if (aliasId != null) {
      return patientById(aliasId) ?? patients.first;
    }

    final idx = key.hashCode.abs() % patients.length;
    return patients[idx];
  }

  static void selectPatient(PatientProfile patient) {
    _selectedPatient = patient;
  }

  static void selectPatientForLogin(String loginId) {
    selectPatient(resolvePatientForLogin(loginId));
  }

  static List<TimelineItem> timelineFor(PatientProfile p) {
    final t = p.twin;
    final pendingMeds =
        t.medications.where((m) => !m.done).map((m) => m.name).join(', ');
    return [
      TimelineItem(
        'Digital twin recalculated',
        'Glucose ${t.glucoseMgDl} mg/dL · overall risk ${t.overallRiskScore}% for ${p.name}.',
        p.lastSync,
      ),
      TimelineItem(
        'Treatment plan synced',
        pendingMeds.isEmpty
            ? 'All ${t.medications.length} medications logged · adherence ${p.adherence}%.'
            : 'Pending: $pendingMeds · adherence ${p.adherence}%.',
        'Yesterday',
      ),
      TimelineItem(
        'Lab & vitals update',
        'eGFR ${p.egfr} · HbA1c ${p.hba1c}% · BP ${p.bp} · ${p.stage}.',
        '2 days ago',
      ),
    ];
  }

  @Deprecated('Use timelineFor(selectedPatient)')
  static List<TimelineItem> get timeline => timelineFor(_selectedPatient);

  static List<DashboardMetric> patientVitalsFor(PatientProfile p) {
    return [
    DashboardMetric(
      label: 'eGFR',
        value: '${p.egfr}',
        caption: 'ml/min/1.73m²',
      icon: LucideIcons.activity,
        color: p.egfr < 45 ? const Color(0xFFE5484D) : const Color(0xFF3FA88E),
    ),
    DashboardMetric(
      label: 'HbA1c',
        value: '${p.hba1c}%',
        caption: p.hba1c <= 7.0 ? 'at target' : 'above target',
      icon: LucideIcons.droplets,
        color: p.hba1c <= 7.0
            ? const Color(0xFF3FA88E)
            : const Color(0xFFFBBF24),
    ),
    DashboardMetric(
      label: 'Blood pressure',
        value: p.bp,
        caption: 'last sync',
      icon: LucideIcons.heartPulse,
        color: const Color(0xFF2B7DC9),
    ),
    DashboardMetric(
      label: 'Adherence',
        value: '${p.adherence}%',
      caption: 'last 14 days',
      icon: LucideIcons.checkCircle2,
        color: const Color(0xFF3FA88E),
    ),
  ];
  }

  static List<DashboardMetric> get dashboardMetrics {
    final unstable = patients.where((p) => !p.isStable).length;
    final simulations = patients.length * 31 + patients.fold<int>(
          0,
          (sum, p) => sum + p.twin.overallRiskScore,
        );
    final consultations = (patients.length * 4.8).round().clamp(8, 99);
    return [
    DashboardMetric(
      label: 'Active patients',
        value: patients.length.toString(),
        caption: 'in cohort',
      icon: LucideIcons.users,
        color: const Color(0xFF0084FF), // clinic accent (matches app theme)
    ),
    DashboardMetric(
        label: 'Unstable twins',
        value: '$unstable',
        caption: 'Review queue',
      icon: LucideIcons.alertTriangle,
        color: const Color(0xFFE5484D),
    ),
    DashboardMetric(
      label: 'Twin simulations',
      value: '$simulations',
      caption: '${(simulations * 0.29).round()} accepted',
      icon: LucideIcons.cpu,
        color: const Color(0xFF09A982),
    ),
    DashboardMetric(
      label: 'Consultations',
      value: '$consultations',
      caption: 'today',
      icon: LucideIcons.messagesSquare,
        color: const Color(0xFFF59E0B),
    ),
  ];
  }
}
