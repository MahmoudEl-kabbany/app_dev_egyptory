# Contributing to Egyptory

We work **by feature module, not by front end / back end**: each person owns their module end to end (screens, state, Firestore collections, rules section, Cloud Functions). The skeleton is designed so you almost never touch someone else's files.

## Who owns what

| Owner | Folders under `egyptory/lib/features/` | Rules section | Functions |
|---|---|---|---|
| Mahmoud Magdy | `auth/ profile/ restaurants/ reviews/ passport/ safety/` | ACCOUNTS, REVIEWS/TIPS/CHECK-INS/RESTAURANTS/SAFETY | onReportCreated, onReviewCreated, onCheckInWritten, setRole |
| Mahmoud Ashraf | `trips/ join/ meeting_point/ album/ notifications/` | TRIPS | onStopWritten, onVoteWritten, onJoinRequestWritten |
| Rana Ali | `explore/ place/ planner/ snap/ matching/` + `core/theme`, `core/widgets` | PLACES, AI CACHES | (none yet) |
| Everyone | `core/models`, `core/firestore`, `core/router/routes.dart`, ARB files, `seed/` | n/a | n/a |

## Branches

- `main` is always green (analyze + tests pass). Never commit directly to it.
- Branch from `main`: `magdy/<topic>`, `ashraf/<topic>`, `rana/<topic>` (e.g. `ashraf/live-plan-voting`).
- Keep PRs small (one screen or one flow). Rebase on `main` at least once a day:
  `git fetch && git rebase origin/main`.
- Another teammate reviews every PR. Squash-merge.

## Where to put your code

1. **Screens** go in `features/<feature>/screens/`. To wire one up, change the `builder:` of its route in your `features/<feature>/<feature>_routes.dart`. Every route already exists and shows a `PlaceholderScreen`.
2. **Repositories / services** go in `features/<feature>/data/`. Register them in your module's provider list (`accountsModuleProviders`, `tripsModuleProviders` or `exploreModuleProviders`). You don't need to edit `app.dart`.
3. **Navigation**: use `context.push(AppRoutes.trip(id))`, never a string literal. A new route needs a constant in `core/router/routes.dart` plus a `GoRoute` in your routes file.
4. **Firestore**: use the typed refs in `Db` (`context.read<Db>().stops(tripId)`) and the names in `Col`. Never write a collection name as a string.
5. **Strings**: put them in `lib/l10n/app_en.arb` **and** `app_ar.arb`, with keys prefixed by your feature (`trips_lockPlan`). Use them with `context.l10n.trips_lockPlan`.
6. **Colors / spacing**: use `AppColors`, `AppSpacing` and `AppRadius`, never a hex value in a feature.
7. **Location**: always go through `LocationService`, never `Geolocator` directly (the demo depends on it).
8. **AI**: always go through Rana's services. The model never orders stops or computes distances.

## Shared files (coordinate before editing)

These files affect everyone, so change them in a **small dedicated PR** and post in the group chat:

- `pubspec.yaml` / `pubspec.lock` (adding a package)
- `lib/core/models/*` (adding a field is OK if `fromMap` tolerates it missing; never rename or remove one without agreement)
- `lib/core/router/routes.dart`, `app_router.dart`, `app.dart`
- `lib/l10n/*.arb` (add keys only inside your feature's section)
- `firestore.rules` (edit only your section), `firestore.indexes.json`
- `lib/core/theme/*`, `lib/core/widgets/*` (Rana reviews)

## Cross-module contracts

Some features depend on another module. Each dependency is an **abstract class with a working stub**, registered by its abstract type, so nobody waits on anyone else:

| Contract | Provided by | Used by | Stub lives in |
|---|---|---|---|
| `PlannerService` | Rana | Ashraf | `features/planner/planner_service.dart` |
| `MatchingService` | Rana | Ashraf | `features/matching/matching_service.dart` |
| `ReviewSummaryService` | Rana | Magdy | `features/place/data/review_summary_service.dart` |
| `ProfileCard` widget | Magdy | Ashraf | `features/profile/widgets/profile_card.dart` |
| `PlaceReviewsTab` widget | Magdy | Rana | `features/reviews/widgets/place_reviews_tab.dart` |
| `CheckInService` | Magdy | Rana | `features/passport/data/check_in_service.dart` |
| `LocationService` | Ashraf | all | `core/services/location_service.dart` |
| `NotificationService` | Ashraf | all | `features/notifications/notification_service.dart` |

**Don't change a contract's method signatures** without telling the consumer. Add a new method instead.

## Definition of done

- [ ] `flutter analyze` → *No issues found!*
- [ ] `flutter test` passes (add tests for any logic: repositories with `FakeFirebaseFirestore`, pure functions)
- [ ] Works in English **and** Arabic (RTL), with no hard-coded strings
- [ ] Firestore rules updated for any new collection or field you write, and tested in the emulator
- [ ] Composite indexes added to `firestore.indexes.json` if a query needs one
- [ ] Shared files changed only as described above
- [ ] Screenshots in the PR for UI changes

## Commit messages

`<area>: <what changed>`, e.g. `trips: live voting with boost/veto`, `rules: restrict stop edits to editors`.
