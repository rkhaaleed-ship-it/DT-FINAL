import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';

import 'ckm_repository.dart';

/// Binds [CKMRepository.selectedPatient] to the authenticated Firebase user.
class PatientIdentity {
  PatientIdentity._();

  static Future<void> bindAuthenticatedUser({String? loginId}) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid != null) {
      try {
        final snap =
            await FirebaseDatabase.instance.ref('patients/$uid/profile').get();
        if (snap.exists && snap.value is Map) {
          final data = Map<String, dynamic>.from(
            (snap.value as Map).map((k, v) => MapEntry(k.toString(), v)),
          );
          final linked = data['linked_patient_id']?.toString();
          if (linked != null && linked.isNotEmpty) {
            final profile = CKMRepository.patientById(linked);
            if (profile != null) {
              CKMRepository.selectPatient(profile);
              return;
            }
          }
        }
      } catch (_) {
        // Fall through to login-id resolution.
      }
    }

    if (loginId != null && loginId.trim().isNotEmpty) {
      CKMRepository.selectPatientForLogin(loginId);
    }
  }

  static String loginKeyFromEmail(String email) {
    final trimmed = email.trim().toLowerCase();
    final at = trimmed.indexOf('@');
    if (at <= 0) return trimmed;
    return trimmed.substring(0, at);
  }

  /// Maps business patient id (P-1042) → Firebase Auth uid for RTDB vitals paths.
  static Future<String?> firebaseUidForPatient(String patientId) async {
    try {
      final snap = await FirebaseDatabase.instance
          .ref('patient_links/$patientId/firebase_uid')
          .get();
      if (!snap.exists || snap.value == null) return null;
      final uid = snap.value.toString().trim();
      return uid.isEmpty ? null : uid;
    } catch (_) {
      return null;
    }
  }

  /// Patient streams own uid; doctor resolves linked patient uid when available.
  static Future<String?> vitalsStreamUid({
    required String patientId,
    required String? authUid,
    required bool isDoctor,
  }) async {
    if (authUid == null) return null;
    if (!isDoctor) return authUid;
    return await firebaseUidForPatient(patientId) ?? authUid;
  }
}
