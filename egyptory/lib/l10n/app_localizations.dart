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

  /// No description provided for @auth_sessionExpired.
  ///
  /// In en, this message translates to:
  /// **'Your session expired. Sign in again to finish setting up your profile.'**
  String get auth_sessionExpired;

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

  /// No description provided for @snap_title.
  ///
  /// In en, this message translates to:
  /// **'Snap and Listen'**
  String get snap_title;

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
  /// **'Check in here before writing a review.'**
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
