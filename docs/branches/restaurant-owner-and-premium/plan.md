# Restaurant owner and premium plan

Branch: `magdy/restaurant-owner-and-premium`

## Status and scope

This is a planning document only. No branch or application changes have been made.

The branch completes the restaurant-owner Listing, Featuring, and Reviews tabs; featuring approval/expiry; premium Settings and planner integration; and only the remaining ProfileCard contract work that belongs to this scope. Preserve existing authentication, role guards, public-profile privacy, reviews, safety, and planner behavior.

## Existing implementation and gaps

- `features/restaurants/restaurants_routes.dart` already defines the four-tab owner shell, but Listing, Featuring, and Reviews are `PlaceholderScreen`s. Owner route separation exists in `session_redirect.dart` and is covered by `test/router_redirect_test.dart`.
- `RestaurantRepository` already exposes `watchOwnedBy`, `save`, `watchFeaturingRequests`, and `requestFeaturing`. `ReviewRepository.watchReviews(type, targetId)` already queries visible (`hidden == false`) reviews newest-first.
- `Restaurant` already models `placeId`, `featuredUntil`, `featuredSlots`, `plansThisWeek`, `pageTaps`, and `ratingAvg`. `Place` already models the planner-facing restaurant fields, `restaurantId`, and `featured`. Restaurant itself does not contain the location, opening hours, bilingual place names, tags, or visit duration needed to create a planner-usable place.
- The seed has a stable Nile Terrace link: `restaurants/nile-terrace` → `places/luxor-nile-terrace`. The place is currently seeded `featured: true`, and `functions/scripts/seed.js` sets `featuredUntil` to 30 days in the future. Change the demo seed behavior before testing approval; otherwise it appears featured without a request.
- Places are read-only to clients. No restaurant-to-place mirror, `onFeaturingRequestCreated`, or expiry handler currently exists.
- Firestore rules protect owner updates to `ownerId`, feature fields, and stats, but the create rule does not yet reject those protected fields. Rules tests do not cover restaurants or featuring requests.
- `onReviewWritten` currently aggregates place and trip-mate ratings, not restaurant ratings. Existing `ratingAvg` therefore needs a defined trusted writer before it can truthfully be called the restaurant rating.
- Premium foundations already exist: `AppUser.isPremium`, `SessionState.isPremium`, `Trip.noFeatured`, premium-aware trip creation, and planner filtering. Settings has no premium toggle, and `ProfileRepository.saveProfile` does not currently include `isPremium` in its merge patch.
- `ProfileCard(uid, trailing, onTap)` already reads only `publicProfiles`. It lacks the public stats row; the public-profile screen already shows stats, recent reviews, and block/report controls. The compact card has no safety menu.
- The owner review composite index is already present in `firestore.indexes.json`. Trip/week and viewer/day deduplication uses deterministic marker document IDs, not collection scans; the scheduled expiry/reset jobs query only their indexed status/date fields. Add a Firestore index only for a verified query that requires one.
- `setRole` exists and rules use `users/{uid}.role`; calling `setRole` after onboarding is not required for this branch. Keep the callable and role guards unchanged.

## Wireframe mapping and visual requirements

Before editing each screen, compare its references below with current mobile patterns. Use the existing owner shell and shared widgets; do not map desktop/browser dimensions directly to mobile. Use design tokens from `core/theme` and the shared widget kit. No new asset or icon is currently required.

