// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get commonAppName => 'URCLINIC';

  @override
  String get commonTabHome => 'الرئيسية';

  @override
  String get commonTabAppointments => 'مواعيد';

  @override
  String get commonTabProfile => 'الملف الشخصي';

  @override
  String get commonBack => 'رجوع';

  @override
  String get commonShowPassword => 'إظهار كلمة المرور';

  @override
  String get commonPickDate => 'اختر التاريخ';

  @override
  String get commonMale => 'ذكر';

  @override
  String get commonFemale => 'أنثى';

  @override
  String get commonFirstName => 'الاسم الأول';

  @override
  String get commonSecondName => 'الاسم الثاني';

  @override
  String get commonLastName => 'اسم العائلة';

  @override
  String get commonEmail => 'الإيميل';

  @override
  String get commonPhone => 'رقم الهاتف';

  @override
  String get commonBirthDate => 'تاريخ الميلاد';

  @override
  String get commonGender => 'الجنس';

  @override
  String get commonPassword => 'كلمة المرور';

  @override
  String get authTagline => 'عيادتك بين يديك';

  @override
  String get authEmail => 'بريد إلكتروني';

  @override
  String get authCivilId => 'الرقم المدني';

  @override
  String get authMiddleName => 'الاسم الأوسط';

  @override
  String get authEmailRequired => 'يرجى إدخال البريد الإلكتروني';

  @override
  String get authEmailInvalid => 'يرجى إدخال بريد إلكتروني صحيح';

  @override
  String get authPasswordRequired => 'يرجى إدخال كلمة المرور';

  @override
  String get authFieldRequired => 'هذا الحقل مطلوب';

  @override
  String get authPhoneMobile => 'رقم الجوال ٨ أرقام ويبدأ بـ ٥ أو ٦ أو ٩ أو ٤١';

  @override
  String get profileOneContact =>
      'غيّر البريد أو الهاتف في كل مرة، وليس الاثنين معاً';

  @override
  String get authPhoneInvalid => 'يرجى إدخال رقم هاتف صحيح';

  @override
  String authPhoneLength(String digits) {
    return 'رقم الهاتف لازم يكون $digits أرقام';
  }

  @override
  String get authPasswordTooShort => 'كلمة المرور يجب ألا تقل عن ٨ أحرف';

  @override
  String get authTermsRequired => 'يجب الموافقة على الشروط والأحكام';

  @override
  String get commonRequiredFields => 'يرجى إكمال جميع الحقول المطلوبة';

  @override
  String get authLogin => 'تسجيل الدخول';

  @override
  String get authLoggingIn => 'جارٍ تسجيل الدخول…';

  @override
  String get authCreateAccount => 'إنشاء حساب';

  @override
  String get authCreatingAccount => 'جارٍ إنشاء الحساب…';

  @override
  String get authForgotPassword => 'هل نسيت كلمة السر؟';

  @override
  String get authNotMember => 'ليس عضواً؟';

  @override
  String get authHaveAccount => 'لديك حساب؟';

  @override
  String get authRestoreTitle => 'استعادة الحساب';

  @override
  String get authRestoreBody => 'هذا الحساب بانتظار الحذف. هل تريد استعادته؟';

  @override
  String authRestoreBodyDays(String days) {
    return 'هذا الحساب بانتظار الحذف، وباقي $days يوم. هل تريد استعادته؟';
  }

  @override
  String get authLater => 'لاحقًا';

  @override
  String get authAppleLogin => 'الدخول عبر Apple';

  @override
  String get authGoogleLogin => 'الدخول عبر Google';

  @override
  String get authAgreePrefix => 'أنا أوافق على ';

  @override
  String get commonTerms => 'الشروط والأحكام';

  @override
  String get authAnd => ' و ';

  @override
  String get commonPrivacy => 'سياسة الخصوصية';

  @override
  String get authOtpTitle => 'رمز التحقق';

  @override
  String get authOtpHeading => 'أدخل رمز التحقق';

  @override
  String get authResendCode => 'إعادة الإرسال';

  @override
  String get authVerify => 'تحقق';

  @override
  String get authVerifying => 'جارٍ التحقق…';

  @override
  String get authSend => 'إرسال';

  @override
  String authResetCodeSent(String email) {
    return 'إذا كان البريد $email مسجّلاً سيصلك رمز من ٦ أرقام';
  }

  @override
  String get authNewPassword => 'كلمة المرور الجديدة';

  @override
  String get authConfirmPassword => 'تأكيد كلمة المرور';

  @override
  String get authPasswordMismatch => 'كلمتا المرور غير متطابقتين';

  @override
  String get authSavePassword => 'حفظ كلمة المرور';

  @override
  String get authPasswordChanged => 'تم تغيير كلمة المرور، سجّل دخولك';

  @override
  String get authForgotTitle => 'نسيت كلمة المرور';

  @override
  String get authEnableNotifTitle => 'فعّل الإشعارات';

  @override
  String get authEnableNotifBody => 'لتصلك مواعيدك والتذكيرات والعروض.';

  @override
  String get authEnableNotif => 'تفعيل الإشعارات';

  @override
  String get authRetry => 'أعد المحاولة';

  @override
  String get authSessionLoading => 'جارٍ التحقق من جلستك…';

  @override
  String get authSessionUnavailable =>
      'تعذر التحقق من الجلسة. تحقق من اتصالك بالإنترنت.';

  @override
  String authCodeSentSms(String phoneLastTwo) {
    return 'أرسلنا رمزًا برسالة نصية إلى الرقم المنتهي بـ $phoneLastTwo';
  }

  @override
  String get authCodeSentEmail => 'أرسلنا رمز التحقق إلى بريدك الإلكتروني';

  @override
  String authResendCountdown(String time) {
    return 'إعادة الإرسال بعد $time';
  }

  @override
  String get authSignupAnd => ' و ';

  @override
  String get authSignupHaveAccount => 'هل لديك حساب؟';

  @override
  String get errorsNetwork => 'تعذر الاتصال بالخادم، تحقق من الإنترنت';

  @override
  String get errorsInvalidCredentials => 'البريد أو كلمة المرور غير صحيحة';

  @override
  String get errorsDeletionPending => 'الحساب بانتظار الحذف';

  @override
  String get errorsSmsUnavailable => 'تعذر إرسال رمز التحقق حالياً';

  @override
  String get errorsTooManyRequests => 'محاولات كثيرة، انتظر قليلاً';

  @override
  String get errorsInvalidCode => 'الرمز غير صحيح';

  @override
  String get errorsAccountExists => 'هذا الحساب مسجّل مسبقًا';

  @override
  String get errorsSmsCooldown => 'انتظر قليلاً قبل طلب رمز جديد';

  @override
  String get errorsEmergencyUnavailable => 'الطوارئ غير متاحة الحين';

  @override
  String get errorsSocialUnavailable => 'الدخول بهذه الطريقة غير متاح حالياً';

  @override
  String get errorsSocialFailed => 'تعذر تسجيل الدخول، حاول مرة أخرى';

  @override
  String get errorsSocialAccountExists =>
      'هذا البريد مسجّل بحساب آخر، سجّل الدخول بالبريد وكلمة السر';

  @override
  String get errorsSignupExpired => 'انتهت مهلة التسجيل، ابدأ من جديد';

  @override
  String get authEmailTaken => 'هذا البريد الإلكتروني مسجّل مسبقًا';

  @override
  String get authPhoneTaken => 'رقم الهاتف هذا مسجّل مسبقًا';

  @override
  String get authCivilIdTaken => 'هذا الرقم المدني مسجّل مسبقًا';

  @override
  String get errorsUnknown => 'حدث خطأ، حاول مجدداً';

  @override
  String get commonOffers => 'العروض';

  @override
  String get homeSortBy => 'ترتيب حسب';

  @override
  String get homeInsuranceHint => 'اختار شركة التأمين';

  @override
  String get homeAll => 'الكل';

  @override
  String get homeSortAz => 'من أ إلى ي';

  @override
  String get homeNotificationsNew => 'الإشعارات، يوجد جديد';

  @override
  String get homeNextAppointment => 'موعدك الجاي';

  @override
  String get homeClinics => 'العيادات';

  @override
  String get homeEmergencyHint => 'العيادات اللي فيها طوارئ بس';

  @override
  String get homeSortZa => 'من ي إلى أ';

  @override
  String get homeNoClinics => 'ما في عيادات';

  @override
  String get homeSortNearest => 'أقرب العيادات';

  @override
  String get commonSearchHint => 'ابحث عن طبيب، عيادة، أو خدمة';

  @override
  String homeHello(String name) {
    return 'أهلاً، $name';
  }

  @override
  String get commonDiscounts => 'يوجد خصومات';

  @override
  String homeShowResults(String count) {
    return 'عرض النتائج ($count)';
  }

  @override
  String get homeAsk => 'اسأل';

  @override
  String get commonNotifications => 'الإشعارات';

  @override
  String get commonEmergency => 'طوارئ ٢٤/٧';

  @override
  String get commonInsurance => 'يقبل التأمين';

  @override
  String get homeSeeAll => 'عرض الكل';

  @override
  String get commonFilter => 'فلتر';

  @override
  String get homeAd => 'إعلان';

  @override
  String get homeClear => 'مسح';

  @override
  String get mapEmptyNote =>
      'الخريطة فاضية لأن ما في عيادات مسجلة. بعد التسجيل تطلع العيادات عليها.';

  @override
  String get commonMap => 'الخريطة';

  @override
  String get offersTitle => 'كل العروض';

  @override
  String get offersFilterTitle => 'فلتر العروض';

  @override
  String get commonClinic => 'العيادة';

  @override
  String get commonSpecialties => 'التخصصات';

  @override
  String get commonServices => 'الخدمات';

  @override
  String get commonClinicHint => 'اكتب اسم العيادة';

  @override
  String get commonSpecialtyHint => 'اكتب اسم التخصص';

  @override
  String get commonServiceHint => 'اكتب اسم الخدمة';

  @override
  String get offersNoLive => 'ما في عروض شغالة';

  @override
  String get offersNoMatch => 'ما في عروض بهالاختيار';

  @override
  String get offersClearFilter => 'مسح الفلتر';

  @override
  String get offersSortTitle => 'ترتيب العروض';

  @override
  String get offersSortSoonest => 'ينتهي قريب';

  @override
  String get offersSortHighest => 'الأعلى خصم';

  @override
  String get offersSortLowest => 'الأقل خصم';

  @override
  String get clinicDetailsTitle => 'تفاصيل العيادة';

  @override
  String get clinicPhotos => 'صور من داخل العيادة';

  @override
  String get clinicLogo => 'شعار العيادة';

  @override
  String get clinicCall => 'اتصال';

  @override
  String get commonAddress => 'العنوان';

  @override
  String get clinicHours => 'الأوقات';

  @override
  String get commonInsurance2 => 'التأمين';

  @override
  String get clinicEmergencyHint => 'احجز الحين وتوجّه للعيادة';

  @override
  String get clinicBookNow => 'احجز الحين';

  @override
  String get clinicDepartmentOffer => 'عرض';

  @override
  String get clinicDepartments => 'الأقسام';

  @override
  String get clinicChooseDoctor => 'اختر الطبيب';

  @override
  String get clinicHoursTitle => 'أوقات العمل';

  @override
  String get clinicClosed => 'مغلق';

  @override
  String get clinicGoogleMaps => 'موقع خرائط جوجل';

  @override
  String get clinicInsurersTitle => 'شركات التأمين المقبولة';

  @override
  String get clinicCoverageNote =>
      'التغطية تختلف حسب البوليصة. تأكد من العيادة قبل الموعد.';

  @override
  String get pickerAddReport => 'إضافة تقرير طبي';

  @override
  String get pickerAddFiles => 'إضافة ملفات طبية';

  @override
  String get pickerPhotos => 'ألبوم الصور';

  @override
  String get pickerFiles => 'الملفات';

  @override
  String get pickerCamera => 'الكاميرا';

  @override
  String get pickerFormats => 'PDF أو JPG أو PNG';

  @override
  String get pickerRemoveFile => 'حذف الملف';

  @override
  String get pickerPermissionTitle => '«URCLINIC» يبي يوصل للكاميرا والصور';

  @override
  String get pickerPermissionBody => 'عشان ترفع مستنداتك وتقاريرك الطبية.';

  @override
  String get pickerDeny => 'عدم السماح';

  @override
  String get pickerAllow => 'سماح';

  @override
  String get pickerDenied => 'الصلاحية مرفوضة. تقدر تغيرها من إعدادات الجوال.';

  @override
  String get bookingBookNow => 'احجز الآن';

  @override
  String get bookingAboutDoctor => 'عن الطبيب';

  @override
  String get bookingDoctorDetails => 'تفاصيل الطبيب';

  @override
  String get bookingInstagram => 'انستقرام';

  @override
  String get bookingAboutMe => 'عن نفسي';

  @override
  String get commonSpecialty => 'التخصص';

  @override
  String get bookingQualification => 'مؤهل';

  @override
  String get bookingBookAppointmentNow => 'احجز موعد الآن';

  @override
  String get bookingFormTitle => 'استمارة الحجز';

  @override
  String get bookingMorning => 'صباحاً';

  @override
  String get bookingEvening => 'مساءً';

  @override
  String get bookingBooked => 'محجوز';

  @override
  String get bookingBookingFor => 'الحجز';

  @override
  String get bookingMe => 'أنا';

  @override
  String get bookingDependant => 'مريض تابع';

  @override
  String get bookingAddPatient => 'إضافة مريض جديد';

  @override
  String get bookingAddHistory => 'أضف التاريخ الطبي';

  @override
  String get bookingReportOptional => 'التقرير الطبي (اختياري)';

  @override
  String get bookingChooseTime => 'اختر الوقت';

  @override
  String bookingAvailableSlots(String n) {
    return 'المواعيد المتاحة: $n';
  }

  @override
  String get bookingToday => 'اليوم';

  @override
  String get bookingNoDependants => 'ليس لديك مريض تابع';

  @override
  String get bookingSumDate => 'تاريخ:';

  @override
  String get bookingSumTime => 'وقت:';

  @override
  String get bookingSumDepartment => 'القسم:';

  @override
  String get bookingSumDoctor => 'طبيب:';

  @override
  String get bookingSumClinic => 'عيادة:';

  @override
  String get bookingSumArea => 'المنطقة:';

  @override
  String get bookingSumPatient => 'المريض:';

  @override
  String get bookingNext => 'التالي ←';

  @override
  String get bookingSummaryTitle => 'ملخص الموعد';

  @override
  String get bookingDate => 'التاريخ';

  @override
  String get commonTime => 'الوقت';

  @override
  String get bookingDepartment => 'القسم';

  @override
  String get commonDoctor => 'الطبيب';

  @override
  String get bookingArea => 'المنطقة';

  @override
  String get commonPatient => 'المريض';

  @override
  String get commonAppointmentNo => 'رقم الموعد';

  @override
  String get bookingConfirm => 'تأكيد الحجز';

  @override
  String get bookingSuccess => 'تم حجز الموعد بنجاح';

  @override
  String get bookingGoToAppointments => 'اذهب إلى المواعيد';

  @override
  String get emergencySheetTitle => 'حجز طوارئ';

  @override
  String get emergencyBookingFor => 'الحجز لـ';

  @override
  String get emergencyBook => 'حجز';

  @override
  String get emergencySummaryTitle => 'ملخص حجز الطوارئ';

  @override
  String get emergencyType => 'النوع';

  @override
  String get emergencyNow => 'الحين';

  @override
  String get emergencySumTime => 'الوقت:';

  @override
  String get emergencyTitle => 'حجز الطوارئ';

  @override
  String get emergencySuccess => 'تم حجز الطوارئ';

  @override
  String get emergencyNumber => 'رقم الحجز';

  @override
  String get emergencyBookedAt => 'وقت الحجز';

  @override
  String get emergencyClinicName => 'اسم العيادة';

  @override
  String get emergencyStatus => 'الحالة';

  @override
  String get commonGoToClinic => 'توجّه للعيادة';

  @override
  String get emergencyLocation => 'الموقع';

  @override
  String get emergencyCallClinic => 'اتصل بالعيادة';

  @override
  String get searchIdle =>
      'اكتب اسم دكتور أو عيادة أو تخصص أو خدمة، أو اختر من «فلتر»';

  @override
  String get searchNoResults => 'ما في نتائج';

  @override
  String get searchResultsTitle => 'نتائج البحث';

  @override
  String get searchResultsTypes => 'أطباء · عيادات · تخصصات · خدمات';

  @override
  String searchInBranches(String count) {
    return 'في $count فروع';
  }

  @override
  String get searchAllDoctors => 'كل الأطباء في هذا التخصص';

  @override
  String get searchFilterButton => 'فلتر البحث';

  @override
  String get searchDoctor => 'طبيب';

  @override
  String get searchClinic => 'عيادة';

  @override
  String get searchSpecialty => 'تخصص';

  @override
  String get searchService => 'خدمة';

  @override
  String get searchInsuranceHint => 'اكتب اسم شركة التأمين';

  @override
  String searchUnder(String name) {
    return 'تحت: $name';
  }

  @override
  String get searchFemale => 'طبيبة';

  @override
  String get commonMyAppointments => 'مواعيدي';

  @override
  String get appointmentsUpcoming => 'القادمة';

  @override
  String get appointmentsCompleted => 'مكتمل';

  @override
  String get appointmentsEmpty => 'ما في مواعيد';

  @override
  String get appointmentsCancelled => 'تم الإلغاء';

  @override
  String get appointmentsConfirmCancel => 'متأكد تبي تلغي الموعد؟';

  @override
  String get appointmentsCancelAppointment => 'إلغاء الموعد';

  @override
  String get appointmentsCancelledDone => 'تم إلغاء الموعد';

  @override
  String get appointmentsInClinic => 'في العيادة';

  @override
  String get appointmentsDoctorLabel => 'طبيب: ';

  @override
  String get appointmentsStatusLabel => 'موعد: ';

  @override
  String get appointmentsClearFilter => 'مسح الفلتر';

  @override
  String get appointmentsDetails => 'تفاصيل الموعد';

  @override
  String get detailsDateTime => 'التاريخ والوقت:';

  @override
  String get detailsBookingNo => 'رقم الحجز:';

  @override
  String get detailsType => 'النوع:';

  @override
  String get detailsBookedAt => 'وقت الحجز:';

  @override
  String get detailsSpeciality => 'التخصص:';

  @override
  String get detailsDoctor => 'طبيب:';

  @override
  String get detailsClinic => 'اسم العيادة:';

  @override
  String get detailsStatus => 'حالة الموعد:';

  @override
  String get detailsPatient => 'المريض:';

  @override
  String get detailsCancelReason => 'سبب الإلغاء (من العيادة):';

  @override
  String get detailsHistory => 'التاريخ الطبي';

  @override
  String get commonConfirmed => 'مؤكد';

  @override
  String get commonCancelledTag => 'ملغي';

  @override
  String get commonByClinic => 'ألغته العيادة';

  @override
  String get commonByYou => 'ألغيته أنت';

  @override
  String get commonByDeletion => 'انلغى بسبب حذف الحساب';

  @override
  String get notificationsReadAll => 'اقرأ الكل';

  @override
  String get profileEmailPasswordTitle => 'كلمة المرور الحالية';

  @override
  String get profileEmailPasswordBody =>
      'لتغيير بريدك الإلكتروني اكتب كلمة المرور الحالية';

  @override
  String get profileContinue => 'متابعة';

  @override
  String get profileEditProfile => 'تعديل الملف الشخصي';

  @override
  String get profileMedical => 'الملف الطبي';

  @override
  String get profileOtherPatient => 'مريض آخر';

  @override
  String get profileMyAppointmentsHint => 'شوف تفاصيل مواعيدك';

  @override
  String get profileNotifications => 'إشعارات';

  @override
  String get commonSettings => 'الإعدادات';

  @override
  String get commonAbout => 'حول التطبيق';

  @override
  String get commonContactUs => 'تواصل معنا';

  @override
  String get contactWhatsapp => 'واتساب';

  @override
  String get contactCall => 'اتصال هاتفي';

  @override
  String get profileTitle => 'حساب تعريفي';

  @override
  String get profileEditHint => 'تخصيص ملفك الشخصي';

  @override
  String get profileMedicalHint =>
      'أسئلة جوابها نعم أو لا، مثل: هل لديك مرض الضغط؟ هل أنت مريض سكر؟';

  @override
  String get profileNotificationsHint => 'تنبيهات مواعيدك وآخر التحديثات';

  @override
  String get profileOtherPatientHint => 'إدارة المريض الآخر';

  @override
  String get profileSettingsHint =>
      'الإشعارات، وتغيير كلمة المرور، والمظهر وأكثر';

  @override
  String get profileAboutHint => 'سياسة الخصوصية والشروط والأحكام';

  @override
  String get profileContactHint => 'واتساب';

  @override
  String get profileLogoutHint => 'قم بتسجيل الخروج من الحساب بشكل آمن';

  @override
  String get profileVerifyTitle => 'وثّق بريدك الإلكتروني';

  @override
  String get profileVerifyBody => 'أرسلنا لك رابط التوثيق على إيميلك';

  @override
  String get profileResend => 'إعادة الإرسال';

  @override
  String get profileLogout => 'تسجيل خروج';

  @override
  String get profileUpdate => 'تحديث';

  @override
  String get profileMedicalNote =>
      'ملفك الطبي يظهر بس للعيادة اللي تحجز عندها.';

  @override
  String get profileYes => 'نعم';

  @override
  String get profileNo => 'لا';

  @override
  String get profileDocuments => 'المستندات الطبية (اختياري)';

  @override
  String get profileManagePatients => 'إدارة المريض';

  @override
  String get profileAddPatient => 'إضافة مريض';

  @override
  String get profilePatientData => 'بيانات المريض';

  @override
  String get profileRelation => 'العلاقة';

  @override
  String get profileChoose => 'اختر';

  @override
  String get profileContact => 'بيانات التواصل (اختياري)';

  @override
  String get profileMedicalFiles => 'الملفات الطبية (اختياري)';

  @override
  String get profileSave => 'حفظ';

  @override
  String get settingsLanguage => 'لغة';

  @override
  String get settingsArabic => 'العربية';

  @override
  String get settingsEnglish => 'English';

  @override
  String get settingsChangePassword => 'تغيير كلمة المرور';

  @override
  String get settingsNewPassword => 'كلمة المرور الجديدة';

  @override
  String get settingsCurrentPassword => 'كلمة المرور الحالية';

  @override
  String get settingsWrongCurrentPassword => 'كلمة المرور الحالية غير صحيحة';

  @override
  String get settingsPasswordChanged => 'تم تغيير كلمة المرور';

  @override
  String get settingsDeleteAccount => 'حذف الحساب';

  @override
  String get settingsDeleteBody =>
      'حسابك بينحذف نهائياً بعد ٦٠ يوم، وتقدر تسترجعه خلالها. مواعيدك القادمة بتنلغي.';

  @override
  String get settingsConfirmDelete => 'تأكيد طلب الحذف';

  @override
  String get settingsDeletingBody =>
      'طلبت حذف حسابك. خلال ٦٠ يوم من الطلب تقدر ترجعه، بس المواعيد الملغية ما ترجع. بعدها الحذف نهائي، وما تقدر تسترجع أي شي.';

  @override
  String get settingsRestore => 'استرجاع الحساب';

  @override
  String get settingsDeletionPending => 'حسابك بانتظار الحذف';

  @override
  String get settingsLogout => 'تسجيل الخروج';

  @override
  String get settingsHelp => 'المساعدة والدعم';

  @override
  String get settingsCancellation => 'سياسة الإلغاء';

  @override
  String get settingsDataDeletion => 'طلب حذف البيانات';

  @override
  String get settingsAboutUs => 'من نحن';

  @override
  String get widgetKuwaitCode => '+٩٦٥';

  @override
  String get widgetSearch => 'بحث';

  @override
  String get widgetClose => 'إغلاق';

  @override
  String get widgetEmergency => 'طوارئ';

  @override
  String get widgetAttended => 'تم الحضور';

  @override
  String get widgetNoShow => 'لم يتم الحضور';

  @override
  String get widgetArrived => 'وصل';

  @override
  String get widgetNotArrived => 'ما وصل';

  @override
  String get widgetCancel => 'إلغاء';

  @override
  String get widgetDiscount => 'خصم';

  @override
  String get widgetAmountDiscount => 'د.ك خصم';

  @override
  String offersSortLabel(String sort) {
    return 'ترتيب: $sort';
  }

  @override
  String commonRemove(String label) {
    return 'إزالة $label';
  }

  @override
  String clinicSeeAllCount(String count) {
    return 'عرض الكل ($count)';
  }

  @override
  String clinicServicesList(String services) {
    return 'الخدمات: $services';
  }

  @override
  String clinicInsurerLogo(String name) {
    return 'شعار $name';
  }

  @override
  String bookingConfirmedFor(String name) {
    return '$name، تم تأكيد حجزك';
  }

  @override
  String emergencyGoNowTo(String clinic) {
    return 'توجّه الحين لـ $clinic';
  }

  @override
  String commonApptHash(String number) {
    return 'موعد #$number';
  }

  @override
  String settingsDeletingIn(String days) {
    return 'حسابك بينحذف بعد $days يوم';
  }

  @override
  String widgetFilterCount(String count) {
    return 'فلتر ($count)';
  }

  @override
  String widgetBookingLabel(String number) {
    return 'حجز #$number';
  }

  @override
  String widgetHolderLine(String name) {
    return 'صاحب الحساب: $name';
  }

  @override
  String widgetPatientLine(String name) {
    return 'المريض: $name';
  }

  @override
  String widgetReasonLine(String reason) {
    return 'السبب: $reason';
  }

  @override
  String widgetUntil(String date) {
    return 'لين $date';
  }

  @override
  String widgetRange(String from, String to) {
    return 'من $from إلى $to · للحجز من التطبيق';
  }

  @override
  String widgetPercent(String number) {
    return '$number٪';
  }

  @override
  String profileUnread(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countText إشعارات غير مقروءة',
      two: 'إشعاران غير مقروءين',
    );
    return '$_temp0';
  }

  @override
  String get appointmentsRetry => 'إعادة المحاولة';

  @override
  String get errorViewOffline => 'ما في اتصال بالإنترنت';

  @override
  String get errorViewUnknown => 'صار خطأ، حاول مرة ثانية';

  @override
  String get commonRetry => 'إعادة المحاولة';

  @override
  String get relationHusband => 'زوج';

  @override
  String get relationWife => 'زوجة';

  @override
  String get relationMother => 'أم';

  @override
  String get relationFather => 'أب';

  @override
  String get relationChildren => 'أبناء';

  @override
  String get relationGrandchildren => 'أحفاد';

  @override
  String get relationSiblings => 'إخوة';

  @override
  String get relationGrandparents => 'أجداد';

  @override
  String get relationHelper => 'عامل منزلي';

  @override
  String get profileContactDetails => 'بيانات التواصل ';

  @override
  String get profileChooseRelation => 'اختر العلاقة';

  @override
  String get profileNoPatients => 'لم يتم العثور على مرضى';

  @override
  String get profileNoPatientsHint =>
      'المريض اللي ينضاف وقت الحجز يطلع هني تلقائياً';

  @override
  String get relationParent => 'أب أو أم';

  @override
  String get relationSibling => 'أخ أو أخت';

  @override
  String get relationChild => 'ابن أو ابنة';

  @override
  String get relationOther => 'قريب آخر';

  @override
  String get bookingLeaveLabel => 'إجازة';

  @override
  String get bookingNoTimesDay => 'ما في أوقات بهاليوم';

  @override
  String get bookingNoTimesPeriod => 'ما في أوقات بهالفترة';

  @override
  String bookingDoctorOnLeave(String date) {
    return 'الطبيب في إجازة لين $date';
  }

  @override
  String get errorsReportNotFound =>
      'أحد التقارير المرفقة ما عاد موجود، ارجع وأضفه من جديد';

  @override
  String get errorsAlreadyStarted => 'بدأ وقت الموعد، ما يمكن إلغاؤه';

  @override
  String get appointmentsShowResults => 'عرض النتائج';

  @override
  String get errorsSharedDependant =>
      'هالمريض مرتبط بأكثر من حساب، ما يمكن تعديله من التطبيق';

  @override
  String get profileFilesNotUploaded =>
      'تم حفظ المريض، بس بعض الملفات ما انرفعت';

  @override
  String get errorsStaleCode =>
      'تغيّرت بيانات حسابك بعد إرسال الرمز، اطلب رمزاً جديداً';

  @override
  String get errorsLocationDenied =>
      'صلاحية الموقع مرفوضة، فعّلها من إعدادات الجوال';

  @override
  String get errorsLocationDisabled => 'شغّل خدمة الموقع في جوالك';

  @override
  String get errorsLocationUnavailable => 'ما قدرنا نحدد موقعك، حاول مرة ثانية';

  @override
  String get mapMyLocation => 'موقعي';

  @override
  String get offerDetailsTitle => 'تفاصيل العرض';

  @override
  String get offerBooked => 'حجز بعرض';

  @override
  String get offerBook => 'احجز بهذا العرض';

  @override
  String get offerLabel => 'العرض';

  @override
  String get offerDiscount => 'الخصم';

  @override
  String get offerServices => 'الخدمات';

  @override
  String get offerPeriod => 'المدة';

  @override
  String offerRange(String from, String to) {
    return 'من $from إلى $to';
  }

  @override
  String offerUntil(String date) {
    return 'حتى $date';
  }

  @override
  String offerSince(String date) {
    return 'من $date';
  }

  @override
  String get offerBookWithout => 'احجز بدون عرض';

  @override
  String get errorsOfferUnavailable => 'العرض لم يعد متاحاً';

  @override
  String get errorsSlotTaken => 'هالوقت انحجز، اختر وقت ثاني';

  @override
  String get emergencyAlreadyRequested => 'عندك طلب طوارئ قائم';

  @override
  String get reportTooLarge => 'حجم الملف أكبر من ١٠ ميجابايت';

  @override
  String get reportUnsupported => 'الصيغة غير مدعومة، اختر PDF أو JPG أو PNG';

  @override
  String get notificationsEmpty => 'ما في إشعارات';

  @override
  String get notificationsTitleBooking => 'تم تأكيد حجزك';

  @override
  String get notificationsTitleCancelled => 'تم إلغاء الموعد';

  @override
  String get notificationsTitleReminder => 'تذكير بموعدك';

  @override
  String get notificationsTitleClinicCancelled => 'العيادة ألغت موعدك';

  @override
  String notificationsBodyCancelledShort(String number) {
    return 'موعدك رقم $number تم إلغاؤه';
  }

  @override
  String notificationsBodyClinicCancelled(String number) {
    return 'العيادة ألغت موعدك رقم $number';
  }

  @override
  String get notificationsTitleReminder2h => 'موعدك بعد ساعتين';

  @override
  String get notificationsTitleReminder24h => 'تذكير بموعدك';

  @override
  String get notificationsAgoNow => 'الحين';

  @override
  String notificationsAgoMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'قبل $count دقيقة',
      few: 'قبل $count دقائق',
      two: 'قبل دقيقتين',
      one: 'قبل دقيقة',
    );
    return '$_temp0';
  }

  @override
  String notificationsAgoHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'قبل $count ساعة',
      few: 'قبل $count ساعات',
      two: 'قبل ساعتين',
      one: 'قبل ساعة',
    );
    return '$_temp0';
  }

  @override
  String notificationsAgoDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'قبل $count يوم',
      few: 'قبل $count أيام',
      two: 'قبل يومين',
      one: 'قبل يوم',
    );
    return '$_temp0';
  }

  @override
  String notificationsBodyBooking(String number, String date, String time) {
    return 'موعدك رقم $number يوم $date الساعة $time';
  }

  @override
  String notificationsBodyCancelled(String number, String date, String time) {
    return 'موعدك رقم $number يوم $date الساعة $time تم إلغاؤه';
  }

  @override
  String notificationsBodyReminder(String date, String time) {
    return 'موعدك يوم $date الساعة $time';
  }

  @override
  String get authHi => 'مرحباً!';

  @override
  String get authWelcome => 'مرحباً بك في URCLINIC';

  @override
  String get authSocialTitle => 'أكمل بياناتك';

  @override
  String authSocialNote(String provider) {
    return 'دخلت بحساب $provider. كمّل الخانات الناقصة عشان ينسوى حسابك.';
  }

  @override
  String authCivilIdLength(String country, String digits) {
    return 'الرقم المدني في $country لازم يكون $digits';
  }

  @override
  String commonCivilIdHint(String digits) {
    return 'الرقم المدني ($digits)';
  }

  @override
  String commonDigitCount(int count, String n) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$n رقم',
      few: '$n أرقام',
    );
    return '$_temp0';
  }

  @override
  String get commonDay => 'يوم';

  @override
  String get commonMonth => 'شهر';

  @override
  String get commonYear => 'سنة';

  @override
  String get commonChooseCountry => 'اختار الدولة';

  @override
  String get commonCountryKw => 'الكويت';

  @override
  String get commonCountrySa => 'السعودية';

  @override
  String get commonCountryAe => 'الإمارات';

  @override
  String get commonCountryQa => 'قطر';

  @override
  String get commonCountryBh => 'البحرين';

  @override
  String get commonCountryOm => 'عُمان';

  @override
  String get authPhoneHint => 'رقم التليفون';

  @override
  String get profileOtpPhoneTitle => 'تأكيد رقم الهاتف الجديد';

  @override
  String get profileOtpEmailTitle => 'تأكيد البريد الجديد';

  @override
  String get profileEmailNotVerified => 'غير موثّق · وثّق الآن';

  @override
  String get profileVerificationSent => 'أرسلنا رابط التوثيق إلى بريدك';

  @override
  String get profileSaved => 'انحفظت التعديلات';
}
