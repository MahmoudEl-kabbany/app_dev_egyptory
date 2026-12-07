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
  String get snap_thingsHere => 'أشياء يمكنك تصويرها هنا';

  @override
  String get snap_thingsHereHint => 'أو اضغط على أحدها للاستماع دون صورة.';

  @override
  String get snap_howTitle => 'كيف يعمل';

  @override
  String get snap_step1 => 'صوّر ما أمامك';

  @override
  String get snap_step2 => 'نطابقه مع ملاحظاتنا';

  @override
  String get snap_step3 => 'استمع بالعربية أو الإنجليزية';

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
}
