import 'package:flutter/material.dart';

import '../../../core/models/models.dart';
import '../../../core/widgets/widgets.dart';
import '../data/city_status.dart';
import '../data/egypt_paths.dart';
import 'egypt_map_geometry.dart';
import 'egypt_map_painter.dart';

/// OWNER: Rana Ali. The illustrated Egypt map (docs/MAP_SPEC.md).
///
/// A governorate or a pin can be tapped. The map first animates a zoom into
/// that governorate (~400 ms), then calls [onSelected]. The screen decides what
/// opens: the city hub, or the "Coming soon" sheet. Call [EgyptMapState.resetZoom]
/// to zoom back out afterwards.
///
/// Status comes in as data ([statuses]); this widget has no city lists.
class EgyptMap extends StatefulWidget {
  const EgyptMap({
    super.key,
    required this.cities,
    required this.statuses,
    required this.onSelected,
    this.onTap,
    this.zoomDuration = const Duration(milliseconds: 400),
  });

  final List<City> cities;

  /// cityId -> status. A city that is missing counts as coming soon.
  final Map<String, CityStatus> statuses;

  /// Right away on a tap, before the zoom ("Tap to zoom in" chip goes away).
  final void Function(String cityId)? onTap;

  /// After the zoom has finished.
  final void Function(String cityId) onSelected;
  final Duration zoomDuration;

  @override
  State<EgyptMap> createState() => EgyptMapState();
}

class EgyptMapState extends State<EgyptMap> with SingleTickerProviderStateMixin {
  final TransformationController _transform = TransformationController();
  late final AnimationController _anim = AnimationController(vsync: this, duration: widget.zoomDuration);
  Size _view = Size.zero;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _transform.addListener(_onTransform);
  }

  @override
  void dispose() {
    _transform.removeListener(_onTransform);
    _anim.dispose();
    _transform.dispose();
    super.dispose();
  }

  bool _zoomed = false;
  void _onTransform() {
    final z = _transform.value.getMaxScaleOnAxis() > 1.05;
    if (z != _zoomed) setState(() => _zoomed = z);
  }

  /// Zooms back out to the whole country.
  Future<void> resetZoom() => _animateTo(Matrix4.identity());

  Future<void> _animateTo(Matrix4 end) async {
    final tween = Matrix4Tween(begin: _transform.value, end: end);
    final curved = CurvedAnimation(parent: _anim, curve: Curves.easeInOutCubic);
    void tick() => _transform.value = tween.evaluate(curved);
    curved.addListener(tick);
    try {
      await _anim.forward(from: 0);
    } on TickerCanceled {
      // Disposed mid-zoom.
    } finally {
      curved.removeListener(tick);
      curved.dispose();
    }
  }

  Future<void> _handleTap(Offset scenePoint, List<MapMarker> markers) async {
    if (_busy) return;
    final f = _view.width / egyptMapWidth;
    final zoom = _transform.value.getMaxScaleOnAxis();
    final art = scenePoint / f;
    // 22 logical px around a pin, whatever the zoom, so it is easy to hit.
    final cityId = EgyptMapGeometry.cityIdAt(art, markers, markerRadius: 22 / (f * zoom));
    if (cityId == null) return;
    _busy = true;
    widget.onTap?.call(cityId);
    final (scale, t) = EgyptMapGeometry.zoomTarget(cityId, _view, f);
    await _animateTo(Matrix4.translationValues(t.dx, t.dy, 0)..scaleByDouble(scale, scale, scale, 1));
    _busy = false;
    if (mounted) widget.onSelected(cityId);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final lang = context.lang;
    final markers = EgyptMapGeometry.markers(cities: widget.cities, statuses: widget.statuses, lang: lang);
    final names = {for (final c in widget.cities) c.id: c.name(lang)};
    return LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.maxWidth;
        _view = Size(w, w * egyptMapHeight / egyptMapWidth);
        return Semantics(
          label: l10n.explore_mapSemantics,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(28),
            child: SizedBox(
              width: _view.width,
              height: _view.height,
              child: Stack(
                children: [
                  InteractiveViewer(
                    transformationController: _transform,
                    minScale: 1,
                    maxScale: 8,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTapUp: (d) => _handleTap(d.localPosition, markers),
                      child: CustomPaint(
                        size: _view,
                        painter: EgyptMapPainter(
                          statuses: widget.statuses,
                          markers: markers,
                          names: names,
                          transform: _transform,
                          seaMediterranean: l10n.explore_seaMediterranean,
                          seaRed: l10n.explore_seaRed,
                        ),
                      ),
                    ),
                  ),
                  if (_zoomed)
                    PositionedDirectional(
                      top: 14,
                      start: 14,
                      child: CircleIconButton(
                        icon: Icons.zoom_out_map_rounded,
                        size: 36,
                        onPressed: _busy ? null : resetZoom,
                        semanticLabel: l10n.explore_zoomOut,
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
