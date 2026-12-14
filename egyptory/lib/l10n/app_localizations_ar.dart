// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appName => 'إيجيبتوري';

  @override
  String get common_save => 'حفظ';

  @override
  String get common_cancel => 'إلغاء';

  @override
  String get common_retry => 'إعادة المحاولة';

  @override
  String get common_loading => 'جارٍ التحميل…';

  @override
  String get common_error => 'حدث خطأ ما';

  @override
  String get common_errorPermission =>
      'ليس لديك صلاحية للوصول إلى هذا. ربما يكون خاصاً أو تغيّرت صلاحيتك.';

  @override
  String get common_errorNetwork =>
      'لا يوجد اتصال. تحقّق من الإنترنت وحاول مرة أخرى.';

  @override
  String get common_errorNotFound => 'هذا لم يعد موجوداً.';

  @override
  String get common_errorBusy =>
      'طلبات كثيرة الآن. انتظر قليلاً وحاول مرة أخرى.';

  @override
  String get common_errorTimeout => 'يستغرق هذا وقتاً طويلاً. حاول مرة أخرى.';

  @override
  String get common_errorSignIn => 'سجّل الدخول مرة أخرى للمتابعة.';

  @override
  String get common_errorGeneric =>
      'حاول مرة أخرى. إذا تكرّر ذلك، أعد تشغيل التطبيق.';

  @override
  String get common_errorDetails => 'التفاصيل';

  @override
  String get common_empty => 'لا يوجد شيء هنا بعد';

  @override
  String get common_featured => 'مميّز';

  @override
  String get common_local => 'محلي';

  @override
  String get common_comingSoon => 'قريبًا';

  @override
  String get common_back => 'رجوع';

  @override
  String get nav_explore => 'استكشف';

  @override
  String get nav_trips => 'الرحلات';

  @override
  String get nav_snap => 'صوّر';

  @override
  String get nav_passport => 'جواز السفر';

  @override
  String get nav_profile => 'حسابي';

  @override
  String get nav_listing => 'القائمة';

  @override
  String get nav_featuring => 'الترويج';

  @override
  String get nav_reviews => 'التقييمات';

  @override
  String get auth_signInTitle => 'أهلًا بعودتك';

  @override
  String get auth_signUpTitle => 'أنشئ حسابك';

  @override
  String get auth_email => 'البريد الإلكتروني';

  @override
  String get auth_password => 'كلمة المرور';

  @override
  String get auth_signIn => 'تسجيل الدخول';

  @override
  String get auth_sessionExpired =>
      'انتهت جلستك. سجّل الدخول مرة أخرى لإكمال إعداد ملفك الشخصي.';

  @override
  String get auth_forgotPassword => 'هل نسيت كلمة المرور؟';

  @override
  String get auth_resetEmailRequired => 'أدخل بريدك الإلكتروني أولاً.';

  @override
  String get auth_resetSent =>
      'إذا كان هناك حساب بهذا البريد، فسيصلك رابط إعادة تعيين كلمة المرور.';

  @override
  String get auth_errInvalidCredentials =>
      'البريد الإلكتروني وكلمة المرور غير متطابقين.';

  @override
  String get auth_errInvalidEmail => 'أدخل عنوان بريد إلكتروني صالحًا.';

  @override
  String get auth_errEmailInUse =>
      'يوجد حساب بهذا البريد بالفعل. جرّب تسجيل الدخول.';

  @override
  String get auth_errWeakPassword => 'اختر كلمة مرور أقوى وحاول مرة أخرى.';

  @override
  String get auth_errUserDisabled =>
      'هذا الحساب معطّل. تواصل مع الدعم للمساعدة.';

  @override
  String get auth_errTooManyRequests =>
      'محاولات كثيرة جدًا. انتظر قليلاً ثم حاول مرة أخرى.';

  @override
  String get auth_errNetwork =>
      'تعذّر الاتصال بخدمة تسجيل الدخول. تحقّق من اتصالك وحاول مرة أخرى.';

  @override
  String get auth_errGeneric => 'تعذّر إكمال الطلب. حاول مرة أخرى.';

  @override
  String get auth_signUp => 'إنشاء حساب';

  @override
  String get auth_noAccount => 'ليس لديك حساب؟ أنشئ واحدًا';

  @override
  String get auth_haveAccount => 'لديك حساب بالفعل؟ سجّل الدخول';

  @override
  String get auth_onboardingTitle => 'عرّفنا بنفسك';

  @override
  String get auth_displayName => 'اسمك';

  @override
  String get auth_roleTraveler => 'أنا مسافر';

  @override
  String get auth_roleOwner => 'أملك مطعمًا';

  @override
  String get auth_continue => 'متابعة';

  @override
  String get auth_signOut => 'تسجيل الخروج';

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
  String get profile_publicTitle => 'ملف المسافر';

  @override
  String get profile_notFound => 'هذا الملف الشخصي غير متاح.';

  @override
  String get profile_plansJoined => 'رحلات انضم إليها';

  @override
  String get profile_tripMateRating => 'تقييم رفاق الرحلة';

  @override
  String get profile_citiesExplored => 'مدن استكشفها';

  @override
  String get profile_recentReviews => 'من رفاق الرحلة';

  @override
  String get profile_noReviews => 'لا توجد تقييمات من رفاق الرحلة بعد.';

  @override
  String get profile_blockUser => 'حظر';

  @override
  String get profile_unblockUser => 'إلغاء الحظر';

  @override
  String get profile_blockConfirm =>
      'حظر هذا المسافر؟ لن يتمكن من طلب الانضمام إلى رحلاتك العامة.';

  @override
  String get profile_unblockConfirm => 'إلغاء حظر هذا المسافر؟';

  @override
  String get profile_blockedUsers => 'المسافرون المحظورون';

  @override
  String get profile_noBlockedUsers => 'لم تحظر أي شخص.';

  @override
  String get profile_blocked => 'تم حظر المسافر.';

  @override
  String get profile_unblocked => 'تم إلغاء حظر المسافر.';

  @override
  String get profile_safetyActions => 'Profile safety actions';

  @override
  String get profile_premiumTitle => 'Premium demo access';

  @override
  String get profile_premiumHelp =>
      'Hide featured places from your generated plans.';

  @override
  String get safety_report => 'إبلاغ';

  @override
  String get safety_reportReason => 'لماذا تبلّغ عن هذا؟';

  @override
  String get safety_reasonInappropriate => 'محتوى غير لائق';

  @override
  String get safety_reasonPrivacy => 'يظهرني دون موافقتي';

  @override
  String get safety_reasonSpam => 'مزعج أو غير ذي صلة';

  @override
  String get safety_reported => 'شكرًا لك، سنراجع البلاغ.';

  @override
  String get settings_title => 'الإعدادات';

  @override
  String get settings_language => 'اللغة';

  @override
  String get settings_arabic => 'العربية';

  @override
  String get settings_english => 'English';

  @override
  String get owner_listingCreate => 'Add restaurant';

  @override
  String get owner_listingEdit => 'تعديل بيانات المطعم';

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
  String get owner_featuredLive => 'نشط';

  @override
  String owner_featuredUntil(String date) {
    return 'حتى $date · يظهر للمسافرين كمطعم مميّز';
  }

  @override
  String get owner_businessOwner => 'صاحب المطعم';

  @override
  String get owner_featuredPending => 'Request pending';

  @override
  String get owner_featuredExpired => 'Campaign expired';

  @override
  String get owner_featuredRejected => 'رُفض الطلب';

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
      'أُرسل طلب التمييز. تُعتمد الطلبات الصالحة تلقائيًا.';

  @override
  String get owner_featuredRequestFailed =>
      'The featuring request couldn\'t be sent.';

  @override
  String get owner_featuredSelectSlot => 'Choose lunch or dinner.';

  @override
  String get trips_familyTrip => 'Family trip';

  @override
  String get trips_title => 'رحلاتك';

  @override
  String get trips_new => 'خطّط لرحلة';

  @override
  String get trips_joinByCode => 'انضم برمز';

  @override
  String get trips_joinPublic => 'انضم إلى رحلة';

  @override
  String get trips_upcoming => 'القادمة';

  @override
  String get trips_past => 'السابقة';

  @override
  String get trips_empty =>
      'لا توجد رحلات بعد. خطّط لرحلة أو انضم إلى أصدقائك.';

  @override
  String trips_dayCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count يومًا',
      few: '$count أيام',
      two: 'يومان',
      one: 'يوم واحد',
    );
    return '$_temp0';
  }

  @override
  String trips_memberCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count مسافرًا',
      few: '$count مسافرين',
      two: 'مسافران',
      one: 'مسافر واحد',
    );
    return '$_temp0';
  }

  @override
  String trips_planYourTrip(String city) {
    return 'خطّط لرحلتك إلى $city';
  }

  @override
  String get trips_chooseCity => 'اختر مدينة';

  @override
  String get trips_titleLabel => 'اسم الرحلة';

  @override
  String get trips_startDate => 'تاريخ البداية';

  @override
  String get trips_days => 'الأيام';

  @override
  String get trips_yourTastes =>
      'اهتماماتك (يدمج الذكاء الاصطناعي اهتمامات الجميع)';

  @override
  String get trips_pace => 'الإيقاع';

  @override
  String get trips_paceSlow => 'هادئ';

  @override
  String get trips_paceMedium => 'متوسط';

  @override
  String get trips_paceFast => 'سريع';

  @override
  String get trips_premiumNoFeatured =>
      'بريميوم: بدون أماكن مميّزة، تُختار المحطات حسب التقييم والملاءمة فقط';

  @override
  String get trips_generate => 'أنشئ خطتي';

  @override
  String get trips_generating => 'جارٍ إعداد خطتك…';

  @override
  String trips_planFailed(String error) {
    return 'تم إنشاء الرحلة لكن تعذّر إعداد الخطة: $error';
  }

  @override
  String get trips_invite => 'ادعُ أصدقاءك';

  @override
  String get trips_inviteCode => 'رمز الدعوة';

  @override
  String get trips_shareInvite => 'شارك الدعوة';

  @override
  String get trips_accessLabel => 'الأصدقاء المنضمون يمكنهم';

  @override
  String get trips_accessEdit => 'التعديل';

  @override
  String get trips_accessVote => 'التصويت';

  @override
  String get trips_accessView => 'المشاهدة فقط';

  @override
  String trips_shareText(String city, String link, String code) {
    return 'انضم إلى رحلتي إلى $city على إيجيبتوري! افتح $link أو أدخل الرمز $code في التطبيق.';
  }

  @override
  String get trips_enterCode => 'أدخل الرمز المكوّن من 6 أحرف';

  @override
  String get trips_scanQr => 'امسح رمز QR';

  @override
  String get trips_join => 'انضم';

  @override
  String get trips_invalidCode => 'رمز الدعوة هذا غير موجود.';

  @override
  String get trips_alreadyMember => 'أنت بالفعل في هذه الرحلة.';

  @override
  String get trips_youreInvited => 'أنت مدعو';

  @override
  String get trips_openTrip => 'افتح الرحلة';

  @override
  String get trips_pickTastes => 'اختر اهتماماتك';

  @override
  String trips_joinedAs(String access) {
    return 'ستنضم بصلاحية $access';
  }

  @override
  String trips_dayN(int n) {
    return 'اليوم $n';
  }

  @override
  String get trips_live => 'مباشر';

  @override
  String trips_conflicts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'توافق المجموعة · $count تعارضات',
      one: 'توافق المجموعة · تعارض واحد',
    );
    return '$_temp0';
  }

  @override
  String get trips_boost => 'ادعم';

  @override
  String get trips_veto => 'ارفض';

  @override
  String get trips_proposedByAi => 'اقتراح الذكاء الاصطناعي';

  @override
  String trips_proposedBy(String name) {
    return 'اقترحها $name';
  }

  @override
  String trips_voteTally(int boosts, int vetoes) {
    return '$boosts دعم · $vetoes رفض';
  }

  @override
  String get trips_lockPlan => 'اقفل الخطة (المنظّم)';

  @override
  String get trips_lockConfirm =>
      'قفل الخطة؟ لن يتمكن الأعضاء من تعديل المحطات أو التصويت.';

  @override
  String get trips_unlockPlan => 'افتح الخطة';

  @override
  String get trips_locked => 'الخطة مقفلة';

  @override
  String get trips_addStop => 'أضف محطة';

  @override
  String get trips_removeStop => 'احذف المحطة';

  @override
  String trips_walkMin(int min) {
    return '$min دقيقة مشيًا';
  }

  @override
  String get trips_dayPlan => 'خطة اليوم';

  @override
  String get trips_rebuildFromHere => 'أعد البناء من هنا';

  @override
  String get trips_markCompleted => 'اعتبر الرحلة منتهية';

  @override
  String get trips_completedBanner =>
      'انتهت الرحلة! قيّم الأماكن ورفاق الرحلة.';

  @override
  String get trips_rateTrip => 'قيّم الرحلة';

  @override
  String get trips_leave => 'غادر الرحلة';

  @override
  String get trips_leaveConfirm =>
      'مغادرة هذه الرحلة؟ ستحتاج دعوة جديدة للعودة.';

  @override
  String get trips_noStops => 'لا توجد محطات لهذا اليوم بعد.';

  @override
  String get trips_menuRequests => 'طلبات الانضمام';

  @override
  String get trips_menuMeet => 'نقطة الالتقاء';

  @override
  String get trips_menuAlbum => 'ألبوم إيجيبتشرز';

  @override
  String get trips_settings => 'إعدادات الرحلة';

  @override
  String get trips_confirm => 'تأكيد';

  @override
  String get trips_viewOnly => 'يمكنك مشاهدة هذه الخطة';

  @override
  String get trips_planningHint => 'نخطط أيامك… قد يستغرق ذلك حتى 15 ثانية.';

  @override
  String get trips_noPlacesCity => 'لا توجد أماكن في هذه المدينة بعد.';

  @override
  String trips_stepOf(int step, int total) {
    return 'الخطوة $step من $total';
  }

  @override
  String get trips_daysAndGroup => 'الأيام والمجموعة';

  @override
  String get trips_everyonesTastes =>
      'اهتمامات الجميع (يدمجها الذكاء الاصطناعي)';

  @override
  String get trips_invitePlus => '+ دعوة';

  @override
  String get trips_inviteAfter => 'ادعُ أصدقاءك من الخطة بعد أن تصبح جاهزة.';

  @override
  String trips_startsOn(String date) {
    return 'تبدأ $date';
  }

  @override
  String get trips_groupMatch => 'توافق المجموعة';

  @override
  String get trips_groupHappy => 'اهتمامات الجميع مناسبة لخطة اليوم.';

  @override
  String get trips_fixIt => 'أصلحها';

  @override
  String trips_boostedBy(String name) {
    return 'دعمها $name';
  }

  @override
  String trips_votedOf(int count, int total) {
    return 'صوّت $count من $total';
  }

  @override
  String get trips_vote => 'صوّت';

  @override
  String trips_daysInCity(int count, String city) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count أيام في $city',
      one: 'يوم واحد في $city',
    );
    return '$_temp0';
  }

  @override
  String get trips_aiOrdered =>
      'رتّبها الذكاء الاصطناعي حسب المسافة والمواعيد والحر';

  @override
  String trips_taxiMin(int min) {
    return '$min دقيقة بالتاكسي';
  }

  @override
  String get trips_openTimeline => 'جدول اليوم';

  @override
  String get trips_moreActions => 'المزيد';

  @override
  String get trips_completedShort => 'انتهت';

  @override
  String get trips_planTrip => 'خطط لرحلتك';

  @override
  String get trips_copied => 'تم نسخ الرمز';

  @override
  String get trips_copyCode => 'انسخ الرمز';

  @override
  String get trips_joinCodeHint =>
      'اطلب من المنظّم الرمز المكوّن من 6 أحرف، أو امسح رمز QR الخاص به.';

  @override
  String get trips_scanHint => 'وجّه الكاميرا إلى رمز QR الخاص بالمنظّم.';

  @override
  String get trips_inviteHint =>
      'يمسح أصدقاؤك رمز QR أو يكتبون الرمز في الرحلات ← الانضمام برمز.';

  @override
  String get trips_lockTitle => 'قفل الخطة؟';

  @override
  String get trips_lock => 'اقفل';

  @override
  String get trips_completeTitle => 'تعليم الرحلة كمنتهية؟';

  @override
  String get trips_completeConfirm =>
      'يمكن للأعضاء بعدها تقييم الأماكن ورفاق الرحلة. لا يمكن تعديل الخطة بعد ذلك.';

  @override
  String get trips_complete => 'تعليم كمنتهية';

  @override
  String get trips_leaveTitle => 'مغادرة هذه الرحلة؟';

  @override
  String get trips_removeTitle => 'إزالة هذه المحطة؟';

  @override
  String trips_removeConfirm(String place) {
    return 'ستتم إزالة $place من الخطة للجميع.';
  }

  @override
  String get trips_remove => 'إزالة';

  @override
  String get trips_chooseCityFirst => 'اختر مدينة أولاً';

  @override
  String get trips_public => 'خطة عامة';

  @override
  String get trips_publicHint =>
      'يمكن للمسافرين العثور على هذه الخطة وطلب الانضمام.';

  @override
  String get trips_limits => 'من يمكنه طلب الانضمام';

  @override
  String get trips_womenOnly => 'للنساء فقط';

  @override
  String get trips_ageRange => 'الفئة العمرية';

  @override
  String get trips_anyAge => 'أي عمر';

  @override
  String get trips_maxMembers => 'الحد الأقصى للأعضاء';

  @override
  String get trips_noLimit => 'بلا حد';

  @override
  String get trips_saved => 'تم الحفظ';

  @override
  String get join_title => 'انضم إلى رحلة';

  @override
  String get join_forYou => 'لك (ذكاء اصطناعي)';

  @override
  String get join_all => 'كل الخطط العامة';

  @override
  String get join_solo => 'مسافرون منفردون';

  @override
  String join_match(int percent) {
    return 'تطابق $percent%';
  }

  @override
  String get join_request => 'اطلب الانضمام';

  @override
  String get join_requested => 'تم الطلب';

  @override
  String get join_cancelRequest => 'إلغاء الطلب';

  @override
  String get join_openTrip => 'افتح الرحلة';

  @override
  String get join_rejected => 'ليس هذه المرة';

  @override
  String get join_viewPlan => 'عرض الخطة';

  @override
  String get join_noPlans =>
      'لا توجد خطط عامة يمكنك الانضمام إليها هنا بعد. جرّب مدينة أخرى.';

  @override
  String join_ages(int min, int max) {
    return 'الأعمار $min–$max';
  }

  @override
  String join_agesFrom(int min) {
    return 'الأعمار $min+';
  }

  @override
  String join_agesUpTo(int max) {
    return 'حتى $max';
  }

  @override
  String join_spots(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count أماكن متبقية',
      one: 'مكان واحد متبقٍ',
    );
    return '$_temp0';
  }

  @override
  String get join_myTastes => 'اهتماماتك';

  @override
  String get join_pickTastesHint => 'اختر اهتماماتك لترى مدى تطابق كل خطة معك.';

  @override
  String get join_requestSent => 'تم إرسال الطلب إلى المنظّم';

  @override
  String get join_requestsTitle => 'طلبات الانضمام';

  @override
  String get join_noRequests => 'لا توجد طلبات معلّقة.';

  @override
  String get join_accept => 'قبول';

  @override
  String get join_reject => 'رفض';

  @override
  String get join_viewProfile => 'عرض الملف الشخصي';

  @override
  String join_accepted(String name) {
    return 'انضم $name إلى الرحلة';
  }

  @override
  String get join_whoCanRequest => 'من يمكنه الطلب';

  @override
  String get join_everyone => 'الجميع';

  @override
  String get join_privateHint =>
      'هذه الخطة خاصة. اجعلها عامة ليعثر عليها المسافرون ويطلبوا الانضمام.';

  @override
  String get join_preview => 'معاينة الخطة';

  @override
  String join_publicPlansIn(String city) {
    return 'الخطط العامة في $city';
  }

  @override
  String get join_filters => 'المدينة والاهتمامات';

  @override
  String get join_pick => 'اختر';

  @override
  String join_joinedOf(int count, int max) {
    return 'انضم $count من $max';
  }

  @override
  String join_joinedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'انضم $count',
      one: 'انضم واحد',
    );
    return '$_temp0';
  }

  @override
  String join_by(String name) {
    return 'بواسطة $name';
  }

  @override
  String join_bySolo(String name) {
    return 'بواسطة $name (منفرد)';
  }

  @override
  String join_newCount(int count) {
    return '$count جديد';
  }

  @override
  String join_yourPublicPlan(String title) {
    return 'خطتك العامة: $title';
  }

  @override
  String join_yourPrivatePlan(String title) {
    return 'خطتك الخاصة: $title';
  }

  @override
  String join_whoCanRequestLine(String who) {
    return 'من يمكنه الطلب: $who';
  }

  @override
  String get join_edit => 'تعديل';

  @override
  String get join_plansJoined => 'خطط انضم إليها';

  @override
  String get join_tripMateRating => 'تقييم رفيق الرحلة';

  @override
  String get join_citiesExplored => 'مدن استكشفها';

  @override
  String join_plansJoinedN(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count خطط',
      one: 'خطة واحدة',
    );
    return '$_temp0';
  }

  @override
  String get join_fromTripMates => 'من رفاق رحلاته';

  @override
  String get join_female => 'أنثى';

  @override
  String get join_male => 'ذكر';

  @override
  String get join_footnote =>
      'يختار مقدمو الطلبات تفاصيل ملفهم التي يشاركونها. يمكنك حظر أو الإبلاغ عن أي شخص.';

  @override
  String get notif_open => 'افتح';

  @override
  String get meet_share => 'شارك موقعي';

  @override
  String get meet_shareHint => 'يراه أعضاء هذه الرحلة فقط. أوقفه في أي وقت.';

  @override
  String get meet_fairPoint => 'نقطة لقاء عادلة بالذكاء الاصطناعي';

  @override
  String get meet_fairNeedOne => 'لا أحد يشارك موقعه بعد.';

  @override
  String meet_fairSet(String place) {
    return 'تم تحديد نقطة اللقاء: $place';
  }

  @override
  String get meet_point => 'نقطة اللقاء';

  @override
  String get meet_noPoint =>
      'لا توجد نقطة لقاء بعد. اضغط مطولاً على الخريطة أو استخدم النقطة العادلة.';

  @override
  String get meet_pinned => 'نقطة محددة';

  @override
  String get meet_notSharing => 'لا يشارك';

  @override
  String meet_away(String km, int min) {
    return '$km كم · $min دقيقة مشياً';
  }

  @override
  String get meet_you => 'أنت';

  @override
  String get meet_simulated => 'محاكاة';

  @override
  String get meet_permissionDenied =>
      'إذن الموقع متوقف. فعّله من الإعدادات للمشاركة.';

  @override
  String get meet_sharingOn => 'مشاركة الموقع: مفعّلة';

  @override
  String get meet_sharingOff => 'مشاركة الموقع: متوقفة';

  @override
  String get meet_meetHere => 'نلتقي هنا';

  @override
  String meet_meetAt(String place) {
    return 'نلتقي عند $place';
  }

  @override
  String get meet_pickPoint => 'اختر نقطة لقاء';

  @override
  String meet_distanceMin(String distance, int min) {
    return '$distance · $min دقيقة';
  }

  @override
  String meet_nearbyTitle(String place, String distance) {
    return '$place على بعد $distance';
  }

  @override
  String get meet_nearbyAdd => 'أضفه إلى خطة اليوم؟';

  @override
  String get meet_add => 'أضف';

  @override
  String meet_added(String place, int day) {
    return 'تمت إضافة $place إلى اليوم $day';
  }

  @override
  String album_titleCity(String city) {
    return 'صور $city';
  }

  @override
  String album_photoCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count صور',
      one: 'صورة واحدة',
    );
    return '$_temp0';
  }

  @override
  String album_tagged(String place) {
    return 'المكان: $place · يمكنك تغييره في أي وقت';
  }

  @override
  String get album_untagged => 'يمكنك تغييرها في أي وقت';

  @override
  String album_visGroupNames(String names) {
    return '$names وأنت في هذه الرحلة';
  }

  @override
  String album_visEveryonePlace(String place) {
    return 'تظهر في صفحة $place. يمكن الإبلاغ عنها.';
  }

  @override
  String get album_you => 'أنت';

  @override
  String get album_whoCanSeeShort => 'من يراها؟';

  @override
  String get album_deleteTitle => 'حذف هذه الصورة؟';

  @override
  String get album_title => 'صور مصرية';

  @override
  String get album_all => 'الكل';

  @override
  String get album_group => 'المجموعة';

  @override
  String get album_onlyMe => 'أنا فقط';

  @override
  String get album_add => 'أضف صوراً';

  @override
  String get album_empty => 'لا توجد صور بعد. أضف أول صورة!';

  @override
  String get album_gallery => 'المعرض';

  @override
  String get album_camera => 'الكاميرا';

  @override
  String album_uploading(int done, int total) {
    return 'جارٍ الرفع $done/$total…';
  }

  @override
  String album_uploaded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تمت إضافة $count صور',
      one: 'تمت إضافة صورة',
    );
    return '$_temp0';
  }

  @override
  String get album_whoCanSee => 'من يمكنه رؤية هذه الصورة؟';

  @override
  String get album_visOnlyMeHint => 'خاصة بحسابك';

  @override
  String get album_visGroup => 'مجموعتي';

  @override
  String get album_visGroupHint => 'كل أعضاء هذه الرحلة.';

  @override
  String get album_visEveryone => 'الجميع';

  @override
  String get album_visEveryoneHint => 'كل المسافرين، وفي صفحة المكان أيضاً.';

  @override
  String get album_tagPlace => 'المكان (اختياري)';

  @override
  String get album_noPlace => 'بدون مكان';

  @override
  String get album_delete => 'حذف الصورة';

  @override
  String get album_deleteConfirm => 'ستُحذف لكل من في الرحلة.';

  @override
  String get album_report => 'الإبلاغ عن الصورة';

  @override
  String get album_reportReason => 'لماذا تبلّغ عن هذه الصورة؟';

  @override
  String get album_reasonInappropriate => 'غير لائقة';

  @override
  String get album_reasonPrivacy => 'تظهرني دون موافقتي';

  @override
  String get album_reasonSpam => 'مزعجة أو غير ذات صلة';

  @override
  String get album_reported => 'شكراً، سنراجعها.';

  @override
  String get album_hidden => 'مخفية بعد البلاغات';

  @override
  String album_by(String name) {
    return 'بواسطة $name';
  }

  @override
  String loc_simulated(String place) {
    return 'محاكاة · $place';
  }

  @override
  String get loc_gps => 'GPS';

  @override
  String get loc_title => 'موقع العرض التجريبي';

  @override
  String get loc_useSimulated => 'موقع محاكى';

  @override
  String get loc_realGps => 'GPS حقيقي';

  @override
  String get loc_walkToMeet => 'امشِ إلى نقطة اللقاء';

  @override
  String get loc_luxor => 'الأقصر';

  @override
  String get loc_cairo => 'القاهرة';

  @override
  String get explore_title => 'إلى أين في مصر بعد ذلك؟';

  @override
  String get explore_tapCity => 'اضغط على مدينة لتكبير الخريطة';

  @override
  String get explore_featuredPosters => 'ملصقات مميّزة';

  @override
  String explore_explored(int count, int total) {
    return 'تم استكشاف $count من $total';
  }

  @override
  String get explore_tapToZoom => 'اضغط للتكبير';

  @override
  String get explore_zoomOut => 'تصغير';

  @override
  String get explore_dragToBrowse => 'اسحب للتصفح';

  @override
  String get explore_legendExplored => 'تم استكشافها';

  @override
  String get explore_legendAvailable => 'متاحة';

  @override
  String get explore_legendComingSoon => 'قريبًا';

  @override
  String get explore_seaMediterranean => 'البحر المتوسط';

  @override
  String get explore_seaRed => 'البحر الأحمر';

  @override
  String get explore_mapSemantics =>
      'خريطة مصورة لمحافظات مصر الـ27. اضغط على محافظة أو مدينة للتكبير.';

  @override
  String explore_comingSoonTitle(String city) {
    return '$city قريبًا';
  }

  @override
  String get explore_comingSoonBody =>
      'ما زلنا نجمع أماكنها وحكاياتها. عاود الزيارة قريبًا.';

  @override
  String get explore_comingSoonOk => 'حسنًا';

  @override
  String explore_hubPlaceCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count أماكن',
      one: 'مكان واحد',
    );
    return '$_temp0';
  }

  @override
  String explore_hubPlacesIn(String city) {
    return 'أماكن في $city';
  }

  @override
  String explore_hubStartTrip(String city) {
    return 'ابدأ رحلة $city مع أصدقائك';
  }

  @override
  String get explore_hubPlanTrip => 'خطّط رحلة';

  @override
  String get explore_hubSnap => 'صوّر';

  @override
  String get explore_hubToday => 'استكشف اليوم';

  @override
  String explore_hubEmpty(String city) {
    return 'لا توجد أماكن هنا بعد. $city قريبًا.';
  }

  @override
  String get explore_hubHiddenGem => 'جوهرة خفية';

  @override
  String get explore_hubOpenNow => 'مفتوح الآن';

  @override
  String get explore_hubClosedNow => 'مغلق الآن';

  @override
  String get explore_hubClosedToday => 'مغلق اليوم';

  @override
  String explore_hubVisit(int minutes) {
    return '~$minutes دقيقة';
  }

  @override
  String explore_hubMeta(String type, int minutes) {
    return '$type · ~$minutes دقيقة';
  }

  @override
  String get explore_hubNoMatch => 'لا توجد أماكن تطابق هذه الفلاتر.';

  @override
  String get explore_todayTitle => 'استكشف اليوم';

  @override
  String explore_todayHeader(String city) {
    return 'اليوم في $city';
  }

  @override
  String explore_todayTotals(String time, String distance) {
    return '$time · $distance على الطريق';
  }

  @override
  String explore_todayHours(String hours) {
    return '$hours س';
  }

  @override
  String explore_todayHoursMin(String hours, String minutes) {
    return '$hours س $minutes د';
  }

  @override
  String explore_todayMinutes(String minutes) {
    return '$minutes د';
  }

  @override
  String get explore_todayOpenMap => 'اختر مكاناً على الخريطة';

  @override
  String get explore_todayFrom => 'نبدأ من';

  @override
  String explore_todayCentre(String city) {
    return 'نبدأ من وسط $city';
  }

  @override
  String get explore_todayPickCity => 'أين أنت اليوم؟';

  @override
  String get explore_todayPickCityHint =>
      'أنت بعيد عن مدننا، أو لا نعرف مكانك. اختر مدينة ونبدأ من وسطها.';

  @override
  String get explore_todayLocationUnavailable =>
      'لا نعرف مكانك. اختر مدينة لنبدأ من وسطها.';

  @override
  String get explore_todayLength => 'كم من الوقت؟';

  @override
  String get explore_todayHalfDay => 'نصف يوم · 4 س';

  @override
  String get explore_todayFullDay => 'يوم كامل · 8 س';

  @override
  String get explore_todayStartAt => 'نبدأ الساعة';

  @override
  String get explore_todayEarlier => 'قبل 30 دقيقة';

  @override
  String get explore_todayLater => 'بعد 30 دقيقة';

  @override
  String get explore_todayMood => 'المزاج · اختر حتى 2';

  @override
  String get explore_todayMoodRelaxed => 'هادئ ومريح';

  @override
  String get explore_todayMoodFoodie => 'محب للأكل';

  @override
  String get explore_todayMoodHistory => 'التاريخ';

  @override
  String get explore_todayMoodPhotos => 'الصور';

  @override
  String get explore_todayMoodGems => 'أماكن مخفية';

  @override
  String get explore_todayPlan => 'خطط يومي';

  @override
  String get explore_todayReplan => 'أعد التخطيط';

  @override
  String get explore_todayPlanning => 'نخطط يومك…';

  @override
  String explore_todayLegWalk(String minutes, String distance) {
    return '$minutes د مشياً · $distance';
  }

  @override
  String explore_todayLegTaxi(String minutes, String distance) {
    return '$minutes د بالتاكسي · $distance';
  }

  @override
  String explore_todayLegFirstWalk(String minutes, String distance) {
    return '$minutes د مشياً من مكانك · $distance';
  }

  @override
  String explore_todayLegFirstTaxi(String minutes, String distance) {
    return '$minutes د بالتاكسي من مكانك · $distance';
  }

  @override
  String get explore_todayNoCandidates =>
      'لم نجد أماكن مفتوحة لذلك. جرّب مدينة أخرى أو مزاجاً آخر أو وقت بدء مختلفاً.';

  @override
  String get explore_todayAiFailed =>
      'الذكاء الاصطناعي يرتاح، لذا رُتّبت هذه الخطة بالكود فقط وبلا أسباب.';

  @override
  String get explore_todayError => 'لم نتمكن من تخطيط يومك. حاول مرة أخرى.';

  @override
  String get explore_themeIslamic => 'إسلامي';

  @override
  String get explore_themeCoptic => 'قبطي';

  @override
  String get explore_themePharaonic => 'فرعوني';

  @override
  String get explore_themeNile => 'النيل';

  @override
  String get explore_themeHiddenGems => 'جواهر خفية';

  @override
  String get explore_themeFood => 'طعام';

  @override
  String get explore_typeMonument => 'معلم';

  @override
  String get explore_typeMuseum => 'متحف';

  @override
  String get explore_typeMosque => 'مسجد';

  @override
  String get explore_typeChurch => 'كنيسة';

  @override
  String get explore_typeTemple => 'معبد';

  @override
  String get explore_typeMarket => 'سوق';

  @override
  String get explore_typeNature => 'طبيعة';

  @override
  String get explore_typeViewpoint => 'إطلالة';

  @override
  String get explore_typeRestaurant => 'مطعم';

  @override
  String get explore_typeCafe => 'مقهى';

  @override
  String get explore_typeOther => 'مكان';

  @override
  String get explore_passportGold => 'الذهبي = تمت زيارته';

  @override
  String explore_passportVisited(String date) {
    return 'زرتها $date';
  }

  @override
  String get explore_passportStampLine => 'يُختم الجواز باهتزازة خفيفة.';

  @override
  String get snap_title => 'صوّر واستمع';

  @override
  String snap_gpsPill(String place, String distance) {
    return 'GPS · $place · $distance';
  }

  @override
  String snap_gpsPillSimulated(String place, String distance) {
    return 'GPS · $place · $distance (محاكاة)';
  }

  @override
  String snap_meters(int meters) {
    return '$meters م';
  }

  @override
  String snap_km(String km) {
    return '$km كم';
  }

  @override
  String get snap_close => 'إغلاق';

  @override
  String get snap_takePhoto => 'التقط صورة';

  @override
  String get snap_chooseGallery => 'اختر من المعرض';

  @override
  String get snap_captureHint => 'التقط أو اختر صورة لما أمامك.';

  @override
  String get snap_howTitle => 'كيف يعمل';

  @override
  String get snap_step1 => 'صوّر ما أمامك';

  @override
  String get snap_step2 => 'نطابقه مع ملاحظاتنا';

  @override
  String get snap_step3 => 'استمع بالعربية أو الإنجليزية';

  @override
  String get matching_tasteKicker => 'مطابقتك الشخصية';

  @override
  String get matching_tasteTitle => 'ماذا تحب؟';

  @override
  String matching_tasteSubtitle(String city) {
    return 'اختر ٣ أو أكثر، وسنرتب الخطط العامة في $city حسب ما يناسبك.';
  }

  @override
  String matching_tasteCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'اخترت $count',
      one: 'اخترت واحدًا',
      zero: 'لم تختر شيئًا بعد',
    );
    return '$_temp0';
  }

  @override
  String matching_tastePickMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'اختر $count أخرى',
      one: 'اختر واحدًا آخر',
    );
    return '$_temp0';
  }

  @override
  String get matching_tasteShow => 'اعرض ما يناسبني';

  @override
  String get matching_tasteNotNow => 'ليس الآن';

  @override
  String get matching_ranking => 'نبحث عن أنسب الخطط لك…';

  @override
  String get snap_identifying => 'نتعرّف على صورتك…';

  @override
  String get snap_isThis => 'هل هذا...؟';

  @override
  String get snap_aiPill => 'ذكاء اصطناعي · من ملاحظات منتقاة';

  @override
  String snap_matchChip(String name, int percent) {
    return '$name؟ $percent٪';
  }

  @override
  String get snap_hintField => 'أضف تلميحاً: أعمدة حتحور';

  @override
  String get snap_mic => 'قل تلميحاً';

  @override
  String get snap_micUnavailable => 'الميكروفون غير متاح.';

  @override
  String get snap_identifyLimit =>
      'وصلت إلى حد الذكاء الاصطناعي اليوم. اختر ما تراه.';

  @override
  String get snap_identifyFailed =>
      'لم نتمكن من التعرف على الصورة. اختر ما تراه.';

  @override
  String get snap_noneNotMonument =>
      'لا يبدو هذا أثراً. وجّه الكاميرا إلى ما تريد أن تسمع عنه، أو اختره بالأسفل.';

  @override
  String get snap_noneUnclear =>
      'الصورة مظلمة أو غير واضحة. جرّب صورة أخرى، أو اختر بالأسفل.';

  @override
  String get snap_noneOther =>
      'ليست لدينا ملاحظات عمّا تظهره الصورة. إن كان أحد هذه فاضغط عليه، أو أضف تلميحاً.';

  @override
  String get snap_noneGeneric =>
      'لم نتمكن من معرفة ما هذا. اضغط على أحد هذه، أو أضف تلميحاً للمساعدة.';

  @override
  String get snap_unsure =>
      'لسنا متأكدين. هل هو أحد هذه؟ اضغط عليه، أو أضف تلميحاً.';

  @override
  String get snap_tryAnother => 'جرّب صورة أخرى';

  @override
  String get snap_play => 'تشغيل';

  @override
  String get snap_stop => 'إيقاف';

  @override
  String get snap_short => '30 ث';

  @override
  String get snap_deep => 'تعمّق أكثر';

  @override
  String get snap_langEn => 'EN';

  @override
  String get snap_langAr => 'عربي';

  @override
  String get snap_wrongMatch => 'تطابق خاطئ؟ أخبرنا ما هو';

  @override
  String get snap_noVoiceEn =>
      'لا يوجد صوت إنجليزي على هذا الجهاز، فإليك النص.';

  @override
  String get snap_noVoiceAr => 'لا يوجد صوت عربي على هذا الجهاز، فإليك النص.';

  @override
  String get snap_fallbackLimit =>
      'وصلت إلى حد الذكاء الاصطناعي اليوم، لذا نقرأ من الملاحظات المنتقاة.';

  @override
  String get snap_fallbackFailed =>
      'الذكاء الاصطناعي غير متاح الآن، لذا نقرأ من الملاحظات المنتقاة.';

  @override
  String get snap_noFacts => 'لا توجد ملاحظات منتقاة لهذا بعد.';

  @override
  String get snap_nothingHere => 'لا شيء للتعرف عليه هنا بعد';

  @override
  String get snap_needsLocation => 'لا نعرف مكانك بعد.';

  @override
  String get snap_openMap => 'افتح الخريطة';

  @override
  String get snap_wrongTitle => 'ما هو؟';

  @override
  String get snap_wrongNote => 'أخبرنا المزيد (اختياري)';

  @override
  String get snap_wrongSend => 'إرسال';

  @override
  String get snap_wrongThanks => 'شكراً! سنراجعه.';

  @override
  String get snap_wrongFailed => 'تعذّر الإرسال. حاول مرة أخرى.';

  @override
  String get snap_locTitle => 'اختر مكانك';

  @override
  String get snap_locSearch => 'ابحث عن الأماكن';

  @override
  String snap_locFound(String place, String distance) {
    return '$place · $distance';
  }

  @override
  String snap_locThings(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count أشياء للتعرف عليها هنا',
      one: 'شيء واحد للتعرف عليه هنا',
    );
    return '$_temp0';
  }

  @override
  String get snap_locNothing => 'لا شيء للتعرف عليه هنا';

  @override
  String snap_locNearest(String place, String distance) {
    return 'الأقرب: $place، $distance';
  }

  @override
  String get snap_locUseSpot => 'استخدم هذا المكان';

  @override
  String get snap_locUseReal => 'استخدم موقعي الحقيقي';

  @override
  String snap_locWalkTo(String place) {
    return 'امشِ إلى $place';
  }

  @override
  String get snap_locYou => 'أنت';

  @override
  String get snap_locFinding => 'جارٍ تحديد موقعك…';

  @override
  String get snap_locFindingHint =>
      'في الأثناء، ابحث عن مكان بالأعلى أو اضغط على الخريطة.';

  @override
  String get snap_locAttribution => '© مساهمو OpenStreetMap';

  @override
  String get snap_warmTitle => 'تجهيز ذاكرة السرد';

  @override
  String get snap_warmIntro =>
      'اختر مكاناً لإنشاء سرده بالإنجليزية والعربية (30 ث وتعمّق أكثر) وحفظه. كل سرد جديد يُحسب من حد الذكاء الاصطناعي اليوم.';

  @override
  String snap_warmThings(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count عناصر',
      one: 'عنصر واحد',
    );
    return '$_temp0';
  }

  @override
  String snap_warmProgress(int done, int total) {
    return '$done من $total…';
  }

  @override
  String snap_warmResult(int ok, int total) {
    return '$ok من $total جاهز';
  }

  @override
  String get ui_show => 'إظهار';

  @override
  String get ui_hide => 'إخفاء';

  @override
  String get ui_ai => 'ذكاء اصطناعي';

  @override
  String ui_percent(int percent) {
    return '$percent٪';
  }

  @override
  String ui_matchPill(int percent) {
    return 'تطابق $percent٪';
  }

  @override
  String ui_localCity(String city) {
    return 'محلي · $city';
  }

  @override
  String ui_ratingOutOf(String rating) {
    return '$rating من 5';
  }

  @override
  String ui_owner(String name) {
    return 'المسؤول: $name';
  }

  @override
  String get ui_routeParams => 'معاملات المسار';

  @override
  String get ui_goTo => 'انتقل إلى';

  @override
  String get ui_gallery_title => 'معرض المكوّنات';

  @override
  String get ui_gallery_colors => 'الألوان';

  @override
  String get ui_gallery_type => 'الخطوط';

  @override
  String get ui_gallery_buttons => 'الأزرار';

  @override
  String get ui_gallery_chips => 'الشارات والوسوم';

  @override
  String get ui_gallery_avatars => 'الصور الرمزية والتقييم';

  @override
  String get ui_gallery_inputs => 'حقول الإدخال';

  @override
  String get ui_gallery_options => 'بطاقات الخيارات';

  @override
  String get ui_gallery_cards => 'البطاقات والتنبيهات';

  @override
  String get ui_gallery_tabs => 'التبويبات والمفاتيح';

  @override
  String get ui_gallery_posters => 'الملصقات';

  @override
  String get ui_gallery_overlays => 'النوافذ والصفحات السفلية والإشعارات';

  @override
  String get ui_gallery_controls => 'عناصر التحكم';

  @override
  String get ui_gallery_states => 'الحالات';

  @override
  String get ui_gallery_headline => 'إلى أين في مصر بعد ذلك؟';

  @override
  String get ui_gallery_subtitle => 'حساب واحد لكل مدينة.';

  @override
  String get ui_gallery_body =>
      'خطّط لرحلاتك مع أصدقائك، وتعرّف على مسافرين آخرين، واستمع إلى تاريخ مصر في المكان الذي حدث فيه.';

  @override
  String get ui_gallery_primary => 'أنشئ خطتي';

  @override
  String get ui_gallery_disabled => 'معطّل';

  @override
  String get ui_gallery_lockPlan => 'تثبيت الخطة (المنظّم)';

  @override
  String get ui_gallery_requestJoin => 'اطلب الانضمام';

  @override
  String get ui_gallery_viewPlan => 'عرض الخطة';

  @override
  String get ui_gallery_accept => 'قبول';

  @override
  String get ui_gallery_reject => 'رفض';

  @override
  String get ui_gallery_boost => 'تعزيز';

  @override
  String get ui_gallery_veto => 'اعتراض';

  @override
  String get ui_gallery_edit => 'تعديل';

  @override
  String get ui_gallery_taste1 => 'التاريخ القديم';

  @override
  String get ui_gallery_taste2 => 'أكل الشارع';

  @override
  String get ui_gallery_taste3 => 'كنوز خفية';

  @override
  String get ui_gallery_all => 'الكل';

  @override
  String get ui_gallery_french => 'الفرنسيون';

  @override
  String get ui_gallery_german => 'الألمان';

  @override
  String get ui_gallery_posterBadge => 'دليل معمّق';

  @override
  String get ui_gallery_stepOf => 'الخطوة 1 من 2';

  @override
  String get ui_gallery_live => 'مباشر';

  @override
  String get ui_gallery_luxor => 'الأقصر';

  @override
  String get ui_gallery_cairo => 'القاهرة';

  @override
  String get ui_gallery_aswan => 'أسوان';

  @override
  String get ui_gallery_luxorOther => 'Luxor';

  @override
  String get ui_gallery_cairoOther => 'Cairo';

  @override
  String get ui_gallery_aswanOther => 'Aswan';

  @override
  String get ui_gallery_karnak => 'معبد الكرنك';

  @override
  String get ui_gallery_tileSubtitle => 'اليوم 1 · 3 ساعات';

  @override
  String get ui_gallery_nameRana => 'رنا';

  @override
  String get ui_gallery_nameSalma => 'سلمى';

  @override
  String get ui_gallery_nameOmar => 'عمر';

  @override
  String get ui_gallery_emailHint => 'name@email.com';

  @override
  String get ui_gallery_passwordHint => '8 أحرف على الأقل';

  @override
  String get ui_gallery_errorText => 'أدخل بريدًا إلكترونيًا صالحًا';

  @override
  String get ui_gallery_roleTraveler => 'مسافر';

  @override
  String get ui_gallery_roleTravelerSub =>
      'خطّط لرحلاتك وانضم إلى المجموعات واستمع إلى قصص مصر.';

  @override
  String get ui_gallery_roleOwner => 'صاحب مطعم';

  @override
  String get ui_gallery_roleOwnerSub => 'اطلب أن يظهر مطعمك في خطط المسافرين.';

  @override
  String get ui_gallery_visOnlyMe => 'أنا فقط';

  @override
  String get ui_gallery_visOnlyMeSub => 'خاص بحسابك';

  @override
  String get ui_gallery_visGroup => 'مجموعتي';

  @override
  String get ui_gallery_visGroupSub => 'سلمى وعمر وأنت في هذه الرحلة';

  @override
  String get ui_gallery_aiReason =>
      'اخترتما معًا أكل الشارع والتاريخ الفاطمي والإيقاع الهادئ.';

  @override
  String get ui_gallery_summaryTitle => 'ماذا يقول المسافرون الفرنسيون';

  @override
  String get ui_gallery_summaryCaption => 'ذكاء اصطناعي · 38 مراجعة';

  @override
  String get ui_gallery_summaryText =>
      'اذهب في السابعة صباحًا قبل الحافلات السياحية. قاعة الأعمدة هي الأجمل. لا تنسَ القبعة.';

  @override
  String get ui_gallery_bannerText =>
      'من يمكنه الطلب: الجميع · من 20 إلى 40 سنة';

  @override
  String get ui_gallery_statPlans => 'خطط انضم إليها';

  @override
  String get ui_gallery_statRating => 'تقييم رفاق الرحلة';

  @override
  String get ui_gallery_statCities => 'مدن تم استكشافها';

  @override
  String get ui_gallery_tabReviews => 'المراجعات';

  @override
  String get ui_gallery_tabTips => 'نصائح المحليين (12)';

  @override
  String get ui_gallery_tabAbout => 'نبذة';

  @override
  String get ui_gallery_thirty => '30 ثانية';

  @override
  String get ui_gallery_deeper => 'تعمّق أكثر';

  @override
  String get ui_gallery_boostedBy => 'عزّزه عمر';

  @override
  String get ui_gallery_womenOnly => 'للنساء فقط';

  @override
  String get ui_gallery_showDialog => 'عرض نافذة';

  @override
  String get ui_gallery_showSheet => 'عرض صفحة سفلية';

  @override
  String get ui_gallery_showSnack => 'عرض إشعار';

  @override
  String get ui_gallery_dialogTitle => 'حذف هذه الخطة؟';

  @override
  String get ui_gallery_dialogBody => 'لا يمكن التراجع عن هذا.';

  @override
  String get ui_gallery_snack => 'تم حفظ الخطة';

  @override
  String get ui_gallery_sheetTitle => 'من يمكنه رؤية هذه الصورة؟';

  @override
  String get ui_gallery_switchLabel =>
      'بريميوم: بدون أماكن مميّزة، تُختار المحطات حسب التقييم والملاءمة فقط';

  @override
  String ui_daysCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count يوم',
      many: '$count يومًا',
      few: '$count أيام',
      two: 'يومان',
      one: 'يوم واحد',
      zero: '0 يوم',
    );
    return '$_temp0';
  }

  @override
  String ui_dayN(int n) {
    return 'اليوم $n';
  }

  @override
  String get ui_increase => 'أيام أكثر';

  @override
  String get ui_decrease => 'أيام أقل';

  @override
  String get ui_voiceInput => 'إدخال صوتي';

  @override
  String get ui_gallery_more => 'عناصر المخطط والمدينة';

  @override
  String get ui_gallery_shortcutPlan => 'خطط رحلة';

  @override
  String get ui_gallery_shortcutSnap => 'صوّر';

  @override
  String get ui_gallery_shortcutFood => 'أكل محلي';

  @override
  String get ui_gallery_askHint => 'اسأل عن هذا المكان';

  @override
  String get ui_gallery_karnakAr => 'معبد الكرنك';

  @override
  String get ui_gallery_narrationAr =>
      'كان معبد الكرنك أكبر مجمع ديني في مصر القديمة، وبُني على مدى أكثر من ألفي عام.';

  @override
  String get ui_welcome_title => 'لكل حجر\nحكاية.';

  @override
  String get ui_welcome_subtitle =>
      'خطّط رحلاتك مع أصدقائك، وتعرّف على مسافرين آخرين، واستمع إلى تاريخ مصر في مكان حدوثه.';

  @override
  String get ui_welcome_createAccount => 'إنشاء حساب';

  @override
  String get ui_welcome_tagline => 'حكاية · تاريخ · أرض';

  @override
  String get ui_auth_signInHeadline => 'أهلًا بعودتك.';

  @override
  String get ui_auth_signInSubtitle => 'سجّل الدخول لتكمل رحلاتك.';

  @override
  String get ui_auth_signUpHeadline => 'ابدأ حكايتك.';

  @override
  String get ui_auth_signUpSubtitle => 'حساب واحد لكل مدينة.';

  @override
  String get ui_auth_emailHint => 'name@email.com';

  @override
  String get ui_auth_passwordHintSignIn => 'كلمة المرور';

  @override
  String get ui_auth_passwordHintSignUp => '٨ أحرف على الأقل';

  @override
  String get ui_auth_confirmPassword => 'تأكيد كلمة المرور';

  @override
  String get ui_auth_confirmHint => 'أعد كتابة كلمة المرور';

  @override
  String get ui_auth_passwordMismatch => 'كلمتا المرور غير متطابقتين';

  @override
  String get ui_auth_newHere => 'جديد في إيجبتوري؟';

  @override
  String get ui_auth_createAccount => 'إنشاء حساب';

  @override
  String get ui_auth_alreadyExploring => 'تستكشف بالفعل؟';

  @override
  String get ui_auth_onboardingKicker => 'خطوة أخيرة';

  @override
  String get ui_auth_onboardingHeadline => 'أعدّ ملفك\nالشخصي.';

  @override
  String get ui_auth_nameHint => 'بماذا نناديك؟';

  @override
  String get ui_auth_iAm => 'أنا';

  @override
  String get ui_auth_roleTravelerTitle => 'مسافر';

  @override
  String get ui_auth_roleTravelerBody =>
      'خطّط رحلات، وانضم إلى مجموعات، واستمع إلى حكايات مصر.';

  @override
  String get ui_auth_roleOwnerTitle => 'صاحب مطعم';

  @override
  String get ui_auth_roleOwnerBody => 'اطلب أن يظهر مطعمك في خطط المسافرين.';

  @override
  String get place_about => 'نبذة';

  @override
  String get place_inside => 'داخل هذا المكان';

  @override
  String get place_snapListen => 'صوّر واستمع';

  @override
  String get place_addToPlan => 'أضف إلى الخطة';

  @override
  String get place_reviews => 'التقييمات';

  @override
  String get place_notFound => 'تعذّر العثور على هذا المكان.';

  @override
  String place_ratingLabel(String rating) {
    return 'التقييم $rating من 5';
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
      'سجّل وصولك هنا أو أكمل رحلة تشمل هذا المكان قبل كتابة تقييم.';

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
  String get reviews_stopComment => 'تعليق (اختياري)';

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
