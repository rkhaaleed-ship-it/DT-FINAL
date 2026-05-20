import '../ckm_repository.dart';

/// Contract for clinic + patient data (mock today, Firebase/HTTP later).
abstract class CkmDataSource {
  List<PatientProfile> get patients;

  /// Dashboard KPI row; may be computed from cohort.
  List<DashboardMetric> get dashboardMetrics;
}
