import 'package:flutter/material.dart';

import '../../../core/widgets/widgets.dart';

/// Returns a code, the empty string for Clear, or null when dismissed.
Future<String?> pickProfileChoice(
  BuildContext context,
  String title,
  Map<String, String> choices, {
  bool allowClear = false,
}) {
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => _ChoiceSheet(title: title, choices: choices, allowClear: allowClear),
  );
}

class _ChoiceSheet extends StatefulWidget {
  const _ChoiceSheet({required this.title, required this.choices, required this.allowClear});
  final String title;
  final Map<String, String> choices;
  final bool allowClear;
  @override
  State<_ChoiceSheet> createState() => _ChoiceSheetState();
}

class _ChoiceSheetState extends State<_ChoiceSheet> {
  String query = '';

  @override
  Widget build(BuildContext context) {
    final matches = widget.choices.entries
        .where((e) => e.value.toLowerCase().contains(query) || e.key.toLowerCase() == query)
        .toList();
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: FractionallySizedBox(
        heightFactor: .8,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: LabeledTextField(
                label: widget.title,
                hint: context.l10n.profile_search,
                leadingIcon: Icons.search,
                onChanged: (text) => setState(() => query = text.trim().toLowerCase()),
              ),
            ),
            if (widget.allowClear)
              ListTile(title: Text(context.l10n.profile_clear), onTap: () => Navigator.pop(context, '')),
            Expanded(
              child: ListView.builder(
                itemCount: matches.length,
                itemBuilder: (context, i) {
                  final item = matches[i];
                  return ListTile(title: Text(item.value), onTap: () => Navigator.pop(context, item.key));
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
