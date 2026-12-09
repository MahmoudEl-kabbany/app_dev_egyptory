/// Every location in the app, in one place. ALWAYS navigate with these:
///
/// ```dart
/// context.go(AppRoutes.explore);              // switch tab / replace
/// context.push(AppRoutes.trip(tripId));       // open on top (back works)
/// context.push(AppRoutes.newTrip(cityId: 'luxor'));
/// ```
///
/// Never type a path string in a widget. If you add a route, add its
/// constant/builder here AND its GoRoute in your feature's `*_routes.dart`.
///
/// Notifications carry one of these locations in their `route` data field,
/// so tapping a push opens the right screen (see NotificationService).
abstract final class AppRoutes {
  // ---- Boot / auth (Magdy) ---------------------------------------------------
  static const splash = '/splash';
  static const welcome = '/welcome';
  static const signIn = '/sign-in';
  static const signUp = '/sign-up';
  static const onboarding = '/onboarding';

  // ---- Explore tab (Rana) ----------------------------------------------------
  static const explore = '/explore';
  static String city(String cityId) => '/explore/city/$cityId';
  static const exploreToday = '/explore/today';
  static String place(String placeId) => '/explore/place/$placeId';

  // ---- Trips tab (Ashraf) ----------------------------------------------------
  static const trips = '/trips';
  static String newTrip({String? cityId}) => cityId == null ? '/trips/new' : '/trips/new?cityId=$cityId';
  static const joinByCode = '/trips/join';
  static const publicPlans = '/trips/public';
  static String trip(String tripId) => '/trips/$tripId';
  static String tripPlan(String tripId) => '/trips/$tripId/plan';
  static String tripInvite(String tripId) => '/trips/$tripId/invite';
  static String tripRequests(String tripId) => '/trips/$tripId/requests';
  static String tripMeet(String tripId) => '/trips/$tripId/meet';
  static String tripAlbum(String tripId) => '/trips/$tripId/album';
  static String tripFeedback(String tripId) => '/trips/$tripId/feedback'; // screen owned by Magdy

  /// Deep link target for egyptory://invite/<code>
  static String invite(String code) => '/invite/$code';

  // ---- Snap and Listen (Rana), full screen ----------------------------------
  static const snap = '/snap';

  // ---- Passport tab (Magdy) --------------------------------------------------
  static const passport = '/passport';

  // ---- Profile tab (Magdy) ---------------------------------------------------
  static const profile = '/profile';
  static const profileEdit = '/profile/edit';
  static const profilePrivacy = '/profile/privacy';
  static const settings = '/profile/settings';
  static const profileBlocked = '/profile/blocked';
  static String userProfile(String uid) => '/profile/user/$uid';

  // ---- Restaurant owner shell (Magdy) ---------------------------------------
  static const ownerListing = '/owner/listing';
  static const ownerFeaturing = '/owner/featuring';
  static const ownerReviews = '/owner/reviews';
  static const ownerProfile = '/owner/profile';
  static const ownerProfileEdit = '$ownerProfile/edit';
  static const ownerProfilePrivacy = '$ownerProfile/privacy';

  // ---- Debug only ------------------------------------------------------------
  static const dev = '/dev';
}
