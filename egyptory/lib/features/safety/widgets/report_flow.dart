import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/models/enums.dart';
import '../../../core/widgets/widgets.dart';
import '../data/safety_repository.dart';

Future<void> showReportFlow(
  BuildContext context, {
  required String reporterUid,
  required ReportTargetType targetType,
  required String targetId,
}) async {
  final l10n = context.l10n;
  final reasons = {
    'inappropriate': l10n.safety_reasonInappropriate,
    'privacy': l10n.safety_reasonPrivacy,
    'spam': l10n.safety_reasonSpam,
  };
  final reason = await showModalBottomSheet<String>(
    context: context,
    builder: (sheetContext) => SafeArea(
      child: PosterSheet(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.safety_reportReason,
              style: Theme.of(sheetContext).textTheme.titleMedium,
            ),
            for (final entry in reasons.entries)
              Material(
                type: MaterialType.transparency,
                child: ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.flag_outlined),
                  title: Text(entry.value),
                  onTap: () => Navigator.pop(sheetContext, entry.key),
                ),
              ),
          ],
        ),
      ),
    ),
  );
  if (reason == null || !context.mounted) return;

  final messenger = ScaffoldMessenger.of(context);
  try {
    await context.read<SafetyRepository>().report(
      reporterUid: reporterUid,
      type: targetType,
      targetId: targetId,
      reason: reason,
    );
    messenger.showSnackBar(SnackBar(content: Text(l10n.safety_reported)));
  } catch (error) {
    showErrorSnackBar(messenger, error);
  }
}
