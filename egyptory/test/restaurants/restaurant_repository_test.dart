import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:egyptory/core/firestore/db.dart';
import 'package:egyptory/core/models/models.dart';
import 'package:egyptory/features/restaurants/data/restaurant_repository.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';

Restaurant listing({
  String id = 'new-one',
  String ownerId = 'owner',
  String placeId = 'restaurant-new-one',
  String name = 'Cafe',
  String? nameEn = 'Cafe',
  String nameAr = 'مقهى',
  GeoPoint? location = const GeoPoint(25.7, 32.6),
  OpeningHours openingHours = const OpeningHours({
    'mon': [OpenWindow(0, 1440)],
  }),
  int avgVisitMin = 75,
}) => Restaurant(
  id: id,
  ownerId: ownerId,
  placeId: placeId,
  cityId: 'luxor',
  name: name,
  nameEn: nameEn,
  nameAr: nameAr,
  location: location,
  openingHours: openingHours,
  avgVisitMin: avgVisitMin,
);

void main() {
  test('new listing uses its stable Place link and owner writes omit server fields', () async {
    final firestore = FakeFirebaseFirestore();
    final repository = RestaurantRepository(Db(firestore));

    await repository.save(listing());

    final stored = (await firestore.doc('restaurants/new-one').get()).data()!;
    expect(stored['placeId'], 'restaurant-new-one');
    expect(stored['nameAr'], 'مقهى');
    expect(stored['avgVisitMin'], 75);
    for (final protected in [
      'featuredUntil',
      'featuredSlots',
      'featuredForFamilyTrips',
      'plansThisWeek',
      'plansThisWeekWeek',
      'pageTaps',
      'ratingAvg',
      'pendingFeaturingRequestId',
      'activeFeaturingRequestId',
    ]) {
      expect(stored.containsKey(protected), isFalse, reason: protected);
    }

    await firestore
        .doc('restaurants/other')
        .set(
          listing(
            id: 'other',
            ownerId: 'other-owner',
            placeId: 'restaurant-other',
          ).toOwnerMap(),
        );
    final owned = await repository.watchOwnedBy('owner').first;
    expect(owned.map((restaurant) => restaurant.id), ['new-one']);
  });

  test(
    'seeded Nile Terrace keeps its existing stable Place ID when edited',
    () async {
      final firestore = FakeFirebaseFirestore();
      final repository = RestaurantRepository(Db(firestore));
      await firestore.doc('restaurants/nile-terrace').set({
        'ownerId': 'owner',
        'placeId': 'luxor-nile-terrace',
        'plansThisWeek': 12,
        'pageTaps': 9,
        'ratingAvg': 4.5,
      });

      await repository.save(
        listing(id: 'nile-terrace', placeId: 'luxor-nile-terrace'),
      );

      final stored = (await firestore.doc('restaurants/nile-terrace').get())
          .data()!;
      expect(stored['placeId'], 'luxor-nile-terrace');
      expect(stored['plansThisWeek'], 12);
      expect(stored['pageTaps'], 9);
      expect(stored['ratingAvg'], 4.5);
    },
  );

  test('listing validation checks required fields, coordinates, hours, and duration', () {
    expect(validateRestaurantListing(listing()), isNull);
    expect(validateRestaurantListing(listing(name: '', nameEn: '')), 'name');
    expect(
      validateRestaurantListing(
        const Restaurant(
          id: 'x',
          ownerId: 'owner',
          placeId: 'restaurant-x',
          cityId: 'luxor',
          name: 'Cafe',
          nameAr: '',
          location: GeoPoint(25.7, 32.6),
          openingHours: OpeningHours({
            'mon': [OpenWindow(0, 1440)],
          }),
        ),
      ),
      'nameAr',
    );
    expect(validateRestaurantListing(listing(location: null)), 'location');
    expect(
      validateRestaurantListing(
        listing(
          openingHours: const OpeningHours({
            'mon': [OpenWindow(600, 600)],
          }),
        ),
      ),
      'hours',
    );
    expect(validateRestaurantListing(listing(avgVisitMin: 0)), 'visitDuration');
    expect(
      validateRestaurantListing(listing(location: const GeoPoint(-90, 180))),
      isNull,
    );
  });
}
