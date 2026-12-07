# Egyptory design spec (source of truth: the PNGs in wireframes/ and the HTML in wireframe_sources/)

Where this conflicts with the Implementation Guide (colors, fonts), THIS FILE WINS. Update core/theme to these values.

## Colors (most-used first, counted from the wireframe sources)
- navy (primary text, headers, outline buttons) #0B2A5B
- gold (primary buttons, camera button, highlights) #FFC72C ; deep gold (gold text/borders, stars) #E0A100
- lapis (links, secondary accents) #1F4FBF
- muted text #5A6B8C ; ink #0A1730
- sky tint (chips, soft panels) #E8F0FF ; borders #E3E9F4 / #C9D8F5
- background white #FFFFFF ; light gold fill #FFE9A0 / #F2C14E ; mid navy #123775

## Shape
- pills / chips / buttons: fully rounded (999)
- cards 18, hero/poster cards 22-30, small tags 3-8
- poster/postcard look: big Bebas Neue headlines (28-46px, up to 84 for hero), uppercase, tight

## Type
- Headlines: Bebas Neue. Body: Manrope (wireframes).
- Arabic content (poster and postcard titles, `nameAr`, Arabic narration): Reem Kufi for display, Cairo for body, letterSpacing 0, never uppercased, explicit RTL direction on that text only (`ArabicText`).
- Small labels 11px uppercase letterspaced; body 13-17px.

## Language
- The app UI is English only; the locale is locked to `en`. There is no language toggle and no RTL layout.
- Arabic appears only on posters and postcards, in city and place names (`nameAr`), and as the Arabic narration option in Snap and Listen (a per-feature choice, not the app locale).

## Screens -> routes (wireframe PNG -> route)
Main.png -> /explore (Egypt map home; REPLACE the map, see below)
CityHub.png -> /explore/city/:cityId
PlanTrip.png -> /trips/new (premium toggle "no featured places")
GroupPlan.png -> /trips/:tripId
Timeline.png -> /trips/:tripId/plan
SnapListen.png -> /snap
MeetingPoint.png -> /trips/:tripId/meet
Photos.png -> /trips/:tripId/album (the Egyptures album)
Passport.png -> /passport
Discover.png -> /trips/public
JoinRequests.png -> /trips/:tripId/requests
PlaceReviews.png -> /explore/place/:placeId (reviews tab, nationality filter chips)
GetFeatured.png -> /owner/featuring
PostTrip.png -> /trips/:tripId/feedback

## Map change (the only deliberate deviation from the wireframes)
The map in the wireframes looks bad. Do NOT copy it and do NOT use default OSM tiles on Explore home.
Build an illustrated Egypt: 27 governorates as tappable CustomPainter paths (from simplified GeoJSON, converted by a script into a Dart file), InteractiveViewer, navy land on sky-tint background, thin white borders, gold for unlocked cities, poster-style city markers with Bebas Neue labels, "X of 27 explored" pill. Tap -> animate zoom -> open city hub.
City hub / place maps (real streets): flutter_map with a light desaturated tile layer and custom gold/navy markers.

## Process
After building each screen, run it on the emulator, screenshot it, put it beside the wireframe PNG, fix every visible difference (spacing, radii, colors, fonts, icon style) before moving on.
