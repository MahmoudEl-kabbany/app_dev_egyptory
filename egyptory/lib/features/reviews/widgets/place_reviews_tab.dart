import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/models/models.dart';
import '../../../core/state/session_state.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/widgets.dart';
import '../../explore/data/places_repository.dart';
import '../../passport/data/check_in_service.dart';
import '../../place/data/review_summary_service.dart';
import '../../profile/data/profile_codes.dart';
import '../../profile/widgets/profile_avatar.dart';
import '../../safety/widgets/report_flow.dart';
import '../../trips/data/trip_repository.dart';
import '../data/review_repository.dart';
import 'place_local_tip_preview.dart';
import 'review_composer.dart';

class PlaceReviewsTab extends StatefulWidget {
  const PlaceReviewsTab({
    super.key,
    required this.placeId,
    this.targetType = ReviewTargetType.place,
    this.showAllLocalTips = false,
  });
  final String placeId;
  final ReviewTargetType targetType;
  final bool showAllLocalTips;
  @override
  State<PlaceReviewsTab> createState() => _PlaceReviewsTabState();
}

class _PlaceReviewsTabState extends State<PlaceReviewsTab> {
  String? _nationality;
  bool _openingComposer = false;
  late Stream<List<Review>> _reviews = context.read<ReviewRepository>().watchReviews(widget.targetType, widget.placeId);
  @override
  void didUpdateWidget(covariant PlaceReviewsTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.placeId != widget.placeId || oldWidget.targetType != widget.targetType) {
      _nationality = null;
      _reviews = context.read<ReviewRepository>().watchReviews(widget.targetType, widget.placeId);
    }
  }

  Future<void> _compose() async {
    final uid = context.read<SessionState>().uid;
    if (uid == null || _openingComposer) return;
    final placeId = widget.placeId;
    final trips = context.read<TripRepository>();
    final reviews = context.read<ReviewRepository>();
    final checkIns = context.read<CheckInService>();
    final places = context.read<PlacesRepository>();
    setState(() => _openingComposer = true);
    try {
      final stop = await trips.findCompletedTripStop(uid, placeId);
      final existing = stop == null ? null : await reviews.getTripPlaceReview(uid, stop.tripId, placeId);
      final canReviewTrip = stop != null && (existing == null || (!existing.hidden && existing.text.trim().isEmpty));
      if (!canReviewTrip && !await checkIns.hasVerifiedVisit(uid, placeId: placeId)) {
        if (mounted && widget.placeId == placeId) {
          final l10n = context.l10n;
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(existing == null ? l10n.reviews_eligible : l10n.reviews_posted)));
        }
        return;
      }
      final place = await places.getPlace(placeId);
      if (!mounted || place == null || widget.placeId != placeId || context.read<SessionState>().uid != uid) return;
      unawaited(showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        builder: (_) => ReviewComposer(
          place: place,
          tripFeedback: canReviewTrip ? (tripId: stop.tripId, stopId: stop.stopId, existing: existing) : null,
        ),
      ));
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.passport_retry)));
      }
    } finally {
      if (mounted) setState(() => _openingComposer = false);
    }
  }

  @override
  Widget build(BuildContext context) => StreamBuilder<List<Review>>(
    stream: _reviews,
    builder: (context, snapshot) => asyncView(snapshot, (reviews) {
      final own = context.watch<SessionState?>()?.user?.nationality;
      final nationalities = <String>{
        ?own,
        for (final r in reviews)
          if (r.authorNationality != null) r.authorNationality!,
        ?_nationality,
      };
      final shown = reviews.where((r) => _nationality == null || r.authorNationality == _nationality).toList();
      return ListView(
        padding: const EdgeInsets.all(AppSpacing.screen),
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final code in <String?>[null, ...nationalities])
                  Padding(
                    padding: const EdgeInsets.only(right: AppSpacing.sm),
                    child: TagChip(
                      label: code == null ? context.l10n.reviews_all : profileCountries[code] ?? code,
                      selected: _nationality == code,
                      tone: TagChipTone.navy,
                      onTap: () => setState(() => _nationality = code),
                    ),
                  ),
              ],
            ),
          ),
          if (_nationality != null && shown.isNotEmpty)
            _Summary(
              key: ValueKey(
                [widget.placeId, _nationality, ...shown.map((r) => '${r.id}:${r.text}:${r.rating}')].join('|'),
              ),
              placeId: widget.placeId,
              nationality: _nationality!,
              reviews: shown,
            ),
          for (final review in shown)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
              child: AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        PublicProfileAvatar(uid: review.authorId, fallbackName: review.authorName),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(child: Text(review.authorName)),
                        RatingStars(rating: review.rating.toDouble()),
                        if (context.read<SessionState>().uid case final String uid when uid != review.authorId)
                          IconButton(
                            tooltip: context.l10n.safety_report,
                            icon: const Icon(Icons.flag_outlined),
                            onPressed: () => showReportFlow(
                              context,
                              reporterUid: uid,
                              targetType: ReportTargetType.review,
                              targetId: review.id,
                            ),
                          ),
                      ],
                    ),
                    if (review.authorNationality != null)
                      Text(profileCountries[review.authorNationality] ?? review.authorNationality!),
                    Text(review.text),
                  ],
                ),
              ),
            ),
          if (shown.isEmpty) const EmptyState(icon: Icons.rate_review_outlined),
          PlaceLocalTipPreview(
            key: ValueKey(widget.placeId),
            placeId: widget.placeId,
            showAll: widget.showAllLocalTips,
          ),
          const SizedBox(height: AppSpacing.md),
          AppButton(
            context.l10n.reviews_write,
            variant: AppButtonVariant.outline,
            loading: _openingComposer,
            onPressed: _openingComposer ? null : _compose,
          ),
        ],
      );
    }),
  );
}

