import 'package:flutter/material.dart';

import '../../../core/models/models.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/widgets.dart';

/// What the visitor says the photo really shows.
class WrongMatchAnswer {
  const WrongMatchAnswer({this.subElement, this.note = ''});

  final SubElement? subElement;
  final String note;

  /// The `userNote` saved in `corrections/` (data for the team, not UI).
  String toUserNote() => [
        if (subElement != null) 'Actually: ${subElement!.id} (${subElement!.nameEn}).',
        if (note.trim().isNotEmpty) note.trim(),
      ].join(' ');
}

/// "Wrong match? Tell us what it is": the candidates as chips plus free
/// text. Pops with a [WrongMatchAnswer], or null when dismissed.
Future<WrongMatchAnswer?> showWrongMatchSheet(BuildContext context, {required List<SubElement> candidates}) =>
    showModalBottomSheet<WrongMatchAnswer>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _WrongMatchSheet(candidates: candidates),
    );

class _WrongMatchSheet extends StatefulWidget {
  const _WrongMatchSheet({required this.candidates});

  final List<SubElement> candidates;

  @override
  State<_WrongMatchSheet> createState() => _WrongMatchSheetState();
}

class _WrongMatchSheetState extends State<_WrongMatchSheet> {
  final _note = TextEditingController();
  SubElement? _picked;

  @override
  void initState() {
    super.initState();
    _note.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  bool get _canSend => _picked != null || _note.text.trim().isNotEmpty;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      padding: EdgeInsetsDirectional.fromSTEB(
        AppSpacing.screen,
        0,
        AppSpacing.screen,
        AppSpacing.lg + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        key: const ValueKey('wrongMatchSheet'),
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            AppTextStyles.upper(context.lang, l10n.snap_wrongTitle),
            style: AppTextStyles.headline(context.lang, size: 28, color: AppColors.nileNavy),
          ),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.chipGap,
            runSpacing: AppSpacing.chipGap,
            children: [
              for (final c in widget.candidates)
                TagChip(
                  key: ValueKey('wrong_${c.id}'),
                  label: c.nameEn,
                  selected: _picked == c,
                  onTap: () => setState(() => _picked = _picked == c ? null : c),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          LabeledTextField(
            key: const ValueKey('wrongNote'),
            label: l10n.snap_wrongNote,
            controller: _note,
            maxLines: 3,
          ),
          const SizedBox(height: AppSpacing.md),
          AppButton(
            l10n.snap_wrongSend,
            key: const ValueKey('wrongSend'),
            onPressed: _canSend ? () => Navigator.of(context).pop(WrongMatchAnswer(subElement: _picked, note: _note.text)) : null,
          ),
        ],
      ),
    );
  }
}
