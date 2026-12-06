# Egyptory design system

For Mahmoud Ashraf and Mahmoud Magdy. Everything here is generated from the real code in `egyptory/lib/core/theme` and `egyptory/lib/core/widgets`. If a name below does not compile, the code wins; tell Rana.

```dart
import 'package:egyptory/core/theme/app_colors.dart';
import 'package:egyptory/core/theme/app_theme.dart';        // also exports AppSpacing and AppRadius
import 'package:egyptory/core/theme/app_text_styles.dart';
import 'package:egyptory/core/widgets/widgets.dart';        // every shared widget + context.l10n + context.lang
```

In `lib/features/<x>/screens/` the relative form is `../../../core/widgets/widgets.dart`.

---

## 1. See everything

**The widget gallery** shows every token, widget and button state on one scrolling page.

- Route: `/dev/gallery`
- Menu path (debug builds only): **Settings → Developer tools → Widget gallery** (first entry in the route index).

**Run the app on the emulators** (from the repo root, then the `egyptory/` folder):

```bash
firebase emulators:start                              # terminal 1
cd functions && npm run seed:emulator                 # terminal 2, once
cd egyptory
flutter run --dart-define=USE_EMULATORS=true          # add --dart-define=DEMO_LOCATION=true for the location simulator
```

`USE_EMULATORS=true` points Auth, Firestore, Storage and Functions at the local emulators (`10.0.2.2` from the Android emulator).

---

## 2. References

| Where | What |
|---|---|
| `docs/wireframes/*.png` | One PNG per screen. **Every screen that has a wireframe must match it**: layout, spacing, colors, fonts, radii, icons, copy. |
| `docs/wireframe_sources/*.dc.html` | The exact values (px, hex, weights). Read these instead of eyeballing the PNG. |
| `docs/DESIGN_SPEC.md` | Colors, type, shape, and the Egypt-map exception. **The spec wins** over the Implementation Guide. |

Screen → route:

| Wireframe | Route |
|---|---|
| Main.png | `/explore` (Egypt map home; the map is the one deliberate deviation, see the spec) |
| CityHub.png | `/explore/city/:cityId` |
| PlanTrip.png | `/trips/new` (premium toggle "no featured places") |
| GroupPlan.png | `/trips/:tripId` |
| Timeline.png | `/trips/:tripId/plan` |
| SnapListen.png | `/snap` |
| MeetingPoint.png | `/trips/:tripId/meet` |
| Photos.png | `/trips/:tripId/album` (the Egyptures album) |
| Passport.png | `/passport` |
| Discover.png | `/trips/public` |
| JoinRequests.png | `/trips/:tripId/requests` |
| PlaceReviews.png | `/explore/place/:placeId` (reviews tab, nationality filter chips) |
| GetFeatured.png | `/owner/featuring` |
| PostTrip.png | `/trips/:tripId/feedback` |

Welcome, Sign in, Sign up and Onboarding also have wireframes (see `docs/AUTH_AND_LOGO.md`). Restyle the existing auth logic; do not rewrite it.

---

## 3. Rules

1. **Tokens only.** Use `AppColors`, `AppTextStyles` (or `Theme.of(context).textTheme`), `AppSpacing` and `AppRadius`. No hard-coded colors, font sizes, radii, or spacing numbers.
2. **Shared widgets first.** Use what is in `core/widgets` before building your own. Wherever a featured place appears, use `FeaturedBadge`.
3. **No wireframe? Same visual language.** Settings, empty and error states, dialogs, snackbars and sheets use the same tokens and shared widgets: poster/postcard feel, gold primary buttons, pill chips. **Never leave the default Material look anywhere.** The theme already restyles dialogs, sheets, snackbars, switches, list tiles and inputs; do not override it per screen.
4. **English-only UI.** There is no language toggle and no RTL mode. Arabic appears only as **content**: poster and postcard titles, place and city names (`nameAr`), and the Arabic narration option. Draw it with `ArabicText` (Reem Kufi for display, Cairo for body, letter spacing 0, never uppercased, its own RTL direction).
5. **No hard-coded user-facing strings.** Add them to `app_en.arb` with **your feature prefix** (`auth_`, `trips_`, `profile_`, ...) and read them with `context.l10n.<prefix>_<key>`. Do not add keys with someone else's prefix, and do not use `ui_` (that is the shared widget kit's).
6. **Exactly one gold primary button per screen** (`AppButton` primary).
7. **Do not edit `core/theme` or `core/widgets` directly.** See section 7.

