import 'package:firebase_storage/firebase_storage.dart';
import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';

import '../../core/firestore/db.dart';
import '../../core/services/location_service.dart';
import '../../core/state/session_state.dart';
import '../album/data/photo_repository.dart';
import '../join/data/join_request_repository.dart';
import '../meeting_point/data/member_location_publisher.dart';
import 'data/trip_repository.dart';

/// OWNER: Mahmoud Ashraf. Every provider of the "group trips and joining"
/// module. Spread into the root MultiProvider by app.dart.
/// (NotificationService is provided by app.dart itself because tests swap it.)
final List<SingleChildWidget> tripsModuleProviders = [
  Provider<TripRepository>(create: (c) => TripRepository(c.read<Db>())),
  Provider<JoinRequestRepository>(create: (c) => JoinRequestRepository(c.read<Db>())),
  Provider<PhotoRepository>(create: (c) => PhotoRepository(c.read<Db>(), () => c.read<FirebaseStorage>())),
  Provider<MemberLocationPublisher>(
    create: (c) {
      final publisher = MemberLocationPublisher(c.read<Db>(), c.read<LocationService>());
      final session = c.read<SessionState>();
      // Signed out or switched account: stop writing the old user's position.
      session.addListener(() {
        final uid = publisher.publishingUid;
        if (uid != null && uid != session.uid) publisher.stop();
      });
      return publisher;
    },
    dispose: (_, p) => p.stop(),
  ),
];
