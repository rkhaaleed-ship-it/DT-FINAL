import 'app_role.dart';

/// In-memory auth session mirrored from Firebase + persisted role hint.
class AuthSession {
  const AuthSession({
    this.uid,
    this.email,
    this.role = AppRole.none,
    this.clinicId,
    this.linkedPatientId,
  });

  final String? uid;
  final String? email;
  final AppRole role;
  final String? clinicId;
  final String? linkedPatientId;

  bool get isAuthenticated => uid != null && uid!.isNotEmpty && role.isAuthenticated;

  bool get isPatient => role == AppRole.patient;

  bool get isDoctor => role == AppRole.doctor;

  AuthSession copyWith({
    String? uid,
    String? email,
    AppRole? role,
    String? clinicId,
    String? linkedPatientId,
  }) {
    return AuthSession(
      uid: uid ?? this.uid,
      email: email ?? this.email,
      role: role ?? this.role,
      clinicId: clinicId ?? this.clinicId,
      linkedPatientId: linkedPatientId ?? this.linkedPatientId,
    );
  }

  static const empty = AuthSession();
}
