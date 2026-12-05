# Egyptory: Flutter app

See the [root README](../README.md) for setup, and [CONTRIBUTING](../CONTRIBUTING.md) for how we work.

Quick start (emulators):

```bash
firebase emulators:start            # terminal 1
cd functions && npm run seed:emulator   # terminal 2, once
flutter run --dart-define=USE_EMULATORS=true
```

- **Node 22.12 or newer** is needed for the Cloud Functions to load in the emulator
  (older versions fail with `ERR_REQUIRE_ESM`). Check with `node --version`; on Windows,
  `winget upgrade OpenJS.NodeJS.22`.
- **"Port taken" when starting the emulators?** On Windows, Ctrl+C often leaves the
  Firestore emulator running. Free the ports (only Firebase emulators are stopped), then start again:
  ```powershell
  powershell -ExecutionPolicy Bypass -File scripts\kill-emulators.ps1
  ```
- The emulators keep data in memory, so re-run the seed after every restart.
