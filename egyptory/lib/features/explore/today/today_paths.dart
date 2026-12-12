import '../../../core/router/routes.dart';

/// OWNER: Rana Ali. The path of Explore today (kept here so routes.dart, a
/// shared file, doesn't change): /explore/today, with `?cityId=` from a city hub.
String exploreTodayPath({String? cityId}) =>
    cityId == null ? AppRoutes.exploreToday : '${AppRoutes.exploreToday}?cityId=${Uri.encodeQueryComponent(cityId)}';
