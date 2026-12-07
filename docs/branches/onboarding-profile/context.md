# Onboarding and profile handoff

Mahmoud Magdy’s implementation is on `magdy/onboarding-profile`. The [branch plan](plan.md) records feature and Android acceptance checks.

## Implementation

- `OnboardingScreen` retains the name, role, and optional details across Back and Continue. Skip saves the required fields with default visibility. Finish validates and saves the completed draft. The session redirect selects Explore or Owner Listing.
- `ProfileEditor` supplies the optional step and both roles’ Edit and Privacy screens. Spoken languages and nationality are stored as codes. Home city uses Rana’s city repository. The public card resolves the city name only when the profile shares it. Ashraf’s `ProfileCard(uid, trailing, onTap)` constructor is unchanged.
- `ProfileRepository.saveProfile` merges changes against the latest private document in a transaction and writes the public projection in that transaction. A stale form therefore preserves intervening edits to other fields, including visibility changes. Birth year and email remain private.
- Each photo upload gets a revision-specific filename. If another onboarding attempt already created the profile, the transaction keeps the winning documents and the editor discards its own upload. Cleanup still supports legacy `profile.jpg` objects. A committed removal queues the old URL in the private document until Storage deletion succeeds.

## Verification

- After the concurrency fixes, Flutter analysis was clean and all 412 Flutter tests passed. The rebuilt emulator-configured APK completed the Android gallery, relaunch, two-account privacy and role checks described in the plan.

- Flutter analysis reported no issues. All 109 Flutter tests passed, including draft retention, Skip and Finish, retry after a failed save, navigation for both roles, concurrent edits, clearing fields, and hiding the home city on a public card.
- All 16 Firestore rules tests and both Storage emulator tests passed. The Storage checks read the replacement, verified that deleted objects no longer existed, and checked owner-only deletion.
- A separate Auth and Firestore emulator check created two signed-in accounts, signed one out and in again, read the five shared fields as the other account, hid them, and verified private-document isolation. Flutter widget tests exercised the screens and router with in-memory Firebase.
- The [onboarding](screenshots/onboarding.png), [edit](screenshots/edit-profile.png), and [privacy](screenshots/privacy.png) screenshots were captured with Flutter’s renderer at 390 × 844 logical pixels using the app’s English display fonts. At the wireframe width the onboarding header, fields, role cards, and primary action follow the reference. The existing Sign out action remains below Continue.
- The Android debug build used `USE_EMULATORS=true`. This Windows checkout needed `-Pkotlin.incremental=false` on the Gradle command line because the plugin cache and the project are on different drives.

