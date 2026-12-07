import 'package:flutter/material.dart';

import '../../../core/models/models.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/widgets.dart';
import '../logic/vote_tally.dart';

/// One stop of the live plan (Fig. 3): poster strip, time, who proposed it,
/// vote tally, and Boost / Veto.
class StopCard extends StatelessWidget {
  const StopCard({
    super.key,
    required this.stop,
    required this.votes,
    required this.proposerName,
    this.onBoost,
    this.onVeto,
    this.onRemove,
    this.onTap,
    this.dragHandle,
  });

  final Stop stop;
  final StopVotes votes;
  final String? proposerName; // null = AI
  final VoidCallback? onBoost;
  final VoidCallback? onVeto;
  final VoidCallback? onRemove;
  final VoidCallback? onTap;
  final Widget? dragHandle;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final boosted = votes.mine == VoteType.boost;
    final vetoed = votes.mine == VoteType.veto;
    return Card(
      clipBehavior: Clip.antiAlias,
      color: stop.isFeatured ? AppColors.goldTint : AppColors.lapisTint,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Stack(children: [
              PosterHeader(title: stop.placeName, height: 96),
              // Bounded on both sides so a long name shrinks with "…".
              PositionedDirectional(
                top: AppSpacing.sm,
                start: AppSpacing.sm,
                end: stop.isFeatured ? 110 : AppSpacing.sm,
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Pill(
                    proposerName == null ? l10n.trips_proposedByAi : l10n.trips_proposedBy(proposerName!),
                    background: AppColors.white,
                  ),
                ),
              ),
              if (stop.isFeatured)
                const PositionedDirectional(top: AppSpacing.sm, end: AppSpacing.sm, child: FeaturedBadge()),
            ]),
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.sm, AppSpacing.sm, AppSpacing.sm),
              // The buttons move to a second line when the text is large
              // or the screen narrow, instead of overflowing.
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                runSpacing: AppSpacing.xs,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        [
                          if (stop.startTime != null) stop.startTime!,
                          '${stop.durationMin} min',
                        ].join(' · '),
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      Text(l10n.trips_voteTally(votes.boosts, votes.vetoes),
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600)),
                      // AI reason only (never the note's first line).
                      if (stop.reason != null && stop.reason!.isNotEmpty)
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 260),
                          child: Text(
                            stop.reason!,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(fontStyle: FontStyle.italic),
                          ),
                        ),
                    ],
                  ),
                  Wrap(spacing: AppSpacing.xs, crossAxisAlignment: WrapCrossAlignment.center, children: [
                    _VoteButton(label: l10n.trips_boost, active: boosted, onTap: onBoost, filled: true),
                    _VoteButton(label: l10n.trips_veto, active: vetoed, onTap: onVeto, filled: false),
                    if (onRemove != null)
                      IconButton(
                        tooltip: l10n.trips_removeStop,
                        onPressed: onRemove,
                        icon: const Icon(Icons.close, size: 20),
                      ),
                    ?dragHandle,
                  ]),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _VoteButton extends StatelessWidget {
  const _VoteButton({required this.label, required this.active, required this.onTap, required this.filled});
  final String label;
  final bool active;
  final bool filled;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final bg = active ? (filled ? AppColors.sunGold : AppColors.nileNavy) : AppColors.white;
    final fg = active ? (filled ? AppColors.nileNavy : AppColors.white) : AppColors.nileNavy;
    return Material(
      color: bg,
      shape: StadiumBorder(side: BorderSide(color: AppColors.nileNavy.withValues(alpha: onTap == null ? 0.3 : 1))),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          child: Text(label,
              style: TextStyle(color: onTap == null ? fg.withValues(alpha: 0.4) : fg, fontWeight: FontWeight.w700, fontSize: 13)),
        ),
      ),
    );
  }
}

/// "12 min walk" connector between two stops (Fig. 4).
class WalkConnector extends StatelessWidget {
  const WalkConnector({super.key, required this.minutes});
  final int minutes;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsetsDirectional.only(start: 28, top: 2, bottom: 2),
        child: Row(children: [
          const Icon(Icons.directions_walk, size: 16, color: AppColors.inkMuted),
          const SizedBox(width: 4),
          Text(context.l10n.trips_walkMin(minutes), style: Theme.of(context).textTheme.bodySmall),
        ]),
      );
}
