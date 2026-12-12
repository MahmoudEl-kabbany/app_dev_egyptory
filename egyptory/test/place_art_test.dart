import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:egyptory/core/models/models.dart';
import 'package:egyptory/features/explore/widgets/art/landmarks.dart';
import 'package:egyptory/features/explore/widgets/art/place_art.dart';
import 'package:egyptory/features/explore/widgets/art/poster_art_kind.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Every place in the seed, built from its JSON (only what [artFor] reads).
List<Place> seededPlaces() => [
      for (final f in Directory('seed').listSync().whereType<File>().where((f) => RegExp(r'places_[a-z]+\.json$').hasMatch(f.path)))
        for (final m in (jsonDecode(f.readAsStringSync()) as Map<String, dynamic>)['places'] as List)
          Place(
            id: (m as Map<String, dynamic>)['id'] as String,
            cityId: m['cityId'] as String,
            nameEn: m['nameEn'] as String,
            nameAr: m['nameAr'] as String,
            location: const GeoPoint(0, 0),
            type: PlaceType.values.byName(m['type'] as String),
            tags: (m['tags'] as List).cast<String>(),
            eras: (m['eras'] as List).cast<String>(),
          ),
    ];

Place place({String name = 'X', PlaceType type = PlaceType.other, List<String> tags = const [], List<String> eras = const []}) =>
    Place(id: 'x', cityId: 'c', nameEn: name, nameAr: '', location: const GeoPoint(0, 0), type: type, tags: tags, eras: eras);

