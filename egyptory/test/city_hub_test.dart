import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:egyptory/core/firestore/db.dart';
import 'package:egyptory/core/models/models.dart';
import 'package:egyptory/core/theme/app_theme.dart';
import 'package:egyptory/core/widgets/widgets.dart';
import 'package:egyptory/features/explore/data/city_themes.dart';
import 'package:egyptory/features/explore/data/places_repository.dart';
import 'package:egyptory/features/explore/screens/city_hub_screen.dart';
import 'package:egyptory/features/explore/widgets/hub_place_card.dart';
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
      expect(find.byType(PosterBackdrop), findsOneWidget);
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
    testWidgets('only the themes that have a place are shown, the most places first, at most four', (tester) async {
      await pumpHub(tester, FakeRepo(places: luxorPlaces()));
      final labels = [for (final c in tester.widgetList<ThemeCircle>(find.byType(ThemeCircle))) c.label];
      // Food 2, then one each in enum order: Islamic, Pharaonic, Nile (Hidden gems is the fifth: cut).
      expect(labels, ['Food', 'Islamic', 'Pharaonic', 'Nile']);
      expect(find.text('Coptic'), findsNothing);
      expect(find.text('Hidden gems'), findsNothing);
    });

    testWidgets('a city with one kind of place shows one circle', (tester) async {
      await pumpHub(tester, FakeRepo(places: [place('a', 'A', tags: ['ancient-history']), place('b', 'B', eras: ['pharaonic'])]));
      expect(find.byType(ThemeCircle), findsOneWidget);
      expect(find.text('Pharaonic'), findsOneWidget);
    });

    testWidgets('a city whose places match no theme shows no theme row', (tester) async {
      await pumpHub(tester, FakeRepo(places: [place('a', 'A', tags: ['free'])]));
      expect(find.byType(ThemeCircle), findsNothing);
      expect(find.byType(HubPlaceCard), findsOneWidget);
    });

    testWidgets('tapping a theme filters the list, tapping it again clears it', (tester) async {
      await pumpHub(tester, FakeRepo(places: luxorPlaces()));
      expect(find.byType(HubPlaceCard), findsNWidgets(6));

      await tester.tap(find.text('Food'));
      await tester.pumpAndSettle();
      expect(cardOrder(tester), ['Nile Terrace', 'Luxor Souk']);
      expect(tester.widget<ThemeCircle>(find.widgetWithText(ThemeCircle, 'Food')).selected, isTrue);
      expect(tester.widget<ThemeCircle>(find.widgetWithText(ThemeCircle, 'Nile')).selected, isFalse);

      await tester.tap(find.text('Food'));
      await tester.pumpAndSettle();
      expect(find.byType(HubPlaceCard), findsNWidgets(6));
      expect(tester.widgetList<ThemeCircle>(find.byType(ThemeCircle)).any((c) => c.selected), isFalse);
    });

    testWidgets('choosing another theme replaces the filter', (tester) async {
      await pumpHub(tester, FakeRepo(places: luxorPlaces()));
      await tester.tap(find.text('Food'));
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
      final other = tester.widget<Text>(find.descendant(of: find.widgetWithText(ThemeCircle, 'Food'), matching: find.text('Food')));
      expect(other.style!.fontWeight, FontWeight.w600);
    });
  });

  group('place cards', () {
    testWidgets('names, type chip, visit time', (tester) async {
      await pumpHub(tester, FakeRepo(places: luxorPlaces()));
      expect(find.text('Karnak Temple'), findsOneWidget);
      expect(find.text('Temple'), findsOneWidget);
      expect(find.text('~150 min'), findsOneWidget);
      expect(find.text('Market'), findsOneWidget);
      expect(find.text('Restaurant'), findsOneWidget);
    });

    testWidgets('the Arabic name is drawn small under the English one', (tester) async {
      await pumpHub(tester, FakeRepo(places: [place('a', 'Karnak Temple', nameAr: 'معبد الكرنك', tags: ['free'])]));
      expect(find.text('معبد الكرنك'), findsOneWidget);
    });

    testWidgets('the Hidden gem chip is only on places with the hidden-gems tag', (tester) async {
      await pumpHub(tester, FakeRepo(places: luxorPlaces()));
      expect(find.text('Hidden gem'), findsOneWidget);
      expect(find.descendant(of: find.widgetWithText(HubPlaceCard, 'Luxor Souk'), matching: find.text('Hidden gem')), findsOneWidget);
      expect(find.descendant(of: find.widgetWithText(HubPlaceCard, 'Karnak Temple'), matching: find.text('Hidden gem')), findsNothing);
    });

    testWidgets('stars are shown only when the rating is above 0', (tester) async {
      await pumpHub(tester, FakeRepo(places: luxorPlaces()));
      // Four of the six places are rated.
      expect(find.byType(RatingStars), findsNWidgets(4));
      expect(find.descendant(of: find.widgetWithText(HubPlaceCard, 'Nile Terrace'), matching: find.byType(RatingStars)), findsNothing);
      expect(find.descendant(of: find.widgetWithText(HubPlaceCard, 'Abu Haggag Mosque'), matching: find.byType(RatingStars)), findsNothing);
      final karnak = tester.widget<RatingStars>(find.descendant(of: find.widgetWithText(HubPlaceCard, 'Karnak Temple'), matching: find.byType(RatingStars)));
      expect(karnak.rating, 4.8);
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

    testWidgets('Explore today says "Coming soon" while it is not built, and goes nowhere', (tester) async {
      expect(exploreTodayReady, isFalse);
      await pumpHub(tester, FakeRepo(places: luxorPlaces()));
      await tester.tap(find.text('Explore today'));
      await tester.pump();
      expect(find.text('Coming soon'), findsOneWidget);
      expect(find.byType(SnackBar), findsOneWidget);
      expect(visited, isEmpty);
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
      expect(themesFor(all), [CityTheme.food, CityTheme.islamic, CityTheme.pharaonic, CityTheme.nile]);
      expect(themesFor([place('a', 'A', tags: ['nile'])]), [CityTheme.nile]);
      expect(maxCityThemes, 4);
    });

    test('themesFor puts the theme with more places first', () {
      final r = themesFor([
        place('a', 'A', tags: ['nile']),
        place('b', 'B', tags: ['coptic']),
        place('c', 'C', tags: ['coptic-history']),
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

    test('every place type has an icon', () {
      for (final t in PlaceType.values) {
        expect(iconForPlaceType(t), isA<IconData>());
      }
    });
  });
}
