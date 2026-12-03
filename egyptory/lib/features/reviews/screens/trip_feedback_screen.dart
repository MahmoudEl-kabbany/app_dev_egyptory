import 'package:flutter/material.dart';

import '../../../core/widgets/widgets.dart';

/// OWNER: Mahmoud Magdy. Post-trip feedback (Fig. 9): rate the city, each
/// place visited and each trip mate. Reached from Ashraf's trip screen at
/// AppRoutes.tripFeedback(tripId).
class TripFeedbackScreen extends StatelessWidget {
  const TripFeedbackScreen({super.key, required this.tripId});

  final String tripId;

  @override
  Widget build(BuildContext context) => PlaceholderScreen(
        title: 'How was it?',
        owner: 'Mahmoud Magdy',
        figure: 'Fig. 9',
        description: 'Rate the city overall, places visited (stops of the trip) and trip mates '
            '(ReviewTargetType.tripMate). Shown-as line uses the public profile.',
        params: {'tripId': tripId},
      );
}
