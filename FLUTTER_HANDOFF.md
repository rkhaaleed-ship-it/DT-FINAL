# RAQIB CKM Digital Twin Pro — Flutter Handoff

**Project:** `ckm_raqib_twin_pro`  
**Firebase project:** `ckm-twin`  
**Flutter team deliverable:** UI preserved + integration layer complete  
**Last updated:** 2026-05-21

---

## Quick start (teammates)

```bash
# 1. Clone repo and enter project root
cd ckm_raqib_twin_pro

# 2. Install dependencies
flutter pub get

# 3. Run on web (localhost)
flutter run -d chrome --web-hostname localhost --web-port 8080

# 4. Run tests
flutter test

# 5. Static analysis (0 errors expected; legacy dashboard warnings OK)
flutter analyze
```

### Demo doctor account (Firebase Auth — create in console if missing)

| Field | Value |
|-------|-------|
| Email | `dr.demo@raqib.com` |
| Password | `Raqib2024!` |

Patient signup uses any email; login maps `patientId` → `{id}@twin.com`.

---

## What this repo contains

| Surface | Route prefix | Notes |
|---------|--------------|-------|
| Patient mobile | `/patient/*` | Auth guarded, RTDB vitals |
| Doctor mobile | `/doctor/mobile`, `/doctor/patients`, … | Auth guarded |
| Doctor dashboard (CLINIC PRO) | `/doctor/dashboard` | Full-width web workspace |
| What-If / Treatment Lab | Tab 4 + mobile What-If | Azure simulation API |

**Navigation:** Wide screens (≥900px) open dashboard after doctor login. Mobile app header has **Dashboard icon** next to notifications. Dashboard header has **Mobile App icon** to switch back.

---

## Integration docs (read first)

| File | Purpose |
|------|---------|
| [integration/INTEGRATION_CHECKLIST.md](integration/INTEGRATION_CHECKLIST.md) | **Start here** — all teams phased checklist |
| [integration/FIREBASE_TEAM.md](integration/FIREBASE_TEAM.md) | Firebase deploy, RTDB paths, sensors |
| [integration/AZURE_DOCKER_AI_TEAM.md](integration/AZURE_DOCKER_AI_TEAM.md) | BFF, Docker, AI inference contract |
| [integration/UI_SCREENS_MAP.md](integration/UI_SCREENS_MAP.md) | Every route → data source |
| [integration/DATA_CONTRACT_FLUTTER.md](integration/DATA_CONTRACT_FLUTTER.md) | Firebase RTDB + API JSON shapes |
| [integration/INTEGRATION_HOOKS.md](integration/INTEGRATION_HOOKS.md) | Repository streams + auth hooks |
| [integration/KNOWN_GAPS.md](integration/KNOWN_GAPS.md) | What other teams must ship |
| [PRODUCTION_READINESS.md](PRODUCTION_READINESS.md) | Audit + build flags |

---

## Architecture (Flutter team)

```
lib/
├── core/
│   ├── auth/          AuthService, route guards, splash routing
│   ├── api/           Simulation service, drug parser, models
│   ├── navigation/    Doctor mobile ↔ dashboard switching
│   └── session/       LiveVitalsController, AppState
├── data/
│   ├── datasources/   CkmDataSource (mock + live RTDB)
│   ├── repositories/  CkmAppRepository, ChatRepository
│   └── models/        LiveVitals, ChatMessage, clinical models
└── features/
    ├── simulation/    WhatIfSimulationPanel, trajectory + safety cards
    ├── doctor_dashboard/
    ├── doctor_mobile/
    └── patient/
```

**UI rule:** No redesign — only wiring, auth, repository layer, simulation, docs.

---

## Simulation API (What-If)

**Request (Flutter sends):**
```json
{ "patient_id": "P-2001", "drugs": ["Insulin", "Metformin"] }
```

**Response (backend returns per drug):**
- `display_mode: "trajectory"` → acute drugs → `DrugTrajectoryChart` (T0/T+1h/T+2h + PI95)
- `display_mode: "safety_card"` → chronic drugs → `SimulationSafetyCard`

**Where in UI:** Dashboard → Treatment Lab → Run Simulation **or** Doctor Mobile → What-If.

**Demo mode:** Default `CKM_OFFLINE_REVIEW=true` uses local mock (no Azure required). Set production flags below for live API.

---

## Build flags

| Flag | Default | Purpose |
|------|---------|---------|
| `CKM_API_BASE_URL` | Azure URL in `api_config.dart` | Simulation/snapshot host |
| `CKM_PRODUCTION=true` | off | Disables offline review mock |
| `CKM_OFFLINE_REVIEW` | `true` | Mock simulation + seed patients |
| `CKM_DISABLE_MOCK_FALLBACK=true` | off | Release: fail if API down |
| `CKM_ALLOW_MOCK_FALLBACK=true` | off | Debug: allow mock on API error |
| `ENABLE_AI` / `ENABLE_WHATIF` | `true` | Feature toggles |

**Production APK example:**
```bash
flutter build apk --release \
  --dart-define=CKM_PRODUCTION=true \
  --dart-define=CKM_API_BASE_URL=https://YOUR-API.azurewebsites.net \
  --dart-define=CKM_DISABLE_MOCK_FALLBACK=true
```

---

## Firebase

- **Project:** `ckm-twin` — `lib/firebase_options.dart`, `android/app/google-services.json`
- **Auth:** Email/password (patient + doctor)
- **RTDB:** `patients/{uid}/…`, `patient_links/{patientId}`, `clinical_snapshots/{patientId}`, `doctors/{uid}`
- **Deploy:** `.firebaserc` + `firebase deploy --only database,firestore:rules,firestore:indexes`
- **Guide:** [integration/FIREBASE_TEAM.md](integration/FIREBASE_TEAM.md)

---

## Other teams — not blocking Flutter handoff

| Team | Responsibility |
|------|----------------|
| **Backend/Azure** | Live `/api/simulate`, Cosmos vitals_12h, cohort API |
| **Firebase** | Custom claims, Firestore cohort, deploy rules |
| **AI** | Replace rule-based `twin_explainability.dart` |
| **Sensors** | ESP32 → RTDB `sensor_data` |

See [integration/KNOWN_GAPS.md](integration/KNOWN_GAPS.md).

---

## QA checklist before pilot

- [ ] Doctor login (no bypass) → dashboard or mobile by screen width
- [ ] Patient login + LIVE/OFFLINE pill honest states
- [ ] Treatment Lab → `Insulin` shows trajectory, `Metformin` shows safety card
- [ ] Sign out clears session on patient, doctor mobile, dashboard
- [ ] `flutter test` passes
- [ ] `flutter analyze` — 0 errors

---

## Do not commit

- Firebase recovery codes
- `.env` files with secrets
- Personal credentials

---

## Support

Flutter integration questions → read `integration/` folder first.  
Backend contract → align with `handoff_final.md` + `/api/simulate` response shape in `simulation_models.dart`.