class _Summary extends StatefulWidget {
  const _Summary({super.key, required this.placeId, required this.nationality, required this.reviews});
  final String placeId;
  final String nationality;
  final List<Review> reviews;
  @override
  State<_Summary> createState() => _SummaryState();
}

class _SummaryState extends State<_Summary> with SingleTickerProviderStateMixin {
  late final _summary = Future<String?>.sync(
    () => context.read<ReviewSummaryService>().summarize(
      placeId: widget.placeId,
      nationality: widget.nationality,
      lang: 'en',
      reviews: widget.reviews,
    ),
  );

  /// The placeholder pulses softly while the summary is being written.
  late final AnimationController _pulse = AnimationController(vsync: this, duration: const Duration(milliseconds: 900));
  Timer? _wait;
  bool _slow = false;

  @override
  void initState() {
    super.initState();
    // A cached summary (or no summary at all) answers within a moment: show the
    // placeholder only when it is really being written, so nothing flashes.
    _wait = Timer(const Duration(milliseconds: 300), () {
      if (!mounted) return;
      setState(() => _slow = true);
      _pulse.repeat(reverse: true, count: 8); // a few seconds, then it rests
    });
  }

  @override
  void dispose() {
    _wait?.cancel();
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<String?>(
    future: _summary,
    builder: (context, result) {
      final text = result.data?.trim() ?? '';
      final Widget child;
      if (result.connectionState != ConnectionState.done) {
        child = _slow
            ? _Gap(
                key: const ValueKey('summary-loading'),
                child: _SummarySkeleton(pulse: _pulse, title: context.l10n.reviews_summary),
              )
            : const SizedBox.shrink(key: ValueKey('summary-waiting'));
      } else if (text.isEmpty) {
        child = const SizedBox.shrink(key: ValueKey('summary-none'));
      } else {
        child = _Gap(
          key: const ValueKey('summary-ready'),
          child: AiCallout(
            title: context.l10n.reviews_summary,
            caption: context.l10n.reviews_summaryCount(widget.reviews.length),
            text: result.data!,
          ),
        );
      }
      // The box grows to the text and the placeholder fades into it: the
      // reviews below never jump.
      return AnimatedSize(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
        alignment: Alignment.topCenter,
        child: AnimatedSwitcher(duration: const Duration(milliseconds: 250), child: child),
      );
    },
  );
}

/// Space above the summary, between it and the country chips.
class _Gap extends StatelessWidget {
  const _Gap({super.key, required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: AppSpacing.md),
    child: child,
  );
}

/// The summary callout while Gemini writes it: the same box, title and sparkle,
/// with three soft bars where the text will be.
class _SummarySkeleton extends StatelessWidget {
  const _SummarySkeleton({required this.pulse, required this.title});
  final Animation<double> pulse;
  final String title;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12), // as AiCallout
    decoration: BoxDecoration(color: AppColors.skyTint, borderRadius: BorderRadius.circular(AppRadius.card)),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            const Icon(Icons.auto_awesome, size: 20, color: AppColors.lapisBlue),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Text(
                title,
                style: AppTextStyles.body(context.lang, size: 13, weight: FontWeight.w800, color: AppColors.nileNavy),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        AnimatedBuilder(
          animation: pulse,
          builder: (context, _) {
            final bar = AppColors.nileNavy.withValues(alpha: 0.07 + 0.09 * pulse.value);
            Widget line(double width) => FractionallySizedBox(
              widthFactor: width,
              alignment: AlignmentDirectional.centerStart,
              child: Container(
                height: AppSpacing.sm + AppSpacing.xs / 2,
                margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                decoration: BoxDecoration(color: bar, borderRadius: BorderRadius.circular(AppRadius.tag)),
              ),
            );
            return Column(children: [line(1), line(0.94), line(0.6)]);
          },
        ),
      ],
    ),
  );
}
