import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/models/models.dart';
import '../../../core/state/session_state.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/widgets.dart';
import '../../explore/data/places_repository.dart';
import '../../passport/data/check_in_service.dart';
import '../../place/data/review_summary_service.dart';
import '../../profile/data/profile_codes.dart';
import '../../safety/widgets/report_flow.dart';
import '../data/review_repository.dart';
import 'place_local_tip_preview.dart';
import 'review_composer.dart';

class PlaceReviewsTab extends StatefulWidget {
  const PlaceReviewsTab({super.key, required this.placeId, this.targetType = ReviewTargetType.place});
  final String placeId;
  final ReviewTargetType targetType;
  @override
  State<PlaceReviewsTab> createState() => _PlaceReviewsTabState();
}

class _PlaceReviewsTabState extends State<PlaceReviewsTab> {
  String? _nationality;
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
    try {
      final uid = context.read<SessionState>().uid;
      if (uid == null) return;
      final eligible = await context.read<CheckInService>().hasVerifiedVisit(uid, placeId: widget.placeId);
      if (!mounted) return;
      if (!eligible) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.reviews_eligible)));
        return;
      }
      final place = await context.read<PlacesRepository>().getPlace(widget.placeId);
      if (!mounted || place == null) return;
      await showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        builder: (_) => ReviewComposer(place: place),
      );
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.passport_retry)));
      }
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
                        InitialsAvatar(review.authorName),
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
          PlaceLocalTipPreview(key: ValueKey(widget.placeId), placeId: widget.placeId),
          AppButton(context.l10n.reviews_write, variant: AppButtonVariant.outline, onPressed: _compose),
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

class _SummaryState extends State<_Summary> {
  late final _summary = Future<String?>.sync(
    () => context.read<ReviewSummaryService>().summarize(
      placeId: widget.placeId,
      nationality: widget.nationality,
      lang: 'en',
      reviews: widget.reviews,
    ),
  );
  @override
  Widget build(BuildContext context) => FutureBuilder<String?>(
    future: _summary,
    builder: (context, result) => result.data == null || result.data!.trim().isEmpty
        ? const SizedBox.shrink()
        : AiCallout(
            title: context.l10n.reviews_summary,
            caption: context.l10n.reviews_summaryCount(widget.reviews.length),
            text: result.data!,
          ),
  );
}
