import 'package:egyptory/core/firestore/db.dart';
import 'package:egyptory/core/models/enums.dart';
import 'package:egyptory/features/safety/data/safety_repository.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('a reporter can create only one report per target', () async {
    final firestore = FakeFirebaseFirestore();
    final repository = SafetyRepository(Db(firestore));

    Future<void> report(String reason) => repository.report(
          reporterUid: 'traveler-1',
          type: ReportTargetType.photo,
          targetId: 'photo-1',
          reason: reason,
        );

    await report('spam');
    await report('privacy');

    final reports = await firestore.collection('reports').get();
    expect(reports.docs, hasLength(1));
    expect(reports.docs.single.id, 'traveler-1_photo-1');
  });
}
