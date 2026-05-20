import 'package:flutter/foundation.dart';

/// In-memory audit trail (replace with Firestore / Postgres append-only).
class AuditLogEntry {
  AuditLogEntry({
    required this.actor,
    required this.action,
    required this.resource,
    required this.at,
  });

  final String actor; // doctor | patient | system
  final String action;
  final String resource;
  final DateTime at;
}

class AuditLog {
  AuditLog._();

  static final List<AuditLogEntry> _entries = [];

  static List<AuditLogEntry> get entries => List.unmodifiable(_entries);

  static void record({
    required String actor,
    required String action,
    required String resource,
  }) {
    final e = AuditLogEntry(
      actor: actor,
      action: action,
      resource: resource,
      at: DateTime.now(),
    );
    _entries.add(e);
    if (kDebugMode) {
      // ignore: avoid_print
      print('[AUDIT] ${e.actor} ${e.action} ${e.resource} @ ${e.at}');
    }
  }
}
