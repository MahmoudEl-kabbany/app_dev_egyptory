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

  /// No description provided for @auth_sessionExpired.
  ///
  /// In en, this message translates to:
  /// **'Your session expired. Sign in again to finish setting up your profile.'**
  String get auth_sessionExpired;

  /// No description provided for @auth_forgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get auth_forgotPassword;

  /// No description provided for @auth_resetEmailRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter your email address first.'**
  String get auth_resetEmailRequired;

  /// No description provided for @auth_resetSent.
  ///
  /// In en, this message translates to:
  /// **'If an account exists for that email, a password reset link is on its way.'**
  String get auth_resetSent;

  /// No description provided for @auth_errInvalidCredentials.
  ///
  /// In en, this message translates to:
  /// **'That email and password don\'t match.'**
  String get auth_errInvalidCredentials;

  /// No description provided for @auth_errInvalidEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address.'**
  String get auth_errInvalidEmail;

  /// No description provided for @auth_errEmailInUse.
  ///
  /// In en, this message translates to:
  /// **'An account already uses that email. Try signing in instead.'**
  String get auth_errEmailInUse;

  /// No description provided for @auth_errWeakPassword.
  ///
  /// In en, this message translates to:
  /// **'Choose a stronger password and try again.'**
  String get auth_errWeakPassword;

  /// No description provided for @auth_errUserDisabled.
  ///
  /// In en, this message translates to:
  /// **'This account is disabled. Contact support for help.'**
  String get auth_errUserDisabled;

  /// No description provided for @auth_errTooManyRequests.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Wait a moment and try again.'**
  String get auth_errTooManyRequests;

  /// No description provided for @auth_errNetwork.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t reach the sign-in service. Check your connection and try again.'**
  String get auth_errNetwork;

  /// No description provided for @auth_errGeneric.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t complete that request. Please try again.'**
  String get auth_errGeneric;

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

  /// No description provided for @auth_nameRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter your name to continue.'**
  String get auth_nameRequired;

  /// No description provided for @auth_finish.
  ///
  /// In en, this message translates to:
  /// **'Finish'**
  String get auth_finish;

  /// No description provided for @auth_skip.
  ///
  /// In en, this message translates to:
  /// **'Skip optional details'**
  String get auth_skip;

  /// No description provided for @auth_details.
  ///
  /// In en, this message translates to:
  /// **'Profile details'**
  String get auth_details;

  /// No description provided for @profile_edit.
  ///
  /// In en, this message translates to:
  /// **'Edit profile'**
  String get profile_edit;

  /// No description provided for @profile_privacy.
  ///
  /// In en, this message translates to:
  /// **'Profile privacy'**
  String get profile_privacy;

  /// No description provided for @profile_publicHint.
  ///
  /// In en, this message translates to:
  /// **'Other signed-in people can see your name, role and profile photo. Choose which details they can see.'**
  String get profile_publicHint;

  /// No description provided for @profile_gender.
  ///
  /// In en, this message translates to:
  /// **'Gender'**
  String get profile_gender;

  /// No description provided for @profile_age.
  ///
  /// In en, this message translates to:
  /// **'Age'**
  String get profile_age;

  /// No description provided for @profile_birthYear.
  ///
  /// In en, this message translates to:
  /// **'Birth year'**
  String get profile_birthYear;

  /// No description provided for @profile_yearError.
  ///
  /// In en, this message translates to:
  /// **'Enter a four-digit year from 1900 through this year.'**
  String get profile_yearError;

  /// No description provided for @profile_nationality.
  ///
  /// In en, this message translates to:
  /// **'Nationality'**
  String get profile_nationality;

  /// No description provided for @profile_languages.
  ///
  /// In en, this message translates to:
  /// **'Spoken languages'**
  String get profile_languages;

  /// No description provided for @profile_addLanguage.
  ///
  /// In en, this message translates to:
  /// **'Add a language'**
  String get profile_addLanguage;

  /// No description provided for @profile_homeCity.
  ///
  /// In en, this message translates to:
  /// **'Home city'**
  String get profile_homeCity;

  /// No description provided for @profile_cityUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Cities are unavailable. You can choose one later.'**
  String get profile_cityUnavailable;

  /// No description provided for @profile_none.
  ///
  /// In en, this message translates to:
  /// **'Not specified'**
  String get profile_none;

  /// No description provided for @profile_female.
  ///
  /// In en, this message translates to:
  /// **'Female'**
  String get profile_female;

  /// No description provided for @profile_male.
  ///
  /// In en, this message translates to:
  /// **'Male'**
  String get profile_male;

  /// No description provided for @profile_choosePhoto.
  ///
  /// In en, this message translates to:
  /// **'Choose photo'**
  String get profile_choosePhoto;

  /// No description provided for @profile_changePhoto.
  ///
  /// In en, this message translates to:
  /// **'Change photo'**
  String get profile_changePhoto;

  /// No description provided for @profile_removePhoto.
  ///
  /// In en, this message translates to:
  /// **'Remove photo'**
  String get profile_removePhoto;

  /// No description provided for @profile_saveError.
  ///
  /// In en, this message translates to:
  /// **'Your changes couldn’t be saved. Please try again.'**
  String get profile_saveError;

  /// No description provided for @profile_photoError.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t open this photo. Try a different image.'**
  String get profile_photoError;

  /// No description provided for @profile_photoCleanup.
  ///
  /// In en, this message translates to:
  /// **'Your profile was saved. Retry to finish removing the old photo.'**
  String get profile_photoCleanup;

  /// No description provided for @profile_search.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get profile_search;

  /// No description provided for @profile_clear.
  ///
  /// In en, this message translates to:
  /// **'Clear selection'**
  String get profile_clear;

  /// No description provided for @profile_publicTitle.
  ///
  /// In en, this message translates to:
  /// **'Traveler profile'**
  String get profile_publicTitle;

  /// No description provided for @profile_notFound.
  ///
  /// In en, this message translates to:
  /// **'This profile is not available.'**
  String get profile_notFound;

  /// No description provided for @profile_plansJoined.
  ///
  /// In en, this message translates to:
  /// **'plans joined'**
  String get profile_plansJoined;

  /// No description provided for @profile_tripMateRating.
  ///
  /// In en, this message translates to:
  /// **'trip-mate rating'**
  String get profile_tripMateRating;

  /// No description provided for @profile_citiesExplored.
  ///
  /// In en, this message translates to:
  /// **'cities explored'**
  String get profile_citiesExplored;

  /// No description provided for @profile_recentReviews.
  ///
  /// In en, this message translates to:
  /// **'From trip mates'**
  String get profile_recentReviews;

  /// No description provided for @profile_noReviews.
  ///
  /// In en, this message translates to:
  /// **'No trip-mate reviews yet.'**
  String get profile_noReviews;

  /// No description provided for @profile_blockUser.
  ///
  /// In en, this message translates to:
  /// **'Block'**
  String get profile_blockUser;

  /// No description provided for @profile_unblockUser.
  ///
  /// In en, this message translates to:
  /// **'Unblock'**
  String get profile_unblockUser;

  /// No description provided for @profile_blockConfirm.
  ///
  /// In en, this message translates to:
  /// **'Block this traveler? They won\'t be able to request to join your public trips.'**
  String get profile_blockConfirm;

  /// No description provided for @profile_unblockConfirm.
  ///
  /// In en, this message translates to:
  /// **'Unblock this traveler?'**
  String get profile_unblockConfirm;

  /// No description provided for @profile_blockedUsers.
  ///
  /// In en, this message translates to:
  /// **'Blocked travelers'**
  String get profile_blockedUsers;

  /// No description provided for @profile_noBlockedUsers.
  ///
  /// In en, this message translates to:
  /// **'You haven\'t blocked anyone.'**
  String get profile_noBlockedUsers;

  /// No description provided for @profile_blocked.
  ///
  /// In en, this message translates to:
  /// **'Traveler blocked.'**
  String get profile_blocked;

  /// No description provided for @profile_unblocked.
  ///
  /// In en, this message translates to:
  /// **'Traveler unblocked.'**
  String get profile_unblocked;

  /// No description provided for @profile_safetyActions.
  ///
  /// In en, this message translates to:
  /// **'Profile safety actions'**
  String get profile_safetyActions;

  /// No description provided for @profile_premiumTitle.
  ///
  /// In en, this message translates to:
  /// **'Premium demo access'**
  String get profile_premiumTitle;

  /// No description provided for @profile_premiumHelp.
  ///
  /// In en, this message translates to:
  /// **'Hide featured places from your generated plans.'**
  String get profile_premiumHelp;

  /// No description provided for @safety_report.
  ///
  /// In en, this message translates to:
  /// **'Report'**
  String get safety_report;

  /// No description provided for @safety_reportReason.
  ///
  /// In en, this message translates to:
  /// **'Why are you reporting this?'**
  String get safety_reportReason;

  /// No description provided for @safety_reasonInappropriate.
  ///
  /// In en, this message translates to:
  /// **'Inappropriate'**
  String get safety_reasonInappropriate;

  /// No description provided for @safety_reasonPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Shows me without my consent'**
  String get safety_reasonPrivacy;

  /// No description provided for @safety_reasonSpam.
  ///
  /// In en, this message translates to:
  /// **'Spam or unrelated'**
  String get safety_reasonSpam;

  /// No description provided for @safety_reported.
  ///
  /// In en, this message translates to:
  /// **'Thanks, we\'ll review it.'**
  String get safety_reported;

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

  /// No description provided for @owner_listingCreate.
  ///
  /// In en, this message translates to:
  /// **'Add restaurant'**
  String get owner_listingCreate;

  /// No description provided for @owner_listingEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit listing'**
  String get owner_listingEdit;

  /// No description provided for @owner_listingSelect.
  ///
  /// In en, this message translates to:
  /// **'Restaurant'**
  String get owner_listingSelect;

  /// No description provided for @owner_listingCity.
  ///
  /// In en, this message translates to:
  /// **'City'**
  String get owner_listingCity;

  /// No description provided for @owner_listingNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a restaurant name.'**
  String get owner_listingNameRequired;

  /// No description provided for @owner_listingIdentity.
  ///
  /// In en, this message translates to:
  /// **'Identity'**
  String get owner_listingIdentity;

  /// No description provided for @owner_listingNameEn.
  ///
  /// In en, this message translates to:
  /// **'English display name'**
  String get owner_listingNameEn;

  /// No description provided for @owner_listingNameAr.
  ///
  /// In en, this message translates to:
  /// **'Arabic place name'**
  String get owner_listingNameAr;

  /// No description provided for @owner_listingCuisine.
  ///
  /// In en, this message translates to:
  /// **'Cuisine'**
  String get owner_listingCuisine;

  /// No description provided for @owner_listingPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get owner_listingPhone;

  /// No description provided for @owner_listingLocation.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get owner_listingLocation;

  /// No description provided for @owner_listingChooseLocation.
  ///
  /// In en, this message translates to:
  /// **'Choose location on map'**
  String get owner_listingChooseLocation;

  /// No description provided for @owner_listingDragPin.
  ///
  /// In en, this message translates to:
  /// **'Drag pin to choose the restaurant location'**
  String get owner_listingDragPin;

  /// No description provided for @owner_listingConfirmLocation.
  ///
  /// In en, this message translates to:
  /// **'Use this location'**
  String get owner_listingConfirmLocation;

  /// No description provided for @owner_listingHours.
  ///
  /// In en, this message translates to:
  /// **'Opening hours'**
  String get owner_listingHours;

  /// No description provided for @owner_listingClosed.
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get owner_listingClosed;

  /// No description provided for @owner_listingOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get owner_listingOpen;

  /// No description provided for @owner_listingClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get owner_listingClose;

  /// No description provided for @owner_listingPlannerDetails.
  ///
  /// In en, this message translates to:
  /// **'Planner details'**
  String get owner_listingPlannerDetails;

  /// No description provided for @owner_listingVisitDuration.
  ///
  /// In en, this message translates to:
  /// **'Visit duration (minutes)'**
  String get owner_listingVisitDuration;

  /// No description provided for @owner_listingOutdoor.
  ///
  /// In en, this message translates to:
  /// **'Outdoor seating'**
  String get owner_listingOutdoor;

  /// No description provided for @owner_listingFamilyFriendly.
  ///
  /// In en, this message translates to:
  /// **'Family-friendly'**
  String get owner_listingFamilyFriendly;

  /// No description provided for @owner_listingTags.
  ///
  /// In en, this message translates to:
  /// **'Cuisine and experience tags'**
  String get owner_listingTags;

  /// No description provided for @owner_listingDescriptionEn.
  ///
  /// In en, this message translates to:
  /// **'Description (English)'**
  String get owner_listingDescriptionEn;

  /// No description provided for @owner_listingDescriptionAr.
  ///
  /// In en, this message translates to:
  /// **'Description (Arabic content)'**
  String get owner_listingDescriptionAr;

  /// No description provided for @owner_listingLocationRequired.
  ///
  /// In en, this message translates to:
  /// **'Choose a location on the map.'**
  String get owner_listingLocationRequired;

  /// No description provided for @owner_listingHoursRequired.
  ///
  /// In en, this message translates to:
  /// **'Add at least one valid opening window.'**
  String get owner_listingHoursRequired;

  /// No description provided for @owner_listingSaved.
  ///
  /// In en, this message translates to:
  /// **'Restaurant listing saved.'**
  String get owner_listingSaved;

  /// No description provided for @owner_listingLoadError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load your restaurant listings.'**
  String get owner_listingLoadError;

  /// No description provided for @owner_listingNoRestaurants.
  ///
  /// In en, this message translates to:
  /// **'Add a restaurant to create its planner listing.'**
  String get owner_listingNoRestaurants;

  /// No description provided for @owner_reviewsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No visible restaurant reviews yet.'**
  String get owner_reviewsEmpty;

  /// No description provided for @owner_reviewsTitle.
  ///
  /// In en, this message translates to:
  /// **'Guest reviews'**
  String get owner_reviewsTitle;

  /// No description provided for @owner_featuredTitle.
  ///
  /// In en, this message translates to:
  /// **'Get featured'**
  String get owner_featuredTitle;

  /// No description provided for @owner_featuredPlans.
  ///
  /// In en, this message translates to:
  /// **'Plans this week'**
  String get owner_featuredPlans;

  /// No description provided for @owner_featuredPageTaps.
  ///
  /// In en, this message translates to:
  /// **'Page taps'**
  String get owner_featuredPageTaps;

  /// No description provided for @owner_featuredRating.
  ///
  /// In en, this message translates to:
  /// **'Guest rating'**
  String get owner_featuredRating;

  /// No description provided for @owner_featuredPeriod.
  ///
  /// In en, this message translates to:
  /// **'Campaign length'**
  String get owner_featuredPeriod;

  /// No description provided for @owner_featuredWeek.
  ///
  /// In en, this message translates to:
  /// **'1 week'**
  String get owner_featuredWeek;

  /// No description provided for @owner_featuredMonth.
  ///
  /// In en, this message translates to:
  /// **'1 month'**
  String get owner_featuredMonth;

  /// No description provided for @owner_featuredThreeMonths.
  ///
  /// In en, this message translates to:
  /// **'3 months'**
  String get owner_featuredThreeMonths;

  /// No description provided for @owner_featuredSlots.
  ///
  /// In en, this message translates to:
  /// **'Meal times'**
  String get owner_featuredSlots;

  /// No description provided for @owner_featuredLunch.
  ///
  /// In en, this message translates to:
  /// **'Lunch'**
  String get owner_featuredLunch;

  /// No description provided for @owner_featuredDinner.
  ///
  /// In en, this message translates to:
  /// **'Dinner'**
  String get owner_featuredDinner;

  /// No description provided for @owner_featuredFamilyTrips.
  ///
  /// In en, this message translates to:
  /// **'Family trips'**
  String get owner_featuredFamilyTrips;

  /// No description provided for @owner_featuredActive.
  ///
  /// In en, this message translates to:
  /// **'Campaign active'**
  String get owner_featuredActive;

  /// No description provided for @owner_featuredLive.
  ///
  /// In en, this message translates to:
  /// **'Live'**
  String get owner_featuredLive;

  /// No description provided for @owner_featuredUntil.
  ///
  /// In en, this message translates to:
  /// **'Until {date} · Shown as Featured to travelers'**
  String owner_featuredUntil(String date);

  /// No description provided for @owner_businessOwner.
  ///
  /// In en, this message translates to:
  /// **'Business owner'**
  String get owner_businessOwner;

  /// No description provided for @owner_featuredPending.
  ///
  /// In en, this message translates to:
  /// **'Request pending'**
  String get owner_featuredPending;

  /// No description provided for @owner_featuredExpired.
  ///
  /// In en, this message translates to:
  /// **'Campaign expired'**
  String get owner_featuredExpired;

  /// No description provided for @owner_featuredRejected.
  ///
  /// In en, this message translates to:
  /// **'Request rejected'**
  String get owner_featuredRejected;

  /// No description provided for @owner_featuredRequest.
  ///
  /// In en, this message translates to:
  /// **'Request featuring'**
  String get owner_featuredRequest;

  /// No description provided for @owner_featuredNoRestaurant.
  ///
  /// In en, this message translates to:
  /// **'Create a restaurant listing before requesting featuring.'**
  String get owner_featuredNoRestaurant;

  /// No description provided for @owner_featuredCallout.
  ///
  /// In en, this message translates to:
  /// **'Featured restaurants are considered when they fit the trip route, opening hours, tastes, and campaign audience. Premium plans exclude featured places.'**
  String get owner_featuredCallout;

  /// No description provided for @owner_featuredRequestSent.
  ///
  /// In en, this message translates to:
  /// **'Featuring request sent. Valid requests are approved automatically.'**
  String get owner_featuredRequestSent;

  /// No description provided for @owner_featuredRequestFailed.
  ///
  /// In en, this message translates to:
  /// **'The featuring request couldn\'t be sent.'**
  String get owner_featuredRequestFailed;

  /// No description provided for @owner_featuredSelectSlot.
  ///
  /// In en, this message translates to:
  /// **'Choose lunch or dinner.'**
  String get owner_featuredSelectSlot;

  /// No description provided for @trips_familyTrip.
  ///
  /// In en, this message translates to:
  /// **'Family trip'**
  String get trips_familyTrip;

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

  /// No description provided for @trips_planningHint.
  ///
  /// In en, this message translates to:
  /// **'Planning your days… this can take up to 15 seconds.'**
  String get trips_planningHint;

  /// No description provided for @trips_noPlacesCity.
  ///
  /// In en, this message translates to:
  /// **'No places here yet for this city.'**
  String get trips_noPlacesCity;

  /// No description provided for @trips_stepOf.
  ///
  /// In en, this message translates to:
  /// **'Step {step} of {total}'**
  String trips_stepOf(int step, int total);

  /// No description provided for @trips_daysAndGroup.
  ///
  /// In en, this message translates to:
  /// **'Days and group'**
  String get trips_daysAndGroup;

  /// No description provided for @trips_everyonesTastes.
  ///
  /// In en, this message translates to:
  /// **'Everyone\'s tastes (AI merges them)'**
  String get trips_everyonesTastes;

  /// No description provided for @trips_invitePlus.
  ///
  /// In en, this message translates to:
  /// **'+ invite'**
  String get trips_invitePlus;

  /// No description provided for @trips_inviteAfter.
  ///
  /// In en, this message translates to:
  /// **'Invite friends from the plan once it\'s ready.'**
  String get trips_inviteAfter;

  /// No description provided for @trips_startsOn.
  ///
  /// In en, this message translates to:
  /// **'Starts {date}'**
  String trips_startsOn(String date);

  /// No description provided for @trips_groupMatch.
  ///
  /// In en, this message translates to:
  /// **'Group match'**
  String get trips_groupMatch;

  /// No description provided for @trips_groupHappy.
  ///
  /// In en, this message translates to:
  /// **'Everyone\'s tastes fit today\'s plan.'**
  String get trips_groupHappy;

  /// No description provided for @trips_fixIt.
  ///
  /// In en, this message translates to:
  /// **'Fix it'**
  String get trips_fixIt;

  /// No description provided for @trips_boostedBy.
  ///
  /// In en, this message translates to:
  /// **'Boosted by {name}'**
  String trips_boostedBy(String name);

  /// No description provided for @trips_votedOf.
  ///
  /// In en, this message translates to:
  /// **'voted {count} of {total}'**
  String trips_votedOf(int count, int total);

  /// No description provided for @trips_vote.
  ///
  /// In en, this message translates to:
  /// **'Vote'**
  String get trips_vote;

  /// No description provided for @trips_daysInCity.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day in {city}} other{{count} days in {city}}}'**
  String trips_daysInCity(int count, String city);

  /// No description provided for @trips_aiOrdered.
  ///
  /// In en, this message translates to:
  /// **'AI ordered by distance, hours and heat'**
  String get trips_aiOrdered;

  /// No description provided for @trips_taxiMin.
  ///
  /// In en, this message translates to:
  /// **'{min} min by taxi'**
  String trips_taxiMin(int min);

  /// No description provided for @trips_openTimeline.
  ///
  /// In en, this message translates to:
  /// **'Day timeline'**
  String get trips_openTimeline;

  /// No description provided for @trips_moreActions.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get trips_moreActions;

  /// No description provided for @trips_completedShort.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get trips_completedShort;

  /// No description provided for @trips_planTrip.
  ///
  /// In en, this message translates to:
  /// **'Plan your trip'**
  String get trips_planTrip;

  /// No description provided for @trips_copied.
  ///
  /// In en, this message translates to:
  /// **'Code copied'**
  String get trips_copied;

  /// No description provided for @trips_copyCode.
  ///
  /// In en, this message translates to:
  /// **'Copy code'**
  String get trips_copyCode;

  /// No description provided for @trips_joinCodeHint.
  ///
  /// In en, this message translates to:
  /// **'Ask the organizer for the 6-character code, or scan their QR.'**
  String get trips_joinCodeHint;

  /// No description provided for @trips_scanHint.
  ///
  /// In en, this message translates to:
  /// **'Point the camera at the organizer\'s QR code.'**
  String get trips_scanHint;

  /// No description provided for @trips_inviteHint.
  ///
  /// In en, this message translates to:
  /// **'Friends scan the QR or type the code in Trips → Join with a code.'**
  String get trips_inviteHint;

  /// No description provided for @trips_lockTitle.
  ///
  /// In en, this message translates to:
  /// **'Lock the plan?'**
  String get trips_lockTitle;

  /// No description provided for @trips_lock.
  ///
  /// In en, this message translates to:
  /// **'Lock'**
  String get trips_lock;

  /// No description provided for @trips_completeTitle.
  ///
  /// In en, this message translates to:
  /// **'Mark the trip as done?'**
  String get trips_completeTitle;

  /// No description provided for @trips_completeConfirm.
  ///
  /// In en, this message translates to:
  /// **'Members can then rate the places and their trip mates. The plan can\'t be edited after this.'**
  String get trips_completeConfirm;

  /// No description provided for @trips_complete.
  ///
  /// In en, this message translates to:
  /// **'Mark as done'**
  String get trips_complete;

  /// No description provided for @trips_leaveTitle.
  ///
  /// In en, this message translates to:
  /// **'Leave this trip?'**
  String get trips_leaveTitle;

  /// No description provided for @trips_removeTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove this stop?'**
  String get trips_removeTitle;

  /// No description provided for @trips_removeConfirm.
  ///
  /// In en, this message translates to:
  /// **'{place} will be removed from the plan for everyone.'**
  String trips_removeConfirm(String place);

  /// No description provided for @trips_remove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get trips_remove;

  /// No description provided for @trips_chooseCityFirst.
  ///
  /// In en, this message translates to:
  /// **'Choose a city first'**
  String get trips_chooseCityFirst;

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
  /// **'For you (AI)'**
  String get join_forYou;

  /// No description provided for @join_all.
  ///
  /// In en, this message translates to:
  /// **'All public plans'**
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

  /// No description provided for @join_viewProfile.
  ///
  /// In en, this message translates to:
  /// **'View profile'**
  String get join_viewProfile;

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

  /// No description provided for @join_publicPlansIn.
  ///
  /// In en, this message translates to:
  /// **'Public plans in {city}'**
  String join_publicPlansIn(String city);

  /// No description provided for @join_filters.
  ///
  /// In en, this message translates to:
  /// **'City and tastes'**
  String get join_filters;

  /// No description provided for @join_pick.
  ///
  /// In en, this message translates to:
  /// **'Pick'**
  String get join_pick;

  /// No description provided for @join_joinedOf.
  ///
  /// In en, this message translates to:
  /// **'{count} of {max} joined'**
  String join_joinedOf(int count, int max);

  /// No description provided for @join_joinedCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 joined} other{{count} joined}}'**
  String join_joinedCount(int count);

  /// No description provided for @join_by.
  ///
  /// In en, this message translates to:
  /// **'by {name}'**
  String join_by(String name);

  /// No description provided for @join_bySolo.
  ///
  /// In en, this message translates to:
  /// **'by {name} (solo)'**
  String join_bySolo(String name);

  /// No description provided for @join_newCount.
  ///
  /// In en, this message translates to:
  /// **'{count} new'**
  String join_newCount(int count);

  /// No description provided for @join_yourPublicPlan.
  ///
  /// In en, this message translates to:
  /// **'Your public plan: {title}'**
  String join_yourPublicPlan(String title);

  /// No description provided for @join_yourPrivatePlan.
  ///
  /// In en, this message translates to:
  /// **'Your private plan: {title}'**
  String join_yourPrivatePlan(String title);

  /// No description provided for @join_whoCanRequestLine.
  ///
  /// In en, this message translates to:
  /// **'Who can request: {who}'**
  String join_whoCanRequestLine(String who);

  /// No description provided for @join_edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get join_edit;

  /// No description provided for @join_plansJoined.
  ///
  /// In en, this message translates to:
  /// **'plans joined'**
  String get join_plansJoined;

  /// No description provided for @join_tripMateRating.
  ///
  /// In en, this message translates to:
  /// **'trip-mate rating'**
  String get join_tripMateRating;

  /// No description provided for @join_citiesExplored.
  ///
  /// In en, this message translates to:
  /// **'cities explored'**
  String get join_citiesExplored;

  /// No description provided for @join_plansJoinedN.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 plan joined} other{{count} plans joined}}'**
  String join_plansJoinedN(int count);

  /// No description provided for @join_fromTripMates.
  ///
  /// In en, this message translates to:
  /// **'From their trip mates'**
  String get join_fromTripMates;

  /// No description provided for @join_female.
  ///
  /// In en, this message translates to:
  /// **'Female'**
  String get join_female;

  /// No description provided for @join_male.
  ///
  /// In en, this message translates to:
  /// **'Male'**
  String get join_male;

  /// No description provided for @join_footnote.
  ///
  /// In en, this message translates to:
  /// **'Requesters choose which profile details they share. You can block or report anyone.'**
  String get join_footnote;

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

  /// No description provided for @meet_sharingOn.
  ///
  /// In en, this message translates to:
  /// **'Sharing location: on'**
  String get meet_sharingOn;

  /// No description provided for @meet_sharingOff.
  ///
  /// In en, this message translates to:
  /// **'Sharing location: off'**
  String get meet_sharingOff;

  /// No description provided for @meet_meetHere.
  ///
  /// In en, this message translates to:
  /// **'Meet here'**
  String get meet_meetHere;

  /// No description provided for @meet_meetAt.
  ///
  /// In en, this message translates to:
  /// **'Meet at {place}'**
  String meet_meetAt(String place);

  /// No description provided for @meet_pickPoint.
  ///
  /// In en, this message translates to:
  /// **'Pick a meeting point'**
  String get meet_pickPoint;

  /// No description provided for @meet_distanceMin.
  ///
  /// In en, this message translates to:
  /// **'{distance} · {min} min'**
  String meet_distanceMin(String distance, int min);

  /// No description provided for @meet_nearbyTitle.
  ///
  /// In en, this message translates to:
  /// **'{place} is {distance} away'**
  String meet_nearbyTitle(String place, String distance);

  /// No description provided for @meet_nearbyAdd.
  ///
  /// In en, this message translates to:
  /// **'Add it to today\'s plan?'**
  String get meet_nearbyAdd;

  /// No description provided for @meet_add.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get meet_add;

  /// No description provided for @meet_added.
  ///
  /// In en, this message translates to:
  /// **'Added {place} to day {day}'**
  String meet_added(String place, int day);

  /// No description provided for @album_titleCity.
  ///
  /// In en, this message translates to:
  /// **'{city} Egyptures'**
  String album_titleCity(String city);

  /// No description provided for @album_photoCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 photo} other{{count} photos}}'**
  String album_photoCount(int count);

  /// No description provided for @album_tagged.
  ///
  /// In en, this message translates to:
  /// **'Tagged: {place} · you can change it any time'**
  String album_tagged(String place);

  /// No description provided for @album_untagged.
  ///
  /// In en, this message translates to:
  /// **'You can change it any time'**
  String get album_untagged;

  /// No description provided for @album_visGroupNames.
  ///
  /// In en, this message translates to:
  /// **'{names} and you in this trip'**
  String album_visGroupNames(String names);

  /// No description provided for @album_visEveryonePlace.
  ///
  /// In en, this message translates to:
  /// **'Shown on the {place} place page. Reportable.'**
  String album_visEveryonePlace(String place);

  /// No description provided for @album_you.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get album_you;

  /// No description provided for @album_whoCanSeeShort.
  ///
  /// In en, this message translates to:
  /// **'Who can see?'**
  String get album_whoCanSeeShort;

  /// No description provided for @album_deleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this photo?'**
  String get album_deleteTitle;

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
  /// **'Private to your account'**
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
  /// **'It will be removed for everyone in the trip.'**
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

  /// No description provided for @explore_tapToZoom.
  ///
  /// In en, this message translates to:
  /// **'Tap to zoom in'**
  String get explore_tapToZoom;

  /// No description provided for @explore_zoomOut.
  ///
  /// In en, this message translates to:
  /// **'Zoom out'**
  String get explore_zoomOut;

  /// No description provided for @explore_dragToBrowse.
  ///
  /// In en, this message translates to:
  /// **'Drag to browse'**
  String get explore_dragToBrowse;

  /// No description provided for @explore_legendExplored.
  ///
  /// In en, this message translates to:
  /// **'Explored'**
  String get explore_legendExplored;

  /// No description provided for @explore_legendAvailable.
  ///
  /// In en, this message translates to:
  /// **'Available'**
  String get explore_legendAvailable;

  /// No description provided for @explore_legendComingSoon.
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get explore_legendComingSoon;

  /// No description provided for @explore_seaMediterranean.
  ///
  /// In en, this message translates to:
  /// **'Mediterranean Sea'**
  String get explore_seaMediterranean;

  /// No description provided for @explore_seaRed.
  ///
  /// In en, this message translates to:
  /// **'Red Sea'**
  String get explore_seaRed;

  /// No description provided for @explore_mapSemantics.
  ///
  /// In en, this message translates to:
  /// **'Illustrated map of Egypt\'s 27 governorates. Tap a governorate or a city to zoom in.'**
  String get explore_mapSemantics;

  /// No description provided for @explore_comingSoonTitle.
  ///
  /// In en, this message translates to:
  /// **'{city} is coming soon'**
  String explore_comingSoonTitle(String city);

  /// No description provided for @explore_comingSoonBody.
  ///
  /// In en, this message translates to:
  /// **'We are still collecting its places and stories. Check back soon.'**
  String get explore_comingSoonBody;

  /// No description provided for @explore_comingSoonOk.
  ///
  /// In en, this message translates to:
  /// **'Got it'**
  String get explore_comingSoonOk;

  /// No description provided for @explore_hubPlaceCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 place} other{{count} places}}'**
  String explore_hubPlaceCount(int count);

  /// No description provided for @explore_hubPlacesIn.
  ///
  /// In en, this message translates to:
  /// **'Places in {city}'**
  String explore_hubPlacesIn(String city);

  /// No description provided for @explore_hubStartTrip.
  ///
  /// In en, this message translates to:
  /// **'Start a {city} trip with friends'**
  String explore_hubStartTrip(String city);

  /// No description provided for @explore_hubPlanTrip.
  ///
  /// In en, this message translates to:
  /// **'Plan trip'**
  String get explore_hubPlanTrip;

  /// No description provided for @explore_hubSnap.
  ///
  /// In en, this message translates to:
  /// **'Snap'**
  String get explore_hubSnap;

  /// No description provided for @explore_hubToday.
  ///
  /// In en, this message translates to:
  /// **'Explore today'**
  String get explore_hubToday;

  /// No description provided for @explore_hubEmpty.
  ///
  /// In en, this message translates to:
  /// **'No places here yet. {city} is coming soon.'**
  String explore_hubEmpty(String city);

  /// No description provided for @explore_hubHiddenGem.
  ///
  /// In en, this message translates to:
  /// **'Hidden gem'**
  String get explore_hubHiddenGem;

  /// No description provided for @explore_hubOpenNow.
  ///
  /// In en, this message translates to:
  /// **'Open now'**
  String get explore_hubOpenNow;

  /// No description provided for @explore_hubClosedNow.
  ///
  /// In en, this message translates to:
  /// **'Closed now'**
  String get explore_hubClosedNow;

  /// No description provided for @explore_hubClosedToday.
  ///
  /// In en, this message translates to:
  /// **'Closed today'**
  String get explore_hubClosedToday;

  /// No description provided for @explore_hubVisit.
  ///
  /// In en, this message translates to:
  /// **'~{minutes} min'**
  String explore_hubVisit(int minutes);

  /// No description provided for @explore_hubMeta.
  ///
  /// In en, this message translates to:
  /// **'{type} · ~{minutes} min'**
  String explore_hubMeta(String type, int minutes);

  /// No description provided for @explore_hubNoMatch.
  ///
  /// In en, this message translates to:
  /// **'No places match these filters.'**
  String get explore_hubNoMatch;

  /// No description provided for @explore_todayTitle.
  ///
  /// In en, this message translates to:
  /// **'Explore today'**
  String get explore_todayTitle;

  /// No description provided for @explore_todayHeader.
  ///
  /// In en, this message translates to:
  /// **'Today in {city}'**
  String explore_todayHeader(String city);

  /// No description provided for @explore_todayTotals.
  ///
  /// In en, this message translates to:
  /// **'{time} · {distance} on the road'**
  String explore_todayTotals(String time, String distance);

  /// No description provided for @explore_todayHours.
  ///
  /// In en, this message translates to:
  /// **'{hours} h'**
  String explore_todayHours(String hours);

  /// No description provided for @explore_todayHoursMin.
  ///
  /// In en, this message translates to:
  /// **'{hours} h {minutes} min'**
  String explore_todayHoursMin(String hours, String minutes);

  /// No description provided for @explore_todayMinutes.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min'**
  String explore_todayMinutes(String minutes);

  /// No description provided for @explore_todayOpenMap.
  ///
  /// In en, this message translates to:
  /// **'Pick a spot on the map'**
  String get explore_todayOpenMap;

  /// No description provided for @explore_todayFrom.
  ///
  /// In en, this message translates to:
  /// **'Starting from'**
  String get explore_todayFrom;

  /// No description provided for @explore_todayCentre.
  ///
  /// In en, this message translates to:
  /// **'Starting from the centre of {city}'**
  String explore_todayCentre(String city);

  /// No description provided for @explore_todayPickCity.
  ///
  /// In en, this message translates to:
  /// **'Where are you today?'**
  String get explore_todayPickCity;

  /// No description provided for @explore_todayPickCityHint.
  ///
  /// In en, this message translates to:
  /// **'You\'re far from our cities, or we can\'t see where you are. Pick a city and we\'ll start from its centre.'**
  String get explore_todayPickCityHint;

  /// No description provided for @explore_todayLocationUnavailable.
  ///
  /// In en, this message translates to:
  /// **'We can\'t see where you are. Pick a city to start from its centre.'**
  String get explore_todayLocationUnavailable;

  /// No description provided for @explore_todayLength.
  ///
  /// In en, this message translates to:
  /// **'How long?'**
  String get explore_todayLength;

  /// No description provided for @explore_todayHalfDay.
  ///
  /// In en, this message translates to:
  /// **'Half day · 4 h'**
  String get explore_todayHalfDay;

  /// No description provided for @explore_todayFullDay.
  ///
  /// In en, this message translates to:
  /// **'Full day · 8 h'**
  String get explore_todayFullDay;

  /// No description provided for @explore_todayStartAt.
  ///
  /// In en, this message translates to:
  /// **'Start at'**
  String get explore_todayStartAt;

  /// No description provided for @explore_todayEarlier.
  ///
  /// In en, this message translates to:
  /// **'30 minutes earlier'**
  String get explore_todayEarlier;

  /// No description provided for @explore_todayLater.
  ///
  /// In en, this message translates to:
  /// **'30 minutes later'**
  String get explore_todayLater;

  /// No description provided for @explore_todayMood.
  ///
  /// In en, this message translates to:
  /// **'Mood · pick up to 2'**
  String get explore_todayMood;

  /// No description provided for @explore_todayMoodRelaxed.
  ///
  /// In en, this message translates to:
  /// **'Slow and relaxed'**
  String get explore_todayMoodRelaxed;

  /// No description provided for @explore_todayMoodFoodie.
  ///
  /// In en, this message translates to:
  /// **'Foodie'**
  String get explore_todayMoodFoodie;

  /// No description provided for @explore_todayMoodHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get explore_todayMoodHistory;

  /// No description provided for @explore_todayMoodPhotos.
  ///
  /// In en, this message translates to:
  /// **'Photos'**
  String get explore_todayMoodPhotos;

  /// No description provided for @explore_todayMoodGems.
  ///
  /// In en, this message translates to:
  /// **'Hidden gems'**
  String get explore_todayMoodGems;

  /// No description provided for @explore_todayPlan.
  ///
  /// In en, this message translates to:
  /// **'Plan my day'**
  String get explore_todayPlan;

  /// No description provided for @explore_todayReplan.
  ///
  /// In en, this message translates to:
  /// **'Replan'**
  String get explore_todayReplan;

  /// No description provided for @explore_todayPlanning.
  ///
  /// In en, this message translates to:
  /// **'Planning your day…'**
  String get explore_todayPlanning;

  /// No description provided for @explore_todayLegWalk.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min walk · {distance}'**
  String explore_todayLegWalk(String minutes, String distance);

  /// No description provided for @explore_todayLegTaxi.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min by taxi · {distance}'**
  String explore_todayLegTaxi(String minutes, String distance);

  /// No description provided for @explore_todayLegFirstWalk.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min walk from you · {distance}'**
  String explore_todayLegFirstWalk(String minutes, String distance);

  /// No description provided for @explore_todayLegFirstTaxi.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min by taxi from you · {distance}'**
  String explore_todayLegFirstTaxi(String minutes, String distance);

  /// No description provided for @explore_todayNoCandidates.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t find open places for that. Try another city, another mood or a different start time.'**
  String get explore_todayNoCandidates;

  /// No description provided for @explore_todayAiFailed.
  ///
  /// In en, this message translates to:
  /// **'The AI is resting, so this plan is ordered by code only and has no reasons.'**
  String get explore_todayAiFailed;

  /// No description provided for @explore_todayError.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t plan your day. Try again.'**
  String get explore_todayError;

  /// No description provided for @explore_themeIslamic.
  ///
  /// In en, this message translates to:
  /// **'Islamic'**
  String get explore_themeIslamic;

  /// No description provided for @explore_themeCoptic.
  ///
  /// In en, this message translates to:
  /// **'Coptic'**
  String get explore_themeCoptic;

  /// No description provided for @explore_themePharaonic.
  ///
  /// In en, this message translates to:
  /// **'Pharaonic'**
  String get explore_themePharaonic;

  /// No description provided for @explore_themeNile.
  ///
  /// In en, this message translates to:
  /// **'Nile'**
  String get explore_themeNile;

  /// No description provided for @explore_themeHiddenGems.
  ///
  /// In en, this message translates to:
  /// **'Hidden gems'**
  String get explore_themeHiddenGems;

  /// No description provided for @explore_themeFood.
  ///
  /// In en, this message translates to:
  /// **'Food'**
  String get explore_themeFood;

  /// No description provided for @explore_typeMonument.
  ///
  /// In en, this message translates to:
  /// **'Monument'**
  String get explore_typeMonument;

  /// No description provided for @explore_typeMuseum.
  ///
  /// In en, this message translates to:
  /// **'Museum'**
  String get explore_typeMuseum;

  /// No description provided for @explore_typeMosque.
  ///
  /// In en, this message translates to:
  /// **'Mosque'**
  String get explore_typeMosque;

  /// No description provided for @explore_typeChurch.
  ///
  /// In en, this message translates to:
  /// **'Church'**
  String get explore_typeChurch;

  /// No description provided for @explore_typeTemple.
  ///
  /// In en, this message translates to:
  /// **'Temple'**
  String get explore_typeTemple;

  /// No description provided for @explore_typeMarket.
  ///
  /// In en, this message translates to:
  /// **'Market'**
  String get explore_typeMarket;

  /// No description provided for @explore_typeNature.
  ///
  /// In en, this message translates to:
  /// **'Nature'**
  String get explore_typeNature;

  /// No description provided for @explore_typeViewpoint.
  ///
  /// In en, this message translates to:
  /// **'Viewpoint'**
  String get explore_typeViewpoint;

  /// No description provided for @explore_typeRestaurant.
  ///
  /// In en, this message translates to:
  /// **'Restaurant'**
  String get explore_typeRestaurant;

  /// No description provided for @explore_typeCafe.
  ///
  /// In en, this message translates to:
  /// **'Cafe'**
  String get explore_typeCafe;

  /// No description provided for @explore_typeOther.
  ///
  /// In en, this message translates to:
  /// **'Place'**
  String get explore_typeOther;

  /// No description provided for @explore_passportGold.
  ///
  /// In en, this message translates to:
  /// **'Gold = explored'**
  String get explore_passportGold;

  /// No description provided for @explore_passportVisited.
  ///
  /// In en, this message translates to:
  /// **'Visited {date}'**
  String explore_passportVisited(String date);

  /// No description provided for @explore_passportStampLine.
  ///
  /// In en, this message translates to:
  /// **'The stamp lands with a haptic thunk.'**
  String get explore_passportStampLine;

  /// No description provided for @snap_title.
  ///
  /// In en, this message translates to:
  /// **'Snap and Listen'**
  String get snap_title;

  /// No description provided for @snap_gpsPill.
  ///
  /// In en, this message translates to:
  /// **'GPS · {place} · {distance}'**
  String snap_gpsPill(String place, String distance);

  /// No description provided for @snap_gpsPillSimulated.
  ///
  /// In en, this message translates to:
  /// **'GPS · {place} · {distance} (simulated)'**
  String snap_gpsPillSimulated(String place, String distance);

  /// No description provided for @snap_meters.
  ///
  /// In en, this message translates to:
  /// **'{meters} m'**
  String snap_meters(int meters);

  /// No description provided for @snap_km.
  ///
  /// In en, this message translates to:
  /// **'{km} km'**
  String snap_km(String km);

  /// No description provided for @snap_close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get snap_close;

  /// No description provided for @snap_takePhoto.
  ///
  /// In en, this message translates to:
  /// **'Take photo'**
  String get snap_takePhoto;

  /// No description provided for @snap_chooseGallery.
  ///
  /// In en, this message translates to:
  /// **'Choose from gallery'**
  String get snap_chooseGallery;

  /// No description provided for @snap_captureHint.
  ///
  /// In en, this message translates to:
  /// **'Take or choose a photo of what is in front of you.'**
  String get snap_captureHint;

  /// No description provided for @snap_howTitle.
  ///
  /// In en, this message translates to:
  /// **'How it works'**
  String get snap_howTitle;

  /// No description provided for @snap_step1.
  ///
  /// In en, this message translates to:
  /// **'Snap what\'s in front of you'**
  String get snap_step1;

  /// No description provided for @snap_step2.
  ///
  /// In en, this message translates to:
  /// **'We match it to our notes'**
  String get snap_step2;

  /// No description provided for @snap_step3.
  ///
  /// In en, this message translates to:
  /// **'Listen in English or Arabic'**
  String get snap_step3;

  /// No description provided for @matching_tasteKicker.
  ///
  /// In en, this message translates to:
  /// **'Your personal match'**
  String get matching_tasteKicker;

  /// No description provided for @matching_tasteTitle.
  ///
  /// In en, this message translates to:
  /// **'What do you love?'**
  String get matching_tasteTitle;

  /// No description provided for @matching_tasteSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Pick 3 or more. We\'ll rank {city}\'s public plans by how well they fit you.'**
  String matching_tasteSubtitle(String city);

  /// No description provided for @matching_tasteCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Nothing picked yet} =1{1 picked} other{{count} picked}}'**
  String matching_tasteCount(int count);

  /// No description provided for @matching_tastePickMore.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Pick 1 more} other{Pick {count} more}}'**
  String matching_tastePickMore(int count);

  /// No description provided for @matching_tasteShow.
  ///
  /// In en, this message translates to:
  /// **'Show my matches'**
  String get matching_tasteShow;

  /// No description provided for @matching_tasteNotNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get matching_tasteNotNow;

  /// No description provided for @matching_ranking.
  ///
  /// In en, this message translates to:
  /// **'Finding your best matches…'**
  String get matching_ranking;

  /// No description provided for @snap_identifying.
  ///
  /// In en, this message translates to:
  /// **'Looking at your photo…'**
  String get snap_identifying;

  /// No description provided for @snap_isThis.
  ///
  /// In en, this message translates to:
  /// **'Is this...?'**
  String get snap_isThis;

  /// No description provided for @snap_aiPill.
  ///
  /// In en, this message translates to:
  /// **'AI · from curated notes'**
  String get snap_aiPill;

  /// No description provided for @snap_matchChip.
  ///
  /// In en, this message translates to:
  /// **'{name}? {percent}%'**
  String snap_matchChip(String name, int percent);

  /// No description provided for @snap_hintField.
  ///
  /// In en, this message translates to:
  /// **'Add a hint: Hathor columns'**
  String get snap_hintField;

  /// No description provided for @snap_mic.
  ///
  /// In en, this message translates to:
  /// **'Speak a hint'**
  String get snap_mic;

  /// No description provided for @snap_micUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The microphone is not available.'**
  String get snap_micUnavailable;

  /// No description provided for @snap_identifyLimit.
  ///
  /// In en, this message translates to:
  /// **'Today\'s AI limit is reached. Pick what you see.'**
  String get snap_identifyLimit;

  /// No description provided for @snap_identifyFailed.
  ///
  /// In en, this message translates to:
  /// **'We could not identify the photo. Pick what you see.'**
  String get snap_identifyFailed;

  /// No description provided for @snap_noneNotMonument.
  ///
  /// In en, this message translates to:
  /// **'This doesn\'t look like a monument. Point the camera at what you want to hear about, or pick it below.'**
  String get snap_noneNotMonument;

  /// No description provided for @snap_noneUnclear.
  ///
  /// In en, this message translates to:
  /// **'The photo is too dark or blurry to tell. Try another photo, or pick it below.'**
  String get snap_noneUnclear;

  /// No description provided for @snap_noneOther.
  ///
  /// In en, this message translates to:
  /// **'We have no notes for what this shows. If it\'s one of these, tap it, or add a hint.'**
  String get snap_noneOther;

  /// No description provided for @snap_noneGeneric.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t tell what this is. Tap one of these, or add a hint to help.'**
  String get snap_noneGeneric;

  /// No description provided for @snap_unsure.
  ///
  /// In en, this message translates to:
  /// **'We\'re not sure. Is it one of these? Tap it, or add a hint.'**
  String get snap_unsure;

  /// No description provided for @snap_tryAnother.
  ///
  /// In en, this message translates to:
  /// **'Try another photo'**
  String get snap_tryAnother;

  /// No description provided for @snap_play.
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get snap_play;

  /// No description provided for @snap_stop.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get snap_stop;

  /// No description provided for @snap_short.
  ///
  /// In en, this message translates to:
  /// **'30 s'**
  String get snap_short;

  /// No description provided for @snap_deep.
  ///
  /// In en, this message translates to:
  /// **'Go deeper'**
  String get snap_deep;

  /// No description provided for @snap_langEn.
  ///
  /// In en, this message translates to:
  /// **'EN'**
  String get snap_langEn;

  /// No description provided for @snap_langAr.
  ///
  /// In en, this message translates to:
  /// **'عربي'**
  String get snap_langAr;

  /// No description provided for @snap_wrongMatch.
  ///
  /// In en, this message translates to:
  /// **'Wrong match? Tell us what it is'**
  String get snap_wrongMatch;

  /// No description provided for @snap_noVoiceEn.
  ///
  /// In en, this message translates to:
  /// **'This device has no English voice, so here is the text.'**
  String get snap_noVoiceEn;

  /// No description provided for @snap_noVoiceAr.
  ///
  /// In en, this message translates to:
  /// **'This device has no Arabic voice, so here is the text.'**
  String get snap_noVoiceAr;

  /// No description provided for @snap_fallbackLimit.
  ///
  /// In en, this message translates to:
  /// **'Today\'s AI limit is reached, so this is read from the curated notes.'**
  String get snap_fallbackLimit;

  /// No description provided for @snap_fallbackFailed.
  ///
  /// In en, this message translates to:
  /// **'The AI is not available right now, so this is read from the curated notes.'**
  String get snap_fallbackFailed;

  /// No description provided for @snap_noFacts.
  ///
  /// In en, this message translates to:
  /// **'There are no curated notes for this yet.'**
  String get snap_noFacts;

  /// No description provided for @snap_nothingHere.
  ///
  /// In en, this message translates to:
  /// **'Nothing to identify here yet'**
  String get snap_nothingHere;

  /// No description provided for @snap_needsLocation.
  ///
  /// In en, this message translates to:
  /// **'We don\'t know where you are yet.'**
  String get snap_needsLocation;

  /// No description provided for @snap_openMap.
  ///
  /// In en, this message translates to:
  /// **'Open the map'**
  String get snap_openMap;

  /// No description provided for @snap_wrongTitle.
  ///
  /// In en, this message translates to:
  /// **'What is it?'**
  String get snap_wrongTitle;

  /// No description provided for @snap_wrongNote.
  ///
  /// In en, this message translates to:
  /// **'Tell us more (optional)'**
  String get snap_wrongNote;

  /// No description provided for @snap_wrongSend.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get snap_wrongSend;

  /// No description provided for @snap_wrongThanks.
  ///
  /// In en, this message translates to:
  /// **'Thanks! We\'ll check it.'**
  String get snap_wrongThanks;

  /// No description provided for @snap_wrongFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not send. Try again.'**
  String get snap_wrongFailed;

  /// No description provided for @snap_locTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose where you are'**
  String get snap_locTitle;

  /// No description provided for @snap_locSearch.
  ///
  /// In en, this message translates to:
  /// **'Search places'**
  String get snap_locSearch;

  /// No description provided for @snap_locFound.
  ///
  /// In en, this message translates to:
  /// **'{place} · {distance}'**
  String snap_locFound(String place, String distance);

  /// No description provided for @snap_locThings.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 thing to identify here} other{{count} things to identify here}}'**
  String snap_locThings(int count);

  /// No description provided for @snap_locNothing.
  ///
  /// In en, this message translates to:
  /// **'Nothing to identify here'**
  String get snap_locNothing;

  /// No description provided for @snap_locNearest.
  ///
  /// In en, this message translates to:
  /// **'Nearest: {place}, {distance}'**
  String snap_locNearest(String place, String distance);

  /// No description provided for @snap_locUseSpot.
  ///
  /// In en, this message translates to:
  /// **'Use this spot'**
  String get snap_locUseSpot;

  /// No description provided for @snap_locUseReal.
  ///
  /// In en, this message translates to:
  /// **'Use my real location'**
  String get snap_locUseReal;

  /// No description provided for @snap_locWalkTo.
  ///
  /// In en, this message translates to:
  /// **'Walk to {place}'**
  String snap_locWalkTo(String place);

  /// No description provided for @snap_locYou.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get snap_locYou;

  /// No description provided for @snap_locFinding.
  ///
  /// In en, this message translates to:
  /// **'Finding your location…'**
  String get snap_locFinding;

  /// No description provided for @snap_locFindingHint.
  ///
  /// In en, this message translates to:
  /// **'Meanwhile, search a place above or tap the map.'**
  String get snap_locFindingHint;

  /// No description provided for @snap_locAttribution.
  ///
  /// In en, this message translates to:
  /// **'© OpenStreetMap contributors'**
  String get snap_locAttribution;

  /// No description provided for @snap_warmTitle.
  ///
  /// In en, this message translates to:
  /// **'Warm narration cache'**
  String get snap_warmTitle;

  /// No description provided for @snap_warmIntro.
  ///
  /// In en, this message translates to:
  /// **'Pick a place to generate and cache its English and Arabic narrations (30 s and Go deeper). Each new one counts toward today\'s AI limit.'**
  String get snap_warmIntro;

  /// No description provided for @snap_warmThings.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 sub-element} other{{count} sub-elements}}'**
  String snap_warmThings(int count);

  /// No description provided for @snap_warmProgress.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total}…'**
  String snap_warmProgress(int done, int total);

  /// No description provided for @snap_warmResult.
  ///
  /// In en, this message translates to:
  /// **'{ok} of {total} ready'**
  String snap_warmResult(int ok, int total);

  /// No description provided for @ui_show.
  ///
  /// In en, this message translates to:
  /// **'Show'**
  String get ui_show;

  /// No description provided for @ui_hide.
  ///
  /// In en, this message translates to:
  /// **'Hide'**
  String get ui_hide;

  /// No description provided for @ui_ai.
  ///
  /// In en, this message translates to:
  /// **'AI'**
  String get ui_ai;

  /// No description provided for @ui_percent.
  ///
  /// In en, this message translates to:
  /// **'{percent}%'**
  String ui_percent(int percent);

  /// No description provided for @ui_matchPill.
  ///
  /// In en, this message translates to:
  /// **'{percent}% match'**
  String ui_matchPill(int percent);

  /// No description provided for @ui_localCity.
  ///
  /// In en, this message translates to:
  /// **'Local · {city}'**
  String ui_localCity(String city);

  /// No description provided for @ui_ratingOutOf.
  ///
  /// In en, this message translates to:
  /// **'{rating} out of 5'**
  String ui_ratingOutOf(String rating);

  /// No description provided for @ui_owner.
  ///
  /// In en, this message translates to:
  /// **'Owner: {name}'**
  String ui_owner(String name);

  /// No description provided for @ui_routeParams.
  ///
  /// In en, this message translates to:
  /// **'Route params'**
  String get ui_routeParams;

  /// No description provided for @ui_goTo.
  ///
  /// In en, this message translates to:
  /// **'Go to'**
  String get ui_goTo;

  /// No description provided for @ui_gallery_title.
  ///
  /// In en, this message translates to:
  /// **'Widget gallery'**
  String get ui_gallery_title;

  /// No description provided for @ui_gallery_colors.
  ///
  /// In en, this message translates to:
  /// **'Colors'**
  String get ui_gallery_colors;

  /// No description provided for @ui_gallery_type.
  ///
  /// In en, this message translates to:
  /// **'Typography'**
  String get ui_gallery_type;

  /// No description provided for @ui_gallery_buttons.
  ///
  /// In en, this message translates to:
  /// **'Buttons'**
  String get ui_gallery_buttons;

  /// No description provided for @ui_gallery_chips.
  ///
  /// In en, this message translates to:
  /// **'Chips and badges'**
  String get ui_gallery_chips;

  /// No description provided for @ui_gallery_avatars.
  ///
  /// In en, this message translates to:
  /// **'Avatars and ratings'**
  String get ui_gallery_avatars;

  /// No description provided for @ui_gallery_inputs.
  ///
  /// In en, this message translates to:
  /// **'Inputs'**
  String get ui_gallery_inputs;

  /// No description provided for @ui_gallery_options.
  ///
  /// In en, this message translates to:
  /// **'Option cards'**
  String get ui_gallery_options;

  /// No description provided for @ui_gallery_cards.
  ///
  /// In en, this message translates to:
  /// **'Cards and callouts'**
  String get ui_gallery_cards;

  /// No description provided for @ui_gallery_tabs.
  ///
  /// In en, this message translates to:
  /// **'Tabs and toggles'**
  String get ui_gallery_tabs;

  /// No description provided for @ui_gallery_posters.
  ///
  /// In en, this message translates to:
  /// **'Posters'**
  String get ui_gallery_posters;

  /// No description provided for @ui_gallery_overlays.
  ///
  /// In en, this message translates to:
  /// **'Dialogs, sheets, snackbars'**
  String get ui_gallery_overlays;

  /// No description provided for @ui_gallery_controls.
  ///
  /// In en, this message translates to:
  /// **'Controls'**
  String get ui_gallery_controls;

  /// No description provided for @ui_gallery_states.
  ///
  /// In en, this message translates to:
  /// **'States'**
  String get ui_gallery_states;

  /// No description provided for @ui_gallery_headline.
  ///
  /// In en, this message translates to:
  /// **'Where in Egypt next?'**
  String get ui_gallery_headline;

  /// No description provided for @ui_gallery_subtitle.
  ///
  /// In en, this message translates to:
  /// **'One account for every city.'**
  String get ui_gallery_subtitle;

  /// No description provided for @ui_gallery_body.
  ///
  /// In en, this message translates to:
  /// **'Plan trips with friends, meet fellow travelers and hear Egypt\'s history right where it happened.'**
  String get ui_gallery_body;

  /// No description provided for @ui_gallery_primary.
  ///
  /// In en, this message translates to:
  /// **'Generate my plan'**
  String get ui_gallery_primary;

  /// No description provided for @ui_gallery_disabled.
  ///
  /// In en, this message translates to:
  /// **'Disabled'**
  String get ui_gallery_disabled;

  /// No description provided for @ui_gallery_lockPlan.
  ///
  /// In en, this message translates to:
  /// **'Lock plan (organizer)'**
  String get ui_gallery_lockPlan;

  /// No description provided for @ui_gallery_requestJoin.
  ///
  /// In en, this message translates to:
  /// **'Request to join'**
  String get ui_gallery_requestJoin;

  /// No description provided for @ui_gallery_viewPlan.
  ///
  /// In en, this message translates to:
  /// **'View plan'**
  String get ui_gallery_viewPlan;

  /// No description provided for @ui_gallery_accept.
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get ui_gallery_accept;

  /// No description provided for @ui_gallery_reject.
  ///
  /// In en, this message translates to:
  /// **'Reject'**
  String get ui_gallery_reject;

  /// No description provided for @ui_gallery_boost.
  ///
  /// In en, this message translates to:
  /// **'Boost'**
  String get ui_gallery_boost;

  /// No description provided for @ui_gallery_veto.
  ///
  /// In en, this message translates to:
  /// **'Veto'**
  String get ui_gallery_veto;

  /// No description provided for @ui_gallery_edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get ui_gallery_edit;

  /// No description provided for @ui_gallery_taste1.
  ///
  /// In en, this message translates to:
  /// **'Ancient history'**
  String get ui_gallery_taste1;

  /// No description provided for @ui_gallery_taste2.
  ///
  /// In en, this message translates to:
  /// **'Street food'**
  String get ui_gallery_taste2;

  /// No description provided for @ui_gallery_taste3.
  ///
  /// In en, this message translates to:
  /// **'Hidden gems'**
  String get ui_gallery_taste3;

  /// No description provided for @ui_gallery_all.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get ui_gallery_all;

  /// No description provided for @ui_gallery_french.
  ///
  /// In en, this message translates to:
  /// **'French'**
  String get ui_gallery_french;

  /// No description provided for @ui_gallery_german.
  ///
  /// In en, this message translates to:
  /// **'German'**
  String get ui_gallery_german;

  /// No description provided for @ui_gallery_posterBadge.
  ///
  /// In en, this message translates to:
  /// **'Deep guide'**
  String get ui_gallery_posterBadge;

  /// No description provided for @ui_gallery_stepOf.
  ///
  /// In en, this message translates to:
  /// **'Step 1 of 2'**
  String get ui_gallery_stepOf;

  /// No description provided for @ui_gallery_live.
  ///
  /// In en, this message translates to:
  /// **'LIVE'**
  String get ui_gallery_live;

  /// No description provided for @ui_gallery_luxor.
  ///
  /// In en, this message translates to:
  /// **'Luxor'**
  String get ui_gallery_luxor;

  /// No description provided for @ui_gallery_cairo.
  ///
  /// In en, this message translates to:
  /// **'Cairo'**
  String get ui_gallery_cairo;

  /// No description provided for @ui_gallery_aswan.
  ///
  /// In en, this message translates to:
  /// **'Aswan'**
  String get ui_gallery_aswan;

  /// No description provided for @ui_gallery_luxorOther.
  ///
  /// In en, this message translates to:
  /// **'الأقصر'**
  String get ui_gallery_luxorOther;

  /// No description provided for @ui_gallery_cairoOther.
  ///
  /// In en, this message translates to:
  /// **'القاهرة'**
  String get ui_gallery_cairoOther;

  /// No description provided for @ui_gallery_aswanOther.
  ///
  /// In en, this message translates to:
  /// **'أسوان'**
  String get ui_gallery_aswanOther;

  /// No description provided for @ui_gallery_karnak.
  ///
  /// In en, this message translates to:
  /// **'Karnak Temple'**
  String get ui_gallery_karnak;

  /// No description provided for @ui_gallery_tileSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Day 1 · 3 h'**
  String get ui_gallery_tileSubtitle;

  /// No description provided for @ui_gallery_nameRana.
  ///
  /// In en, this message translates to:
  /// **'Rana'**
  String get ui_gallery_nameRana;

  /// No description provided for @ui_gallery_nameSalma.
  ///
  /// In en, this message translates to:
  /// **'Salma'**
  String get ui_gallery_nameSalma;

  /// No description provided for @ui_gallery_nameOmar.
  ///
  /// In en, this message translates to:
  /// **'Omar'**
  String get ui_gallery_nameOmar;

  /// No description provided for @ui_gallery_emailHint.
  ///
  /// In en, this message translates to:
  /// **'name@email.com'**
  String get ui_gallery_emailHint;

  /// No description provided for @ui_gallery_passwordHint.
  ///
  /// In en, this message translates to:
  /// **'At least 8 characters'**
  String get ui_gallery_passwordHint;

  /// No description provided for @ui_gallery_errorText.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address'**
  String get ui_gallery_errorText;

  /// No description provided for @ui_gallery_roleTraveler.
  ///
  /// In en, this message translates to:
  /// **'Traveler'**
  String get ui_gallery_roleTraveler;

  /// No description provided for @ui_gallery_roleTravelerSub.
  ///
  /// In en, this message translates to:
  /// **'Plan trips, join groups and hear Egypt\'s stories.'**
  String get ui_gallery_roleTravelerSub;

  /// No description provided for @ui_gallery_roleOwner.
  ///
  /// In en, this message translates to:
  /// **'Restaurant owner'**
  String get ui_gallery_roleOwner;

  /// No description provided for @ui_gallery_roleOwnerSub.
  ///
  /// In en, this message translates to:
  /// **'Request to be featured in travelers\' plans.'**
  String get ui_gallery_roleOwnerSub;

  /// No description provided for @ui_gallery_visOnlyMe.
  ///
  /// In en, this message translates to:
  /// **'Only me'**
  String get ui_gallery_visOnlyMe;

  /// No description provided for @ui_gallery_visOnlyMeSub.
  ///
  /// In en, this message translates to:
  /// **'Private to your account'**
  String get ui_gallery_visOnlyMeSub;

  /// No description provided for @ui_gallery_visGroup.
  ///
  /// In en, this message translates to:
  /// **'My group'**
  String get ui_gallery_visGroup;

  /// No description provided for @ui_gallery_visGroupSub.
  ///
  /// In en, this message translates to:
  /// **'Salma, Omar and you in this trip'**
  String get ui_gallery_visGroupSub;

  /// No description provided for @ui_gallery_aiReason.
  ///
  /// In en, this message translates to:
  /// **'You both picked street food, Fatimid history and a slow pace.'**
  String get ui_gallery_aiReason;

  /// No description provided for @ui_gallery_summaryTitle.
  ///
  /// In en, this message translates to:
  /// **'What French travelers say'**
  String get ui_gallery_summaryTitle;

  /// No description provided for @ui_gallery_summaryCaption.
  ///
  /// In en, this message translates to:
  /// **'AI · 38 reviews'**
  String get ui_gallery_summaryCaption;

  /// No description provided for @ui_gallery_summaryText.
  ///
  /// In en, this message translates to:
  /// **'Go at 7 am before the tour buses. The hypostyle hall is the highlight. Bring a hat.'**
  String get ui_gallery_summaryText;

  /// No description provided for @ui_gallery_bannerText.
  ///
  /// In en, this message translates to:
  /// **'Who can request: everyone · ages 20 to 40'**
  String get ui_gallery_bannerText;

  /// No description provided for @ui_gallery_statPlans.
  ///
  /// In en, this message translates to:
  /// **'plans joined'**
  String get ui_gallery_statPlans;

  /// No description provided for @ui_gallery_statRating.
  ///
  /// In en, this message translates to:
  /// **'trip-mate rating'**
  String get ui_gallery_statRating;

  /// No description provided for @ui_gallery_statCities.
  ///
  /// In en, this message translates to:
  /// **'cities explored'**
  String get ui_gallery_statCities;

  /// No description provided for @ui_gallery_tabReviews.
  ///
  /// In en, this message translates to:
  /// **'Reviews'**
  String get ui_gallery_tabReviews;

  /// No description provided for @ui_gallery_tabTips.
  ///
  /// In en, this message translates to:
  /// **'Local tips (12)'**
  String get ui_gallery_tabTips;

  /// No description provided for @ui_gallery_tabAbout.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get ui_gallery_tabAbout;

  /// No description provided for @ui_gallery_thirty.
  ///
  /// In en, this message translates to:
  /// **'30 s'**
  String get ui_gallery_thirty;

  /// No description provided for @ui_gallery_deeper.
  ///
  /// In en, this message translates to:
  /// **'Go deeper'**
  String get ui_gallery_deeper;

  /// No description provided for @ui_gallery_boostedBy.
  ///
  /// In en, this message translates to:
  /// **'Boosted by Omar'**
  String get ui_gallery_boostedBy;

  /// No description provided for @ui_gallery_womenOnly.
  ///
  /// In en, this message translates to:
  /// **'Women only'**
  String get ui_gallery_womenOnly;

  /// No description provided for @ui_gallery_showDialog.
  ///
  /// In en, this message translates to:
  /// **'Show dialog'**
  String get ui_gallery_showDialog;

  /// No description provided for @ui_gallery_showSheet.
  ///
  /// In en, this message translates to:
  /// **'Show bottom sheet'**
  String get ui_gallery_showSheet;

  /// No description provided for @ui_gallery_showSnack.
  ///
  /// In en, this message translates to:
  /// **'Show snackbar'**
  String get ui_gallery_showSnack;

  /// No description provided for @ui_gallery_dialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this plan?'**
  String get ui_gallery_dialogTitle;

  /// No description provided for @ui_gallery_dialogBody.
  ///
  /// In en, this message translates to:
  /// **'This can\'t be undone.'**
  String get ui_gallery_dialogBody;

  /// No description provided for @ui_gallery_snack.
  ///
  /// In en, this message translates to:
  /// **'Plan saved'**
  String get ui_gallery_snack;

  /// No description provided for @ui_gallery_sheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Who can see this photo?'**
  String get ui_gallery_sheetTitle;

  /// No description provided for @ui_gallery_switchLabel.
  ///
  /// In en, this message translates to:
  /// **'Premium: no featured places, stops are chosen by rating and fit only'**
  String get ui_gallery_switchLabel;

  /// No description provided for @ui_daysCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day} other{{count} days}}'**
  String ui_daysCount(int count);

  /// No description provided for @ui_dayN.
  ///
  /// In en, this message translates to:
  /// **'Day {n}'**
  String ui_dayN(int n);

  /// No description provided for @ui_increase.
  ///
  /// In en, this message translates to:
  /// **'More days'**
  String get ui_increase;

  /// No description provided for @ui_decrease.
  ///
  /// In en, this message translates to:
  /// **'Fewer days'**
  String get ui_decrease;

  /// No description provided for @ui_voiceInput.
  ///
  /// In en, this message translates to:
  /// **'Voice input'**
  String get ui_voiceInput;

  /// No description provided for @ui_gallery_more.
  ///
  /// In en, this message translates to:
  /// **'Planner and city pieces'**
  String get ui_gallery_more;

  /// No description provided for @ui_gallery_shortcutPlan.
  ///
  /// In en, this message translates to:
  /// **'Plan a trip'**
  String get ui_gallery_shortcutPlan;

  /// No description provided for @ui_gallery_shortcutSnap.
  ///
  /// In en, this message translates to:
  /// **'Snap'**
  String get ui_gallery_shortcutSnap;

  /// No description provided for @ui_gallery_shortcutFood.
  ///
  /// In en, this message translates to:
  /// **'Local food'**
  String get ui_gallery_shortcutFood;

  /// No description provided for @ui_gallery_askHint.
  ///
  /// In en, this message translates to:
  /// **'Ask about this place'**
  String get ui_gallery_askHint;

  /// No description provided for @ui_gallery_karnakAr.
  ///
  /// In en, this message translates to:
  /// **'معبد الكرنك'**
  String get ui_gallery_karnakAr;

  /// No description provided for @ui_gallery_narrationAr.
  ///
  /// In en, this message translates to:
  /// **'كان معبد الكرنك أكبر مجمع ديني في مصر القديمة، وبُني على مدى أكثر من ألفي عام.'**
  String get ui_gallery_narrationAr;

  /// No description provided for @ui_welcome_title.
  ///
  /// In en, this message translates to:
  /// **'Every stone\nhas a story.'**
  String get ui_welcome_title;

  /// No description provided for @ui_welcome_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Plan trips with friends, meet fellow travelers and hear Egypt\'s history right where it happened.'**
  String get ui_welcome_subtitle;

  /// No description provided for @ui_welcome_createAccount.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get ui_welcome_createAccount;

  /// No description provided for @ui_welcome_tagline.
  ///
  /// In en, this message translates to:
  /// **'STORY · HISTORY · TERRITORY'**
  String get ui_welcome_tagline;

  /// No description provided for @ui_auth_signInHeadline.
  ///
  /// In en, this message translates to:
  /// **'Welcome back.'**
  String get ui_auth_signInHeadline;

  /// No description provided for @ui_auth_signInSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in to pick up your trips.'**
  String get ui_auth_signInSubtitle;

  /// No description provided for @ui_auth_signUpHeadline.
  ///
  /// In en, this message translates to:
  /// **'Start your story.'**
  String get ui_auth_signUpHeadline;

  /// No description provided for @ui_auth_signUpSubtitle.
  ///
  /// In en, this message translates to:
  /// **'One account for every city.'**
  String get ui_auth_signUpSubtitle;

  /// No description provided for @ui_auth_emailHint.
  ///
  /// In en, this message translates to:
  /// **'name@email.com'**
  String get ui_auth_emailHint;

  /// No description provided for @ui_auth_passwordHintSignIn.
  ///
  /// In en, this message translates to:
  /// **'Your password'**
  String get ui_auth_passwordHintSignIn;

  /// No description provided for @ui_auth_passwordHintSignUp.
  ///
  /// In en, this message translates to:
  /// **'At least 8 characters'**
  String get ui_auth_passwordHintSignUp;

  /// No description provided for @ui_auth_confirmPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm password'**
  String get ui_auth_confirmPassword;

  /// No description provided for @ui_auth_confirmHint.
  ///
  /// In en, this message translates to:
  /// **'Repeat your password'**
  String get ui_auth_confirmHint;

  /// No description provided for @ui_auth_passwordMismatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords don\'t match'**
  String get ui_auth_passwordMismatch;

  /// No description provided for @ui_auth_newHere.
  ///
  /// In en, this message translates to:
  /// **'New to Egyptory?'**
  String get ui_auth_newHere;

  /// No description provided for @ui_auth_createAccount.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get ui_auth_createAccount;

  /// No description provided for @ui_auth_alreadyExploring.
  ///
  /// In en, this message translates to:
  /// **'Already exploring?'**
  String get ui_auth_alreadyExploring;

  /// No description provided for @ui_auth_onboardingKicker.
  ///
  /// In en, this message translates to:
  /// **'One last step'**
  String get ui_auth_onboardingKicker;

  /// No description provided for @ui_auth_onboardingHeadline.
  ///
  /// In en, this message translates to:
  /// **'Set up your\nprofile.'**
  String get ui_auth_onboardingHeadline;

  /// No description provided for @ui_auth_nameHint.
  ///
  /// In en, this message translates to:
  /// **'What should we call you?'**
  String get ui_auth_nameHint;

  /// No description provided for @ui_auth_iAm.
  ///
  /// In en, this message translates to:
  /// **'I am a'**
  String get ui_auth_iAm;

  /// No description provided for @ui_auth_roleTravelerTitle.
  ///
  /// In en, this message translates to:
  /// **'Traveler'**
  String get ui_auth_roleTravelerTitle;

  /// No description provided for @ui_auth_roleTravelerBody.
  ///
  /// In en, this message translates to:
  /// **'Plan trips, join groups and hear Egypt\'s stories.'**
  String get ui_auth_roleTravelerBody;

  /// No description provided for @ui_auth_roleOwnerTitle.
  ///
  /// In en, this message translates to:
  /// **'Restaurant owner'**
  String get ui_auth_roleOwnerTitle;

  /// No description provided for @ui_auth_roleOwnerBody.
  ///
  /// In en, this message translates to:
  /// **'Request to be featured in travelers\' plans.'**
  String get ui_auth_roleOwnerBody;

  /// No description provided for @place_about.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get place_about;

  /// No description provided for @place_inside.
  ///
  /// In en, this message translates to:
  /// **'Inside this place'**
  String get place_inside;

  /// No description provided for @place_snapListen.
  ///
  /// In en, this message translates to:
  /// **'Snap & Listen'**
  String get place_snapListen;

  /// No description provided for @place_addToPlan.
  ///
  /// In en, this message translates to:
  /// **'Add to plan'**
  String get place_addToPlan;

  /// No description provided for @place_reviews.
  ///
  /// In en, this message translates to:
  /// **'Reviews'**
  String get place_reviews;

  /// No description provided for @place_notFound.
  ///
  /// In en, this message translates to:
  /// **'This place could not be found.'**
  String get place_notFound;

  /// No description provided for @place_ratingLabel.
  ///
  /// In en, this message translates to:
  /// **'Rated {rating} out of 5'**
  String place_ratingLabel(String rating);

  /// No description provided for @passport_checkIn.
  ///
  /// In en, this message translates to:
  /// **'Check in'**
  String get passport_checkIn;

  /// No description provided for @passport_nearby.
  ///
  /// In en, this message translates to:
  /// **'Move within 250 metres to check in.'**
  String get passport_nearby;

  /// No description provided for @passport_verified.
  ///
  /// In en, this message translates to:
  /// **'Visit verified'**
  String get passport_verified;

  /// No description provided for @passport_location.
  ///
  /// In en, this message translates to:
  /// **'Allow location access and try again.'**
  String get passport_location;

  /// No description provided for @passport_retry.
  ///
  /// In en, this message translates to:
  /// **'Could not save. Try again.'**
  String get passport_retry;

  /// No description provided for @passport_title.
  ///
  /// In en, this message translates to:
  /// **'Your Egypt'**
  String get passport_title;

  /// No description provided for @passport_history.
  ///
  /// In en, this message translates to:
  /// **'Your visits'**
  String get passport_history;

  /// No description provided for @passport_empty.
  ///
  /// In en, this message translates to:
  /// **'Check in to unlock your first city.'**
  String get passport_empty;

  /// No description provided for @passport_locked.
  ///
  /// In en, this message translates to:
  /// **'Locked'**
  String get passport_locked;

  /// No description provided for @passport_simulated.
  ///
  /// In en, this message translates to:
  /// **'Simulated visit'**
  String get passport_simulated;

  /// No description provided for @reviews_all.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get reviews_all;

  /// No description provided for @reviews_write.
  ///
  /// In en, this message translates to:
  /// **'Write a review'**
  String get reviews_write;

  /// No description provided for @reviews_tips.
  ///
  /// In en, this message translates to:
  /// **'Local tips'**
  String get reviews_tips;

  /// No description provided for @reviews_addTip.
  ///
  /// In en, this message translates to:
  /// **'Add a tip'**
  String get reviews_addTip;

  /// No description provided for @reviews_text.
  ///
  /// In en, this message translates to:
  /// **'Your experience'**
  String get reviews_text;

  /// No description provided for @reviews_post.
  ///
  /// In en, this message translates to:
  /// **'Post'**
  String get reviews_post;

  /// No description provided for @reviews_saved.
  ///
  /// In en, this message translates to:
  /// **'Posted'**
  String get reviews_saved;

  /// No description provided for @reviews_eligible.
  ///
  /// In en, this message translates to:
  /// **'Check in here or complete a trip that includes this place before writing a review.'**
  String get reviews_eligible;

  /// No description provided for @reviews_localPreview.
  ///
  /// In en, this message translates to:
  /// **'Your tip will show a Local badge for this city.'**
  String get reviews_localPreview;

  /// No description provided for @reviews_feedback.
  ///
  /// In en, this message translates to:
  /// **'How was your trip?'**
  String get reviews_feedback;

  /// No description provided for @reviews_city.
  ///
  /// In en, this message translates to:
  /// **'The city overall'**
  String get reviews_city;

  /// No description provided for @reviews_places.
  ///
  /// In en, this message translates to:
  /// **'Places you visited'**
  String get reviews_places;

  /// No description provided for @reviews_stopComment.
  ///
  /// In en, this message translates to:
  /// **'Comment (optional)'**
  String get reviews_stopComment;

  /// No description provided for @reviews_mates.
  ///
  /// In en, this message translates to:
  /// **'Rate your trip mates'**
  String get reviews_mates;

  /// No description provided for @reviews_shownAs.
  ///
  /// In en, this message translates to:
  /// **'Shown as'**
  String get reviews_shownAs;

  /// No description provided for @reviews_feedbackPost.
  ///
  /// In en, this message translates to:
  /// **'Post feedback'**
  String get reviews_feedbackPost;

  /// No description provided for @reviews_completedOnly.
  ///
  /// In en, this message translates to:
  /// **'Feedback opens for members after the trip is completed.'**
  String get reviews_completedOnly;

  /// No description provided for @reviews_edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get reviews_edit;

  /// No description provided for @reviews_summary.
  ///
  /// In en, this message translates to:
  /// **'What these travelers say'**
  String get reviews_summary;

  /// No description provided for @reviews_summaryCount.
  ///
  /// In en, this message translates to:
  /// **'AI · {count} reviews'**
  String reviews_summaryCount(int count);

  /// No description provided for @passport_progress.
  ///
  /// In en, this message translates to:
  /// **'{count} of 27'**
  String passport_progress(int count);

  /// No description provided for @reviews_posted.
  ///
  /// In en, this message translates to:
  /// **'Already posted'**
  String get reviews_posted;

  /// No description provided for @reviews_chooseStars.
  ///
  /// In en, this message translates to:
  /// **'Choose a city rating to post feedback.'**
  String get reviews_chooseStars;

  /// No description provided for @passport_unlocked.
  ///
  /// In en, this message translates to:
  /// **'{city} unlocked'**
  String passport_unlocked(String city);

  /// No description provided for @passport_gem.
  ///
  /// In en, this message translates to:
  /// **'Hidden gem · {name}'**
  String passport_gem(String name);

  /// No description provided for @reviews_visitDetail.
  ///
  /// In en, this message translates to:
  /// **'Day {day} · {minutes} min'**
  String reviews_visitDetail(int day, int minutes);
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
