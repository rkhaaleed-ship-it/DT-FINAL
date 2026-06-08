# RAQIB CKM Digital Twin — Cross-Team Integration Handoff

**From:** Flutter / Mobile UI Team  
**To:** Firebase Team · Backend / Azure Team · AI Team · Sensor / Hardware Team  
**Repo:** `ckm_raqib_twin_pro` (GitHub: `digital-twin-app`)  
**Firebase project:** `ckm-twin`  
**Status:** Flutter integration layer is **complete and ready for handoff**. UI is preserved. Other teams can plug in immediately using the contracts below.

---

## 1. Message to all teams

Hi everyone,

The Flutter app (Patient mobile + Doctor mobile + CLINIC PRO dashboard) is ready on our side. We are **not** waiting on UI work — we are waiting on **your services** to go live so the full system runs together.

**What we already built and will hand you:**

- A working Flutter app with auth, route guards, and sign-out
- Firebase Auth + RTDB read/write on documented paths
- HTTP clients for Azure `/api/simulate` and `/api/snapshot`
- What-If UI (trajectory charts + safety cards) wired to the API response format
- Integration documentation in the `integration/` folder
- Demo mode so you can run the app **today** without your backends (mock data)

**What we need from you:**

| Team | We need you to ship… | So that… |
|------|----------------------|----------|
| **Firebase** | Deploy rules, doctor accounts, custom claims (later) | Auth + RTDB are secure in production |
| **Backend / Azure** | Public API URL + BFF for `/api/simulate` and `/api/snapshot` | What-If and snapshots hit real data |
| **AI** | `SimulationPredictor` in Docker/Azure ML | Simulation returns real trajectory / safety results |
| **Sensors** | Gateway writes to RTDB `sensor_data` | Patient app shows **LIVE** vitals (not demo/offline) |

**How integration works:** Flutter talks to **Firebase** for realtime vitals and snapshots, and to **Azure** for AI simulation. Your BFF enriches our thin API requests with `vitals_12h` and `patient_static` from Cosmos/SQL — Flutter never sends those.

Please read your team section below and the detailed docs linked at the end.

---

## 2. System overview (who connects to what)

```
                    ┌─────────────────────────────────────┐
                    │         Flutter App (READY)          │
                    │  Patient · Doctor Mobile · Dashboard │
                    └───────────┬─────────────┬───────────┘
                                │             │
              Firebase RTDB     │             │  HTTPS JSON
              (realtime)        │             │
                                ▼             ▼
                    ┌───────────────┐   ┌─────────────────┐
                    │  Firebase     │   │  Azure BFF       │
                    │  ckm-twin     │   │  (YOU BUILD)     │
                    │               │   │  /api/simulate   │
                    │  · vitals     │   │  /api/snapshot   │
                    │  · snapshots  │   └────────┬─────────┘
                    │  · alerts     │            │
                    └───────▲───────┘            ▼
                            │            ┌─────────────────┐
                     Sensor │            │  AI Container   │
                     gateway│            │  inference_     │
                            │            │  simulation.py  │
                            └────────────┴─────────────────┘
```

---

## 3. What the Flutter team delivers (READY NOW)

### 3.1 Applications

| App surface | Description | Auth |
|-------------|-------------|------|
| **Patient mobile** | Home, body twin, vitals, treatment, chat | Firebase — `{patientId}@twin.com` |
| **Doctor mobile** | Cohort, monitor, What-If, settings | Firebase — hospital email |
| **Doctor dashboard (CLINIC PRO)** | Treatment Lab, AI tabs, live monitoring | Same doctor auth; wide-screen layout |

### 3.2 Security (Flutter side)

- Doctor login bypass removed — Firebase sign-in required
- Route guards on all patient/doctor routes
- Sign-out wired on patient, doctor mobile, and dashboard
- Splash routes to correct home based on session

### 3.3 Integration layer (code)

| Layer | Location | Purpose |
|-------|----------|---------|
| Auth | `lib/core/auth/` | AuthService, guards, splash routing |
| API clients | `lib/core/api/` | Simulation + snapshot HTTP |
| Repositories | `lib/data/repositories/` | CkmAppRepository, ChatRepository |
| Data sources | `lib/data/datasources/` | Mock (demo) + Live (Firebase RTDB) |
| Models | `lib/core/api/models/`, `lib/data/models/` | JSON parsing for API + Firebase |
| What-If UI | `lib/features/simulation/` | Trajectory chart + safety card |

