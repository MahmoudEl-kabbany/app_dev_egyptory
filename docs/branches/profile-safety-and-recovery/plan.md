# Profile safety and recovery plan

Branch: `magdy/profile-safety-and-recovery`

## Implementation status

- **Public profile and recent trip-mate ratings — complete.** Added the public profile and recent visible reviews, with visibility controlled by `publicProfiles`; retained the `ProfileCard(uid, trailing, onTap)` contract.
- **Blocking and moderation — complete.** Added profile block/report actions and blocked-user management; guarded join-request acceptance after a block; extended retry-safe moderation to photos, reviews, and tips. User reports do not automatically hide or disable accounts.
- **Password recovery and friendly auth errors — complete.** Added the SignIn wireframe's forgot-password action using `AuthRepository.sendPasswordReset`, with localized feedback that does not expose raw Firebase messages.
- **Validation passed:** `flutter analyze`; full `flutter test` (558 tests); `npm run test:rules`; and `npm run test:moderation` (Firestore Emulator with the compiled report trigger invoked directly). Built and launched the Android debug app, then hot-restarted it.
- **Manual end-to-end checks remain:** the account-to-account visibility, block/unblock and join-request flows, and Auth Emulator reset-email walkthrough below have not been performed manually.

## Starting point and constraints

- At planning time the branch was clean at `accb671`, the same commit as `origin/main`; the merge base was therefore the current main base.
- `ProfileCard(uid, trailing, onTap)` is an Ashraf-facing contract. Keep its constructor unchanged.
- Public profile data must continue to come only from `publicProfiles/{uid}`. `PublicProfile.projectionOf` and `ProfileRepository.saveProfile` already honor each visibility toggle and keep email/birth year private. Do not fetch private `users/{uid}` fields for another person's profile.
- `ReviewRepository.watchReviews` already orders newest first and filters `hidden == false`; use it for recent trip-mate ratings/reviews rather than introducing a parallel query.
- The JoinRequests wireframe has shared profile details, stats, the recent trip-mate review, and accept/reject actions. Its current `_RequesterCard` already renders those details, stats, and latest review. It is in Ashraf's `join/` module.
- No public-profile wireframe exists. Follow `DESIGN_SYSTEM.md`: shared widgets and tokens (`AppCard`, `InitialsAvatar`, `StatsRow`, `SectionTitle`, `Pill`, `AppButton`, `AppSpacing`, `AppRadius`, `AppColors`); no per-screen hard-coded styling.
- Ashraf owns `join/`, `album/`, the TRIPS rules, join-request enforcement, and `onJoinRequestWritten`. Magdy owns `profile/`, `safety/`, `reviews/`, the accounts/safety/reviews rules, and `onReportCreated`. Coordinate any edits to Ashraf-owned consumers rather than absorbing their feature work.

## Milestone 1 — public profile and recent trip-mate ratings

Implement the expanded public profile and connect profile cards to it, keeping the visibility projection intact.

Files/surfaces:

- `egyptory/lib/features/profile/profile_routes.dart`: replace the `/profile/user/:uid` placeholder with the public profile screen.
- `egyptory/lib/features/profile/screens/public_profile_screen.dart` (new): shared public details, profile stats, trip-mate rating summary, and recent reviews, all sourced from the public profile and visible reviews.
- `egyptory/lib/features/profile/widgets/profile_card.dart`: preserve the exact `ProfileCard(uid, trailing, onTap)` API; add only contract-safe presentation/navigation changes. Never expose a hidden field.
- Reuse `egyptory/lib/features/profile/data/profile_repository.dart` and `egyptory/lib/features/reviews/data/review_repository.dart`.
- Add feature-prefixed strings to both `egyptory/lib/l10n/app_en.arb` and `app_ar.arb` if needed. Keep shared-file changes limited to those keys.
- Coordinate with Ashraf before changing `egyptory/lib/features/join/screens/join_requests_screen.dart`; its expanded requester card already shows the first (newest) visible trip-mate review and the ratings/stats from `publicProfiles`.

