import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/models/models.dart';
import '../../../core/widgets/widgets.dart';
import '../../explore/data/places_repository.dart';
import '../data/review_repository.dart';

class PlaceLocalTipPreview extends StatefulWidget {
  const PlaceLocalTipPreview({super.key, required this.placeId});
  final String placeId;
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
      final tip = snapshot.data?.where((tip) => tip.isLocal).firstOrNull;
      if (tip == null) return const SizedBox.shrink();
      return AppCard(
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
    },
  );
}
