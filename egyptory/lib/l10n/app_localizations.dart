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

  /// No description provided for @snap_thingsHere.
  ///
  /// In en, this message translates to:
  /// **'Things to snap here'**
  String get snap_thingsHere;

  /// No description provided for @snap_thingsHereHint.
  ///
  /// In en, this message translates to:
  /// **'Or tap one to listen without a photo.'**
  String get snap_thingsHereHint;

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
