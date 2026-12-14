import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:egyptory/app.dart';
import 'package:egyptory/core/firestore/db.dart';
import 'package:egyptory/core/models/models.dart';
import 'package:egyptory/core/services/local_cache.dart';
import 'package:egyptory/core/services/location_service.dart';
import 'package:egyptory/core/state/session_state.dart';
import 'package:egyptory/core/theme/app_spacing.dart';
import 'package:egyptory/core/widgets/widgets.dart';
import 'package:egyptory/features/explore/data/places_repository.dart';
import 'package:egyptory/features/notifications/notification_service.dart';
import 'package:egyptory/features/passport/data/check_in_service.dart';
import 'package:egyptory/features/passport/screens/passport_screen.dart';
import 'package:egyptory/features/passport/widgets/check_in_button.dart';
import 'package:egyptory/features/place/data/review_summary_service.dart';
import 'package:egyptory/features/profile/data/profile_repository.dart';
import 'package:egyptory/features/reviews/data/review_repository.dart';
import 'package:egyptory/features/reviews/screens/trip_feedback_screen.dart';
import 'package:egyptory/features/reviews/widgets/place_reviews_tab.dart';
import 'package:egyptory/features/reviews/widgets/place_tips_tab.dart';
import 'package:egyptory/features/safety/data/safety_repository.dart';
import 'package:egyptory/features/trips/data/trip_repository.dart';
import 'package:egyptory/l10n/app_localizations.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';

class Summary extends ReviewSummaryService {
  final requests = <Completer<String?>>[];
  final subsets = <List<Review>>[];
  @override
  Future<String?> summarize({
    required String placeId,
    required String nationality,
    required String lang,
    required List<Review> reviews,
  }) {
    subsets.add(reviews);
    final request = Completer<String?>();
    requests.add(request);
    return request.future;
  }
}

class RetryingReviews extends ReviewRepository {
  RetryingReviews(this.db) : super(db);
  final Db db;
  bool failPlace = true;
  int writes = 0;
  @override
  Future<void> submitFeedback({
    required String tripId,
    required ReviewTargetType type,
    required String targetId,
    required int rating,
    String text = '',
    String? stopId,
  }) async {
    if (type == ReviewTargetType.place && failPlace) {
      throw StateError('Connection lost');
    }
    final id = type.name + targetId;
    if (!(await db.reviews.doc(id).get()).exists) {
      writes++;
      await db.reviews
          .doc(id)
          .set(
            Review(
              id: id,
              tripId: tripId,
              targetType: type,
              targetId: targetId,
              authorId: 'a',
              authorName: 'Alice',
              rating: rating,
              text: text,
            ),
          );
    }
  }
}

class TestLocation extends LocationService {
  LatLng? value;
  @override
  Future<LatLng?> current() async => value;
}

