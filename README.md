# Egyptory

**Story · History · Territory.** Egyptory is a social exploration app for Egyptian cities. Friends pick a city, plan a day or a few days together, settle disagreements with a vote and follow one live plan. Solo travelers can join public plans, with AI suggesting the best matches. On the ground, Snap and Listen tells the story of the monument you photograph in Arabic or English, and every verified visit turns a place gold on your map of Egypt.

Team: **Rana Ali** (Explore, AI and design) · **Mahmoud Ashraf** (group trips and joining) · **Mahmoud Magdy** (accounts, restaurants and reviews)

Full guides: [`docs/guides/`](docs/guides/) (implementation guide + one handoff per teammate).

---

## Tech stack

| Layer | Technology |
|---|---|
| Client | Flutter, Provider + StreamProvider, go_router |
| Auth / DB / files | Firebase Authentication, Cloud Firestore, Firebase Storage |
| Push | Firebase Cloud Messaging, sent by Cloud Functions (TypeScript) |
| AI | Gemini Flash through Firebase AI Logic (`firebase_ai`), protected by App Check |
| Routing data | OSRM REST (walking times), flutter_map + OpenStreetMap tiles |
| Offline | Firestore offline cache + Hive (`hive_ce`) |
| Device | geolocator, image_picker, mobile_scanner, speech_to_text, flutter_tts |

Firebase project: **`egyptory-d3510`**. Android package / iOS bundle id: **`com.egyptory.app`**.

## Repository layout

```
egyptory/                 Flutter app (open THIS folder in your IDE)
  lib/
    main.dart             bootstrap (Firebase, App Check, emulators, Hive)
    app.dart              provider tree + MaterialApp.router
    core/                 SHARED: config, theme, router, models, Firestore paths, services, widgets
    features/<feature>/   one folder per feature, owned by one teammate
    l10n/                 app_en.arb, app_ar.arb (Arabic + English, RTL)
  test/                   unit + widget tests (fake Firebase)
  functions/              Cloud Functions (TypeScript) + seed script
  seed/                   cities, places, sub-elements + fact cards (JSON)
  firestore.rules         security rules (sections per owner)
  firestore.indexes.json  composite indexes
  storage.rules
docs/guides/              PDFs: implementation guide + handoffs (HTML sources in src/)
```

## First-time setup

Prerequisites: Flutter **3.47+** (Dart 3.13), Node **22**, Java **17+** (for the emulators), Firebase CLI (`npm i -g firebase-tools`), Android Studio with an emulator.

```bash
git clone <repo> && cd app_dev_egyptory/egyptory
flutter pub get
cd functions && npm install && npm run build && cd ..
firebase login              # once
```

## Daily development (local emulators: no real data touched)

```bash
# terminal 1: start Auth, Firestore, Storage, Functions emulators (UI at http://localhost:4000)
cd egyptory
firebase emulators:start --import=./emulator-data --export-on-exit

# terminal 2: seed places once per fresh emulator
cd egyptory/functions && npm run seed:emulator

# terminal 3: run the app against the emulators
cd egyptory
flutter run --dart-define=USE_EMULATORS=true
```

VS Code users: pick **"Egyptory (emulators)"** in Run and Debug (see `.vscode/launch.json`).
Physical phone on the same Wi-Fi? Add `--dart-define=EMULATOR_HOST=<your PC's LAN IP>`.
Two-emulator demo with fake GPS: add `--dart-define=DEMO_LOCATION=true`, then open **Settings → Developer tools** to teleport/walk.

## Before every PR

```bash
flutter analyze        # must say "No issues found!"
flutter test           # must pass
```

Read [CONTRIBUTING.md](CONTRIBUTING.md) for branches, shared files and the definition of done.

## Secrets

No secret is committed. `firebase_options.dart` / `google-services.json` are public client config (safe). The Gemini key lives on Firebase's servers (AI Logic) behind App Check. Service-account keys are git-ignored. Never commit them.
