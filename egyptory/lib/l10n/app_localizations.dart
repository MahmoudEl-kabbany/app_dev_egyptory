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

  /// No description provided for @trips_upcoming.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get trips_upcoming;

  /// No description provided for @trips_past.
  ///
  /// In en, this message translates to:
  /// **'Past'**
  String get trips_past;

  /// No description provided for @trips_empty.
  ///
  /// In en, this message translates to:
  /// **'No trips yet. Plan one or join your friends.'**
  String get trips_empty;

  /// No description provided for @trips_dayCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day} other{{count} days}}'**
  String trips_dayCount(int count);

  /// No description provided for @trips_memberCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 traveler} other{{count} travelers}}'**
  String trips_memberCount(int count);

  /// No description provided for @trips_planYourTrip.
  ///
  /// In en, this message translates to:
  /// **'Plan your {city} trip'**
  String trips_planYourTrip(String city);

  /// No description provided for @trips_chooseCity.
  ///
  /// In en, this message translates to:
  /// **'Choose a city'**
  String get trips_chooseCity;

  /// No description provided for @trips_titleLabel.
  ///
  /// In en, this message translates to:
  /// **'Trip name'**
  String get trips_titleLabel;

  /// No description provided for @trips_startDate.
  ///
  /// In en, this message translates to:
  /// **'Start date'**
  String get trips_startDate;

  /// No description provided for @trips_days.
  ///
  /// In en, this message translates to:
  /// **'Days'**
  String get trips_days;

  /// No description provided for @trips_yourTastes.
  ///
  /// In en, this message translates to:
  /// **'Your tastes (the AI merges everyone\'s)'**
  String get trips_yourTastes;

  /// No description provided for @trips_pace.
  ///
  /// In en, this message translates to:
  /// **'Pace'**
  String get trips_pace;

  /// No description provided for @trips_paceSlow.
  ///
  /// In en, this message translates to:
  /// **'Slow'**
  String get trips_paceSlow;

  /// No description provided for @trips_paceMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get trips_paceMedium;

  /// No description provided for @trips_paceFast.
  ///
  /// In en, this message translates to:
  /// **'Fast'**
  String get trips_paceFast;

  /// No description provided for @trips_premiumNoFeatured.
  ///
  /// In en, this message translates to:
  /// **'Premium: no featured places, stops are chosen by rating and fit only'**
  String get trips_premiumNoFeatured;

  /// No description provided for @trips_generate.
  ///
  /// In en, this message translates to:
  /// **'Generate my plan'**
  String get trips_generate;

  /// No description provided for @trips_generating.
  ///
  /// In en, this message translates to:
  /// **'Building your plan…'**
  String get trips_generating;

  /// No description provided for @trips_planFailed.
  ///
  /// In en, this message translates to:
  /// **'Trip created, but the plan couldn\'t be generated: {error}'**
  String trips_planFailed(String error);

  /// No description provided for @trips_invite.
  ///
  /// In en, this message translates to:
  /// **'Invite friends'**
  String get trips_invite;

  /// No description provided for @trips_inviteCode.
  ///
  /// In en, this message translates to:
  /// **'Invite code'**
  String get trips_inviteCode;

  /// No description provided for @trips_shareInvite.
  ///
  /// In en, this message translates to:
  /// **'Share invite'**
  String get trips_shareInvite;

  /// No description provided for @trips_accessLabel.
  ///
  /// In en, this message translates to:
  /// **'Friends who join can'**
  String get trips_accessLabel;

  /// No description provided for @trips_accessEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get trips_accessEdit;

  /// No description provided for @trips_accessVote.
  ///
  /// In en, this message translates to:
  /// **'Vote'**
  String get trips_accessVote;

  /// No description provided for @trips_accessView.
  ///
  /// In en, this message translates to:
  /// **'View only'**
  String get trips_accessView;

  /// No description provided for @trips_shareText.
  ///
  /// In en, this message translates to:
  /// **'Join my {city} trip on Egyptory! Open {link} or enter the code {code} in the app.'**
  String trips_shareText(String city, String link, String code);

  /// No description provided for @trips_enterCode.
  ///
  /// In en, this message translates to:
  /// **'Enter the 6-character code'**
  String get trips_enterCode;

  /// No description provided for @trips_scanQr.
  ///
  /// In en, this message translates to:
  /// **'Scan QR code'**
  String get trips_scanQr;

  /// No description provided for @trips_join.
  ///
  /// In en, this message translates to:
  /// **'Join'**
  String get trips_join;

  /// No description provided for @trips_invalidCode.
  ///
  /// In en, this message translates to:
  /// **'This invite code doesn\'t exist.'**
  String get trips_invalidCode;

  /// No description provided for @trips_alreadyMember.
  ///
  /// In en, this message translates to:
  /// **'You\'re already in this trip.'**
  String get trips_alreadyMember;

  /// No description provided for @trips_youreInvited.
  ///
  /// In en, this message translates to:
  /// **'You\'re invited'**
  String get trips_youreInvited;

  /// No description provided for @trips_openTrip.
  ///
  /// In en, this message translates to:
  /// **'Open trip'**
  String get trips_openTrip;

  /// No description provided for @trips_pickTastes.
  ///
  /// In en, this message translates to:
  /// **'Pick your tastes'**
  String get trips_pickTastes;

  /// No description provided for @trips_joinedAs.
  ///
  /// In en, this message translates to:
  /// **'You\'ll join with {access} access'**
  String trips_joinedAs(String access);

  /// No description provided for @trips_dayN.
  ///
  /// In en, this message translates to:
  /// **'Day {n}'**
  String trips_dayN(int n);

  /// No description provided for @trips_live.
  ///
  /// In en, this message translates to:
  /// **'Live'**
  String get trips_live;

  /// No description provided for @trips_conflicts.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Group match · 1 conflict} other{Group match · {count} conflicts}}'**
  String trips_conflicts(int count);

  /// No description provided for @trips_boost.
  ///
  /// In en, this message translates to:
  /// **'Boost'**
  String get trips_boost;

  /// No description provided for @trips_veto.
  ///
  /// In en, this message translates to:
  /// **'Veto'**
  String get trips_veto;

  /// No description provided for @trips_proposedByAi.
  ///
  /// In en, this message translates to:
  /// **'Proposed by AI'**
  String get trips_proposedByAi;

  /// No description provided for @trips_proposedBy.
  ///
  /// In en, this message translates to:
  /// **'Proposed by {name}'**
  String trips_proposedBy(String name);

  /// No description provided for @trips_voteTally.
  ///
  /// In en, this message translates to:
  /// **'{boosts} boosts · {vetoes} vetoes'**
  String trips_voteTally(int boosts, int vetoes);

  /// No description provided for @trips_lockPlan.
  ///
  /// In en, this message translates to:
  /// **'Lock plan (organizer)'**
  String get trips_lockPlan;

  /// No description provided for @trips_lockConfirm.
  ///
  /// In en, this message translates to:
  /// **'Lock the plan? Members won\'t be able to edit stops or vote.'**
  String get trips_lockConfirm;

  /// No description provided for @trips_unlockPlan.
  ///
  /// In en, this message translates to:
  /// **'Unlock plan'**
  String get trips_unlockPlan;

  /// No description provided for @trips_locked.
  ///
  /// In en, this message translates to:
  /// **'Plan locked'**
  String get trips_locked;

  /// No description provided for @trips_addStop.
  ///
  /// In en, this message translates to:
  /// **'Add stop'**
  String get trips_addStop;

  /// No description provided for @trips_removeStop.
  ///
  /// In en, this message translates to:
  /// **'Remove stop'**
  String get trips_removeStop;

  /// No description provided for @trips_walkMin.
  ///
  /// In en, this message translates to:
  /// **'{min} min walk'**
  String trips_walkMin(int min);

  /// No description provided for @trips_dayPlan.
  ///
  /// In en, this message translates to:
  /// **'Day plan'**
  String get trips_dayPlan;

  /// No description provided for @trips_rebuildFromHere.
  ///
  /// In en, this message translates to:
  /// **'Rebuild from here'**
  String get trips_rebuildFromHere;

  /// No description provided for @trips_markCompleted.
  ///
  /// In en, this message translates to:
  /// **'Mark trip completed'**
  String get trips_markCompleted;

  /// No description provided for @trips_completedBanner.
  ///
  /// In en, this message translates to:
  /// **'Trip done! Rate the places and your trip mates.'**
  String get trips_completedBanner;

  /// No description provided for @trips_rateTrip.
  ///
  /// In en, this message translates to:
  /// **'Rate the trip'**
  String get trips_rateTrip;

  /// No description provided for @trips_leave.
  ///
  /// In en, this message translates to:
  /// **'Leave trip'**
  String get trips_leave;

  /// No description provided for @trips_leaveConfirm.
  ///
  /// In en, this message translates to:
  /// **'Leave this trip? You\'ll need a new invite to come back.'**
  String get trips_leaveConfirm;

  /// No description provided for @trips_noStops.
  ///
  /// In en, this message translates to:
  /// **'No stops for this day yet.'**
  String get trips_noStops;

  /// No description provided for @trips_menuRequests.
  ///
  /// In en, this message translates to:
  /// **'Join requests'**
  String get trips_menuRequests;

  /// No description provided for @trips_menuMeet.
  ///
  /// In en, this message translates to:
  /// **'Meeting point'**
  String get trips_menuMeet;

  /// No description provided for @trips_menuAlbum.
  ///
  /// In en, this message translates to:
  /// **'Egyptures album'**
  String get trips_menuAlbum;

  /// No description provided for @trips_settings.
  ///
  /// In en, this message translates to:
  /// **'Trip settings'**
  String get trips_settings;

  /// No description provided for @trips_confirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get trips_confirm;

  /// No description provided for @trips_viewOnly.
  ///
  /// In en, this message translates to:
  /// **'You can view this plan'**
  String get trips_viewOnly;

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