| Screen | Existing Dart file | PNG reference | DC HTML reference | Handoff / design reference | Status | Differences and decisions |
|---|---|---|---|---|---|---|
| Owner Listing | `features/restaurants/restaurants_routes.dart`; new `features/restaurants/screens/owner_listing_screen.dart` | None dedicated. Shared owner chrome in `GetFeatured.png` | None dedicated. Shared owner chrome in `GetFeatured.dc.html` | Handoff Fig. 11; `DESIGN_SYSTEM.md` no-wireframe shared-widget rules | Placeholder / partial | Use the Get Featured owner header, tabs, bottom navigation, and design tokens. Below the shared tabs, show a compact restaurant selector only when the owner has multiple listings, followed by grouped Identity, Location & hours, and Planner details sections and one bottom-pinned Save action. |
| Owner Featuring | `features/restaurants/restaurants_routes.dart`; new `features/restaurants/screens/owner_featuring_screen.dart` | `docs/wireframes/GetFeatured.png` | `docs/wireframe_sources/GetFeatured.dc.html` | Handoff Fig. 11 | Exact content reference | Retain hero/header hierarchy, owner tabs and bottom navigation, live feature card and three stats, period chips, meal/audience chips, planner explanation, and primary CTA. Add loading, empty, pending, expired, error, success, and disabled states using shared tokens. |
| Owner Reviews | `features/restaurants/restaurants_routes.dart`; new `features/restaurants/screens/owner_reviews_screen.dart` | No owner-specific image; closest is `docs/wireframes/PlaceReviews.png` | No owner-specific source; closest is `docs/wireframe_sources/PlaceReviews.dc.html` | Handoff Fig. 10 review style and Fig. 11 owner chrome | Placeholder / partial | Reuse review list/card hierarchy, ratings, and empty/loading presentation. Do not include traveler-only write-review or local-tip actions on the owner read-only screen. |
| Profile Settings with premium toggle | `features/profile/screens/settings_screen.dart` | None | None | `DESIGN_SYSTEM.md` no-wireframe rules; premium switch example in `PlanTrip.png` / `PlanTrip.dc.html` | No wireframe | Keep Settings’ current list structure and use the themed switch/list styles. The PlanTrip reference governs switch styling only, not Settings layout. |
| ProfileCard and public-profile safety | `features/profile/widgets/profile_card.dart`; `features/profile/screens/public_profile_screen.dart` | Closest: `docs/wireframes/JoinRequests.png` | Closest: `docs/wireframe_sources/JoinRequests.dc.html` | Handoff Fig. 8 and existing public-profile implementation | Partial | Preserve the card's avatar/name/shared-details hierarchy and append the public stats row inside its existing card. Put block/report actions in a trailing overflow menu for other users only; this matches the handoff while keeping the main card tap target and constructor intact. |
| Trip creation and planner result state | `features/trips/screens/create_trip_screen.dart`, `features/planner/gemini_planner_service.dart`, `features/trips/widgets/stop_card.dart` | `PlanTrip.png`; `Timeline.png` | `PlanTrip.dc.html`; `Timeline.dc.html` | `DESIGN_SYSTEM.md` FeaturedBadge requirement | Existing implementation | Do not redesign. Verify premium switch behavior, regular-plan featured insertion and stop label in tests and emulator. Timeline reference does not itself show the Featured state. |

### Exact shared-widget substitutions and visual verification

- Owner chrome: retain `OwnerShell` and its four-item bottom navigation; use an owner header/tab strip consistent with the header and horizontal tabs in GetFeatured. Prefer shared `PosterHeader`, `UnderlineTabs`, and existing theme widgets instead of screen-specific styling. Keep a single owner chrome implementation shared by all three owner tabs.
- Featuring controls/cards: `AppCard`, `StatsRow`, `Pill`/`TagChip`, `AiCallout`, `AppButton`, and `FeaturedBadge` where a featured place appears.
- Listing form: `LabeledTextField`, shared selectors/options, `AppButton`, `AppCard`, and the project’s shared loading/error/empty states.
- Reviews: `AppCard`, `RatingStars`, shared avatars, `EmptyState`, and shared loading/error presentation.
- Premium Settings: themed `ListTile` and `Switch`, retaining the blocked-users, developer-tools, and sign-out entries.
- Profile stats: reuse `StatsRow` with public fields only; retain the exact `ProfileCard(uid, trailing, onTap)` constructor.
- Use `AppColors`, `AppSpacing`, `AppRadius`, and text theme only. Add feature-prefixed English UI strings to `app_en.arb`; do not add Arabic UI translations or modify the English-only guidance in `docs/DESIGN_SYSTEM.md`. Preserve Arabic user-generated/content fields where they are used for postcards, place names, narration, or similar content; those fields are data, not a second UI locale.
- Compare emulator screenshots with each referenced PNG at 390 px width. Check header/navigation, order, card sizes, spacing, alignment, chips/buttons/icons, all visual states, English text widths, and overflow. Capture English UI states for each changed screen and verify Arabic content fields still render in their intended content surfaces. No RTL-specific screenshots or layout behavior are required. Record any remaining mismatch in the implementation handoff.

