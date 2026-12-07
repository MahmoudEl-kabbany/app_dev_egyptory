import 'package:flutter/material.dart';

import '../../../core/models/models.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/widgets.dart';
import '../logic/vote_tally.dart';
import 'place_art.dart';

/// One stop of the live plan (GroupPlan wireframe): a poster card with the
/// place's art, who boosted or proposed it, and a navy footer with the name,
/// "09:00 · 3 h · voted 4 of 4" and Boost / Veto.
class StopCard extends StatelessWidget {
  const StopCard({
    super.key,
    required this.stop,
    required this.votes,
    required this.memberCount,
    this.place,
    this.proposerName,
    this.boosterName,
    this.onBoost,
    this.onVeto,
    this.onRemove,
    this.onTap,
    this.dragHandle,
  });

  final Stop stop;
  final Place? place;
  final StopVotes votes;
  final int memberCount;

  /// Who proposed it (null = the AI planner).
  final String? proposerName;

  /// The first member who boosted it, shown instead of the proposer.
  final String? boosterName;
  final VoidCallback? onBoost;
  final VoidCallback? onVeto;
  final VoidCallback? onRemove;
  final VoidCallback? onTap;
  final Widget? dragHandle;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final who = boosterName != null
        ? l10n.trips_boostedBy(boosterName!)
        : proposerName == null
        ? l10n.trips_proposedByAi
        : l10n.trips_proposedBy(proposerName!);
    final subtitle = [
      if (stop.startTime != null) stop.startTime!,
      durationLabel(stop.durationMin),
      l10n.trips_votedOf(votes.boosts + votes.vetoes, memberCount),
    ].join(' · ');
    final hasReason = stop.reason != null && stop.reason!.isNotEmpty;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TappablePoster(
          onTap: onTap,
          child: PosterCard(
            height: 168,
            image: imageForPlace(place),
            art: artForPlace(place, cityId: place?.cityId),
            onTap: onTap,
            semanticLabel: stop.placeName,
            topStart: Pill(who, background: AppColors.white),
            topEnd: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (stop.isFeatured) const FeaturedBadge(),
                if (onRemove != null) ...[
                  const SizedBox(width: AppSpacing.xs),
                  CircleIconButton(
                    icon: Icons.close_rounded,
                    size: 32,
                    onPressed: onRemove,
                    semanticLabel: l10n.trips_removeStop,
                  ),
                ],
                if (dragHandle != null) ...[const SizedBox(width: AppSpacing.xs), dragHandle!],
              ],
            ),
            footer: PosterCardFooter(
              title: stop.placeName,
              subtitle: subtitle,
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AppButton(
                    l10n.trips_boost,
                    onPressed: onBoost,
                    variant: votes.mine == VoteType.boost ? AppButtonVariant.navy : AppButtonVariant.primary,
                    size: AppButtonSize.compact,
                    expand: false,
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  AppButton(
                    l10n.trips_veto,
                    onPressed: onVeto,
                    variant: votes.mine == VoteType.veto ? AppButtonVariant.navy : AppButtonVariant.white,
                    size: AppButtonSize.compact,
                    expand: false,
                  ),
                ],
              ),
            ),
          ),
        ),
        // The planner's one-line AI reason (Stop.reason), never a practical note.
        if (hasReason)
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.sm, AppSpacing.xs, AppSpacing.sm, 0),
            child: Text(
              stop.reason!,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(fontStyle: FontStyle.italic),
            ),
          ),
      ],
    );
  }
}

/// The drag handle shown on a stop card for editors: a small white circle so
/// it reads on any poster art.
class StopDragHandle extends StatelessWidget {
  const StopDragHandle({super.key});

  @override
  Widget build(BuildContext context) => const DecoratedBox(
    decoration: BoxDecoration(color: AppColors.white, shape: BoxShape.circle),
    child: SizedBox(width: 32, height: 32, child: Icon(Icons.drag_indicator, size: 20, color: AppColors.nileNavy)),
  );
}

/// "12 min walk" / "9 min by taxi" between two stops (Timeline wireframe).
class WalkConnector extends StatelessWidget {
  const WalkConnector({super.key, required this.minutes, this.taxi = false});
  final int minutes;
  final bool taxi;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
    child: Center(
      child: Pill(
        taxi ? context.l10n.trips_taxiMin(minutes) : context.l10n.trips_walkMin(minutes),
        icon: taxi ? Icons.local_taxi_outlined : Icons.directions_walk,
        background: AppColors.skyTint,
        foreground: AppColors.inkMuted,
        dense: true,
      ),
    ),
  );
}
