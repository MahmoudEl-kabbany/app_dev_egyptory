import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/models/models.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/widgets.dart';
import '../data/trip_repository.dart';

/// Organizer only: public/private and who may ask to join (women only, age
/// range, max members). Matching and the rules read these from the trip.
Future<void> showTripSettingsSheet(BuildContext context, Trip trip) => showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _TripSettingsSheet(trip: trip),
    );

class _TripSettingsSheet extends StatefulWidget {
  const _TripSettingsSheet({required this.trip});
  final Trip trip;

  @override
  State<_TripSettingsSheet> createState() => _TripSettingsSheetState();
}

class _TripSettingsSheetState extends State<_TripSettingsSheet> {
  static const _minAge = 16, _maxAge = 80;

  late bool _public = widget.trip.isPublic;
  late bool _womenOnly = widget.trip.joinLimits.gender == Gender.female;
  late bool _anyAge = widget.trip.joinLimits.minAge == null && widget.trip.joinLimits.maxAge == null;
  late RangeValues _ages = RangeValues(
    (widget.trip.joinLimits.minAge ?? 20).clamp(_minAge, _maxAge).toDouble(),
    (widget.trip.joinLimits.maxAge ?? 40).clamp(_minAge, _maxAge).toDouble(),
  );
  late int? _maxMembers = widget.trip.joinLimits.maxMembers;
  late final _title = TextEditingController(text: widget.trip.title);
  bool _saving = false;

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    final nav = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final saved = context.l10n.trips_saved;
    try {
      await context.read<TripRepository>().updateSettings(
            widget.trip.id,
            visibility: _public ? TripVisibility.public : TripVisibility.private,
            title: _title.text.trim().isEmpty ? null : _title.text.trim(),
            joinLimits: JoinLimits(
              gender: _womenOnly ? Gender.female : null,
              minAge: _anyAge ? null : _ages.start.round(),
              maxAge: _anyAge ? null : _ages.end.round(),
              maxMembers: _maxMembers,
            ),
          );
      nav.pop();
      messenger.showSnackBar(SnackBar(content: Text(saved)));
    } catch (e) {
      showErrorSnackBar(messenger, e);
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final members = widget.trip.memberIds.length;
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            PosterTitle(l10n.trips_settings, size: 28),
            const SizedBox(height: AppSpacing.sm),
            LabeledTextField(label: l10n.trips_titleLabel, controller: _title, leadingIcon: Icons.edit_outlined),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.trips_public),
              subtitle: Text(l10n.trips_publicHint),
              value: _public,
              onChanged: (v) => setState(() => _public = v),
            ),
            const Divider(),
            SectionTitle(l10n.trips_limits),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.trips_womenOnly),
              value: _womenOnly,
              onChanged: (v) => setState(() => _womenOnly = v),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.trips_anyAge),
              value: _anyAge,
              onChanged: (v) => setState(() => _anyAge = v),
            ),
            if (!_anyAge) ...[
              Text('${l10n.trips_ageRange}: ${_ages.start.round()}–${_ages.end.round()}'),
              RangeSlider(
                values: _ages,
                min: _minAge.toDouble(),
                max: _maxAge.toDouble(),
                divisions: _maxAge - _minAge,
                labels: RangeLabels('${_ages.start.round()}', '${_ages.end.round()}'),
                onChanged: (v) => setState(() => _ages = v),
              ),
            ],
            Row(children: [
              Expanded(child: Text(l10n.trips_maxMembers)),
              IconButton(
                onPressed: _maxMembers == null
                    ? null
                    : () => setState(() => _maxMembers = _maxMembers! <= members + 1 ? null : _maxMembers! - 1),
                icon: const Icon(Icons.remove_circle_outline),
              ),
              Text(_maxMembers?.toString() ?? l10n.trips_noLimit),
              IconButton(
                onPressed: () => setState(() => _maxMembers = (_maxMembers ?? members) + 1),
                icon: const Icon(Icons.add_circle_outline),
              ),
            ]),
            const SizedBox(height: AppSpacing.md),
            FilledButton(
              onPressed: _saving ? null : _save,
              child: Text(l10n.common_save),
            ),
          ],
        ),
      ),
    );
  }
}
