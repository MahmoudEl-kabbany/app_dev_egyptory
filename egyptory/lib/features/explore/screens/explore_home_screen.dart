import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';

import '../../../core/firestore/converters.dart';
import '../../../core/models/models.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/widgets.dart';
import '../data/places_repository.dart';

/// OWNER: Rana Ali. Egypt map home (Fig. 1). STARTER: a real OpenStreetMap
/// of Egypt with a marker per city from Firestore; tapping a city opens its
/// hub. TODO(rana): illustrated map style, gold for unlocked cities
/// (CheckInService.watchUnlockedCityIds), "X of 27 explored", featured
/// posters strip.
class ExploreHomeScreen extends StatelessWidget {
  const ExploreHomeScreen({super.key});

  static const _egyptCenter = LatLng(26.8, 30.8);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.md, AppSpacing.md, AppSpacing.sm),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const PosterTitle('Egyptory', size: 22, color: AppColors.lapisBlue),
                  PosterTitle(l10n.explore_title),
                ],
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadius.card),
                  child: StreamBuilder<List<City>>(
                    stream: context.read<PlacesRepository>().watchCities(),
                    builder: (context, snap) {
                      final cities = snap.data ?? const <City>[];
                      return FlutterMap(
                        options: const MapOptions(
                          initialCenter: _egyptCenter,
                          initialZoom: 5.3,
                          minZoom: 4.5,
                          backgroundColor: AppColors.lapisTint,
                        ),
                        children: [
                          TileLayer(
                            urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                            userAgentPackageName: 'com.egyptory.app',
                          ),
                          MarkerLayer(markers: [
                            for (final c in cities)
                              Marker(
                                point: latLngFromGeo(c.center),
                                width: 90,
                                height: 44,
                                child: GestureDetector(
                                  onTap: () => context.push(AppRoutes.city(c.id)),
                                  child: Column(
                                    children: [
                                      const Icon(Icons.location_on, color: AppColors.nileNavy, size: 24),
                                      Text(c.name(context.lang),
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.nileNavy)),
                                    ],
                                  ),
                                ),
                              ),
                          ]),
                          if (snap.hasData && cities.isEmpty)
                            const Center(child: Pill('No cities yet: run the seed script', background: AppColors.goldTint)),
                          SimpleAttributionLayer(builder: (_) => const Text('© OpenStreetMap contributors')),
                        ],
                      );
                    },
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Text(l10n.explore_tapCity, style: Theme.of(context).textTheme.bodySmall),
            ),
          ],
        ),
      ),
    );
  }
}