### 3.4 Firebase files (unchanged project — ready to deploy)

| File | Purpose |
|------|---------|
| `lib/firebase_options.dart` | FlutterFire config — project `ckm-twin` |
| `android/app/google-services.json` | Android Firebase config |
| `.firebaserc` | Links repo to `ckm-twin` for deploy |
| `firebase.json` | Deploy config |
| `database.rules.json` | RTDB security rules |
| `firestore.rules` | Future Firestore rules (SDK not in app yet) |

### 3.5 Demo mode (works without your backends)

By default the app runs in **offline review mode**:

- 11 seed patients for doctor UI
- Mock What-If simulation (trajectory for Insulin, safety card for Metformin)
- Firebase still used for patient signup/login if you test auth

**Run locally:**
```bash
flutter pub get
flutter run -d chrome --web-hostname localhost --web-port 8080
flutter test        # 9 tests pass
flutter analyze     # 0 errors
```

---

## 4. Firebase Team — what you receive & what you do

### 4.1 What we already write to RTDB

| Path | When | Data |
|------|------|------|
| `patients/{uid}/profile` | Patient signup | `full_name`, `email`, `linked_patient_id` |
| `patients/{uid}/manual_vitals` | Patient signup + patient edits | `sugar`, `weight`, `pressure` |
| `patients/{uid}/sensor_data` | Patient signup seed | **Your gateway must write here** |
| `patient_links/{patientId}/firebase_uid` | Patient signup | Maps `P-1042` → Firebase uid |
| `clinical_snapshots/{patientId}` | Doctor intake | Full clinical snapshot JSON |
| `doctors/{uid}` | Doctor login | `email`, `clinic_id` |

### 4.2 What we read from RTDB

| Path | Used by |
|------|---------|
| `patients/{uid}/manual_vitals` + `sensor_data` | Patient live vitals streams |
| `patient_links/{patientId}` | Doctor resolving patient Firebase uid |
| `clinical_snapshots/{patientId}` | Doctor dashboard / intake |
| `alerts/{patientId}` | Doctor alerts stream (**you must populate**) |

### 4.3 Your action items

**Phase A — Do first (unblocks everyone):**
1. `firebase use ckm-twin`
2. `firebase deploy --only database,firestore:rules,firestore:indexes`
3. Create doctor accounts in Firebase Auth (Console or Admin SDK)
4. Confirm patient signup works against deployed rules

**Phase B — Production hardening:**
5. Set custom claims: `{ role: "doctor"|"patient", clinicId: "..." }`
6. Tighten RTDB rules to use `auth.token.role` (rules today allow any authenticated user on some paths)
7. Add `GoogleService-Info.plist` for iOS
8. (Future) Add Firestore SDK + `users/{uid}` docs per `firestore.rules`

**Sensor gateway contract** — write to:
```
patients/{patientFirebaseUid}/sensor_data
```
Include `updated_at` and optional `channels` map. See `integration/FIREBASE_TEAM.md`.

---

## 5. Backend / Azure Team — what you receive & what you do

### 5.1 What Flutter sends (you receive this)

**POST `/api/simulate`**
```json
{
  "patient_id": "P-1042",
  "drugs": ["Insulin", "Metformin"],
  "cafemed_drugs": ["Insulin", "Metformin"],
  "scenario_name": "CKM regimen test"
}
```
We do **not** send `vitals_12h` or `patient_static`.

**POST `/api/snapshot`**
```json
{
  "patient_id": "P-1042",
  "full_name": "...",
  "age": 56,
  "egfr": 42,
  "vital_sbp": 132,
  "lab_hba1c": 8.2
}
```
Full field list: `integration/DATA_CONTRACT_FLUTTER.md`.

Optional header (when you add auth):
```
Authorization: Bearer <token>
```
Flutter flag: `--dart-define=CKM_API_BEARER_TOKEN=...`

### 5.2 What Flutter expects (you must return)

**Simulate response** — array per drug:
```json
{
  "simulation": [
    {
      "drug": "Insulin",
      "display_mode": "trajectory",
      "t0_sbp": 140, "sim_sbp_t1h": 136, "sim_sbp_t2h": 130, "pi95_sbp": 8,
      "t0_heart_rate": 78, "sim_heart_rate_t1h": 76, "sim_heart_rate_t2h": 74,
      "t0_glucose": 155, "sim_glucose_t1h": 150, "sim_glucose_t2h": 145
    },
    {
      "drug": "Metformin",
      "display_mode": "safety_card",
      "safety_note": "No acute vital effect expected.",
      "modulation_notes": "Monitor eGFR."
    }
  ]
}
```

