# Integration Hooks — Repository Methods

## Entry point
```dart
ClinicalData.repo  // CkmAppRepository.instance
```

## CkmDataSource interface (`lib/data/datasources/ckm_data_source.dart`)

| Method | Purpose | Mock impl | Live impl |
|--------|---------|-----------|-----------|
| `watchPatients({clinicId})` | Doctor cohort stream | CKMRepository seed | TODO Firestore |
| `watchPatient(id)` | Single patient | seed lookup | TODO |
| `watchClinicalSnapshot(id)` | Intake snapshot | in-memory | RTDB `clinical_snapshots` |
| `watchVitals(uid, patientId)` | Realtime vitals | demo/unknown | RTDB manual + sensor |
| `watchAlerts(patientId)` | Clinical alerts | empty | RTDB `alerts` |
| `watchMessages(consultationId)` | Chat | ChatRepository memory | TODO Firestore/API |
| `watchLastSimulation(id)` | Last sim result | null | TODO API |
| `saveSnapshot(snapshot)` | Intake persist | RTDB + API | RTDB + API |
| `runSimulation(request)` | What-If | CkmSimulationService | CkmSimulationService |
| `saveDecision(decision)` | Accept/reject | in-memory | TODO backend |
| `sendMessage(message)` | Chat send | ChatRepository | TODO backend |
| `updateMedicationAdherence(...)` | Patient meds | stub | TODO |
| `updateTaskDone(...)` | Patient tasks | stub | TODO |

## ChatRepository (`lib/data/repositories/chat_repository.dart`)
- `consultationIdForPatient(patientId)` → `consult_{patientId}`
- `watchMessages(consultationId)` → Stream
- `sendMessage(message)` → Future (TODO: POST/Firestore)
- `seedForPatient(...)` → initial thread for demo

## AuthService (`lib/core/auth/auth_service.dart`)
- `onPatientSignedIn(loginId)` — bind patient + persist role
- `onDoctorSignedIn(clinicId)` — persist role
- `signOut()` — Firebase + clear role
- `sendPasswordReset(email)`

## LiveVitalsController (`lib/core/session/live_vitals_controller.dart`)
- `attach(patient:)` — subscribe shared stream
- `vitals`, `connection`, `loading`, `error`

## UI consumption pattern
```dart
// Prefer:
ClinicalData.patients
ClinicalData.selectedPatient
context.watch<CkmAppRepository>()
context.watch<LiveVitalsController>()

// Avoid new direct CKMRepository in new code (legacy still present)
```

## Backend team: wire these first
1. `watchPatients` → Firestore `patients` or GET `/api/patients`
2. `watchMessages` + `sendMessage` → Firestore subcollection or REST
3. `saveDecision` → POST `/api/decisions/what-if`
4. Firestore SDK + custom claims for doctor role
