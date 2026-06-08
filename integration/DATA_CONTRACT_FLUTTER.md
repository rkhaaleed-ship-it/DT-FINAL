# Data Contract — Flutter Models & JSON

## API endpoints (Azure)
| Method | Path | Request | Response model |
|--------|------|---------|----------------|
| POST | `/api/snapshot` | `CkmPatientSnapshot.toApiJson()` | 2xx / SnapshotException |
| POST | `/api/simulate` | `SimulationRequest.toJson()` | `SimulationResponse.fromJson()` |

## Firebase RTDB paths
| Path | Writer | Reader | Model |
|------|--------|--------|-------|
| `patients/{uid}/profile` | signup | patient, doctor* | map → linked_patient_id |
| `patients/{uid}/manual_vitals` | patient | streams | `LiveVitals` |
| `patients/{uid}/sensor_data` | gateway | streams | `LiveVitals` + channels |
| `patient_links/{patientId}/firebase_uid` | patient signup | doctor vitals resolve | uid map |
| `clinical_snapshots/{patientId}` | doctor intake | `CkmPatientSnapshot.fromFirebaseJson()` | snapshot |
| `doctors/{uid}` | doctor login | doctor self | profile |
| `alerts/{patientId}` | backend | `ClinicalAlert.fromJson()` | alerts list |

## Core models (lib/data)
| Model | fromJson | toJson | copyWith |
|-------|----------|--------|----------|
| CkmPatientSnapshot | ✅ fromFirebaseJson | ✅ toApiJson, toFirebaseJson | — |
| PatientProfile | ✅ patient_profile_json.dart | ✅ | ✅ |
| PatientTwinMetrics | ✅ partial | ✅ partial | — |
| SimulationRequest | — | ✅ | — |
| SimulationResponse | ✅ | — | — |
| LiveVitals | ✅ | ✅ | ✅ |
| ChatMessage | ✅ | ✅ | ✅ |
| ClinicalAlert | ✅ | ✅ | — |
| WhatIfDecision | ✅ | ✅ | — |
| DoctorProfile | ✅ | ✅ | — |
| SensorConnectionState | ✅ enum | name | — |

## Snapshot POST body (key fields)
```json
{
  "patient_id": "P-1042",
  "full_name": "Mohamed Ali",
  "age": 56,
  "gender": "Male",
  "height": 175,
  "weight": 92,
  "has_hypertension": 1,
  "has_diabetes": 1,
  "has_ckd": 1,
  "on_dialysis": 0,
  "vital_sbp": 132,
  "vital_dbp": 85,
  "egfr": 42,
  "ckm_stage": "Stage 3",
  "lab_hba1c": 8.2,
  "lab_ldl": 110
}
```

## Simulation POST body
```json
{
  "patient_id": "P-1042",
  "drugs": ["Metformin", "Losartan"],
  "cafemed_drugs": ["Metformin", "Losartan"],
  "scenario_name": "CKM regimen test"
}
```

## Build flags
| Flag | Demo | Production |
|------|------|------------|
| CKM_OFFLINE_REVIEW | true | false |
| CKM_PRODUCTION | false | true |
| CKM_DISABLE_MOCK_FALLBACK | false | true |
| CKM_API_BASE_URL | staging | production URL |
| CKM_API_BEARER_TOKEN | (empty) | JWT or API key when BFF requires auth |
