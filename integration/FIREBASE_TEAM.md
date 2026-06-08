# Firebase Team — Integration Guide

**Project:** `ckm-twin`  
**RTDB:** `https://ckm-twin-default-rtdb.firebaseio.com`  
**Flutter config:** `lib/firebase_options.dart`, `android/app/google-services.json`

> **Important:** Firebase files in this repo were kept as the team originally configured them. Flutter reads/writes only the paths listed below. Deploy rules before pilot.

---

## 1. Deploy (first step)

```bash
npm i -g firebase-tools
firebase login
cd ckm_raqib_twin_pro   # project root (this repo)
firebase use ckm-twin     # uses .firebaserc
firebase deploy --only database,firestore:rules,firestore:indexes
```

| File | Purpose |
|------|---------|
| `.firebaserc` | Links repo → `ckm-twin` |
| `firebase.json` | RTDB + Firestore rules + indexes |
| `database.rules.json` | Realtime Database security |
| `firestore.rules` | Future Firestore cohort (not used by app SDK yet) |
| `firestore.indexes.json` | Placeholder for clinic queries |

---

## 2. RTDB paths — Flutter reads/writes today

| Path | Who writes | Who reads | Notes |
|------|------------|-----------|-------|
| `patients/{uid}/profile` | Patient signup | Patient | `linked_patient_id`, `full_name`, `email` |
| `patients/{uid}/manual_vitals` | Patient | Streams | `sugar`, `weight`, `pressure` |
| `patients/{uid}/sensor_data` | Patient seed + **sensor gateway** | Streams | `heart_rate`, `pressure`, optional `channels` |
| `patient_links/{patientId}/firebase_uid` | Patient signup | Doctor + app | Maps P-1042 → Firebase uid |
| `clinical_snapshots/{patientId}` | Doctor intake | Doctor streams | 9+ clinical fields |
| `alerts/{patientId}` | **Backend** (TODO) | Doctor streams | List of alert objects |
| `doctors/{uid}` | Doctor login (app) | Doctor self | `email`, `clinic_id` |
| `patients/{uid}/readings` | **Sensor/AI** (TODO) | Rules ready | Not used in Flutter yet |
| `patients/{uid}/risk` | **AI** (TODO) | Rules ready | Not used in Flutter yet |

### Sensor gateway contract (ESP32 / CGM)

Write under **`patients/{patientFirebaseUid}/sensor_data`**:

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

Use **service account** or Cloud Function for gateway writes (not patient client).

---

## 3. Auth

| Role | Login | Provisioning |
|------|-------|--------------|
| Patient | `{patientId}@twin.com` + password | In-app Sign Up |
| Doctor | hospital email + password | Firebase Console / Admin SDK |

**Flutter today:** role stored in SharedPreferences + email heuristic (`@twin.com` = patient).

**Firebase team TODO (production):**
1. Custom claims: `{ role: "doctor"|"patient", clinicId: "..." }`
2. Cloud Function on user create → Firestore `users/{uid}` (matches `firestore.rules`)
3. Tighten RTDB rules to use `auth.token.role` instead of `auth != null`
4. Add `GoogleService-Info.plist` for iOS builds

---

## 4. Firestore (future — rules already in repo)

App does **not** include `cloud_firestore` SDK yet. Rules define:

- `users/{uid}` — role, clinicId, linkedPatientId
- `patients/{patientId}` — clinic cohort, linkedUid
- `clinical_snapshots/{patientId}` — mirror of RTDB when migrated

When ready: add Firestore SDK + replace mock cohort in `LiveCkmDataSource.watchPatients`.

---

## 5. Verification checklist

- [ ] Rules deployed to `ckm-twin`
- [ ] Patient signup creates profile + vitals + `patient_links`
- [ ] Doctor login creates `doctors/{uid}`
- [ ] Sensor test write → patient app shows LIVE (not DEMO)
- [ ] Doctor can read `clinical_snapshots/{patientId}` after intake
- [ ] Custom claims + tightened rules before hospital pilot

---

## 6. Do not change without Flutter sync

- `firebase_options.dart` project IDs
- `database.rules.json` path names (`clinical_snapshots`, not `clinical_snapshot`)
- Patient email convention `@twin.com`

See also: [DATA_CONTRACT_FLUTTER.md](DATA_CONTRACT_FLUTTER.md)
