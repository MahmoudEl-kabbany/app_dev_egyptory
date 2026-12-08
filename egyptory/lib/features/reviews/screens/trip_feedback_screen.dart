import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/models/models.dart';
import '../../../core/router/routes.dart';
import '../../../core/services/local_cache.dart';
import '../../../core/state/session_state.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/widgets.dart';
import '../../profile/data/profile_codes.dart';
import '../../profile/data/profile_repository.dart';
import '../../trips/data/trip_repository.dart';
import '../data/review_repository.dart';

class TripFeedbackScreen extends StatelessWidget {
  const TripFeedbackScreen({super.key, required this.tripId});
  final String tripId;
  @override
  Widget build(BuildContext context) {
    final uid = context.watch<SessionState>().uid;
    if (uid == null) return const SizedBox.shrink();
    return _Feedback(key: ValueKey('$uid/$tripId'), uid: uid, tripId: tripId);
  }
}

class _Feedback extends StatefulWidget {
  const _Feedback({super.key, required this.uid, required this.tripId});
  final String uid;
  final String tripId;
  @override
  State<_Feedback> createState() => _FeedbackState();
}

class _FeedbackState extends State<_Feedback> {
  late final _trip = context.read<TripRepository>().watchTrip(widget.tripId);
  late final _stops = context.read<TripRepository>().watchStops(widget.tripId);
  late final _feedback = context.read<ReviewRepository>().watchFeedback(widget.uid, widget.tripId);
  late final _cache = context.read<LocalCache>();
  late final _draftKey = 'feedback_${widget.uid}_${widget.tripId}';
  final _text = TextEditingController();
  final Map<String, int> _ratings = {};
  bool _busy = false;
  String? _message;
  @override
  void initState() {
    super.initState();
    final draft = _cache.getMap(LocalCache.draftsBox, _draftKey);
    _text.text = draft?['text'] as String? ?? '';
    final ratings = draft?['ratings'];
    if (ratings is Map) {
      for (final entry in ratings.entries) {
        if (entry.value is int) {
          _ratings[entry.key as String] = entry.value as int;
        }
      }
    }
  }

