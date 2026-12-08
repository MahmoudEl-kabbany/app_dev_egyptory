import '../../../core/firestore/db.dart';
import '../../../core/firestore/firestore_paths.dart';
import '../../../core/models/models.dart';

/// OWNER: Mahmoud Magdy. Block and report.
///
/// Rules use `blocks/{blocker_blocked}` to stop blocked users sending join
/// requests. The `onReportCreated` Cloud Function hides a photo after
/// AppConfig.reportHideThreshold reports.
class SafetyRepository {
  SafetyRepository(this._db);

  final Db _db;

  Future<void> block(String blockerUid, String blockedUid) => _db.blocks
      .doc(DocIds.block(blockerUid, blockedUid))
      .set(Block(blockerId: blockerUid, blockedId: blockedUid));

  Future<void> unblock(String blockerUid, String blockedUid) =>
      _db.blocks.doc(DocIds.block(blockerUid, blockedUid)).delete();

  /// Does either user block the other?
  Future<bool> isBlockedEitherWay(String a, String b) async {
    final r = await Future.wait([
      _db.blocks.doc(DocIds.block(a, b)).get(),
      _db.blocks.doc(DocIds.block(b, a)).get(),
    ]);
    return r.any((d) => d.exists);
  }

  Stream<Set<String>> watchBlockedBy(String blockerUid) => _db.blocks
      .where('blockerId', isEqualTo: blockerUid)
      .snapshots()
      .map((s) => s.docs.map((d) => d.data().blockedId).toSet());

  Future<void> report({
    required String reporterUid,
    required ReportTargetType type,
    required String targetId,
    required String reason,
  }) =>
      _db.reports
          .doc(DocIds.report(reporterUid, targetId))
          .set(Report(id: '', reporterId: reporterUid, targetType: type, targetId: targetId, reason: reason));
}
