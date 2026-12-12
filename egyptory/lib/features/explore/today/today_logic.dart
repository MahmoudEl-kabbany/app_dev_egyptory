import 'package:latlong2/latlong.dart';

import '../../../core/firestore/converters.dart';
import '../../../core/models/models.dart';
import '../../../core/services/location_service.dart';

/// OWNER: Rana Ali. The pure rules of "Explore today": the inputs, the moods
/// and where the day starts. No widgets, no Firestore.

/// A traveler farther than this (km, straight line) from every demo city is
/// asked to pick a city instead.
const double todayMaxDistanceKm = 25;

/// The earliest and latest start time (minutes since midnight): 08:00 and 18:00.
const int todayEarliestStart = 8 * 60;
const int todayLatestStart = 18 * 60;

/// The step of the start time control.
const int todayStartStep = 30;

/// Half day and full day, in minutes.
const int halfDayMinutes = 4 * 60;
const int fullDayMinutes = 8 * 60;

/// How many moods can be on at once.
const int maxTodayMoods = 2;

/// The mood chips. Each one stands for some of the app's real taste tags
/// (the 15 of the trip form), which the planner treats like a group's tastes.
enum TodayMood {
  relaxed(['slow-pace', 'sunsets', 'nile']),
  foodie(['street-food', 'bazaars']),
  history(['ancient-history', 'islamic-history', 'coptic-history']),
  photos(['photography', 'sunsets']),
  gems(['hidden-gems']);

  const TodayMood(this.tags);

  final List<String> tags;
}

/// The taste tags of [moods], without repeats, in mood order.
List<String> moodTags(Iterable<TodayMood> moods) => <String>{for (final m in moods) ...m.tags}.toList();

/// The pace of a day: slow when "Slow and relaxed" is on, else medium.
Pace paceFor(Iterable<TodayMood> moods) => moods.contains(TodayMood.relaxed) ? Pace.slow : Pace.medium;

/// "Now" rounded UP to the next half hour, then kept between 08:00 and 18:00.
int defaultTodayStart(DateTime now) {
  final minute = now.hour * 60 + now.minute;
  final rounded = ((minute + todayStartStep - 1) ~/ todayStartStep) * todayStartStep;
  return rounded.clamp(todayEarliestStart, todayLatestStart);
}

/// [minute] moved by [steps] half hours, kept between 08:00 and 18:00.
int stepTodayStart(int minute, int steps) => (minute + steps * todayStartStep).clamp(todayEarliestStart, todayLatestStart);

/// "09:30".
String clockLabel(int minute) {
  final m = minute % (24 * 60);
  return '${(m ~/ 60).toString().padLeft(2, '0')}:${(m % 60).toString().padLeft(2, '0')}';
}

/// What the traveler chose on the input card.
class TodayInputs {
  const TodayInputs({this.budgetMin = halfDayMinutes, required this.startMinute, this.moods = const {}});

  final int budgetMin;
  final int startMinute;
  final Set<TodayMood> moods;

  TodayInputs copyWith({int? budgetMin, int? startMinute, Set<TodayMood>? moods}) =>
      TodayInputs(budgetMin: budgetMin ?? this.budgetMin, startMinute: startMinute ?? this.startMinute, moods: moods ?? this.moods);

  /// [mood] switched on or off; a third mood is refused (the first one is dropped).
  TodayInputs toggled(TodayMood mood) {
    final next = {...moods};
    if (!next.remove(mood)) {
      next.add(mood);
      while (next.length > maxTodayMoods) {
        next.remove(next.first);
      }
    }
    return copyWith(moods: next);
  }
}

/// A city the traveler can start from, with where its centre is.
class TodayCity {
  const TodayCity({required this.id, required this.nameEn, required this.nameAr, required this.center});

  final String id;
  final String nameEn;
  final String nameAr;
  final LatLng center;

  String name(String lang) => lang == 'ar' && nameAr.isNotEmpty ? nameAr : nameEn;

  factory TodayCity.of(City c) => TodayCity(id: c.id, nameEn: c.nameEn, nameAr: c.nameAr, center: latLngFromGeo(c.center));
}

/// The city whose centre is closest to [position], with the distance in
/// metres; null when it is farther than [todayMaxDistanceKm] from every one.
({TodayCity city, double meters})? nearestTodayCity(LatLng position, Iterable<TodayCity> cities) {
  TodayCity? best;
  var bestMeters = double.infinity;
  for (final c in cities) {
    final d = Geo.meters(position, c.center);
    if (d < bestMeters) {
      best = c;
      bestMeters = d;
    }
  }
  if (best == null || bestMeters > todayMaxDistanceKm * 1000) return null;
  return (city: best, meters: bestMeters);
}

/// Where the day starts.
class TodayStart {
  const TodayStart({required this.point, required this.fromHere, this.simulated = false});

  final LatLng point;

  /// True when [point] is the traveler's position; false when it is the city's centre.
  final bool fromHere;
  final bool simulated;
}

/// The start of a day in [city]: [position] when it is within
/// [todayMaxDistanceKm] of the city's centre, else the centre.
TodayStart startFor({required TodayCity city, LatLng? position, bool simulated = false}) {
  if (position != null && Geo.meters(position, city.center) <= todayMaxDistanceKm * 1000) {
    return TodayStart(point: position, fromHere: true, simulated: simulated);
  }
  return TodayStart(point: city.center, fromHere: false);
}

/// An in-memory trip for one day today (never saved): it only carries the
/// city, the day, the pace and no premium flag into the planner.
Trip todayTrip({required String cityId, required DateTime now, required Iterable<TodayMood> moods}) => Trip(
      id: 'explore-today',
      cityId: cityId,
      title: 'Explore today',
      startDate: DateTime(now.year, now.month, now.day),
      organizerId: '',
      mergedTastes: moodTags(moods),
      pace: paceFor(moods),
    );