---

## 4. Shared widgets

All import from `package:egyptory/core/widgets/widgets.dart`. Signatures are exact; `required` is marked.

### Buttons

| Widget | Purpose | Key parameters |
|---|---|---|
| `AppButton` | The button. Gold primary, navy, outline, white. | `label` (positional, required), `onPressed` (required, null = disabled), `variant: AppButtonVariant.primary/navy/outline/white`, `size: AppButtonSize.large(54)/medium(40)/compact(34)`, `icon`, `loading`, `expand` |
| `CircleIconButton` | Round icon button, e.g. on photo art. | `icon` (required), `onPressed`, `size = 40`, `iconSize`, `background`, `foreground`, `semanticLabel` |
| `BackCircleButton` | White circle back arrow for poster headers. | `onPressed` (defaults to pop), `size = 40` |

```dart
AppButton('Generate my plan', onPressed: _generate, loading: _busy);
AppButton('View plan', onPressed: _open, variant: AppButtonVariant.outline, size: AppButtonSize.medium, expand: false);
PosterHeader(title: 'Luxor', leading: const BackCircleButton());
```

### Fields and options

| Widget | Purpose | Key parameters |
|---|---|---|
| `LabeledTextField` | Uppercase label above a 52px field with a lapis leading icon. `obscureText` adds Show/Hide. | `label` (required), `controller`, `hint`, `leadingIcon`, `obscureText`, `keyboardType`, `validator`, `errorText`, `onChanged`, `onFieldSubmitted`, `enabled`, `autofillHints`, `maxLines`, `focusNode` |
| `PillTextField` | 42px pill input plus a round lapis action button (Snap "ask" bar). | `hint` (required), `actionLabel` (required), `controller`, `onSubmitted`, `onAction`, `actionIcon = Icons.mic_rounded` |
| `OptionCard` | Selectable card with icon, title, subtitle (role picker, photo visibility). | `icon` (required), `title` (required), `subtitle`, `selected` (required), `onTap` (required), `size: OptionCardSize.large/compact` |
| `DaysStepper` | "7 days  − +" pill (Plan trip). | `days` (required), `onChanged` (required), `min = 1`, `max = 30` |
| `DayCircles` | Numbered day circles (Timeline), 1-based. | `count` (required), `selected` (required), `onChanged` (required) |

```dart
LabeledTextField(label: l10n.auth_email, leadingIcon: Icons.mail_outline, controller: _email);
LabeledTextField(label: l10n.auth_password, leadingIcon: Icons.lock_outline, obscureText: true);
DaysStepper(days: _days, onChanged: (v) => setState(() => _days = v));
```

### Chips and badges

| Widget | Purpose | Key parameters |
|---|---|---|
| `Pill` | Small rounded label. | `label` (positional, required), `background`, `foreground`, `icon`, `dense`, `fontSize` |
| `TagChip` | Selectable chip (tastes, nationality filter). | `label` (required), `selected`, `onTap`, `tone: TagChipTone.gold/navy`, `dense`, `whiteTextWhenNavy` |
| `FeaturedBadge` | The gold "Featured" label. **Use wherever a featured place appears.** | none |
| `LocalBadge` | "LOCAL · CITY" badge for local tips. | `city` |
| `MatchBadge` | Match percentage. | `percent` (required), `style: MatchBadgeStyle.pill/circle/soft`, `size = 46` |

