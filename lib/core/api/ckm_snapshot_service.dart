import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../../data/ckm_patient_snapshot.dart';
import '../config/api_config.dart';
import '../logging/safe_log.dart' show safeLogDeveloper;

/// Optional POST /api/snapshot when container URL is configured.
class CkmSnapshotService {
  CkmSnapshotService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  Future<void> postSnapshot(CkmPatientSnapshot snapshot) async {
    if (!ApiConfig.isConfigured) return;

    try {
      final response = await _client
          .post(
            ApiConfig.snapshotUri(),
            headers: ApiConfig.jsonHeaders,
            body: jsonEncode(snapshot.toApiJson()),
          )
          .timeout(ApiConfig.requestTimeout);

      if (response.statusCode < 200 || response.statusCode >= 300) {
        safeLogDeveloper('snapshot_http', response.statusCode);
        throw SnapshotException(
          'Snapshot API failed (HTTP ${response.statusCode}).',
        );
      }
    } catch (e, st) {
      safeLogDeveloper('snapshot_error', e);
      if (kDebugMode) {
        debugPrintStack(stackTrace: st);
      }
      rethrow;
    }
  }
}

class SnapshotException implements Exception {
  SnapshotException(this.message);
  final String message;

  @override
  String toString() => message;
}
