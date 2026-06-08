# CKM RAQIB Twin Pro — Production Readiness Audit

**Date:** 2026-05-21  
**Scope:** Flutter app validation (no UI/UX redesign)  
**Project:** `ckm_raqib_twin_pro_SOURCE_FOR_DRIVE`

---

## Executive summary

| Area | Status | Notes |
|------|--------|--------|
| UI/UX design | **Preserved** | No layout, color, or navigation redesign |
| Patient Firebase Auth | **Production** | Email/password + RTDB profile/vitals |
| Doctor Firebase Auth | **Wired** | Sign-in required (was bypass) |
| RTDB realtime vitals | **Improved** | Live listeners on patient home |
| Azure simulation API | **Production mode** | No silent mock in release builds |
| Clinical snapshots | **Wired** | 9 fields → `clinical_snapshots/{id}` |
| Static patient cohort | **Demo layer** | 11 seed profiles; Azure/backend must own live cohort |
| AI / twin explainability | **Rule-based** | Replace with inference API when Azure exposes it |
| Hardware (ESP32/BLE/CGM) | **Not in repo** | RTDB `sensor_data` + `channels` contract ready |
| Firestore | **Rules only** | App uses RTDB; add Firestore SDK when backend requires |

---

## Verified flows

### Authentication
- Patient login: Firebase `signInWithEmailAndPassword` + identity bind
- Patient signup: profile, vitals, sensor seed + `linked_patient_id`
- Doctor login: Firebase required before doctor mobile/dashboard

### Simulation (What-If)
- Request: `{ patient_id, drugs: ["Metformin", ...] }` — no `vitals_12h` from Flutter
- Acute drugs → trajectory chart (T+1h, T+2h, error bars)
- Chronic drugs → safety text card
- Release: API errors surface to UI; mock only with `--dart-define=CKM_ALLOW_MOCK_FALLBACK=true`

### Firebase
- RTDB paths: `patients/{uid}/profile`, `manual_vitals`, `sensor_data`
- `clinical_snapshots/{patientId}` for doctor intake
- Rules: `database.rules.json`, `firestore.rules` (deploy with Firebase CLI)

---

## Remaining backend responsibilities (not Flutter UI)

1. **Cosmos / SQL** — patient cohort, labs, 12h vitals for simulation
2. **FastAPI / container** — endpoints beyond `/api/v1/simulate`
3. **AI inference** — risk, DDI, twin refresh (replace `twin_explainability.dart` rules)
4. **ESP32 / sensors** — write `patients/{uid}/sensor_data` and optional `channels` map
5. **Doctor clinic Firestore** — when migrating off seed `CKMRepository`

---

## Build & deploy

```bash
# Production API (no simulation mock fallback)
flutter build apk --release \
  --dart-define=CKM_API_BASE_URL=https://ckm-twin-api.azurewebsites.net \
  --dart-define=CKM_DISABLE_MOCK_FALLBACK=true

# Local QA with mock simulation (debug only)
flutter run --dart-define=CKM_ALLOW_MOCK_FALLBACK=true

firebase deploy --only database,firestore:rules
```

---

## Screen / route audit

| Route | Status |
|-------|--------|
| Patient shell tabs | OK |
| Doctor mobile tabs | OK |
| `doctorPatientDetail` | Linked from patients list |
| `patientHistory` | Linked from settings |
| Unknown routes | Handled via `onUnknownRoute` |

---

## Engineering standards applied

- Repository pattern for snapshots and simulation
- Environment flags via `--dart-define`
- PHI-safe logging (`safe_log.dart`)
- Modular simulation widgets
- Realtime sync service (`patient_rtdb_sync.dart`)

---

## Sign-off checklist for hospital pilot

- [ ] Azure simulation endpoint tested with real `patient_id`
- [ ] Firebase rules deployed to `ckm-twin` project
- [ ] Sensor gateway writing RTDB `sensor_data`
- [ ] Backend builds `vitals_12h` from Cosmos
- [ ] Doctor accounts created in Firebase Auth
- [ ] Release APK built with `CKM_DISABLE_MOCK_FALLBACK=true`
- [ ] Pen test on RTDB paths and auth
