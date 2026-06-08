import 'dart:async';

import 'package:firebase_database/firebase_database.dart';

import '../../core/api/ckm_simulation_service.dart';
import '../../core/api/models/simulation_models.dart';
import '../../core/config/app_config.dart';
import '../ckm_patient_snapshot.dart';
import '../ckm_snapshot_repository.dart';
import '../models/chat_message.dart';
import '../models/clinical_models.dart';
import '../models/live_vitals.dart';
import '../models/sensor_connection_state.dart';
import '../patient_profile.dart';
import '../repositories/chat_repository.dart';
import 'ckm_data_source.dart';
import 'mock_ckm_data_source.dart';

/// Live integration hooks — Firebase RTDB + Azure API with mock cohort fallback.
class LiveCkmDataSource implements CkmDataSource {
  LiveCkmDataSource({
    FirebaseDatabase? db,
    CkmSnapshotRepository? snapshots,
    CkmSimulationService? simulation,
    ChatRepository? chat,
    MockCkmDataSource? fallback,
  })  : _db = db ?? FirebaseDatabase.instance,
        _snapshots = snapshots ?? CkmSnapshotRepository(),
        _simulation = simulation ?? CkmSimulationService(),
        _chat = chat ?? ChatRepository(),
        _fallback = fallback ?? MockCkmDataSource();

  final FirebaseDatabase _db;
  final CkmSnapshotRepository _snapshots;
  final CkmSimulationService _simulation;
  final ChatRepository _chat;
  final MockCkmDataSource _fallback;

  @override
  Stream<List<PatientProfile>> watchPatients({String? clinicId}) {
    // TODO(Firebase team): Firestore `patients` where clinicId == clinicId
    return _fallback.watchPatients(clinicId: clinicId);
  }

  @override
  Stream<PatientProfile?> watchPatient(String patientId) {
    return _fallback.watchPatient(patientId);
  }

  @override
  Stream<CkmPatientSnapshot?> watchClinicalSnapshot(String patientId) {
    final ref = _db.ref('clinical_snapshots/$patientId');
    return ref.onValue.map((event) {
      final v = event.snapshot.value;
      if (v is! Map) return _fallback.clinicalSnapshotFor(patientId);
      return CkmPatientSnapshot.fromFirebaseJson(
        Map<String, dynamic>.from(v.map((k, val) => MapEntry(k.toString(), val))),
      );
    });
  }

  @override
  Stream<LiveVitals> watchVitals({
    required String uid,
    required String patientId,
  }) {
    final manualRef = _db.ref('patients/$uid/manual_vitals');
    final sensorRef = _db.ref('patients/$uid/sensor_data');

    final ctrl = StreamController<LiveVitals>.broadcast();
    Map<String, dynamic>? manual;
    Map<String, dynamic>? sensor;

    void emit() {
      final channels = sensor?['channels'];
      final channelStatus = channels is Map
          ? SensorChannelStatus.fromRtdbChannels(
              Map<String, dynamic>.from(
                channels.map((k, v) => MapEntry(k.toString(), v)),
              ),
            )
          : const SensorChannelStatus();

      final updatedAt = _parseUpdated(manual?['updated_at'] ?? sensor?['updated_at']);
      final hasRecent = updatedAt != null &&
          DateTime.now().difference(updatedAt) <= const Duration(minutes: 5);

      var connection = channelStatus.deriveConnection(hasRecentData: hasRecent);
      if (AppConfig.offlineReviewMode && connection == SensorConnectionState.offline) {
        connection = SensorConnectionState.demo;
      }

      final profile = _fallback.patientById(patientId) ??
          _fallback.selectedPatientSnapshot;

      ctrl.add(
        LiveVitals(
          glucoseMgDl: _int(manual?['sugar'] ?? manual?['glucose']) ??
              _int(sensor?['glucose']) ??
              profile.twin.glucoseMgDl,
          weightKg: _double(manual?['weight']) ??
              _double(sensor?['weight']) ??
              profile.twin.weightKg,
          bloodPressure: manual?['pressure']?.toString() ??
              sensor?['pressure']?.toString() ??
              profile.bp,
          heartRateBpm: _int(sensor?['heart_rate']) ?? profile.twin.heartRateBpm,
          spo2: _int(sensor?['spo2']) ?? profile.twin.spo2,
          temperatureC: _double(sensor?['temperature']) ?? profile.twin.temperatureC,
          updatedAt: updatedAt ?? DateTime.now(),
          connection: connection,
          source: sensor != null ? LiveVitalsSource.merged : LiveVitalsSource.manual,
        ),
      );
    }

    final subs = <StreamSubscription<DatabaseEvent>>[
      manualRef.onValue.listen((e) {
        final v = e.snapshot.value;
        manual = v is Map
            ? Map<String, dynamic>.from(v.map((k, val) => MapEntry(k.toString(), val)))
            : null;
        emit();
      }),
      sensorRef.onValue.listen((e) {
        final v = e.snapshot.value;
        sensor = v is Map
            ? Map<String, dynamic>.from(v.map((k, val) => MapEntry(k.toString(), val)))
            : null;
        emit();
      }),
    ];

    ctrl.onCancel = () async {
      for (final s in subs) {
        await s.cancel();
      }
    };

    emit();
    return ctrl.stream;
  }

