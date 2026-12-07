import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:egyptory/core/firestore/db.dart';
import 'package:egyptory/core/models/models.dart';
import 'package:egyptory/core/theme/app_colors.dart';
import 'package:egyptory/core/widgets/widgets.dart';
import 'package:egyptory/features/explore/data/places_repository.dart';
import 'package:egyptory/features/explore/widgets/place_photo.dart';
import 'package:egyptory/features/place/screens/place_screen.dart';
import 'package:egyptory/features/reviews/data/review_repository.dart';
import 'package:egyptory/l10n/app_localizations.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

/// 2026-01-05 is a Monday; 12:00.
final monday = DateTime(2026, 1, 5, 12);

final karnak = Place(
  id: 'luxor-karnak',
  cityId: 'luxor',
  nameEn: 'Karnak Temple',
  nameAr: 'معبد الكرنك',
  location: const GeoPoint(25.7, 32.6),
  type: PlaceType.temple,
  avgVisitMin: 150,
  ratingAvg: 4.8,
  descriptionEn: 'The largest temple complex of ancient Egypt.',
  hours: OpeningHours({for (final d in OpeningHours.days) d: const [OpenWindow(6 * 60, 17 * 60 + 30)]}),
);

const hall = SubElement(id: 'hall', placeId: 'luxor-karnak', nameEn: 'Great Hypostyle Hall', nameAr: 'بهو الأعمدة');
const obelisk = SubElement(id: 'obelisk', placeId: 'luxor-karnak', nameEn: 'Obelisk of Hatshepsut', nameAr: 'مسلة حتشبسوت');

class FakeRepo extends PlacesRepository {
  FakeRepo(this.place, {this.subs = const []}) : super(Db(FakeFirebaseFirestore()));

  final Place? place;
  final List<SubElement> subs;

  @override
  Stream<Place?> watchPlace(String placeId) => Stream.value(place);

  @override
  Future<List<SubElement>> getSubElements(String placeId) async => subs;
}

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  final visited = <String>[];

  Future<void> pumpPage(WidgetTester tester, FakeRepo repo) async {
    tester.view.physicalSize = const Size(390, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    visited.clear();
    final router = GoRouter(
      initialLocation: '/explore/place/luxor-karnak',
      routes: [
        GoRoute(
          path: '/explore',
          builder: (_, _) => const Scaffold(body: Text('EXPLORE HOME')),
          routes: [
            GoRoute(path: 'place/:placeId', builder: (_, s) => PlaceScreen(placeId: s.pathParameters['placeId']!, now: () => monday)),
          ],
        ),
        for (final path in ['/trips/new', '/snap'])
          GoRoute(path: path, builder: (_, s) {
            visited.add(s.uri.toString());
            return const Scaffold(body: Text('PROBE'));
          }),
      ],
    );
    final db = Db(FakeFirebaseFirestore());
    await tester.pumpWidget(MultiProvider(
      providers: [
        Provider<PlacesRepository>.value(value: repo),
        Provider<ReviewRepository>.value(value: ReviewRepository(db)),
      ],
      child: MaterialApp.router(
        routerConfig: router,
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
      ),
    ));
    await tester.pumpAndSettle();
  }

  testWidgets('the real photo header with the title, and the details sheet', (tester) async {
    await pumpPage(tester, FakeRepo(karnak, subs: [hall, obelisk]));
    final photo = find.byType(PlacePhoto);
    expect(tester.widget<PlacePhoto>(photo).card, isFalse);
    expect(tester.getSize(photo).height, placeHeaderHeight);
    expect(find.text('KARNAK TEMPLE'), findsOneWidget);
    expect(find.text('معبد الكرنك'), findsOneWidget);
    expect(find.byKey(const ValueKey('placeBack')), findsOneWidget);

    final rating = tester.widget<Pill>(find.byKey(const ValueKey('placeRating')));
    expect(rating.label, '4.8');
    expect(rating.background, AppColors.skyTint);
    expect(find.text('Temple'), findsOneWidget);
    expect(find.text('~150 min'), findsOneWidget);
    expect(tester.widget<Pill>(find.byKey(const ValueKey('placeStatus'))).label, 'Open now');

    expect(find.text('About'), findsOneWidget);
    expect(find.text('The largest temple complex of ancient Egypt.'), findsOneWidget);
    expect(find.text('Reviews'), findsOneWidget);
  });

  testWidgets('sub-elements are never listed, they only show the Snap & Listen button', (tester) async {
    await pumpPage(tester, FakeRepo(karnak, subs: [hall, obelisk]));
    expect(find.text('Inside this place'), findsNothing);
    expect(find.text('Great Hypostyle Hall'), findsNothing);
    expect(find.text('Obelisk of Hatshepsut'), findsNothing);
    expect(find.byKey(const ValueKey('placeSnap')), findsOneWidget);
    expect(find.byKey(const ValueKey('placeAddToPlan')), findsOneWidget);
  });

  testWidgets('a place with no sub-elements has no Snap & Listen button', (tester) async {
    await pumpPage(tester, FakeRepo(karnak));
    expect(find.byKey(const ValueKey('placeSnap')), findsNothing);
    expect(find.byKey(const ValueKey('placeAddToPlan')), findsOneWidget);
  });

  testWidgets('the title sits on the navy fade, above the sheet', (tester) async {
    await pumpPage(tester, FakeRepo(karnak));
    final title = tester.getRect(find.text('KARNAK TEMPLE'));
    expect(title.bottom, lessThan(placeHeaderHeight - 28));
    expect(title.top, greaterThan(placeHeaderHeight / 2), reason: 'the title stays on the faded lower half of the photo');
  });

  testWidgets('no description, no rating: those are hidden', (tester) async {
    const bare = Place(id: 'luxor-karnak', cityId: 'luxor', nameEn: 'Karnak Temple', nameAr: 'معبد الكرنك', location: GeoPoint(0, 0));
    await pumpPage(tester, FakeRepo(bare));
    expect(find.text('About'), findsNothing);
    expect(find.byKey(const ValueKey('placeRating')), findsNothing);
    expect(tester.widget<Pill>(find.byKey(const ValueKey('placeStatus'))).label, 'Closed today');
  });

  testWidgets('Snap & Listen opens /snap for this place, Add to plan opens a trip in its city', (tester) async {
    await pumpPage(tester, FakeRepo(karnak, subs: [hall]));
    await tester.tap(find.byKey(const ValueKey('placeSnap')));
    await tester.pumpAndSettle();
    expect(visited, ['/snap?placeId=luxor-karnak']);
    tester.state<NavigatorState>(find.byType(Navigator).first).pop();
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const ValueKey('placeAddToPlan')));
    await tester.tap(find.byKey(const ValueKey('placeAddToPlan')));
    await tester.pumpAndSettle();
    expect(visited, ['/snap?placeId=luxor-karnak', '/trips/new?cityId=luxor']);
  });

  testWidgets('a place that does not exist: a message and the back button', (tester) async {
    await pumpPage(tester, FakeRepo(null));
    expect(find.text('This place could not be found.'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('placeBack')));
    await tester.pumpAndSettle();
    expect(find.text('EXPLORE HOME'), findsOneWidget);
  });
}
