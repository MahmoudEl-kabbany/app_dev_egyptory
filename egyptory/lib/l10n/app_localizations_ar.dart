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
  String get settings_title => 'الإعدادات';

  @override
  String get settings_language => 'اللغة';

  @override
  String get settings_arabic => 'العربية';

  @override
  String get settings_english => 'English';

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
  String get join_forYou => 'لك';

  @override
  String get join_all => 'كل الخطط';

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
  String get album_visOnlyMeHint => 'أنت فقط.';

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
  String get album_deleteConfirm => 'حذف هذه الصورة للجميع؟';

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
  String get snap_title => 'صوّر واستمع';
}