## Milestone 1 — Owner Listing and Reviews

Implement an owner-managed listing, make it planner-readable, and show its visible restaurant reviews.

### Files and existing code to reuse

- Replace the Listing and Reviews placeholder builders in `egyptory/lib/features/restaurants/restaurants_routes.dart`.
- Create:
  - `egyptory/lib/features/restaurants/screens/owner_listing_screen.dart`
  - `egyptory/lib/features/restaurants/screens/owner_reviews_screen.dart`
  - `egyptory/lib/features/restaurants/widgets/owner_header.dart` and `owner_tab_strip.dart` for the shared owner chrome used by Listing, Featuring, and Reviews.
- Reuse and extend `egyptory/lib/features/restaurants/data/restaurant_repository.dart` (`watchOwnedBy`, `save`) and `egyptory/lib/features/reviews/data/review_repository.dart` (`watchReviews(ReviewTargetType.restaurant, restaurantId)`).
- Coordinate planner-required Place field/schema changes in `egyptory/lib/core/models/restaurant.dart`, `place.dart`, and `egyptory/lib/features/planner/gemini_planner_service.dart` with the Place/planner owner. Add planner input fields to Restaurant and keep older Firestore maps readable via tolerant defaults.
- Create a trusted `onRestaurantWritten` mirror trigger in `egyptory/functions/src/index.ts`; update `egyptory/firestore.rules`, `egyptory/functions/test/rules.test.js`, `egyptory/seed/restaurants.json`, `egyptory/seed/places_luxor.json`, and `egyptory/functions/scripts/seed.js`.
- Add owner UI strings to `egyptory/lib/l10n/app_en.arb` only; regenerate generated localization files using the established project workflow.
- Add `egyptory/test/restaurants/restaurant_repository_test.dart`, `owner_listing_screen_test.dart`, and `owner_reviews_screen_test.dart`; extend `egyptory/test/review_repository_test.dart`.

### Stable place ID, validation, and authorization

- New listing flow: generate a restaurant document ID first, derive the stable Place ID `restaurant-<restaurantId>`, save that link immutably, and let the trusted Cloud Function create/update `places/{placeId}`. Keep the existing Nile Terrace mapping unchanged for the seeded demo. Owners may manage multiple restaurants; use the repository's existing list stream and show a compact selector only when more than one exists.
- Do not let a client write to `places`. The mirror must write only approved place data and preserve server-owned `featured`, rating fields, and unrelated seeded place fields.
- Add the planner-required Place properties to Restaurant: `nameEn`, `nameAr`, `location`, `openingHours`, `avgVisitMin`, `tags`, `outdoor`, and `familyFriendly`, alongside existing `cityId`, `name`, `cuisine`, `phone`, and descriptions. Require the English display name and its Arabic content value, a city, a selected map location, and at least one valid weekly opening window. The interface labels and validation are English; `nameAr` is content data, not an Arabic UI locale. Default visit duration to 75 minutes, `outdoor` to false, and `familyFriendly` to false; let owners edit each. Cuisine, phone, and descriptions remain optional. Use existing place/taste tags as selectable options; an empty tag list is allowed.
- Listing form layout: show Identity fields first (English-labeled English name, Arabic name content field, cuisine, phone), then Location & hours (city selector, map-picker row opening a full-height city-centered map sheet with draggable pin and confirm action, followed by weekday opening-hour rows using shared time pickers), then Planner details (visit duration, outdoor and family-friendly toggles, tags, optional descriptions). Keep one gold Save action pinned above the owner bottom navigation; errors appear inline and focus the first invalid field. Validate trimmed names, required English display name and Arabic name content value, city selection, coordinate bounds, opening/closing order and valid windows, and visit duration > 0. No free-form coordinate entry is exposed.
- Rules: signed-in restaurant-owner role and matching `ownerId` on create; only the owner may edit that restaurant; reject immutable owner/place IDs and any direct client changes to `featuredUntil`, `featuredSlots`, `featuredForFamilyTrips`, `plansThisWeek`, `plansThisWeekWeek`, `pageTaps`, `ratingAvg`, `pendingFeaturingRequestId`, or `activeFeaturingRequestId`, including forged create values. Owners cannot delete restaurant documents.
- The owner Reviews screen must query only `ReviewTargetType.restaurant` for the owned restaurant ID. Existing repository query filters out hidden reviews; no author-private profile read is needed.
- Existing restaurant review query index is present; verify that exact query in emulator and add no redundant index.