Tests:

- Extend `egyptory/test/profile_flow_test.dart` to open a public profile and verify the shared fields/stats/reviews render, and that hidden fields stay absent when visibility changes.
- Extend `egyptory/test/profile_repository_test.dart` for any added projection invariants; retain the stale-editor/visibility regression coverage.
- Extend `egyptory/test/join/join_screens_test.dart` only with Ashraf's agreement, to pin the existing JoinRequests review/stat behavior and ensure the profile-card contract remains usable.
- Run `cd egyptory; flutter test test/profile_flow_test.dart test/profile_repository_test.dart test/review_repository_test.dart`; include `test/join/join_screens_test.dart` when coordinated.

Emulator proof:

1. Start Firebase emulators and run the app with `--dart-define=USE_EMULATORS=true`.
2. Create two accounts; set the profile owner's gender, age, nationality, languages, and home-city visibility independently.
3. Open the public profile as the other account and confirm only enabled fields appear, including after toggling a field off and reopening.
4. Submit trip-mate feedback for a completed shared trip; verify the aggregate and newest visible review appear both on the public profile and in the organizer's expanded JoinRequests card.

## Milestone 2 — blocking and moderation

Connect block/unblock actions through the existing safety repository and Firestore enforcement. Extend moderation from photos to reviews and tips, while keeping user reports as reports (no automatic account ban or profile hiding).

Files/surfaces:

- `egyptory/lib/features/profile/screens/public_profile_screen.dart`: add block/unblock and report actions with confirmation and clear success/error feedback.
- `egyptory/lib/features/profile/screens/settings_screen.dart` and, if clearer, `egyptory/lib/features/profile/screens/blocked_users_screen.dart` (new): list `SafetyRepository.watchBlockedBy` results and allow unblock.
- `egyptory/lib/features/safety/data/safety_repository.dart`: retain the existing `block`, `unblock`, `isBlockedEitherWay`, `watchBlockedBy`, and `report` paths; add only required helpers/tests.
- `egyptory/functions/src/index.ts`: expand `onReportCreated`, currently photo-only, to hide reported photos, reviews, and tips at `REPORT_HIDE_THRESHOLD` (3). Make processing safe for retries so one report document is counted once. A hidden trip-mate review must no longer contribute to the public aggregate; `onReviewWritten` already recalculates from visible reviews.
- `egyptory/firestore.rules`: preserve private `users` reads and `publicProfiles` owner writes; keep `blocks` owner-controlled and `reports` create-only/write-only; preserve user-authored visible-only review/tip/photo creation and hidden-content read restrictions. The TRIPS `joinRequests` rules already call `blockedEitherWay` on create. Coordinate with Ashraf on that TRIPS section; cover both block directions and decide/guard acceptance of a pending request if a block is added after it was sent.
- Ashraf-owned integration points: `egyptory/lib/features/join/screens/public_plans_screen.dart` watches `watchBlockedBy` to filter plans; `join/data/join_request_repository.dart` sends requests; `join/screens/join_requests_screen.dart` owns request decisions. `egyptory/lib/features/album/screens/album_screen.dart` reports photos through `SafetyRepository`; `album/data/photo_repository.dart` and photo visibility queries belong to Ashraf. Do not relocate these hooks.
- A report ID is currently one per reporter/target (`DocIds.report(reporterUid, targetId)`). Test distinct reporter IDs for a target and confirm repeated reports by the same reporter remain a single report.

Tests:

