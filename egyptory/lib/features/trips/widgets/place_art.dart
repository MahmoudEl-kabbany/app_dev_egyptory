import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/widgets.dart';

import '../../../core/firestore/converters.dart';
import '../../../core/models/models.dart';
import '../../../core/services/location_service.dart';
import '../../../core/widgets/widgets.dart';
import '../../explore/data/poster_looks.dart';
import '../../explore/widgets/art/poster_art_kind.dart';
import '../../planner/route_optimizer.dart' show taxiWalkThresholdMin;

/// The illustrated scene for a place when it has no photo: temples and old
/// monuments get columns, the Nile / sunsets / boats get the felucca, Cairo
/// and Giza places the pyramids night. Plain code, so every stop has a poster.
PosterArtStyle artForPlace(Place? place, {String? cityId}) {
  if (place == null) return artForCity(cityId);
  final tags = place.tags.toSet();
  if (tags.contains('nile') || tags.contains('sunsets') || place.type == PlaceType.nature) return PosterArtStyle.nile;
  if (place.type == PlaceType.viewpoint) return PosterArtStyle.nile;
  if (place.type == PlaceType.temple || tags.contains('temples')) return PosterArtStyle.temple;
  return artForCity(place.cityId);
}

/// A city's poster scene, from Rana's poster looks (Luxor columns, Cairo
/// pyramids, Aswan Nile, ...).
PosterArtStyle artForCity(String? cityId) {
  final look = posterLooks[cityId] ?? defaultPosterLook;
  // Cities with a landmark drawing (Giza, Qena) have no shared scene: use
  // the closest one (Rana's landmark drawings live in her explore widgets).
  return look.art ?? (look.landmarkKind == PosterArtKind.temple ? PosterArtStyle.temple : PosterArtStyle.pyramids);
}

/// The place's photo, when it has one.
ImageProvider? imageForPlace(Place? place) {
  final url = place?.imageUrl;
  return url == null || url.isEmpty ? null : CachedNetworkImageProvider(url);
}

/// Was the leg into [to] a taxi hop? The planner takes a taxi when walking
/// would take longer than [taxiWalkThresholdMin] (Rana's rule) and then stores
/// taxi minutes in `walkMinFromPrev`. Taxi minutes are far shorter than
/// walking the same leg, so a leg planned in under 3/4 of the straight-line
/// walking time (itself an underestimate of the road) can only be a taxi.
bool isTaxiLeg(Place? from, Place? to, int? minutes) {
  if (from == null || to == null || minutes == null) return false;
  final walk = Geo.walkMinutes(latLngFromGeo(from.location), latLngFromGeo(to.location));
  return walk > taxiWalkThresholdMin || minutes < walk * 0.75;
}

/// "3 h", "1 h 30", "45 min".
String durationLabel(int minutes) {
  if (minutes < 60) return '$minutes min';
  final h = minutes ~/ 60, m = minutes % 60;
  return m == 0 ? '$h h' : '$h h ${m.toString().padLeft(2, '0')}';
}

/// Makes a whole [PosterCard] tappable. The kit's card puts its footer above
/// its tap area, so taps on the footer (the title, where people tap) were
/// lost; an outer detector catches them. Taps on the art still go to the
/// card's own ripple, and buttons inside the footer still win their own taps.
/// TODO(rana): fix in PosterCard, then drop this.
class TappablePoster extends StatelessWidget {
  const TappablePoster({super.key, required this.onTap, this.onLongPress, required this.child});
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final Widget child;

  @override
  Widget build(BuildContext context) => onTap == null && onLongPress == null
      ? child
      : GestureDetector(onTap: onTap, onLongPress: onLongPress, child: child);
}
