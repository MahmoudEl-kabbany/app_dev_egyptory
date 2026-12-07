import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../../core/router/routes.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/widgets.dart';
import '../data/trip_repository.dart';

/// Join with a code: type it, or scan the QR. Both go to the invite landing
/// screen, which is the single join flow (also used by deep links).
class JoinCodeScreen extends StatefulWidget {
  const JoinCodeScreen({super.key});

  @override
  State<JoinCodeScreen> createState() => _JoinCodeScreenState();
}

class _JoinCodeScreenState extends State<JoinCodeScreen> {
  final _code = TextEditingController();

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  void _open(String raw) {
    final code = TripRepository.parseInviteCode(raw);
    if (code == null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.trips_invalidCode)));
      return;
    }
    context.pushReplacement(AppRoutes.invite(code));
  }

  Future<void> _scan() async {
    final raw = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) {
        var done = false;
        return SizedBox(
          height: MediaQuery.of(ctx).size.height * 0.7,
          child: MobileScanner(
            onDetect: (capture) {
              final value = capture.barcodes.map((b) => b.rawValue).whereType<String>().firstOrNull;
              if (value != null && !done) {
                done = true;
                Navigator.pop(ctx, value);
              }
            },
          ),
        );
      },
    );
    if (raw != null && mounted) _open(raw);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          PosterTitle(l10n.trips_joinByCode),
          const SizedBox(height: AppSpacing.lg),
          TextField(
            controller: _code,
            maxLength: 6,
            textCapitalization: TextCapitalization.characters,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(letterSpacing: 6),
            decoration: InputDecoration(hintText: l10n.trips_enterCode, counterText: ''),
            onSubmitted: _open,
          ),
          const SizedBox(height: AppSpacing.md),
          FilledButton(onPressed: () => _open(_code.text), child: Text(l10n.trips_join)),
          const SizedBox(height: AppSpacing.sm),
          OutlinedButton.icon(
            onPressed: _scan,
            icon: const Icon(Icons.qr_code_scanner),
            label: Text(l10n.trips_scanQr),
          ),
        ],
      ),
    );
  }
}
