# UI Screens Map — RAQIB CKM Twin Pro

## Auth (shared)
| Route | Screen | Data required | Streams | Actions |
|-------|--------|---------------|---------|---------|
| `/` | SplashScreen | AuthSession | authStateChanges | routeAfterSplash |
| `/role` | RoleSelectionScreen | — | — | navigate login |
| `/doctor/login` | DoctorLoginScreen | — | — | Firebase signIn, persist role |
| `/patient/login` | PatientLoginScreen | — | — | Firebase signIn, bind patient |
| `/patient/signup` | SignUpScreen | — | — | create user, RTDB seed |

## Patient app (guarded: AppRole.patient)
| Route | Screen | Data | Streams | Actions |
|-------|--------|------|---------|---------|
| `/patient/home` | PatientHomeScreen | PatientProfile, LiveVitals | watchVitals(uid) | edit vitals → RTDB, emergency call |
| `/patient/body` | PatientBodyScreen | PatientProfile, twin, LiveVitals | watchVitals | organ drill-down, 3D twin |
| `/patient/risk` | PatientRiskScreen | twin risk scores | watchPatient (future) | view only |
| `/patient/treatment` | PatientTreatmentScreen | medications, tips | — | adherence toggle (hook) |
| `/patient/history` | PatientHistoryScreen | timeline | — | view |
| `/patient/chat` | PatientChatScreen | ChatMessage[] | watchMessages | sendMessage |
| `/patient/settings` | PatientSettingsScreen | profile | — | signOut, language |

## Doctor mobile (guarded: AppRole.doctor)
| Route | Screen | Data | Streams | Actions |
|-------|--------|------|---------|---------|
| `/doctor/mobile` | DoctorMobileHomeScreen | patients, KPIs | watchPatients | new patient, search |
| `/doctor/patients` | DoctorPatientsScreen | cohort | watchPatients | open record |
| `/doctor/what-if` | DoctorWhatIfScreen | SimulationResponse | — | runSimulation, saveDecision |
| `/doctor/monitor` | DoctorMonitorScreen | vitals, twin | watchPatient | monitor |
| `/doctor/chat` | DoctorChatScreen | messages | watchMessages | sendMessage |

## Doctor dashboard (guarded: AppRole.doctor)
| Tab | Screen section | Data | Streams | Actions |
|-----|----------------|------|---------|---------|
| 0 Overview | OverviewClinicalLayout | patients, agenda, KPIs | watchPatients | select patient |
| 1 Records | Patient list + intake | snapshots | watchClinicalSnapshot | saveSnapshot |
| 2 AI Insights | Rule/AI explainability | twin | — | navigate What-If |
| 3 Treatment Lab | DashboardWhatIfSection | SimulationResponse | — | runSimulation, saveDecision |
| 4 Monitoring | DashboardPatientMonitorPanel | LiveVitals | watchVitals | focus patient |
| 5 Consultation | Chat center | ChatMessage[] | watchMessages | sendMessage |
| 6 Settings | Profile | DoctorProfile (future) | — | signOut |

## Providers (app root)
- `AuthService` — session + role
- `CkmAppRepository` — clinical data facade
- `LiveVitalsController` — shared vitals/connection state
- `AppState` — RTL, dashboard tab focus
