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
import '../../profile/widgets/profile_avatar.dart';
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
  final Map<String, String> _placeComments = {};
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
    final placeComments = draft?['placeComments'];
    if (placeComments is Map) {
      for (final entry in placeComments.entries) {
        if (entry.key is String && entry.value is String) {
          _placeComments[entry.key as String] = entry.value as String;
        }
      }
    }
  }

  String _key(ReviewTargetType type, String id) => '${type.name}/$id';
  Future<void> _persist() => _cache.put(LocalCache.draftsBox, _draftKey, {
    'text': _text.text,
    'ratings': Map<String, int>.of(_ratings),
    'placeComments': Map<String, String>.of(_placeComments),
  });

  Future<void> _post(String tripId, List<(ReviewTargetType, String, String?)> pending) async {
    final repository = context.read<ReviewRepository>();
    final cityComment = _text.text.trim();
    setState(() => _busy = true);
    try {
      await _persist();
      for (final (type, id, stopId) in pending) {
        if (!mounted) return;
        final key = _key(type, id);
        await repository.submitFeedback(
          tripId: tripId,
          type: type,
          targetId: id,
          stopId: stopId,
          rating: _ratings[key]!,
          text: switch (type) {
            ReviewTargetType.city => cityComment,
            ReviewTargetType.place => _placeComments[id]?.trim() ?? '',
            _ => '',
          },
        );
        if (!mounted) return;
        _ratings.remove(key);
        if (type == ReviewTargetType.place) _placeComments.remove(id);
        if (type == ReviewTargetType.city) _text.clear();
      }
      if (_ratings.isEmpty && _placeComments.isEmpty && _text.text.trim().isEmpty) {
        await _cache.delete(LocalCache.draftsBox, _draftKey);
      } else {
        await _persist();
      }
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
                final placesPosted = {
                  for (final review in posted)
                    if (review.targetType == ReviewTargetType.place) review.targetId: review,
                };
                final cityReview = posted
                    .where((r) => r.targetType == ReviewTargetType.city && r.targetId == trip.cityId)
                    .firstOrNull;
                final mates = trip.memberIds.where((id) => id != widget.uid);
                final postedKeys = posted.map((review) => _key(review.targetType, review.targetId)).toSet();
                final targets = <(ReviewTargetType, String, String?)>[
                  (ReviewTargetType.city, trip.cityId, null),
                  for (final stop in stops.values) (ReviewTargetType.place, stop.placeId, stop.id),
                  for (final uid in mates) (ReviewTargetType.tripMate, uid, null),
                ];
                final pending = targets.where((target) {
                  final key = _key(target.$1, target.$2);
                  return (_ratings[key] ?? 0) > 0 && !postedKeys.contains(key);
                }).toList();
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
                          if (cityReview == null)
                            TextField(
                              controller: _text,
                              maxLines: 3,
                              maxLength: 4000,
                              enabled: !_busy,
                              decoration: InputDecoration(hintText: context.l10n.reviews_text, counterText: ''),
                              onChanged: (_) => _persist(),
                            )
                          else if (cityReview.text.isNotEmpty)
                            Align(alignment: AlignmentDirectional.centerStart, child: Text(cityReview.text)),
                        ],
                      ),
                    ),
                    SectionTitle(context.l10n.reviews_places),
                    for (final stop in stops.values)
                      Column(
                        key: ValueKey(stop.placeId),
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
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
                          if (placesPosted[stop.placeId]?.text case final String comment when comment.isNotEmpty)
                            Padding(
                              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                              child: Text(comment),
                            )
                          else if (!placesPosted.containsKey(stop.placeId) &&
                              (_ratings[_key(ReviewTargetType.place, stop.placeId)] ?? 0) > 0)
                            Padding(
                              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                              child: TextFormField(
                                initialValue: _placeComments[stop.placeId] ?? '',
                                maxLines: 3,
                                maxLength: 4000,
                                enabled: !_busy,
                                decoration: InputDecoration(
                                  labelText: context.l10n.reviews_stopComment,
                                  counterText: '',
                                ),
                                onChanged: (value) {
                                  _placeComments[stop.placeId] = value;
                                  _persist();
                                },
                              ),
                            ),
                          const Divider(),
                        ],
                      ),
                    _ShownAs(uid: widget.uid),
                    SectionTitle(context.l10n.reviews_mates),
                    for (final uid in mates)
                      Padding(
                        key: ValueKey(uid),
                        padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
                        child: _MateRow(uid: uid, stars: _stars(ReviewTargetType.tripMate, uid, posted)),
                      ),
                    if (_message != null) Text(_message!),
                    AppButton(
                      context.l10n.reviews_feedbackPost,
                      loading: _busy,
                      onPressed: _busy || pending.isEmpty ? null : () => _post(trip.id, pending),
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
          ProfileAvatar(uid: widget.uid, name: name, photoUrl: snapshot.data?.photoUrl),
          const SizedBox(width: AppSpacing.sm),
          Expanded(child: Text(name)),
          widget.stars,
        ],
      );
    },
  );
}
