# ckm_raqib_twin_pro

**RAQIB CKM Digital Twin Pro** — Flutter app (Patient mobile + Doctor mobile + CLINIC PRO dashboard).

> **Teammates:** start with **[FLUTTER_HANDOFF.md](FLUTTER_HANDOFF.md)** and the **[integration/](integration/)** folder.

## Run locally

```bash
flutter pub get
flutter run -d chrome --web-hostname localhost --web-port 8080
```

Open [http://localhost:8080](http://localhost:8080)

## Tests & analysis

```bash
flutter test
flutter analyze
```

## Project structure

- **Patient app** — vitals, 3D body twin, treatment, chat
- **Doctor mobile** — cohort, monitor, What-If simulation
- **Doctor dashboard** — Treatment Lab, AI insights, live monitoring
- **Integration layer** — auth, repositories, Firebase RTDB, Azure simulation API

## Documentation

| Document | Description |
|----------|-------------|
| [FLUTTER_HANDOFF.md](FLUTTER_HANDOFF.md) | Full handoff guide for all teams |
| [integration/INTEGRATION_CHECKLIST.md](integration/INTEGRATION_CHECKLIST.md) | Cross-team integration phases |
| [integration/FIREBASE_TEAM.md](integration/FIREBASE_TEAM.md) | Firebase + sensors |
| [integration/AZURE_DOCKER_AI_TEAM.md](integration/AZURE_DOCKER_AI_TEAM.md) | Azure BFF + AI + Docker |
| [PRODUCTION_READINESS.md](PRODUCTION_READINESS.md) | Production audit |
| [integration/](integration/) | API contracts, screen map, known gaps |

## Firebase

Project ID: `ckm-twin` (see `lib/firebase_options.dart`)

## License

Graduation / hospital pilot — internal use.
