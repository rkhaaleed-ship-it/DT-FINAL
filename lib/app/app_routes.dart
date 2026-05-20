import 'package:flutter/material.dart';

import '../core/locale/app_locale_service.dart';
import '../core/locale/locale_scope_host.dart';
import '../core/ui/ckm_web_mobile_frame.dart';
import '../data/ckm_repository.dart';
import '../features/auth/auth_screens.dart';
import '../features/auth/signup_screen.dart';
import '../features/doctor_dashboard/doctor_dashboard_screen.dart';
import '../features/doctor_mobile/doctor_mobile_screens.dart';
import '../features/patient/patient_body_screen.dart';
import '../features/patient/patient_screens.dart';

/// Phone-style shell on web; full screen on real devices.
Widget _f(Widget child) => CkmWebMobileFrame(child: child);

Widget _shared(Widget child) =>
    _f(LocaleScopeHost(scope: AppLocaleScope.shared, child: child));

Widget _doctorMobile(Widget child) => _f(
      LocaleScopeHost(scope: AppLocaleScope.doctorMobile, child: child),
    );

Widget _patient(Widget child) => _f(
      LocaleScopeHost(scope: AppLocaleScope.patient, child: child),
    );

Widget _dashboard(Widget child) => LocaleScopeHost(
      scope: AppLocaleScope.doctorDashboard,
      child: child,
    );

class AppRoutes {
  static const splash = '/';
  static const role = '/role';
  static const doctorLogin = '/doctor/login';
  static const doctorHome = '/doctor/mobile';
  static const doctorNewPatient = '/doctor/new-patient';
  static const doctorPatients = '/doctor/patients';
  static const doctorPatientDetail = '/doctor/patient-detail';
  static const doctorEditPatient = '/doctor/edit-patient';
  static const doctorAi = '/doctor/ai';
  static const doctorTreatment = '/doctor/treatment';
  static const doctorWhatIf = '/doctor/what-if';
  static const doctorMonitor = '/doctor/monitor';
  static const doctorChat = '/doctor/chat';
  static const doctorSettings = '/doctor/settings';
  static const doctorDashboard = '/doctor/dashboard';
  static const doctorDashboardNewPatient = '/doctor/dashboard/new-patient';
  static const doctorDashboardEditPatient = '/doctor/dashboard/edit-patient';
  static const doctorDashboardAi = '/doctor/dashboard/ai';
  static const patientLogin = '/patient/login';
  static const patientSignUp = '/patient/signup';
  static const patientHome = '/patient/home';
  static const patientBody = '/patient/body';
  static const patientVitals = '/patient/vitals';
  static const patientRisk = '/patient/risk';
  static const patientTreatment = '/patient/treatment';
  static const patientHistory = '/patient/history';
  static const patientChat = '/patient/chat';
  static const patientSettings = '/patient/settings';

  static Map<String, WidgetBuilder> get routes => {
        splash: (_) => _shared(const SplashScreen()),
        role: (_) => _shared(const RoleSelectionScreen()),
        doctorLogin: (_) => _doctorMobile(const DoctorLoginScreen()),
        doctorHome: (_) => _doctorMobile(const DoctorMobileHomeScreen()),
        doctorNewPatient: (_) => _doctorMobile(const DoctorNewPatientScreen()),
        doctorPatients: (_) => _doctorMobile(const DoctorPatientsScreen()),
        doctorPatientDetail: (_) =>
            _doctorMobile(const DoctorPatientDetailScreen()),
        doctorEditPatient: (_) => _doctorMobile(const DoctorEditPatientScreen()),
        doctorAi: (_) => _doctorMobile(const DoctorAiResultsScreen()),
        doctorTreatment: (_) => _doctorMobile(const DoctorTreatmentScreen()),
        doctorWhatIf: (_) => _doctorMobile(const DoctorWhatIfScreen()),
        doctorMonitor: (_) => _doctorMobile(const DoctorMonitorScreen()),
        doctorChat: (context) {
          final args = ModalRoute.of(context)?.settings.arguments;
          return _doctorMobile(
            DoctorChatScreen(focusPatientName: args is String ? args : null),
          );
        },
        doctorSettings: (_) => _doctorMobile(const DoctorSettingsScreen()),
        doctorDashboard: (_) => _dashboard(const DoctorDashboardScreen()),
        doctorDashboardNewPatient: (_) =>
            _dashboard(const DoctorDashboardNewPatientScreen()),
        doctorDashboardEditPatient: (_) => _dashboard(
              DoctorDashboardNewPatientScreen(
                initialPatient: CKMRepository.selectedPatient,
              ),
            ),
        doctorDashboardAi: (_) =>
            _dashboard(const DoctorDashboardAiAnalysisScreen()),
        patientLogin: (_) => _patient(const PatientLoginScreen()),
        patientSignUp: (_) => _patient(const SignUpScreen()),
        patientHome: (_) => _patient(const PatientHomeScreen()),
        patientBody: (_) => _patient(const PatientBodyScreen()),
        patientVitals: (_) => _patient(const PatientBodyScreen()),
        patientRisk: (_) => _patient(const PatientRiskScreen()),
        patientTreatment: (_) => _patient(const PatientTreatmentScreen()),
        patientHistory: (_) => _patient(const PatientHistoryScreen()),
        patientChat: (_) => _patient(const PatientChatScreen()),
        patientSettings: (_) => _patient(const PatientSettingsScreen()),
      };
}