```dart
Wrap(spacing: AppSpacing.chipGap, children: [TagChip(label: 'Street food', selected: true, onTap: _toggle)]);
if (place.isFeatured) const FeaturedBadge();
MatchBadge(percent: 92, style: MatchBadgeStyle.circle);
```

### Cards, posters and surfaces

| Widget | Purpose | Key parameters |
|---|---|---|
| `PosterHeader` | Full-bleed illustrated header with a big white title. | `title` (required), `titleAr`, `subtitle`, `image`, `height = 220`, `leading`, `trailing`, `bottom`, `art`, `titleSize = 52` |
| `PosterCard` | Postcard with corner slots and an optional dark footer. | `image`, `art`, `height = 168`, `radius`, `topStart`, `topEnd`, `bottomEnd`, `footer`, `onTap`, `semanticLabel` |
| `PosterCardFooter` | The dark title bar for a `PosterCard`. | `title` (required), `subtitle`, `trailing`, `opacity = 0.88` |
| `CityPosterCard` | Tall city tile, 132 x 196. | `name` (required), `secondaryName` (Arabic), `image`, `art`, `width`, `height`, `darkText`, `onTap` |
| `PosterThumb` | Rounded-square thumbnail (46 to 136px). | `size = 56`, `image`, `art`, `radius` |
| `PosterTitle` | Big uppercase poster text. | `text` (positional, required), `size = 34`, `color`, `maxLines`, `textAlign` |
| `PosterArt` / `PosterArtStyle` | The illustrated fallback art: `temple`, `pyramids`, `nile`. Used when there is no image. | `style` |
| `AppCard` | Standard card. | `child` (required), `tone: AppCardTone.outline/soft/highlight`, `radius`, `padding`, `onTap` |
| `AiCallout` | Sparkle callout for anything the AI wrote. | `text` (required), `title`, `caption`, `dense` |
| `InfoBanner` | Info strip with optional action. | `text` (required), `icon`, `actionLabel`, `onAction` |
| `PosterSheet` / `SheetHandle` | Rounded-top sheet body with a drag handle. | `child` (required), `padding`, `showHandle` |
| `StatsRow` / `StatItem` | Row of value + label stats. | `items` (required), `StatItem(value:, label:)` |
| `AppProgressBar` | Rounded progress bar. | `value` (required), `height = 8`, `color`, `trackColor` |
| `SectionTitle` | 15px w800 navy heading with optional trailing widget. | `text` (positional, required), `action` |
| `ArabicText` | Arabic content (names, narration, titles). | `text` (positional, required), `display` (Reem Kufi), `size`, `color`, `weight`, `height`, `maxLines`, `textAlign` |

```dart
PosterHeader(title: place.name, titleAr: place.nameAr, leading: const BackCircleButton(), bottom: RatingStars(rating: place.rating));
PosterCard(topStart: const FeaturedBadge(), footer: PosterCardFooter(title: place.name, subtitle: '1 day · 3 h'), onTap: _open);
AiCallout(text: summary, title: 'Review summary', caption: 'AI · 38 reviews');
```

### Avatars and ratings

| Widget | Purpose | Key parameters |
|---|---|---|
| `InitialsAvatar` | Circle with the first letter of a name. `.raw(text)` shows text as is ("+1"). | `name` (positional), `size = 28`, `tone: AvatarTone.navy/lapis/gold`, `ring` |
| `AvatarStack` | Overlapping avatars with a "+N". | `names` (required), `size = 28`, `max = 4` |
| `RatingStars` | Gold stars, half stars; interactive if `onChanged` is set. | `rating` (required), `size = 18`, `onChanged`, `gap = 2`, `filledColor`, `emptyColor` |

```dart
AvatarStack(names: trip.memberNames);
RatingStars(rating: 4.5, size: 14);
RatingStars(rating: _stars.toDouble(), size: 32, onChanged: (v) => setState(() => _stars = v.round()));
```

### States

