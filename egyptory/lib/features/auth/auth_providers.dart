import 'package:firebase_auth/firebase_auth.dart';
import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';

import '../../core/firestore/db.dart';
import '../passport/data/check_in_service.dart';
import '../profile/data/profile_repository.dart';
import '../restaurants/data/restaurant_repository.dart';
import '../reviews/data/review_repository.dart';
import '../safety/data/safety_repository.dart';
import 'data/auth_repository.dart';

/// OWNER: Mahmoud Magdy. Every provider of the "accounts, restaurants and
/// reviews" module. Spread into the root MultiProvider by app.dart.
/// Add your new repositories/state here; you don't need to touch app.dart.
final List<SingleChildWidget> accountsModuleProviders = [
  Provider<AuthRepository>(create: (c) => AuthRepository(c.read<FirebaseAuth>())),
  Provider<ProfileRepository>(create: (c) => ProfileRepository(c.read<Db>())),
  Provider<RestaurantRepository>(create: (c) => RestaurantRepository(c.read<Db>())),
  Provider<ReviewRepository>(create: (c) => ReviewRepository(c.read<Db>())),
  Provider<CheckInService>(create: (c) => FirestoreCheckInService(c.read<Db>())),
  Provider<SafetyRepository>(create: (c) => SafetyRepository(c.read<Db>())),
];
