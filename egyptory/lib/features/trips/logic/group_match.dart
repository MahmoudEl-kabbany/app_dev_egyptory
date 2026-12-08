import '../../../core/models/models.dart';

/// "Group match · 82%" on the live plan (GroupPlan wireframe), computed in
/// code: for each member who picked tastes, the share of their tastes that
/// the day's stops cover (a stop covers a taste when its place has that tag),
/// then the average over those members. Null when nobody picked tastes or the
/// day has no known places, so the badge can be hidden instead of guessed.
int? groupMatchPercent(List<List<String>> memberTastes, Iterable<Place?> dayPlaces) {
  final covered = <String>{for (final p in dayPlaces) ...?p?.tags};
  if (covered.isEmpty) return null;
  final scores = [
    for (final tastes in memberTastes)
      if (tastes.isNotEmpty) tastes.where(covered.contains).length / tastes.length,
  ];
  if (scores.isEmpty) return null;
  return (scores.reduce((a, b) => a + b) / scores.length * 100).round();
}
