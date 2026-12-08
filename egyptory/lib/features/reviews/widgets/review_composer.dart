import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

import '../../../core/models/models.dart';
import '../../../core/services/local_cache.dart';
import '../../../core/state/session_state.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/widgets.dart';
import '../../passport/data/check_in_service.dart';
import '../../profile/data/profile_repository.dart';
import '../data/review_repository.dart';

class ReviewComposer extends StatefulWidget {
  const ReviewComposer({super.key, required this.place, this.tip = false});
  final Place place;
  final bool tip;
  @override
  State<ReviewComposer> createState() => _ReviewComposerState();
}

class _ReviewComposerState extends State<ReviewComposer> {
  final _text = TextEditingController();
  int _rating = 0;
  bool _busy = false;
  String? _error;
  late final _uid = context.read<SessionState>().uid!;
  late final _key = 'review_${_uid}_${widget.place.id}_${widget.tip}';
  late final _cache = context.read<LocalCache>();
  late final String _id;
  @override
  void initState() {
    super.initState();
    final draft = _cache.getMap(LocalCache.draftsBox, _key);
    _id = draft?['id'] as String? ?? const Uuid().v4();
    _text.text = draft?['text'] as String? ?? '';
    _rating = draft?['rating'] as int? ?? 0;
  }

  Future<void> _saveDraft() =>
      _cache.put(LocalCache.draftsBox, _key, {'id': _id, 'text': _text.text, 'rating': _rating});
  Future<void> _post() async {
    setState(() => _busy = true);
    try {
      await _saveDraft();
      if (!mounted) return;
      final profiles = context.read<ProfileRepository>();
      final repository = context.read<ReviewRepository>();
      final user = context.read<SessionState>().user!;
      if (!widget.tip && !await context.read<CheckInService>().hasVerifiedVisit(_uid, placeId: widget.place.id)) {
        if (mounted) setState(() => _error = context.l10n.reviews_eligible);
        return;
      }
      final public = await profiles.getPublicProfile(_uid);
      if (public == null) throw StateError('Missing profile');
      if (widget.tip) {
        await repository.saveTip(
          Tip(
            id: _id,
            placeId: widget.place.id,
            cityId: widget.place.cityId,
            authorId: _uid,
            authorName: public.displayName,
            text: _text.text.trim(),
            isLocal: user.homeCityId == widget.place.cityId,
          ),
        );
      } else {
        await repository.saveReview(
          Review(
            id: _id,
            targetType: ReviewTargetType.place,
            targetId: widget.place.id,
            cityId: widget.place.cityId,
            authorId: _uid,
            authorName: public.displayName,
            authorNationality: public.nationality,
            authorLanguage: public.languages?.firstOrNull ?? 'en',
            rating: _rating,
            text: _text.text.trim(),
          ),
        );
      }
      await _cache.delete(LocalCache.draftsBox, _key);
      if (mounted) Navigator.pop(context);
    } catch (_) {
      if (mounted) setState(() => _error = context.l10n.passport_retry);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(
      left: AppSpacing.screen,
      right: AppSpacing.screen,
      top: AppSpacing.md,
      bottom: MediaQuery.viewInsetsOf(context).bottom + AppSpacing.screen,
    ),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SectionTitle(widget.tip ? context.l10n.reviews_addTip : context.l10n.reviews_write),
          if (!widget.tip)
            RatingStars(
              rating: _rating.toDouble(),
              onChanged: (v) {
                setState(() => _rating = v);
                _saveDraft();
              },
            ),
          if (widget.tip && context.read<SessionState>().user?.homeCityId == widget.place.cityId)
            Text(context.l10n.reviews_localPreview),
          TextField(
            controller: _text,
            maxLines: 3,
            maxLength: 4000,
            decoration: InputDecoration(labelText: context.l10n.reviews_text),
            onChanged: (_) {
              setState(() {});
              _saveDraft();
            },
          ),
          if (_error != null) Text(_error!),
          AppButton(
            context.l10n.reviews_post,
            loading: _busy,
            onPressed: _busy || _text.text.trim().isEmpty || (!widget.tip && _rating == 0) ? null : _post,
          ),
        ],
      ),
    ),
  );
}