### 5.3 Your BFF must do (critical)

1. Receive Flutter's thin `{ patient_id, drugs }` request
2. Load **last 12 vitals** from Cosmos/SQL → build `vitals_12h` array (7 columns per row)
3. Load **patient_static** from snapshot/SQL
4. Call AI `SimulationPredictor.predict(...)` (see `_backend_handoff_extract/inference_simulation.py`)
5. Return JSON in the shape above

**Vital column order for AI:** `[heart_rate, sbp, dbp, spo2, resp_rate, temp_c, glucose]`

### 5.4 Your action items

**Phase A:**
1. Deploy AI container (Azure ML / App Service / Functions)
2. Implement POST `/api/simulate` BFF
3. Implement POST `/api/snapshot` → SQL
4. Share production URL with Flutter team

**Phase B:**
5. `GET /api/patients?clinicId=` — replace mock doctor cohort
6. `POST /api/decisions/what-if` — persist Accept/Reject
7. API authentication + share token

**When your URL is live, we build with:**
```bash
flutter build apk --release \
  --dart-define=CKM_PRODUCTION=true \
  --dart-define=CKM_API_BASE_URL=https://YOUR-API.azurewebsites.net \
  --dart-define=CKM_DISABLE_MOCK_FALLBACK=true
```

---

## 6. AI Team — what you receive & what you do

### 6.1 What we use today

- **Rule-based** explainability in `lib/core/clinical/twin_explainability.dart` (placeholder until your API exists)
- **Mock simulation** in demo mode
- **Real UI** for trajectory charts and safety cards — ready to display your model output

### 6.2 What you must provide

1. Deploy `inference_simulation.py` (`SimulationPredictor`) in the Azure container
2. Ensure BFF calls your predictor with `vitals_12h` + `patient_static`
3. Return per-drug `display_mode`: `trajectory` (acute drugs) or `safety_card` (chronic drugs)
4. Ship missing model files listed in `AZURE_DEPLOYMENT_GUIDE_SIMULATION.md` (CafeMed weights, DDI matrices)
5. (Future) `POST /api/ai/explain` to replace rule-based UI text

**Acute drugs → trajectory:** Insulin, Furosemide, Metoprolol, Nitroglycerin, Heparin  
**Chronic drugs → safety card:** Metformin, Losartan, Atorvastatin, etc.

---

## 7. Sensor / Hardware Team — what you receive & what you do

### 7.1 Where your data goes

```
patients/{firebaseUid}/sensor_data
```

**Not** `patients/{patientId}` — use the Firebase Auth uid. Flutter maps `P-1042` → uid via `patient_links/P-1042/firebase_uid`.

### 7.2 Expected JSON shape

```json
{
  "heart_rate": 78,
  "pressure": "118/79",
  "glucose": 105,
  "spo2": 97,
  "temperature": 36.8,
  "updated_at": 1710000000000,
  "channels": {
    "heart_rate": "live",
    "blood_pressure": "live",
    "glucose": "stale"
  }
}
```

### 7.3 Your action items

1. ESP32/CGM gateway writes to RTDB path above
2. Include timestamps on every write
3. Use service account or Cloud Function (not patient client credentials)
4. Test: patient app home screen shows **LIVE** pill (not DEMO/OFFLINE)

---

## 8. Integration plan — step by step

### Step 0 — Flutter team (DONE ✅)

- [x] App + dashboard UI complete
- [x] Auth, guards, sign-out
- [x] RTDB read/write on documented paths
- [x] API clients + JSON models
- [x] What-If UI (trajectory + safety card)
- [x] Integration docs in `integration/`
- [x] Tests + analyze clean
- [x] Push to GitHub

### Step 1 — Firebase team (Week 1)

| # | Action | Verify |
|---|--------|--------|
| 1 | Deploy RTDB + Firestore rules | `firebase deploy` succeeds |
| 2 | Create 2–3 doctor test accounts | Doctor login → dashboard |
| 3 | Patient signup test | RTDB nodes created under `patients/{uid}/` |
| 4 | Confirm `patient_links` written | Doctor can resolve patient uid |

### Step 2 — Sensor team (parallel)

