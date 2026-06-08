import 'package:firebase_database/firebase_database.dart';

import '../core/api/ckm_snapshot_service.dart';
import '../core/config/app_config.dart';
import 'ckm_patient_snapshot.dart';

/// Persists doctor clinical snapshots to Firebase RTDB and optional FastAPI.
class CkmSnapshotRepository {
  CkmSnapshotRepository({
    FirebaseDatabase? db,
    CkmSnapshotService? api,
  })  : _db = db ?? FirebaseDatabase.instance,
        _api = api ?? CkmSnapshotService();

  final FirebaseDatabase _db;
  final CkmSnapshotService _api;

  Future<void> saveSnapshot(CkmPatientSnapshot snapshot) async {
    try {
      final ref = _db.ref('clinical_snapshots/${snapshot.patientId}');
      await ref.set(snapshot.toFirebaseJson());
    } catch (_) {
      if (!AppConfig.offlineReviewMode) rethrow;
    }

    try {
      await _api.postSnapshot(snapshot);
    } on SnapshotException {
      // API sync is best-effort until container URL is live.
    }
  }
}
