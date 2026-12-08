import '../../../core/models/models.dart';

/// The three album tabs (Fig. 12).
enum AlbumTab { all, group, onlyMe }

/// Builds a tab's photos from the two streams the rules allow:
///  * [shared]: group/everyone photos of the trip (PhotoRepository.watchTripPhotos)
///  * [mine]: every photo I took on the trip, any visibility (watchMyPhotos)
///
/// All = both, without duplicates. Group = shared. Only me = my private ones.
/// Newest first; a photo still being written (no createdAt yet) counts as newest.
List<TripPhoto> albumPhotos(AlbumTab tab, {required List<TripPhoto> shared, required List<TripPhoto> mine}) {
  final list = switch (tab) {
    AlbumTab.all => {
      for (final p in [...shared, ...mine]) p.id: p,
    }.values.toList(),
    AlbumTab.group => [...shared],
    AlbumTab.onlyMe => mine.where((p) => p.visibility == PhotoVisibility.onlyMe).toList(),
  };
  final far = DateTime(9999);
  return list..sort((a, b) => (b.createdAt ?? far).compareTo(a.createdAt ?? far));
}
