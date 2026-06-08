# Cross-Team Integration Checklist

Use this when all teams connect the full system.

---

## Phase 1 — Firebase (can start immediately)

| # | Task | Owner | Flutter ready? |
|---|------|-------|----------------|
| 1 | Deploy RTDB + Firestore rules | Firebase | ✅ files in repo |
| 2 | Create doctor accounts in Auth | Firebase | ✅ login wired |
| 3 | Patient signup → RTDB profile/vitals | Flutter | ✅ |
| 4 | `patient_links/{patientId}` on signup | Flutter | ✅ |
| 5 | Sensor gateway → `sensor_data` | Sensors | ✅ contract documented |
| 6 | Custom claims + tighten rules | Firebase | ⏳ Flutter uses prefs today |

**Verify:** Patient app shows LIVE pill when sensor writes recent data.

---

## Phase 2 — Azure BFF + AI (Docker)

| # | Task | Owner | Flutter ready? |
|---|------|-------|----------------|
| 1 | Deploy container with `inference_simulation.py` | Azure/AI | — |
| 2 | Implement POST `/api/simulate` BFF | Backend | ✅ client wired |
| 3 | Build `vitals_12h` from Cosmos by `patient_id` | Backend | — |
| 4 | Implement POST `/api/snapshot` | Backend | ✅ client wired |
| 5 | Share production URL | Backend | — |
| 6 | Optional Bearer token | Backend | ✅ `CKM_API_BEARER_TOKEN` |

**Verify:** Treatment Lab → `Insulin` → trajectory chart from **live** API (no mock banner).

**Flutter production build:**

```bash
flutter run \
  --dart-define=CKM_PRODUCTION=true \
  --dart-define=CKM_API_BASE_URL=https://YOUR-API \
  --dart-define=CKM_DISABLE_MOCK_FALLBACK=true
```

---

## Phase 3 — Full system

| # | Task | Owner |
|---|------|-------|
| 1 | Firestore patient cohort | Firebase + Backend |
| 2 | RTDB `alerts/{patientId}` from AI | AI + Backend |
| 3 | `/api/ai/explain` | AI |
| 4 | Chat Firestore + Storage | Firebase |
| 5 | Pen-test RTDB paths | Security |

---

## Integration docs index

| Doc | Audience |
|-----|----------|
| **[CROSS_TEAM_HANDOFF.md](CROSS_TEAM_HANDOFF.md)** | **All teams — start here (handoff message)** |
| [FIREBASE_TEAM.md](FIREBASE_TEAM.md) | Firebase + Sensors |
| [AZURE_DOCKER_AI_TEAM.md](AZURE_DOCKER_AI_TEAM.md) | Backend + AI + Docker |
| [DATA_CONTRACT_FLUTTER.md](DATA_CONTRACT_FLUTTER.md) | All — JSON shapes |
| [UI_SCREENS_MAP.md](UI_SCREENS_MAP.md) | Flutter + QA |
| [INTEGRATION_HOOKS.md](INTEGRATION_HOOKS.md) | Flutter repository API |
| [KNOWN_GAPS.md](KNOWN_GAPS.md) | Remaining work by team |
| [../FLUTTER_HANDOFF.md](../FLUTTER_HANDOFF.md) | Flutter team summary |

---

## End-to-end test script

1. **Firebase:** Deploy rules → patient signup → verify RTDB nodes
2. **Sensors:** Write test `sensor_data` → patient home LIVE pill
3. **Doctor:** Login → intake snapshot → check `clinical_snapshots/{id}`
4. **Azure:** Set `CKM_API_BASE_URL` → Run What-If with `Insulin` + `Metformin`
5. **Release:** Build with `CKM_PRODUCTION=true` + `CKM_DISABLE_MOCK_FALLBACK=true`

When all 5 pass → **integrated pilot ready**.
