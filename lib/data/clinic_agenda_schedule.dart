import 'package:flutter/material.dart';

import 'ckm_repository.dart';

/// One clinic visit on the doctor overview agenda.
class ClinicAppointment {
  const ClinicAppointment({
    required this.start,
    required this.patientName,
    required this.patientId,
    required this.service,
    required this.status,
    required this.statusColor,
  });

  final DateTime start;
  final String patientName;
  final String patientId;
  final String service;
  final String status;
  final Color statusColor;
}

/// Deterministic, date-aware clinic schedule for the overview agenda.
abstract final class ClinicAgendaSchedule {
  static const _services = [
    'Follow-up',
    'Renal assessment',
    'Nutrition consult',
    'CKM screening',
    'Twin review',
    'Labs review',
    'Medication review',
    'Cardio risk consult',
  ];

  static const _slotHours = [9, 0, 10, 30, 11, 45, 14, 0, 15, 30, 16, 15, 17, 0];

  static DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

  static bool isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  static bool isToday(DateTime d) => isSameDay(d, DateTime.now());

  /// Monday 00:00 of the week containing [anchor].
  static DateTime mondayOfWeek(DateTime anchor) {
    final d = dateOnly(anchor);
    return d.subtract(Duration(days: d.weekday - DateTime.monday));
  }

  static List<DateTime> weekDaysContaining(DateTime anchor) {
    final start = mondayOfWeek(anchor);
    return List.generate(7, (i) => start.add(Duration(days: i)));
  }

  static int _daySeed(DateTime day) {
    final d = dateOnly(day);
    return d.year * 10000 + d.month * 100 + d.day;
  }

  /// How many visits are booked on [day] (0 on Sundays, lighter Saturdays).
  static int appointmentCountFor(DateTime day) {
    final d = dateOnly(day);
    if (d.weekday == DateTime.sunday) return 0;
    if (d.weekday == DateTime.saturday) {
      return 2 + (_daySeed(d) % 2);
    }
    return 4 + (_daySeed(d) % 3);
  }

  static bool hasAppointments(DateTime day) => appointmentCountFor(day) > 0;

  static List<ClinicAppointment> appointmentsFor(
    DateTime day, {
    DateTime? now,
  }) {
    final d = dateOnly(day);
    final count = appointmentCountFor(d);
    if (count == 0) return const [];

    final clock = now ?? DateTime.now();
    final patients = CKMRepository.patients;
    if (patients.isEmpty) return const [];

    final seed = _daySeed(d);
    final rng = _SeededRandom(seed);
    final usedPatients = <int>{};
    final results = <ClinicAppointment>[];

    for (var i = 0; i < count; i++) {
      var pi = rng.nextInt(patients.length);
      var guard = 0;
      while (usedPatients.contains(pi) && guard < patients.length) {
        pi = (pi + 1) % patients.length;
        guard++;
      }
      usedPatients.add(pi);

      final patient = patients[pi];
      final slotIndex = (i * 2) % (_slotHours.length - 1);
      final hour = _slotHours[slotIndex];
      final minute = _slotHours[slotIndex + 1];
      final start = DateTime(d.year, d.month, d.day, hour, minute);

      final service = _services[(seed + i * 3) % _services.length];
      final status = _resolveStatus(start, clock);
      results.add(
        ClinicAppointment(
          start: start,
          patientName: patient.name,
          patientId: patient.id,
          service: service,
          status: status.label,
          statusColor: status.color,
        ),
      );
    }

    results.sort((a, b) => a.start.compareTo(b.start));
    return results;
  }

  static ({String label, Color color}) _resolveStatus(
    DateTime appointmentStart,
    DateTime now,
  ) {
    final day = dateOnly(appointmentStart);
    final today = dateOnly(now);

    if (day.isBefore(today)) {
      return (label: 'Completed', color: const Color(0xFF6B7280));
    }
    if (day.isAfter(today)) {
      return (label: 'Confirmed', color: const Color(0xFF3B82F6));
    }

    final delta = appointmentStart.difference(now).inMinutes;
    if (delta < -45) {
      return (label: 'Checked In', color: const Color(0xFF10B981));
    }
    if (delta.abs() <= 30) {
      return (label: 'In Progress', color: const Color(0xFF0084FF));
    }
    if (delta > 0) {
      return (label: 'Pending', color: const Color(0xFFF59E0B));
    }
    return (label: 'Checked In', color: const Color(0xFF10B981));
  }

  static String formatTime(DateTime dt) {
    final h = dt.hour;
    final m = dt.minute.toString().padLeft(2, '0');
    final period = h >= 12 ? 'PM' : 'AM';
    final hour12 = h % 12 == 0 ? 12 : h % 12;
    return '$hour12:$m $period';
  }
}

/// Tiny deterministic PRNG (no extra deps).
final class _SeededRandom {
  _SeededRandom(this._seed);
  int _seed;

  int nextInt(int max) {
    _seed = (_seed * 1103515245 + 12345) & 0x7fffffff;
    return _seed % max;
  }
}
