import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:egyptory/core/models/models.dart';
import 'package:egyptory/features/planner/candidates.dart';
import 'package:egyptory/features/planner/taste_merger.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';

/// 2026-01-05 is a Monday.
final monday = DateTime(2026, 1, 5);

OpeningHours daily(int open, int close) =>
    OpeningHours({for (final d in OpeningHours.days) d: [OpenWindow(open, close)]});

Place place(
  String id, {
  List<String> tags = const [],
  PlaceType type = PlaceType.monument,
  bool featured = false,
  double rating = 0,
  int visit = 60,
  OpeningHours? hours,
  GeoPoint location = const GeoPoint(25, 32),
}) =>
    Place(
      id: id,
      cityId: 'luxor',
      nameEn: id,
      nameAr: id,
      location: location,
      type: type,
      tags: tags,
      featured: featured,
      ratingAvg: rating,
      avgVisitMin: visit,
      hours: hours ?? daily(9 * 60, 17 * 60),
    );

List<Candidate> build(List<Place> places, {List<String> tastes = const [], List<String> avoid = const [], DateTime? day, LatLng? center}) =>
    buildCandidates(cityPlaces: places, mergedTastes: tastes, avoidPlaceIds: avoid, day: day ?? monday, cityCenter: center);

List<String> ids(List<Candidate> c) => [for (final x in c) x.place.id];

