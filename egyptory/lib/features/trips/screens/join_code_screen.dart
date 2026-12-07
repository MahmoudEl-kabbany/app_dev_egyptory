import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../../core/router/routes.dart';
import '../../../core/theme/app_colors.dart';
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
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.screen, AppSpacing.sm, AppSpacing.screen, AppSpacing.lg),
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              PosterTitle(ctx.l10n.trips_scanQr, size: 28),
              Text(ctx.l10n.trips_scanHint, style: Theme.of(ctx).textTheme.bodyMedium?.copyWith(color: AppColors.inkMuted)),
              const SizedBox(height: AppSpacing.md),
              ClipRRect(
                borderRadius: BorderRadius.circular(AppRadius.poster),
                child: SizedBox(
                  height: MediaQuery.of(ctx).size.height * 0.5,
                  child: MobileScanner(
                    onDetect: (capture) {
                      final value = capture.barcodes.map((b) => b.rawValue).whereType<String>().firstOrNull;
                      if (value != null && !done) {
                        done = true;
                        Navigator.pop(ctx, value);
                      }
                    },
                  ),
                ),
              ),
            ]),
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
        padding: const EdgeInsets.fromLTRB(AppSpacing.screen, 0, AppSpacing.screen, AppSpacing.lg),
        children: [
          PosterTitle(l10n.trips_joinByCode, size: 46, maxLines: 2),
          Text(l10n.trips_joinCodeHint, style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.inkMuted)),
          const SizedBox(height: AppSpacing.lg),
          LabeledTextField(
            label: l10n.trips_inviteCode,
            hint: l10n.trips_enterCode,
            leadingIcon: Icons.key_rounded,
            controller: _code,
            textInputAction: TextInputAction.go,
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp('[A-Za-z0-9]')),
              LengthLimitingTextInputFormatter(6),
              _UpperCase(),
            ],
            onFieldSubmitted: _open,
          ),
          const SizedBox(height: AppSpacing.lg),
          AppButton(l10n.trips_join, onPressed: () => _open(_code.text)),
          const SizedBox(height: AppSpacing.sm),
          AppButton(
            l10n.trips_scanQr,
            icon: Icons.qr_code_scanner_rounded,
            variant: AppButtonVariant.outline,
            onPressed: _scan,
          ),
        ],
      ),
    );
  }
}

/// Codes are uppercase; type them that way.
class _UpperCase extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) =>
      newValue.copyWith(text: newValue.text.toUpperCase());
}
