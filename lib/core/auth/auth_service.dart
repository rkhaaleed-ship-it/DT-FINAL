import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../data/patient_identity.dart';
import '../../data/repositories/ckm_app_repository.dart';
import 'app_role.dart';
import 'auth_session.dart';

/// Firebase auth + role persistence for route guards and splash routing.
class AuthService extends ChangeNotifier {
  AuthService({FirebaseAuth? auth}) : _auth = auth ?? FirebaseAuth.instance {
    _sub = _auth.authStateChanges().listen(_onAuthChanged);
    _restoreFromCurrentUser();
  }

  static const _roleKey = 'ckm_auth_role';
  static const _clinicKey = 'ckm_clinic_id';

  final FirebaseAuth _auth;
  StreamSubscription<User?>? _sub;

  AuthSession _session = AuthSession.empty;
  AuthSession get session => _session;

  bool get isAuthenticated => _session.isAuthenticated;

  Future<void> _restoreFromCurrentUser() async {
    final user = _auth.currentUser;
    if (user == null) {
      _session = AuthSession.empty;
      notifyListeners();
      return;
    }
    final prefs = await SharedPreferences.getInstance();
    final roleName = prefs.getString(_roleKey);
    final role = AppRole.values.firstWhere(
      (r) => r.name == roleName,
      orElse: () => _inferRoleFromEmail(user.email),
    );
    _session = AuthSession(
      uid: user.uid,
      email: user.email,
      role: role,
      clinicId: prefs.getString(_clinicKey),
    );
    notifyListeners();
  }

  void _onAuthChanged(User? user) {
    if (user == null) {
      _session = AuthSession.empty;
      notifyListeners();
      return;
    }
    unawaited(_restoreFromCurrentUser());
  }

  AppRole _inferRoleFromEmail(String? email) {
    final e = email?.trim().toLowerCase() ?? '';
    if (e.endsWith('@twin.com')) return AppRole.patient;
    return AppRole.doctor;
  }

  Future<void> persistRole(AppRole role, {String? clinicId}) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_roleKey, role.name);
    if (clinicId != null && clinicId.isNotEmpty) {
      await prefs.setString(_clinicKey, clinicId);
    }
    final user = _auth.currentUser;
    _session = AuthSession(
      uid: user?.uid,
      email: user?.email,
      role: role,
      clinicId: clinicId ?? _session.clinicId,
    );
    notifyListeners();
  }

  Future<void> onPatientSignedIn({String? loginId}) async {
    await persistRole(AppRole.patient);
    await PatientIdentity.bindAuthenticatedUser(loginId: loginId);
    CkmAppRepository.instance.notifyPatientsChanged();
  }

  Future<void> onDoctorSignedIn({String? clinicId}) async {
    await persistRole(AppRole.doctor, clinicId: clinicId);
    final user = _auth.currentUser;
    if (user != null) {
      try {
        await FirebaseDatabase.instance.ref('doctors/${user.uid}').update({
          'email': user.email,
          'clinic_id': clinicId ?? 'default-clinic',
          'updated_at': ServerValue.timestamp,
        });
      } catch (_) {
        // Best-effort until Firebase team deploys rules / provisioning.
      }
    }
    CkmAppRepository.instance.notifyPatientsChanged();
  }

  Future<void> sendPasswordReset(String email) async {
    await _auth.sendPasswordResetEmail(email: email.trim());
  }

  Future<void> signOut() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_roleKey);
    await _auth.signOut();
    _session = AuthSession.empty;
    notifyListeners();
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
