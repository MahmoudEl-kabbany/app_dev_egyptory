import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:egyptory/core/firestore/db.dart';
import 'package:egyptory/core/models/models.dart';
import 'package:egyptory/core/theme/app_theme.dart';
import 'package:egyptory/core/widgets/widgets.dart';
import 'package:egyptory/features/explore/data/city_themes.dart';
import 'package:egyptory/features/explore/data/places_repository.dart';
import 'package:egyptory/features/explore/screens/city_hub_screen.dart';
import 'package:egyptory/features/explore/widgets/art/place_art.dart';
import 'package:egyptory/features/explore/widgets/art/poster_art_kind.dart';
import 'package:egyptory/features/explore/widgets/hub_place_card.dart';
import 'package:egyptory/features/explore/widgets/place_photo.dart';
import 'package:egyptory/features/explore/widgets/theme_circle.dart';
import 'package:egyptory/l10n/app_localizations.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

/// 2026-01-05 is a Monday; 12:00.
final monday = DateTime(2026, 1, 5, 12);

OpeningHours daily(int open, int close) => OpeningHours({for (final d in OpeningHours.days) d: [OpenWindow(open, close)]});

Place place(
  String id,
  String name, {
  PlaceType type = PlaceType.monument,
  List<String> tags = const [],
  List<String> eras = const [],
  double rating = 0,
  bool featured = false,
  int visit = 90,
  String nameAr = 'اسم',
  OpeningHours? hours,
}) =>
    Place(
      id: id,
      cityId: 'luxor',
      nameEn: name,
      nameAr: nameAr,
      location: const GeoPoint(25.7, 32.6),
      type: type,
      tags: tags,
      eras: eras,
      ratingAvg: rating,
      featured: featured,
      avgVisitMin: visit,
      hours: hours ?? daily(6 * 60, 23 * 60),
    );

const luxor = City(id: 'luxor', nameEn: 'Luxor', nameAr: 'الأقصر', center: GeoPoint(25.69, 32.64));

/// Karnak 4.8, Souk 4.1 (hidden gem), Terrace (featured, unrated), Felucca (closed today),
/// Museum (closed now), Mosque (islamic, unrated).
List<Place> luxorPlaces() => [
      place('karnak', 'Karnak Temple', type: PlaceType.temple, tags: ['ancient-history', 'photography'], eras: ['pharaonic'], rating: 4.8, visit: 150),
      place('souk', 'Luxor Souk', type: PlaceType.market, tags: ['street-food', 'hidden-gems'], rating: 4.1, visit: 60),
      place('terrace', 'Nile Terrace', type: PlaceType.restaurant, tags: ['street-food'], featured: true, visit: 75),
      place('felucca', 'Felucca at sunset', type: PlaceType.viewpoint, tags: ['nile'], rating: 4.5, hours: const OpeningHours({})),
      place('museum', 'Luxor Museum', type: PlaceType.museum, tags: ['museums'], rating: 4.6, hours: daily(9 * 60, 10 * 60)),
      place('mosque', 'Abu Haggag Mosque', type: PlaceType.mosque, eras: ['islamic']),
    ];

class FakeRepo extends PlacesRepository {
  FakeRepo({this.city = luxor, this.places = const []}) : super(Db(FakeFirebaseFirestore()));

  City? city;
  List<Place> places;
  Object? failure;
  Completer<void>? gate;
  int loads = 0;

  @override
  Future<City?> getCity(String cityId) async {
    loads++;
    await gate?.future;
    if (failure != null) throw failure!;
    return city;
  }

