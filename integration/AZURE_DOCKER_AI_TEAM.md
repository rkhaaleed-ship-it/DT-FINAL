# Azure / Docker / AI Team — Integration Guide

**Flutter expects a BFF (Backend-for-Frontend)** at `CKM_API_BASE_URL` that bridges thin mobile requests to the AI inference layer.

Backend reference code: `../_backend_handoff_extract/` (sibling folder in workspace)
- `inference_simulation.py` — `SimulationPredictor.predict()`
- `AZURE_DEPLOYMENT_GUIDE_SIMULATION.md`

---

## 1. Endpoints Flutter calls today

| Method | Path | Flutter client |
|--------|------|----------------|
| POST | `/api/simulate` | `lib/core/api/ckm_simulation_service.dart` |
| POST | `/api/snapshot` | `lib/core/api/ckm_snapshot_service.dart` |

Override paths: `--dart-define=CKM_SIMULATE_PATH=/api/simulate`

Optional auth header (when BFF ready):

```bash
flutter run --dart-define=CKM_API_BEARER_TOKEN=your-jwt-or-api-key
```

---

## 2. POST `/api/simulate` — What-If

### Flutter sends (thin request)

```json
{
  "patient_id": "P-1042",
  "drugs": ["Insulin", "Metformin"],
  "cafemed_drugs": ["Insulin", "Metformin"],
  "scenario_name": "CKM regimen test"
}
```

**Flutter does NOT send:** `vitals_12h`, `patient_static` — **BFF must load from Cosmos/SQL/RTDB**.

### AI layer needs (from `inference_simulation.py`)

```json
{
  "patient_id": "P-1042",
  "vitals_12h": [[72,118,78,98,16,36.7,105], ...],
  "patient_static": {
    "age": 68, "has_diabetes": 1, "has_hypertension": 1,
    "has_ckd": 1, "on_dialysis": 0, "creatinine": 2.1,
    "egfr": 28.0, "potassium": 4.8
  },
  "cafemed_drugs": null
}
```

**Vital column order:** `[heart_rate, sbp, dbp, spo2, resp_rate, temp_c, glucose]` — 12 rows.

### BFF implementation steps

1. Receive `{ patient_id, drugs }` from Flutter
2. Load last 12 vitals from Cosmos (or build from RTDB history)
3. Load `patient_static` from SQL snapshot / `clinical_snapshots`
4. Call `SimulationPredictor.predict(...)`
5. Return JSON below

### Flutter expects (response)

```json
{
  "cafemed_source": "caller_override",
  "cafemed": {
    "recommended_drugs": ["Insulin"],
    "ddi_safe": true,
    "ddi_pairs": 0,
    "n_visits": 2
  },
  "simulation": [
    {
      "drug": "Insulin",
      "display_mode": "trajectory",
      "confidence": "HIGH",
      "t0_sbp": 140, "sim_sbp_t1h": 136, "sim_sbp_t2h": 130, "pi95_sbp": 8,
      "t0_heart_rate": 78, "sim_heart_rate_t1h": 76, "sim_heart_rate_t2h": 74, "pi95_heart_rate": 4,
      "t0_glucose": 155, "sim_glucose_t1h": 150, "sim_glucose_t2h": 145, "pi95_glucose": 12,
      "modulation_notes": "Renal attenuation..."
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

**UI rules:**
- `display_mode: "trajectory"` → line chart T0/T+1h/T+2h
- `display_mode: "safety_card"` → text safety card only

Acute drugs: Insulin, Furosemide, Metoprolol, Nitroglycerin, Heparin.

---

## 3. POST `/api/snapshot` — Doctor intake → SQL

Flutter sends `CkmPatientSnapshot.toApiJson()` — see [DATA_CONTRACT_FLUTTER.md](DATA_CONTRACT_FLUTTER.md).

Also writes Firebase RTDB `clinical_snapshots/{patientId}` (primary). API POST is **best-effort**.

---

## 4. Docker / Azure deployment

| Item | Status |
|------|--------|
| Dockerfile in repo | **No** — use Azure ML / Functions per handoff guide |
| Model weights (CafeMed `.pth`, DDI `.npy`) | In handoff guide — verify shipped to container |
| Env var | `DIGITAL_TWIN_DIR=/app` |
| Public URL | Set as `CKM_API_BASE_URL` in Flutter build |

**Example production Flutter build:**

```bash
flutter build apk --release \
  --dart-define=CKM_PRODUCTION=true \
  --dart-define=CKM_API_BASE_URL=https://YOUR-CONTAINER.azurewebsites.net \
  --dart-define=CKM_API_BEARER_TOKEN=YOUR_TOKEN \
  --dart-define=CKM_DISABLE_MOCK_FALLBACK=true
```

---

## 5. Demo vs live mode

| Mode | Flag | Behavior |
|------|------|----------|
| Demo (default) | `CKM_OFFLINE_REVIEW=true` | Mock simulation + seed patients |
| Live | `CKM_PRODUCTION=true` | Calls real API; RTDB + LiveCkmDataSource |

Until BFF is live, Flutter shows mock simulation with banner: *"Development preview"*.

---

## 6. Backend TODO (not Flutter)

- [ ] BFF `/api/simulate` with vitals_12h enrichment
- [ ] `/api/snapshot` → SQL alignment
- [ ] `GET /api/patients?clinicId=` — replace mock cohort
- [ ] `POST /api/ai/explain` — replace rule-based UI text
- [ ] `POST /api/decisions/what-if` — persist Accept/Reject
- [ ] Populate RTDB `alerts/{patientId}` from inference pipeline

See [KNOWN_GAPS.md](KNOWN_GAPS.md).
