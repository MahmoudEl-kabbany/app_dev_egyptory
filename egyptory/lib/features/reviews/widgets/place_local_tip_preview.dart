import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/models/models.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/widgets.dart';
import '../../explore/data/places_repository.dart';
import '../data/review_repository.dart';

class PlaceLocalTipPreview extends StatefulWidget {
  const PlaceLocalTipPreview({super.key, required this.placeId, this.showAll = false});
  final String placeId;
  final bool showAll;
  @override
  State<PlaceLocalTipPreview> createState() => _PlaceLocalTipPreviewState();
}

class _PlaceLocalTipPreviewState extends State<PlaceLocalTipPreview> {
  late final _tips = context.read<ReviewRepository>().watchTips(widget.placeId);
  final Map<String, Future<City?>> _cities = {};
  @override
  Widget build(BuildContext context) => StreamBuilder<List<Tip>>(
    stream: _tips,
    builder: (context, snapshot) {
      final localTips = (snapshot.data ?? const <Tip>[]).where((tip) => tip.isLocal);
      if (localTips.isEmpty) return const SizedBox.shrink();
      if (!widget.showAll) return _card(localTips.first);
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionTitle(context.l10n.reviews_tips),
          for (final tip in localTips)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: _card(tip),
            ),
        ],
      );
    },
  );

  Widget _card(Tip tip) => AppCard(
    tone: AppCardTone.highlight,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(child: Text(tip.authorName)),
            FutureBuilder<City?>(
              future: _cities.putIfAbsent(tip.cityId, () => context.read<PlacesRepository>().getCity(tip.cityId)),
              builder: (_, city) => LocalBadge(city: city.data?.nameEn),
            ),
          ],
        ),
        Text(tip.text),
      ],
    ),
  );
}
