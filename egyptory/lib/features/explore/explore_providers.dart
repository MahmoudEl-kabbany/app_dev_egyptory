import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';

import '../../core/firestore/db.dart';
import '../matching/matching_service.dart';
import '../place/data/review_summary_service.dart';
import '../planner/planner_service.dart';
import '../snap/snap_service.dart';
import 'data/places_repository.dart';

/// OWNER: Rana Ali. Every provider of the "explore, AI and design" module.
///
/// The contracts are registered by their ABSTRACT type, so swapping a stub
/// for the real implementation is a one-line change here and no consumer
/// changes:
///   `Provider<PlannerService>(create: (c) => GeminiPlannerService(...))`
final List<SingleChildWidget> exploreModuleProviders = [
  Provider<PlacesRepository>(create: (c) => PlacesRepository(c.read<Db>())),
  Provider<PlannerService>(create: (c) => StubPlannerService(c.read<PlacesRepository>())),
  Provider<MatchingService>(create: (_) => StubMatchingService()),
  Provider<ReviewSummaryService>(create: (_) => StubReviewSummaryService()),
  Provider<NarrationPlayer>(create: (_) => NarrationPlayer(), dispose: (_, p) => p.stop()),
];
