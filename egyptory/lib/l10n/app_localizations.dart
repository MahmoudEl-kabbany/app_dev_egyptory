import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'Egyptory'**
  String get appName;

  /// No description provided for @common_save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get common_save;

  /// No description provided for @common_cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get common_cancel;

  /// No description provided for @common_retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get common_retry;

  /// No description provided for @common_loading.
  ///
  /// In en, this message translates to:
  /// **'Loading…'**
  String get common_loading;

  /// No description provided for @common_error.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get common_error;

  /// No description provided for @common_empty.
  ///
  /// In en, this message translates to:
  /// **'Nothing here yet'**
  String get common_empty;

  /// No description provided for @common_featured.
  ///
  /// In en, this message translates to:
  /// **'Featured'**
  String get common_featured;

  /// No description provided for @common_local.
  ///
  /// In en, this message translates to:
  /// **'Local'**
  String get common_local;

  /// No description provided for @common_comingSoon.
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get common_comingSoon;

  /// No description provided for @common_back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get common_back;

  /// No description provided for @nav_explore.
  ///
  /// In en, this message translates to:
  /// **'Explore'**
  String get nav_explore;

  /// No description provided for @nav_trips.
  ///
  /// In en, this message translates to:
  /// **'Trips'**
  String get nav_trips;

  /// No description provided for @nav_snap.
  ///
  /// In en, this message translates to:
  /// **'Snap'**
  String get nav_snap;

  /// No description provided for @nav_passport.
  ///
  /// In en, this message translates to:
  /// **'Passport'**
  String get nav_passport;

  /// No description provided for @nav_profile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get nav_profile;

  /// No description provided for @nav_listing.
  ///
  /// In en, this message translates to:
  /// **'Listing'**
  String get nav_listing;

  /// No description provided for @nav_featuring.
  ///
  /// In en, this message translates to:
  /// **'Featuring'**
  String get nav_featuring;

  /// No description provided for @nav_reviews.
  ///
  /// In en, this message translates to:
  /// **'Reviews'**
  String get nav_reviews;

  /// No description provided for @auth_signInTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome back'**
  String get auth_signInTitle;

  /// No description provided for @auth_signUpTitle.
  ///
  /// In en, this message translates to:
  /// **'Create your account'**
  String get auth_signUpTitle;

  /// No description provided for @auth_email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get auth_email;

  /// No description provided for @auth_password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get auth_password;

  /// No description provided for @auth_signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get auth_signIn;

  /// No description provided for @auth_signUp.
  ///
  /// In en, this message translates to:
  /// **'Sign up'**
  String get auth_signUp;

  /// No description provided for @auth_noAccount.
  ///
  /// In en, this message translates to:
  /// **'No account yet? Sign up'**
  String get auth_noAccount;

  /// No description provided for @auth_haveAccount.
  ///
  /// In en, this message translates to:
  /// **'Already have an account? Sign in'**
  String get auth_haveAccount;

  /// No description provided for @auth_onboardingTitle.
  ///
  /// In en, this message translates to:
  /// **'Tell us about you'**
  String get auth_onboardingTitle;

  /// No description provided for @auth_displayName.
  ///
  /// In en, this message translates to:
  /// **'Your name'**
  String get auth_displayName;

  /// No description provided for @auth_roleTraveler.
  ///
  /// In en, this message translates to:
  /// **'I\'m a traveler'**
  String get auth_roleTraveler;

  /// No description provided for @auth_roleOwner.
  ///
  /// In en, this message translates to:
  /// **'I own a restaurant'**
  String get auth_roleOwner;

  /// No description provided for @auth_continue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get auth_continue;

  /// No description provided for @auth_signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get auth_signOut;

  /// No description provided for @settings_title.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings_title;

  /// No description provided for @settings_language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settings_language;

  /// No description provided for @settings_arabic.
  ///
  /// In en, this message translates to:
  /// **'العربية'**
  String get settings_arabic;

  /// No description provided for @settings_english.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get settings_english;

  /// No description provided for @trips_title.
  ///
  /// In en, this message translates to:
  /// **'Your trips'**
  String get trips_title;

  /// No description provided for @trips_new.
  ///
  /// In en, this message translates to:
  /// **'Plan a trip'**
  String get trips_new;

  /// No description provided for @trips_joinByCode.
  ///
  /// In en, this message translates to:
  /// **'Join with a code'**
  String get trips_joinByCode;

  /// No description provided for @trips_joinPublic.
  ///
  /// In en, this message translates to:
  /// **'Join a trip'**
  String get trips_joinPublic;

  /// No description provided for @explore_title.
  ///
  /// In en, this message translates to:
  /// **'Where in Egypt next?'**
  String get explore_title;

  /// No description provided for @explore_tapCity.
  ///
  /// In en, this message translates to:
  /// **'Tap a city: the map zooms in'**
  String get explore_tapCity;

  /// No description provided for @explore_featuredPosters.
  ///
  /// In en, this message translates to:
  /// **'Featured posters'**
  String get explore_featuredPosters;

  /// No description provided for @explore_explored.
  ///
  /// In en, this message translates to:
  /// **'{count} of {total} explored'**
  String explore_explored(int count, int total);

  /// No description provided for @snap_title.
  ///
  /// In en, this message translates to:
  /// **'Snap and Listen'**
  String get snap_title;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
