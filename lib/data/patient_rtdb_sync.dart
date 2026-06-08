import 'dart:async';

import 'package:firebase_database/firebase_database.dart';

/// Live Firebase RTDB listeners for patient vitals and sensor streams.
class PatientRtdbSync {
  PatientRtdbSync({FirebaseDatabase? db})
      : _db = db ?? FirebaseDatabase.instance;

  final FirebaseDatabase _db;
  StreamSubscription<DatabaseEvent>? _sensorSub;
  StreamSubscription<DatabaseEvent>? _manualSub;
  StreamSubscription<DatabaseEvent>? _profileSub;

  void attach({
    required String uid,
    void Function(Map<String, dynamic>? profile)? onProfile,
    void Function(Map<String, dynamic>? manualVitals)? onManualVitals,
    void Function(Map<String, dynamic>? sensorData)? onSensorData,
  }) {
    detach();

    if (onProfile != null) {
      _profileSub = _db.ref('patients/$uid/profile').onValue.listen((event) {
        onProfile(_mapOrNull(event.snapshot.value));
      });
    }

    if (onManualVitals != null) {
      _manualSub = _db.ref('patients/$uid/manual_vitals').onValue.listen((event) {
        onManualVitals(_mapOrNull(event.snapshot.value));
      });
    }

    if (onSensorData != null) {
      _sensorSub = _db.ref('patients/$uid/sensor_data').onValue.listen((event) {
        onSensorData(_mapOrNull(event.snapshot.value));
      });
    }
  }

  void detach() {
    _sensorSub?.cancel();
    _manualSub?.cancel();
    _profileSub?.cancel();
    _sensorSub = null;
    _manualSub = null;
    _profileSub = null;
  }

  static Map<String, dynamic>? _mapOrNull(Object? value) {
    if (value is! Map) return null;
    return Map<String, dynamic>.from(
      value.map((k, v) => MapEntry(k.toString(), v)),
    );
  }

  /// Sensor channel online flags from RTDB (`channels` map) or legacy per-patient fallback.
  static (bool heart, bool bp, bool glucose) sensorChannels({
    required Map<String, dynamic>? sensorData,
    required (bool, bool, bool) fallback,
  }) {
    final channels = sensorData?['channels'];
    if (channels is Map) {
      bool on(String key) {
        final v = channels[key];
        if (v is bool) return v;
        if (v is String) return v.toLowerCase() == 'online' || v == '1';
        if (v is num) return v != 0;
        return true;
      }

      return (
        on('heart_rate'),
        on('blood_pressure'),
        on('glucose'),
      );
    }
    return fallback;
  }
}
