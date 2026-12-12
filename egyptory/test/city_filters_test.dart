import 'package:egyptory/core/models/models.dart';
import 'package:egyptory/features/explore/data/city_themes.dart';
import 'package:flutter_test/flutter_test.dart';

import 'place_art_test.dart' show place, seededPlaces;

void main() {
  final byCity = <String, List<Place>>{};
  for (final p in seededPlaces()) {
    byCity.putIfAbsent(p.cityId, () => []).add(p);
  }

  group('city hub filters, every seeded city', () {
    test('there are seeded cities to check', () {
      expect(byCity.keys, containsAll(['cairo', 'giza', 'luxor', 'qena', 'alexandria', 'aswan']));
    });

    for (final entry in byCity.entries) {
      final city = entry.key;
      final places = entry.value;

      test('$city: every place is under one circle, or is "other" (no circle at all)', () {
        for (final p in places) {
          final circles = [for (final t in CityTheme.values) if (!t.isChip && t.matches(p)) t];
          expect(circles.length, lessThanOrEqualTo(1), reason: '${p.id} is in several circles: $circles');
          expect(primaryTheme(p), circles.isEmpty ? isNull : circles.single, reason: p.id);
        }
      });

      test('$city: every circle and chip shown has at least one place', () {
        for (final t in themesFor(places)) {
          expect(filterForHub(places, circle: t), isNotEmpty, reason: '$city circle $t');
        }
        for (final c in chipThemesFor(places)) {
          expect(filterForHub(places, chip: c), isNotEmpty, reason: '$city chip $c');
        }
      });

      test('$city: no tap sequence reaches an empty list', () {
        final circles = <CityTheme?>[null, ...themesFor(places)];
        for (final circle in circles) {
          // The chips offered under this circle all have results.
          for (final chip in chipThemesWithin(places, circle)) {
            expect(filterForHub(places, circle: circle, chip: chip), isNotEmpty, reason: '$city $circle + $chip');
          }
          // Choosing a circle with any chip on drops a chip that would empty the list.
          for (final chip in [null, ...CityTheme.values.where((t) => t.isChip)]) {
            final next = tapCircle(places, circle: circle, chip: chip);
            expect(filterForHub(places, circle: next.circle, chip: next.chip), isNotEmpty, reason: '$city $circle with chip $chip');
          }
        }
      });

      test('$city: Food holds every restaurant', () {
        for (final p in places.where((p) => p.type == PlaceType.restaurant)) {
          expect(CityTheme.food.matches(p), isTrue, reason: p.id);
          expect(primaryTheme(p), isNull, reason: '${p.id} must not sit in a heritage circle');
        }
      });
    }

    test('Khufu\'s (tagged pyramids) is Food, not Pharaonic; Nile Terrace is Food, not Nile', () {
      final all = [for (final l in byCity.values) ...l];
      final khufus = all.firstWhere((p) => p.id == 'giza-khufus');
      final terrace = all.firstWhere((p) => p.id == 'luxor-nile-terrace');
      expect(CityTheme.pharaonic.matches(khufus), isFalse);
      expect(CityTheme.nile.matches(terrace), isFalse);
      expect(CityTheme.food.matches(khufus) && CityTheme.food.matches(terrace), isTrue);
    });

    test('Alexandria and Aswan resolve their circles like Cairo and Luxor', () {
      expect(themesFor(byCity['alexandria']!), [CityTheme.islamic, CityTheme.pharaonic]);
      expect(themesFor(byCity['aswan']!), [CityTheme.pharaonic, CityTheme.nile]);
      expect(themesFor(byCity['luxor']!), [CityTheme.pharaonic, CityTheme.nile]);
      expect(chipThemesFor(byCity['alexandria']!), [CityTheme.hiddenGems]);
      expect(chipThemesFor(byCity['luxor']!), [CityTheme.hiddenGems, CityTheme.food]);
      expect(chipThemesFor(byCity['cairo']!), [CityTheme.hiddenGems, CityTheme.food]);
    });
  });

  group('tapCircle and chipThemesWithin', () {
    final islamicGem = place(tags: ['islamic', 'hidden-gems']);
    final pharaonicPlain = place(tags: ['pharaonic']);
    final foodPlace = place(type: PlaceType.restaurant);
    final all = [islamicGem, pharaonicPlain, foodPlace];

    test('a chip with no place in the chosen circle is not offered', () {
      expect(chipThemesWithin(all, null), [CityTheme.hiddenGems, CityTheme.food]);
      expect(chipThemesWithin(all, CityTheme.islamic), [CityTheme.hiddenGems]);
      expect(chipThemesWithin(all, CityTheme.pharaonic), isEmpty);
    });

    test('choosing a circle drops a chip it would empty, keeps one it does not', () {
      expect(tapCircle(all, circle: CityTheme.pharaonic, chip: CityTheme.food).chip, isNull);
      expect(tapCircle(all, circle: CityTheme.islamic, chip: CityTheme.hiddenGems).chip, CityTheme.hiddenGems);
      expect(tapCircle(all, circle: null, chip: CityTheme.food).chip, CityTheme.food);
    });
  });
}
