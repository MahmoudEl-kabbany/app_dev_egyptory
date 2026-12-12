import '../../../core/models/models.dart';
import '../../album/logic/album_filter.dart';

/// The Egyptures of one city for the Passport (Photos.png, opened from a city
/// thumbnail): every photo I can see that is tagged with a place in the city.
/// Same tabs as a trip album, same rules: Group = shared with a group or
/// everyone, Only me = my private ones.
List<TripPhoto> cityAlbumPhotos(
  AlbumTab tab, {
  required Set<String> cityPlaceIds,
  required List<TripPhoto> shared,
  required List<TripPhoto> mine,
}) {
  bool inCity(TripPhoto p) => p.placeId != null && cityPlaceIds.contains(p.placeId);
  return albumPhotos(tab, shared: shared.where(inCity).toList(), mine: mine.where(inCity).toList());
}

/// "3 travelers": the distinct people who took the photos shown.
int travelerCount(Iterable<TripPhoto> photos) => {for (final p in photos) p.ownerId}.length;