  @override
  Future<List<Place>> getPlacesInCity(String cityId) async {
    await gate?.future;
    if (failure != null) throw failure!;
    return places;
  }
}

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  final visited = <String>[];

  /// The hub inside a router with probes for the routes it opens.
  Future<GoRouter> pumpHub(WidgetTester tester, FakeRepo repo, {String cityId = 'luxor', Locale locale = const Locale('en')}) async {
    tester.view.physicalSize = const Size(390, 3600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    visited.clear();
    final router = GoRouter(
      initialLocation: '/explore/city/$cityId',
      routes: [
        GoRoute(
          path: '/explore',
          builder: (_, _) => const Scaffold(body: Text('EXPLORE HOME')),
          routes: [
            GoRoute(path: 'city/:cityId', builder: (_, s) => CityHubScreen(cityId: s.pathParameters['cityId']!, now: () => monday)),
            GoRoute(
              path: 'today',
              builder: (_, s) {
                visited.add(s.uri.toString());
                return const Scaffold(body: Text('EXPLORE TODAY'));
              },
            ),
            GoRoute(
              path: 'place/:placeId',
              builder: (_, s) {
                visited.add(s.uri.toString());
                return const Scaffold(body: Text('PLACE PAGE'));
              },
            ),
          ],
        ),
        GoRoute(
          path: '/trips/new',
          builder: (_, s) {
            visited.add(s.uri.toString());
            return const Scaffold(body: Text('CREATE TRIP'));
          },
        ),
        GoRoute(
          path: '/snap',
          builder: (_, s) {
            visited.add(s.uri.toString());
            return const Scaffold(body: Text('SNAP'));
          },
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      Provider<PlacesRepository>.value(
        value: repo,
        child: MaterialApp.router(
          routerConfig: router,
          locale: locale,
          theme: AppTheme.light(locale.languageCode),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
        ),
      ),
    );
    await tester.pumpAndSettle();
    return router;
  }

  List<String> cardOrder(WidgetTester tester) {
    final cards = tester.widgetList<HubPlaceCard>(find.byType(HubPlaceCard)).toList();
    final byY = [for (final c in cards) (c.place.nameEn, tester.getTopLeft(find.byWidget(c)).dy)]..sort((a, b) => a.$2.compareTo(b.$2));
    return [for (final e in byY) e.$1];
  }

  group('what the hub shows', () {
    testWidgets('the hero with the big city name, the Arabic name and the number of places', (tester) async {
      await pumpHub(tester, FakeRepo(places: luxorPlaces()));
      // Luxor's own original poster, with a navy fade behind the gold title.
      final hero = find.byKey(const ValueKey('hubHeroArt'));
      expect(tester.widget<PosterArt>(find.descendant(of: hero, matching: find.byType(PosterArt))).style, PosterArtStyle.temple);
      expect(find.byKey(const ValueKey('hubHeroScrim')), findsOneWidget);
      final title = tester.widget<Text>(find.text('LUXOR'));
      expect(title.style!.color, const Color(0xFFFFC72C));
      expect(find.text('LUXOR'), findsOneWidget);
      expect(find.text('الأقصر'), findsOneWidget);
      expect(find.text('6 places'), findsOneWidget);
      expect(find.byType(BackCircleButton), findsOneWidget);
      expect(find.text('Places in Luxor'), findsOneWidget);
      expect(find.text('Start a Luxor trip with friends'), findsOneWidget);
    });

    testWidgets('one place is "1 place"', (tester) async {
      await pumpHub(tester, FakeRepo(places: [place('a', 'Only')]));
      expect(find.text('1 place'), findsOneWidget);
    });

    testWidgets('no tagline, no Events, no Offers, no City logo anywhere', (tester) async {
      await pumpHub(tester, FakeRepo(places: luxorPlaces()));
      for (final word in ['Events', 'Offers', 'City logo']) {
        expect(find.textContaining(word), findsNothing, reason: word);
      }
      expect(find.textContaining('[Catchy'), findsNothing);
      expect(find.textContaining('Kufic'), findsNothing);
    });

    testWidgets('the shortcuts are Plan trip, Snap and Explore today (three, nothing else)', (tester) async {
      await pumpHub(tester, FakeRepo(places: luxorPlaces()));
      expect(find.byType(CircleShortcut), findsNWidgets(3));
      expect(find.text('Plan trip'), findsOneWidget);
      expect(find.text('Snap'), findsOneWidget);
      expect(find.text('Explore today'), findsOneWidget);
    });

    testWidgets('a city document that is missing falls back to the governorate name', (tester) async {
      await pumpHub(tester, FakeRepo(city: null, places: [place('a', 'Some place')]), cityId: 'luxor');
      expect(find.text('LUXOR'), findsOneWidget);
    });
  });

  group('themes', () {
    testWidgets('circles: the same four in every city, empty ones faded, never Hidden gems or Food, art not icons', (tester) async {
      await pumpHub(tester, FakeRepo(places: luxorPlaces()));
      final circles = tester.widgetList<ThemeCircle>(find.byType(ThemeCircle)).toList();
      // Always Islamic, Coptic, Pharaonic, Nile. Food and Hidden gems are chips.
      expect([for (final c in circles) c.label], ['Islamic', 'Coptic', 'Pharaonic', 'Nile']);
      expect([for (final c in circles) c.art], [PosterArtKind.minaret, PosterArtKind.coptic, PosterArtKind.temple, PosterArtKind.nile]);
      // Luxor has no Coptic place: that circle is faded and cannot be tapped.
      expect([for (final c in circles) c.enabled], [true, false, true, true]);
      expect(find.descendant(of: find.byType(ThemeCircle), matching: find.byType(Icon)), findsNothing);
      expect(find.descendant(of: find.byType(ThemeCircle), matching: find.byType(PlaceArt)), findsNWidgets(4));
      await tester.tap(find.text('Coptic'));
      await tester.pumpAndSettle();
      expect(find.byType(HubPlaceCard), findsNWidgets(6), reason: 'a faded circle does nothing');
    });

    testWidgets('Qena and Giza use their landmark drawings for the hero', (tester) async {
      await pumpHub(tester, FakeRepo(places: [place('a', 'A', tags: ['pharaonic'])]), cityId: 'qena');
      final qena = tester.widget<PlaceArt>(find.descendant(of: find.byKey(const ValueKey('hubHeroArt')), matching: find.byType(PlaceArt)));
      expect(qena.landmarkId, 'qena-dendera-temple');
      await pumpHub(tester, FakeRepo(places: [place('a', 'A', tags: ['pharaonic'])]), cityId: 'giza');
      final giza = tester.widget<PlaceArt>(find.descendant(of: find.byKey(const ValueKey('hubHeroArt')), matching: find.byType(PlaceArt)));
      expect(giza.landmarkId, 'giza-pyramids');
    });

    testWidgets('a place is in ONE circle: Luxor Temple is Pharaonic, not Islamic; a corniche museum is not Nile', (tester) async {
      await pumpHub(tester, FakeRepo(places: [
        place('luxor-temple', 'Luxor Temple', type: PlaceType.temple, tags: ['ancient-history', 'temples'], eras: ['pharaonic', 'roman', 'islamic']),
        place('mummy', 'Mummification Museum', type: PlaceType.museum, tags: ['hidden-gems', 'pharaonic', 'museum', 'corniche'], eras: ['pharaonic']),
        place('felucca', 'Felucca at sunset', type: PlaceType.viewpoint, tags: ['sunsets', 'nile']),
      ]));
      expect([for (final c in tester.widgetList<ThemeCircle>(find.byType(ThemeCircle))) if (c.enabled) c.label], ['Pharaonic', 'Nile']);
      await tester.tap(find.text('Nile'));
      await tester.pumpAndSettle();
      expect(cardOrder(tester), ['Felucca at sunset']);
    });

    testWidgets('Pharaonic shows pyramids outside the temple cities', (tester) async {
      await pumpHub(tester, FakeRepo(places: [place('a', 'A', tags: ['pharaonic'])]), cityId: 'giza');
      expect(tester.widget<ThemeCircle>(find.widgetWithText(ThemeCircle, 'Pharaonic')).art, PosterArtKind.pyramids);
    });

    testWidgets('a city with one kind of place still shows four circles, one of them active', (tester) async {
      await pumpHub(tester, FakeRepo(places: [place('a', 'A', tags: ['ancient-history']), place('b', 'B', eras: ['pharaonic'])]));
      expect(find.byType(ThemeCircle), findsNWidgets(4));
      expect([for (final c in tester.widgetList<ThemeCircle>(find.byType(ThemeCircle))) if (c.enabled) c.label], ['Pharaonic']);
    });

    testWidgets('a city whose places match no theme shows no theme row and no chips', (tester) async {
      await pumpHub(tester, FakeRepo(places: [place('a', 'A', tags: ['free'])]));
      expect(find.byType(ThemeCircle), findsNothing);
      expect(find.text('Food'), findsNothing);
      expect(find.text('Hidden gems'), findsNothing);
      expect(find.byType(HubPlaceCard), findsOneWidget);
    });

    testWidgets('tapping a circle filters the list, tapping it again clears it', (tester) async {
      await pumpHub(tester, FakeRepo(places: luxorPlaces()));
      expect(find.byType(HubPlaceCard), findsNWidgets(6));

      await tester.tap(find.text('Nile'));
      await tester.pumpAndSettle();
      expect(cardOrder(tester), ['Felucca at sunset']);
      expect(tester.widget<ThemeCircle>(find.widgetWithText(ThemeCircle, 'Nile')).selected, isTrue);
      expect(tester.widget<ThemeCircle>(find.widgetWithText(ThemeCircle, 'Islamic')).selected, isFalse);

      await tester.tap(find.text('Nile'));
      await tester.pumpAndSettle();
      expect(find.byType(HubPlaceCard), findsNWidgets(6));
      expect(tester.widgetList<ThemeCircle>(find.byType(ThemeCircle)).any((c) => c.selected), isFalse);
    });

    testWidgets('choosing another circle replaces the filter', (tester) async {
      await pumpHub(tester, FakeRepo(places: luxorPlaces()));
      await tester.tap(find.text('Nile'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Islamic'));
      await tester.pumpAndSettle();
      expect(cardOrder(tester), ['Abu Haggag Mosque']);
    });

    testWidgets('the selected circle has the gold ring and a bold label', (tester) async {
      await pumpHub(tester, FakeRepo(places: luxorPlaces()));
      await tester.tap(find.text('Nile'));
      await tester.pumpAndSettle();
      final label = tester.widget<Text>(find.descendant(of: find.widgetWithText(ThemeCircle, 'Nile'), matching: find.text('Nile')));
      expect(label.style!.fontWeight, FontWeight.w800);
      final other = tester.widget<Text>(find.descendant(of: find.widgetWithText(ThemeCircle, 'Islamic'), matching: find.text('Islamic')));
      expect(other.style!.fontWeight, FontWeight.w600);
    });
  });

  group('filter chips', () {
    /// Hidden gems and Food chips are under the "Places in" heading.
    double headingY(WidgetTester tester) => tester.getTopLeft(find.text('Places in Luxor')).dy;

    testWidgets('Hidden gems and Food are chips under "Places in <City>", only when a place has the tag', (tester) async {
      await pumpHub(tester, FakeRepo(places: luxorPlaces()));
      expect(find.text('Hidden gems'), findsOneWidget);
      expect(find.text('Food'), findsOneWidget);
      expect(tester.getTopLeft(find.text('Food')).dy, greaterThan(headingY(tester)));
      expect(tester.getTopLeft(find.text('Food')).dy, lessThan(tester.getTopLeft(find.byType(HubPlaceCard).first).dy));

      await pumpHub(tester, FakeRepo(places: [place('a', 'A', tags: ['street-food'])]));
      expect(find.text('Food'), findsOneWidget);
      expect(find.text('Hidden gems'), findsNothing);
    });

    testWidgets('a chip filters, is gold-outlined while on, and tapping it again clears it', (tester) async {
      await pumpHub(tester, FakeRepo(places: luxorPlaces()));
      await tester.tap(find.text('Food'));
      await tester.pumpAndSettle();
      expect(cardOrder(tester), ['Nile Terrace', 'Luxor Souk']);
      final shape = tester.widget<Material>(find.ancestor(of: find.text('Food'), matching: find.byType(Material)).first).shape! as StadiumBorder;
      expect(shape.side.color, const Color(0xFFFFC72C));
      expect(find.byType(ThemeCircle), findsNWidgets(4), reason: 'the circles stay');

      await tester.tap(find.text('Food'));
      await tester.pumpAndSettle();
      expect(find.byType(HubPlaceCard), findsNWidgets(6));
    });

    testWidgets('choosing the other chip replaces it', (tester) async {
      await pumpHub(tester, FakeRepo(places: luxorPlaces()));
      await tester.tap(find.text('Food'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Hidden gems'));
      await tester.pumpAndSettle();
      expect(cardOrder(tester), ['Luxor Souk']);
    });

    testWidgets('a circle and a chip combine: both must match', (tester) async {
      final places = [
        ...luxorPlaces(),
        place('gem-temple', 'Medinet Habu', type: PlaceType.temple, tags: ['pharaonic', 'hidden-gems'], rating: 4.7),
      ];
      await pumpHub(tester, FakeRepo(places: places));
      await tester.tap(find.text('Pharaonic'));
      await tester.pumpAndSettle();
      expect(cardOrder(tester), ['Karnak Temple', 'Medinet Habu']);
      await tester.tap(find.text('Hidden gems'));
      await tester.pumpAndSettle();
      expect(cardOrder(tester), ['Medinet Habu']);
      // Nothing is both Pharaonic and Food: the Food chip is not offered inside
      // Pharaonic, so an empty list is never reachable.
      expect(find.text('Food'), findsNothing);
      expect(find.text('No places match these filters.'), findsNothing);
    });

    testWidgets('choosing a circle drops a chip that would leave nothing', (tester) async {
      await pumpHub(tester, FakeRepo(places: luxorPlaces()));
      await tester.tap(find.text('Food'));
      await tester.pumpAndSettle();
      expect(cardOrder(tester), ['Nile Terrace', 'Luxor Souk']);
      await tester.tap(find.text('Pharaonic'));
      await tester.pumpAndSettle();
      // Food is cleared, since no Pharaonic place is Food; the circle's places show.
      expect(cardOrder(tester), ['Karnak Temple']);
      expect(find.text('Food'), findsNothing);
      expect(find.text('No places match these filters.'), findsNothing);
    });
  });

  group('place cards', () {
    testWidgets('names and a "Type · ~N min" line', (tester) async {
      await pumpHub(tester, FakeRepo(places: luxorPlaces()));
      expect(find.text('Karnak Temple'), findsOneWidget);
      expect(find.text('Temple · ~150 min'), findsOneWidget);
      expect(find.text('Market · ~60 min'), findsOneWidget);
      expect(find.text('Restaurant · ~75 min'), findsOneWidget);
    });

    testWidgets('a 130px photo on top; a place with no photo shows its kind scene', (tester) async {
      await pumpHub(tester, FakeRepo(places: luxorPlaces()));
      final karnak = find.widgetWithText(HubPlaceCard, 'Karnak Temple');
      final photo = find.descendant(of: karnak, matching: find.byType(PlacePhoto));
      expect(tester.widget<PlacePhoto>(photo).card, isTrue);
      expect(tester.getSize(photo).height, 130);
      expect(tester.getTopLeft(photo).dy, tester.getTopLeft(karnak).dy);
      expect(tester.getTopLeft(find.text('Karnak Temple')).dy, greaterThan(tester.getBottomLeft(photo).dy));
      // The fake ids ('karnak') have no photo file, so the fallback scene is drawn.
      final art = find.descendant(of: karnak, matching: find.byType(PlaceArt));
      expect(tester.widget<PlaceArt>(art).kind, PosterArtKind.temple);
    });

    testWidgets('the Arabic name is drawn small under the English one', (tester) async {
      await pumpHub(tester, FakeRepo(places: [place('a', 'Karnak Temple', nameAr: 'معبد الكرنك', tags: ['free'])]));
      expect(find.text('معبد الكرنك'), findsOneWidget);
    });

    testWidgets('a long name wraps to two lines instead of being cut on one', (tester) async {
      await pumpHub(tester, FakeRepo(places: [place('t', 'Nile Terrace (demo restaurant)', type: PlaceType.restaurant, featured: true)]));
      final name = find.text('Nile Terrace (demo restaurant)');
      expect(tester.widget<Text>(name).maxLines, 2);
      // One line of 17px text (line height 1.25) is about 21px: two lines are clearly taller.
      expect(tester.getSize(name).height, greaterThan(30));
      expect(find.descendant(of: find.byType(HubPlaceCard), matching: find.byType(Text)).evaluate(), isNotEmpty);
      expect(tester.takeException(), isNull);
    });

    testWidgets('the Hidden gem chip is only on places with the hidden-gems tag', (tester) async {
      await pumpHub(tester, FakeRepo(places: luxorPlaces()));
      expect(find.text('Hidden gem'), findsOneWidget);
      expect(find.descendant(of: find.widgetWithText(HubPlaceCard, 'Luxor Souk'), matching: find.text('Hidden gem')), findsOneWidget);
      expect(find.descendant(of: find.widgetWithText(HubPlaceCard, 'Karnak Temple'), matching: find.text('Hidden gem')), findsNothing);
    });

    testWidgets('the gold rating pill is shown only when the rating is above 0', (tester) async {
      await pumpHub(tester, FakeRepo(places: luxorPlaces()));
      Finder rating(String card) => find.descendant(of: find.widgetWithText(HubPlaceCard, card), matching: find.byKey(const ValueKey('hubCardRating')));
      // Four of the six places are rated.
      expect(find.byKey(const ValueKey('hubCardRating')), findsNWidgets(4));
      expect(rating('Nile Terrace'), findsNothing);
      expect(rating('Abu Haggag Mosque'), findsNothing);
      final karnak = tester.widget<Pill>(rating('Karnak Temple'));
      expect(karnak.label, '4.8');
      expect(karnak.icon, Icons.star_rounded);
      expect(karnak.background, const Color(0xFFFFC72C));
    });

    testWidgets('chips sit on the poster: rating and Hidden gem top-left, Featured top-right, status bottom-right', (tester) async {
      await pumpHub(tester, FakeRepo(places: [
        place('s', 'Souk', type: PlaceType.market, tags: ['hidden-gems'], rating: 4.1, featured: true),
      ]));
      final art = tester.getRect(find.byType(PlaceArt).last);
      final ratingBox = tester.getRect(find.byKey(const ValueKey('hubCardRating')));
      final gem = tester.getRect(find.text('Hidden gem'));
      final featured = tester.getRect(find.byType(FeaturedBadge));
      final status = tester.getRect(find.text('Open now'));
      for (final r in [ratingBox, gem, featured, status]) {
        expect(art.contains(r.center), isTrue);
      }
      expect(ratingBox.center.dx, lessThan(art.center.dx));
      expect(gem.left, greaterThan(ratingBox.right));
      expect(featured.center.dx, greaterThan(art.center.dx));
      expect(featured.center.dy, lessThan(art.center.dy));
      expect(status.center.dx, greaterThan(art.center.dx));
      expect(status.center.dy, greaterThan(art.center.dy));
    });

    testWidgets('Open now, Closed now (has hours today, not now) and Closed today (no hours today)', (tester) async {
      await pumpHub(tester, FakeRepo(places: luxorPlaces()));
      Finder pill(String card, String text) => find.descendant(of: find.widgetWithText(HubPlaceCard, card), matching: find.text(text));
      expect(pill('Karnak Temple', 'Open now'), findsOneWidget);
      expect(pill('Luxor Museum', 'Closed now'), findsOneWidget);
      expect(pill('Felucca at sunset', 'Closed today'), findsOneWidget);
    });

    testWidgets('the featured restaurant carries the Featured badge, nobody else does', (tester) async {
      await pumpHub(tester, FakeRepo(places: luxorPlaces()));
      expect(find.byType(FeaturedBadge), findsOneWidget);
      expect(find.descendant(of: find.widgetWithText(HubPlaceCard, 'Nile Terrace'), matching: find.byType(FeaturedBadge)), findsOneWidget);
      expect(find.text('Featured'), findsOneWidget);
    });

    testWidgets('order: featured first, then rating (high to low), then name', (tester) async {
      await pumpHub(tester, FakeRepo(places: luxorPlaces()));
      expect(cardOrder(tester), [
        'Nile Terrace', // featured
        'Karnak Temple', // 4.8
        'Luxor Museum', // 4.6
        'Felucca at sunset', // 4.5
        'Luxor Souk', // 4.1
        'Abu Haggag Mosque', // unrated
      ]);
    });

    testWidgets('equal ratings are sorted by name', (tester) async {
      await pumpHub(tester, FakeRepo(places: [place('b', 'Bravo', rating: 4), place('a', 'Alpha', rating: 4), place('c', 'charlie', rating: 4)]));
      expect(cardOrder(tester), ['Alpha', 'Bravo', 'charlie']);
    });

    testWidgets('tapping a card opens the place page', (tester) async {
      await pumpHub(tester, FakeRepo(places: luxorPlaces()));
      await tester.tap(find.text('Karnak Temple'));
      await tester.pumpAndSettle();
      expect(find.text('PLACE PAGE'), findsOneWidget);
      expect(visited, ['/explore/place/karnak']);
    });
  });

  group('actions', () {
    testWidgets('Plan trip opens the create-trip route with the cityId', (tester) async {
      await pumpHub(tester, FakeRepo(places: luxorPlaces()));
      await tester.tap(find.text('Plan trip'));
      await tester.pumpAndSettle();
      expect(find.text('CREATE TRIP'), findsOneWidget);
      expect(visited.single, '/trips/new?cityId=luxor');
    });

    testWidgets('the gold button does the same', (tester) async {
      await pumpHub(tester, FakeRepo(places: luxorPlaces()));
      await tester.tap(find.text('Start a Luxor trip with friends'));
      await tester.pumpAndSettle();
      expect(visited.single, '/trips/new?cityId=luxor');
    });

    testWidgets('the gold button is the last thing in the scroll, below the places', (tester) async {
      await pumpHub(tester, FakeRepo(places: luxorPlaces()));
      final button = tester.getTopLeft(find.text('Start a Luxor trip with friends')).dy;
      final lastCard = cardOrder(tester).length;
      expect(lastCard, 6);
      for (final c in tester.widgetList<HubPlaceCard>(find.byType(HubPlaceCard))) {
        expect(tester.getBottomLeft(find.byWidget(c)).dy, lessThan(button));
      }
      expect(find.byWidgetPredicate((w) => w is AppButton && w.variant == AppButtonVariant.primary), findsOneWidget);
    });

    testWidgets('Snap opens /snap', (tester) async {
      await pumpHub(tester, FakeRepo(places: luxorPlaces()));
      await tester.tap(find.text('Snap'));
      await tester.pumpAndSettle();
      expect(visited.single, '/snap');
    });

    testWidgets('Explore today opens /explore/today for this city', (tester) async {
      await pumpHub(tester, FakeRepo(places: luxorPlaces()));
      await tester.tap(find.text('Explore today'));
      await tester.pumpAndSettle();
      expect(visited.single, '/explore/today?cityId=luxor');
      expect(find.text('Coming soon'), findsNothing);
    });

    testWidgets('the back button returns to where you came from', (tester) async {
      final router = await pumpHub(tester, FakeRepo(places: luxorPlaces()));
      router.go('/explore');
      await tester.pumpAndSettle();
      router.push('/explore/city/luxor');
      await tester.pumpAndSettle();
      await tester.tap(find.byType(BackCircleButton));
      await tester.pumpAndSettle();
      expect(find.text('EXPLORE HOME'), findsOneWidget);
    });

    testWidgets('back with nothing to go back to opens the Explore map', (tester) async {
      await pumpHub(tester, FakeRepo(places: luxorPlaces()));
      await tester.tap(find.byType(BackCircleButton));
      await tester.pumpAndSettle();
      expect(find.text('EXPLORE HOME'), findsOneWidget);
    });
  });

  group('states', () {
    testWidgets('loading', (tester) async {
      final repo = FakeRepo(places: luxorPlaces())..gate = Completer<void>();
      await tester.pumpWidget(
        Provider<PlacesRepository>.value(
          value: repo,
          child: MaterialApp(
            theme: AppTheme.light('en'),
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            home: const CityHubScreen(cityId: 'luxor'),
          ),
        ),
      );
      await tester.pump();
      expect(find.byType(LoadingView), findsOneWidget);
      expect(find.byType(CircleIconButton), findsOneWidget); // the back button is there while loading
      repo.gate!.complete();
      await tester.pumpAndSettle();
      expect(find.byType(LoadingView), findsNothing);
      expect(find.text('LUXOR'), findsOneWidget);
    });

    testWidgets('an error shows Retry, and tapping it loads the hub', (tester) async {
      final repo = FakeRepo(places: luxorPlaces())..failure = StateError('offline');
      await pumpHub(tester, repo);
      expect(find.byType(ErrorView), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
      expect(find.text('LUXOR'), findsNothing);

      repo.failure = null;
      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();
      expect(find.byType(ErrorView), findsNothing);
      expect(find.text('LUXOR'), findsOneWidget);
      expect(repo.loads, 2);
    });

    testWidgets('a city with no places shows the empty state with only the back button', (tester) async {
      await pumpHub(tester, FakeRepo(places: const []));
      expect(find.byType(EmptyState), findsOneWidget);
      expect(find.text('No places here yet. Luxor is coming soon.'), findsOneWidget);
      expect(find.byType(CircleIconButton), findsOneWidget); // back
      expect(find.byType(CircleShortcut), findsNothing);
      expect(find.byType(AppButton), findsNothing);
      expect(find.text('Plan trip'), findsNothing);
      expect(find.byType(ThemeCircle), findsNothing);
      expect(find.byType(HubPlaceCard), findsNothing);
      // ...and it still goes back.
      await tester.tap(find.byType(CircleIconButton));
      await tester.pumpAndSettle();
      expect(find.text('EXPLORE HOME'), findsOneWidget);
    });

    testWidgets('an unknown city with no document is empty too, named after the id', (tester) async {
      await pumpHub(tester, FakeRepo(city: null, places: const []), cityId: 'atlantis');
      expect(find.text('No places here yet. Atlantis is coming soon.'), findsOneWidget);
    });
  });

  group('right to left', () {
    testWidgets('in Arabic the hub builds without overflow and keeps its content', (tester) async {
      await pumpHub(tester, FakeRepo(places: luxorPlaces()), locale: const Locale('ar'));
      expect(tester.takeException(), isNull);
      expect(find.text('الأقصر'), findsOneWidget);
      expect(find.byType(HubPlaceCard), findsNWidgets(6));
      expect(find.text('6 أماكن'), findsOneWidget);
      // The back button sits at the start edge, which is the right side in RTL.
      final back = tester.getCenter(find.byType(BackCircleButton)).dx;
      expect(back, greaterThan(390 / 2));
    });

    testWidgets('in English the back button is on the left', (tester) async {
      await pumpHub(tester, FakeRepo(places: luxorPlaces()));
      expect(tester.getCenter(find.byType(BackCircleButton)).dx, lessThan(390 / 2));
    });
  });

  group('city_themes', () {
    final all = luxorPlaces();

    test('themes map tags and eras to circles', () {
      expect(CityTheme.islamic.matches(place('a', 'A', tags: ['islamic-history'])), isTrue);
      expect(CityTheme.islamic.matches(place('a', 'A', eras: ['islamic'])), isTrue);
      expect(CityTheme.islamic.matches(place('a', 'A', tags: ['fatimid'])), isTrue);
      expect(CityTheme.coptic.matches(place('a', 'A', tags: ['coptic-history'])), isTrue);
      expect(CityTheme.coptic.matches(place('a', 'A', eras: ['coptic'])), isTrue);
      expect(CityTheme.pharaonic.matches(place('a', 'A', tags: ['ancient-history'])), isTrue);
      expect(CityTheme.pharaonic.matches(place('a', 'A', tags: ['pharaonic'])), isTrue);
      expect(CityTheme.pharaonic.matches(place('a', 'A', eras: ['pharaonic'])), isTrue);
      expect(CityTheme.nile.matches(place('a', 'A', tags: ['nile'])), isTrue);
      expect(CityTheme.hiddenGems.matches(place('a', 'A', tags: ['hidden-gems'])), isTrue);
      expect(CityTheme.food.matches(place('a', 'A', tags: ['street-food'])), isTrue);
    });

    test('matching ignores case and spaces, and unrelated tags match nothing', () {
      expect(CityTheme.nile.matches(place('a', 'A', tags: [' NILE '])), isTrue);
      for (final t in CityTheme.values) {
        expect(t.matches(place('a', 'A', tags: ['free', 'indoor', 'lunch'], eras: ['modern'])), isFalse, reason: t.name);
      }
    });

    test('themesFor: none, one, ties in enum order, max four', () {
      expect(themesFor(const []), isEmpty);
      expect(themesFor(all), [CityTheme.islamic, CityTheme.pharaonic, CityTheme.nile]);
      final five = [
        place('a', 'A', tags: ['islamic']),
        place('b', 'B', tags: ['coptic']),
        place('c', 'C', tags: ['pharaonic']),
        place('d', 'D', tags: ['nile']),
        place('e', 'E', tags: ['hidden-gems', 'street-food']),
      ];
      expect(themesFor(five), [CityTheme.islamic, CityTheme.coptic, CityTheme.pharaonic, CityTheme.nile]);
      expect(themesFor([place('a', 'A', tags: ['nile'])]), [CityTheme.nile]);
      expect(maxCityThemes, 4);
    });

    test('themesFor keeps the same order whatever the counts', () {
      final r = themesFor([
        place('a', 'A', tags: ['nile']),
        place('a2', 'A2', tags: ['nile']),
        place('b', 'B', tags: ['coptic']),
      ]);
      expect(r, [CityTheme.coptic, CityTheme.nile]);
    });

    test('orderForHub does not change the list it is given', () {
      final input = luxorPlaces();
      final copy = [...input];
      orderForHub(input);
      expect([for (final p in input) p.id], [for (final p in copy) p.id]);
    });

    test('openStatus', () {
      final open = place('a', 'A', hours: daily(9 * 60, 17 * 60));
      expect(openStatus(open, monday), OpenStatus.openNow);
      expect(openStatus(open, DateTime(2026, 1, 5, 20)), OpenStatus.closedNow);
      expect(openStatus(open, DateTime(2026, 1, 5, 8, 59)), OpenStatus.closedNow);
      expect(openStatus(open, DateTime(2026, 1, 5, 17)), OpenStatus.closedNow); // closes at 17:00 sharp
      expect(openStatus(place('b', 'B', hours: const OpeningHours({})), monday), OpenStatus.closedToday);
      final tuesdayOnly = place('c', 'C', hours: const OpeningHours({'tue': [OpenWindow(540, 1020)]}));
      expect(openStatus(tuesdayOnly, monday), OpenStatus.closedToday);
      expect(openStatus(tuesdayOnly, DateTime(2026, 1, 6, 12)), OpenStatus.openNow);
    });

    test('isHiddenGem', () {
      expect(isHiddenGem(place('a', 'A', tags: ['hidden-gems'])), isTrue);
      expect(isHiddenGem(place('a', 'A', tags: ['Hidden-Gems '])), isTrue);
      expect(isHiddenGem(place('a', 'A', tags: ['nile'])), isFalse);
    });

    test('themesFor never returns Hidden gems or Food; chipThemesFor returns only those', () {
      final gemsAndFood = [place('a', 'A', tags: ['hidden-gems']), place('b', 'B', tags: ['street-food']), place('c', 'C', tags: ['street-food'])];
      expect(themesFor(gemsAndFood), isEmpty);
      expect(chipThemesFor(gemsAndFood), [CityTheme.hiddenGems, CityTheme.food]);
      expect(chipThemesFor([place('a', 'A', tags: ['nile'])]), isEmpty);
      expect(chipThemesFor(all), [CityTheme.hiddenGems, CityTheme.food]);
    });

    test('filterForHub: circle and chip must both match', () {
      List<String> ids(List<Place> ps) => [for (final p in ps) p.id];
      expect(ids(filterForHub(all)), ids(all));
      expect(ids(filterForHub(all, chip: CityTheme.food)), ['souk', 'terrace']);
      expect(ids(filterForHub(all, chip: CityTheme.hiddenGems)), ['souk']);
      expect(ids(filterForHub(all, circle: CityTheme.nile)), ['felucca']);
      expect(ids(filterForHub(all, circle: CityTheme.nile, chip: CityTheme.food)), isEmpty);
    });

    test('primaryTheme: one theme per place, first match wins', () {
      // Coptic first; an Islamic era alone only counts on a mosque, monument, market or museum.
      expect(primaryTheme(place('a', 'A', type: PlaceType.church, tags: ['coptic-history'], eras: ['coptic'])), CityTheme.coptic);
      expect(primaryTheme(place('a', 'A', type: PlaceType.other, tags: ['old-cairo', 'jewish-heritage'], eras: ['fatimid'])), isNull);
      expect(primaryTheme(place('a', 'A', type: PlaceType.mosque, eras: ['fatimid'])), CityTheme.islamic);
      // Only the main era: Luxor Temple is pharaonic.
      expect(primaryTheme(place('a', 'A', type: PlaceType.temple, eras: ['pharaonic', 'roman', 'islamic'])), CityTheme.pharaonic);
      // Pharaonic before Nile: the Mummification Museum on the corniche.
      expect(primaryTheme(place('a', 'A', type: PlaceType.museum, tags: ['pharaonic', 'corniche'])), CityTheme.pharaonic);
      expect(primaryTheme(place('a', 'A', type: PlaceType.viewpoint, tags: ['nile'])), CityTheme.nile);
      expect(primaryTheme(place('a', 'A', tags: ['street-food'])), isNull);
      expect(CityTheme.islamic.matches(place('a', 'A', type: PlaceType.temple, eras: ['pharaonic', 'islamic'])), isFalse);
    });

    test('artForTheme: pharaonic is a temple in Luxor and Qena, pyramids elsewhere', () {
      expect(artForTheme(CityTheme.islamic, 'cairo'), PosterArtKind.minaret);
      expect(artForTheme(CityTheme.coptic, 'cairo'), PosterArtKind.coptic);
      expect(artForTheme(CityTheme.nile, 'aswan'), PosterArtKind.nile);
      expect(artForTheme(CityTheme.pharaonic, 'luxor'), PosterArtKind.temple);
      expect(artForTheme(CityTheme.pharaonic, 'qena'), PosterArtKind.temple);
      expect(artForTheme(CityTheme.pharaonic, 'giza'), PosterArtKind.pyramids);
      expect(artForTheme(CityTheme.pharaonic, 'cairo'), PosterArtKind.pyramids);
    });
  });
}
