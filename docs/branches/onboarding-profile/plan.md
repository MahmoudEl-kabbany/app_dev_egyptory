# Mahmoud Magdy · Onboarding and profile

**Branch:** `magdy/onboarding-profile`. A traveler or restaurant owner can create a profile, edit it later, and control what another signed-in user sees.

## 1. Finish onboarding

- [x] Keep the existing name-and-role screen aligned with [Onboarding.png](../../wireframes/Onboarding.png) and its [HTML source](../../wireframe_sources/Onboarding.dc.html). Show a field error for a blank or whitespace-only name.
- [x] Continue opens an optional details step. Keep the draft in memory across Continue and Back. Finish saves the completed form. Skip saves the name and role with the default visibility settings and discards optional inputs. Each action that completes onboarding writes the profile once. The existing session redirect then takes the traveler to Explore or the owner to Listing.
- [x] Collect photo, gender, birth year, nationality, spoken languages, and home city. Validate supplied years, store country and language codes, and load cities from `PlacesRepository.watchCities()`. An empty or unavailable city list must still allow completion. Reuse these controls in Edit Profile.

## 2. Save profile details and visibility together

- [x] Save the private profile and its public projection in one Firestore transaction in `ProfileRepository.saveProfile`. On edit, apply changed fields to the latest stored profile before calculating what to publish. Preserve concurrent privacy changes, notification tokens, premium status, creation date, and server-owned public stats. Explicitly clearing an optional field clears its public value.
- [x] Offer the five existing visibility switches on the optional step and in Privacy. Gender and age start hidden. Nationality, languages, and home city use their existing visible defaults. Explain that name, role, and a supplied avatar appear on the public profile. Publish calculated age only when shared. Birth year and email stay private. Turning sharing off clears the previously published value while retaining the private detail.
- [x] Support selecting, previewing, replacing, and removing a photo. Use the existing image picker and Firebase Storage, the documented 512 px maximum width, and `StoragePaths.profilePhoto(uid)`. Handle cancellation, retries, and a failed save after upload. Verify actual deletion in the Storage emulator. The current image-only write rule needs a narrowly scoped owner-delete case for removal.

## 3. Make editing reachable for both roles

- [x] Replace the Edit Profile and Privacy placeholders. Prefill from the signed-in user's private profile, keep role fixed after creation, and discard unsaved edits on cancel. On failure, retain input and show a friendly retry message. Disable repeated submissions while saving.
- [x] Add Edit and Privacy child routes under `/owner/profile`. In the shared `ProfileScreen`, have each button select its `AppRoutes` destination by role. Travelers open `/profile/edit` or `/profile/privacy`. Owners open the equivalent screen under `/owner/profile`, within the existing role guard.
- [x] Show the shared home city's name on the public card when `publicProfiles/{uid}.homeCityId` is populated. Resolve the label from Rana's city data and omit it when hidden. Keep Ashraf's `ProfileCard(uid, trailing, onTap)` interface stable.
- [x] Use the shared fields, cards, switches, buttons, and avatar on screens without PNGs. Follow the English-only UI in the [design system](../../DESIGN_SYSTEM.md). Omit the wireframe's language toggle. Spoken languages are profile data. Put new copy under `auth_` or `profile_` keys in `app_en.arb` and regenerate localization outputs.

## 4. Acceptance and PR

- [x] In widget tests, check whitespace-only names, draft retention on Back, zero saves on Continue, one save on Finish or Skip, and retry after a failed save. In routing tests, finish onboarding for each role, open its Profile tab, tap Edit and Privacy, and assert the screen reached and the return path for each.
- [x] In repository tests, add a notification token after the edit form's snapshot is read and verify that saving the edit preserves it. Cover premium status, creation date, public stats, clearing optional values, and edits to older name-and-role-only profiles. Exercise photo replacement and removal against Storage rules, including owner-only deletion.
- [x] Run `flutter analyze` and `flutter test` from `egyptory/`, plus `npm run test:rules` from `egyptory/functions/` for Firestore rules coverage. Verify Storage behavior separately with the Storage emulator.
- [x] Verify both role destinations, relaunch, Edit, Privacy, and the public card in Flutter widget tests. Verify a minimal traveler and a detailed owner with two signed-in accounts on the Auth and Firestore emulators, including show/hide for all five fields and private-document access.
- [x] Verified on Android emulator-5554 with the rebuilt debug APK and local Firebase services. A traveler selected a native gallery photo, finished onboarding, relaunched, and hid their age. A second authenticated account saw the public age change from 28 to null, then completed owner onboarding with Skip on the same device.
- [x] Compare onboarding at the wireframe’s 390 logical pixels and save local Flutter-rendered screenshots of [Onboarding](screenshots/onboarding.png), [Edit Profile](screenshots/edit-profile.png), and [Privacy](screenshots/privacy.png).

## 5. Coordinate with parallel branches

Mahmoud requested local work only. The following team actions are deferred until the branch is shared.

- [ ] Before editing shared files, announce the affected paths in the team chat. Put new route constants, ARB keys and generated localizations, and any necessary shared-model edits in small dedicated PRs. Coordinate localization changes with Ashraf and regenerate from the combined ARB sources after rebasing. His group-trips branch also edits `storage.rules`; keep the profile-photo change scoped to the user-photo rule.
- [ ] Rebase onto `origin/main` daily. Keep feature PRs to one flow each, get a teammate review, and squash-merge. Include both branch planning documents when sharing the branch and leave the unrelated Android build output unstaged. See the [contributing guide](../../../CONTRIBUTING.md).

Password reset, premium, public-profile reviews, and block/report features belong to later flows. This branch covers privacy through the five profile-field switches.
