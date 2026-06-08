import '../../core/api/models/simulation_models.dart';
import '../ckm_patient_snapshot.dart';
import '../models/chat_message.dart';
import '../models/clinical_models.dart';
import '../models/live_vitals.dart';
import '../patient_profile.dart';

/// Integration contract for clinic + patient data (mock or live).
abstract class CkmDataSource {
  Stream<List<PatientProfile>> watchPatients({String? clinicId});

  Stream<PatientProfile?> watchPatient(String patientId);

  Stream<CkmPatientSnapshot?> watchClinicalSnapshot(String patientId);

  Stream<LiveVitals> watchVitals({required String uid, required String patientId});

  Stream<List<ClinicalAlert>> watchAlerts(String patientId);

  Stream<List<ChatMessage>> watchMessages(String consultationId);

  Stream<SimulationResponse?> watchLastSimulation(String patientId);

  List<PatientProfile> get patientsSnapshot;

  List<DashboardMetric> get dashboardMetricsSnapshot;

  PatientProfile get selectedPatientSnapshot;

  PatientProfile? patientById(String id);

  CkmPatientSnapshot? clinicalSnapshotFor(String patientId);

  void selectPatient(PatientProfile patient);

  PatientProfile registerFromSnapshot(CkmPatientSnapshot snapshot);

  Future<void> saveSnapshot(CkmPatientSnapshot snapshot);

  Future<SimulationResponse> runSimulation(SimulationRequest request);

  Future<void> saveDecision(WhatIfDecision decision);

  Future<void> sendMessage(ChatMessage message);

  Future<void> updateMedicationAdherence({
    required String patientId,
    required String medicationName,
    required bool done,
  });

  Future<void> updateTaskDone({
    required String patientId,
    required String taskTitle,
    required bool done,
  });
}
