import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../core/api/models/simulation_models.dart';
import '../../core/config/app_config.dart';
import '../ckm_patient_snapshot.dart';
import '../datasources/ckm_data_source.dart';
import '../datasources/live_ckm_data_source.dart';
import '../datasources/mock_ckm_data_source.dart';
import '../models/chat_message.dart';
import '../models/clinical_models.dart';
import '../models/live_vitals.dart';
import '../patient_profile.dart';

/// Application repository — single integration entry for UI layers.
class CkmAppRepository extends ChangeNotifier {
  CkmAppRepository._({CkmDataSource? dataSource})
      : _dataSource = dataSource ?? _defaultSource();

  static final CkmAppRepository instance = CkmAppRepository._();

  static CkmDataSource _defaultSource() {
    if (AppConfig.offlineReviewMode) {
      return MockCkmDataSource();
    }
    return LiveCkmDataSource(fallback: MockCkmDataSource());
  }

  /// Test / integration override.
  static void configureForTests(CkmDataSource source) {
    instance._dataSource = source;
    instance.notifyListeners();
  }

  CkmDataSource _dataSource;
  CkmDataSource get dataSource => _dataSource;

  Stream<List<PatientProfile>> watchPatients({String? clinicId}) =>
      _dataSource.watchPatients(clinicId: clinicId);

  Stream<PatientProfile?> watchPatient(String patientId) =>
      _dataSource.watchPatient(patientId);

  Stream<CkmPatientSnapshot?> watchClinicalSnapshot(String patientId) =>
      _dataSource.watchClinicalSnapshot(patientId);

  Stream<LiveVitals> watchVitals({
    required String uid,
    required String patientId,
  }) =>
      _dataSource.watchVitals(uid: uid, patientId: patientId);

  Stream<List<ClinicalAlert>> watchAlerts(String patientId) =>
      _dataSource.watchAlerts(patientId);

  Stream<List<ChatMessage>> watchMessages(String consultationId) =>
      _dataSource.watchMessages(consultationId);

  Stream<SimulationResponse?> watchLastSimulation(String patientId) =>
      _dataSource.watchLastSimulation(patientId);

  List<PatientProfile> get patients => _dataSource.patientsSnapshot;

  List<DashboardMetric> get dashboardMetrics =>
      _dataSource.dashboardMetricsSnapshot;

  PatientProfile get selectedPatient => _dataSource.selectedPatientSnapshot;

  PatientProfile? patientById(String id) => _dataSource.patientById(id);

  CkmPatientSnapshot? clinicalSnapshotFor(String patientId) =>
      _dataSource.clinicalSnapshotFor(patientId);

  void selectPatient(PatientProfile patient) {
    _dataSource.selectPatient(patient);
    notifyListeners();
  }

  PatientProfile registerFromSnapshot(CkmPatientSnapshot snapshot) {
    final p = _dataSource.registerFromSnapshot(snapshot);
    notifyListeners();
    return p;
  }

  Future<void> saveSnapshot(CkmPatientSnapshot snapshot) async {
    await _dataSource.saveSnapshot(snapshot);
    notifyListeners();
  }

  Future<SimulationResponse> runSimulation(SimulationRequest request) =>
      _dataSource.runSimulation(request);

  Future<void> saveDecision(WhatIfDecision decision) =>
      _dataSource.saveDecision(decision);

  Future<void> sendMessage(ChatMessage message) =>
      _dataSource.sendMessage(message);

  void notifyPatientsChanged() => notifyListeners();
}
