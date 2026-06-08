# Known Gaps — Post Flutter Integration Layer

## Completed by Flutter team
- Auth bypass removed, signOut wired, route guards (patient/doctor)
- Splash session routing
- CkmDataSource + Mock + Live hooks
- CkmAppRepository facade + ClinicalData helper
- Models: ChatMessage, LiveVitals, ClinicalAlert, WhatIfDecision, DoctorProfile
- CkmPatientSnapshot.fromFirebaseJson
- PatientProfile JSON serialization
- Dashboard Treatment Lab → unified WhatIfSimulationPanel
- Honest LIVE/Connected pills via LiveVitalsController
- ChatRepository interface (in-memory)
- Doctor mobile ↔ dashboard navigation (responsive + header icons)
- Patient signup → `patient_links/{patientId}` for doctor vitals resolution
- Doctor login → RTDB `doctors/{uid}` profile seed
- Optional API Bearer token (`CKM_API_BEARER_TOKEN`)
- Integration docs: FIREBASE_TEAM, AZURE_DOCKER_AI_TEAM, INTEGRATION_CHECKLIST

## Backend team (Azure/Docker)
- [ ] GET `/api/patients` cohort by clinicId
- [ ] GET `/api/patients/{id}/twin`
- [ ] GET `/api/patients/{id}/vitals/history`
- [ ] POST `/api/consultations/{id}/messages`
- [ ] POST `/api/decisions/what-if` persist
- [ ] POST `/api/ai/explain` replace rule-based explainability
- [ ] API authentication (Bearer token)
- [ ] Align snapshot SQL schema with `toApiJson()` (contact, meds fields)

## Firebase team
- [ ] Deploy tightened RTDB rules (role-based clinical_snapshots)
- [ ] Custom claims: role, clinicId
- [ ] Firestore: users, patients, clinical_snapshots collections
- [ ] Implement `watchPatients` from Firestore in LiveCkmDataSource
- [ ] Chat messages in Firestore + Storage attachments
- [ ] Populate `alerts/{patientId}` from backend

## AI team
- [ ] Inference API for risk scores + explainability
- [ ] Provenance fields: model_version, confidence, generated_at
- [ ] Replace `twin_explainability.dart` rules when API live

## Sensor / Realtime team
- [ ] ESP32/CGM gateway writing `sensor_data` + `channels`
- [ ] Timestamps on all readings
- [ ] Service account for sensor writes

## Flutter follow-up (optional)
- [ ] Migrate remaining direct `CKMRepository` imports to `ClinicalData`
- [ ] Split dashboard monolith file (no UI change)
- [ ] Wire patient chat UI to ChatRepository streams
- [ ] Full loading/error on all clinical tabs
- [ ] Integration widget tests