### Tests and emulator proof

- Unit/repository tests: stable ID association; `save` and `watchOwnedBy`; validation boundaries; mirror payload excludes protected fields; visible-only restaurant review results.
- Widget tests: no restaurant / loading / load error; create and edit; invalid fields; save loading/success/error; Reviews loading/empty/populated, ratings, and visible review content.
- Rules tests: owner can create/edit allowed fields; traveler, different owner, and non-owner cannot; create/update cannot change protected fields; direct Place write is denied.
- Emulator steps: create owner and traveler; seed Nile Terrace with `--owner <ownerUid>`; confirm the restaurant and matching Place ID; create/edit a listing; verify mirror updates; verify direct forged feature/stats writes fail; open Reviews as owner and confirm other users cannot edit the listing.
- English UI: localize labels, validation, and status messages through `app_en.arb`; do not hard-code copy. Retain the Arabic place-name content field for content surfaces that use it, but do not require RTL layouts or Arabic UI translations.

### Demo acceptance

Seed one Nile Terrace restaurant for the known owner UID. The owner opens Listing, edits the seeded listing, saves it, and verifies its existing stable matching Place remains planner-readable. The owner opens Reviews and sees only visible restaurant reviews. A second listing, if created, receives the deterministic `restaurant-<restaurantId>` Place ID and appears in the selector.

## Milestone 2 — Featuring requests and approval

Build the owner Featuring tab to match GetFeatured and make request approval, stats, and expiry server-trusted and repeat-safe.

### Files and existing code to reuse

- Replace the Featuring placeholder; create `egyptory/lib/features/restaurants/screens/owner_featuring_screen.dart`.
- Reuse `RestaurantRepository.watchOwnedBy`, `watchFeaturingRequests`, and `requestFeaturing`; `Restaurant`, `FeaturingRequest`, `MealSlot`, and `FeaturingStatus` already exist.
- Add `onFeaturingRequestCreated` and an expiry mechanism in `egyptory/functions/src/index.ts`; create `egyptory/functions/test/featuring.test.js`; add a corresponding script in `egyptory/functions/package.json`.
- Add authenticated `requestFeaturing` and `recordRestaurantPageTap` callables in `egyptory/functions/src/index.ts`. Keep the existing Dart `RestaurantRepository.requestFeaturing()` API, but have it call the request callable; the callable transaction creates the pending request and enforces the active-request lock before the document-created approval trigger runs.
- Add server-owned marker documents for trip/week impressions and unique viewer/day page taps under private internal collections; deny all client reads/writes to those collections in `egyptory/firestore.rules`. Reuse the featuring request document ID as the request callable's idempotency key.
- Create `egyptory/test/restaurants/owner_featuring_screen_test.dart`; extend `restaurant_repository_test.dart` and `featured_rule_test.dart` for request behavior, active slots, expiry, and eligible placement.
- Extend restaurant/featuring rules and tests in `egyptory/firestore.rules` and `egyptory/functions/test/rules.test.js`. Deny direct client request creation as well as updates/deletes, because the callable enforces one pending/active campaign transactionally. No additional composite index is planned for deterministic marker documents.
- Coordinate the `plansThisWeek` event integration with Ashraf's existing stop trigger; do not fork or duplicate its event logic.
- Add English period, slot/audience, pending/approved/expired, disabled, retry, and feedback strings in `app_en.arb`.

### Displayed stats and trusted writers

