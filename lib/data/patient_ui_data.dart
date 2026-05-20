import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';

/// Mock UI content for patient app screens (Firebase/AI can replace later).
abstract final class PatientUiData {
  static const overallRisk = 62;
  static const nextCheckup = 'Mar 15';
  static const aiStabilityPercent = 94;

  static const doctorName = 'Dr. Sarah Ahmed';
  static const doctorSpecialty = 'Cardiology';

  static const List<({int score, Color color, String label})> riskBreakdown = [
    (score: 72, color: Color(0xFFE11D48), label: 'Cardiovascular'),
    (score: 58, color: Color(0xFFF59E0B), label: 'Kidney Disease'),
    (score: 65, color: Color(0xFFF59E0B), label: 'Metabolic'),
    (score: 48, color: Color(0xFF2563EB), label: 'Diabetes Comp.'),
  ];

  static const List<
    ({
      IconData icon,
      String title,
      String badge,
      String body,
      Color badgeBg,
      Color badgeFg,
    })
  >
  ckmTriadItems = [
    (
      icon: LucideIcons.flaskConical,
      title: 'Sugar & Diabetes',
      badge: 'Critical',
      body:
          'High sugar acts as a primary driver of damage. High levels are currently accelerating your kidney and heart risks.',
      badgeBg: Color(0xFFE11D48),
      badgeFg: Colors.white,
    ),
    (
      icon: LucideIcons.activity,
      title: 'Kidney Protection',
      badge: 'Critical',
      body:
          'Your kidneys are under dual pressure from blood sugar and blood pressure overlap.',
      badgeBg: Color(0xFFE11D48),
      badgeFg: Colors.white,
    ),
    (
      icon: LucideIcons.heart,
      title: 'Heart Stability',
      badge: 'Attention',
      body:
          'Cardiovascular health depends on stabilizing your metabolic and renal markers simultaneously.',
      badgeBg: Color(0xFFF59E0B),
      badgeFg: Color(0xFF78350F),
    ),
  ];

  static final List<
    ({
      String title,
      String subtitle,
      Color bar,
      IconData icon,
      Color iconBg,
      bool done,
      bool showChevron,
    })
  >
  todayTasks = [
    (
      title: 'Medication Alert',
      subtitle: 'Take 1 dose of Metformin (8:00 AM)',
      bar: const Color(0xFFE11D48),
      icon: LucideIcons.alertTriangle,
      iconBg: const Color(0xFFFEE2E2),
      done: false,
      showChevron: true,
    ),
    (
      title: 'Drink Water',
      subtitle: 'Goal: 8/8 glasses (Stay hydrated)',
      bar: const Color(0xFF2563EB),
      icon: LucideIcons.droplets,
      iconBg: const Color(0xFFDBEAFE),
      done: true,
      showChevron: false,
    ),
    (
      title: 'Daily Activity',
      subtitle: 'Complete 15-min light walk',
      bar: const Color(0xFF10B981),
      icon: LucideIcons.activity,
      iconBg: const Color(0xFFD1FAE5),
      done: false,
      showChevron: false,
    ),
  ];

  static const List<({String name, String dose, String schedule, bool done})>
  medications = [
    (name: 'Metformin', dose: '1000mg', schedule: '8 AM & 8 PM', done: true),
    (name: 'Losartan', dose: '50mg', schedule: '8 AM', done: true),
    (name: 'Atorvastatin', dose: '20mg', schedule: '9 PM', done: false),
    (name: 'Empagliflozin', dose: '10mg', schedule: '7 AM', done: true),
  ];

  static const lifestyleTips = <String>[
    'Follow DASH diet - low sodium',
    '30 min walk today',
  ];

  static const glucoseDays = <String>[
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat',
    'Sun',
  ];

  static List<({String text, bool fromPatient, String time})>
  chatMessagesForName(String firstName) {
    return [
      (
        text:
            'Hello {name}, looking at your digital twin data, I see the spike. How are you feeling now?',
        fromPatient: false,
        time: '09:12 AM',
      ),
      (
        text: "I'm a bit dizzy, but otherwise okay.",
        fromPatient: true,
        time: '09:14 AM',
      ),
      (
        text:
            'Understood. Please rest for 30 minutes and log your BP again. I\'ve sent the updated plan to your dashboard.',
        fromPatient: false,
        time: '09:16 AM',
      ),
    ];
  }
}