void main() {
  group('artFor', () {
    test('every seeded place gets the expected art', () {
      const expected = {
        // Cairo
        'cairo-egyptian-museum': PosterArtKind.museum,
        'cairo-khan-el-khalili': PosterArtKind.minaret,
        'cairo-al-azhar': PosterArtKind.minaret,
        'cairo-muizz-street': PosterArtKind.minaret,
        'cairo-citadel': PosterArtKind.minaret,
        'cairo-hanging-church': PosterArtKind.coptic,
        'cairo-abou-tarek': PosterArtKind.market,
        'cairo-beit-el-suhaymi': PosterArtKind.minaret,
        'cairo-islamic-ceramics-museum': PosterArtKind.minaret,
        'cairo-coptic-museum': PosterArtKind.coptic,
        'cairo-ben-ezra-synagogue': PosterArtKind.coptic,
        // Giza
        'giza-pyramids': PosterArtKind.pyramids,
        'giza-saqqara-step-pyramid': PosterArtKind.pyramids,
        'giza-dahshur-pyramids': PosterArtKind.pyramids,
        // Luxor
        'luxor-karnak': PosterArtKind.temple,
        'luxor-temple': PosterArtKind.temple,
        'luxor-valley-of-kings': PosterArtKind.temple,
        'luxor-hatshepsut-temple': PosterArtKind.temple,
        'luxor-museum': PosterArtKind.museum,
        'luxor-corniche': PosterArtKind.nile,
        'luxor-souk': PosterArtKind.market,
        'luxor-felucca': PosterArtKind.nile,
        'luxor-nile-terrace': PosterArtKind.nile,
        'luxor-medinet-habu': PosterArtKind.temple,
        'luxor-ramesseum': PosterArtKind.temple,
        'luxor-tombs-of-the-nobles': PosterArtKind.temple,
        'luxor-esna-temple': PosterArtKind.temple,
        'luxor-mummification-museum': PosterArtKind.museum,
        // Qena
        'qena-dendera-temple': PosterArtKind.temple,
        // Alexandria
        'alexandria-qaitbay-citadel': PosterArtKind.minaret,
        'alexandria-bibliotheca': PosterArtKind.museum,
        'alexandria-pompeys-pillar': PosterArtKind.temple,
        'alexandria-kom-el-shoqafa': PosterArtKind.temple,
        'alexandria-montazah-gardens': PosterArtKind.nile,
        // Aswan
        'aswan-philae': PosterArtKind.temple,
        'aswan-unfinished-obelisk': PosterArtKind.temple,
        'aswan-nubian-museum': PosterArtKind.museum,
        'aswan-elephantine': PosterArtKind.nile,
        'aswan-high-dam': PosterArtKind.nile, // only a fallback: the photo shows first
        // Restaurants
        'cairo-felfela': PosterArtKind.market,
        'giza-khufus': PosterArtKind.pyramids,
        'giza-andrea-mariouteya': PosterArtKind.market,
        'luxor-sofra': PosterArtKind.market,
        'cairo-abou-haidar': PosterArtKind.market,
      };
      final places = seededPlaces();
      expect({for (final p in places) p.id}, expected.keys.toSet(), reason: 'a seeded place was added or removed: map it here');
      for (final p in places) {
        expect(artFor(p), expected[p.id], reason: p.id);
      }
    });

    test('the first matching rule wins', () {
      // Coptic beats Islamic (Ben Ezra has a fatimid era).
      expect(artFor(place(tags: ['old-cairo'], eras: ['fatimid'])), PosterArtKind.coptic);
      // Islamic beats the museum type.
      expect(artFor(place(type: PlaceType.museum, tags: ['islamic'])), PosterArtKind.minaret);
      // Only the main era counts for Islamic (Luxor Temple: pharaonic first, a mosque later).
      expect(artFor(place(type: PlaceType.temple, eras: ['pharaonic', 'islamic'])), PosterArtKind.temple);
      expect(artFor(place(eras: ['fatimid'])), PosterArtKind.minaret);
      // Museum beats nile and pharaonic tags.
      expect(artFor(place(type: PlaceType.museum, tags: ['pharaonic', 'corniche'])), PosterArtKind.museum);
      // Market type or a souk tag.
      expect(artFor(place(type: PlaceType.market, tags: ['nile'])), PosterArtKind.market);
      expect(artFor(place(tags: ['souk'])), PosterArtKind.market);
      // Nile beats pyramids and pharaonic.
      expect(artFor(place(tags: ['felucca', 'pharaonic'])), PosterArtKind.nile);
      // Pyramids beats temple.
      expect(artFor(place(tags: ['pyramids', 'pharaonic'])), PosterArtKind.pyramids);
      expect(artFor(place(name: 'The Red Pyramid', tags: ['ancient-history'])), PosterArtKind.pyramids);
      expect(artFor(place(tags: ['tombs'])), PosterArtKind.temple);
      expect(artFor(place(eras: ['new-kingdom'])), PosterArtKind.temple);
    });

    test('tags are matched without case or spaces', () {
      expect(artFor(place(tags: [' Coptic '])), PosterArtKind.coptic);
      expect(artFor(place(tags: ['NILE'])), PosterArtKind.nile);
    });

    test('with no matching tag or era, the type decides', () {
      const byType = {
        PlaceType.mosque: PosterArtKind.minaret,
        PlaceType.church: PosterArtKind.coptic,
        PlaceType.temple: PosterArtKind.temple,
        PlaceType.museum: PosterArtKind.museum,
        PlaceType.market: PosterArtKind.market,
        PlaceType.restaurant: PosterArtKind.market,
        PlaceType.cafe: PosterArtKind.market,
        PlaceType.nature: PosterArtKind.nile,
        PlaceType.viewpoint: PosterArtKind.nile,
        PlaceType.monument: PosterArtKind.pyramids,
        PlaceType.other: PosterArtKind.pyramids,
      };
      expect(byType.keys.toSet(), PlaceType.values.toSet());
      for (final e in byType.entries) {
        expect(artFor(place(type: e.key, tags: ['free'])), e.value, reason: e.key.name);
      }
    });
  });

  test('artForCity', () {
    expect(artForCity('cairo'), PosterArtKind.pyramids);
    expect(artForCity('giza'), PosterArtKind.pyramids);
    expect(artForCity('luxor'), PosterArtKind.temple);
    expect(artForCity('qena'), PosterArtKind.temple);
    expect(artForCity('aswan'), PosterArtKind.nile);
    expect(artForCity('alexandria'), PosterArtKind.nile);
    expect(artForCity('matrouh'), PosterArtKind.pyramids);
  });

  group('landmarks', () {
    test('only the two city-poster landmarks are left (places show photos)', () {
      expect(landmarks.keys.toSet(), {'giza-pyramids', 'qena-dendera-temple'});
    });

    testWidgets('every landmark paints at every size the app uses', (tester) async {
      for (final id in landmarks.keys) {
        for (final (w, h) in [(64.0, 64.0), (350.0, 130.0), (120.0, 170.0), (390.0, 362.0), (390.0, 240.0), (1.0, 1.0)]) {
          await tester.pumpWidget(Center(child: SizedBox(width: w, height: h, child: PlaceArt.landmark(id, PosterArtKind.temple))));
          expect(tester.takeException(), isNull, reason: '$id $w x $h');
        }
      }
    });

    testWidgets('no two landmarks look the same', (tester) async {
      // Paint each one small and compare the pixels.
      final seen = <String, String>{};
      for (final id in landmarks.keys) {
        final pixels = await tester.runAsync(() async {
          final recorder = ui.PictureRecorder();
          PlaceArtPainter(PosterArtKind.temple, landmarkId: id).paint(Canvas(recorder), const Size(70, 26));
          final image = await recorder.endRecording().toImage(70, 26);
          final data = await image.toByteData();
          return base64Encode(data!.buffer.asUint8List());
        });
        expect(seen.containsKey(pixels!), isFalse, reason: '$id looks like ${seen[pixels]}');
        seen[pixels] = id;
      }
    });
  });

  testWidgets('every kind scene paints at every size the app uses', (tester) async {
    for (final kind in PosterArtKind.values) {
      for (final (w, h) in [(64.0, 64.0), (350.0, 130.0), (120.0, 170.0), (390.0, 362.0), (1.0, 1.0)]) {
        await tester.pumpWidget(Center(child: SizedBox(width: w, height: h, child: PlaceArt(kind))));
        expect(tester.takeException(), isNull, reason: '$kind $w x $h');
        expect(tester.getSize(find.byType(PlaceArt)), Size(w, h));
      }
    }
  });

  test('a new kind or a new landmark repaints, the same one does not', () {
    final a = PlaceArtPainter(PosterArtKind.nile);
    expect(a.shouldRepaint(PlaceArtPainter(PosterArtKind.nile)), isFalse);
    expect(a.shouldRepaint(PlaceArtPainter(PosterArtKind.temple)), isTrue);
    expect(a.shouldRepaint(PlaceArtPainter(PosterArtKind.nile, landmarkId: 'luxor-felucca')), isTrue);
  });
}