| # | Action | Verify |
|---|--------|--------|
| 1 | Write test data to `sensor_data` | Patient app LIVE pill |
| 2 | Add `channels` status map | Connection pill reflects channel state |

### Step 3 — Backend + AI team (Week 2–3)

| # | Action | Verify |
|---|--------|--------|
| 1 | Deploy container with AI model | Health check passes |
| 2 | BFF `/api/simulate` live | Postman returns `simulation[]` |
| 3 | BFF `/api/snapshot` live | SQL row inserted |
| 4 | Share URL + optional token | Flutter team runs production build |

### Step 4 — Joint integration test (Week 3)

| # | Test | Pass criteria |
|---|------|---------------|
| 1 | Patient signup → sensor write | LIVE vitals on patient home |
| 2 | Doctor intake | `clinical_snapshots/{id}` in RTDB |
| 3 | What-If: `Insulin` | Trajectory chart, **no mock banner** |
| 4 | What-If: `Metformin` | Green safety card |
| 5 | What-If: `Insulin + Metformin` | Both widgets shown |
| 6 | Production APK build | `CKM_PRODUCTION=true`, no mock fallback |

### Step 5 — Pilot readiness (Week 4+)

- Custom claims + tightened rules
- Firestore cohort (optional)
- `/api/ai/explain` (optional)
- Pen-test RTDB paths
- Hospital pilot sign-off

---

## 9. Where to find everything in the repo

| Need | Path |
|------|------|
| Run the app | `README.md` |
| Flutter handoff summary | `FLUTTER_HANDOFF.md` |
| **This document** | `integration/CROSS_TEAM_HANDOFF.md` |
| Firebase guide | `integration/FIREBASE_TEAM.md` |
| Azure / AI guide | `integration/AZURE_DOCKER_AI_TEAM.md` |
| JSON contracts | `integration/DATA_CONTRACT_FLUTTER.md` |
| Screen → data map | `integration/UI_SCREENS_MAP.md` |
| Repository hooks | `integration/INTEGRATION_HOOKS.md` |
| Remaining gaps by team | `integration/KNOWN_GAPS.md` |
| Phased checklist | `integration/INTEGRATION_CHECKLIST.md` |
| RTDB rules | `database.rules.json` |
| Firestore rules | `firestore.rules` |
| Simulation client | `lib/core/api/ckm_simulation_service.dart` |
| Simulation models | `lib/core/api/models/simulation_models.dart` |
| Backend AI reference | `../_backend_handoff_extract/` (outside repo — share separately) |

---

## 10. Build flags reference (all teams)

| Flag | Default | When to set |
|------|---------|-------------|
| `CKM_PRODUCTION=true` | off | Backend URL is live |
| `CKM_API_BASE_URL` | Azure placeholder | Your real container URL |
| `CKM_API_BEARER_TOKEN` | empty | When BFF requires auth |
| `CKM_DISABLE_MOCK_FALLBACK=true` | off | Release / pilot builds |
| `CKM_OFFLINE_REVIEW` | true | Demo only — turn off in production |

---

## 11. FAQ

**Q: Can we demo the app before backends are ready?**  
A: Yes. Default demo mode works with mock patients and mock simulation.

**Q: Does Flutter send 12 hours of vitals to the API?**  
A: No. Backend builds `vitals_12h` from Cosmos/SQL using `patient_id`.

**Q: Is Firestore used today?**  
A: No. Rules exist for future use. App uses RTDB + HTTP API.

**Q: Who creates doctor accounts?**  
A: Firebase team (Console or Admin SDK). No doctor signup screen in app.

**Q: What blocks the hospital pilot?**  
A: Deployed Firebase rules, live `/api/simulate` BFF, sensor gateway, production Flutter build.

---

## 12. Contact / ownership

| Area | Owner team | Flutter status |
|------|------------|----------------|
| Mobile UI + integration layer | **Flutter (us)** | ✅ Complete |
| Firebase Auth + RTDB + rules | Firebase team | ⏳ Deploy + harden |
| Azure BFF + container URL | Backend team | ⏳ Build BFF |
| AI inference model | AI team | ⏳ Deploy in container |
| Sensor realtime writes | Sensor team | ⏳ Gateway to RTDB |

**Questions about JSON shapes or RTDB paths → read `integration/DATA_CONTRACT_FLUTTER.md` first.**

---

*Flutter team sign-off: integration layer complete. Ready for GitHub handoff and cross-team integration.*