  String _key(ReviewTargetType type, String id) => '${type.name}/$id';
  Future<void> _persist() =>
      _cache.put(LocalCache.draftsBox, _draftKey, {'text': _text.text, 'ratings': Map<String, int>.from(_ratings)});
  Future<void> _post(Trip trip, List<Stop> stops, List<Review> posted) async {
    setState(() => _busy = true);
    try {
      await _persist();
      if (!mounted) return;
      final repository = context.read<ReviewRepository>();
      final targets = <String, (ReviewTargetType, String, String?)>{
        _key(ReviewTargetType.city, trip.cityId): (ReviewTargetType.city, trip.cityId, null),
        for (final stop in stops)
          _key(ReviewTargetType.place, stop.placeId): (ReviewTargetType.place, stop.placeId, stop.id),
        for (final uid in trip.memberIds.where((id) => id != widget.uid))
          _key(ReviewTargetType.tripMate, uid): (ReviewTargetType.tripMate, uid, null),
      };
      final done = posted.map((r) => _key(r.targetType, r.targetId)).toSet();
      for (final entry in targets.entries) {
        final rating = _ratings[entry.key] ?? 0;
        if (rating == 0 || done.contains(entry.key)) continue;
        final (type, id, stopId) = entry.value;
        await repository.submitFeedback(
          tripId: trip.id,
          type: type,
          targetId: id,
          stopId: stopId,
          rating: rating,
          text: type == ReviewTargetType.city ? _text.text.trim() : '',
        );
      }
      await _cache.delete(LocalCache.draftsBox, _draftKey);
      if (mounted) setState(() => _message = context.l10n.reviews_saved);
    } catch (_) {
      if (mounted) setState(() => _message = context.l10n.passport_retry);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Widget _stars(ReviewTargetType type, String id, List<Review> posted) {
    final prior = posted.where((r) => r.targetType == type && r.targetId == id).firstOrNull;
    final key = _key(type, id);
    return RatingStars(
      rating: (prior?.rating ?? _ratings[key] ?? 0).toDouble(),
      onChanged: prior != null || _busy
          ? null
          : (value) {
              setState(() => _ratings[key] = value);
              _persist();
            },
    );
  }

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: StreamBuilder<Trip?>(
        stream: _trip,
        builder: (context, tripSnapshot) {
          if (tripSnapshot.hasError) return ErrorView(error: tripSnapshot.error);
          if (tripSnapshot.connectionState == ConnectionState.waiting) {
            return const LoadingView();
          }
          final trip = tripSnapshot.data;
          if (trip == null || trip.status != TripStatus.completed || !trip.memberIds.contains(widget.uid)) {
            return EmptyState(message: context.l10n.reviews_completedOnly);
          }
          return StreamBuilder<List<Stop>>(
            stream: _stops,
            builder: (context, stopSnapshot) => StreamBuilder<List<Review>>(
              stream: _feedback,
              builder: (context, reviewSnapshot) {
                if (stopSnapshot.hasError || reviewSnapshot.hasError) {
                  return ErrorView(error: stopSnapshot.error ?? reviewSnapshot.error);
                }
                if (!stopSnapshot.hasData || !reviewSnapshot.hasData) {
                  return const LoadingView();
                }
                final ordered = [...stopSnapshot.data!]
                  ..sort((a, b) {
                    final day = a.dayIndex.compareTo(b.dayIndex);
                    return day == 0 ? a.order.compareTo(b.order) : day;
                  });
                final stops = <String, Stop>{};
                for (final stop in ordered) {
                  stops.putIfAbsent(stop.placeId, () => stop);
                }
                final posted = reviewSnapshot.data!;
                final cityPosted = posted.any(
                  (r) => r.targetType == ReviewTargetType.city && r.targetId == trip.cityId,
                );
                return ListView(
                  padding: const EdgeInsets.all(AppSpacing.screen),
                  children: [
                    PosterTitle(context.l10n.reviews_feedback),
                    Text(trip.title),
                    AppCard(
                      tone: AppCardTone.soft,
                      child: Column(
                        children: [
                          Row(
                            children: [
                              Expanded(child: SectionTitle(context.l10n.reviews_city)),
                              _stars(ReviewTargetType.city, trip.cityId, posted),
                            ],
                          ),
                          TextField(
                            controller: _text,
                            maxLines: 3,
                            maxLength: 4000,
                            enabled: !cityPosted && !_busy,
                            decoration: InputDecoration(hintText: context.l10n.reviews_text, counterText: ''),
                            onChanged: (_) => _persist(),
                          ),
                        ],
                      ),
                    ),
                    SectionTitle(context.l10n.reviews_places),
                    for (final stop in stops.values)
                      ListTile(
                        leading: const PosterThumb(size: 46),
                        contentPadding: EdgeInsets.zero,
                        title: Text(stop.placeName),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(context.l10n.reviews_visitDetail(stop.dayIndex + 1, stop.durationMin)),
                            if (stop.isFeatured) const FeaturedBadge(),
                          ],
                        ),
                        trailing: _stars(ReviewTargetType.place, stop.placeId, posted),
                      ),
                    _ShownAs(uid: widget.uid),
                    SectionTitle(context.l10n.reviews_mates),
                    for (final uid in trip.memberIds.where((id) => id != widget.uid))
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
                        child: _MateRow(uid: uid, stars: _stars(ReviewTargetType.tripMate, uid, posted)),
                      ),
                    if (_message != null) Text(_message!),
                    AppButton(
                      context.l10n.reviews_feedbackPost,
                      loading: _busy,
                      onPressed:
                          _busy || (!cityPosted && (_ratings[_key(ReviewTargetType.city, trip.cityId)] ?? 0) == 0)
                          ? null
                          : () => _post(trip, stops.values.toList(), posted),
                    ),
                  ],
                );
              },
            ),
          );
        },
      ),
    ),
  );
}

class _ShownAs extends StatefulWidget {
  const _ShownAs({required this.uid});
  final String uid;
  @override
  State<_ShownAs> createState() => _ShownAsState();
}

class _ShownAsState extends State<_ShownAs> {
  late final _profile = context.read<ProfileRepository>().watchPublicProfile(widget.uid);
  @override
  Widget build(BuildContext context) => StreamBuilder<PublicProfile?>(
    stream: _profile,
    builder: (context, snapshot) {
      final profile = snapshot.data;
      return Wrap(
        spacing: AppSpacing.sm,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(context.l10n.reviews_shownAs),
          if (profile != null) ...[
            Pill(profile.displayName),
            if (profile.nationality != null) Pill(profileCountries[profile.nationality] ?? profile.nationality!),
            if (profile.languages?.isNotEmpty ?? false)
              Pill(profile.languages!.map((code) => profileLanguages[code] ?? code).join(' / ')),
          ],
          TextButton(onPressed: () => context.push(AppRoutes.profileEdit), child: Text(context.l10n.reviews_edit)),
        ],
      );
    },
  );
}

class _MateRow extends StatefulWidget {
  const _MateRow({required this.uid, required this.stars});
  final String uid;
  final Widget stars;
  @override
  State<_MateRow> createState() => _MateRowState();
}

class _MateRowState extends State<_MateRow> {
  late final _profile = context.read<ProfileRepository>().watchPublicProfile(widget.uid);
  @override
  Widget build(BuildContext context) => StreamBuilder<PublicProfile?>(
    stream: _profile,
    builder: (context, snapshot) {
      final name = snapshot.data?.displayName ?? '';
      return Row(
        children: [
          InitialsAvatar(name),
          const SizedBox(width: AppSpacing.sm),
          Expanded(child: Text(name)),
          widget.stars,
        ],
      );
    },
  );
}
