import 'package:egyptory/core/firestore/db.dart';
import 'package:egyptory/features/explore/data/places_repository.dart';
import 'package:egyptory/features/planner/planner_service.dart';
import 'package:egyptory/features/planner/taste_merger.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('mergeMemberTastes', () {
    test('empty input gives nothing', () {
      final r = mergeMemberTastes(const []);
      expect(r.merged, isEmpty);
      expect(r.conflicts, isEmpty);
    });

    test('members who picked nothing give nothing', () {
      final r = mergeMemberTastes(const [[], []]);
      expect(r.merged, isEmpty);
      expect(r.conflicts, isEmpty);
    });

    test('one member: their tastes, deduplicated, and no conflicts', () {
      final r = mergeMemberTastes(const [
        ['museums', 'street-food', 'museums'],
      ]);
      expect(r.merged, ['museums', 'street-food']);
      expect(r.conflicts, isEmpty);
    });

    test('everyone agrees: no conflicts', () {
      final r = mergeMemberTastes(const [
        ['museums', 'nile'],
        ['nile', 'museums'],
        ['museums', 'nile'],
      ]);
      expect(r.merged, ['museums', 'nile']);
      expect(r.conflicts, isEmpty);
    });

    test('a split taste is reported as "X of N picked Label"', () {
      final r = mergeMemberTastes(const [
        ['museums', 'nile'],
        ['nile'],
        ['nile'],
      ]);
      expect(r.merged, ['museums', 'nile']);
      expect(r.conflicts, ['1 of 3 picked Museums']);
    });

    test('a member who picked nothing is not counted in "X of N"', () {
      final r = mergeMemberTastes(const [
        ['museums'],
        ['museums', 'nile'],
        <String>[],
      ]);
      expect(r.conflicts, ['1 of 2 picked The Nile']);
    });

    test('one voting member among empty ones gives no conflicts', () {
      final r = mergeMemberTastes(const [
        ['museums'],
        <String>[],
      ]);
      expect(r.merged, ['museums']);
      expect(r.conflicts, isEmpty);
    });

    test('union keeps member order, then each member\'s own order', () {
      final r = mergeMemberTastes(const [
        ['sunsets', 'bazaars'],
        ['museums', 'sunsets'],
        ['nile', 'bazaars', 'temples'],
      ]);
      expect(r.merged, ['sunsets', 'bazaars', 'museums', 'nile', 'temples']);
    });

    test('ties keep first-appearance order', () {
      final r = mergeMemberTastes(const [
        ['temples', 'museums'],
        ['bazaars', 'nile'],
      ]);
      expect(r.conflicts, [
        '1 of 2 picked Temples',
        '1 of 2 picked Museums',
        '1 of 2 picked Bazaars',
      ]);
    });

    test('the most evenly split come first', () {
      // 4 members: museums 2 of 4 (even), nile 1 of 4, bazaars 3 of 4.
      final r = mergeMemberTastes(const [
        ['nile', 'bazaars', 'museums'],
        ['bazaars', 'museums'],
        ['bazaars'],
        ['temples'],
      ]);
      expect(r.conflicts.first, '2 of 4 picked Museums');
      expect(r.conflicts, containsAll(['3 of 4 picked Bazaars', '1 of 4 picked The Nile']));
    });

    test('at most 3 conflicts, keeping the most split', () {
      final r = mergeMemberTastes(const [
        ['museums', 'nile', 'bazaars', 'temples', 'sunsets'],
        ['museums', 'nile', 'bazaars'],
        ['museums', 'nile'],
        ['museums'],
      ]);
      // museums 4/4 is agreed. nile 3, bazaars 2, temples 1, sunsets 1 of 4.
      expect(r.conflicts, [
        '2 of 4 picked Bazaars',
        '3 of 4 picked The Nile',
        '1 of 4 picked Temples',
      ]);
      expect(r.conflicts, hasLength(maxTasteConflicts));
    });

    test('tastes are trimmed, lower-cased and blank ones dropped', () {
      final r = mergeMemberTastes(const [
        [' Museums ', '', 'NILE'],
        ['museums'],
      ]);
      expect(r.merged, ['museums', 'nile']);
      expect(r.conflicts, ['1 of 2 picked The Nile']);
    });

    test('an unknown slug gets a readable label', () {
      expect(tasteLabel('street-food'), 'Street food');
      expect(tasteLabel('rooftop-bars'), 'Rooftop bars');
      final r = mergeMemberTastes(const [
        ['rooftop-bars'],
        ['museums'],
      ]);
      expect(r.conflicts, ['1 of 2 picked Rooftop bars', '1 of 2 picked Museums']);
    });

    test('every catalog slug has a label', () {
      expect(tasteLabels, hasLength(15));
      expect(tasteLabels.values.every((l) => l.isNotEmpty), isTrue);
    });
  });

  group('PlannerService wiring', () {
    test('StubPlannerService.mergeTastes uses the merger', () {
      final planner = StubPlannerService(PlacesRepository(Db(FakeFirebaseFirestore())));
      final r = planner.mergeTastes(const [
        ['museums', 'nile'],
        ['nile'],
      ]);
      expect(r.merged, ['museums', 'nile']);
      expect(r.conflicts, ['1 of 2 picked Museums']);
    });
  });
}