| Widget | Purpose | Key parameters |
|---|---|---|
| `LoadingView` | Centered spinner. | none |
| `ErrorView` | Error with retry. | `error`, `onRetry` |
| `EmptyState` | Empty list message. | `message`, `icon`, `action` |
| `asyncView<T>` | Builds a widget from an `AsyncSnapshot` with loading and error handled. | `snap`, `builder` |

```dart
StreamBuilder<List<Trip>>(stream: repo.watch(), builder: (c, s) => asyncView(s, (trips) => TripList(trips)));
EmptyState(message: 'No trips yet', action: AppButton('Plan a trip', onPressed: _new, expand: false));
ErrorView(error: e, onRetry: _reload);
```

### Navigation helpers

| Widget | Purpose | Key parameters |
|---|---|---|
| `UnderlineTabs` | Tab strip with a 3px gold underline (for tabs that swipe, use `TabBar`; it has the same look). | `labels` (required), `selectedIndex` (required), `onChanged` (required), `gap`, `padding` |
| `SegmentedPill<T>` | Pill with a navy thumb on the selected segment. | `items` (required, `SegmentedItem(value:, label:)`), `value` (required), `onChanged` (required), `background` |
| `CircleShortcut` | 52px round shortcut with a label (city hub). | `icon`, `label`, `onTap` (all required) |
| `CityCircle` | 64px city circle; the selected one gets a gold ring. | `name` (required), `image`, `art`, `selected`, `onTap` |
| `LogoMark` / `LogoWordmark` | The pin logo, and the logo plus "EGYPTORY". `onDark` for navy backgrounds. | `size = 40` / `fontSize = 22`, `onDark` |

```dart
UnderlineTabs(labels: const ['Reviews', 'Local tips', 'About'], selectedIndex: _tab, onChanged: (i) => setState(() => _tab = i));
Row(children: [CircleShortcut(icon: Icons.route_rounded, label: 'Plan a trip', onTap: _plan)]);
const LogoWordmark(fontSize: 28, onDark: true);
```

`PlaceholderScreen` (title, owner, figure, params, links) is the stub every unbuilt route uses; replace it with the real screen.

---

## 5. Which widgets for which screen

Find your screen, then use the listed widgets. The "Build locally" column is what the kit does not cover (see section 7).

**Skip the `EN | عربي` toggle** that still appears at the top of the Welcome, Sign in, Sign up and Onboarding wireframes. The UI is English-only; leave that spot empty.

Common pieces on every screen: the bottom navigation (Explore, Trips, Passport, Profile) is already in `app_shell`; do not rebuild it. Page titles use `Theme.of(context).textTheme.headlineMedium` (or `displaySmall` for the 40px wireframe titles). Dialogs (`showDialog`), bottom sheets (`showModalBottomSheet`), snackbars and switches are already themed: just call them.

### Mahmoud Ashraf: trips, joining, meeting point, album

