/// Display labels of the 16 taste slugs a member can pick (Fig. 2). The slugs
/// are the same vocabulary as `Place.tags`, so a taste can be matched to a
/// place directly. Kept here so the planner does not depend on the trips
/// feature; unknown slugs fall back to a readable version of the slug.
const Map<String, String> tasteLabels = {
  'ancient-history': 'Ancient history',
  'islamic-history': 'Islamic history',
  'coptic-history': 'Coptic history',
  'fatimid': 'Fatimid Cairo',
  'temples': 'Temples',
  'museums': 'Museums',
  'street-food': 'Street food',
  'hidden-gems': 'Hidden gems',
  'bazaars': 'Bazaars',
  'sunsets': 'Sunsets',
  'nile': 'The Nile',
  'photography': 'Photography',
  'architecture': 'Architecture',
  'night': 'Night outings',
  'slow-pace': 'Slow pace',
};

/// The most conflicts reported, so the live plan card stays short.
const int maxTasteConflicts = 3;

/// Label for [slug]: the known label, else "street-food" becomes "Street food".
String tasteLabel(String slug) {
  final known = tasteLabels[slug];
  if (known != null) return known;
  final words = slug.replaceAll(RegExp(r'[-_]+'), ' ').trim();
  return words.isEmpty ? slug : words[0].toUpperCase() + words.substring(1);
}

/// Merges every member's taste slugs. Pure code, no AI.
///
/// * `merged` is the deduplicated union in stable order: members in the order
///   given, each member's tastes in the order given, first appearance wins.
/// * `conflicts` has one sentence per taste picked by SOME but not ALL
///   members, e.g. "1 of 3 picked Museums". Only reported when at least two
///   members picked something, at most [maxTasteConflicts], the most evenly
///   split first (count closest to half the group). Ties keep first-appearance
///   order.
///
/// A member who picked nothing has not expressed a taste, so they are left
/// out of the "X of N" counts instead of making every taste look split.
({List<String> merged, List<String> conflicts}) mergeMemberTastes(List<List<String>> memberTastes) {
  // Normalise: trim, lowercase, drop blanks, and count each slug once per member.
  final members = <List<String>>[
    for (final tastes in memberTastes)
      <String>{
        for (final t in tastes)
          if (t.trim().isNotEmpty) t.trim().toLowerCase(),
      }.toList(),
  ];

  final counts = <String, int>{}; // insertion order = first appearance
  for (final tastes in members) {
    for (final t in tastes) {
      counts[t] = (counts[t] ?? 0) + 1;
    }
  }
  final merged = counts.keys.toList();

  final voters = members.where((m) => m.isNotEmpty).length;
  if (voters < 2) return (merged: merged, conflicts: const <String>[]);

  final order = {for (var i = 0; i < merged.length; i++) merged[i]: i};
  final split = merged.where((t) => counts[t]! < voters).toList()
    ..sort((a, b) {
      // |count - voters / 2|, doubled to stay in integers.
      final byBalance = (2 * counts[a]! - voters).abs().compareTo((2 * counts[b]! - voters).abs());
      return byBalance != 0 ? byBalance : order[a]!.compareTo(order[b]!);
    });

  return (
    merged: merged,
    conflicts: [for (final t in split.take(maxTasteConflicts)) '${counts[t]} of $voters picked ${tasteLabel(t)}'],
  );
}
