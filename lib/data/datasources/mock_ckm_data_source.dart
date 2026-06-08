import 'dart:async';

import '../../core/api/ckm_simulation_service.dart';
import '../../core/api/models/simulation_models.dart';
import '../../core/config/app_config.dart';
import '../ckm_patient_snapshot.dart';
import '../ckm_repository.dart';
import '../ckm_snapshot_repository.dart';
import '../models/chat_message.dart';
import '../models/clinical_models.dart';
import '../models/live_vitals.dart';
import '../models/sensor_connection_state.dart';
import '../patient_profile.dart';
import '../repositories/chat_repository.dart';
import 'ckm_data_source.dart';

/// Local mock + in-memory registry — wraps [CKMRepository] seed cohort.
class MockCkmDataSource implements CkmDataSource {
  MockCkmDataSource({
    CkmSnapshotRepository? snapshots,
    CkmSimulationService? simulation,
    ChatRepository? chat,
  })  : _snapshots = snapshots ?? CkmSnapshotRepository(),
        _simulation = simulation ?? CkmSimulationService(),
        _chat = chat ?? ChatRepository();

  final CkmSnapshotRepository _snapshots;
  final CkmSimulationService _simulation;
  final ChatRepository _chat;

  final _patientsCtrl = StreamController<List<PatientProfile>>.broadcast();
  final _selectedCtrl = StreamController<PatientProfile>.broadcast();
  final Map<String, StreamController<LiveVitals>> _vitalsCtrls = {};
  final Map<String, WhatIfDecision> _decisions = {};

  void _emitPatients() {
    if (!_patientsCtrl.isClosed) {
      _patientsCtrl.add(CKMRepository.patients);
    }
    if (!_selectedCtrl.isClosed) {
      _selectedCtrl.add(CKMRepository.selectedPatient);
    }
  }

  @override
  Stream<List<PatientProfile>> watchPatients({String? clinicId}) {
    _emitPatients();
    return _patientsCtrl.stream;
  }

  @override
  Stream<PatientProfile?> watchPatient(String patientId) async* {
    yield patientById(patientId);
    await for (final list in watchPatients()) {
      yield list.where((p) => p.id == patientId).firstOrNull;
    }
  }

  @override
  Stream<CkmPatientSnapshot?> watchClinicalSnapshot(String patientId) async* {
    yield clinicalSnapshotFor(patientId);
    await for (final _ in watchPatients()) {
      yield clinicalSnapshotFor(patientId);
    }
  }

  @override
  Stream<LiveVitals> watchVitals({
    required String uid,
    required String patientId,
  }) {
    final key = '$uid::$patientId';
    final ctrl = _vitalsCtrls.putIfAbsent(
      key,
      () => StreamController<LiveVitals>.broadcast(),
    );
    final p = patientById(patientId) ?? selectedPatientSnapshot;
    ctrl.add(
      LiveVitals(
        glucoseMgDl: p.twin.glucoseMgDl,
        weightKg: p.twin.weightKg,
        bloodPressure: p.bp,
        heartRateBpm: p.twin.heartRateBpm,
        spo2: p.twin.spo2,
        temperatureC: p.twin.temperatureC,
        updatedAt: DateTime.now(),
        connection: AppConfig.offlineReviewMode
            ? SensorConnectionState.demo
            : SensorConnectionState.unknown,
        source: LiveVitalsSource.manual,
      ),
    );
    return ctrl.stream;
  }

  void pushLiveVitals({
    required String uid,
    required String patientId,
    required LiveVitals vitals,
  }) {
    final key = '$uid::$patientId';
    final ctrl = _vitalsCtrls[key];
    if (ctrl != null && !ctrl.isClosed) ctrl.add(vitals);
  }

  @override
  Stream<List<ClinicalAlert>> watchAlerts(String patientId) async* {
    yield const [];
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
  List<PatientProfile> get patientsSnapshot => CKMRepository.patients;

  @override
  List<DashboardMetric> get dashboardMetricsSnapshot =>
      CKMRepository.dashboardMetrics;

  @override
  PatientProfile get selectedPatientSnapshot => CKMRepository.selectedPatient;

  @override
  PatientProfile? patientById(String id) => CKMRepository.patientById(id);

  @override
  CkmPatientSnapshot? clinicalSnapshotFor(String patientId) =>
      CKMRepository.clinicalSnapshotFor(patientId);

  @override
  void selectPatient(PatientProfile patient) {
    CKMRepository.selectPatient(patient);
    _emitPatients();
  }

  @override
  PatientProfile registerFromSnapshot(CkmPatientSnapshot snapshot) {
    final profile = CKMRepository.registerFromSnapshot(snapshot);
    _emitPatients();
    return profile;
  }

  @override
  Future<void> saveSnapshot(CkmPatientSnapshot snapshot) async {
    await _snapshots.saveSnapshot(snapshot);
    registerFromSnapshot(snapshot);
  }

  @override
  Future<SimulationResponse> runSimulation(SimulationRequest request) async {
    return _simulation.runSimulation(
      patientId: request.patientId,
      treatmentText: request.drugs.join(', '),
      scenarioName: request.scenarioName,
    );
  }

  @override
  Future<void> saveDecision(WhatIfDecision decision) async {
    _decisions[decision.patientId] = decision;
  }

  @override
  Future<void> sendMessage(ChatMessage message) async {
    await _chat.sendMessage(message);
  }

  @override
  Future<void> updateMedicationAdherence({
    required String patientId,
    required String medicationName,
    required bool done,
  }) async {
    // Hook for backend — mock no-op until live twin API wired.
  }

  @override
  Future<void> updateTaskDone({
    required String patientId,
    required String taskTitle,
    required bool done,
  }) async {
    // Hook for backend.
  }

  void dispose() {
    _patientsCtrl.close();
    _selectedCtrl.close();
    for (final c in _vitalsCtrls.values) {
      c.close();
    }
  }
}

extension _FirstOrNull<E> on Iterable<E> {
  E? get firstOrNull {
    final it = iterator;
    if (!it.moveNext()) return null;
    return it.current;
  }
}