- `plansThisWeek`, `pageTaps`, and `ratingAvg` are stored on `restaurants/{restaurantId}`. The current model and UI wireframe provide the fields; their production definitions/writers are incomplete.
- `ratingAvg`: the arithmetic mean of visible (`hidden == false`) `ReviewTargetType.restaurant` ratings; recompute after review create/update/delete/moderation using the existing review trigger and synchronize Place `ratingAvg`/`ratingCount` for planner scoring. `ratingCount` remains on Place; the owner card displays the mean.
- `plansThisWeek`: number of distinct trip documents with at least one saved stop referencing the restaurant's Place during the current UTC ISO week. A server-written marker keyed by restaurant, ISO week, and trip prevents duplicate counts when a trip has multiple stops or the trigger retries. The stop-write handler transactionally creates/deletes that marker and increments/decrements the Restaurant counter only for the current week; a scheduled UTC Monday reset sets the counter to zero and advances `plansThisWeekWeek`. Old markers expire after the week closes.
- `pageTaps`: cumulative unique signed-in non-owner viewers per restaurant per UTC day, recorded when the restaurant's place detail opens. The `recordRestaurantPageTap` callable validates the viewer and deduplicates with a restaurant/viewer/day marker before incrementing `pageTaps`; the owner does not inflate their own count. Add the call at the existing place-detail open point in `egyptory/lib/features/place/screens/place_screen.dart` through Rana's repository/screen integration.
- Owners can read the stats but may never write them directly. Do not display seeded placeholder values as live analytics without clearly treating them as demo fixture values.

### Request, approval, repeat, retry, and expiry behavior

- Match GetFeatured: 1 week / 1 month / 3 months, period chips; lunch/dinner meal-slot chips; the wireframe's Family trips audience chip; current/live status; stats; explanatory callout; and one primary request action. Family trips is an audience, not a time-of-day `MealSlot`. Add a `familyFriendly` restaurant field, a separate `familyTrips` request audience, and a default-false `Trip.isFamilyTrip` set through a compact pill in the existing Days and group section. The planner matches family-targeted featuring only to family trips; non-family-targeted campaigns remain eligible for either trip type. This is the single justified addition to the PlanTrip wireframe; keep its hierarchy and existing premium control unchanged.
- Request document is `restaurants/{restaurantId}/featuringRequests/{requestId}`. Store `ownerId`, `periodDays`, lunch/dinner `slots`, `familyTrips` audience flag, pending initial `status`, and server creation time. Validate authenticated owner identity, allowed duration (7/30/90 days), non-empty supported slots, audience compatibility with `Restaurant.familyFriendly`, and server-controlled timestamps/status.
- Prevent duplicate pending requests transactionally with Admin-SDK-owned `pendingFeaturingRequestId` and `activeFeaturingRequestId` fields on the restaurant. The client generates a request ID once and reuses it on retries; the callable returns the existing result only when the retried payload matches. Owners cannot write either marker. Do not rely on an untracked random `.add(req)` alone.
- The trigger only processes a valid pending request for the owning restaurant. In a transaction, mark it approved, move the request ID from pending to active, and set the trusted restaurant `featuredUntil`, `featuredSlots`, and `featuredForFamilyTrips` plus the linked Place `featured = true`. Start duration at approval time. Retries and repeated delivery must be idempotent and must not extend an already approved request.
- Allow one pending request and one active campaign per restaurant. Disable the CTA while pending or active; refuse requests during either state. Permit a new request after expiry. Preserve all request documents; completed periods become `expired`, never deleted.
- Run a scheduled expiry function every 15 minutes. It finds ended active periods, marks the matching request expired, clears the active request marker and restaurant live period/slots/audience, and sets Place `featured = false` only if the campaign still matches. This guards against a stale expiry retry clearing a newer period.
- Planner uses the restaurant metadata loaded by `GeminiPlannerService._featuredSlots`: retain only Restaurant records whose `isFeaturedNow` is true, use their `featuredSlots` for meal eligibility, and pass their family-audience settings into the featured rule. A family-targeted campaign requires both `Restaurant.familyFriendly` and `Restaurant.featuredForFamilyTrips` and is eligible only when `Trip.isFamilyTrip` is true; a campaign not targeting family trips remains eligible for either trip type. This timestamp check prevents stale Place `featured` data from leaking into plans before the scheduled expiry sweep.

### Tests and emulator proof

