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
  String get join_forYou => 'For you';

  @override
  String get join_all => 'All plans';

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
  String get album_visOnlyMeHint => 'Only you.';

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
  String get album_deleteConfirm => 'Delete this photo for everyone?';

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
  String get snap_title => 'Snap and Listen';
}