class TestCheckIns implements CheckInService {
  int calls = 0;
  @override
  Future<bool> hasVerifiedVisit(String uid, {String? placeId, String? cityId}) async => false;
  @override
  Stream<Set<String>> watchVisitedPlaceIds(String uid) => Stream.value({});
  @override
  Stream<Set<String>> watchUnlockedCityIds(String uid) => Stream.value({});
  @override
  Future<CheckIn> checkIn({
    required String uid,
    required Place place,
    required LatLng position,
    String? tripId,
    bool simulated = false,
    double radiusMeters = 250,
  }) async {
    calls++;
    return CheckIn(
      id: 'visit',
      uid: uid,
      placeId: place.id,
      cityId: place.cityId,
      location: GeoPoint(position.latitude, position.longitude),
      verified: true,
      simulated: simulated,
    );
  }
}

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);
  late Db db;
  late SessionState session;
  late Summary summary;
  setUp(() async {
    db = Db(FakeFirebaseFirestore());
    summary = Summary();
    await db.user('a').set(const AppUser(uid: 'a', displayName: 'Alice', nationality: 'FR'));
    session = SessionState(
      auth: MockFirebaseAuth(signedIn: true, mockUser: MockUser(uid: 'a')),
      db: db,
    );
  });
  tearDown(() => session.dispose());
  Future<void> pump(WidgetTester tester, Widget child, {ReviewRepository? repository}) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          Provider.value(value: db),
          ChangeNotifierProvider.value(value: session),
          Provider<LocalCache>.value(value: MemoryLocalCache()),
          Provider.value(value: PlacesRepository(db)),
          Provider.value(value: repository ?? ReviewRepository(db)),
          Provider.value(value: SafetyRepository(db)),
          Provider.value(value: ProfileRepository(db)),
          Provider.value(value: TripRepository(db)),
          Provider<CheckInService>.value(value: TestCheckIns()),
          Provider<ReviewSummaryService>.value(value: summary),
        ],
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: Scaffold(body: child),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('nationality filters supply only shown rows and discard stale summaries', (tester) async {
    for (final code in ['FR', 'EG']) {
      await db.reviews
          .doc(code)
          .set(
            Review(
              id: code,
              targetType: ReviewTargetType.place,
              targetId: 'p',
              authorId: code,
              authorName: code,
              authorNationality: code,
              rating: 4,
              text: 'Review $code',
            ),
          );
    }
    await pump(tester, const PlaceReviewsTab(placeId: 'p'));
    final chipOrder = tester.widgetList<TagChip>(find.byType(TagChip)).map((chip) => chip.label).toList();
    await tester.tap(find.text('France').first);
    await tester.pumpAndSettle();
    expect(summary.subsets.single.map((r) => r.authorNationality), ['FR']);
    await tester.tap(find.text('Egypt').first);
    await tester.pumpAndSettle();
    expect(tester.widgetList<TagChip>(find.byType(TagChip)).map((chip) => chip.label).toList(), chipOrder);
    summary.requests.first.complete('Stale France');
    summary.requests.last.complete('Egypt summary');
    await tester.pumpAndSettle();
    expect(find.text('Stale France'), findsNothing);
    expect(find.text('Egypt summary'), findsOneWidget);
  });
  Future<void> frenchReview() => db.reviews
      .doc('FR')
      .set(
        const Review(
          id: 'FR',
          targetType: ReviewTargetType.place,
          targetId: 'p',
          authorId: 'FR',
          authorName: 'FR',
          authorNationality: 'FR',
          rating: 4,
          text: 'Review FR',
        ),
      );

  testWidgets('a slow summary shows a placeholder in the same box, then the text replaces it', (tester) async {
    await frenchReview();
    await pump(tester, const PlaceReviewsTab(placeId: 'p'));
    await tester.tap(find.text('France').first);
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byKey(const ValueKey('summary-loading')), findsNothing, reason: 'not before it is really slow');
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byKey(const ValueKey('summary-loading')), findsOneWidget);
    expect(find.text('What these travelers say'), findsOneWidget);
    summary.requests.single.complete('Go early. Bring water.');
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('summary-loading')), findsNothing);
    expect(find.text('Go early. Bring water.'), findsOneWidget);
    expect(find.text('What these travelers say'), findsOneWidget);
  });

  testWidgets('a quick answer never flashes the placeholder', (tester) async {
    await frenchReview();
    await pump(tester, const PlaceReviewsTab(placeId: 'p'));
    await tester.tap(find.text('France').first);
    await tester.pump();
    summary.requests.single.complete('From the cache.');
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byKey(const ValueKey('summary-loading')), findsNothing);
    await tester.pumpAndSettle();
    expect(find.text('From the cache.'), findsOneWidget);
  });

  testWidgets('no summary (too few reviews): no placeholder left behind and no gap', (tester) async {
    await frenchReview();
    await pump(tester, const PlaceReviewsTab(placeId: 'p'));
    await tester.tap(find.text('France').first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byKey(const ValueKey('summary-loading')), findsOneWidget);
    summary.requests.single.complete(null);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('summary-loading')), findsNothing);
    expect(find.byType(AiCallout), findsNothing);
  });

  testWidgets('passport merges a legacy proof with repeated history and counts one city', (tester) async {
    await db.cities
        .doc('luxor')
        .set(const City(id: 'luxor', nameEn: 'Luxor', nameAr: 'الأقصر', center: GeoPoint(25, 32)));
    await db.checkIns
        .doc('a_p')
        .set(
          const CheckIn(id: 'a_p', uid: 'a', placeId: 'p', cityId: 'luxor', location: GeoPoint(25, 32), verified: true),
        );
    for (final id in ['one', 'two']) {
      await db
          .visits('a')
          .doc(id)
          .set(
            CheckIn(
              id: id,
              uid: 'a',
              placeId: 'p',
              cityId: 'luxor',
              location: const GeoPoint(25, 32),
              verified: true,
              createdAt: DateTime(2026, 1, 1),
            ),
          );
    }
    await pump(tester, const PassportScreen());
    expect(find.text('1 of 27'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
  testWidgets('feedback guards planning and a completed trip excludes self', (tester) async {
    await db
        .trip('t')
        .set(
          Trip(
            id: 't',
            cityId: 'luxor',
            title: 'Luxor',
            startDate: DateTime(2026),
            organizerId: 'a',
            memberIds: const ['a', 'b'],
          ),
        );
    await pump(tester, const TripFeedbackScreen(tripId: 't'));
    expect(find.text('Feedback opens for members after the trip is completed.'), findsOneWidget);
    await db.trip('t').update({'status': 'completed'});
    await tester.pumpAndSettle();
    expect(find.text('The city overall'), findsOneWidget);
    expect(find.text('Post feedback'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
  testWidgets('tips filter hidden rows and distinguish local tips', (tester) async {
    for (final local in [true, false]) {
      await db.tips
          .doc('$local')
          .set(
            Tip(
              id: '$local',
              placeId: 'p',
              cityId: 'luxor',
              authorId: 'a',
              authorName: 'Alice',
              text: 'Tip $local',
              isLocal: local,
            ),
          );
    }
    await db.tips
        .doc('hidden')
        .set(
          const Tip(
            id: 'hidden',
            placeId: 'p',
            cityId: 'luxor',
            authorId: 'a',
            authorName: 'Alice',
            text: 'Hidden',
            hidden: true,
          ),
        );
    await pump(tester, const PlaceTipsTab(placeId: 'p'));
    expect(find.text('Tip true'), findsOneWidget);
    expect(find.text('Tip false'), findsOneWidget);
    expect(find.text('Hidden'), findsNothing);
    expect(tester.takeException(), isNull);
  });
  testWidgets('visible place reviews and local tips can be reported', (tester) async {
    await db.reviews
        .doc('review-public')
        .set(
          const Review(
            id: 'review-public',
            targetType: ReviewTargetType.place,
            targetId: 'p',
            authorId: 'traveler-b',
            authorName: 'Bob',
            rating: 4,
            text: 'A helpful review.',
          ),
        );
    await pump(tester, const PlaceReviewsTab(placeId: 'p'));
    await tester.tap(find.byTooltip('Report'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Spam or unrelated'));
    await tester.pumpAndSettle();
    expect((await db.reports.doc('a_review-public').get()).data()!.targetType, ReportTargetType.review);

    await db.tips
        .doc('tip-public')
        .set(
          const Tip(
            id: 'tip-public',
            placeId: 'p',
            cityId: 'luxor',
            authorId: 'traveler-b',
            authorName: 'Bob',
            text: 'A helpful tip.',
            isLocal: true,
          ),
        );
    await pump(tester, const PlaceTipsTab(placeId: 'p'));
    await tester.tap(find.byTooltip('Report'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Inappropriate'));
    await tester.pumpAndSettle();
    expect((await db.reports.doc('a_tip-public').get()).data()!.targetType, ReportTargetType.tip);

    await pump(tester, const PlaceReviewsTab(placeId: 'p'));
    final tipCard = find.ancestor(of: find.text('A helpful tip.'), matching: find.byType(AppCard));
    final writeButton = find.widgetWithText(AppButton, 'Write a review');
    expect(tester.getTopLeft(writeButton).dy - tester.getBottomLeft(tipCard).dy, AppSpacing.md);
  });
  testWidgets('feedback retries only pending rows after a partial submission', (tester) async {
    final repository = RetryingReviews(db);
    await db
        .trip('t')
        .set(
          Trip(
            id: 't',
            cityId: 'luxor',
            title: 'Luxor',
            startDate: DateTime(2026),
            organizerId: 'a',
            memberIds: const ['a'],
            status: TripStatus.completed,
          ),
        );
    await db
        .stops('t')
        .doc('stop')
        .set(const Stop(id: 'stop', dayIndex: 0, order: 0, placeId: 'p', placeName: 'Karnak'));
    await pump(tester, const TripFeedbackScreen(tripId: 't'), repository: repository);
    final stars = find.byType(RatingStars);
    await tester.tap(find.descendant(of: stars.at(0), matching: find.byType(GestureDetector)).last);
    await tester.tap(find.descendant(of: stars.at(1), matching: find.byType(GestureDetector)).last);
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Comment (optional)'),
      'The Hypostyle Hall was a highlight.',
    );
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    final post = find.text('Post feedback');
    await tester.ensureVisible(post);
    await tester.tap(post);
    await tester.pumpAndSettle();
    expect(repository.writes, 1);
    expect(find.text('Could not save. Try again.'), findsOneWidget);
    repository.failPlace = false;
    await tester.ensureVisible(post);
    await tester.tap(post);
    await tester.pumpAndSettle();
    expect(repository.writes, 2);
    expect((await db.reviews.get()).size, 2);
    expect((await db.reviews.doc('placep').get()).data()!.text, 'The Hypostyle Hall was a highlight.');
    expect(find.text('Posted'), findsOneWidget);
  });

  testWidgets('a completed trip member can post only a stop review and see it on the place page', (tester) async {
    final repository = RetryingReviews(db)..failPlace = false;
    await db
        .trip('t')
        .set(
          Trip(
            id: 't',
            cityId: 'luxor',
            title: 'Luxor',
            startDate: DateTime(2026),
            organizerId: 'a',
            memberIds: const ['a'],
            status: TripStatus.completed,
          ),
        );
    await db
        .stops('t')
        .doc('stop')
        .set(const Stop(id: 'stop', dayIndex: 0, order: 0, placeId: 'p', placeName: 'Karnak'));
    await pump(tester, const TripFeedbackScreen(tripId: 't'), repository: repository);
    final stopStars = find.descendant(of: find.byType(ListTile), matching: find.byType(RatingStars));
    await tester.tap(find.descendant(of: stopStars, matching: find.byType(GestureDetector)).last);
    await tester.pumpAndSettle();
    final comment = find.widgetWithText(TextFormField, 'Comment (optional)');
    await tester.enterText(comment, '  Go early for a quiet visit.  ');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    final post = find.text('Post feedback');
    await tester.ensureVisible(post);
    await tester.tap(post);
    await tester.pumpAndSettle();

    final review = (await db.reviews.get()).docs.single.data();
    expect(review.targetType, ReviewTargetType.place);
    expect(review.text, 'Go early for a quiet visit.');
    expect(find.text(review.text), findsOneWidget);
    expect(comment, findsNothing);
    expect((await db.checkIns.get()).docs, isEmpty);

    await pump(tester, const PlaceReviewsTab(placeId: 'p'));
    expect(find.text(review.text), findsOneWidget);
  });

  for (final alreadyRated in [false, true]) {
    testWidgets('place page accepts completed-trip proof, already rated: $alreadyRated', (tester) async {
      final repository = RetryingReviews(db)..failPlace = false;
      await db
          .place('p')
          .set(const Place(id: 'p', cityId: 'luxor', nameEn: 'Karnak', nameAr: '', location: GeoPoint(25, 32)));
      await db
          .trip('t')
          .set(
            Trip(
              id: 't',
              cityId: 'luxor',
              title: 'Luxor',
              startDate: DateTime(2026),
              organizerId: 'a',
              memberIds: const ['a'],
            ),
          );
      await db
          .stops('t')
          .doc('stop')
          .set(const Stop(id: 'stop', dayIndex: 0, order: 0, placeId: 'p', placeName: 'Karnak'));
      if (alreadyRated) {
        await db.reviews
            .doc('placep')
            .set(
              const Review(
                id: 'placep',
                tripId: 't',
                targetType: ReviewTargetType.place,
                targetId: 'p',
                authorId: 'a',
                authorName: 'Alice',
                rating: 3,
                text: '',
              ),
            );
      }

      await pump(tester, const PlaceReviewsTab(placeId: 'p'), repository: repository);
      await tester.tap(find.text('Write a review'));
      await tester.pumpAndSettle();
      expect(find.byType(TextField), findsNothing);
      expect(find.textContaining('complete a trip that includes this place'), findsOneWidget);

      await db.trip('t').update({'status': 'completed'});
      await tester.tap(find.text('Write a review'));
      await tester.pumpAndSettle();
      if (!alreadyRated) {
        final stars = find.descendant(of: find.byType(BottomSheet), matching: find.byType(RatingStars));
        await tester.tap(find.descendant(of: stars, matching: find.byType(GestureDetector)).last);
      }
      await tester.enterText(find.byType(TextField), 'The columns were the highlight.');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Post'));
      await tester.pumpAndSettle();

      final review = (await db.reviews.get()).docs.single.data();
      expect(review.tripId, 't');
      expect(review.rating, alreadyRated ? 3 : 5);
      expect(review.text, 'The columns were the highlight.');
      expect(repository.writes, alreadyRated ? 0 : 1);
      expect(find.text(review.text), findsOneWidget);
    });
  }

  testWidgets('developer route index opens a shell destination without duplicating navigators', (tester) async {
    await tester.pumpWidget(
      EgyptoryApp(
        auth: MockFirebaseAuth(signedIn: true, mockUser: MockUser(uid: 'a')),
        firestore: db.raw,
        cache: MemoryLocalCache(),
        notifications: NoopNotificationService(),
      ),
    );
    await tester.pumpAndSettle();
    final router = GoRouter.of(tester.element(find.byType(NavigationBar)));
    router.push('/dev');
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Place: Karnak'), 500, scrollable: find.byType(Scrollable).last);
    await tester.tap(find.text('Place: Karnak'));
    await tester.pumpAndSettle();
    expect(router.routeInformationProvider.value.uri.path, '/explore/place/luxor-karnak');
    expect(tester.takeException(), isNull);
  });

  testWidgets('check-in button explains missing location and permits retry', (tester) async {
    final location = TestLocation();
    final service = TestCheckIns();
    addTearDown(location.dispose);
    await pump(
      tester,
      MultiProvider(
        providers: [
          ChangeNotifierProvider<LocationService>.value(value: location),
          Provider<CheckInService>.value(value: service),
        ],
        child: const CheckInButton(
          place: Place(
            id: 'p',
            cityId: 'luxor',
            nameEn: 'Karnak',
            nameAr: '',
            type: PlaceType.temple,
            location: GeoPoint(25, 32),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Check in'));
    await tester.pumpAndSettle();
    expect(service.calls, 0);
    expect(find.text('Allow location access and try again.'), findsOneWidget);
    location.value = const LatLng(25, 32);
    await tester.tap(find.text('Check in'));
    await tester.pumpAndSettle();
    expect(service.calls, 1);
    expect(find.text('Visit verified'), findsOneWidget);
  });
}
