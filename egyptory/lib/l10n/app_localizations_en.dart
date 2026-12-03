// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Egyptory';

  @override
  String get common_save => 'Save';

  @override
  String get common_cancel => 'Cancel';

  @override
  String get common_retry => 'Retry';

  @override
  String get common_loading => 'Loading…';

  @override
  String get common_error => 'Something went wrong';

  @override
  String get common_empty => 'Nothing here yet';

  @override
  String get common_featured => 'Featured';

  @override
  String get common_local => 'Local';

  @override
  String get common_comingSoon => 'Coming soon';

  @override
  String get common_back => 'Back';

  @override
  String get nav_explore => 'Explore';

  @override
  String get nav_trips => 'Trips';

  @override
  String get nav_snap => 'Snap';

  @override
  String get nav_passport => 'Passport';

  @override
  String get nav_profile => 'Profile';

  @override
  String get nav_listing => 'Listing';

  @override
  String get nav_featuring => 'Featuring';

  @override
  String get nav_reviews => 'Reviews';

  @override
  String get auth_signInTitle => 'Welcome back';

  @override
  String get auth_signUpTitle => 'Create your account';

  @override
  String get auth_email => 'Email';

  @override
  String get auth_password => 'Password';

  @override
  String get auth_signIn => 'Sign in';

  @override
  String get auth_signUp => 'Sign up';

  @override
  String get auth_noAccount => 'No account yet? Sign up';

  @override
  String get auth_haveAccount => 'Already have an account? Sign in';

  @override
  String get auth_onboardingTitle => 'Tell us about you';

  @override
  String get auth_displayName => 'Your name';

  @override
  String get auth_roleTraveler => 'I\'m a traveler';

  @override
  String get auth_roleOwner => 'I own a restaurant';

  @override
  String get auth_continue => 'Continue';

  @override
  String get auth_signOut => 'Sign out';

  @override
  String get settings_title => 'Settings';

  @override
  String get settings_language => 'Language';

  @override
  String get settings_arabic => 'العربية';

  @override
  String get settings_english => 'English';

  @override
  String get trips_title => 'Your trips';

  @override
  String get trips_new => 'Plan a trip';

  @override
  String get trips_joinByCode => 'Join with a code';

  @override
  String get trips_joinPublic => 'Join a trip';

  @override
  String get explore_title => 'Where in Egypt next?';

  @override
  String get explore_tapCity => 'Tap a city: the map zooms in';

  @override
  String get explore_featuredPosters => 'Featured posters';

  @override
  String explore_explored(int count, int total) {
    return '$count of $total explored';
  }

  @override
  String get snap_title => 'Snap and Listen';
}
