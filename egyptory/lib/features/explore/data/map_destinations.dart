import 'package:flutter/painting.dart';

/// OWNER: Rana Ali. Curated map content (docs/MAP_SPEC.md, "Destination
/// markers" and "Labels"). This is presentation data, not city status: which
/// city is explored / available / coming soon always comes from Firestore
/// (see city_status.dart). Adding a destination is one line here.

/// Where a label sits next to its marker, in artboard px, and how it is aligned.
class MapLabelSpot {
  const MapLabelSpot(this.dx, this.dy, [this.align = TextAlign.start]);
  final double dx;
  final double dy;
  final TextAlign align;
}

/// A muted "coming soon" destination (display-only dot and label). Tapping it
/// behaves like tapping its governorate [cityId].
class MapDestination {
  const MapDestination(this.name, this.lat, this.lng, this.cityId, this.label);

  /// Place name as drawn on the map (a proper noun, so not in the ARB).
  final String name;
  final double lat;
  final double lng;

  /// Governorate the destination belongs to (Siwa is in Matrouh, Hurghada and
  /// Marsa Alam are in the Red Sea).
  final String cityId;
  final MapLabelSpot label;
}

const List<MapDestination> mapDestinations = [
  MapDestination('Marsa Matruh', 31.350, 27.242, 'matrouh', MapLabelSpot(0, 18, TextAlign.center)),
  MapDestination('Siwa', 29.202, 25.521, 'matrouh', MapLabelSpot(10, 4)),
  MapDestination('Port Said', 31.269, 32.299, 'port-said', MapLabelSpot(2, 18, TextAlign.center)),
  MapDestination('Fayoum', 29.309, 30.841, 'faiyum', MapLabelSpot(-8, 16, TextAlign.end)),
  MapDestination('Hurghada', 27.262, 33.801, 'red-sea', MapLabelSpot(-10, 4, TextAlign.end)),
  MapDestination('Sharm', 27.909, 34.331, 'south-sinai', MapLabelSpot(-9, -6, TextAlign.end)),
  MapDestination('Marsa Alam', 25.071, 34.901, 'red-sea', MapLabelSpot(-10, 4, TextAlign.end)),
];

/// Marker and label tuning for an AVAILABLE city. Everything is optional: a
/// city without an entry is drawn at its `center` with the label to the right.
class MapCityStyle {
  const MapCityStyle({this.label = const MapLabelSpot(12, 4), this.lat, this.lng, this.nameOverride});

  final MapLabelSpot label;

  /// Moves the marker off the city centre so close neighbours do not overlap
  /// (Cairo and Giza are 3 px apart at the centre).
  final double? lat;
  final double? lng;

  /// Label text when it should differ from the city name ("Luxor · Qena": the
  /// Luxor sliver is tiny, so the label names the governorate around it too).
  final String? nameOverride;
}

const Map<String, MapCityStyle> mapCityStyles = {
  'alexandria': MapCityStyle(label: MapLabelSpot(-9, -12, TextAlign.end)),
  'cairo': MapCityStyle(label: MapLabelSpot(13, -8), lat: 30.100, lng: 31.302),
  'giza': MapCityStyle(label: MapLabelSpot(-10, 3, TextAlign.end), lat: 29.859, lng: 30.929),
  'luxor': MapCityStyle(label: MapLabelSpot(12, 4), nameOverride: 'Luxor · Qena'),
  'aswan': MapCityStyle(label: MapLabelSpot(12, 4)),
};
