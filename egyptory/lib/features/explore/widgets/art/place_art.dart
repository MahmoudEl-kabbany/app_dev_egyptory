import 'package:flutter/widgets.dart';

import 'kind_scenes.dart';
import 'landmarks.dart';
import 'poster_art_kind.dart';
import 'scene_kit.dart';

/// OWNER: Rana Ali. A flat illustrated scene that fills whatever box it is
/// given: a 64px circle, a 130px card poster, a city poster or a page header.
///
/// [PlaceArt.new] draws a kind's scene (the theme circles, and the fallback
/// of a place with no photo); [PlaceArt.landmark] draws one of the two city
/// poster landmarks (Giza, Qena).
class PlaceArt extends StatelessWidget {
  const PlaceArt(this.kind, {super.key}) : landmarkId = null;

  /// The landmark drawing of [placeId] (it must be in [landmarks]).
  const PlaceArt.landmark(String placeId, this.kind, {super.key}) : landmarkId = placeId;

  /// The scene used when there is no landmark (and what kind of place it is).
  final PosterArtKind kind;

  /// The place id whose landmark is drawn, or null for the kind's scene.
  final String? landmarkId;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
        child: CustomPaint(painter: PlaceArtPainter(kind, landmarkId: landmarkId), child: const SizedBox.expand()),
      );
}

/// Paints a landmark, or a [PosterArtKind] scene.
class PlaceArtPainter extends CustomPainter {
  PlaceArtPainter(this.kind, {this.landmarkId});

  final PosterArtKind kind;
  final String? landmarkId;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final box = Offset.zero & size;
    canvas.save();
    canvas.clipRect(box);
    final kit = SceneKit(canvas, box);
    final draw = landmarkId == null ? null : landmarks[landmarkId];
    if (draw != null) {
      draw(kit);
    } else {
      drawKindScene(kit, kind);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(PlaceArtPainter old) => old.kind != kind || old.landmarkId != landmarkId;
}
