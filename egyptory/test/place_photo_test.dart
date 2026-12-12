import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:egyptory/core/models/models.dart';
import 'package:egyptory/features/explore/widgets/art/place_art.dart';
import 'package:egyptory/features/explore/widgets/place_photo.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'place_art_test.dart' show seededPlaces;

void main() {
  final seededIds = {for (final p in seededPlaces()) p.id};

  test('every seeded place has a photo, except the restaurants that have none', () {
    expect(seededIds.difference(placesWithPhoto), {'luxor-nile-terrace', 'cairo-felfela', 'giza-khufus', 'giza-andrea-mariouteya', 'luxor-sofra'});
    expect(placesWithPhoto.difference(seededIds), isEmpty, reason: 'a photo for a place that is not seeded');
  });

  test('both sizes of every photo are on disk, and each one is credited', () {
    final credits = File('CREDITS.md').readAsStringSync();
    for (final id in placesWithPhoto) {
      for (final card in [false, true]) {
        final path = placePhotoAsset(id, card: card)!;
        expect(File(path).existsSync(), isTrue, reason: path);
      }
      expect(credits, contains('| $id |'), reason: '$id is missing from CREDITS.md');
    }
  });

  test('the asset paths', () {
    expect(placePhotoAsset('luxor-karnak'), 'assets/images/place_luxor-karnak.jpg');
    expect(placePhotoAsset('luxor-karnak', card: true), 'assets/images/place_luxor-karnak_card.jpg');
    expect(placePhotoAsset('luxor-nile-terrace'), isNull);
  });

  testWidgets('a place without a photo shows its kind scene', (tester) async {
    const terrace = Place(id: 'luxor-nile-terrace', cityId: 'luxor', nameEn: 'T', nameAr: '', location: GeoPoint(0, 0), type: PlaceType.restaurant);
    await tester.pumpWidget(const Center(child: SizedBox(width: 300, height: 130, child: PlacePhoto(terrace))));
    expect(find.byType(Image), findsNothing);
    expect(find.byType(PlaceArt), findsOneWidget);
  });

  testWidgets('a place with a photo shows the image, cover-fitted', (tester) async {
    const karnak = Place(id: 'luxor-karnak', cityId: 'luxor', nameEn: 'K', nameAr: '', location: GeoPoint(0, 0), type: PlaceType.temple);
    await tester.pumpWidget(const Center(child: SizedBox(width: 300, height: 130, child: PlacePhoto(karnak, card: true))));
    final image = tester.widget<Image>(find.byType(Image));
    expect(image.fit, BoxFit.cover);
    expect((image.image as ResizeImage).imageProvider, isA<AssetImage>());
  });
}
