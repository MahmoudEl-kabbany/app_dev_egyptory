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
  String get auth_sessionExpired =>
      'Your session expired. Sign in again to finish setting up your profile.';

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
  String get auth_nameRequired => 'Enter your name to continue.';

  @override
  String get auth_finish => 'Finish';

  @override
  String get auth_skip => 'Skip optional details';

  @override
  String get auth_details => 'Profile details';

  @override
  String get profile_edit => 'Edit profile';

  @override
  String get profile_privacy => 'Profile privacy';

  @override
  String get profile_publicHint =>
      'Other signed-in people can see your name, role and profile photo. Choose which details they can see.';

  @override
  String get profile_gender => 'Gender';

  @override
  String get profile_age => 'Age';

  @override
  String get profile_birthYear => 'Birth year';

  @override
  String get profile_yearError =>
      'Enter a four-digit year from 1900 through this year.';

  @override
  String get profile_nationality => 'Nationality';

  @override
  String get profile_languages => 'Spoken languages';

  @override
  String get profile_addLanguage => 'Add a language';

  @override
  String get profile_homeCity => 'Home city';

  @override
  String get profile_cityUnavailable =>
      'Cities are unavailable. You can choose one later.';

  @override
  String get profile_none => 'Not specified';

  @override
  String get profile_female => 'Female';

  @override
  String get profile_male => 'Male';

  @override
  String get profile_choosePhoto => 'Choose photo';

  @override
  String get profile_changePhoto => 'Change photo';

  @override
  String get profile_removePhoto => 'Remove photo';

  @override
  String get profile_saveError =>
      'Your changes couldn’t be saved. Please try again.';

  @override
  String get profile_photoError =>
      'Couldn’t open this photo. Try a different image.';

  @override
  String get profile_photoCleanup =>
      'Your profile was saved. Retry to finish removing the old photo.';

  @override
  String get profile_search => 'Search';

  @override
  String get profile_clear => 'Clear selection';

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

  @override
  String get passport_checkIn => 'Check in';

  @override
  String get passport_nearby => 'Move within 250 metres to check in.';

  @override
  String get passport_verified => 'Visit verified';

  @override
  String get passport_location => 'Allow location access and try again.';

  @override
  String get passport_retry => 'Could not save. Try again.';

  @override
  String get passport_title => 'Your Egypt';

  @override
  String get passport_history => 'Your visits';

  @override
  String get passport_empty => 'Check in to unlock your first city.';

  @override
  String get passport_locked => 'Locked';

  @override
  String get passport_simulated => 'Simulated visit';

  @override
  String get reviews_all => 'All';

  @override
  String get reviews_write => 'Write a review';

  @override
  String get reviews_tips => 'Local tips';

  @override
  String get reviews_addTip => 'Add a tip';

  @override
  String get reviews_text => 'Your experience';

  @override
  String get reviews_post => 'Post';

  @override
  String get reviews_saved => 'Posted';

  @override
  String get reviews_eligible => 'Check in here before writing a review.';

  @override
  String get reviews_localPreview =>
      'Your tip will show a Local badge for this city.';

  @override
  String get reviews_feedback => 'How was your trip?';

  @override
  String get reviews_city => 'The city overall';

  @override
  String get reviews_places => 'Places you visited';

  @override
  String get reviews_mates => 'Rate your trip mates';

  @override
  String get reviews_shownAs => 'Shown as';

  @override
  String get reviews_feedbackPost => 'Post feedback';

  @override
  String get reviews_completedOnly =>
      'Feedback opens for members after the trip is completed.';

  @override
  String get reviews_edit => 'Edit';

  @override
  String get reviews_summary => 'What these travelers say';

  @override
  String reviews_summaryCount(int count) {
    return 'AI · $count reviews';
  }

  @override
  String passport_progress(int count) {
    return '$count of 27';
  }

  @override
  String get reviews_posted => 'Already posted';

  @override
  String get reviews_chooseStars => 'Choose a city rating to post feedback.';

  @override
  String passport_unlocked(String city) {
    return '$city unlocked';
  }

  @override
  String passport_gem(String name) {
    return 'Hidden gem · $name';
  }

  @override
  String reviews_visitDetail(int day, int minutes) {
    return 'Day $day · $minutes min';
  }
}