- Extend `egyptory/test/safety_repository_test.dart` for block/unblock and report uniqueness; retain write-once report coverage.
- Extend `egyptory/functions/test/rules.test.js` for profile/block/report permissions, both block directions on join requests, and denial of hidden-content reads by other users (preserve owner/author access where the rules currently allow it).
- Add a Functions/Firestore emulator integration test, e.g. `egyptory/functions/test/moderation.test.js`, which creates three independent reports for each photo, review, and tip target, waits for `onReportCreated`, and asserts `hidden` is false before the threshold and true at three. Also assert duplicate delivery does not inflate the count.
- Add a `test:moderation` script to `egyptory/functions/package.json` to run that emulator test consistently.
- Extend `egyptory/test/review_repository_test.dart` and the existing hidden-tip coverage in `egyptory/test/visits_and_reviews_test.dart` to verify hidden content is excluded from streams.
- Coordinate album UI assertions with Ashraf in `egyptory/test/album/album_test.dart`. The current test proves one photo report is created; it does not exercise three-report moderation.
- Run `cd egyptory; flutter test test/safety_repository_test.dart test/review_repository_test.dart test/visits_and_reviews_test.dart`; run `cd egyptory/functions; npm run test:rules` and `npm run test:moderation`.

Emulator proof:

1. Start Auth, Firestore, Functions, Storage, and Emulator UI; run the app with `USE_EMULATORS=true`.
2. As account A, block B from B's public profile; confirm B appears in A's blocked list and A's public-plan results react. Verify B cannot submit a join request to A's public trip. Unblock B and verify the plan/request path is restored. Repeat the create-denial check when the requester blocks the organizer.
3. Report one photo, one review, and one tip from three distinct reporter accounts per target. In Firestore, verify each target becomes hidden at its third distinct report; as another viewer confirm the album/review/tip streams no longer show it. Verify a duplicate report by one reporter cannot count twice.
4. Verify a `user` report is recorded but does not silently disable or hide the account.

## Milestone 3 — password recovery and friendly auth errors

Add the SignIn wireframe's forgot-password action and show safe, localized messages instead of raw Firebase exception text. Reuse `AuthRepository.sendPasswordReset`; do not add another reset API.

Files/surfaces:

- `egyptory/lib/features/auth/screens/sign_in_screen.dart`: add the forgot-password interaction (email prefilled from the form), call the existing repository method, and show localized success/failure feedback. Keep sign-up/sign-in submission and redirect behavior unchanged.
- `egyptory/lib/features/auth/data/auth_repository.dart`: reuse `sendPasswordReset(email)` as-is unless a test exposes a repository-level defect.
- Add a small auth error-code-to-localization mapping in `egyptory/lib/features/auth/` if needed; never display raw exception messages to users.
- Add feature-prefixed messages in `egyptory/lib/l10n/app_en.arb` and `app_ar.arb`.

Tests:

- Extend `egyptory/test/auth_screens_test.dart` to verify forgot-password calls `sendPasswordReset` with the trimmed email, success feedback, and representative Firebase error-code mappings without leaking raw exception text.
- Retain existing tests for sign-in/sign-up submission, loading recovery, and navigation.
- Run `cd egyptory; flutter test test/auth_screens_test.dart test/ui/friendly_error_test.dart`.

Emulator proof:

1. Start the Auth emulator and run the app with `USE_EMULATORS=true`.
2. Enter an existing account email, choose Forgot password, and verify the reset email appears in the Auth Emulator UI/outbox.
3. Try malformed/unknown email and transient/network failure cases; verify each presents a friendly localized message, with no raw Firebase message, and the sign-in form remains usable.

## Cross-milestone completion checks

- After each implementation milestone, run its targeted tests above. Before merge, run `cd egyptory; flutter analyze` and `cd egyptory; flutter test`, plus `cd egyptory/functions; npm run test:rules` and `npm run test:moderation`.
- Keep changes inside Magdy-owned feature folders/rules sections where possible. Coordinate `join/`, `album/`, TRIPS rules, shared ARB additions, and any route/shared-file changes with their owners.
- Implementation and automated validation are complete as summarized above. The manual emulator walkthroughs under each milestone remain as end-to-end verification steps.