void main() {
  group('filtering', () {
    test('places to avoid are removed', () {
      final r = build([place('a'), place('b'), place('c')], avoid: ['b']);
      expect(ids(r), ['a', 'c']);
    });

    test('a place closed all day on that weekday is removed', () {
      const tueOnly = OpeningHours({
        'tue': [OpenWindow(9 * 60, 17 * 60)],
      });
      final places = [place('open'), place('tue', hours: tueOnly)];
      expect(ids(build(places)), ['open']);
      expect(ids(build(places, day: DateTime(2026, 1, 6))), ['open', 'tue']);
    });

    test('a place whose longest window is shorter than its visit is removed', () {
      final r = build([
        place('short', visit: 120, hours: daily(10 * 60, 11 * 60)),
        place('ok', visit: 60, hours: daily(10 * 60, 11 * 60)),
      ]);
      expect(ids(r), ['ok']);
    });

    test('a place with two windows is kept when either window is long enough', () {
      final twoWindows = OpeningHours({
        for (final d in OpeningHours.days) d: [const OpenWindow(9 * 60, 9 * 60 + 30), const OpenWindow(17 * 60, 20 * 60)],
      });
      expect(ids(build([place('x', visit: 90, hours: twoWindows)])), ['x']);
    });

    test('a featured restaurant is never offered to the picker', () {
      final r = build([
        place('sight'),
        place('paid', type: PlaceType.restaurant, featured: true),
        place('plain', type: PlaceType.restaurant),
      ]);
      expect(ids(r), isNot(contains('paid')));
      expect(ids(r), containsAll(['sight', 'plain']));
    });

    test('a featured place that is not a restaurant is kept', () {
      expect(ids(build([place('hotel-sight', featured: true)])), ['hotel-sight']);
    });

    test('the same place twice appears once', () {
      expect(ids(build([place('a'), place('a')])), ['a']);
    });
  });

  group('distance from the city centre', () {
    const center = LatLng(25.7, 32.65);
    // One degree of latitude is about 111 km.
    GeoPoint km(double north) => GeoPoint(25.7 + north / 111.2, 32.65);

    test('a place 55 km away (Esna) is excluded', () {
      final r = build([place('near'), place('esna', location: km(55))].map((p) => p.id == 'near' ? place('near', location: km(1)) : p).toList(), center: center);
      expect(ids(r), ['near']);
    });

    test('a place 8 km away is kept', () {
      expect(ids(build([place('close', location: km(8))], center: center)), ['close']);
    });

    test('the limit is 25 km', () {
      expect(maxDistanceFromCenterKm, 25);
      final r = build([place('in', location: km(24)), place('out', location: km(26))], center: center);
      expect(ids(r), ['in']);
    });

    test('with no centre nothing is filtered by distance', () {
      final r = build([place('esna', location: km(55)), place('near', location: km(1))]);
      expect(ids(r), containsAll(['esna', 'near']));
    });

    test('the filter does not change the order of what is kept', () {
      final r = build(
        [place('far', tags: ['temples'], location: km(55)), place('a', tags: ['temples'], location: km(2)), place('b', location: km(3))],
        tastes: ['temples'],
        center: center,
      );
      expect(ids(r), ['a', 'b']);
    });
  });

  group('scoring', () {
    test('counts the tags that match the merged tastes', () {
      final r = build(
        [place('two', tags: ['temples', 'photography']), place('one', tags: ['temples']), place('none', tags: ['lunch'])],
        tastes: ['temples', 'photography'],
      );
      expect([for (final c in r) c.score], [2.0, 1.0, 0.0]);
      expect(ids(r), ['two', 'one', 'none']);
    });

    test('a slug matches its alternative tags (temples = temple, museums = museum)', () {
      expect(matchingTags(place('p', tags: ['temple']), ['temples']), 1);
      expect(matchingTags(place('p', tags: ['museum', 'art']), ['museums']), 1);
      expect(matchingTags(place('p', tags: ['pharaonic']), ['ancient-history']), 1);
      expect(matchingTags(place('p', tags: ['corniche']), ['nile']), 1);
      expect(matchingTags(place('p', tags: ['shopping']), ['bazaars']), 1);
    });

    test('a slug counts once per place, however many of its mapped tags the place has', () {
      final three = place('three', tags: ['pharaonic', 'pyramids', 'tombs']);
      final one = place('one', tags: ['pharaonic']);
      final all = place('all', tags: ['ancient-history', 'pharaonic', 'ptolemaic', 'pyramids', 'tombs', 'astronomy']);
      expect(matchingTags(three, ['ancient-history']), 1);
      expect(matchingTags(all, ['ancient-history']), 1);
      expect(scorePlace(three, ['ancient-history']), scorePlace(one, ['ancient-history']));
      // Two different slugs still count twice.
      expect(matchingTags(place('p', tags: ['pharaonic', 'street-food']), ['ancient-history', 'street-food']), 2);
    });

    test('a slug listed twice by the group counts once', () {
      expect(matchingTags(place('p', tags: ['temples']), ['temples', 'Temples ']), 1);
    });

    test('a tag counts once even if two slugs would match it', () {
      // `viewpoint` satisfies photography; picking nothing else must not double it.
      expect(matchingTags(place('p', tags: ['photography']), ['photography', 'photography']), 1);
    });

    test('tags that are not tastes never score', () {
      expect(matchingTags(place('p', tags: ['free', 'indoor', 'lunch', 'west-bank']), tasteTags.keys.toList()), 0);
    });

    test('matching ignores case and spaces', () {
      expect(matchingTags(place('p', tags: [' Temples ']), [' TEMPLES']), 1);
    });

    test('hidden-gems adds nothing when the group did not ask for it', () {
      final r = build([place('plain', tags: ['temples']), place('gem', tags: ['temples', 'hidden-gems'])], tastes: ['temples']);
      expect([for (final c in r) c.score], [1.0, 1.0]);
      expect(ids(r), ['gem', 'plain']); // equal scores: by id
    });

    test('hidden-gems adds 0.5 when the group asked for it, on top of the tag match', () {
      final r = build(
        [place('plain', tags: ['temples']), place('gem', tags: ['temples', 'hidden-gems'])],
        tastes: ['temples', 'hidden-gems'],
      );
      expect(ids(r), ['gem', 'plain']);
      expect(r.first.score, 2.5); // temples 1 + hidden-gems tag 1 + bonus 0.5
      expect(r.last.score, 1.0);
    });

    test('the bonus only goes to places that carry the tag', () {
      final r = build([place('plain', tags: ['temples'])], tastes: ['hidden-gems']);
      expect(r.single.score, 0);
    });

    test('the hidden-gems slug is matched ignoring case and spaces', () {
      final r = build([place('gem', tags: ['hidden-gems'])], tastes: [' Hidden-Gems ']);
      expect(r.single.score, 1.5);
    });

    test('the rating adds ratingAvg / 10, and an unrated place adds nothing', () {
      final r = build([place('rated', rating: 4.5), place('unrated')]);
      expect(r.first.place.id, 'rated');
      expect(r.first.score, closeTo(0.45, 1e-9));
      expect(r.last.score, 0);
    });

    test('no tastes at all ranks by rating only (no hidden-gems bonus)', () {
      final r = build([place('a'), place('b', rating: 5), place('c', tags: ['hidden-gems'])]);
      expect(ids(r), ['b', 'a', 'c']); // 0.5, then 0 and 0 by id
    });
  });

  group('order and limits', () {
    test('equal scores are ordered by id, whatever the input order', () {
      final places = [for (final id in ['d', 'b', 'a', 'c']) place(id, tags: ['temples'])];
      expect(ids(build(places, tastes: ['temples'])), ['a', 'b', 'c', 'd']);
      expect(ids(build(places.reversed.toList(), tastes: ['temples'])), ['a', 'b', 'c', 'd']);
    });

    test('at most 14 candidates', () {
      expect(maxCandidates, 14);
      final r = build([for (var i = 0; i < 30; i++) place('p${i.toString().padLeft(2, '0')}')]);
      expect(r, hasLength(14));
    });

    test('meal places are kept even when they score lowest', () {
      final sights = [for (var i = 0; i < 20; i++) place('s${i.toString().padLeft(2, '0')}', tags: ['temples'])];
      final meals = [place('m1', type: PlaceType.restaurant), place('m2', type: PlaceType.cafe), place('m3', type: PlaceType.restaurant)];
      final r = build([...sights, ...meals], tastes: ['temples']);
      expect(r, hasLength(14));
      final mealIds = [for (final c in r) if (c.isMeal) c.place.id];
      expect(mealIds, ['m1', 'm2']); // the best two by score, then id
      // The lowest-ranked sights made room, and the list is still sorted.
      expect(ids(r).take(12).toList(), [for (var i = 0; i < 12; i++) 's${i.toString().padLeft(2, '0')}']);
      final scores = [for (final c in r) c.score];
      expect(scores, [...scores]..sort((a, b) => b.compareTo(a)));
    });

    test('one meal place in the city is kept, and no more than exist', () {
      final sights = [for (var i = 0; i < 20; i++) place('s${i.toString().padLeft(2, '0')}', tags: ['temples'])];
      final r = build([...sights, place('only-meal', type: PlaceType.restaurant)], tastes: ['temples']);
      expect(r, hasLength(14));
      expect(ids(r), contains('only-meal'));
    });

    test('meal places that already made the cut are not duplicated', () {
      final r = build([for (var i = 0; i < 5; i++) place('m$i', type: PlaceType.cafe, tags: ['street-food']), place('s')], tastes: ['street-food']);
      expect(ids(r).toSet(), hasLength(r.length));
    });

    test('a featured restaurant does not count as one of the kept meal places', () {
      final sights = [for (var i = 0; i < 20; i++) place('s${i.toString().padLeft(2, '0')}', tags: ['temples'])];
      final r = build(
        [...sights, place('paid', type: PlaceType.restaurant, featured: true), place('m1', type: PlaceType.restaurant)],
        tastes: ['temples'],
      );
      expect(ids(r), contains('m1'));
      expect(ids(r), isNot(contains('paid')));
    });
  });

  group('tag vocabulary', () {
    test('every taste slug of the trip form has a tag set that includes itself', () {
      expect(tasteTags.keys.toSet(), tasteLabels.keys.toSet());
      for (final e in tasteTags.entries) {
        expect(e.value, contains(e.key), reason: '${e.key} must match its own tag');
      }
    });
  });
}