| Screen (wireframe, route) | Use these widgets | Build locally |
|---|---|---|
| **My trips** `/trips` (no wireframe) | `asyncView` + `LoadingView`/`ErrorView`, `AppCard` or `PosterCard` per trip, `AvatarStack`, `Pill`, `AppButton` (primary "Plan a trip", outline "Join with code"), `EmptyState` | |
| **Plan your trip** PlanTrip.png `/trips/new` | `PosterHeader` (city, `trailing: Pill('Deep guide')`), `Pill(background: skyTint, foreground: lapisBlue)` for "Step 1 of 2", `SectionTitle('Days and group')`, `DaysStepper`, `AvatarStack` + `AppButton` outline compact ("+ invite"), `TagChip` for tastes, themed `Switch` for premium, `AppButton` primary "Generate my plan" (`loading: true` while generating) | |
| **Join by code / invite** `/trips/join`, `/invite/:code` (no wireframe) | `LabeledTextField` (code), `AppButton`, `InfoBanner` for errors | QR scanner view |
| **Group plan (live)** GroupPlan.png `/trips/:tripId` | `PosterCard` with `topStart: Pill('Boosted by Omar')` and `footer: PosterCardFooter(title, subtitle, trailing: Boost + Veto buttons)`, `AppButton` primary compact (Boost) and `AppButtonVariant.white` compact (Veto), `AppCard(tone: soft)` with `MatchBadge(style: circle)` for "Group match · 1 conflict", `AppButton` compact ("AI split"), `AvatarStack`, `Pill('LIVE')`, `AppButton(variant: navy)` "Lock plan (organizer)" | |
| **Timeline** Timeline.png `/trips/:tripId/plan` | `PosterHeader`, `DayCircles`, `PosterThumb(size: 136)` per stop, `Pill` for the walk minutes, `AiCallout(dense: true)` for "AI ordered by distance, hours and heat", `AppButton` outline ("Rebuild from here") and primary ("Invite friends"), `AvatarStack` | The vertical timeline line between stops |
| **Invite** `/trips/:tripId/invite` (no wireframe) | `AppCard(tone: soft)` with the code, `AppButton` (Share), `OptionCard` (compact) for access level | QR image |
| **Join a trip (public plans)** Discover.png `/trips/public` | `UnderlineTabs` (For you / All public plans / Solo travelers), `AppCard` per plan, `MatchBadge` (pill), `Pill` ("Women only", "Ages 20 to 35"), `AvatarStack`, `AiCallout(dense: true)` for the match reason, `AppButton(size: medium)` primary "Request to join" and outline "View plan" | |
| **Join requests** JoinRequests.png `/trips/:tripId/requests` | `InfoBanner` (who can request) + `Pill` ("2 new"), `AppCard` per requester, `InitialsAvatar`, `MatchBadge(style: circle)` (88%) and `MatchBadge(style: soft)` (71%), `StatsRow` (plans joined, trip-mate rating, cities explored), `RatingStars`, `AiCallout` (why they match), `AppButton` navy ("Accept") and outline ("Reject") | |
| **Meeting point** MeetingPoint.png `/trips/:tripId/meet` | `InitialsAvatar` + `Pill` (distance) for the member pins, `PosterSheet` for the bottom panel, member rows with `InitialsAvatar`, `AppButton` primary "Meet here", `PosterThumb(size: 56)` + `InfoBanner(actionLabel: 'Add')` for the nearby suggestion, `AiCallout` for "AI fair point" | The live map (`flutter_map`) and its markers |
| **Egyptures album** Photos.png `/trips/:tripId/album` | `PosterHeader` or `SectionTitle`, `AppButton` compact ("+ Add photos"), `SegmentedPill` (All / Group / Only me), `PosterCard(footer: PosterCardFooter(opacity: 0.85))` per photo with `topStart: Pill` for visibility, `showModalBottomSheet` + `PosterSheet`, `OptionCard(size: OptionCardSize.compact)` x3 (Only me / My group / Everyone), `PosterThumb(size: 56)`, `AppButton` Save | The photo grid layout |
| **Notifications** (no wireframe) | `AppCard` rows, `InitialsAvatar`, `Pill`, `EmptyState` | |

### Mahmoud Magdy: accounts, profile, reviews, passport, owner area

