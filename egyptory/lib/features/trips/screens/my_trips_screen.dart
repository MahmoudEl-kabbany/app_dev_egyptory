import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/models/models.dart';
import '../../../core/router/routes.dart';
import '../../../core/state/session_state.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/widgets.dart';
import '../../explore/data/places_repository.dart';
import '../data/trip_repository.dart';
import '../widgets/trip_widgets.dart';

/// "Your trips" tab: upcoming and past trips + entry points to plan / join.
class MyTripsScreen extends StatelessWidget {
  const MyTripsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final uid = context.watch<SessionState>().uid;
    if (uid == null) return const Scaffold(body: LoadingView());
    return Scaffold(
      body: SafeArea(
        child: StreamBuilder<List<City>>(
          stream: context.read<PlacesRepository>().watchCities(),
          builder: (context, citySnap) {
            final cityName = {for (final c in citySnap.data ?? const <City>[]) c.id: c.name(context.lang)};
            return StreamBuilder<List<Trip>>(
              stream: context.read<TripRepository>().watchMyTrips(uid),
              builder: (context, snap) {
                final today = DateUtils.dateOnly(DateTime.now());
                final trips = snap.data ?? const <Trip>[];
                final upcoming = trips
                    .where((t) => t.status != TripStatus.completed && !t.endDate.isBefore(today))
                    .toList()
                  ..sort((a, b) => a.startDate.compareTo(b.startDate));
                final past = trips.where((t) => !upcoming.contains(t)).toList();
                return ListView(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  children: [
                    PosterTitle(l10n.trips_title),
                    const SizedBox(height: AppSpacing.md),
                    FilledButton.icon(
                      onPressed: () => context.push(AppRoutes.newTrip()),
                      icon: const Icon(Icons.add),
                      label: Text(l10n.trips_new),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Row(children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => context.push(AppRoutes.joinByCode),
                          child: Text(l10n.trips_joinByCode, textAlign: TextAlign.center),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => context.push(AppRoutes.publicPlans),
                          child: Text(l10n.trips_joinPublic, textAlign: TextAlign.center),
                        ),
                      ),
                    ]),
                    const SizedBox(height: AppSpacing.md),
                    if (snap.hasError) ErrorView(error: snap.error),
                    if (!snap.hasData && !snap.hasError) const Padding(padding: EdgeInsets.all(AppSpacing.xl), child: LoadingView()),
                    if (snap.hasData && trips.isEmpty) EmptyState(message: l10n.trips_empty, icon: Icons.route_outlined),
                    if (upcoming.isNotEmpty) SectionTitle(l10n.trips_upcoming),
                    for (final t in upcoming) _card(context, t, cityName),
                    if (past.isNotEmpty) SectionTitle(l10n.trips_past),
                    for (final t in past) _card(context, t, cityName),
                  ],
                );
              },
            );
          },
        ),
      ),
    );
  }

  Widget _card(BuildContext context, Trip t, Map<String, String> cityName) => Padding(
        padding: const EdgeInsets.only(bottom: AppSpacing.md),
        child: TripCard(
          trip: t,
          cityName: cityName[t.cityId] ?? t.cityId,
          onTap: () => context.push(AppRoutes.trip(t.id)),
        ),
      );
}
