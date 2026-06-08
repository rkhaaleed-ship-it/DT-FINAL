import 'package:flutter/material.dart';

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
