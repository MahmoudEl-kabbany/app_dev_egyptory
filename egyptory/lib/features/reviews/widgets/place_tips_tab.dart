import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/models/models.dart';
import '../../../core/state/session_state.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/widgets.dart';
import '../../explore/data/places_repository.dart';
import '../../profile/widgets/profile_avatar.dart';
import '../../safety/widgets/report_flow.dart';
import '../data/review_repository.dart';
import 'review_composer.dart';

class PlaceTipsTab extends StatefulWidget {
  const PlaceTipsTab({super.key, required this.placeId});
  final String placeId;
  @override
  State<PlaceTipsTab> createState() => _PlaceTipsTabState();
}

class _PlaceTipsTabState extends State<PlaceTipsTab> {
  late Stream<List<Tip>> _tips = context.read<ReviewRepository>().watchTips(widget.placeId);
  late final _places = context.read<PlacesRepository>();
  late Future<Place?> _place = _places.getPlace(widget.placeId);
  late Future<City?> _city = _place.then((place) => place == null ? null : _places.getCity(place.cityId));
  @override
  void didUpdateWidget(covariant PlaceTipsTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.placeId != widget.placeId) {
      _tips = context.read<ReviewRepository>().watchTips(widget.placeId);
      _place = _places.getPlace(widget.placeId);
      _city = _place.then((place) => place == null ? null : _places.getCity(place.cityId));
    }
  }

  @override
  Widget build(BuildContext context) => StreamBuilder<List<Tip>>(
    stream: _tips,
    builder: (context, snapshot) => asyncView(
      snapshot,
      (tips) => ListView(
        padding: const EdgeInsets.all(AppSpacing.screen),
        children: [
          FutureBuilder(
            future: _place,
            builder: (context, place) => AppButton(
              context.l10n.reviews_addTip,
              variant: AppButtonVariant.outline,
              onPressed: place.data == null
                  ? null
                  : () => showModalBottomSheet<void>(
                      context: context,
                      isScrollControlled: true,
                      builder: (_) => ReviewComposer(place: place.data!, tip: true),
                    ),
            ),
          ),
          for (final tip in tips)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
              child: AppCard(
                tone: tip.isLocal ? AppCardTone.highlight : AppCardTone.outline,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        PublicProfileAvatar(uid: tip.authorId, fallbackName: tip.authorName),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(child: Text(tip.authorName)),
                        if (context.read<SessionState>().uid case final String uid when uid != tip.authorId)
                          IconButton(
                            tooltip: context.l10n.safety_report,
                            icon: const Icon(Icons.flag_outlined),
                            onPressed: () => showReportFlow(
                              context,
                              reporterUid: uid,
                              targetType: ReportTargetType.tip,
                              targetId: tip.id,
                            ),
                          ),
                        if (tip.isLocal)
                          FutureBuilder(
                            future: _city,
                            builder: (_, city) => LocalBadge(city: city.data?.nameEn),
                          ),
                      ],
                    ),
                    Text(tip.text),
                  ],
                ),
              ),
            ),
          if (tips.isEmpty) const EmptyState(icon: Icons.tips_and_updates_outlined),
        ],
      ),
    ),
  );
}
