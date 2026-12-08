import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

import '../../../core/models/models.dart';
import '../../../core/services/location_service.dart';
import '../../../core/state/session_state.dart';
import '../../../core/widgets/widgets.dart';
import '../data/check_in_service.dart';

class CheckInButton extends StatefulWidget {
  const CheckInButton({super.key, required this.place, this.tripId});
  final Place place;
  final String? tripId;
  @override
  State<CheckInButton> createState() => _CheckInButtonState();
}

class _CheckInButtonState extends State<CheckInButton> {
  bool _busy = false;
  String? _attempt;
  LatLng? _position;
  bool _simulated = false;
  String? _message;

  @override
  void didUpdateWidget(covariant CheckInButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.place.id != widget.place.id || oldWidget.tripId != widget.tripId) {
      _attempt = null;
      _position = null;
      _message = null;
    }
  }

  Future<void> _checkIn() async {
    final uid = context.read<SessionState>().uid;
    if (uid == null) return;
    setState(() => _busy = true);
    try {
      final location = context.read<LocationService>();
      _position ??= await location.current();
      if (_attempt == null) _simulated = location.isSimulated;
      if (!mounted) return;
      if (_position == null) {
        setState(() => _message = context.l10n.passport_location);
        return;
      }
      _attempt ??= const Uuid().v4();
      final service = context.read<CheckInService>();
      final visit = service is FirestoreCheckInService
          ? await service.checkInAttempt(
              uid: uid,
              place: widget.place,
              position: _position!,
              tripId: widget.tripId,
              simulated: _simulated,
              attemptId: _attempt!,
            )
          : await service.checkIn(
              uid: uid,
              place: widget.place,
              position: _position!,
              tripId: widget.tripId,
              simulated: _simulated,
            );
      _attempt = null;
      _position = null;
      if (mounted) {
        setState(() => _message = visit.verified ? context.l10n.passport_verified : context.l10n.passport_nearby);
      }
    } catch (_) {
      if (mounted) setState(() => _message = context.l10n.passport_retry);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Column(
    children: [
      AppButton(
        context.l10n.passport_checkIn,
        variant: AppButtonVariant.outline,
        loading: _busy,
        onPressed: _busy ? null : _checkIn,
      ),
      if (_message != null) Text(_message!, semanticsLabel: _message),
    ],
  );
}