  @override
  Stream<List<ClinicalAlert>> watchAlerts(String patientId) {
    final ref = _db.ref('alerts/$patientId');
    return ref.onValue.map((event) {
      final v = event.snapshot.value;
      if (v is! List) return const <ClinicalAlert>[];
      return v
          .whereType<Map>()
          .map((e) => ClinicalAlert.fromJson(
                Map<String, dynamic>.from(e.map((k, val) => MapEntry(k.toString(), val))),
              ))
          .toList();
    });
  }

  @override
  Stream<List<ChatMessage>> watchMessages(String consultationId) {
    return _chat.watchMessages(consultationId);
  }

  @override
  Stream<SimulationResponse?> watchLastSimulation(String patientId) async* {
    yield null;
  }

  @override
  List<PatientProfile> get patientsSnapshot => _fallback.patientsSnapshot;

  @override
  List<DashboardMetric> get dashboardMetricsSnapshot =>
      _fallback.dashboardMetricsSnapshot;

  @override
  PatientProfile get selectedPatientSnapshot => _fallback.selectedPatientSnapshot;

  @override
  PatientProfile? patientById(String id) => _fallback.patientById(id);

  @override
  CkmPatientSnapshot? clinicalSnapshotFor(String patientId) =>
      _fallback.clinicalSnapshotFor(patientId);

  @override
  void selectPatient(PatientProfile patient) => _fallback.selectPatient(patient);

  @override
  PatientProfile registerFromSnapshot(CkmPatientSnapshot snapshot) =>
      _fallback.registerFromSnapshot(snapshot);

  @override
  Future<void> saveSnapshot(CkmPatientSnapshot snapshot) async {
    await _snapshots.saveSnapshot(snapshot);
    _fallback.registerFromSnapshot(snapshot);
  }

  @override
  Future<SimulationResponse> runSimulation(SimulationRequest request) {
    return _simulation.runSimulation(
      patientId: request.patientId,
      treatmentText: request.drugs.join(', '),
      scenarioName: request.scenarioName,
    );
  }

  @override
  Future<void> saveDecision(WhatIfDecision decision) {
    return _fallback.saveDecision(decision);
  }

  @override
  Future<void> sendMessage(ChatMessage message) {
    return _chat.sendMessage(message);
  }

  @override
  Future<void> updateMedicationAdherence({
    required String patientId,
    required String medicationName,
    required bool done,
  }) {
    return _fallback.updateMedicationAdherence(
      patientId: patientId,
      medicationName: medicationName,
      done: done,
    );
  }

  @override
  Future<void> updateTaskDone({
    required String patientId,
    required String taskTitle,
    required bool done,
  }) {
    return _fallback.updateTaskDone(
      patientId: patientId,
      taskTitle: taskTitle,
      done: done,
    );
  }

  static DateTime? _parseUpdated(Object? v) {
    if (v == null) return null;
    return DateTime.tryParse(v.toString());
  }

  static int? _int(Object? v) {
    if (v == null) return null;
    if (v is num) return v.round();
    return int.tryParse(v.toString());
  }

  static double? _double(Object? v) {
    if (v == null) return null;
    if (v is num) return v.toDouble();
    return double.tryParse(v.toString());
  }
}
