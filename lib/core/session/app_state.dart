import 'package:flutter/material.dart';

/// App-wide UX: layout direction + locale (Arabic with RTL, English with LTR).
class AppState extends ChangeNotifier {
  AppState({this.rtlLayout = false});

  /// When `true`, [MaterialApp] uses Arabic locale and RTL [Directionality].
  bool rtlLayout;

  /// Web dashboard tab index for Doctor Dashboard.
  int doctorDashboardTab = 0;

  /// When set, dashboard should focus this patient id in Treatment Lab / Monitoring.
  String? doctorDashboardFocusPatientId;

  /// If true, Treatment Lab should open the What-If view for the focused patient.
  bool doctorDashboardOpenWhatIf = false;

  /// Bumped when a patient is registered/updated through intake.
  int patientRegistryVersion = 0;

  void setRtlLayout(bool value) {
    if (rtlLayout == value) return;
    rtlLayout = value;
    notifyListeners();
  }

  void setDoctorDashboardTab(int value) {
    if (doctorDashboardTab == value) return;
    doctorDashboardTab = value;
    notifyListeners();
  }

  void focusDoctorDashboardPatient({
    required String? patientId,
    bool openWhatIf = false,
    int? tab,
  }) {
    var changed = false;
    if (doctorDashboardFocusPatientId != patientId) {
      doctorDashboardFocusPatientId = patientId;
      changed = true;
    }
    if (doctorDashboardOpenWhatIf != openWhatIf) {
      doctorDashboardOpenWhatIf = openWhatIf;
      changed = true;
    }
    if (tab != null && doctorDashboardTab != tab) {
      doctorDashboardTab = tab;
      changed = true;
    }
    if (changed) notifyListeners();
  }

  void notifyPatientRegistryChanged() {
    patientRegistryVersion++;
    notifyListeners();
  }
}