- Flutter tests: each duration, meal slot, and family audience selection; selected/unselected chips; stats; current/expired/pending states; disabled action and loading/success/error/retry behavior; request repeated while pending/active.
- Cloud Function tests with emulator: request callable enforces owner, schema, pending/active lock, and replay idempotency; valid approval updates restaurant and linked Place; invalid request is rejected; duplicate/concurrent delivery is idempotent; failed transaction can retry; expiry marks history expired and clears only the period it owns; expiry does not clear a newer period; unique page taps and plans-this-week markers count once, decrement when a trip no longer contains the restaurant, and reset correctly at the UTC week boundary.
- Rules tests: only the request callable can create a pending request; owner can read only owned request history; caller cannot forge owner/status/approval fields; no client create/update/delete of internal markers; direct updates to restaurant feature fields, request markers, stats, and Place remain denied.
- Emulator steps: seed Nile Terrace initially unfeatured; submit the selected period and slots; verify approved request and both featured documents; test pending/active repeated request; expire the period via controlled test timestamp/handler and verify history retained and planner flag false.
- English UI screenshots: compare the full Featuring screen against GetFeatured PNG/DC at 390 px width, including selected period/slots, pending/disabled CTA, active card, expired card, errors, and long English labels without overflow. Keep Arabic content strings out of interface labels.

### Demo acceptance

The Nile Terrace owner requests featuring for a selected duration and meal slot. The approval trigger updates `restaurants.featuredUntil` / `featuredSlots` and `places/luxor-nile-terrace.featured`. The owner cannot directly edit those fields or stats. Once ended, the request remains as expired history and the Place is no longer featured.

## Milestone 3 — Premium Settings and planner integration

Add a demo premium toggle while preserving role, visibility, and planner contracts.

### Files and existing code to reuse

- Edit `egyptory/lib/features/profile/screens/settings_screen.dart`.
- Add a dedicated authorized `setPremium(uid, value)` method to `egyptory/lib/features/profile/data/profile_repository.dart`. It writes only the signed-in user's `isPremium` field and leaves `saveProfile`'s privacy merge semantics unchanged.
- Add/extend tests in `egyptory/test/profile_repository_test.dart`, `profile_flow_test.dart`, and create `egyptory/test/settings_screen_test.dart`.
- Extend `egyptory/test/featured_rule_test.dart` and create `egyptory/test/luxor_seed_plan_test.dart` to verify ordinary versus premium Luxor plan output. Existing tests already cover `noFeatured` and `isPremium` behavior in the featured rule.
- Extend `egyptory/lib/core/models/restaurant.dart` with the planner-readable listing fields, `familyFriendly`, `featuredForFamilyTrips`, `plansThisWeekWeek`, request audience data, and server-owned request markers; extend `place.dart` only for fields actually mirrored to planner input. Extend `featured_rule.dart` and `gemini_planner_service.dart` to filter expired and family-ineligible featuring records. Extend `trip.dart` with default-false `isFamilyTrip`, expose a compact family-trip pill in `create_trip_screen.dart`, and thread the audience through the planner. Create `egyptory/test/trips/trip_model_test.dart` and `egyptory/test/trips/create_trip_screen_test.dart` for model compatibility and the trip creation control. Keep `SessionState.isPremium`, `Trip.noFeatured`, and existing premium filtering intact.
- Add `profile_premium*` strings in `egyptory/lib/l10n/app_en.arb`; regenerate generated localization files using the established project workflow. No route change is required.

### Behavior, rules, and tests

- Toggle writes only `users/{uid}.isPremium`; use the signed-in user and existing private-user authorization. Do not alter `role`, profile visibility, or public profile projection. The current live user document stream should update `SessionState.isPremium`.
- Confirm premium access gates the PlanTrip “no featured places” option; ordinary trip creation uses `noFeatured: false`; premium choice is persisted on `Trip.noFeatured`; planner also excludes featured places for a premium current session.
- Ordinary Luxor plan may include Nile Terrace only when it fits route, hours, tastes, meal slot, and end-time constraints. Its stop must use the existing shared `FeaturedBadge`/“Featured” label.
- Equivalent premium plan excludes it whether exclusion comes from trip `noFeatured` or current premium status. Keep both checks aligned.
- Rules tests: user can toggle their own premium field without changing role/privacy; another user cannot change it; role guards remain intact. Add rules validation for trip family audience being set only by the trip creator and not elevated into a premium entitlement.
- Unit tests: session reflects live profile changes; save preserves role and visibility; non-premium cannot enable the plan option; ordinary route can include and label eligible Nile Terrace; premium route excludes it.
- Emulator proof: toggle premium on/off in Settings; observe `SessionState`; create equivalent ordinary/premium Luxor trips and compare stops.
- English UI: localize the premium label/help in `app_en.arb` and preserve the current Settings row, switch alignment, and tap target.