| Screen (wireframe, route) | Use these widgets | Build locally |
|---|---|---|
| **Welcome** Welcome.png | `PosterArt` background, `LogoWordmark(fontSize: 28, onDark: true)`, `PosterTitle` ("Every stone has a story."), `AppButton` primary ("Create account") and `AppButtonVariant.white` ("Sign in"), `AppTextStyles.label` for "STORY · HISTORY · TERRITORY" | |
| **Sign in** SignIn.png `/sign-in` | `LogoWordmark`, `textTheme.headlineMedium`, `LabeledTextField` x2 (password: `obscureText: true` gives Show/Hide), a themed `TextButton` ("Forgot password?"), `AppButton` primary (`loading` while signing in), `AppButton` outline ("Create account"), `errorText` or `InfoBanner` for failures | |
| **Sign up** SignUp.png `/sign-up` | Same as Sign in, with three `LabeledTextField`s (email, password, confirm password) | |
| **Onboarding** Onboarding.png `/onboarding` | `LabeledTextField` (name), `OptionCard(size: large)` x2 (Traveler / Restaurant owner), `AppButton` primary "Continue"; extra profile fields reuse `LabeledTextField` and `AppCard(tone: soft)` with a themed `Switch` per "show this?" | Image picker, nationality picker |
| **Place reviews tab** PlaceReviews.png (your `PlaceReviewsTab` inside Rana's place page) | `TagChip(tone: TagChipTone.navy)` for the nationality filter, `AiCallout(title:, caption: 'AI · 38 reviews', text:)`, `AppCard` per review, `InitialsAvatar`, `RatingStars`, `LocalBadge` and `AppCard(tone: AppCardTone.highlight)` for local tips, `AppButton` ("Write a review") | The page's `UnderlineTabs` belongs to Rana's place screen |
| **Trip feedback** PostTrip.png `/trips/:tripId/feedback` | `RatingStars(onChanged: ...)` (interactive), `LabeledTextField(maxLines: 3)`, `SectionTitle`, `PosterThumb(size: 46)` + `FeaturedBadge` for each visited place, `InitialsAvatar` + `AppButton` outline compact ("Edit") for "Shown as", `AppButton` primary "Post feedback" | |
| **Passport** Passport.png `/passport` | `AppProgressBar`, `StatsRow` ("7 of 27"), `CityPosterCard` for unlocked stamps, `ArabicText(display: true)` for the Arabic city name, `Pill` ("+50 hidden gem"), `EmptyState` for no check-ins | The dashed "Locked" stamp card |
| **Owner: Featuring** GetFeatured.png `/owner/featuring` | `PosterHeader` or navy header, `Pill('LIVE')`, `AppCard(tone: highlight)`, `StatsRow` (plans this week, taps, rating), `SegmentedPill` (1 week / 1 month / 3 months), `TagChip` (Lunch plans, Dinner plans, Family trips), `FeaturedBadge` preview, `AppButton` primary "Request featuring" | |
| **Owner: Listing / Reviews / Profile** `/owner/*` (no wireframe) | `AppCard`, `LabeledTextField`, `RatingStars`, `InitialsAvatar`, `AppButton`, `EmptyState` | |
| **Profile, Edit profile, Privacy, Public profile** `/profile/*` (no wireframe) | `InitialsAvatar` (large `size`), `StatsRow`, `AppCard`, `SectionTitle`, `LabeledTextField`, themed `Switch` and `ListTile`, `MatchBadge`, `AppButton`. Your `ProfileCard` is built from `AppCard` + `InitialsAvatar` + `Pill`. | |
| **Settings** `/profile/settings` | `ListTile`s, themed `Switch`, `AppButton` (Sign out). The language option is gone (English-only). | |

For both of you: loading, empty and error states are `LoadingView`, `EmptyState(message: ...)` and `ErrorView(onRetry: ...)`, or `asyncView` for a `StreamBuilder`/`FutureBuilder`.

---

## 6. Theme tokens

### Colors (`AppColors`)

| Token | Hex | Use |
|---|---|---|
| `nileNavy` | `#0B2A5B` | Primary text, headers, outline buttons |
| `lapisBlue` | `#1F4FBF` | Links, icons, secondary accents |
| `sunGold` | `#FFC72C` | Primary buttons, highlights, selected states |
| `deepGold` | `#E0A100` | Gold text and borders, stars, bottom edge of gold buttons |
| `white` | `#FFFFFF` | Backgrounds, text on navy |
| `skyTint` | `#E8F0FF` | Chips, soft panels (`lapisTint` is the same value) |
| `goldTint` | `#FFF8DE` | Selected option card background |
| `goldLight` | `#FFE9A0` | Light gold fill, pressed gold |
| `goldMid` | `#F2C14E` | Mid gold in illustrations and pressed state |
| `midNavy` | `#123775` | Mid navy in illustrations |
| `sand` | `#F7F3EA` | Warm neutral surface |
| `ink` | `#0A1730` | Body text |
| `inkMuted` | `#5A6B8C` | Secondary text, captions |
| `hint` | `#9AA7C2` | Placeholder and disabled text |
| `divider` | `#E3E9F4` | Hairlines and card borders (1px) |
| `borderStrong` | `#C9D8F5` | Input and option-card borders (1.5px) |
| `handle` | `#D5DDEC` | Sheet drag handle |
| `success` / `danger` / `warning` | `#1F9D63` / `#D64545` / `#E59A1A` | Status |
| `featured` / `visitedGold` | `= sunGold` | Featured label; verified-visited fill |

### Text (`AppTextStyles`, `Theme.of(context).textTheme`)

Fonts: **Bebas Neue** (English headlines), **Manrope** (body), **Reem Kufi** (Arabic display), **Cairo** (Arabic body). Small labels are 11px, uppercase, letter-spaced.

| Style | Where to use |
|---|---|
| `AppTextStyles.poster(context, size:, color:)` | Big poster titles on art (or use `PosterTitle`) |
| `AppTextStyles.headline(lang, size:, color:, letterSpacing:)` | Headline font at a custom size |
| `AppTextStyles.body(lang, size:, weight:, color:, height:, letterSpacing:)` | Body font at a custom size or weight |
| `AppTextStyles.label(lang, color:, size:)` | The small uppercase field/section label (`AppTextStyles.upper(lang, text)` uppercases safely) |
| `textTheme.displayLarge / Medium / Small` | Headlines 56 / 46 / 40 |
| `textTheme.headlineLarge / Medium / Small` | Headlines 36 / 28 / 22 (screen titles) |
| `textTheme.titleLarge / Medium / Small` | Bold navy titles 17 / 15 / 13 |
| `textTheme.bodyLarge / Medium / Small` | Body 15 / 13 / 12 (`bodySmall` is muted) |
| `textTheme.labelLarge / Medium / Small` | Buttons and chips 14 / 12; small caps label 11 |

`lang` is `context.lang` (always `'en'` for the app UI). Prefer the text theme; reach for `body()`/`headline()` only when you need a size it does not have.

### Spacing (`AppSpacing`) and radius (`AppRadius`)

| Spacing | px | | Radius | px |
|---|---|---|---|---|
| `xs` | 4 | | `chip`, `button` | 999 (fully rounded) |
| `sm` | 8 | | `tag` | 8 |
| `md` | 16 | | `input` | 16 |
| `lg` | 24 | | `card` | 18 |
| `xl` | 32 | | `poster` | 22 |
| `screen` | 20 (horizontal screen padding) | | `hero`, `sheet` | 30 |
| `chipGap` | 8 | | | |

---

## 7. When a widget is missing

1. **Ask Rana** first. It may exist under another name, or be one parameter away.
2. If you cannot wait, **build it locally in your own feature folder** (`lib/features/<yours>/widgets/`) using only the tokens above, and **tell Rana** so it can be moved into `core/widgets`.
3. **Never edit `core/theme` or `core/widgets` yourself.** Changes go through Rana's PR so the whole team hears about them.

Also stop and tell Rana before touching `pubspec.yaml`, `core/models`, `routes.dart`, `app_router.dart`, `app.dart` or `firestore.indexes.json`.

---

## 8. Compare your screen with its wireframe

1. Run the screen on the emulator (section 1) and open its route.
2. Take a screenshot (Android Studio's camera icon, or `adb exec-out screencap -p > screen.png`).
3. Put it **next to** `docs/wireframes/<Screen>.png` at the same width (the wireframes are 390 px wide).
4. Fix every visible difference: spacing, radii, colors, fonts, icon style and copy. Check exact numbers in `docs/wireframe_sources/<Screen>.dc.html`.
5. Add both images to your PR description.
