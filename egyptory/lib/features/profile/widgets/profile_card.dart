import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/models/models.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/widgets.dart';
import '../../explore/data/places_repository.dart';
import '../data/profile_codes.dart';
import '../data/profile_repository.dart';

/// CONTRACT, provided by Mahmoud Magdy.
/// Consumed by Mahmoud Ashraf on the join-requests screen (Fig. 8) and
/// anywhere a trip mate is shown.
///
/// Shows ONLY what the user chose to share (it reads `publicProfiles`).
/// STARTER version: name, avatar, shared details, trip-mate rating.
/// TODO(magdy): stats row (plans joined, cities explored), recent trip-mate
/// reviews, block/report menu.
///
/// ```dart
/// ProfileCard(uid: request.requesterId, trailing: Text('86%'))
/// ```
class ProfileCard extends StatelessWidget {
  const ProfileCard({super.key, required this.uid, this.trailing, this.onTap});

  final String uid;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<PublicProfile?>(
      key: ValueKey(uid),
      stream: context.read<ProfileRepository>().watchPublicProfile(uid),
      builder: (context, snap) {
        final p = snap.data;
        final details = [
          if (p?.gender == Gender.female) context.l10n.profile_female,
          if (p?.gender == Gender.male) context.l10n.profile_male,
          if (p?.age != null) '${p!.age}',
          if (p?.nationality != null) countryName(p!.nationality!),
          for (final code in p?.languages ?? <String>[]) profileLanguages[code] ?? code,
        ];
        return Card(
          child: InkWell(
            borderRadius: BorderRadius.circular(AppRadius.card),
            onTap: onTap ?? () => context.push(AppRoutes.userProfile(uid)),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 24,
                    backgroundColor: AppColors.nileNavy,
                    foregroundImage: p?.photoUrl == null ? null : NetworkImage(p!.photoUrl!),
                    child: Text(
                      (p?.displayName.isNotEmpty ?? false) ? p!.displayName.characters.first.toUpperCase() : '?',
                      style: const TextStyle(color: AppColors.white, fontWeight: FontWeight.w700),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(p?.displayName ?? '…', style: Theme.of(context).textTheme.titleMedium),
                        if (details.isNotEmpty) Text(details.join(' · '), style: Theme.of(context).textTheme.bodySmall),
                        if (p?.homeCityId case final String cityId) _HomeCity(key: ValueKey(cityId), cityId: cityId),
                        if (p != null && p.tripMateRating.count > 0)
                          Row(
                            children: [
                              RatingStars(rating: p.tripMateRating.avg, size: 14),
                              Text(' ${p.tripMateRating.avg.toStringAsFixed(1)}'),
                            ],
                          ),
                      ],
                    ),
                  ),
                  ?trailing,
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _HomeCity extends StatefulWidget {
  const _HomeCity({super.key, required this.cityId});
  final String cityId;

  @override
  State<_HomeCity> createState() => _HomeCityState();
}

class _HomeCityState extends State<_HomeCity> {
  late final _city = context.read<PlacesRepository>().getCity(widget.cityId);

  @override
  Widget build(BuildContext context) => FutureBuilder<City?>(
    future: _city,
    builder: (context, snapshot) {
      final name = snapshot.data?.nameEn;
      return name == null ? const SizedBox.shrink() : Text(name, style: Theme.of(context).textTheme.bodySmall);
    },
  );
}