### Demo acceptance

After featuring approval, generate otherwise equivalent Luxor plans as an ordinary traveler and a premium traveler. The ordinary plan can include Nile Terrace and labels it “Featured”; premium output excludes it. Premium switch changes session state without changing the user’s role or privacy settings.

## ProfileCard contract and related handoff work

- Preserve the exact public constructor `ProfileCard(uid, trailing, onTap)`, including optional `trailing` and `onTap`.
- Add focused widget coverage in `egyptory/test/profile_card_test.dart` and public-profile regression coverage in `egyptory/test/profile_flow_test.dart` (create the focused card test file if it does not exist).
- Add the missing stats row using only `PublicProfile.plansJoined`, `tripMateRating`, and `citiesExplored`. Keep the existing avatar/name/shared-details hierarchy, place a compact `StatsRow` after the details, and keep `trailing` at the row's end. Do not add a direct read to `users/{uid}`.
- Keep public profile reads restricted to `publicProfiles/{uid}`. Do not expose email, birth year, hidden gender/age/nationality/languages/home city, or other private fields.
- Full public profile block/unblock/report actions and review reporting already exist. Preserve these, blocked-user management, join-request block behavior, and the three-report moderation threshold. Add an overflow block/report menu to `ProfileCard` only for a different user, leaving self-cards unchanged; use the existing `SafetyRepository`, confirmation/success/error patterns, and `showReportFlow`. Keep the card tap interaction and optional `onTap` contract intact.
- Recent trip-mate reviews are already on the full public profile. Avoid expanding scope to reimplement them in ProfileCard.
- Preserve sign-in persistence/password reset, verified-check-in review eligibility, trip feedback ratings, passport stamp updates, and existing moderation behavior.

## Cross-team ownership and required coordination

- Rana owns `core/models`, Place/planner surfaces, `explore/`, `planner/`, `core/theme`, and `core/widgets`; coordinate Place schema/mirror fields, planner expiry semantics, `FeaturedBadge`, and shared widget needs.
- Ashraf owns `trips/` and `onStopWritten`; coordinate `plansThisWeek` counting and any stop-event integration. Do not edit Ashraf’s trip screens or rules without agreement.
- Shared files requiring coordination under `CONTRIBUTING.md`: core models, routes if necessary, ARB files (feature-prefixed additions only), Firestore rules (Magdy-owned section only), indexes, and Cloud Functions shared index.
- Retain the current custom `setRole` callable and role guards. There is no need to invoke it after onboarding for current rules.

## Settled implementation decisions

The proposal, implementation guide, Magdy handoff, existing data contracts, and available wireframes establish the product requirements. The following implementation choices are fixed for this branch wherever those sources leave implementation detail unspecified:

1. **Listing schema and creation UX:** support multiple restaurants per owner because `watchOwnedBy` returns a collection. Use a selector only when there is more than one listing; otherwise omit it to preserve the GetFeatured hierarchy. New listings receive `restaurant-<restaurantId>` as their immutable Place ID. Use a city-centered map sheet with draggable pin for location, shared time pickers for opening hours, an English display name plus Arabic place-name content value, optional cuisine/phone/descriptions, a default 75-minute visit, an outdoor switch, and existing planner tags. Keep all labels, validation, and other interface copy in English; Arabic is supported only as content for place names, postcards, narration, and similar existing content surfaces. A trusted Cloud Function mirrors the data because client Place writes are forbidden. This follows the proposal's Place data model and handoff's explicit mirror-or-seed choice.
2. **Family trips:** treat the wireframe's Family trips chip as an audience selector, not a meal slot. Store `familyTrips` separately from lunch/dinner `slots`; add `Restaurant.familyFriendly` and default-false `Trip.isFamilyTrip`. Add a compact family-trip pill in the existing PlanTrip Days and group section, without moving or redesigning existing controls. The planner applies a family-targeted request only to family trips; campaigns without that audience remain available to either type.
3. **Stats:** `plansThisWeek` counts distinct saved trips with a matching stop in the current UTC ISO week, one count per trip regardless of repeated stops or trigger retries. `pageTaps` is cumulative unique signed-in non-owner viewers per restaurant per UTC day. `ratingAvg` is the mean of visible restaurant reviews, synchronized to the linked Place rating for planner ranking. All are server-owned.
4. **Request lifecycle:** one pending request and one active campaign per restaurant; disable/refuse another request while either exists. Begin the 7/30/90-day duration at approval, not submission. Allow a new request after expiry. Keep request history and mark ended campaigns `expired`; never delete them. Use transaction/idempotency markers for approval and a scheduled 15-minute expiry sweep that cannot clear a newer campaign.
5. **ProfileCard:** implement the handoff's missing public stats and block/report menu. Place stats below shared profile details and the safety actions in a trailing overflow menu shown only for another user's card. Keep the public card's interaction surface and constructor unchanged.
6. **English UI and Arabic content:** use English interface copy and `app_en.arb` only. Do not add Arabic UI translations, RTL layouts, a language toggle, or changes to the English-only guidance in `docs/DESIGN_SYSTEM.md`. Preserve Arabic data/content only in existing content-specific surfaces such as postcards, place names, and narration.
7. **Role claim:** retain `setRole` and the existing user-document role checks. A post-onboarding `setRole` call is not required for this work.

