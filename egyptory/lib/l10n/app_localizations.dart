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

  /// No description provided for @common_errorPermission.
  ///
  /// In en, this message translates to:
  /// **'You don\'t have access to this. It may be private, or your access changed.'**
  String get common_errorPermission;

  /// No description provided for @common_errorNetwork.
  ///
  /// In en, this message translates to:
  /// **'No connection. Check your internet and try again.'**
  String get common_errorNetwork;

  /// No description provided for @common_errorNotFound.
  ///
  /// In en, this message translates to:
  /// **'This doesn\'t exist anymore.'**
  String get common_errorNotFound;

  /// No description provided for @common_errorBusy.
  ///
  /// In en, this message translates to:
  /// **'Too many requests right now. Wait a moment and try again.'**
  String get common_errorBusy;

  /// No description provided for @common_errorTimeout.
  ///
  /// In en, this message translates to:
  /// **'This is taking too long. Please try again.'**
  String get common_errorTimeout;

  /// No description provided for @common_errorSignIn.
  ///
  /// In en, this message translates to:
  /// **'Please sign in again to continue.'**
  String get common_errorSignIn;

  /// No description provided for @common_errorGeneric.
  ///
  /// In en, this message translates to:
  /// **'Please try again. If it keeps happening, restart the app.'**
  String get common_errorGeneric;

  /// No description provided for @common_errorDetails.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get common_errorDetails;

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

  /// No description provided for @trips_public.
  ///
  /// In en, this message translates to:
  /// **'Public plan'**
  String get trips_public;

  /// No description provided for @trips_publicHint.
  ///
  /// In en, this message translates to:
  /// **'Travelers can find this plan and ask to join.'**
  String get trips_publicHint;

  /// No description provided for @trips_limits.
  ///
  /// In en, this message translates to:
  /// **'Who can ask to join'**
  String get trips_limits;

  /// No description provided for @trips_womenOnly.
  ///
  /// In en, this message translates to:
  /// **'Women only'**
  String get trips_womenOnly;

  /// No description provided for @trips_ageRange.
  ///
  /// In en, this message translates to:
  /// **'Age range'**
  String get trips_ageRange;

  /// No description provided for @trips_anyAge.
  ///
  /// In en, this message translates to:
  /// **'Any age'**
  String get trips_anyAge;

  /// No description provided for @trips_maxMembers.
  ///
  /// In en, this message translates to:
  /// **'Max members'**
  String get trips_maxMembers;

  /// No description provided for @trips_noLimit.
  ///
  /// In en, this message translates to:
  /// **'No limit'**
  String get trips_noLimit;

  /// No description provided for @trips_saved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get trips_saved;

  /// No description provided for @join_title.
  ///
  /// In en, this message translates to:
  /// **'Join a trip'**
  String get join_title;

  /// No description provided for @join_forYou.
  ///
  /// In en, this message translates to:
  /// **'For you'**
  String get join_forYou;

  /// No description provided for @join_all.
  ///
  /// In en, this message translates to:
  /// **'All plans'**
  String get join_all;

  /// No description provided for @join_solo.
  ///
  /// In en, this message translates to:
  /// **'Solo travelers'**
  String get join_solo;

  /// No description provided for @join_match.
  ///
  /// In en, this message translates to:
  /// **'{percent}% match'**
  String join_match(int percent);

  /// No description provided for @join_request.
  ///
  /// In en, this message translates to:
  /// **'Request to join'**
  String get join_request;

  /// No description provided for @join_requested.
  ///
  /// In en, this message translates to:
  /// **'Requested'**
  String get join_requested;

  /// No description provided for @join_cancelRequest.
  ///
  /// In en, this message translates to:
  /// **'Cancel request'**
  String get join_cancelRequest;

  /// No description provided for @join_openTrip.
  ///
  /// In en, this message translates to:
  /// **'Open trip'**
  String get join_openTrip;

  /// No description provided for @join_rejected.
  ///
  /// In en, this message translates to:
  /// **'Not this time'**
  String get join_rejected;

  /// No description provided for @join_viewPlan.
  ///
  /// In en, this message translates to:
  /// **'View plan'**
  String get join_viewPlan;

  /// No description provided for @join_noPlans.
  ///
  /// In en, this message translates to:
  /// **'No public plans you can join here yet. Try another city.'**
  String get join_noPlans;

  /// No description provided for @join_ages.
  ///
  /// In en, this message translates to:
  /// **'Ages {min}–{max}'**
  String join_ages(int min, int max);

  /// No description provided for @join_agesFrom.
  ///
  /// In en, this message translates to:
  /// **'Ages {min}+'**
  String join_agesFrom(int min);

  /// No description provided for @join_agesUpTo.
  ///
  /// In en, this message translates to:
  /// **'Up to {max}'**
  String join_agesUpTo(int max);

  /// No description provided for @join_spots.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 spot left} other{{count} spots left}}'**
  String join_spots(int count);

  /// No description provided for @join_myTastes.
  ///
  /// In en, this message translates to:
  /// **'Your tastes'**
  String get join_myTastes;

  /// No description provided for @join_pickTastesHint.
  ///
  /// In en, this message translates to:
  /// **'Pick your tastes to see how well each plan matches you.'**
  String get join_pickTastesHint;

  /// No description provided for @join_requestSent.
  ///
  /// In en, this message translates to:
  /// **'Request sent to the organizer'**
  String get join_requestSent;

  /// No description provided for @join_requestsTitle.
  ///
  /// In en, this message translates to:
  /// **'Join requests'**
  String get join_requestsTitle;

  /// No description provided for @join_noRequests.
  ///
  /// In en, this message translates to:
  /// **'No pending requests.'**
  String get join_noRequests;

  /// No description provided for @join_accept.
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get join_accept;

  /// No description provided for @join_reject.
  ///
  /// In en, this message translates to:
  /// **'Reject'**
  String get join_reject;

  /// No description provided for @join_accepted.
  ///
  /// In en, this message translates to:
  /// **'{name} joined the trip'**
  String join_accepted(String name);

  /// No description provided for @join_whoCanRequest.
  ///
  /// In en, this message translates to:
  /// **'Who can request'**
  String get join_whoCanRequest;

  /// No description provided for @join_everyone.
  ///
  /// In en, this message translates to:
  /// **'Everyone'**
  String get join_everyone;

  /// No description provided for @join_privateHint.
  ///
  /// In en, this message translates to:
  /// **'This plan is private. Make it public so travelers can find it and request to join.'**
  String get join_privateHint;

  /// No description provided for @join_preview.
  ///
  /// In en, this message translates to:
  /// **'Plan preview'**
  String get join_preview;

  /// No description provided for @notif_open.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get notif_open;

  /// No description provided for @meet_share.
  ///
  /// In en, this message translates to:
  /// **'Share my location'**
  String get meet_share;

  /// No description provided for @meet_shareHint.
  ///
  /// In en, this message translates to:
  /// **'Only members of this trip see it. Turn it off anytime.'**
  String get meet_shareHint;

  /// No description provided for @meet_fairPoint.
  ///
  /// In en, this message translates to:
  /// **'AI fair point'**
  String get meet_fairPoint;

  /// No description provided for @meet_fairNeedOne.
  ///
  /// In en, this message translates to:
  /// **'Nobody is sharing a location yet.'**
  String get meet_fairNeedOne;

  /// No description provided for @meet_fairSet.
  ///
  /// In en, this message translates to:
  /// **'Meeting point set: {place}'**
  String meet_fairSet(String place);

  /// No description provided for @meet_point.
  ///
  /// In en, this message translates to:
  /// **'Meeting point'**
  String get meet_point;

  /// No description provided for @meet_noPoint.
  ///
  /// In en, this message translates to:
  /// **'No meeting point yet. Long-press the map or use AI fair point.'**
  String get meet_noPoint;

  /// No description provided for @meet_pinned.
  ///
  /// In en, this message translates to:
  /// **'Pinned spot'**
  String get meet_pinned;

  /// No description provided for @meet_notSharing.
  ///
  /// In en, this message translates to:
  /// **'Not sharing'**
  String get meet_notSharing;

  /// No description provided for @meet_away.
  ///
  /// In en, this message translates to:
  /// **'{km} km · {min} min walk'**
  String meet_away(String km, int min);

  /// No description provided for @meet_you.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get meet_you;

  /// No description provided for @meet_simulated.
  ///
  /// In en, this message translates to:
  /// **'Simulated'**
  String get meet_simulated;

  /// No description provided for @meet_permissionDenied.
  ///
  /// In en, this message translates to:
  /// **'Location permission is off. Turn it on in Settings to share.'**
  String get meet_permissionDenied;

  /// No description provided for @album_title.
  ///
  /// In en, this message translates to:
  /// **'Egyptures'**
  String get album_title;

  /// No description provided for @album_all.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get album_all;

  /// No description provided for @album_group.
  ///
  /// In en, this message translates to:
  /// **'Group'**
  String get album_group;

  /// No description provided for @album_onlyMe.
  ///
  /// In en, this message translates to:
  /// **'Only me'**
  String get album_onlyMe;

  /// No description provided for @album_add.
  ///
  /// In en, this message translates to:
  /// **'Add photos'**
  String get album_add;

  /// No description provided for @album_empty.
  ///
  /// In en, this message translates to:
  /// **'No photos yet. Add the first one!'**
  String get album_empty;

  /// No description provided for @album_gallery.
  ///
  /// In en, this message translates to:
  /// **'Gallery'**
  String get album_gallery;

  /// No description provided for @album_camera.
  ///
  /// In en, this message translates to:
  /// **'Camera'**
  String get album_camera;

  /// No description provided for @album_uploading.
  ///
  /// In en, this message translates to:
  /// **'Uploading {done}/{total}…'**
  String album_uploading(int done, int total);

  /// No description provided for @album_uploaded.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 photo added} other{{count} photos added}}'**
  String album_uploaded(int count);

  /// No description provided for @album_whoCanSee.
  ///
  /// In en, this message translates to:
  /// **'Who can see this photo?'**
  String get album_whoCanSee;

  /// No description provided for @album_visOnlyMeHint.
  ///
  /// In en, this message translates to:
  /// **'Only you.'**
  String get album_visOnlyMeHint;

  /// No description provided for @album_visGroup.
  ///
  /// In en, this message translates to:
  /// **'My group'**
  String get album_visGroup;

  /// No description provided for @album_visGroupHint.
  ///
  /// In en, this message translates to:
  /// **'Everyone in this trip.'**
  String get album_visGroupHint;

  /// No description provided for @album_visEveryone.
  ///
  /// In en, this message translates to:
  /// **'Everyone'**
  String get album_visEveryone;

  /// No description provided for @album_visEveryoneHint.
  ///
  /// In en, this message translates to:
  /// **'All travelers, on the place\'s page too.'**
  String get album_visEveryoneHint;

  /// No description provided for @album_tagPlace.
  ///
  /// In en, this message translates to:
  /// **'Place (optional)'**
  String get album_tagPlace;

  /// No description provided for @album_noPlace.
  ///
  /// In en, this message translates to:
  /// **'No place'**
  String get album_noPlace;

  /// No description provided for @album_delete.
  ///
  /// In en, this message translates to:
  /// **'Delete photo'**
  String get album_delete;

  /// No description provided for @album_deleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete this photo for everyone?'**
  String get album_deleteConfirm;

  /// No description provided for @album_report.
  ///
  /// In en, this message translates to:
  /// **'Report photo'**
  String get album_report;

  /// No description provided for @album_reportReason.
  ///
  /// In en, this message translates to:
  /// **'Why are you reporting this photo?'**
  String get album_reportReason;

  /// No description provided for @album_reasonInappropriate.
  ///
  /// In en, this message translates to:
  /// **'Inappropriate'**
  String get album_reasonInappropriate;

  /// No description provided for @album_reasonPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Shows me without my consent'**
  String get album_reasonPrivacy;

  /// No description provided for @album_reasonSpam.
  ///
  /// In en, this message translates to:
  /// **'Spam or unrelated'**
  String get album_reasonSpam;

  /// No description provided for @album_reported.
  ///
  /// In en, this message translates to:
  /// **'Thanks, we\'ll review it.'**
  String get album_reported;

  /// No description provided for @album_hidden.
  ///
  /// In en, this message translates to:
  /// **'Hidden after reports'**
  String get album_hidden;

  /// No description provided for @album_by.
  ///
  /// In en, this message translates to:
  /// **'by {name}'**
  String album_by(String name);

  /// No description provided for @loc_simulated.
  ///
  /// In en, this message translates to:
  /// **'Simulated · {place}'**
  String loc_simulated(String place);

  /// No description provided for @loc_gps.
  ///
  /// In en, this message translates to:
  /// **'GPS'**
  String get loc_gps;

  /// No description provided for @loc_title.
  ///
  /// In en, this message translates to:
  /// **'Demo location'**
  String get loc_title;

  /// No description provided for @loc_useSimulated.
  ///
  /// In en, this message translates to:
  /// **'Simulated location'**
  String get loc_useSimulated;

  /// No description provided for @loc_realGps.
  ///
  /// In en, this message translates to:
  /// **'Real GPS'**
  String get loc_realGps;

  /// No description provided for @loc_walkToMeet.
  ///
  /// In en, this message translates to:
  /// **'Walk to the meeting point'**
  String get loc_walkToMeet;

  /// No description provided for @loc_luxor.
  ///
  /// In en, this message translates to:
  /// **'Luxor'**
  String get loc_luxor;

  /// No description provided for @loc_cairo.
  ///
  /// In en, this message translates to:
  /// **'Cairo'**
  String get loc_cairo;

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
