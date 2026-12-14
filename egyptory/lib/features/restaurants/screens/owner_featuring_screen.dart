import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/firestore/db.dart';
import '../../../core/models/models.dart';
import '../../../core/state/session_state.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/widgets.dart';
import '../data/restaurant_repository.dart';
import '../widgets/owner_header.dart';

class OwnerFeaturingScreen extends StatefulWidget {
  const OwnerFeaturingScreen({super.key});

  @override
  State<OwnerFeaturingScreen> createState() => _OwnerFeaturingScreenState();
}

class _OwnerFeaturingScreenState extends State<OwnerFeaturingScreen> {
  String? _restaurantId;
  int _periodDays = 7;
  final Set<MealSlot> _slots = {MealSlot.lunch, MealSlot.dinner};
  bool _familyTrips = false;
  bool _sending = false;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      bottom: false,
      child: Column(
        children: [
          Expanded(
            child: StreamBuilder<List<Restaurant>>(
              stream: context.read<RestaurantRepository>().watchOwnedBy(
                context.watch<SessionState>().uid ?? '',
              ),
              builder: (context, snapshot) {
                if (snapshot.hasError) return ErrorView(error: snapshot.error);
                if (!snapshot.hasData) return const LoadingView();
                final restaurants = snapshot.data!;
                if (restaurants.isEmpty) {
                  return Column(
                    children: [
                      OwnerHeader(title: context.l10n.owner_featuredTitle),
                      Expanded(
                        child: EmptyState(
                          message: context.l10n.owner_featuredNoRestaurant,
                          icon: Icons.campaign_outlined,
                        ),
                      ),
                    ],
                  );
                }
                final restaurant =
                    restaurants
                        .where((item) => item.id == _restaurantId)
                        .firstOrNull ??
                    restaurants.first;
                _restaurantId = restaurant.id;
                return Column(
                  children: [
                    StreamBuilder(
                      stream: context
                          .read<Db>()
                          .cities
                          .doc(restaurant.cityId)
                          .snapshots(),
                      builder: (context, city) => OwnerHeader(
                        title: restaurant.nameEn,
                        bottom: Wrap(
                          spacing: AppSpacing.xs,
                          runSpacing: AppSpacing.xs,
                          children: [
                            Pill(
                              context.l10n.owner_businessOwner,
                              background: AppColors.sunGold,
                            ),
                            if (city.data?.data() case final item?)
                              Pill(item.nameEn, background: AppColors.white),
                          ],
                        ),
                      ),
                    ),
                    if (restaurants.length > 1)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(
                          AppSpacing.screen,
                          AppSpacing.md,
                          AppSpacing.screen,
                          0,
                        ),
                        child: DropdownButtonFormField<String>(
                          key: ValueKey(restaurant.id),
                          initialValue: restaurant.id,
                          decoration: InputDecoration(
                            labelText: context.l10n.owner_listingSelect,
                          ),
                          items: [
                            for (final item in restaurants)
                              DropdownMenuItem(
                                value: item.id,
                                child: Text(item.nameEn),
                              ),
                          ],
                          onChanged: _sending
                              ? null
                              : (id) => setState(() {
                                  _restaurantId = id;
                                  _familyTrips = false;
                                }),
                        ),
                      ),
                    Expanded(
                      child: StreamBuilder<List<FeaturingRequest>>(
                        key: ValueKey(restaurant.id),
                        stream: context
                            .read<RestaurantRepository>()
                            .watchFeaturingRequests(restaurant.id),
                        builder: (context, requestsSnapshot) {
                          if (requestsSnapshot.hasError) {
                            return ErrorView(error: requestsSnapshot.error);
                          }
                          if (!requestsSnapshot.hasData) {
                            return const LoadingView();
                          }
                          return _FeaturingContent(
                            restaurant: restaurant,
                            requests: requestsSnapshot.data!,
                            periodDays: _periodDays,
                            slots: _slots,
                            familyTrips:
                                restaurant.familyFriendly && _familyTrips,
                            sending: _sending,
                            onPeriodChanged: (value) =>
                                setState(() => _periodDays = value),
                            onSlotChanged: (slot) => setState(() {
                              if (!_slots.add(slot)) _slots.remove(slot);
                            }),
                            onFamilyChanged: (value) =>
                                setState(() => _familyTrips = value),
                            onRequest: () => _request(restaurant),
                          );
                        },
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    ),
  );

  Future<void> _request(Restaurant restaurant) async {
    if (_slots.isEmpty || _sending) return;
    setState(() => _sending = true);
    final messenger = ScaffoldMessenger.of(context);
    try {
      final requestId = context
          .read<Db>()
          .featuringRequests(restaurant.id)
          .doc()
          .id;
      await context.read<RestaurantRepository>().requestFeaturing(
        FeaturingRequest(
          id: requestId,
          restaurantId: restaurant.id,
          ownerId: context.read<SessionState>().uid!,
          periodDays: _periodDays,
          slots: _slots.toList(),
          familyTrips: restaurant.familyFriendly && _familyTrips,
        ),
      );
      if (mounted) {
        messenger.showSnackBar(
          SnackBar(content: Text(context.l10n.owner_featuredRequestSent)),
        );
      }
    } catch (error) {
      if (mounted) showErrorSnackBar(messenger, error);
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }
}

class _FeaturingContent extends StatelessWidget {
  const _FeaturingContent({
    required this.restaurant,
    required this.requests,
    required this.periodDays,
    required this.slots,
    required this.familyTrips,
    required this.sending,
    required this.onPeriodChanged,
    required this.onSlotChanged,
    required this.onFamilyChanged,
    required this.onRequest,
  });

  final Restaurant restaurant;
  final List<FeaturingRequest> requests;
  final int periodDays;
  final Set<MealSlot> slots;
  final bool familyTrips;
  final bool sending;
  final ValueChanged<int> onPeriodChanged;
  final ValueChanged<MealSlot> onSlotChanged;
  final ValueChanged<bool> onFamilyChanged;
  final VoidCallback onRequest;

  @override
  Widget build(BuildContext context) {
    final newest = requests.firstOrNull;
    final pending =
        restaurant.pendingFeaturingRequestId != null ||
        newest?.status == FeaturingStatus.pending;
    final active = restaurant.isFeaturedNow;
    final expired = !active && newest?.status == FeaturingStatus.expired;
    final rejected =
        !pending && !active && newest?.status == FeaturingStatus.rejected;
    final disabled = pending || active || sending || slots.isEmpty;
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.screen),
      children: [
        Container(
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: AppColors.nileNavy,
            borderRadius: BorderRadius.circular(AppRadius.card),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      active
                          ? context.l10n.owner_featuredActive
                          : context.l10n.owner_featuredTitle,
                      style: Theme.of(context).textTheme.titleLarge
                          ?.copyWith(color: AppColors.white),
                    ),
                  ),
                  if (active)
                    Pill(
                      context.l10n.owner_featuredLive,
                      background: AppColors.sunGold,
                    ),
                ],
              ),
              if (restaurant.featuredUntil case final until? when active)
                Text(
                  context.l10n.owner_featuredUntil(
                    MaterialLocalizations.of(context).formatMediumDate(until),
                  ),
                  style: const TextStyle(color: AppColors.skyTint),
                ),
              const SizedBox(height: AppSpacing.sm),
              Row(
                children: [
                  Expanded(
                    child: _Stat(
                      context.l10n.owner_featuredPlans,
                      '${restaurant.plansThisWeek}',
                    ),
                  ),
                  Expanded(
                    child: _Stat(
                      context.l10n.owner_featuredPageTaps,
                      '${restaurant.pageTaps}',
                    ),
                  ),
                  Expanded(
                    child: _Stat(
                      context.l10n.owner_featuredRating,
                      restaurant.ratingAvg.toStringAsFixed(1),
                    ),
                  ),
                ],
              ),
              if (pending) ...[
                const SizedBox(height: AppSpacing.sm),
                Pill(
                  context.l10n.owner_featuredPending,
                  background: AppColors.skyTint,
                ),
              ],
              if (expired) ...[
                const SizedBox(height: AppSpacing.sm),
                Pill(
                  context.l10n.owner_featuredExpired,
                  background: AppColors.skyTint,
                ),
              ],
              if (rejected) ...[
                const SizedBox(height: AppSpacing.sm),
                Pill(
                  context.l10n.owner_featuredRejected,
                  background: AppColors.skyTint,
                ),
              ],
            ],
          ),
        ),
        SectionTitle(context.l10n.owner_featuredPeriod),
        Wrap(
          spacing: AppSpacing.xs,
          children: [
            _periodChip(context, 7, context.l10n.owner_featuredWeek),
            _periodChip(context, 30, context.l10n.owner_featuredMonth),
            _periodChip(context, 90, context.l10n.owner_featuredThreeMonths),
          ],
        ),
        SectionTitle(context.l10n.owner_featuredSlots),
        Wrap(
          spacing: AppSpacing.xs,
          children: [
            TagChip(
              label: context.l10n.owner_featuredLunch,
              selected: slots.contains(MealSlot.lunch),
              onTap: () => onSlotChanged(MealSlot.lunch),
            ),
            TagChip(
              label: context.l10n.owner_featuredDinner,
              selected: slots.contains(MealSlot.dinner),
              onTap: () => onSlotChanged(MealSlot.dinner),
            ),
            TagChip(
              label: context.l10n.owner_featuredFamilyTrips,
              selected: familyTrips,
              onTap: restaurant.familyFriendly
                  ? () => onFamilyChanged(!familyTrips)
                  : null,
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        AiCallout(text: context.l10n.owner_featuredCallout),
        const SizedBox(height: AppSpacing.lg),
        AppButton(
          context.l10n.owner_featuredRequest,
          onPressed: disabled ? null : onRequest,
          loading: sending,
        ),
      ],
    );
  }

  Widget _periodChip(BuildContext context, int days, String label) => TagChip(
    label: label,
    selected: periodDays == days,
    onTap: () => onPeriodChanged(days),
  );
}

class _Stat extends StatelessWidget {
  const _Stat(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Text(
        value,
        style: Theme.of(context).textTheme.titleLarge
            ?.copyWith(color: AppColors.sunGold),
      ),
      Text(
        label,
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.bodySmall
            ?.copyWith(color: AppColors.skyTint),
      ),
    ],
  );
}
