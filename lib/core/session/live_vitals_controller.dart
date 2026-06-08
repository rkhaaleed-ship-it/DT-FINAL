import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../../data/models/live_vitals.dart';
import '../../data/models/sensor_connection_state.dart';
import '../../data/patient_identity.dart';
import '../../data/patient_profile.dart';
import '../../data/repositories/ckm_app_repository.dart';
import '../auth/app_role.dart';

/// Shared reactive vitals state for patient monitoring surfaces.
class LiveVitalsController extends ChangeNotifier {
  LiveVitalsController({CkmAppRepository? repository})
      : _repository = repository ?? CkmAppRepository.instance;

  final CkmAppRepository _repository;
  StreamSubscription<LiveVitals>? _sub;

  LiveVitals _vitals = const LiveVitals(connection: SensorConnectionState.unknown);
  bool _loading = true;
  String? _error;

  LiveVitals get vitals => _vitals;
  bool get loading => _loading;
  String? get error => _error;
  SensorConnectionState get connection => _vitals.connection;

  Future<void> attach({
    required PatientProfile patient,
    AppRole role = AppRole.patient,
  }) async {
    _sub?.cancel();
    _loading = true;
    _error = null;
    notifyListeners();

    final authUid = FirebaseAuth.instance.currentUser?.uid;
    if (authUid == null) {
      _vitals = LiveVitals(
        glucoseMgDl: patient.twin.glucoseMgDl,
        weightKg: patient.twin.weightKg,
        bloodPressure: patient.bp,
        heartRateBpm: patient.twin.heartRateBpm,
        spo2: patient.twin.spo2,
        temperatureC: patient.twin.temperatureC,
        updatedAt: DateTime.now(),
        connection: SensorConnectionState.offline,
        source: LiveVitalsSource.manual,
      );
      _loading = false;
      notifyListeners();
      return;
    }

    final vitalsUid = await PatientIdentity.vitalsStreamUid(
      patientId: patient.id,
      authUid: authUid,
      isDoctor: role == AppRole.doctor,
    );

    if (vitalsUid == null) {
      _loading = false;
      notifyListeners();
      return;
    }

    _sub = _repository
        .watchVitals(uid: vitalsUid, patientId: patient.id)
        .listen(
      (v) {
        _vitals = v;
        _loading = false;
        _error = null;
        notifyListeners();
      },
      onError: (Object e) {
        _error = e.toString();
        _loading = false;
        notifyListeners();
      },
    );
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
