import 'dart:convert';
import 'dart:io';

import 'package:egyptory/features/explore/widgets/place_photo.dart';
import 'package:flutter_test/flutter_test.dart';

/// The seed files are plain JSON read by node scripts (seed/ and
/// functions/scripts/seed.js), so nothing else checks them: this test makes
/// sure they parse and that every placeId and userId they mention exists.
Map<String, dynamic> _read(String path) => jsonDecode(File(path).readAsStringSync()) as Map<String, dynamic>;

List<Map<String, dynamic>> _list(Object? v) => (v as List).cast<Map<String, dynamic>>();

void main() {
  final seedDir = Directory('seed');
  final cities = _list(_read('seed/cities.json')['cities']);
  final cityIds = {for (final c in cities) c['id'] as String};

  final places = <String, Map<String, dynamic>>{};
  final duplicatePlaceIds = <String>[];
  final placeFiles = seedDir.listSync().whereType<File>().where((f) {
    final name = f.uri.pathSegments.last;
    return name.startsWith('places_') && name.endsWith('.json');
  }).toList();
  for (final f in placeFiles) {
    for (final p in _list(_read(f.path)['places'])) {
      final id = p['id'] as String;
      if (places.containsKey(id)) duplicatePlaceIds.add(id);
      places[id] = p;
    }
  }

  final restaurants = _list(_read('seed/restaurants.json')['restaurants']);
  final demo = _read('seed/demo_data.json');
  final users = {for (final u in _list(demo['users'])) u['uid'] as String: u};
  final trips = {for (final t in _list(demo['trips'])) t['id'] as String: t};

  test('every seed file parses', () {
    expect(placeFiles.length, greaterThanOrEqualTo(6));
    expect(cities.length, 27);
    expect(places.length, greaterThan(40));
    expect(duplicatePlaceIds, isEmpty, reason: 'duplicate place ids');
  });

  test('places: known city, both names, a location and hours', () {
    places.forEach((id, p) {
      expect(cityIds, contains(p['cityId']), reason: '$id has an unknown city');
      expect((p['nameEn'] as String).trim(), isNotEmpty, reason: id);
      expect((p['nameAr'] as String).trim(), isNotEmpty, reason: id);
      final loc = p['location'] as Map<String, dynamic>;
      expect((loc['lat'] as num).abs(), lessThan(90), reason: id);
      expect((p['openingHours'] as Map).length, 7, reason: '$id needs all seven days');
    });
  });

  test('Alexandria and Aswan: 5 to 7 places, fact cards only on a few and unverified', () {
    for (final city in ['alexandria', 'aswan']) {
      final inCity = places.values.where((p) => p['cityId'] == city).toList();
      expect(inCity.length, inInclusiveRange(5, 7), reason: city);
      final withFacts = inCity.where((p) => (p['subElements'] as List).isNotEmpty).toList();
      expect(withFacts.length, inInclusiveRange(1, 4), reason: city);
      for (final p in withFacts) {
        for (final s in _list(p['subElements'])) {
          final card = s['factCard'] as Map<String, dynamic>;
          expect(card['verified'], isFalse);
          expect((card['bulletsEn'] as List).length, (card['bulletsAr'] as List).length);
          expect((card['sources'] as List), isNotEmpty);
        }
      }
    }
  });

  test('every place photo is registered, exists in both sizes and has a credit', () {
    final credits = File('CREDITS.md').readAsStringSync();
    for (final id in placesWithPhoto) {
      expect(places.containsKey(id), isTrue, reason: 'photo registered for unknown place $id');
      expect(File('assets/images/place_$id.jpg').existsSync(), isTrue, reason: id);
      expect(File('assets/images/place_${id}_card.jpg').existsSync(), isTrue, reason: id);
      expect(credits, contains('| $id |'), reason: '$id is missing from CREDITS.md');
    }
    for (final city in ['alexandria', 'aswan']) {
      for (final p in places.values.where((p) => p['cityId'] == city)) {
        expect(placesWithPhoto, contains(p['id']), reason: '${p['id']} has no photo');
      }
    }
  });

  test('restaurants: a restaurant place each, 3 in Cairo, 2 in Giza and Luxor', () {
    final byCity = <String, int>{};
    for (final r in restaurants) {
      final place = places[r['placeId']];
      expect(place, isNotNull, reason: '${r['id']} points to a missing place');
      expect(place!['type'], 'restaurant');
      expect(place['cityId'], r['cityId']);
      expect(place['restaurantId'], r['id'], reason: 'the place should point back to ${r['id']}');
      byCity[r['cityId'] as String] = (byCity[r['cityId']] ?? 0) + 1;
    }
    // Cairo has a third, Abou Haidar (added for the demo).
    expect({for (final c in ['cairo', 'giza', 'luxor']) c: byCity[c]}, {'cairo': 3, 'giza': 2, 'luxor': 2});
  });

  test('demo data: owner, restaurants and who is featured', () {
    final owner = demo['owner'] as Map<String, dynamic>;
    expect(users.containsKey(owner['uid']), isFalse);
    final ids = {for (final r in restaurants) r['id'] as String: r};
    expect(ids, contains(owner['restaurantId']));
    final featuredByCity = <String, int>{};
    for (final r in _list(demo['restaurantDemo'])) {
      expect(ids, contains(r['id']));
      if (r['featuredDays'] != null) {
        final city = ids[r['id']]!['cityId'] as String;
        featuredByCity[city] = (featuredByCity[city] ?? 0) + 1;
      }
    }
    for (final city in ['cairo', 'giza', 'luxor']) {
      expect(featuredByCity[city], 1, reason: 'one featured restaurant in $city');
    }
    for (final r in _list(demo['restaurantReviews'])) {
      expect(ids, contains(r['restaurantId']));
      expect(users, contains(r['author']));
    }
  });

  test('demo data: every trip, stop, review, tip, visit and request references something real', () {
    for (final t in trips.values) {
      expect(cityIds, contains(t['cityId']));
      for (final m in _list(t['members'])) {
        expect(users, contains(m['uid']), reason: 'trip ${t['id']}');
      }
      for (final s in _list(t['stops'])) {
        final p = places[s['placeId']];
        expect(p, isNotNull, reason: '${s['placeId']} in ${t['id']}');
        expect(p!['cityId'], t['cityId'], reason: '${s['placeId']} is not in ${t['id']}\'s city');
      }
      for (final ph in _list(t['photos'] ?? <dynamic>[])) {
        expect(places, contains(ph['placeId']));
        expect(users, contains(ph['owner']));
        expect(File('../docs/demo_photos/${ph['file']}').existsSync(), isTrue, reason: '${ph['file']}');
      }
    }
    for (final r in _list(demo['reviews'])) {
      expect(users, contains(r['author']));
      expect(places, contains(r['placeId']));
      expect((r['rating'] as int), inInclusiveRange(1, 5));
    }
    for (final t in _list(demo['tips'])) {
      expect(users, contains(t['author']));
      expect(places, contains(t['placeId']));
    }
    for (final v in _list(demo['visits'])) {
      expect(users, contains(v['user']));
      expect(places, contains(v['placeId']));
      if (v['tripId'] != null) expect(trips, contains(v['tripId']));
    }
    for (final j in _list(demo['joinRequests'])) {
      final trip = trips[j['tripId']];
      expect(trip, isNotNull);
      expect(users, contains(j['user']));
      final members = _list(trip!['members']).map((m) => m['uid']);
      expect(members, isNot(contains(j['user'])), reason: 'a member cannot request to join');
      expect(j['matchScore'] as num, inInclusiveRange(0, 1));
      expect((j['matchReason'] as String).trim(), isNotEmpty);
    }
  });

  test('demo data: passport for Emily spans 2 to 3 cities in 5 to 6 places', () {
    final emily = _list(demo['visits']).where((v) => v['user'] == 'demo-emily').toList();
    expect(emily.length, inInclusiveRange(5, 6));
    final cities = {for (final v in emily) places[v['placeId']]!['cityId']};
    expect(cities.length, inInclusiveRange(2, 3));
  });

  test('demo data: German reviews reach 3 on Karnak and the Pyramids, one place stays below', () {
    final counts = <String, int>{};
    for (final r in _list(demo['reviews'])) {
      final nat = users[r['author']]!['nationality'] as String;
      final key = '${r['placeId']}|$nat';
      counts[key] = (counts[key] ?? 0) + 1;
    }
    expect(counts['luxor-karnak|DE'], greaterThanOrEqualTo(3));
    expect(counts['giza-pyramids|DE'], greaterThanOrEqualTo(3));
    expect(counts['cairo-khan-el-khalili|DE'], inInclusiveRange(1, 2), reason: 'the "too few reviews" case');
    expect(users.values.where((u) => u['nationality'] == 'DE').length, greaterThanOrEqualTo(3));
    // Nobody reviews the same place twice: the seed ids are placeId + author.
    final seen = <String>{};
    for (final r in _list(demo['reviews'])) {
      expect(seen.add('${r['placeId']}|${r['author']}'), isTrue, reason: 'duplicate review ${r['placeId']} by ${r['author']}');
    }
  });
}
