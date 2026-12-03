import 'package:go_router/go_router.dart';

import '../../core/router/routes.dart';
import '../../core/widgets/widgets.dart';

/// OWNER: Rana Ali. Snap and Listen: full screen above the tab bar (opened
/// from the gold camera button).
final List<RouteBase> snapRoutes = [
  GoRoute(
    path: AppRoutes.snap,
    builder: (_, _) => const PlaceholderScreen(
      title: 'Snap and Listen',
      owner: 'Rana Ali',
      figure: 'Fig. 5',
      description: 'Camera/gallery (image_picker) + GPS chip, "Is this…?" chips, hint field with mic '
          '(speech_to_text), audio player (30 s / Go deeper), EN/عربي switch, "Wrong match?".',
    ),
  ),
];
