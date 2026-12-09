import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:egyptory/core/firestore/db.dart';
import 'package:egyptory/core/models/models.dart';
import 'package:egyptory/features/matching/matching_service.dart';
import 'package:egyptory/features/trips/data/trip_repository.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('models round-trip through Firestore', () {
    late Db db;
    setUp(() => db = Db(FakeFirebaseFirestore()));

    test('Trip', () async {
      final trip = Trip(
        id: 't1',
        cityId: 'luxor',
        title: 'Luxor weekend',
        startDate: DateTime(2026, 12, 20),
        dayCount: 3,
        organizerId: 'a',
        memberIds: const ['a', 'b'],
        visibility: TripVisibility.public,
        joinLimits: const JoinLimits(minAge: 20, maxAge: 40),
        mergedTastes: const ['ancient-history', 'sunsets'],
      );
      await db.trip('t1').set(trip);
      final read = (await db.trip('t1').get()).data()!;
      expect(read.title, 'Luxor weekend');
      expect(read.endDate, DateTime(2026, 12, 22));
      expect(read.isPublic, isTrue);
      expect(read.joinLimits.maxAge, 40);
      expect(read.memberIds, ['a', 'b']);
      expect(read.isFamilyTrip, isFalse);
    });

    test(
      'Restaurant defaults remain compatible with older Firestore maps',
      () async {
        final restaurant = Restaurant.fromMap('legacy', {
          'ownerId': 'owner',
          'placeId': 'old-place',
          'cityId': 'luxor',
          'name': 'Cafe',
        });
        expect(restaurant.nameEn, 'Cafe');
        expect(restaurant.nameAr, '');
        expect(restaurant.avgVisitMin, 75);
        expect(restaurant.familyFriendly, isFalse);
        expect(restaurant.featuredForFamilyTrips, isFalse);
        expect(restaurant.location, isNull);
        expect(restaurant.isFeaturedNow, isFalse);
      },
    );

    test('Trip family audience round-trips and defaults to false', () async {
      final old = Trip.fromMap('legacy-trip', {
        'cityId': 'luxor',
        'title': 'Old trip',
        'startDate': Timestamp.fromDate(DateTime(2026, 12, 8)),
        'organizerId': 'owner',
      });
      expect(old.isFamilyTrip, isFalse);
      final family = old.copyWith(isFamilyTrip: true);
      await db.trip('family').set(family);
      expect((await db.trip('family').get()).data()!.isFamilyTrip, isTrue);
    });

    test('Place with opening hours and sub-element fact card', () async {
      const place = Place(
        id: 'luxor-karnak',
        cityId: 'luxor',
        nameEn: 'Karnak Temple',
        nameAr: 'معبد الكرنك',
        location: GeoPoint(25.7188, 32.6573),
        type: PlaceType.temple,
        hours: OpeningHours({
          'mon': [OpenWindow(360, 1050)],
        }),
      );
      await db.place(place.id).set(place);
      await db
          .subElements(place.id)
          .doc('hypostyle')
          .set(
            const SubElement(
              id: 'hypostyle',
              placeId: 'luxor-karnak',
              nameEn: 'Great Hypostyle Hall',
              nameAr: 'بهو الأعمدة الكبير',
              factCard: FactCard(bulletsEn: ['134 columns']),
            ),
          );
      final read = (await db.place(place.id).get()).data()!;
      expect(read.type, PlaceType.temple);
      expect(
        read.hours.isOpenAt(DateTime(2026, 12, 7, 9)),
        isTrue,
      ); // Monday 09:00
      expect(read.hours.isOpenAt(DateTime(2026, 12, 7, 20)), isFalse);
      final sub = (await db.subElements(place.id).doc('hypostyle').get())
          .data()!;
      expect(sub.placeId, 'luxor-karnak');
      expect(sub.factCard.bulletsEn.single, '134 columns');
    });
  });

  test(
    'PublicProfile.projectionOf hides fields the user chose not to show',
    () {
      const user = AppUser(
        uid: 'u',
        displayName: 'Lea',
        gender: Gender.female,
        birthYear: 2000,
        nationality: 'FR',
        languages: ['en', 'fr'],
        visibility: ProfileVisibility(
          gender: true,
          age: false,
          nationality: true,
          languages: false,
        ),
      );
      final p = PublicProfile.projectionOf(user);
      expect(p['gender'], 'female');
      expect(p['age'], isNull);
      expect(p['nationality'], 'FR');
      expect(p['languages'], isNull);
    },
  );

  test('invite codes are 6 unambiguous characters', () {
    final code = TripRepository.generateInviteCode();
    expect(code, matches(RegExp(r'^[A-HJ-NP-Z2-9]{6}$')));
  });

  test('matching hard rules: age limits, blocks, language', () {
    final plan = Trip(
      id: 'p',
      cityId: 'cairo',
      title: 'Islamic Cairo',
      startDate: DateTime(2026, 12, 21),
      organizerId: 'a',
      memberIds: const ['a'],
      joinLimits: const JoinLimits(minAge: 20, maxAge: 40),
      languages: const ['en'],
    );
    final me = AppUser(
      uid: 'b',
      displayName: 'B',
      birthYear: DateTime.now().year - 25,
      languages: const ['en'],
    );
    expect(
      MatchingService.passesHardRules(plan: plan, me: me, blockedEitherWay: {}),
      isTrue,
    );
    expect(
      MatchingService.passesHardRules(
        plan: plan,
        me: me,
        blockedEitherWay: {'a'},
      ),
      isFalse,
    );
    final old = AppUser(
      uid: 'c',
      displayName: 'C',
      birthYear: DateTime.now().year - 60,
      languages: const ['en'],
    );
    expect(
      MatchingService.passesHardRules(
        plan: plan,
        me: old,
        blockedEitherWay: {},
      ),
      isFalse,
    );
    final fr = AppUser(
      uid: 'd',
      displayName: 'D',
      birthYear: DateTime.now().year - 25,
      languages: const ['fr'],
    );
    expect(
      MatchingService.passesHardRules(plan: plan, me: fr, blockedEitherWay: {}),
      isFalse,
    );
  });
}
