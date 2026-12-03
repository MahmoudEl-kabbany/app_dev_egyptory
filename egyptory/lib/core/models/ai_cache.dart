import 'package:cloud_firestore/cloud_firestore.dart';

import '../firestore/converters.dart';
import 'enums.dart';

/// `narrations/{subId_lang_depth}`: generated once, reviewed by the team,
/// reused by everyone (proposal section 4F). Use DocIds.narration().
class Narration {
  final String id;
  final String subElementId;
  final String placeId;
  final String lang;
  final NarrationDepth depth;
  final String text;
  final bool reviewed;
  final DateTime? createdAt;

  const Narration({
    required this.id,
    required this.subElementId,
    required this.placeId,
    required this.lang,
    required this.depth,
    required this.text,
    this.reviewed = false,
    this.createdAt,
  });

  factory Narration.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final m = doc.data() ?? const {};
    return Narration(
      id: doc.id,
      subElementId: m['subElementId'] as String? ?? '',
      placeId: m['placeId'] as String? ?? '',
      lang: m['lang'] as String? ?? 'en',
      depth: enumFrom(NarrationDepth.values, m['depth'], NarrationDepth.short),
      text: m['text'] as String? ?? '',
      reviewed: m['reviewed'] == true,
      createdAt: dateFrom(m['createdAt']),
    );
  }

  Map<String, dynamic> toMap() => {
        'subElementId': subElementId,
        'placeId': placeId,
        'lang': lang,
        'depth': depth.name,
        'text': text,
        'reviewed': reviewed,
        'createdAt': FieldValue.serverTimestamp(),
      };
}

/// `reviewSummaries/{placeId_nationality_lang}`: "What French travelers say".
class ReviewSummary {
  final String id;
  final String placeId;
  final String nationality;
  final String lang;
  final String text;
  final int reviewCount; // regenerate when the live count differs
  final DateTime? createdAt;

  const ReviewSummary({
    required this.id,
    required this.placeId,
    required this.nationality,
    required this.lang,
    required this.text,
    required this.reviewCount,
    this.createdAt,
  });

  factory ReviewSummary.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final m = doc.data() ?? const {};
    return ReviewSummary(
      id: doc.id,
      placeId: m['placeId'] as String? ?? '',
      nationality: m['nationality'] as String? ?? '',
      lang: m['lang'] as String? ?? 'en',
      text: m['text'] as String? ?? '',
      reviewCount: toInt(m['reviewCount']),
      createdAt: dateFrom(m['createdAt']),
    );
  }

  Map<String, dynamic> toMap() => {
        'placeId': placeId,
        'nationality': nationality,
        'lang': lang,
        'text': text,
        'reviewCount': reviewCount,
        'createdAt': FieldValue.serverTimestamp(),
      };
}

/// `corrections/{id}`: the "wrong?" button in Snap and Listen.
class Correction {
  final String uid;
  final String placeId;
  final String? matchedSubElementId;
  final String userNote;
  final String? narrationId;

  const Correction({
    required this.uid,
    required this.placeId,
    required this.userNote,
    this.matchedSubElementId,
    this.narrationId,
  });

  Map<String, dynamic> toMap() => {
        'uid': uid,
        'placeId': placeId,
        'matchedSubElementId': matchedSubElementId,
        'userNote': userNote,
        'narrationId': narrationId,
        'createdAt': FieldValue.serverTimestamp(),
      };
}
