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