These are branch implementation decisions, not additional user approvals. The only required cross-team work is coordination on shared model/planner changes with Rana and trip-family/stop-count integration with Ashraf; no scope is left awaiting a product decision.

## Emulator and manual acceptance checklist

### Demo flow

1. Start Firebase emulators; create known traveler and restaurant-owner accounts; seed with `npm run seed:emulator -- --owner <ownerUid>`.
2. Confirm Nile Terrace belongs to that owner, its stable place ID is `luxor-nile-terrace`, and both restaurant/place begin unfeatured.
3. Verify owner and traveler land in their correct route areas; traveler cannot open `/owner/*`; owner remains inside owner routes except allowed Settings/dev.
4. Owner opens Listing, edits or creates the restaurant, saves, and confirms the matching planner-readable Place exists with the stable ID.
5. Owner opens Reviews and sees visible restaurant reviews only.
6. Owner requests featuring with the agreed duration/slot; verify request state, approval, restaurant period/slots, and Place featured flag.
7. Verify repeated/pending requests follow the agreed policy; an owner cannot directly write `featuredUntil`, `featuredSlots`, `plansThisWeek`, `pageTaps`, `ratingAvg`, or Place fields.
8. Generate an eligible ordinary Luxor plan and verify Nile Terrace can appear with “Featured”; generate the equivalent premium plan and verify it is excluded.
9. Expire the campaign and verify the request remains expired, the Place is no longer featured, and a later/newer campaign is not cleared by a stale expiry retry.
10. Toggle premium in Settings and verify the live session changes without altering role or privacy.

### Regression/manual checks

- Owner/traveler route separation.
- Existing sign-in persistence and password-reset flow.
- Public-profile privacy toggles: only enabled public fields appear.
- Block/unblock, blocked-user list, and join-request behavior.
- Verified-check-in review eligibility and review moderation visibility.
- Trip feedback ratings and public trip-mate rating projection.
- Passport stamps and city counts.
- Three-report moderation for supported content; user reports remain reports and do not automatically ban accounts.
- English-only interface copy across changed screens; existing Arabic postcard/place-name/narration content remains intact.
- Premium and featuring behavior, including expiration and the Featured stop label.

## Validation and screenshot evidence for implementation

- Run focused Flutter tests for restaurants, review repository, premium settings, featured rule, and Luxor plan first; then `flutter analyze` and the relevant/full `flutter test` suite.
- Run `cd egyptory/functions; npm run build`, `npm run test:rules`, and the new featuring emulator test script. Run relevant existing function tests for review aggregation/moderation as applicable.
- Capture English UI emulator screenshots at 390 px width for Listing (empty/create/edit/error/success), Featuring (selection/pending/live/expired/error/disabled), Reviews (loading/empty/populated), PlanTrip with the family-trip pill, Settings premium on/off, and ProfileCard/public profile; compare against mapped PNG/DC sources. Separately confirm Arabic content continues to appear only in its existing content surfaces; no Arabic UI or RTL screenshots are required.
- Record each exact command and result in the implementation handoff/PR; document any remaining visual mismatch and any deviations from the wireframes.
