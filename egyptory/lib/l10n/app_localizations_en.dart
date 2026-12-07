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
  String get explore_tapToZoom => 'Tap to zoom in';

  @override
  String get explore_zoomOut => 'Zoom out';

  @override
  String get explore_dragToBrowse => 'Drag to browse';

  @override
  String get explore_legendExplored => 'Explored';

  @override
  String get explore_legendAvailable => 'Available';

  @override
  String get explore_legendComingSoon => 'Coming soon';

  @override
  String get explore_seaMediterranean => 'Mediterranean Sea';

  @override
  String get explore_seaRed => 'Red Sea';

  @override
  String get explore_mapSemantics =>
      'Illustrated map of Egypt\'s 27 governorates. Tap a governorate or a city to zoom in.';

  @override
  String explore_comingSoonTitle(String city) {
    return '$city is coming soon';
  }

  @override
  String get explore_comingSoonBody =>
      'We are still collecting its places and stories. Check back soon.';

  @override
  String get explore_comingSoonOk => 'Got it';

  @override
  String explore_hubPlaceCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count places',
      one: '1 place',
    );
    return '$_temp0';
  }

  @override
  String explore_hubPlacesIn(String city) {
    return 'Places in $city';
  }

  @override
  String explore_hubStartTrip(String city) {
    return 'Start a $city trip with friends';
  }

  @override
  String get explore_hubPlanTrip => 'Plan trip';

  @override
  String get explore_hubSnap => 'Snap';

  @override
  String get explore_hubToday => 'Explore today';

  @override
  String explore_hubEmpty(String city) {
    return 'No places here yet. $city is coming soon.';
  }

  @override
  String get explore_hubHiddenGem => 'Hidden gem';

  @override
  String get explore_hubOpenNow => 'Open now';

  @override
  String get explore_hubClosedNow => 'Closed now';

  @override
  String get explore_hubClosedToday => 'Closed today';

  @override
  String explore_hubVisit(int minutes) {
    return '~$minutes min';
  }

  @override
  String explore_hubMeta(String type, int minutes) {
    return '$type · ~$minutes min';
  }

  @override
  String get explore_hubNoMatch => 'No places match these filters.';

  @override
  String get explore_themeIslamic => 'Islamic';

  @override
  String get explore_themeCoptic => 'Coptic';

  @override
  String get explore_themePharaonic => 'Pharaonic';

  @override
  String get explore_themeNile => 'Nile';

  @override
  String get explore_themeHiddenGems => 'Hidden gems';

  @override
  String get explore_themeFood => 'Food';

  @override
  String get explore_typeMonument => 'Monument';

  @override
  String get explore_typeMuseum => 'Museum';

  @override
  String get explore_typeMosque => 'Mosque';

  @override
  String get explore_typeChurch => 'Church';

  @override
  String get explore_typeTemple => 'Temple';

  @override
  String get explore_typeMarket => 'Market';

  @override
  String get explore_typeNature => 'Nature';

  @override
  String get explore_typeViewpoint => 'Viewpoint';

  @override
  String get explore_typeRestaurant => 'Restaurant';

  @override
  String get explore_typeCafe => 'Cafe';

  @override
  String get explore_typeOther => 'Place';

  @override
  String get snap_title => 'Snap and Listen';

  @override
  String snap_gpsPill(String place, String distance) {
    return 'GPS · $place · $distance';
  }

  @override
  String snap_gpsPillSimulated(String place, String distance) {
    return 'GPS · $place · $distance (simulated)';
  }

  @override
  String snap_meters(int meters) {
    return '$meters m';
  }

  @override
  String snap_km(String km) {
    return '$km km';
  }

  @override
  String get snap_close => 'Close';

  @override
  String get snap_takePhoto => 'Take photo';

  @override
  String get snap_chooseGallery => 'Choose from gallery';

  @override
  String get snap_captureHint =>
      'Take or choose a photo of what is in front of you.';

  @override
  String get snap_thingsHere => 'Things to snap here';

  @override
  String get snap_thingsHereHint => 'Or tap one to listen without a photo.';

  @override
  String get snap_howTitle => 'How it works';

  @override
  String get snap_step1 => 'Snap what\'s in front of you';

  @override
  String get snap_step2 => 'We match it to our notes';

  @override
  String get snap_step3 => 'Listen in English or Arabic';

  @override
  String get snap_identifying => 'Looking at your photo…';

  @override
  String get snap_isThis => 'Is this...?';

  @override
  String get snap_aiPill => 'AI · from curated notes';

  @override
  String snap_matchChip(String name, int percent) {
    return '$name? $percent%';
  }

  @override
  String get snap_hintField => 'Add a hint: Hathor columns';

  @override
  String get snap_mic => 'Speak a hint';

  @override
  String get snap_micUnavailable => 'The microphone is not available.';

  @override
  String get snap_identifyLimit =>
      'Today\'s AI limit is reached. Pick what you see.';

  @override
  String get snap_identifyFailed =>
      'We could not identify the photo. Pick what you see.';

  @override
  String get snap_noneNotMonument =>
      'This doesn\'t look like a monument. Point the camera at what you want to hear about, or pick it below.';

  @override
  String get snap_noneUnclear =>
      'The photo is too dark or blurry to tell. Try another photo, or pick it below.';

  @override
  String get snap_noneOther =>
      'We have no notes for what this shows. If it\'s one of these, tap it, or add a hint.';

  @override
  String get snap_noneGeneric =>
      'We couldn\'t tell what this is. Tap one of these, or add a hint to help.';

  @override
  String get snap_unsure =>
      'We\'re not sure. Is it one of these? Tap it, or add a hint.';

  @override
  String get snap_tryAnother => 'Try another photo';

  @override
  String get snap_play => 'Play';

  @override
  String get snap_stop => 'Stop';

  @override
  String get snap_short => '30 s';

  @override
  String get snap_deep => 'Go deeper';

  @override
  String get snap_langEn => 'EN';

  @override
  String get snap_langAr => 'عربي';

  @override
  String get snap_wrongMatch => 'Wrong match? Tell us what it is';

  @override
  String get snap_noVoiceEn =>
      'This device has no English voice, so here is the text.';

  @override
  String get snap_noVoiceAr =>
      'This device has no Arabic voice, so here is the text.';

  @override
  String get snap_fallbackLimit =>
      'Today\'s AI limit is reached, so this is read from the curated notes.';

  @override
  String get snap_fallbackFailed =>
      'The AI is not available right now, so this is read from the curated notes.';

  @override
  String get snap_noFacts => 'There are no curated notes for this yet.';

  @override
  String get snap_nothingHere => 'Nothing to identify here yet';

  @override
  String get snap_needsLocation => 'We don\'t know where you are yet.';

  @override
  String get snap_openMap => 'Open the map';

  @override
  String get snap_wrongTitle => 'What is it?';

  @override
  String get snap_wrongNote => 'Tell us more (optional)';

  @override
  String get snap_wrongSend => 'Send';

  @override
  String get snap_wrongThanks => 'Thanks! We\'ll check it.';

  @override
  String get snap_wrongFailed => 'Could not send. Try again.';

  @override
  String get snap_locTitle => 'Choose where you are';

  @override
  String get snap_locSearch => 'Search places';

  @override
  String snap_locFound(String place, String distance) {
    return '$place · $distance';
  }

  @override
  String snap_locThings(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count things to identify here',
      one: '1 thing to identify here',
    );
    return '$_temp0';
  }

  @override
  String get snap_locNothing => 'Nothing to identify here';

  @override
  String snap_locNearest(String place, String distance) {
    return 'Nearest: $place, $distance';
  }

  @override
  String get snap_locUseSpot => 'Use this spot';

  @override
  String get snap_locUseReal => 'Use my real location';

  @override
  String snap_locWalkTo(String place) {
    return 'Walk to $place';
  }

  @override
  String get snap_locYou => 'You';

  @override
  String get snap_locFinding => 'Finding your location…';

  @override
  String get snap_locFindingHint =>
      'Meanwhile, search a place above or tap the map.';

  @override
  String get snap_locAttribution => '© OpenStreetMap contributors';

  @override
  String get snap_warmTitle => 'Warm narration cache';

  @override
  String get snap_warmIntro =>
      'Pick a place to generate and cache its English and Arabic narrations (30 s and Go deeper). Each new one counts toward today\'s AI limit.';

  @override
  String snap_warmThings(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sub-elements',
      one: '1 sub-element',
    );
    return '$_temp0';
  }

  @override
  String snap_warmProgress(int done, int total) {
    return '$done of $total…';
  }

  @override
  String snap_warmResult(int ok, int total) {
    return '$ok of $total ready';
  }

  @override
  String get ui_show => 'Show';

  @override
  String get ui_hide => 'Hide';

  @override
  String get ui_ai => 'AI';

  @override
  String ui_percent(int percent) {
    return '$percent%';
  }

  @override
  String ui_matchPill(int percent) {
    return '$percent% match';
  }

  @override
  String ui_localCity(String city) {
    return 'Local · $city';
  }

  @override
  String ui_ratingOutOf(String rating) {
    return '$rating out of 5';
  }

  @override
  String ui_owner(String name) {
    return 'Owner: $name';
  }

  @override
  String get ui_routeParams => 'Route params';

  @override
  String get ui_goTo => 'Go to';

  @override
  String get ui_gallery_title => 'Widget gallery';

  @override
  String get ui_gallery_colors => 'Colors';

  @override
  String get ui_gallery_type => 'Typography';

  @override
  String get ui_gallery_buttons => 'Buttons';

  @override
  String get ui_gallery_chips => 'Chips and badges';

  @override
  String get ui_gallery_avatars => 'Avatars and ratings';

  @override
  String get ui_gallery_inputs => 'Inputs';

  @override
  String get ui_gallery_options => 'Option cards';

  @override
  String get ui_gallery_cards => 'Cards and callouts';

  @override
  String get ui_gallery_tabs => 'Tabs and toggles';

  @override
  String get ui_gallery_posters => 'Posters';

  @override
  String get ui_gallery_overlays => 'Dialogs, sheets, snackbars';

  @override
  String get ui_gallery_controls => 'Controls';

  @override
  String get ui_gallery_states => 'States';

  @override
  String get ui_gallery_headline => 'Where in Egypt next?';

  @override
  String get ui_gallery_subtitle => 'One account for every city.';

  @override
  String get ui_gallery_body =>
      'Plan trips with friends, meet fellow travelers and hear Egypt\'s history right where it happened.';

  @override
  String get ui_gallery_primary => 'Generate my plan';

  @override
  String get ui_gallery_disabled => 'Disabled';

  @override
  String get ui_gallery_lockPlan => 'Lock plan (organizer)';

  @override
  String get ui_gallery_requestJoin => 'Request to join';

  @override
  String get ui_gallery_viewPlan => 'View plan';

  @override
  String get ui_gallery_accept => 'Accept';

  @override
  String get ui_gallery_reject => 'Reject';

  @override
  String get ui_gallery_boost => 'Boost';

  @override
  String get ui_gallery_veto => 'Veto';

  @override
  String get ui_gallery_edit => 'Edit';

  @override
  String get ui_gallery_taste1 => 'Ancient history';

  @override
  String get ui_gallery_taste2 => 'Street food';

  @override
  String get ui_gallery_taste3 => 'Hidden gems';

  @override
  String get ui_gallery_all => 'All';

  @override
  String get ui_gallery_french => 'French';

  @override
  String get ui_gallery_german => 'German';

  @override
  String get ui_gallery_posterBadge => 'Deep guide';

  @override
  String get ui_gallery_stepOf => 'Step 1 of 2';

  @override
  String get ui_gallery_live => 'LIVE';

  @override
  String get ui_gallery_luxor => 'Luxor';

  @override
  String get ui_gallery_cairo => 'Cairo';

  @override
  String get ui_gallery_aswan => 'Aswan';

  @override
  String get ui_gallery_luxorOther => 'الأقصر';

  @override
  String get ui_gallery_cairoOther => 'القاهرة';

  @override
  String get ui_gallery_aswanOther => 'أسوان';

  @override
  String get ui_gallery_karnak => 'Karnak Temple';

  @override
  String get ui_gallery_tileSubtitle => 'Day 1 · 3 h';

  @override
  String get ui_gallery_nameRana => 'Rana';

  @override
  String get ui_gallery_nameSalma => 'Salma';

  @override
  String get ui_gallery_nameOmar => 'Omar';

  @override
  String get ui_gallery_emailHint => 'name@email.com';

  @override
  String get ui_gallery_passwordHint => 'At least 8 characters';

  @override
  String get ui_gallery_errorText => 'Enter a valid email address';

  @override
  String get ui_gallery_roleTraveler => 'Traveler';

  @override
  String get ui_gallery_roleTravelerSub =>
      'Plan trips, join groups and hear Egypt\'s stories.';

  @override
  String get ui_gallery_roleOwner => 'Restaurant owner';

  @override
  String get ui_gallery_roleOwnerSub =>
      'Request to be featured in travelers\' plans.';

  @override
  String get ui_gallery_visOnlyMe => 'Only me';

  @override
  String get ui_gallery_visOnlyMeSub => 'Private to your account';

  @override
  String get ui_gallery_visGroup => 'My group';

  @override
  String get ui_gallery_visGroupSub => 'Salma, Omar and you in this trip';

  @override
  String get ui_gallery_aiReason =>
      'You both picked street food, Fatimid history and a slow pace.';

  @override
  String get ui_gallery_summaryTitle => 'What French travelers say';

  @override
  String get ui_gallery_summaryCaption => 'AI · 38 reviews';

  @override
  String get ui_gallery_summaryText =>
      'Go at 7 am before the tour buses. The hypostyle hall is the highlight. Bring a hat.';

  @override
  String get ui_gallery_bannerText =>
      'Who can request: everyone · ages 20 to 40';

  @override
  String get ui_gallery_statPlans => 'plans joined';

  @override
  String get ui_gallery_statRating => 'trip-mate rating';

  @override
  String get ui_gallery_statCities => 'cities explored';

  @override
  String get ui_gallery_tabReviews => 'Reviews';

  @override
  String get ui_gallery_tabTips => 'Local tips (12)';

  @override
  String get ui_gallery_tabAbout => 'About';

  @override
  String get ui_gallery_thirty => '30 s';

  @override
  String get ui_gallery_deeper => 'Go deeper';

  @override
  String get ui_gallery_boostedBy => 'Boosted by Omar';

  @override
  String get ui_gallery_womenOnly => 'Women only';

  @override
  String get ui_gallery_showDialog => 'Show dialog';

  @override
  String get ui_gallery_showSheet => 'Show bottom sheet';

  @override
  String get ui_gallery_showSnack => 'Show snackbar';

  @override
  String get ui_gallery_dialogTitle => 'Delete this plan?';

  @override
  String get ui_gallery_dialogBody => 'This can\'t be undone.';

  @override
  String get ui_gallery_snack => 'Plan saved';

  @override
  String get ui_gallery_sheetTitle => 'Who can see this photo?';

  @override
  String get ui_gallery_switchLabel =>
      'Premium: no featured places, stops are chosen by rating and fit only';

  @override
  String ui_daysCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String ui_dayN(int n) {
    return 'Day $n';
  }

  @override
  String get ui_increase => 'More days';

  @override
  String get ui_decrease => 'Fewer days';

  @override
  String get ui_voiceInput => 'Voice input';

  @override
  String get ui_gallery_more => 'Planner and city pieces';

  @override
  String get ui_gallery_shortcutPlan => 'Plan a trip';

  @override
  String get ui_gallery_shortcutSnap => 'Snap';

  @override
  String get ui_gallery_shortcutFood => 'Local food';

  @override
  String get ui_gallery_askHint => 'Ask about this place';

  @override
  String get ui_gallery_karnakAr => 'معبد الكرنك';

  @override
  String get ui_gallery_narrationAr =>
      'كان معبد الكرنك أكبر مجمع ديني في مصر القديمة، وبُني على مدى أكثر من ألفي عام.';

  @override
  String get ui_welcome_title => 'Every stone\nhas a story.';

  @override
  String get ui_welcome_subtitle =>
      'Plan trips with friends, meet fellow travelers and hear Egypt\'s history right where it happened.';

  @override
  String get ui_welcome_createAccount => 'Create account';

  @override
  String get ui_welcome_tagline => 'STORY · HISTORY · TERRITORY';

  @override
  String get ui_auth_signInHeadline => 'Welcome back.';

  @override
  String get ui_auth_signInSubtitle => 'Sign in to pick up your trips.';

  @override
  String get ui_auth_signUpHeadline => 'Start your story.';

  @override
  String get ui_auth_signUpSubtitle => 'One account for every city.';

  @override
  String get ui_auth_emailHint => 'name@email.com';

  @override
  String get ui_auth_passwordHintSignIn => 'Your password';

  @override
  String get ui_auth_passwordHintSignUp => 'At least 8 characters';

  @override
  String get ui_auth_confirmPassword => 'Confirm password';

  @override
  String get ui_auth_confirmHint => 'Repeat your password';

  @override
  String get ui_auth_passwordMismatch => 'Passwords don\'t match';

  @override
  String get ui_auth_newHere => 'New to Egyptory?';

  @override
  String get ui_auth_createAccount => 'Create account';

  @override
  String get ui_auth_alreadyExploring => 'Already exploring?';

  @override
  String get ui_auth_onboardingKicker => 'One last step';

  @override
  String get ui_auth_onboardingHeadline => 'Set up your\nprofile.';

  @override
  String get ui_auth_nameHint => 'What should we call you?';

  @override
  String get ui_auth_iAm => 'I am a';

  @override
  String get ui_auth_roleTravelerTitle => 'Traveler';

  @override
  String get ui_auth_roleTravelerBody =>
      'Plan trips, join groups and hear Egypt\'s stories.';

  @override
  String get ui_auth_roleOwnerTitle => 'Restaurant owner';

  @override
  String get ui_auth_roleOwnerBody =>
      'Request to be featured in travelers\' plans.';

  @override
  String get place_about => 'About';

  @override
  String get place_inside => 'Inside this place';

  @override
  String get place_snapListen => 'Snap & Listen';

  @override
  String get place_addToPlan => 'Add to plan';

  @override
  String get place_reviews => 'Reviews';

  @override
  String get place_notFound => 'This place could not be found.';

  @override
  String place_ratingLabel(String rating) {
    return 'Rated $rating out of 5';
  }
}
