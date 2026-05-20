import '../ckm_repository.dart';
import 'ckm_data_source.dart';

/// Local mock — delegates to [CKMRepository] seed data.
class MockCkmDataSource implements CkmDataSource {
  const MockCkmDataSource();

  @override
  List<PatientProfile> get patients => CKMRepository.patients;

  @override
  List<DashboardMetric> get dashboardMetrics => CKMRepository.dashboardMetrics;
}
