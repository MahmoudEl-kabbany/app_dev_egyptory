import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';

import '../../core/firestore/db.dart';
import '../../core/services/gemini_client.dart';
import '../../core/services/local_cache.dart';
import '../../core/services/osrm_service.dart';
import '../../core/state/session_state.dart';
import '../matching/gemini_matching_service.dart';
import '../matching/matching_service.dart';
import '../place/data/gemini_review_summary_service.dart';
import '../place/data/review_summary_service.dart';
import '../planner/gemini_planner_service.dart';
import '../planner/planner_service.dart';
import '../snap/gemini_snap_service.dart';
import '../snap/snap_context.dart';
import '../snap/snap_devices.dart';
import '../snap/snap_service.dart';
import 'data/places_repository.dart';
import 'today/today_planner.dart';

/// Switch back to the offline stub planner (first four places, nearest
/// neighbour, no AI) for offline demos: `flutter run --dart-define=STUB_PLANNER=true`.
const bool useStubPlanner = bool.fromEnvironment('STUB_PLANNER');

/// The planner the app uses: the AI planner, or the stub when [stub] is set.
PlannerService buildPlannerService(
  PlacesRepository places, {
  required GeminiClient gemini,
  required OsrmService osrm,
  bool Function()? isPremium,
  bool stub = useStubPlanner,
}) =>
    stub
        ? StubPlannerService(places)
        : GeminiPlannerService.fromServices(places: places, gemini: gemini, osrm: osrm, isPremium: isPremium);

/// OWNER: Rana Ali. Every provider of the "explore, AI and design" module.
///
/// The contracts are registered by their ABSTRACT type, so swapping a stub
/// for the real implementation is a one-line change here and no consumer
/// changes:
///   `Provider<PlannerService>(create: (c) => GeminiPlannerService(...))`
/// (done: see [buildPlannerService])
final List<SingleChildWidget> exploreModuleProviders = [
  Provider<PlacesRepository>(create: (c) => PlacesRepository(c.read<Db>())),
  Provider<PlannerService>(
    create: (c) => buildPlannerService(
      c.read<PlacesRepository>(),
      gemini: c.read<GeminiClient>(),
      osrm: c.read<OsrmService>(),
      isPremium: () => c.read<SessionState>().isPremium,
    ),
  ),
  Provider<TodayPlanner>(
    create: (c) => buildTodayPlanner(
      places: c.read<PlacesRepository>(),
      gemini: c.read<GeminiClient>(),
      osrm: c.read<OsrmService>(),
      db: c.read<Db>(),
      uid: () => c.read<SessionState>().uid,
      isPremium: () => c.read<SessionState>().isPremium,
      stub: useStubPlanner,
    ),
  ),
  Provider<MatchingService>(
    create: (c) => buildMatchingService(
      gemini: c.read<GeminiClient>(),
      db: c.read<Db>(),
      places: c.read<PlacesRepository>(),
      uid: () => c.read<SessionState>().uid,
    ),
  ),
  Provider<ReviewSummaryService>(
    create: (c) => buildReviewSummaryService(
      gemini: c.read<GeminiClient>(),
      db: c.read<Db>(),
      uid: () => c.read<SessionState>().uid,
    ),
  ),
  Provider<NarrationPlayer>(create: (_) => NarrationPlayer(), dispose: (_, p) => p.stop()),
  ChangeNotifierProvider<SimulatedLocation>(create: (_) => SimulatedLocation()),
  Provider<SnapDevices>(create: (_) => SnapDevices()),
  Provider<SnapService>(
    create: (c) => buildSnapService(
      gemini: c.read<GeminiClient>(),
      db: c.read<Db>(),
      cache: c.read<LocalCache>(),
      uid: () => c.read<SessionState>().uid,
    ),
  ),
];
