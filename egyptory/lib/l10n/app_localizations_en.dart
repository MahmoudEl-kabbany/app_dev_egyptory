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
  String get common_errorPermission =>
      'You don\'t have access to this. It may be private, or your access changed.';

  @override
  String get common_errorNetwork =>
      'No connection. Check your internet and try again.';

  @override
  String get common_errorNotFound => 'This doesn\'t exist anymore.';

  @override
  String get common_errorBusy =>
      'Too many requests right now. Wait a moment and try again.';

  @override
  String get common_errorTimeout =>
      'This is taking too long. Please try again.';

  @override
  String get common_errorSignIn => 'Please sign in again to continue.';

  @override
  String get common_errorGeneric =>
      'Please try again. If it keeps happening, restart the app.';

  @override
  String get common_errorDetails => 'Details';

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
  String get auth_forgotPassword => 'Forgot password?';

  @override
  String get auth_resetEmailRequired => 'Enter your email address first.';

  @override
  String get auth_resetSent =>
      'If an account exists for that email, a password reset link is on its way.';

  @override
  String get auth_errInvalidCredentials =>
      'That email and password don\'t match.';

  @override
  String get auth_errInvalidEmail => 'Enter a valid email address.';

  @override
  String get auth_errEmailInUse =>
      'An account already uses that email. Try signing in instead.';

  @override
  String get auth_errWeakPassword =>
      'Choose a stronger password and try again.';

  @override
  String get auth_errUserDisabled =>
      'This account is disabled. Contact support for help.';

  @override
  String get auth_errTooManyRequests =>
      'Too many attempts. Wait a moment and try again.';

  @override
  String get auth_errNetwork =>
      'We couldn\'t reach the sign-in service. Check your connection and try again.';

  @override
  String get auth_errGeneric =>
      'We couldn\'t complete that request. Please try again.';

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
  String get profile_publicTitle => 'Traveler profile';

  @override
  String get profile_notFound => 'This profile is not available.';

  @override
  String get profile_plansJoined => 'plans joined';

  @override
  String get profile_tripMateRating => 'trip-mate rating';

  @override
  String get profile_citiesExplored => 'cities explored';

  @override
  String get profile_recentReviews => 'From trip mates';

  @override
  String get profile_noReviews => 'No trip-mate reviews yet.';

  @override
  String get profile_blockUser => 'Block';

  @override
  String get profile_unblockUser => 'Unblock';

  @override
  String get profile_blockConfirm =>
      'Block this traveler? They won\'t be able to request to join your public trips.';

  @override
  String get profile_unblockConfirm => 'Unblock this traveler?';

  @override
  String get profile_blockedUsers => 'Blocked travelers';

  @override
  String get profile_noBlockedUsers => 'You haven\'t blocked anyone.';

  @override
  String get profile_blocked => 'Traveler blocked.';

  @override
  String get profile_unblocked => 'Traveler unblocked.';

  @override
  String get profile_safetyActions => 'Profile safety actions';

  @override
  String get profile_premiumTitle => 'Premium demo access';

  @override
  String get profile_premiumHelp =>
      'Hide featured places from your generated plans.';

  @override
  String get safety_report => 'Report';

  @override
  String get safety_reportReason => 'Why are you reporting this?';

  @override
  String get safety_reasonInappropriate => 'Inappropriate';

  @override
  String get safety_reasonPrivacy => 'Shows me without my consent';

  @override
  String get safety_reasonSpam => 'Spam or unrelated';

  @override
  String get safety_reported => 'Thanks, we\'ll review it.';

  @override
  String get settings_title => 'Settings';

  @override
  String get settings_language => 'Language';

  @override
  String get settings_arabic => 'العربية';

  @override
  String get settings_english => 'English';

  @override
  String get owner_listingCreate => 'Add restaurant';

  @override
  String get owner_listingEdit => 'Edit listing';

  @override
  String get owner_listingSelect => 'Restaurant';

  @override
  String get owner_listingCity => 'City';

  @override
  String get owner_listingNameRequired => 'Enter a restaurant name.';

  @override
  String get owner_listingIdentity => 'Identity';

  @override
  String get owner_listingNameEn => 'English display name';

  @override
  String get owner_listingNameAr => 'Arabic place name';

  @override
  String get owner_listingCuisine => 'Cuisine';

  @override
  String get owner_listingPhone => 'Phone';

  @override
  String get owner_listingLocation => 'Location';

  @override
  String get owner_listingChooseLocation => 'Choose location on map';

  @override
  String get owner_listingDragPin =>
      'Drag pin to choose the restaurant location';

  @override
  String get owner_listingConfirmLocation => 'Use this location';

  @override
  String get owner_listingHours => 'Opening hours';

  @override
  String get owner_listingClosed => 'Closed';

  @override
  String get owner_listingOpen => 'Open';

  @override
  String get owner_listingClose => 'Close';

  @override
  String get owner_listingPlannerDetails => 'Planner details';

  @override
  String get owner_listingVisitDuration => 'Visit duration (minutes)';

  @override
  String get owner_listingOutdoor => 'Outdoor seating';

  @override
  String get owner_listingFamilyFriendly => 'Family-friendly';

  @override
  String get owner_listingTags => 'Cuisine and experience tags';

  @override
  String get owner_listingDescriptionEn => 'Description (English)';

  @override
  String get owner_listingDescriptionAr => 'Description (Arabic content)';

  @override
  String get owner_listingLocationRequired => 'Choose a location on the map.';

  @override
  String get owner_listingHoursRequired =>
      'Add at least one valid opening window.';

  @override
  String get owner_listingSaved => 'Restaurant listing saved.';

  @override
  String get owner_listingLoadError =>
      'Couldn\'t load your restaurant listings.';

  @override
  String get owner_listingNoRestaurants =>
      'Add a restaurant to create its planner listing.';

  @override
  String get owner_reviewsEmpty => 'No visible restaurant reviews yet.';

  @override
  String get owner_reviewsTitle => 'Guest reviews';

  @override
  String get owner_featuredTitle => 'Get featured';

  @override
  String get owner_featuredPlans => 'Plans this week';

  @override
  String get owner_featuredPageTaps => 'Page taps';

  @override
  String get owner_featuredRating => 'Guest rating';

  @override
  String get owner_featuredPeriod => 'Campaign length';

  @override
  String get owner_featuredWeek => '1 week';

  @override
  String get owner_featuredMonth => '1 month';

  @override
  String get owner_featuredThreeMonths => '3 months';

  @override
  String get owner_featuredSlots => 'Meal times';

  @override
  String get owner_featuredLunch => 'Lunch';

  @override
  String get owner_featuredDinner => 'Dinner';

  @override
  String get owner_featuredFamilyTrips => 'Family trips';

  @override
  String get owner_featuredActive => 'Campaign active';

  @override
  String get owner_featuredLive => 'Live';

  @override
  String owner_featuredUntil(String date) {
    return 'Until $date · Shown as Featured to travelers';
  }

  @override
  String get owner_businessOwner => 'Business owner';

  @override
  String get owner_featuredPending => 'Request pending';

  @override
  String get owner_featuredExpired => 'Campaign expired';

  @override
  String get owner_featuredRejected => 'Request rejected';

  @override
  String get owner_featuredRequest => 'Request featuring';

  @override
  String get owner_featuredNoRestaurant =>
      'Create a restaurant listing before requesting featuring.';

  @override
  String get owner_featuredCallout =>
      'Featured restaurants are considered when they fit the trip route, opening hours, tastes, and campaign audience. Premium plans exclude featured places.';

  @override
  String get owner_featuredRequestSent =>
      'Featuring request sent. Valid requests are approved automatically.';

  @override
  String get owner_featuredRequestFailed =>
      'The featuring request couldn\'t be sent.';

  @override
  String get owner_featuredSelectSlot => 'Choose lunch or dinner.';

  @override
  String get trips_familyTrip => 'Family trip';

  @override
  String get trips_title => 'Your trips';

  @override
  String get trips_new => 'Plan a trip';

  @override
  String get trips_joinByCode => 'Join with a code';

  @override
  String get trips_joinPublic => 'Join a trip';

  @override
  String get trips_upcoming => 'Upcoming';

  @override
  String get trips_past => 'Past';

  @override
  String get trips_empty => 'No trips yet. Plan one or join your friends.';

  @override
  String trips_dayCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String trips_memberCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count travelers',
      one: '1 traveler',
    );
    return '$_temp0';
  }

  @override
  String trips_planYourTrip(String city) {
    return 'Plan your $city trip';
  }

  @override
  String get trips_chooseCity => 'Choose a city';

  @override
  String get trips_titleLabel => 'Trip name';

  @override
  String get trips_startDate => 'Start date';

  @override
  String get trips_days => 'Days';

  @override
  String get trips_yourTastes => 'Your tastes (the AI merges everyone\'s)';

  @override
  String get trips_pace => 'Pace';

  @override
  String get trips_paceSlow => 'Slow';

  @override
  String get trips_paceMedium => 'Medium';

  @override
  String get trips_paceFast => 'Fast';

  @override
  String get trips_premiumNoFeatured =>
      'Premium: no featured places, stops are chosen by rating and fit only';

  @override
  String get trips_generate => 'Generate my plan';

  @override
  String get trips_generating => 'Building your plan…';

  @override
  String trips_planFailed(String error) {
    return 'Trip created, but the plan couldn\'t be generated: $error';
  }

  @override
  String get trips_invite => 'Invite friends';

  @override
  String get trips_inviteCode => 'Invite code';

  @override
  String get trips_shareInvite => 'Share invite';

  @override
  String get trips_accessLabel => 'Friends who join can';

  @override
  String get trips_accessEdit => 'Edit';

  @override
  String get trips_accessVote => 'Vote';

  @override
  String get trips_accessView => 'View only';

  @override
  String trips_shareText(String city, String link, String code) {
    return 'Join my $city trip on Egyptory! Open $link or enter the code $code in the app.';
  }

  @override
  String get trips_enterCode => 'Enter the 6-character code';

  @override
  String get trips_scanQr => 'Scan QR code';

  @override
  String get trips_join => 'Join';

  @override
  String get trips_invalidCode => 'This invite code doesn\'t exist.';

  @override
  String get trips_alreadyMember => 'You\'re already in this trip.';

  @override
  String get trips_youreInvited => 'You\'re invited';

  @override
  String get trips_openTrip => 'Open trip';

  @override
  String get trips_pickTastes => 'Pick your tastes';

  @override
  String trips_joinedAs(String access) {
    return 'You\'ll join with $access access';
  }

  @override
  String trips_dayN(int n) {
    return 'Day $n';
  }

  @override
  String get trips_live => 'Live';

  @override
  String trips_conflicts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Group match · $count conflicts',
      one: 'Group match · 1 conflict',
    );
    return '$_temp0';
  }

  @override
  String get trips_boost => 'Boost';

  @override
  String get trips_veto => 'Veto';

  @override
  String get trips_proposedByAi => 'Proposed by AI';

  @override
  String trips_proposedBy(String name) {
    return 'Proposed by $name';
  }

  @override
  String trips_voteTally(int boosts, int vetoes) {
    return '$boosts boosts · $vetoes vetoes';
  }

  @override
  String get trips_lockPlan => 'Lock plan (organizer)';

  @override
  String get trips_lockConfirm =>
      'Lock the plan? Members won\'t be able to edit stops or vote.';

  @override
  String get trips_unlockPlan => 'Unlock plan';

  @override
  String get trips_locked => 'Plan locked';

  @override
  String get trips_addStop => 'Add stop';

  @override
  String get trips_removeStop => 'Remove stop';

  @override
  String trips_walkMin(int min) {
    return '$min min walk';
  }

  @override
  String get trips_dayPlan => 'Day plan';

  @override
  String get trips_rebuildFromHere => 'Rebuild from here';

  @override
  String get trips_markCompleted => 'Mark trip completed';

  @override
  String get trips_completedBanner =>
      'Trip done! Rate the places and your trip mates.';

  @override
  String get trips_rateTrip => 'Rate the trip';

  @override
  String get trips_leave => 'Leave trip';

  @override
  String get trips_leaveConfirm =>
      'Leave this trip? You\'ll need a new invite to come back.';

  @override
  String get trips_noStops => 'No stops for this day yet.';

  @override
  String get trips_menuRequests => 'Join requests';

  @override
  String get trips_menuMeet => 'Meeting point';

  @override
  String get trips_menuAlbum => 'Egyptures album';

  @override
  String get trips_settings => 'Trip settings';

  @override
  String get trips_confirm => 'Confirm';

  @override
  String get trips_viewOnly => 'You can view this plan';

  @override
  String get trips_planningHint =>
      'Planning your days… this can take up to 15 seconds.';

  @override
  String get trips_noPlacesCity => 'No places here yet for this city.';

  @override
  String trips_stepOf(int step, int total) {
    return 'Step $step of $total';
  }

  @override
  String get trips_daysAndGroup => 'Days and group';

  @override
  String get trips_everyonesTastes => 'Everyone\'s tastes (AI merges them)';

  @override
  String get trips_invitePlus => '+ invite';

  @override
  String get trips_inviteAfter =>
      'Invite friends from the plan once it\'s ready.';

  @override
  String trips_startsOn(String date) {
    return 'Starts $date';
  }

  @override
  String get trips_groupMatch => 'Group match';

  @override
  String get trips_groupHappy => 'Everyone\'s tastes fit today\'s plan.';

  @override
  String get trips_fixIt => 'Fix it';

  @override
  String trips_boostedBy(String name) {
    return 'Boosted by $name';
  }

  @override
  String trips_votedOf(int count, int total) {
    return 'voted $count of $total';
  }

  @override
  String get trips_vote => 'Vote';

  @override
  String trips_daysInCity(int count, String city) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days in $city',
      one: '1 day in $city',
    );
    return '$_temp0';
  }

  @override
  String get trips_aiOrdered => 'AI ordered by distance, hours and heat';

  @override
  String trips_taxiMin(int min) {
    return '$min min by taxi';
  }

  @override
  String get trips_openTimeline => 'Day timeline';

  @override
  String get trips_moreActions => 'More';

  @override
  String get trips_completedShort => 'Done';

  @override
  String get trips_planTrip => 'Plan your trip';

  @override
  String get trips_copied => 'Code copied';

  @override
  String get trips_copyCode => 'Copy code';

  @override
  String get trips_joinCodeHint =>
      'Ask the organizer for the 6-character code, or scan their QR.';

  @override
  String get trips_scanHint => 'Point the camera at the organizer\'s QR code.';

  @override
  String get trips_inviteHint =>
      'Friends scan the QR or type the code in Trips → Join with a code.';

  @override
  String get trips_lockTitle => 'Lock the plan?';

  @override
  String get trips_lock => 'Lock';

  @override
  String get trips_completeTitle => 'Mark the trip as done?';

  @override
  String get trips_completeConfirm =>
      'Members can then rate the places and their trip mates. The plan can\'t be edited after this.';

  @override
  String get trips_complete => 'Mark as done';

  @override
  String get trips_leaveTitle => 'Leave this trip?';

  @override
  String get trips_removeTitle => 'Remove this stop?';

  @override
  String trips_removeConfirm(String place) {
    return '$place will be removed from the plan for everyone.';
  }

  @override
  String get trips_remove => 'Remove';

  @override
  String get trips_chooseCityFirst => 'Choose a city first';

  @override
  String get trips_public => 'Public plan';

  @override
  String get trips_publicHint =>
      'Travelers can find this plan and ask to join.';

  @override
  String get trips_limits => 'Who can ask to join';

  @override
  String get trips_womenOnly => 'Women only';

  @override
  String get trips_ageRange => 'Age range';

  @override
  String get trips_anyAge => 'Any age';

  @override
  String get trips_maxMembers => 'Max members';

  @override
  String get trips_noLimit => 'No limit';

  @override
  String get trips_saved => 'Saved';

  @override
  String get join_title => 'Join a trip';

  @override
  String get join_forYou => 'For you (AI)';

  @override
  String get join_all => 'All public plans';

  @override
  String get join_solo => 'Solo travelers';

  @override
  String join_match(int percent) {
    return '$percent% match';
  }

  @override
  String get join_request => 'Request to join';

  @override
  String get join_requested => 'Requested';

  @override
  String get join_cancelRequest => 'Cancel request';

  @override
  String get join_openTrip => 'Open trip';

  @override
  String get join_rejected => 'Not this time';

  @override
  String get join_viewPlan => 'View plan';

  @override
  String get join_noPlans =>
      'No public plans you can join here yet. Try another city.';

  @override
  String join_ages(int min, int max) {
    return 'Ages $min–$max';
  }

  @override
  String join_agesFrom(int min) {
    return 'Ages $min+';
  }

  @override
  String join_agesUpTo(int max) {
    return 'Up to $max';
  }

  @override
  String join_spots(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count spots left',
      one: '1 spot left',
    );
    return '$_temp0';
  }

  @override
  String get join_myTastes => 'Your tastes';

  @override
  String get join_pickTastesHint =>
      'Pick your tastes to see how well each plan matches you.';

  @override
  String get join_requestSent => 'Request sent to the organizer';

  @override
  String get join_requestsTitle => 'Join requests';

  @override
  String get join_noRequests => 'No pending requests.';

  @override
  String get join_accept => 'Accept';

  @override
  String get join_reject => 'Reject';

  @override
  String get join_viewProfile => 'View profile';

  @override
  String join_accepted(String name) {
    return '$name joined the trip';
  }

  @override
  String get join_whoCanRequest => 'Who can request';

  @override
  String get join_everyone => 'Everyone';

  @override
  String get join_privateHint =>
      'This plan is private. Make it public so travelers can find it and request to join.';

  @override
  String get join_preview => 'Plan preview';

  @override
  String join_publicPlansIn(String city) {
    return 'Public plans in $city';
  }

  @override
  String get join_filters => 'City and tastes';

  @override
  String get join_pick => 'Pick';

  @override
  String join_joinedOf(int count, int max) {
    return '$count of $max joined';
  }

  @override
  String join_joinedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count joined',
      one: '1 joined',
    );
    return '$_temp0';
  }

  @override
  String join_by(String name) {
    return 'by $name';
  }

  @override
  String join_bySolo(String name) {
    return 'by $name (solo)';
  }

  @override
  String join_newCount(int count) {
    return '$count new';
  }

  @override
  String join_yourPublicPlan(String title) {
    return 'Your public plan: $title';
  }

  @override
  String join_yourPrivatePlan(String title) {
    return 'Your private plan: $title';
  }

  @override
  String join_whoCanRequestLine(String who) {
    return 'Who can request: $who';
  }

  @override
  String get join_edit => 'Edit';

  @override
  String get join_plansJoined => 'plans joined';

  @override
  String get join_tripMateRating => 'trip-mate rating';

  @override
  String get join_citiesExplored => 'cities explored';

  @override
  String join_plansJoinedN(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count plans joined',
      one: '1 plan joined',
    );
    return '$_temp0';
  }

  @override
  String get join_fromTripMates => 'From their trip mates';

  @override
  String get join_female => 'Female';

  @override
  String get join_male => 'Male';

  @override
  String get join_footnote =>
      'Requesters choose which profile details they share. You can block or report anyone.';

  @override
  String get notif_open => 'Open';

  @override
  String get meet_share => 'Share my location';

  @override
  String get meet_shareHint =>
      'Only members of this trip see it. Turn it off anytime.';

  @override
  String get meet_fairPoint => 'AI fair point';

  @override
  String get meet_fairNeedOne => 'Nobody is sharing a location yet.';

  @override
  String meet_fairSet(String place) {
    return 'Meeting point set: $place';
  }

  @override
  String get meet_point => 'Meeting point';

  @override
  String get meet_noPoint =>
      'No meeting point yet. Long-press the map or use AI fair point.';

  @override
  String get meet_pinned => 'Pinned spot';

  @override
  String get meet_notSharing => 'Not sharing';

  @override
  String meet_away(String km, int min) {
    return '$km km · $min min walk';
  }

  @override
  String get meet_you => 'You';

  @override
  String get meet_simulated => 'Simulated';

  @override
  String get meet_permissionDenied =>
      'Location permission is off. Turn it on in Settings to share.';

  @override
  String get meet_sharingOn => 'Sharing location: on';

  @override
  String get meet_sharingOff => 'Sharing location: off';

  @override
  String get meet_meetHere => 'Meet here';

  @override
  String meet_meetAt(String place) {
    return 'Meet at $place';
  }

  @override
  String get meet_pickPoint => 'Pick a meeting point';

  @override
  String meet_distanceMin(String distance, int min) {
    return '$distance · $min min';
  }

  @override
  String meet_nearbyTitle(String place, String distance) {
    return '$place is $distance away';
  }

  @override
  String get meet_nearbyAdd => 'Add it to today\'s plan?';

  @override
  String get meet_add => 'Add';

  @override
  String meet_added(String place, int day) {
    return 'Added $place to day $day';
  }

  @override
  String album_titleCity(String city) {
    return '$city Egyptures';
  }

  @override
  String album_photoCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count photos',
      one: '1 photo',
    );
    return '$_temp0';
  }

  @override
  String album_tagged(String place) {
    return 'Tagged: $place · you can change it any time';
  }

  @override
  String get album_untagged => 'You can change it any time';

  @override
  String album_visGroupNames(String names) {
    return '$names and you in this trip';
  }

  @override
  String album_visEveryonePlace(String place) {
    return 'Shown on the $place place page. Reportable.';
  }

  @override
  String get album_you => 'You';

  @override
  String get album_whoCanSeeShort => 'Who can see?';

  @override
  String get album_deleteTitle => 'Delete this photo?';

  @override
  String get album_title => 'Egyptures';

  @override
  String get album_all => 'All';

  @override
  String get album_group => 'Group';

  @override
  String get album_onlyMe => 'Only me';

  @override
  String get album_add => 'Add photos';

  @override
  String get album_empty => 'No photos yet. Add the first one!';

  @override
  String get album_gallery => 'Gallery';

  @override
  String get album_camera => 'Camera';

  @override
  String album_uploading(int done, int total) {
    return 'Uploading $done/$total…';
  }

  @override
  String album_uploaded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count photos added',
      one: '1 photo added',
    );
    return '$_temp0';
  }

  @override
  String get album_whoCanSee => 'Who can see this photo?';

  @override
  String get album_visOnlyMeHint => 'Private to your account';

  @override
  String get album_visGroup => 'My group';

  @override
  String get album_visGroupHint => 'Everyone in this trip.';

  @override
  String get album_visEveryone => 'Everyone';

  @override
  String get album_visEveryoneHint =>
      'All travelers, on the place\'s page too.';

  @override
  String get album_tagPlace => 'Place (optional)';

  @override
  String get album_noPlace => 'No place';

  @override
  String get album_delete => 'Delete photo';

  @override
  String get album_deleteConfirm =>
      'It will be removed for everyone in the trip.';

  @override
  String get album_report => 'Report photo';

  @override
  String get album_reportReason => 'Why are you reporting this photo?';

  @override
  String get album_reasonInappropriate => 'Inappropriate';

  @override
  String get album_reasonPrivacy => 'Shows me without my consent';

  @override
  String get album_reasonSpam => 'Spam or unrelated';

  @override
  String get album_reported => 'Thanks, we\'ll review it.';

  @override
  String get album_hidden => 'Hidden after reports';

  @override
  String album_by(String name) {
    return 'by $name';
  }

  @override
  String loc_simulated(String place) {
    return 'Simulated · $place';
  }

  @override
  String get loc_gps => 'GPS';

  @override
  String get loc_title => 'Demo location';

  @override
  String get loc_useSimulated => 'Simulated location';

  @override
  String get loc_realGps => 'Real GPS';

  @override
  String get loc_walkToMeet => 'Walk to the meeting point';

  @override
  String get loc_luxor => 'Luxor';

  @override
  String get loc_cairo => 'Cairo';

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
  String get explore_todayTitle => 'Explore today';

  @override
  String explore_todayHeader(String city) {
    return 'Today in $city';
  }

  @override
  String explore_todayTotals(String time, String distance) {
    return '$time · $distance on the road';
  }

  @override
  String explore_todayHours(String hours) {
    return '$hours h';
  }

  @override
  String explore_todayHoursMin(String hours, String minutes) {
    return '$hours h $minutes min';
  }

  @override
  String explore_todayMinutes(String minutes) {
    return '$minutes min';
  }

  @override
  String get explore_todayOpenMap => 'Pick a spot on the map';

  @override
  String get explore_todayFrom => 'Starting from';

  @override
  String explore_todayCentre(String city) {
    return 'Starting from the centre of $city';
  }

  @override
  String get explore_todayPickCity => 'Where are you today?';

  @override
  String get explore_todayPickCityHint =>
      'You\'re far from our cities, or we can\'t see where you are. Pick a city and we\'ll start from its centre.';

  @override
  String get explore_todayLocationUnavailable =>
      'We can\'t see where you are. Pick a city to start from its centre.';

  @override
  String get explore_todayLength => 'How long?';

  @override
  String get explore_todayHalfDay => 'Half day · 4 h';

  @override
  String get explore_todayFullDay => 'Full day · 8 h';

  @override
  String get explore_todayStartAt => 'Start at';

  @override
  String get explore_todayEarlier => '30 minutes earlier';

  @override
  String get explore_todayLater => '30 minutes later';

  @override
  String get explore_todayMood => 'Mood · pick up to 2';

  @override
  String get explore_todayMoodRelaxed => 'Slow and relaxed';

  @override
  String get explore_todayMoodFoodie => 'Foodie';

  @override
  String get explore_todayMoodHistory => 'History';

  @override
  String get explore_todayMoodPhotos => 'Photos';

  @override
  String get explore_todayMoodGems => 'Hidden gems';

  @override
  String get explore_todayPlan => 'Plan my day';

  @override
  String get explore_todayReplan => 'Replan';

  @override
  String get explore_todayPlanning => 'Planning your day…';

  @override
  String explore_todayLegWalk(String minutes, String distance) {
    return '$minutes min walk · $distance';
  }

  @override
  String explore_todayLegTaxi(String minutes, String distance) {
    return '$minutes min by taxi · $distance';
  }

  @override
  String explore_todayLegFirstWalk(String minutes, String distance) {
    return '$minutes min walk from you · $distance';
  }

  @override
  String explore_todayLegFirstTaxi(String minutes, String distance) {
    return '$minutes min by taxi from you · $distance';
  }

  @override
  String get explore_todayNoCandidates =>
      'We couldn\'t find open places for that. Try another city, another mood or a different start time.';

  @override
  String get explore_todayAiFailed =>
      'The AI is resting, so this plan is ordered by code only and has no reasons.';

  @override
  String get explore_todayError => 'We couldn\'t plan your day. Try again.';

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
  String get explore_passportGold => 'Gold = explored';

  @override
  String explore_passportVisited(String date) {
    return 'Visited $date';
  }

  @override
  String get explore_passportStampLine =>
      'The stamp lands with a haptic thunk.';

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
  String get snap_howTitle => 'How it works';

  @override
  String get snap_step1 => 'Snap what\'s in front of you';

  @override
  String get snap_step2 => 'We match it to our notes';

  @override
  String get snap_step3 => 'Listen in English or Arabic';

  @override
  String get matching_tasteKicker => 'Your personal match';

  @override
  String get matching_tasteTitle => 'What do you love?';

  @override
  String matching_tasteSubtitle(String city) {
    return 'Pick 3 or more. We\'ll rank $city\'s public plans by how well they fit you.';
  }

  @override
  String matching_tasteCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count picked',
      one: '1 picked',
      zero: 'Nothing picked yet',
    );
    return '$_temp0';
  }

  @override
  String matching_tastePickMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Pick $count more',
      one: 'Pick 1 more',
    );
    return '$_temp0';
  }

  @override
  String get matching_tasteShow => 'Show my matches';

  @override
  String get matching_tasteNotNow => 'Not now';

  @override
  String get matching_ranking => 'Finding your best matches…';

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
  String get reviews_eligible =>
      'Check in here or complete a trip that includes this place before writing a review.';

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
  String get reviews_stopComment => 'Comment (optional)';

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
