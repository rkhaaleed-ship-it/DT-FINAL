import 'package:flutter/material.dart';

import 'ckm_patient_snapshot.dart';
import 'ckm_repository.dart';
import 'patient_profile.dart';
import 'repositories/ckm_app_repository.dart';

export 'repositories/ckm_app_repository.dart';

/// Preferred clinical data access for UI — delegates to [CkmAppRepository].
abstract final class ClinicalData {
  static CkmAppRepository get repo => CkmAppRepository.instance;

  static List<PatientProfile> get patients => repo.patients;

  static PatientProfile get selectedPatient => repo.selectedPatient;

  static List<DashboardMetric> get dashboardMetrics => repo.dashboardMetrics;

  static PatientProfile? patientById(String id) => repo.patientById(id);

  static CkmPatientSnapshot? clinicalSnapshotFor(String patientId) =>
      repo.clinicalSnapshotFor(patientId);

  static void selectPatient(PatientProfile patient) => repo.selectPatient(patient);

  static PatientProfile registerFromSnapshot(CkmPatientSnapshot snapshot) =>
      repo.registerFromSnapshot(snapshot);

  static List<TimelineItem> timelineFor(PatientProfile p) =>
      CKMRepository.timelineFor(p);

  static List<DashboardMetric> patientVitalsFor(PatientProfile p) =>
      CKMRepository.patientVitalsFor(p);
}
