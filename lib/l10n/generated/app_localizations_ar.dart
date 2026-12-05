// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'حاسبة استهلاك الكهرباء';

  @override
  String get showPassword => 'إظهار كلمة المرور';

  @override
  String get hidePassword => 'إخفاء كلمة المرور';

  @override
  String get loading => 'جارٍ التحميل';

  @override
  String get invalidNumber => 'أدخل رقمًا صحيحًا';

  @override
  String get onboardingSkip => 'تخطي';

  @override
  String get commonBack => 'رجوع';

  @override
  String get onboardingOcrStatus => 'الماسح الضوئي الذكي (OCR)';

  @override
  String get onboardingAccuracy => 'دقة 99.8%';

  @override
  String get onboardingCurrentMeter => 'العداد الرقمي الحالي';

  @override
  String get onboardingAutoRecognition => 'التعرف التلقائي على الأرقام';

  @override
  String get onboardingCaptured => 'تم الالتقاط';

  @override
  String get onboardingTierInstant => 'حساب الشريحة فوري';

  @override
  String onboardingTierExampleTemplate(Object limit) {
    return 'مثال توضيحي: الشريحة الرابعة (حتى $limit ك.و.س)';
  }

  @override
  String get onboardingSampleTariffDisclaimer =>
      'تعريفة استرشادية — يلزم التحقق من جداول EgyptERA الرسمية';

  @override
  String get onboardingTrackTitle => 'سجّل قراءات عدادك بسهولة ودقة';

  @override
  String get onboardingTrackDescription =>
      'سواء بالتقاط صورة عبر الكاميرا (OCR)، أو الإدخال الصوتي، أو التسجيل اليدوي. تخلص من تراكم الفواتير والتقديرات الجزافية.';

  @override
  String get onboardingCameraFeatureTitle => 'مسح ذكي بالكاميرا عبر الذكاء الاصطناعي';

  @override
  String get onboardingCameraFeatureDescription =>
      'التقاط فوري لعداد القرص الميكانيكي أو الشاشة الرقمية';

  @override
  String get onboardingVoiceFeatureTitle => 'إمكانية الإملاء الصوتي السريع للأرقام';

  @override
  String get onboardingVoiceFeatureDescription => 'تحدث بالأرقام مباشرة دون الحاجة للكتابة اليدوية';

  @override
  String get onboardingAlertFeatureTitle => 'تنبيه تلقائي في حال وجود قراءة غير منطقية';

  @override
  String get onboardingAlertFeatureDescription =>
      'مقارنة نمط الاستهلاك وتفادي القفز غير المبرر للشرائح';

  @override
  String get onboardingAccuracyLabel => 'دقة المحاسبة';

  @override
  String get onboardingNext => 'التالي';

  @override
  String onboardingStepCount(int current, int total) {
    return 'خطوة $current من $total';
  }

  @override
  String get onboardingPrevious => 'السابق';

  @override
  String get onboardingBillTitle => 'حساب دقيق وفق شرائح الكهرباء المصرية';

  @override
  String get onboardingBillDescription =>
      'احسب تكلفتك المقدرة بنظام الشرائح التصاعدية المعمول به في مصر، وتعرف على الشريحة المستهدفة قبل صدور الفاتورة.';

  @override
  String get onboardingBillIllustrativeDisclaimer =>
      'قيم توضيحية فقط — لا تمثل تعريفة رسمية أو حسابًا فعليًا للفاتورة.';

  @override
  String get onboardingBillTargetTier => 'الشريحة الحالية المستهدفة';

  @override
  String get onboardingBillActive => 'نشطة الآن';

  @override
  String get onboardingBillEstimatedValue => 'القيمة المقدرة للاستهلاك';

  @override
  String get onboardingBillCurrency => 'ج.م';

  @override
  String get onboardingBillEquivalentBalance => 'الرصيد المكافئ';

  @override
  String get onboardingBillUsageUnit => 'ك.و.س';

  @override
  String get onboardingBillSafetyIndicator => 'مؤشر أمان الشريحة';

  @override
  String get onboardingBillFeesTitle => 'احتساب شامل لكل الرسوم الإضافية';

  @override
  String get onboardingBillFeesDescription =>
      'دعم كامل لحساب الرسوم وخدمة العملاء والدمغات الحكومية طبقًا لآخر التحديثات الرسمية.';

  @override
  String get onboardingBillProximityTitle => 'مؤشر استباقي لتغير الشريحة';

  @override
  String get onboardingBillProximityDescription =>
      'مؤشر ذكي يوضح قرب انتقالك لشريحة أعلى وأغلى سعرًا لتفادي الحساب بأثر رجعي.';

  @override
  String get onboardingBillSavingsTitle => 'إرشادات توفير مخصصة';

  @override
  String get onboardingBillSavingsDescription =>
      'نصائح لتفادي القفز للشريحة التالية بناءً على مواعيد تشغيل الأجهزة الأعلى استهلاكًا.';

  @override
  String get onboardingBrandShort => 'استهلاك الكهرباء';

  @override
  String get onboardingBudgetMonthly => 'الميزانية الشهرية المقدرة';

  @override
  String get onboardingBudgetRemaining => 'الرصيد المتبقي';

  @override
  String get onboardingBudgetCurrency => 'ج.م';

  @override
  String get onboardingApplianceAirConditioner => 'تكييف';

  @override
  String get onboardingApplianceWaterHeater => 'سخان';

  @override
  String get onboardingApplianceRefrigerator => 'ثلاجة';

  @override
  String onboardingApplianceAmount(Object amount, Object currency) {
    return '$amount $currency';
  }

  @override
  String get onboardingBudgetTitle => 'راقب ميزانيتك وتحكّم باستهلاك أجهزتك';

  @override
  String get onboardingBudgetDescription =>
      'حدد سقفًا لمصاريف الكهرباء الشهرية وتلقَّ تنبيهات مبكرة عند استهلاك 80%، واكتشف الأجهزة الأكثر سحبًا للطاقة في منزلك بدقة.';

  @override
  String get onboardingBudgetAlerts =>
      'تنبيهات استباقية قبل نفاد الرصيد أو الانتقال إلى شريحة أعلى';

  @override
  String get onboardingBudgetSimulator =>
      'محاكي سيناريوهات التشغيل لتخفيض ساعات عمل التكييف شهريًا';

  @override
  String get onboardingBudgetStartNow => 'ابدأ الآن مجانًا';

  @override
  String get onboardingBudgetDisclaimer =>
      'تقديرات استرشادية لمساعدتك على الترشيد وفقًا لتعريفة الكهرباء المصرية الرسمية';

  @override
  String get welcomeSubtitle => 'مساعدك الذكي لإدارة ومتابعة فواتيرك المنزلية';

  @override
  String get welcomeLoginTitle => 'تسجيل الدخول';

  @override
  String get welcomeLoginGreeting => 'أهلًا بك مجددًا، أدخل بياناتك للمتابعة';

  @override
  String get welcomeIdentifierLabel => 'البريد الإلكتروني أو رقم الهاتف';

  @override
  String get welcomeIdentifierHint => 'name@example.com';

  @override
  String get welcomePasswordLabel => 'كلمة المرور';

  @override
  String get welcomePasswordHint => '••••••••';

  @override
  String get welcomeRememberMe => 'تذكرني';

  @override
  String get welcomeForgotPassword => 'نسيت كلمة المرور؟';

  @override
  String get welcomeContinueDivider => 'أو المتابعة كزائر';

  @override
  String get welcomeGuest => 'الدخول كضيف وتجربة الحاسبة مباشرة';

  @override
  String get welcomeNoAccount => 'ليس لديك حساب؟';

  @override
  String get welcomeCreateAccount => 'إنشاء حساب جديد';

  @override
  String get welcomePrivacy => 'جميع بيانات العدادات تخزن محليًا وتخضع لسياسة الخصوصية المصرية';

  @override
  String get createAccountTitle => 'أنشئ حسابك';

  @override
  String get createAccountFullNameLabel => 'الاسم بالكامل';

  @override
  String get createAccountFullNameHint => 'أدخل اسمك بالكامل';

  @override
  String get createAccountEmailLabel => 'البريد الإلكتروني';

  @override
  String get createAccountEmailHint => 'name@example.com';

  @override
  String get createAccountPhoneLabel => 'رقم الهاتف';

  @override
  String get createAccountPhoneHint => '+20 10 1234 5678';

  @override
  String get createAccountPasswordHint => 'أنشئ كلمة مرور';

  @override
  String get createAccountConfirmPasswordLabel => 'تأكيد كلمة المرور';

  @override
  String get createAccountConfirmPasswordHint => 'أعد إدخال كلمة المرور';

  @override
  String get createAccountButton => 'إنشاء حساب';

  @override
  String get createAccountBackToLogin => 'العودة إلى تسجيل الدخول';

  @override
  String get homeBrand => 'استهلاك الكهرباء';

  @override
  String get homeGovernment => 'الجمهورية المصرية';

  @override
  String get homeNotifications => 'الإشعارات';

  @override
  String get homeDisclaimerTitle => 'تنبيه:';

  @override
  String get homeDisclaimer =>
      'تقديرات استرشادية للمتابعة الشخصية وحساب الشرائح وليست فاتورة رسمية صادرة عن وزارة الكهرباء.';

  @override
  String get homeGreeting => 'مرحباً، أحمد مصطفى';

  @override
  String get homeGreetingDate => 'الأحد، 15 أكتوبر 2023';

  @override
  String get homeAvatarInitials => 'أ م';

  @override
  String get homeSmartMeter => 'العداد الذكي';

  @override
  String get homeCurrentConsumption => 'استهلاك الشهر الحالي';

  @override
  String homeCurrentTierTemplate(Object start, Object end) {
    return 'الشريحة الرابعة ($start–$end ك.و.س)';
  }

  @override
  String get homeTotalEnergy => 'إجمالي الطاقة المستهلكة';

  @override
  String get homeEstimatedBill => 'الفاتورة التقديرية';

  @override
  String get homeEnergyUnit => 'ك.و.س';

  @override
  String get homeCurrency => 'ج.م';

  @override
  String get homeMonthlyBudget => 'الميزانية الشهرية';

  @override
  String get homeBudgetWarning => 'تنبيه: تجاوزت 80%';

  @override
  String get homeBudgetSpent => 'المستهلك';

  @override
  String get homeBudgetLimit => 'الحد الأقصى';

  @override
  String get homeBudgetRemaining => 'المتبقي من الميزانية هذا الشهر:';

  @override
  String get homeQuickActions => 'الإجراءات السريعة';

  @override
  String get homeMore => 'المزيد';

  @override
  String get homeActionRecordReading => 'تسجيل قراءة';

  @override
  String get homeActionScanMeter => 'مسح العداد';

  @override
  String get homeActionVoiceEntry => 'تسجيل صوتي';

  @override
  String get homeActionCalculateBill => 'حساب الفاتورة';

  @override
  String get homeConsumptionRate => 'معدل الاستهلاك';

  @override
  String get homeLastSevenDays => 'آخر 7 أيام (ك.و.س)';

  @override
  String get homeDaily => 'يومي';

  @override
  String get homeWeekly => 'أسبوعي';

  @override
  String get homeMonthly => 'شهري';

  @override
  String get homeSaturday => 'السبت';

  @override
  String get homeSunday => 'الأحد';

  @override
  String get homeMonday => 'الإثنين';

  @override
  String get homeTuesday => 'الثلاثاء';

  @override
  String get homeWednesday => 'الأربعاء';

  @override
  String get homeThursday => 'الخميس';

  @override
  String get homeToday => 'اليوم';

  @override
  String get homeTopAppliances => 'الأجهزة الأكثر استهلاكاً';

  @override
  String get homeDetails => 'التفاصيل';

  @override
  String get homeAirConditioner => 'التكييف (غرفة المعيشة)';

  @override
  String get homeAirConditionerUsage => 'متوسط 7 ساعات يومياً';

  @override
  String get homeRefrigerator => 'الثلاجة 18 قدم';

  @override
  String get homeRefrigeratorUsage => 'تعمل باستمرار';

  @override
  String get homeWaterHeater => 'سخان المياه الكهربائي';

  @override
  String get homeWaterHeaterUsage => '2.5 ساعة يومياً';

  @override
  String get homeLastReading => 'آخر قراءة مسجلة في العداد';

  @override
  String get homeReadingDate => '12 أكتوبر';

  @override
  String get homeNavHome => 'الرئيسية';

  @override
  String get homeNavReadings => 'القراءات';

  @override
  String get homeNavAnalytics => 'التحليلات';

  @override
  String get homeNavAppliances => 'الأجهزة';

  @override
  String get homeNavSettings => 'الإعدادات';

  @override
  String onboardingBillTierRangeTemplate(Object tier, Object start, Object end) {
    return 'الشريحة $tier ($start–$end ك.و.س)';
  }

  @override
  String onboardingBillTierLabelTemplate(Object tier) {
    return 'شريحة $tier';
  }

  @override
  String onboardingBillTierRateTemplate(Object rate) {
    return '$rate ق';
  }

  @override
  String onboardingBillPaisaRateTemplate(Object rate) {
    return '$rate قرش/ك.و.س';
  }

  @override
  String onboardingBillRemainingTemplate(Object amount, Object tier) {
    return 'باقي $amount ك.و.س قبل الشريحة $tier';
  }

  @override
  String onboardingBillThresholdTemplate(Object amount) {
    return '$amount ك.و';
  }

  @override
  String onboardingBillCapacityTemplate(Object percent) {
    return '$percent من سعة الشريحة';
  }

  @override
  String onboardingBudgetConsumedTemplate(Object percent) {
    return 'تم استهلاك $percent';
  }

  @override
  String onboardingBudgetCapTemplate(Object amount, Object currency) {
    return 'سقف الميزانية: $amount $currency';
  }

  @override
  String onboardingBudgetSavingsTemplate(Object amount, Object currency) {
    return 'وفّر حتى $amount $currency هذا الشهر';
  }

  @override
  String homeComparedPreviousTemplate(Object change) {
    return '$change مقارنة بالشهر السابق';
  }

  @override
  String homeDaysRemainingTemplate(Object days) {
    return 'متبقي $days يوم على الإغلاق';
  }

  @override
  String get readingsBack => 'الرجوع';

  @override
  String get readingsTitle => 'تسجيل قراءة جديدة';

  @override
  String get readingsActiveMeterLabel => 'العداد النشط:';

  @override
  String get readingsActiveMeterName => 'عداد الشقة الرئيسي';

  @override
  String get readingsNotificationsHelp => 'الإشعارات والمساعدة';

  @override
  String get readingsMethodManual => 'يدوي';

  @override
  String get readingsMethodCamera => 'مسح بالكاميرا';

  @override
  String get readingsMethodVoice => 'إدخال صوتي';

  @override
  String get readingsManualInputLabel => 'أدخل قراءة العداد';

  @override
  String get readingsManualInputHint => 'أدخل القراءة بالكيلوواط ساعة؛ تُقبل الكسور العشرية';

  @override
  String get readingsManualInputRequired => 'يرجى إدخال قراءة العداد.';

  @override
  String get readingsManualInputConfirm => 'اعتماد القراءة';

  @override
  String get readingsDetectedMeterScreen => 'شاشة العداد المكتشفة';

  @override
  String get readingsFlash => 'الفلاش';

  @override
  String get readingsRetake => 'إعادة التقاط';

  @override
  String readingsOcrSuccess(int accuracy) {
    return 'تم اكتشاف القراءة بنجاح (دقة $accuracy%)';
  }

  @override
  String readingsOcrVersion(String version) {
    return 'OCR v$version';
  }

  @override
  String get readingsCurrentReading => 'القراءة الحالية المعتمدة';

  @override
  String get readingsEditableManually => 'قابلة للتعديل اليدوي';

  @override
  String get readingsEnergyUnitParenthetical => '(kWh)';

  @override
  String readingsPreviousReadingTemplate(String date) {
    return 'القراءة السابقة ($date):';
  }

  @override
  String get readingsConsumptionDifference => 'فارق الاستهلاك الصافي:';

  @override
  String readingsTierTemplate(String tier) {
    return '(الشريحة $tier)';
  }

  @override
  String get readingsVerificationStatus => 'القراءة صحيحة ومتسقة مع معدل استهلاكك الطبيعي';

  @override
  String get readingsDateTimeLabel => 'تاريخ وتوقيت التسجيل';

  @override
  String get readingsSelectDate => 'اختيار تاريخ القراءة';

  @override
  String get readingsSelectTime => 'اختيار وقت القراءة';

  @override
  String get readingsNotesLabel => 'ملاحظات إضافية (اختياري)';

  @override
  String get readingsNotesHint => 'أضف ملاحظة حول القراءة...';

  @override
  String get readingsSampleNotes => 'قراءة دورية لمنتصف الشهر';

  @override
  String get readingsVoiceInvitation => 'أو اضغط وتحدث لتسجيل القراءة:';

  @override
  String get readingsVoiceSamplePhrase => '\"أربعة عشر ألف وثمانمائة واثنان وتسعون\"';

  @override
  String get readingsSafetyWarning =>
      'لا يتم اعتماد القراءة المستخرجة آلياً دون مراجعتك وتأكيدك اليدوي للحفاظ على دقة حسابات الشرائح والتكلفة الشهرية.';

  @override
  String get readingsReviewConfirm => 'مراجعة وتأكيد القراءة';

  @override
  String get readingsConfirmationPreviewMessage => 'هذه معاينة فقط؛ لم يتم حفظ القراءة.';

  @override
  String get readingsVoiceTitle => 'إدخال القراءة صوتياً';

  @override
  String get readingsVoicePrompt => 'تحدث بقراءة العداد بعد الضغط على الميكروفون.';

  @override
  String get readingsVoiceInitializing => 'جارٍ تجهيز التعرف على الكلام…';

  @override
  String get readingsVoiceUnavailable => 'التعرف على الكلام غير متاح على هذا الجهاز.';

  @override
  String get readingsVoicePermissionDenied =>
      'تم رفض إذن الميكروفون أو التعرف على الكلام. اسمح بالوصول من الإعدادات ثم حاول مرة أخرى.';

  @override
  String get readingsVoiceError => 'حدث خطأ أثناء التعرف على الكلام. حاول مرة أخرى.';

  @override
  String get readingsVoiceNoNumberDetected =>
      'لم يتم العثور على قراءة للعداد. حاول نطق القراءة مرة أخرى.';

  @override
  String get readingsVoiceMultipleNumbersDetected =>
      'تم التعرف على أكثر من رقم. يُرجى نطق قراءة واحدة للعداد.';

  @override
  String get readingsVoiceInvalidDecimal => 'القراءة العشرية غير واضحة. حاول مرة أخرى.';

  @override
  String get readingsVoiceInvalidNumber =>
      'القراءة التي تم التعرف عليها ليست رقمًا صالحًا. حاول مرة أخرى.';

  @override
  String get readingsVoiceStart => 'ابدأ الاستماع';

  @override
  String get readingsVoiceStop => 'إيقاف الاستماع';

  @override
  String get readingsVoiceListening => 'جارٍ الاستماع… تحدث الآن.';

  @override
  String get readingsVoiceRecognizedText => 'النص الذي تم التعرف عليه';

  @override
  String get readingsVoiceWaitingForText => 'سيظهر الكلام الذي تقوله هنا.';

  @override
  String readingsVoiceActiveLanguage(String language, String locale) {
    return 'لغة التعرف: $language ($locale)';
  }

  @override
  String get readingsVoiceLanguageArabic => 'العربية';

  @override
  String get readingsVoiceLanguageEnglish => 'الإنجليزية';

  @override
  String get readingsVoiceLanguageSelector => 'لغة التعرف على الكلام';

  @override
  String readingsVoiceLanguageFallback(String requestedLanguage, String activeLanguage) {
    return 'التعرف على الكلام بلغة $requestedLanguage غير متاح. سيتم استخدام $activeLanguage بدلاً منها.';
  }

  @override
  String get readingsVoiceLanguagesUnsupported =>
      'لا توجد لغة عربية أو إنجليزية للتعرف على الكلام مثبتة على هذا الجهاز.';

  @override
  String get readingsVoiceRetry => 'إعادة المحاولة';

  @override
  String get billBreakdownTitle => 'تفاصيل الفاتورة المقدرة';

  @override
  String get billBreakdownBack => 'رجوع';

  @override
  String get billBreakdownExportPdf => 'تصدير ملف PDF';

  @override
  String get billBreakdownShare => 'مشاركة تفاصيل الفاتورة';

  @override
  String get billBreakdownDisclaimerTitle => 'إشعار تنظيمي استرشادي';

  @override
  String get billBreakdownDisclaimerBody =>
      'يقدم التطبيق تقديرات لاستهلاك الكهرباء وتكلفتها لأغراض المتابعة الشخصية فقط، ولا يُعد فاتورة كهرباء رسمية صادرة عن شركة توزيع.';

  @override
  String billBreakdownActiveTierTemplate(int tier) {
    return 'الشريحة $tier (نشطة)';
  }

  @override
  String billBreakdownBillingPeriodTemplate(Object startDate, Object endDate, int days) {
    return '$startDate – $endDate ($days يومًا)';
  }

  @override
  String get billBreakdownEstimatedTotal => 'إجمالي التكلفة المقدرة';

  @override
  String get billBreakdownConsumptionTotal => 'إجمالي الاستهلاك';

  @override
  String get billBreakdownCalculationModel => 'نموذج الحساب';

  @override
  String get billBreakdownTariffModel => 'تعريفة الاستهلاك المنزلي (تصاعدي)';

  @override
  String get billBreakdownSavingsTitle => 'فرصة توفير ذكية للشريحة';

  @override
  String billBreakdownSavingsDescription(
    int activeTier,
    int reduction,
    int targetTier,
    int savings,
  ) {
    return 'استهلاكك الحالي في الشريحة $activeTier. إذا خفضت $reduction ك.و.س، قد تعود إلى الشريحة $targetTier وتوفر ما يُقدّر بـ $savings ج.م.';
  }

  @override
  String get billBreakdownSavingsEstimateNote => 'قيم توضيحية تقديرية فقط.';

  @override
  String get billBreakdownTariffSectionTitle => 'تفقيط الشرائح التصاعدية';

  @override
  String get billBreakdownFeesTitle => 'الرسوم والمقابل التنظيمي الإضافي';

  @override
  String billBreakdownCustomerServiceFeeForTier(int tier) {
    return 'خدمة العملاء (مقررة للشريحة $tier)';
  }

  @override
  String get billBreakdownMunicipalFees => 'رسوم الدمغات البلدية والنظافة';

  @override
  String billBreakdownConsumptionSubtotalTemplate(int usage) {
    return 'إجمالي استهلاك الطاقة ($usage ك.و.س)';
  }

  @override
  String get billBreakdownPreviousAccumulatedFees => 'دمغات وفروق تراكمية سابقة';

  @override
  String get billBreakdownFinalEstimatedTotal => 'الإجمالي التقديري';

  @override
  String get billBreakdownEditReading => 'تعديل بيانات القراءة';

  @override
  String get billBreakdownSaveToHistory => 'حفظ في السجل';

  @override
  String get billBreakdownHistoryUnavailable => 'حفظ السجل غير متاح حاليًا.';

  @override
  String get billBreakdownTariffSimulationLabel => 'نظام المحاكاة';

  @override
  String get billBreakdownTierOne => 'الشريحة الأولى';

  @override
  String get billBreakdownTierTwo => 'الشريحة الثانية';

  @override
  String get billBreakdownTierThree => 'الشريحة الثالثة';

  @override
  String get billBreakdownTierFour => 'الشريحة الرابعة';

  @override
  String get billBreakdownTierFive => 'الشريحة الخامسة';

  @override
  String billBreakdownTierRangeTemplate(Object start, Object end) {
    return '$start – $end ك.و.س';
  }

  @override
  String billBreakdownTierAllocationRateTemplate(Object allocated, Object rate) {
    return '$allocated ك.و.س × $rate ج.م/ك.و.س';
  }

  @override
  String get billBreakdownTierActiveBadge => 'الشريحة النشطة الحالية';

  @override
  String get billBreakdownTierCompletedStatus => 'مكتملة بالكامل';

  @override
  String billBreakdownTierProgressTemplate(Object allocated, Object capacity) {
    return '$allocated / $capacity ك.و.س';
  }

  @override
  String billBreakdownTierRemainingTemplate(Object amount, int nextTier) {
    return 'متبقي $amount ك.و.س للدخول بالشريحة $nextTier';
  }

  @override
  String get billBreakdownTierUpcomingStatus => 'غير مفعلة في هذه الدورة';

  @override
  String billBreakdownTierUsageTemplate(Object amount) {
    return '$amount ك.و.س';
  }

  @override
  String get readingHistoryTitle => 'سجل القراءات';

  @override
  String get readingHistoryActivityTitle => 'سجل النشاط الدوري';

  @override
  String readingHistoryTotalCountTemplate(int count) {
    return 'إجمالي القراءات المسجلة: $count قراءة';
  }

  @override
  String get readingHistoryUpdatedAutomatically => 'محدّث تلقائياً';

  @override
  String get readingHistoryNextRecommendedReading => 'موعد القراءة القادمة الموصى به';

  @override
  String readingHistoryDaysRemainingTemplate(int days) {
    return 'متبقي $days أيام لتفادي الانتقال التلقائي للشرائح الأعلى';
  }

  @override
  String get readingHistoryMonthJanuary => 'يناير';

  @override
  String get readingHistoryMonthFebruary => 'فبراير';

  @override
  String get readingHistoryMonthMarch => 'مارس';

  @override
  String get readingHistoryMonthApril => 'أبريل';

  @override
  String get readingHistoryMonthMay => 'مايو';

  @override
  String get readingHistoryMonthJune => 'يونيو';

  @override
  String get readingHistoryMonthJuly => 'يوليو';

  @override
  String get readingHistoryMonthAugust => 'أغسطس';

  @override
  String get readingHistoryMonthSeptember => 'سبتمبر';

  @override
  String get readingHistoryMonthOctober => 'أكتوبر';

  @override
  String get readingHistoryMonthNovember => 'نوفمبر';

  @override
  String get readingHistoryMonthDecember => 'ديسمبر';

  @override
  String get readingHistoryFilterTitle => 'تصفية السجل';

  @override
  String get readingHistoryCustomize => 'تخصيص العرض';

  @override
  String readingHistoryAllFilterTemplate(int count) {
    return 'الكل ($count)';
  }

  @override
  String get readingHistoryMeterFilter => 'عداد الشقة الرئيسي';

  @override
  String get readingHistoryPeriodFilter => 'تصفية بالتاريخ (شهر / سنة)';

  @override
  String readingHistorySelectedPeriodTemplate(Object cycle) {
    return 'الدورة: $cycle';
  }

  @override
  String get readingHistoryCustomizeSheetTitle => 'تخصيص فلاتر السجل';

  @override
  String get readingHistoryCustomizeSheetDescription => 'اختر طريقة عرض القراءات المتاحة.';

  @override
  String get readingHistoryCustomizeMeterOption => 'حسب العداد الرئيسي';

  @override
  String get readingHistoryCustomizePeriodOption => 'حسب الشهر والسنة';

  @override
  String get readingHistoryClearFilters => 'مسح عوامل التصفية';

  @override
  String get readingHistorySelectBillingPeriod => 'اختيار دورة الفاتورة';

  @override
  String get readingHistoryNoPeriodsAvailable => 'لا توجد دورات متاحة للتصفية.';

  @override
  String get readingHistoryNoMatchingRecords => 'لا توجد قراءات تطابق عوامل التصفية المحددة.';

  @override
  String get readingHistoryLoading => 'جارٍ تحميل سجل القراءات…';

  @override
  String get readingHistoryLoadError => 'تعذر تحميل سجل القراءات.';

  @override
  String get readingHistoryRetry => 'إعادة المحاولة';

  @override
  String get readingHistorySeriesTitle => 'سلسلة القراءات الدورية';

  @override
  String get readingHistoryDescendingOrder => 'مرتبة تنازلياً';

  @override
  String readingHistoryCycleTemplate(Object cycle) {
    return 'الدورة الحسابية رقم $cycle';
  }

  @override
  String get readingHistoryLatestBadge => 'الأحدث';

  @override
  String get readingHistoryMethodOcr => 'مسح ذكي (OCR)';

  @override
  String get readingHistoryMethodManual => 'تسجيل يدوي';

  @override
  String get readingHistoryMethodVoice => 'إدخال صوتي (Voice)';

  @override
  String get readingHistoryMethodSimulator => 'المحاكي';

  @override
  String get readingHistoryCurrentReadingLabel => 'قراءة العداد الحالية';

  @override
  String get readingHistoryNetMonthlyConsumptionLabel => 'صافي الاستهلاك الشهري';

  @override
  String get readingHistoryConsumptionDifferenceLabel => 'فارق الاستهلاك';

  @override
  String get readingHistoryEstimatedCostLabel => 'التكلفة التقديرية:';

  @override
  String get readingHistoryShowDetails => 'عرض التفاصيل الكاملة';

  @override
  String get readingHistoryHideDetails => 'إخفاء التفاصيل الكاملة';

  @override
  String get readingHistoryEditReading => 'تعديل القراءة';

  @override
  String get readingHistoryDeleteReading => 'حذف القراءة';

  @override
  String get readingHistoryPreviousReadingLabel => 'القراءة السابقة المرجعية:';

  @override
  String readingHistoryPreviousReadingValueTemplate(Object value, Object unit, Object date) {
    return '$value $unit ($date)';
  }

  @override
  String get readingHistoryDailyAverageLabel => 'معدل الاستهلاك اليومي:';

  @override
  String readingHistoryDailyAverageTemplate(Object amount, Object unit) {
    return '$amount $unit / يوم';
  }

  @override
  String get readingHistoryFeesLabel => 'رسوم النظافة وخدمة العملاء:';

  @override
  String readingHistoryFeesTemplate(Object amount, Object currency) {
    return '$amount $currency';
  }

  @override
  String get readingHistoryAccuracyLabel => 'مستوى الدقة والموثوقية:';

  @override
  String readingHistoryOcrVerifiedTemplate(Object percent) {
    return '$percent% صورة معتمدة';
  }

  @override
  String get readingHistoryConsumptionEfficiencyLabel => 'كفاءة الاستهلاك مقارنة بالماضي:';

  @override
  String readingHistoryConsumptionDecreaseTemplate(Object percent) {
    return 'انخفاض بنسبة $percent%';
  }

  @override
  String get readingHistorySummerPeakLabel => 'ملاحظة الذروة الصيفية:';

  @override
  String readingHistoryTierTemplate(int tier) {
    return 'الشريحة $tier';
  }

  @override
  String get readingHistoryEditUnavailable => 'تعديل القراءة غير متاح في هذه المرحلة.';

  @override
  String get readingHistoryAddPreviousMonth => 'إضافة قراءة لشهر سابق';

  @override
  String get readingHistoryDeleteUnavailable => 'حذف القراءة غير متاح في هذه المرحلة.';

  @override
  String get analyticsBrandName => 'استهلاك الكهرباء';

  @override
  String get analyticsTitle => 'تحليلات الاستهلاك والأجهزة';

  @override
  String get analyticsSubtitle => 'متابعة دقيقة للأحمال وشرائح الفاتورة المنزلية';

  @override
  String get analyticsOctober2023 => 'أكتوبر 2023';

  @override
  String get analyticsSelectPeriod => 'اختيار الشهر';

  @override
  String get analyticsCurrentTier => 'الوضع الحالي للشريحة';

  @override
  String analyticsTierTemplate(int tier) {
    return 'الشريحة $tier';
  }

  @override
  String get analyticsStableConsumption => 'معدل الاستهلاك مستقر ضمن النطاق المتوقع';

  @override
  String get analyticsEstimatedBalance => 'الرصيد التقديري';

  @override
  String get analyticsCurrencyUnit => 'ج.م';

  @override
  String get analyticsDailyAverage => 'متوسط يومي';

  @override
  String get analyticsKwhUnit => 'ك.و.س';

  @override
  String get analyticsDailyCost => 'التكلفة اليومية';

  @override
  String get analyticsDailyCostUnit => 'ج.م / يوم';

  @override
  String get analyticsEfficiency => 'مؤشر الكفاءة';

  @override
  String get analyticsVeryGood => 'جيد جداً';

  @override
  String get analyticsLoadError => 'تعذر تحميل بيانات التحليلات.';

  @override
  String get retry => 'إعادة المحاولة';

  @override
  String get analyticsChartTitle => 'توزيع الاستهلاك الزمني';

  @override
  String get analyticsChartSubtitle => 'معدلات الاستهلاك خلال الأسبوع الحالي';

  @override
  String get analyticsPeriodDaily => 'يومي';

  @override
  String get analyticsPeriodMonthly => 'شهري';

  @override
  String get analyticsPeriodCompare => 'مقارنة الفترات';

  @override
  String get analyticsMonthlyUnavailable => 'البيانات الشهرية غير متاحة حتى الآن.';

  @override
  String get analyticsCompareUnavailable => 'مقارنة الفترات غير متاحة حتى الآن.';

  @override
  String get analyticsPeakPrefix => 'ذروة الاستهلاك: ';

  @override
  String analyticsPeakSuffixTemplate(Object weekday, Object unit) {
    return '$unit يوم $weekday بسبب تشغيل التكييف لفترة مطولة';
  }

  @override
  String get analyticsLegendPeak => 'ذروة الاستهلاك';

  @override
  String get analyticsLegendModerate => 'استهلاك معتدل';

  @override
  String get analyticsLegendEconomical => 'اقتصادي';

  @override
  String get analyticsNoDailyData => 'لا تتوفر بيانات استهلاك يومية.';

  @override
  String analyticsChartPointTemplate(Object weekday, Object value) {
    return '$weekday: $value ك.و.س';
  }

  @override
  String get analyticsWeekdaySaturday => 'السبت';

  @override
  String get analyticsWeekdaySunday => 'الأحد';

  @override
  String get analyticsWeekdayMonday => 'الاثنين';

  @override
  String get analyticsWeekdayTuesday => 'الثلاثاء';

  @override
  String get analyticsWeekdayWednesday => 'الأربعاء';

  @override
  String get analyticsWeekdayThursday => 'الخميس';

  @override
  String get analyticsWeekdayFriday => 'الجمعة';

  @override
  String get analyticsApplianceDistributionTitle => 'توزيع استهلاك الأجهزة';

  @override
  String get analyticsApplianceDistributionSubtitle => 'الحصة النسبية لكل جهاز من إجمالي الفاتورة';

  @override
  String analyticsActiveDevicesTemplate(int count) {
    return '$count أجهزة نشطة';
  }

  @override
  String get analyticsMonthlyKwhUnit => 'ك.و.س/شهر';

  @override
  String analyticsMonthlyConsumptionTotalTemplate(Object amount, Object unit) {
    return 'إجمالي الاستهلاك الشهري $amount $unit';
  }

  @override
  String analyticsPercentTemplate(Object percent) {
    return '$percent٪';
  }

  @override
  String get analyticsApplianceLivingRoomAc => 'تكييف غرفة المعيشة';

  @override
  String get analyticsApplianceRefrigerator => 'الثلاجة المنزلية';

  @override
  String get analyticsApplianceWaterHeater => 'سخان المياه الكهربائي';

  @override
  String get analyticsApplianceWashingMachine => 'الغسالة الفول أوتوماتيك';

  @override
  String get analyticsApplianceLightingTv => 'إضاءة وشاشات';

  @override
  String get analyticsSavingsTeaserTitle => 'محاكي التوفير';

  @override
  String analyticsSavingsTeaserPrefix(Object hours) {
    return 'قلل تشغيل التكييف بمقدار $hours ساعة يومياً لتوفر ما يصل إلى ';
  }

  @override
  String get analyticsSavingsTeaserSuffix => ' شهرياً مع البقاء في حدود الشريحة الحالية.';

  @override
  String get analyticsSavingsTeaserCta => 'تجربة المحاكي الآن';

  @override
  String get budgetManagementTitle => 'إدارة الميزانية الشهرية';

  @override
  String get budgetManagementSubtitle => 'ضبط حد الإنفاق وتنبيهات الاستهلاك التلقائية';

  @override
  String get budgetInfoTooltip => 'معلومات الميزانية';

  @override
  String get budgetInfoUnavailable => 'معلومات الميزانية غير متاحة بعد.';

  @override
  String get budgetLoadError => 'تعذر تحميل بيانات الميزانية.';

  @override
  String get budgetScenarioNormal => 'طبيعي (<80%)';

  @override
  String get budgetScenarioWarning => 'تحذيري (81%)';

  @override
  String get budgetScenarioCritical => 'حرج (100%+)';

  @override
  String get budgetStatusNormal => 'استهلاك مثالي ومستقر';

  @override
  String get budgetStatusWarning => 'مستوى استهلاك حذر';

  @override
  String get budgetStatusCritical => 'تجاوز حرج للسقف';

  @override
  String get budgetStatusMessageNormal => 'ممتاز: استهلاكك ضمن المعدل الآمن للميزانية!';

  @override
  String get budgetStatusMessageWarning => 'تنبيه: تجاوزت 80% من الميزانية الشهرية المحددة!';

  @override
  String get budgetStatusMessageCritical => 'تحذير حرج: لقد تخطيت سقف الميزانية المحدد!';

  @override
  String budgetConsumedPercent(int percent) {
    return '$percent٪ مستهلك';
  }

  @override
  String get budgetZeroAmount => '0 ج.م';

  @override
  String budgetAmountWithCurrency(Object amount) {
    return '$amount ج.م';
  }

  @override
  String budgetWarningThreshold(Object amount) {
    return 'حد التنبيه ($amount ج.م)';
  }

  @override
  String get budgetMetricCap => 'سقف الميزانية';

  @override
  String get budgetMetricCurrentEstimate => 'التقديري الحالي';

  @override
  String get budgetMetricAvailable => 'المتبقي المتاح';

  @override
  String get budgetMetricOverrun => 'المبلغ المتجاوز';

  @override
  String get budgetCurrencyUnit => 'ج.م';

  @override
  String budgetMetricCurrencyPercent(Object currency, int percent) {
    return '$currency ($percent٪)';
  }

  @override
  String get budgetDailyNoteNormal =>
      'معدل الإنفاق الحالي يوفر لك هامش أمان مالي مريح حتى نهاية الشهر.';

  @override
  String budgetDailyNoteWarning(int days) {
    return 'معدل الصرف اليومي مرتفع: قد تصل إلى سقف الميزانية خلال $days أيام قادمة إذا استمر نفس نسق التشغيل.';
  }

  @override
  String get budgetDailyNoteWarningUnavailable => 'الإنفاق يقترب من سقف الميزانية.';

  @override
  String budgetDailyNoteCritical(Object amount) {
    return 'تم تجاوز الميزانية بمقدار $amount ج.م. قلل تشغيل الأجهزة غير الضرورية.';
  }

  @override
  String get budgetDailyNoteCriticalUnavailable => 'تم تجاوز سقف الميزانية.';

  @override
  String get budgetProjectionTitle => 'التنبؤ بنهاية الدورة';

  @override
  String get budgetProjectionSafeBadge => 'توقع آمن';

  @override
  String get budgetProjectionOverBudgetBadge => 'تجاوز الميزانية';

  @override
  String get budgetProjectionEstimateLabel =>
      'التكلفة التقديرية المتوقعة عند نهاية الدورة الحالية:';

  @override
  String get budgetProjectionWithinBudget => '(في حدود الميزانية)';

  @override
  String budgetProjectionSurplus(Object amount) {
    return 'يوفر فائضاً تقديرياً يبلغ $amount ج.م لميزانيتك';
  }

  @override
  String get budgetSettingsTitle => 'إعدادات الميزانية والتنبيهات';

  @override
  String get budgetActiveCycleBadge => 'دورة نشطة';

  @override
  String get budgetMonthlyCapLabel => 'سقف الميزانية الشهري';

  @override
  String get budgetMaximumSpendingHint => 'الحد الأقصى للإنفاق';

  @override
  String get budgetDecreaseCap => 'خفض سقف الميزانية';

  @override
  String get budgetIncreaseCap => 'زيادة سقف الميزانية';

  @override
  String get budgetCycleStartLabel => 'يوم بداية الدورة الشهرية (قراءة العداد)';

  @override
  String budgetCycleDayTitle(int day) {
    return '$day من كل شهر';
  }

  @override
  String get budgetCycleDayFirstDescription => 'التقويم المالي القياسي';

  @override
  String get budgetCycleDayFifteenthDescription => 'منتصف الشهر الميلادي';

  @override
  String get budgetAlertPreferencesTitle => 'تفضيلات الإشعارات المسبقة';

  @override
  String get budgetAlertPreventiveTitle => 'تنبيه وقائي مبكر (80%)';

  @override
  String get budgetAlertPreventiveDescription =>
      'إشعار عند الاقتراب من السقف لتفادي الشريحة الأعلى';

  @override
  String get budgetAlertBreachTitle => 'تنبيه تجاوز السقف (100%)';

  @override
  String get budgetAlertBreachDescription => 'إشعار عاجل وفوري فور تخطي الحد المالي المرصود';

  @override
  String get budgetSettingsSaveButton => 'حفظ تعديلات الميزانية';

  @override
  String get budgetPreviewSettingsUpdated =>
      'تم تحديث الإعدادات في المعاينة فقط، ولم يتم حفظها بشكل دائم.';

  @override
  String get budgetHouseholdTipTitle => 'نصيحة ترشيد ذكية لدورتك';

  @override
  String budgetHouseholdTipBody(String appliances, int hours, String amount) {
    return 'تقليل تشغيل $appliances بمقدار $hours ساعة يومياً يوفر نحو $amount شهرياً من فاتورتك الإجمالية.';
  }

  @override
  String get budgetHouseholdTipWaterHeater => 'سخان المياه';

  @override
  String get budgetHouseholdTipAirConditioner => 'التكييف';

  @override
  String get budgetHouseholdTipAnd => ' و';

  @override
  String get appliancesScreenTitle => 'إدارة الأجهزة الكهربائية';

  @override
  String get appliancesScreenSubtitle => 'متابعة كفاءة واستهلاك الأجهزة المنزلية';

  @override
  String get appliancesFormAddTitle => 'إضافة جهاز كهربائي جديد';

  @override
  String get appliancesFormEditTitle => 'تعديل الجهاز';

  @override
  String get appliancesFormDescription => 'أدخل تفاصيل الجهاز في الحقول التالية.';

  @override
  String get appliancesNameLabel => 'اسم الجهاز';

  @override
  String get appliancesNameHint => 'مثال: ميكروويف، مروحة سقف';

  @override
  String get appliancesCategoryLabel => 'فئة الجهاز';

  @override
  String get appliancesPowerLabel => 'قدرة الجهاز (واط)';

  @override
  String get appliancesPowerHint => '٨٠٠';

  @override
  String get appliancesHoursLabel => 'ساعات التشغيل يوميًا';

  @override
  String get appliancesHoursHint => '٤';

  @override
  String get appliancesDaysLabel => 'أيام التشغيل شهريًا';

  @override
  String get appliancesDaysHint => '٣٠';

  @override
  String get appliancesFormRequired => 'هذا الحقل مطلوب.';

  @override
  String get appliancesPowerValidation => 'أدخل قيمة من ١ إلى ١٠٬٠٠٠ واط.';

  @override
  String get appliancesHoursValidation => 'أدخل عددًا من ٠ إلى ٢٤ ساعة.';

  @override
  String get appliancesDaysValidation => 'أدخل عددًا صحيحًا من ١ إلى ٣١ يومًا.';

  @override
  String get appliancesFormSave => 'حفظ الجهاز';

  @override
  String get appliancesFormCancel => 'إلغاء';

  @override
  String get appliancesDraftReadyFeedback => 'بيانات الجهاز جاهزة. الحفظ غير متاح بعد.';

  @override
  String get appliancesBack => 'رجوع';

  @override
  String get appliancesAddShort => 'إضافة';

  @override
  String get appliancesAddButton => 'إضافة جهاز كهربائي جديد';

  @override
  String appliancesActiveCount(int count) {
    return '$count أجهزة مسجلة ونشطة';
  }

  @override
  String appliancesEfficiencyPercent(int percent) {
    return 'كفاءة الاستهلاك $percent%';
  }

  @override
  String get appliancesMonthlyConsumptionLabel => 'إجمالي الاستهلاك الشهري';

  @override
  String appliancesEstimatedCostTier(int tier) {
    return 'التكلفة التقديرية (الشريحة $tier)';
  }

  @override
  String get appliancesKwhPerMonth => 'ك.و.س/شهر';

  @override
  String get appliancesEgpUnit => 'ج.م';

  @override
  String appliancesLargestConsumer(String name, int percent) {
    return 'أكبر مستهلك: $name ($percent%)';
  }

  @override
  String get appliancesAnalyzeTiers => 'تحليل الشرائح';

  @override
  String appliancesFilterAll(int count) {
    return 'الكل ($count)';
  }

  @override
  String appliancesFilterCooling(int count) {
    return 'التبريد والتكييف ($count)';
  }

  @override
  String get appliancesFilterCoolingLabel => 'التبريد والتكييف';

  @override
  String get appliancesFilterKitchenCooking => 'المطبخ والطهي';

  @override
  String get appliancesFilterWaterLaundry => 'المياه والغسيل';

  @override
  String get appliancesCategoryCooling => 'التبريد والتكييف';

  @override
  String get appliancesCategoryHeating => 'التدفئة';

  @override
  String get appliancesCategoryRefrigeration => 'التبريد';

  @override
  String get appliancesCategoryLighting => 'الإضاءة';

  @override
  String get appliancesCategoryEntertainment => 'الترفيه';

  @override
  String get appliancesCategoryCooking => 'الطهي';

  @override
  String get appliancesCategoryWaterPumps => 'مضخات المياه';

  @override
  String get appliancesCategoryOther => 'أخرى';

  @override
  String get appliancesNameLivingRoomAc => 'تكييف غرفة المعيشة';

  @override
  String get appliancesNameRefrigerator => 'ثلاجة المنزل 18 قدم';

  @override
  String get appliancesNameWaterHeater => 'سخان المياه الكهربائي';

  @override
  String get appliancesNameWashingMachine => 'الغسالة الفول أوتوماتيك';

  @override
  String get appliancesNameLightingAndTv => 'إضاءة وشاشات ذكية';

  @override
  String get appliancesSpecificationAc => '1.5 حصان';

  @override
  String get appliancesSpecificationRefrigerator => 'نوفروست موفرة للطاقة';

  @override
  String get appliancesSpecificationWaterHeater => 'سعة 50 لتر';

  @override
  String get appliancesSpecificationWashingMachine => 'حمولة 7 كجم';

  @override
  String get appliancesSpecificationLightingAndTv => 'إضاءة LED ذكية + شاشة 55 بوصة';

  @override
  String get appliancesUsageAc => '8 ساعات يومياً (240 ساعة شهرياً)';

  @override
  String get appliancesUsageRefrigerator => 'تعمل باستمرار (24 ساعة بنظام التبادل)';

  @override
  String get appliancesUsageWaterHeater => 'ساعتان يومياً (مؤقت تشغيل)';

  @override
  String get appliancesUsageWashingMachine => '4 دورات أسبوعياً (ساعتان للدورة)';

  @override
  String get appliancesUsageLightingAndTv => '6 ساعات يومياً';

  @override
  String appliancesEfficiencyLabel(String label) {
    return 'كفاءة $label';
  }

  @override
  String appliancesPowerWatts(String power) {
    return '$power واط';
  }

  @override
  String appliancesMonthlyUsage(String amount) {
    return '$amount ك.و.س/شهر';
  }

  @override
  String appliancesMonthlyCost(String amount) {
    return '$amount ج.م/شهر';
  }

  @override
  String get appliancesStatusActive => 'نشط';

  @override
  String get appliancesWaterHeaterWarning => 'استهلاك مرتفع شتاءً';

  @override
  String get appliancesEditTooltip => 'تعديل الجهاز';

  @override
  String get appliancesDeleteTooltip => 'حذف الجهاز';

  @override
  String get appliancesEmptyTitle => 'لا توجد أجهزة مسجلة';

  @override
  String get appliancesEmptyDescription => 'أضف جهازاً لعرض استهلاكه الشهري التقديري.';

  @override
  String get appliancesLoadError => 'تعذر تحميل الأجهزة. حاول مرة أخرى لاحقاً.';

  @override
  String get settingsTitle => 'الإعدادات';

  @override
  String get settingsSubtitle => 'تخصيص الحساب وتفضيلات التطبيق';

  @override
  String get settingsNotificationsAction => 'الإشعارات';

  @override
  String get settingsProfileVerified => 'حساب شخصي موثق';

  @override
  String get settingsEditProfile => 'تعديل الملف الشخصي';

  @override
  String get settingsDefaultMeterLabel => 'العداد الافتراضي';

  @override
  String get settingsDefaultMeterName => 'عداد الشقة الرئيسي';

  @override
  String get settingsBillingSystemLabel => 'نظام الفاتورة';

  @override
  String get settingsBillingSystemValue => 'دفع شهري مؤجل';

  @override
  String get settingsAccountPreferencesTitle => 'تفضيلات الحساب والبيانات';

  @override
  String get settingsLinkedMeters => 'إدارة العدادات المرتبطة';

  @override
  String settingsMeterSummary(String meterNumber) {
    return 'عداد الشقة الرئيسي - $meterNumber';
  }

  @override
  String get settingsActiveMeter => 'عداد نشط';

  @override
  String get settingsTariffTitle => 'تعريفة وشرائح الكهرباء';

  @override
  String settingsTariffSummary(String period) {
    return 'التعريفة المنزلية الرسمية $period';
  }

  @override
  String settingsTariffTier(int tier) {
    return 'الشريحة $tier';
  }

  @override
  String get settingsAppearanceLanguageTitle => 'المظهر واللغة';

  @override
  String get settingsAppearanceMode => 'وضع المظهر';

  @override
  String get settingsLightModeActive => 'الوضع الفاتح نشط';

  @override
  String get settingsAppearanceLight => 'فاتح';

  @override
  String get settingsAppearanceDark => 'داكن';

  @override
  String get settingsAppearanceSystem => 'تلقائي';

  @override
  String get settingsLanguageLabel => 'لغة التطبيق';

  @override
  String get settingsLanguageDescription => 'واجهة النظام كاملة';

  @override
  String get settingsLanguageArabicEgypt => 'العربية (مصر)';

  @override
  String get settingsLanguageEnglishUs => 'الإنجليزية (الولايات المتحدة)';

  @override
  String get settingsCurrencyDigitsTitle => 'تنسيق العملة والأرقام';

  @override
  String get settingsCurrencyDigitsValue => 'الجنيه المصري (ج.م) - أرقام عربية غربية';

  @override
  String get settingsNotificationsTitle => 'الإشعارات والتنبيهات الذكية';

  @override
  String get settingsBudgetAlertTitle => 'تنبيهات تجاوز الميزانية';

  @override
  String get settingsBudgetAlertDescription => 'إشعار عند بلوغ 80% و 100% من الحد المحدد';

  @override
  String get settingsReadingReminderTitle => 'تذكير تسجيل القراءة الشهرية';

  @override
  String get settingsReadingReminderDescription => 'تنبيه دوري يوم 15 من كل شهر ميلادي';

  @override
  String get settingsTariffAlertsTitle => 'إشعارات الشرائح والترشيد';

  @override
  String get settingsTariffAlertsDescription => 'تنبيه عند اقتراب القفز لشريحة أعلى';

  @override
  String get settingsAboutTitle => 'عن التطبيق والدعم القانوني';

  @override
  String get settingsDisclaimerTitle => 'إخلاء مسؤولية رسمي:';

  @override
  String get settingsDisclaimerBody =>
      'هذا التطبيق أداة حسابية استرشادية مستقلة لمساعدة المستهلك، ولا يتبع رسمياً الشركة القابضة لكهرباء مصر أو مرفق الكهرباء (جهاز تنظيم مرفق الكهرباء وحماية المستهلك).';

  @override
  String get settingsPrivacyTerms => 'سياسة الخصوصية وشروط الاستخدام';

  @override
  String get settingsHelpSupport => 'المساعدة والدعم الفني';

  @override
  String get settingsHelpSupportDescription => 'الأسئلة الشائعة، التواصل مع فريق العمل';

  @override
  String get settingsLogout => 'تسجيل الخروج';

  @override
  String get settingsDeleteAccount => 'حذف الحساب والبيانات المسجلة نهائياً';

  @override
  String get settingsDarkModeActive => 'الوضع الداكن نشط';

  @override
  String get settingsSystemModeActive => 'يتبع مظهر الجهاز';

  @override
  String get settingsLoadError => 'تعذر تحميل بيانات الإعدادات. حاول مرة أخرى لاحقاً.';

  @override
  String get tariffManagementTitle => 'الإعدادات';

  @override
  String get tariffManagementSubtitle => 'تخصيص الحساب وتفضيلات التطبيق';

  @override
  String get tariffManagementNotificationsTooltip => 'الإشعارات';

  @override
  String get tariffManagementDisclaimerTitle => 'تنبيه هام وإخلاء مسؤولية';

  @override
  String get tariffManagementDisclaimerBody =>
      'يقدم النظام أسعاراً استرشادية ونموذجاً قابلاً للتخصيص لأغراض الحساب والرقابة الشخصية، ولا يمثل تعريفة حكومية رسمية ملزمة.';

  @override
  String get tariffManagementActiveModel => 'نشطة ومطبقة افتراضياً';

  @override
  String get tariffManagementModelTitle => 'التعريفة الاسترشادية للاستهلاك المنزلي';

  @override
  String get tariffManagementModelSubtitle => '(نموذج تصاعدي قابل للتعديل ومخصص للتقدير الذاتي)';

  @override
  String get tariffManagementEffectiveDateLabel => 'تاريخ بدء السريان';

  @override
  String get tariffManagementCalculationMethodLabel => 'طريقة الحساب';

  @override
  String get tariffManagementCalculationMethodValue => 'تصاعدي (7 شرائح)';

  @override
  String get tariffManagementCurrentUsage => 'موقع استهلاكك التقديري الراهن:';

  @override
  String tariffManagementCurrentTierTemplate(Object tier, Object consumption) {
    return 'الشريحة $tier ($consumption ك.و.س)';
  }

  @override
  String get tariffManagementUsageZero => '0 ك.و.س';

  @override
  String get tariffManagementUsageHigh => '+650 ك.و.س';

  @override
  String get tariffManagementUsageCurrentMarker => 'أنت هنا';

  @override
  String get tariffManagementTiersTitle => 'هيكل وتفاصيل الشرائح التصاعدية';

  @override
  String tariffManagementTierCountTemplate(int count) {
    return '$count مستويات احتساب';
  }

  @override
  String get tariffManagementTierOne => 'الشريحة الأولى';

  @override
  String get tariffManagementTierTwo => 'الشريحة الثانية';

  @override
  String get tariffManagementTierThree => 'الشريحة الثالثة';

  @override
  String get tariffManagementTierFour => 'الشريحة الرابعة';

  @override
  String get tariffManagementTierFive => 'الشريحة الخامسة';

  @override
  String get tariffManagementTierSixAndSeven => 'الشريحة السادسة والسابعة';

  @override
  String tariffManagementRangeTemplate(Object start, Object end) {
    return 'من $start إلى $end ك.و.س';
  }

  @override
  String get tariffManagementAboveRange => 'أكثر من 650 ك.و.س (كثيف الاستهلاك)';

  @override
  String get tariffManagementCurrencyUnit => 'ج.م';

  @override
  String get tariffManagementPerKwh => 'لكل ك.و.س';

  @override
  String get tariffManagementCurrentRange => 'النطاق الحالي';

  @override
  String get tariffManagementActionsTitle => 'خيارات التعديل والتخصيص';

  @override
  String get tariffManagementEditTiers => 'تعديل قيم الشرائح والأسعار الحالية';

  @override
  String get tariffManagementNewModel => 'إنشاء نموذج تعريفة استرشادية جديدة';

  @override
  String get tariffManagementHistoryTitle => 'سجل إصدارات التعريفة السابقة';

  @override
  String get tariffManagementHistorySubtitle => 'للعمليات الحسابية التاريخية';

  @override
  String get tariffManagementHistoryBody =>
      'الاحتفاظ بالإصدارات يضمن دقة إعادة احتساب الفواتير السابقة وفق أسعار فترتها دون التأثير على القراءات المسجلة.';

  @override
  String tariffManagementReferenceVersionTemplate(Object start, Object end) {
    return 'إصدار استرشادي ($start - $end)';
  }

  @override
  String tariffManagementReferenceDetailsTemplate(int count, Object minimum, Object maximum) {
    return '$count شرائح • متوسط $minimum - $maximum ج.م';
  }

  @override
  String tariffManagementPersonalVersionTemplate(int year) {
    return 'إصدار تجريبي شخصي ($year)';
  }

  @override
  String tariffManagementPersonalDetailsTemplate(int count) {
    return '$count شرائح مبسطة • مخصص';
  }

  @override
  String get tariffManagementViewAction => 'عرض';

  @override
  String get tariffManagementEditTierFour => 'تعديل تعرفة الشريحة الرابعة';

  @override
  String get tariffManagementEditorDescription =>
      'يمكنك تخصيص سعر الكيلوواط/ساعة بما يناسب تسعيرتك المحلية أو حساباتك التقديرية.';

  @override
  String get tariffManagementPriceField => 'سعر الكيلوواط/ساعة (ج.م)';

  @override
  String get tariffManagementUpperLimitField => 'الحد الأعلى لاستهلاك الشريحة (ك.و.س)';

  @override
  String get tariffManagementDecreasePrice => 'خفض السعر';

  @override
  String get tariffManagementIncreasePrice => 'زيادة السعر';

  @override
  String get tariffManagementSave => 'حفظ التغييرات';

  @override
  String get tariffManagementCancel => 'إلغاء';

  @override
  String get tariffManagementActionUnavailable =>
      'هذا الإجراء غير متاح في النسخة التجريبية حالياً.';
}

/// The translations for Arabic, as used in Egypt (`ar_EG`).
class AppLocalizationsArEg extends AppLocalizationsAr {
  AppLocalizationsArEg() : super('ar_EG');

  @override
  String get appTitle => 'حاسبة استهلاك الكهرباء';

  @override
  String get showPassword => 'إظهار كلمة المرور';

  @override
  String get hidePassword => 'إخفاء كلمة المرور';

  @override
  String get loading => 'جارٍ التحميل';

  @override
  String get invalidNumber => 'أدخل رقمًا صحيحًا';

  @override
  String get onboardingSkip => 'تخطي';

  @override
  String get commonBack => 'رجوع';

  @override
  String get onboardingOcrStatus => 'الماسح الضوئي الذكي (OCR)';

  @override
  String get onboardingAccuracy => 'دقة 99.8%';

  @override
  String get onboardingCurrentMeter => 'العداد الرقمي الحالي';

  @override
  String get onboardingAutoRecognition => 'التعرف التلقائي على الأرقام';

  @override
  String get onboardingCaptured => 'تم الالتقاط';

  @override
  String get onboardingTierInstant => 'حساب الشريحة فوري';

  @override
  String onboardingTierExampleTemplate(Object limit) {
    return 'مثال توضيحي: الشريحة الرابعة (حتى $limit ك.و.س)';
  }

  @override
  String get onboardingSampleTariffDisclaimer =>
      'تعريفة استرشادية — يلزم التحقق من جداول EgyptERA الرسمية';

  @override
  String get onboardingTrackTitle => 'سجّل قراءات عدادك بسهولة ودقة';

  @override
  String get onboardingTrackDescription =>
      'سواء بالتقاط صورة عبر الكاميرا (OCR)، أو الإدخال الصوتي، أو التسجيل اليدوي. تخلص من تراكم الفواتير والتقديرات الجزافية.';

  @override
  String get onboardingCameraFeatureTitle => 'مسح ذكي بالكاميرا عبر الذكاء الاصطناعي';

  @override
  String get onboardingCameraFeatureDescription =>
      'التقاط فوري لعداد القرص الميكانيكي أو الشاشة الرقمية';

  @override
  String get onboardingVoiceFeatureTitle => 'إمكانية الإملاء الصوتي السريع للأرقام';

  @override
  String get onboardingVoiceFeatureDescription => 'تحدث بالأرقام مباشرة دون الحاجة للكتابة اليدوية';

  @override
  String get onboardingAlertFeatureTitle => 'تنبيه تلقائي في حال وجود قراءة غير منطقية';

  @override
  String get onboardingAlertFeatureDescription =>
      'مقارنة نمط الاستهلاك وتفادي القفز غير المبرر للشرائح';

  @override
  String get onboardingAccuracyLabel => 'دقة المحاسبة';

  @override
  String get onboardingNext => 'التالي';

  @override
  String onboardingStepCount(int current, int total) {
    return 'خطوة $current من $total';
  }

  @override
  String get onboardingPrevious => 'السابق';

  @override
  String get onboardingBillTitle => 'حساب دقيق وفق شرائح الكهرباء المصرية';

  @override
  String get onboardingBillDescription =>
      'احسب تكلفتك المقدرة بنظام الشرائح التصاعدية المعمول به في مصر، وتعرف على الشريحة المستهدفة قبل صدور الفاتورة.';

  @override
  String get onboardingBillIllustrativeDisclaimer =>
      'قيم توضيحية فقط — لا تمثل تعريفة رسمية أو حسابًا فعليًا للفاتورة.';

  @override
  String get onboardingBillTargetTier => 'الشريحة الحالية المستهدفة';

  @override
  String get onboardingBillActive => 'نشطة الآن';

  @override
  String get onboardingBillEstimatedValue => 'القيمة المقدرة للاستهلاك';

  @override
  String get onboardingBillCurrency => 'ج.م';

  @override
  String get onboardingBillEquivalentBalance => 'الرصيد المكافئ';

  @override
  String get onboardingBillUsageUnit => 'ك.و.س';

  @override
  String get onboardingBillSafetyIndicator => 'مؤشر أمان الشريحة';

  @override
  String get onboardingBillFeesTitle => 'احتساب شامل لكل الرسوم الإضافية';

  @override
  String get onboardingBillFeesDescription =>
      'دعم كامل لحساب الرسوم وخدمة العملاء والدمغات الحكومية طبقًا لآخر التحديثات الرسمية.';

  @override
  String get onboardingBillProximityTitle => 'مؤشر استباقي لتغير الشريحة';

  @override
  String get onboardingBillProximityDescription =>
      'مؤشر ذكي يوضح قرب انتقالك لشريحة أعلى وأغلى سعرًا لتفادي الحساب بأثر رجعي.';

  @override
  String get onboardingBillSavingsTitle => 'إرشادات توفير مخصصة';

  @override
  String get onboardingBillSavingsDescription =>
      'نصائح لتفادي القفز للشريحة التالية بناءً على مواعيد تشغيل الأجهزة الأعلى استهلاكًا.';

  @override
  String get onboardingBrandShort => 'استهلاك الكهرباء';

  @override
  String get onboardingBudgetMonthly => 'الميزانية الشهرية المقدرة';

  @override
  String get onboardingBudgetRemaining => 'الرصيد المتبقي';

  @override
  String get onboardingBudgetCurrency => 'ج.م';

  @override
  String get onboardingApplianceAirConditioner => 'تكييف';

  @override
  String get onboardingApplianceWaterHeater => 'سخان';

  @override
  String get onboardingApplianceRefrigerator => 'ثلاجة';

  @override
  String onboardingApplianceAmount(Object amount, Object currency) {
    return '$amount $currency';
  }

  @override
  String get onboardingBudgetTitle => 'راقب ميزانيتك وتحكّم باستهلاك أجهزتك';

  @override
  String get onboardingBudgetDescription =>
      'حدد سقفًا لمصاريف الكهرباء الشهرية وتلقَّ تنبيهات مبكرة عند استهلاك 80%، واكتشف الأجهزة الأكثر سحبًا للطاقة في منزلك بدقة.';

  @override
  String get onboardingBudgetAlerts =>
      'تنبيهات استباقية قبل نفاد الرصيد أو الانتقال إلى شريحة أعلى';

  @override
  String get onboardingBudgetSimulator =>
      'محاكي سيناريوهات التشغيل لتخفيض ساعات عمل التكييف شهريًا';

  @override
  String get onboardingBudgetStartNow => 'ابدأ الآن مجانًا';

  @override
  String get onboardingBudgetDisclaimer =>
      'تقديرات استرشادية لمساعدتك على الترشيد وفقًا لتعريفة الكهرباء المصرية الرسمية';

  @override
  String get welcomeSubtitle => 'مساعدك الذكي لإدارة ومتابعة فواتيرك المنزلية';

  @override
  String get welcomeLoginTitle => 'تسجيل الدخول';

  @override
  String get welcomeLoginGreeting => 'أهلًا بك مجددًا، أدخل بياناتك للمتابعة';

  @override
  String get welcomeIdentifierLabel => 'البريد الإلكتروني أو رقم الهاتف';

  @override
  String get welcomeIdentifierHint => 'name@example.com';

  @override
  String get welcomePasswordLabel => 'كلمة المرور';

  @override
  String get welcomePasswordHint => '••••••••';

  @override
  String get welcomeRememberMe => 'تذكرني';

  @override
  String get welcomeForgotPassword => 'نسيت كلمة المرور؟';

  @override
  String get welcomeContinueDivider => 'أو المتابعة كزائر';

  @override
  String get welcomeGuest => 'الدخول كضيف وتجربة الحاسبة مباشرة';

  @override
  String get welcomeNoAccount => 'ليس لديك حساب؟';

  @override
  String get welcomeCreateAccount => 'إنشاء حساب جديد';

  @override
  String get welcomePrivacy => 'جميع بيانات العدادات تخزن محليًا وتخضع لسياسة الخصوصية المصرية';

  @override
  String get createAccountTitle => 'أنشئ حسابك';

  @override
  String get createAccountFullNameLabel => 'الاسم بالكامل';

  @override
  String get createAccountFullNameHint => 'أدخل اسمك بالكامل';

  @override
  String get createAccountEmailLabel => 'البريد الإلكتروني';

  @override
  String get createAccountEmailHint => 'name@example.com';

  @override
  String get createAccountPhoneLabel => 'رقم الهاتف';

  @override
  String get createAccountPhoneHint => '+20 10 1234 5678';

  @override
  String get createAccountPasswordHint => 'أنشئ كلمة مرور';

  @override
  String get createAccountConfirmPasswordLabel => 'تأكيد كلمة المرور';

  @override
  String get createAccountConfirmPasswordHint => 'أعد إدخال كلمة المرور';

  @override
  String get createAccountButton => 'إنشاء حساب';

  @override
  String get createAccountBackToLogin => 'العودة إلى تسجيل الدخول';

  @override
  String get homeBrand => 'استهلاك الكهرباء';

  @override
  String get homeGovernment => 'الجمهورية المصرية';

  @override
  String get homeNotifications => 'الإشعارات';

  @override
  String get homeDisclaimerTitle => 'تنبيه:';

  @override
  String get homeDisclaimer =>
      'تقديرات استرشادية للمتابعة الشخصية وحساب الشرائح وليست فاتورة رسمية صادرة عن وزارة الكهرباء.';

  @override
  String get homeGreeting => 'مرحباً، أحمد مصطفى';

  @override
  String get homeGreetingDate => 'الأحد، 15 أكتوبر 2023';

  @override
  String get homeAvatarInitials => 'أ م';

  @override
  String get homeSmartMeter => 'العداد الذكي';

  @override
  String get homeCurrentConsumption => 'استهلاك الشهر الحالي';

  @override
  String homeCurrentTierTemplate(Object start, Object end) {
    return 'الشريحة الرابعة ($start–$end ك.و.س)';
  }

  @override
  String get homeTotalEnergy => 'إجمالي الطاقة المستهلكة';

  @override
  String get homeEstimatedBill => 'الفاتورة التقديرية';

  @override
  String get homeEnergyUnit => 'ك.و.س';

  @override
  String get homeCurrency => 'ج.م';

  @override
  String get homeMonthlyBudget => 'الميزانية الشهرية';

  @override
  String get homeBudgetWarning => 'تنبيه: تجاوزت 80%';

  @override
  String get homeBudgetSpent => 'المستهلك';

  @override
  String get homeBudgetLimit => 'الحد الأقصى';

  @override
  String get homeBudgetRemaining => 'المتبقي من الميزانية هذا الشهر:';

  @override
  String get homeQuickActions => 'الإجراءات السريعة';

  @override
  String get homeMore => 'المزيد';

  @override
  String get homeActionRecordReading => 'تسجيل قراءة';

  @override
  String get homeActionScanMeter => 'مسح العداد';

  @override
  String get homeActionVoiceEntry => 'تسجيل صوتي';

  @override
  String get homeActionCalculateBill => 'حساب الفاتورة';

  @override
  String get homeConsumptionRate => 'معدل الاستهلاك';

  @override
  String get homeLastSevenDays => 'آخر 7 أيام (ك.و.س)';

  @override
  String get homeDaily => 'يومي';

  @override
  String get homeWeekly => 'أسبوعي';

  @override
  String get homeMonthly => 'شهري';

  @override
  String get homeSaturday => 'السبت';

  @override
  String get homeSunday => 'الأحد';

  @override
  String get homeMonday => 'الإثنين';

  @override
  String get homeTuesday => 'الثلاثاء';

  @override
  String get homeWednesday => 'الأربعاء';

  @override
  String get homeThursday => 'الخميس';

  @override
  String get homeToday => 'اليوم';

  @override
  String get homeTopAppliances => 'الأجهزة الأكثر استهلاكاً';

  @override
  String get homeDetails => 'التفاصيل';

  @override
  String get homeAirConditioner => 'التكييف (غرفة المعيشة)';

  @override
  String get homeAirConditionerUsage => 'متوسط 7 ساعات يومياً';

  @override
  String get homeRefrigerator => 'الثلاجة 18 قدم';

  @override
  String get homeRefrigeratorUsage => 'تعمل باستمرار';

  @override
  String get homeWaterHeater => 'سخان المياه الكهربائي';

  @override
  String get homeWaterHeaterUsage => '2.5 ساعة يومياً';

  @override
  String get homeLastReading => 'آخر قراءة مسجلة في العداد';

  @override
  String get homeReadingDate => '12 أكتوبر';

  @override
  String get homeNavHome => 'الرئيسية';

  @override
  String get homeNavReadings => 'القراءات';

  @override
  String get homeNavAnalytics => 'التحليلات';

  @override
  String get homeNavAppliances => 'الأجهزة';

  @override
  String get homeNavSettings => 'الإعدادات';

  @override
  String onboardingBillTierRangeTemplate(Object tier, Object start, Object end) {
    return 'الشريحة $tier ($start–$end ك.و.س)';
  }

  @override
  String onboardingBillTierLabelTemplate(Object tier) {
    return 'شريحة $tier';
  }

  @override
  String onboardingBillTierRateTemplate(Object rate) {
    return '$rate ق';
  }

  @override
  String onboardingBillPaisaRateTemplate(Object rate) {
    return '$rate قرش/ك.و.س';
  }

  @override
  String onboardingBillRemainingTemplate(Object amount, Object tier) {
    return 'باقي $amount ك.و.س قبل الشريحة $tier';
  }

  @override
  String onboardingBillThresholdTemplate(Object amount) {
    return '$amount ك.و';
  }

  @override
  String onboardingBillCapacityTemplate(Object percent) {
    return '$percent من سعة الشريحة';
  }

  @override
  String onboardingBudgetConsumedTemplate(Object percent) {
    return 'تم استهلاك $percent';
  }

  @override
  String onboardingBudgetCapTemplate(Object amount, Object currency) {
    return 'سقف الميزانية: $amount $currency';
  }

  @override
  String onboardingBudgetSavingsTemplate(Object amount, Object currency) {
    return 'وفّر حتى $amount $currency هذا الشهر';
  }

  @override
  String homeComparedPreviousTemplate(Object change) {
    return '$change مقارنة بالشهر السابق';
  }

  @override
  String homeDaysRemainingTemplate(Object days) {
    return 'متبقي $days يوم على الإغلاق';
  }

  @override
  String get readingsBack => 'الرجوع';

  @override
  String get readingsTitle => 'تسجيل قراءة جديدة';

  @override
  String get readingsActiveMeterLabel => 'العداد النشط:';

  @override
  String get readingsActiveMeterName => 'عداد الشقة الرئيسي';

  @override
  String get readingsNotificationsHelp => 'الإشعارات والمساعدة';

  @override
  String get readingsMethodManual => 'يدوي';

  @override
  String get readingsMethodCamera => 'مسح بالكاميرا';

  @override
  String get readingsMethodVoice => 'إدخال صوتي';

  @override
  String get readingsManualInputLabel => 'أدخل قراءة العداد';

  @override
  String get readingsManualInputHint => 'أدخل القراءة بالكيلوواط ساعة؛ تُقبل الكسور العشرية';

  @override
  String get readingsManualInputRequired => 'يرجى إدخال قراءة العداد.';

  @override
  String get readingsManualInputConfirm => 'اعتماد القراءة';

  @override
  String get readingsDetectedMeterScreen => 'شاشة العداد المكتشفة';

  @override
  String get readingsFlash => 'الفلاش';

  @override
  String get readingsRetake => 'إعادة التقاط';

  @override
  String readingsOcrSuccess(int accuracy) {
    return 'تم اكتشاف القراءة بنجاح (دقة $accuracy%)';
  }

  @override
  String readingsOcrVersion(String version) {
    return 'OCR v$version';
  }

  @override
  String get readingsCurrentReading => 'القراءة الحالية المعتمدة';

  @override
  String get readingsEditableManually => 'قابلة للتعديل اليدوي';

  @override
  String get readingsEnergyUnitParenthetical => '(kWh)';

  @override
  String readingsPreviousReadingTemplate(String date) {
    return 'القراءة السابقة ($date):';
  }

  @override
  String get readingsConsumptionDifference => 'فارق الاستهلاك الصافي:';

  @override
  String readingsTierTemplate(String tier) {
    return '(الشريحة $tier)';
  }

  @override
  String get readingsVerificationStatus => 'القراءة صحيحة ومتسقة مع معدل استهلاكك الطبيعي';

  @override
  String get readingsDateTimeLabel => 'تاريخ وتوقيت التسجيل';

  @override
  String get readingsSelectDate => 'اختيار تاريخ القراءة';

  @override
  String get readingsSelectTime => 'اختيار وقت القراءة';

  @override
  String get readingsNotesLabel => 'ملاحظات إضافية (اختياري)';

  @override
  String get readingsNotesHint => 'أضف ملاحظة حول القراءة...';

  @override
  String get readingsSampleNotes => 'قراءة دورية لمنتصف الشهر';

  @override
  String get readingsVoiceInvitation => 'أو اضغط وتحدث لتسجيل القراءة:';

  @override
  String get readingsVoiceSamplePhrase => '\"أربعة عشر ألف وثمانمائة واثنان وتسعون\"';

  @override
  String get readingsSafetyWarning =>
      'لا يتم اعتماد القراءة المستخرجة آلياً دون مراجعتك وتأكيدك اليدوي للحفاظ على دقة حسابات الشرائح والتكلفة الشهرية.';

  @override
  String get readingsReviewConfirm => 'مراجعة وتأكيد القراءة';

  @override
  String get readingsConfirmationPreviewMessage => 'هذه معاينة فقط؛ لم يتم حفظ القراءة.';

  @override
  String get readingsVoiceTitle => 'إدخال القراءة صوتياً';

  @override
  String get readingsVoicePrompt => 'تحدث بقراءة العداد بعد الضغط على الميكروفون.';

  @override
  String get readingsVoiceInitializing => 'جارٍ تجهيز التعرف على الكلام…';

  @override
  String get readingsVoiceUnavailable => 'التعرف على الكلام غير متاح على هذا الجهاز.';

  @override
  String get readingsVoicePermissionDenied =>
      'تم رفض إذن الميكروفون أو التعرف على الكلام. اسمح بالوصول من الإعدادات ثم حاول مرة أخرى.';

  @override
  String get readingsVoiceError => 'حدث خطأ أثناء التعرف على الكلام. حاول مرة أخرى.';

  @override
  String get readingsVoiceNoNumberDetected =>
      'لم يتم العثور على قراءة للعداد. حاول نطق القراءة مرة أخرى.';

  @override
  String get readingsVoiceMultipleNumbersDetected =>
      'تم التعرف على أكثر من رقم. يُرجى نطق قراءة واحدة للعداد.';

  @override
  String get readingsVoiceInvalidDecimal => 'القراءة العشرية غير واضحة. حاول مرة أخرى.';

  @override
  String get readingsVoiceInvalidNumber =>
      'القراءة التي تم التعرف عليها ليست رقمًا صالحًا. حاول مرة أخرى.';

  @override
  String get readingsVoiceStart => 'ابدأ الاستماع';

  @override
  String get readingsVoiceStop => 'إيقاف الاستماع';

  @override
  String get readingsVoiceListening => 'جارٍ الاستماع… تحدث الآن.';

  @override
  String get readingsVoiceRecognizedText => 'النص الذي تم التعرف عليه';

  @override
  String get readingsVoiceWaitingForText => 'سيظهر الكلام الذي تقوله هنا.';

  @override
  String readingsVoiceActiveLanguage(String language, String locale) {
    return 'لغة التعرف: $language ($locale)';
  }

  @override
  String get readingsVoiceLanguageArabic => 'العربية';

  @override
  String get readingsVoiceLanguageEnglish => 'الإنجليزية';

  @override
  String get readingsVoiceLanguageSelector => 'لغة التعرف على الكلام';

  @override
  String readingsVoiceLanguageFallback(String requestedLanguage, String activeLanguage) {
    return 'التعرف على الكلام بلغة $requestedLanguage غير متاح. سيتم استخدام $activeLanguage بدلاً منها.';
  }

  @override
  String get readingsVoiceLanguagesUnsupported =>
      'لا توجد لغة عربية أو إنجليزية للتعرف على الكلام مثبتة على هذا الجهاز.';

  @override
  String get readingsVoiceRetry => 'إعادة المحاولة';

  @override
  String get billBreakdownTitle => 'تفاصيل الفاتورة المقدرة';

  @override
  String get billBreakdownBack => 'رجوع';

  @override
  String get billBreakdownExportPdf => 'تصدير ملف PDF';

  @override
  String get billBreakdownShare => 'مشاركة تفاصيل الفاتورة';

  @override
  String get billBreakdownDisclaimerTitle => 'إشعار تنظيمي استرشادي';

  @override
  String get billBreakdownDisclaimerBody =>
      'يقدم التطبيق تقديرات لاستهلاك الكهرباء وتكلفتها لأغراض المتابعة الشخصية فقط، ولا يُعد فاتورة كهرباء رسمية صادرة عن شركة توزيع.';

  @override
  String billBreakdownActiveTierTemplate(int tier) {
    return 'الشريحة $tier (نشطة)';
  }

  @override
  String billBreakdownBillingPeriodTemplate(Object startDate, Object endDate, int days) {
    return '$startDate – $endDate ($days يومًا)';
  }

  @override
  String get billBreakdownEstimatedTotal => 'إجمالي التكلفة المقدرة';

  @override
  String get billBreakdownConsumptionTotal => 'إجمالي الاستهلاك';

  @override
  String get billBreakdownCalculationModel => 'نموذج الحساب';

  @override
  String get billBreakdownTariffModel => 'تعريفة الاستهلاك المنزلي (تصاعدي)';

  @override
  String get billBreakdownSavingsTitle => 'فرصة توفير ذكية للشريحة';

  @override
  String billBreakdownSavingsDescription(
    int activeTier,
    int reduction,
    int targetTier,
    int savings,
  ) {
    return 'استهلاكك الحالي في الشريحة $activeTier. إذا خفضت $reduction ك.و.س، قد تعود إلى الشريحة $targetTier وتوفر ما يُقدّر بـ $savings ج.م.';
  }

  @override
  String get billBreakdownSavingsEstimateNote => 'قيم توضيحية تقديرية فقط.';

  @override
  String get billBreakdownTariffSectionTitle => 'تفقيط الشرائح التصاعدية';

  @override
  String get billBreakdownFeesTitle => 'الرسوم والمقابل التنظيمي الإضافي';

  @override
  String billBreakdownCustomerServiceFeeForTier(int tier) {
    return 'خدمة العملاء (مقررة للشريحة $tier)';
  }

  @override
  String get billBreakdownMunicipalFees => 'رسوم الدمغات البلدية والنظافة';

  @override
  String billBreakdownConsumptionSubtotalTemplate(int usage) {
    return 'إجمالي استهلاك الطاقة ($usage ك.و.س)';
  }

  @override
  String get billBreakdownPreviousAccumulatedFees => 'دمغات وفروق تراكمية سابقة';

  @override
  String get billBreakdownFinalEstimatedTotal => 'الإجمالي التقديري';

  @override
  String get billBreakdownEditReading => 'تعديل بيانات القراءة';

  @override
  String get billBreakdownSaveToHistory => 'حفظ في السجل';

  @override
  String get billBreakdownHistoryUnavailable => 'حفظ السجل غير متاح حاليًا.';

  @override
  String get billBreakdownTariffSimulationLabel => 'نظام المحاكاة';

  @override
  String get billBreakdownTierOne => 'الشريحة الأولى';

  @override
  String get billBreakdownTierTwo => 'الشريحة الثانية';

  @override
  String get billBreakdownTierThree => 'الشريحة الثالثة';

  @override
  String get billBreakdownTierFour => 'الشريحة الرابعة';

  @override
  String get billBreakdownTierFive => 'الشريحة الخامسة';

  @override
  String billBreakdownTierRangeTemplate(Object start, Object end) {
    return '$start – $end ك.و.س';
  }

  @override
  String billBreakdownTierAllocationRateTemplate(Object allocated, Object rate) {
    return '$allocated ك.و.س × $rate ج.م/ك.و.س';
  }

  @override
  String get billBreakdownTierActiveBadge => 'الشريحة النشطة الحالية';

  @override
  String get billBreakdownTierCompletedStatus => 'مكتملة بالكامل';

  @override
  String billBreakdownTierProgressTemplate(Object allocated, Object capacity) {
    return '$allocated / $capacity ك.و.س';
  }

  @override
  String billBreakdownTierRemainingTemplate(Object amount, int nextTier) {
    return 'متبقي $amount ك.و.س للدخول بالشريحة $nextTier';
  }

  @override
  String get billBreakdownTierUpcomingStatus => 'غير مفعلة في هذه الدورة';

  @override
  String billBreakdownTierUsageTemplate(Object amount) {
    return '$amount ك.و.س';
  }

  @override
  String get readingHistoryTitle => 'سجل القراءات';

  @override
  String get readingHistoryActivityTitle => 'سجل النشاط الدوري';

  @override
  String readingHistoryTotalCountTemplate(int count) {
    return 'إجمالي القراءات المسجلة: $count قراءة';
  }

  @override
  String get readingHistoryUpdatedAutomatically => 'محدّث تلقائياً';

  @override
  String get readingHistoryNextRecommendedReading => 'موعد القراءة القادمة الموصى به';

  @override
  String readingHistoryDaysRemainingTemplate(int days) {
    return 'متبقي $days أيام لتفادي الانتقال التلقائي للشرائح الأعلى';
  }

  @override
  String get readingHistoryMonthJanuary => 'يناير';

  @override
  String get readingHistoryMonthFebruary => 'فبراير';

  @override
  String get readingHistoryMonthMarch => 'مارس';

  @override
  String get readingHistoryMonthApril => 'أبريل';

  @override
  String get readingHistoryMonthMay => 'مايو';

  @override
  String get readingHistoryMonthJune => 'يونيو';

  @override
  String get readingHistoryMonthJuly => 'يوليو';

  @override
  String get readingHistoryMonthAugust => 'أغسطس';

  @override
  String get readingHistoryMonthSeptember => 'سبتمبر';

  @override
  String get readingHistoryMonthOctober => 'أكتوبر';

  @override
  String get readingHistoryMonthNovember => 'نوفمبر';

  @override
  String get readingHistoryMonthDecember => 'ديسمبر';

  @override
  String get readingHistoryFilterTitle => 'تصفية السجل';

  @override
  String get readingHistoryCustomize => 'تخصيص العرض';

  @override
  String readingHistoryAllFilterTemplate(int count) {
    return 'الكل ($count)';
  }

  @override
  String get readingHistoryMeterFilter => 'عداد الشقة الرئيسي';

  @override
  String get readingHistoryPeriodFilter => 'تصفية بالتاريخ (شهر / سنة)';

  @override
  String readingHistorySelectedPeriodTemplate(Object cycle) {
    return 'الدورة: $cycle';
  }

  @override
  String get readingHistoryCustomizeSheetTitle => 'تخصيص فلاتر السجل';

  @override
  String get readingHistoryCustomizeSheetDescription => 'اختر طريقة عرض القراءات المتاحة.';

  @override
  String get readingHistoryCustomizeMeterOption => 'حسب العداد الرئيسي';

  @override
  String get readingHistoryCustomizePeriodOption => 'حسب الشهر والسنة';

  @override
  String get readingHistoryClearFilters => 'مسح عوامل التصفية';

  @override
  String get readingHistorySelectBillingPeriod => 'اختيار دورة الفاتورة';

  @override
  String get readingHistoryNoPeriodsAvailable => 'لا توجد دورات متاحة للتصفية.';

  @override
  String get readingHistoryNoMatchingRecords => 'لا توجد قراءات تطابق عوامل التصفية المحددة.';

  @override
  String get readingHistoryLoading => 'جارٍ تحميل سجل القراءات…';

  @override
  String get readingHistoryLoadError => 'تعذر تحميل سجل القراءات.';

  @override
  String get readingHistoryRetry => 'إعادة المحاولة';

  @override
  String get readingHistorySeriesTitle => 'سلسلة القراءات الدورية';

  @override
  String get readingHistoryDescendingOrder => 'مرتبة تنازلياً';

  @override
  String readingHistoryCycleTemplate(Object cycle) {
    return 'الدورة الحسابية رقم $cycle';
  }

  @override
  String get readingHistoryLatestBadge => 'الأحدث';

  @override
  String get readingHistoryMethodOcr => 'مسح ذكي (OCR)';

  @override
  String get readingHistoryMethodManual => 'تسجيل يدوي';

  @override
  String get readingHistoryMethodVoice => 'إدخال صوتي (Voice)';

  @override
  String get readingHistoryMethodSimulator => 'المحاكي';

  @override
  String get readingHistoryCurrentReadingLabel => 'قراءة العداد الحالية';

  @override
  String get readingHistoryNetMonthlyConsumptionLabel => 'صافي الاستهلاك الشهري';

  @override
  String get readingHistoryConsumptionDifferenceLabel => 'فارق الاستهلاك';

  @override
  String get readingHistoryEstimatedCostLabel => 'التكلفة التقديرية:';

  @override
  String get readingHistoryShowDetails => 'عرض التفاصيل الكاملة';

  @override
  String get readingHistoryHideDetails => 'إخفاء التفاصيل الكاملة';

  @override
  String get readingHistoryEditReading => 'تعديل القراءة';

  @override
  String get readingHistoryDeleteReading => 'حذف القراءة';

  @override
  String get readingHistoryPreviousReadingLabel => 'القراءة السابقة المرجعية:';

  @override
  String readingHistoryPreviousReadingValueTemplate(Object value, Object unit, Object date) {
    return '$value $unit ($date)';
  }

  @override
  String get readingHistoryDailyAverageLabel => 'معدل الاستهلاك اليومي:';

  @override
  String readingHistoryDailyAverageTemplate(Object amount, Object unit) {
    return '$amount $unit / يوم';
  }

  @override
  String get readingHistoryFeesLabel => 'رسوم النظافة وخدمة العملاء:';

  @override
  String readingHistoryFeesTemplate(Object amount, Object currency) {
    return '$amount $currency';
  }

  @override
  String get readingHistoryAccuracyLabel => 'مستوى الدقة والموثوقية:';

  @override
  String readingHistoryOcrVerifiedTemplate(Object percent) {
    return '$percent% صورة معتمدة';
  }

  @override
  String get readingHistoryConsumptionEfficiencyLabel => 'كفاءة الاستهلاك مقارنة بالماضي:';

  @override
  String readingHistoryConsumptionDecreaseTemplate(Object percent) {
    return 'انخفاض بنسبة $percent%';
  }

  @override
  String get readingHistorySummerPeakLabel => 'ملاحظة الذروة الصيفية:';

  @override
  String readingHistoryTierTemplate(int tier) {
    return 'الشريحة $tier';
  }

  @override
  String get readingHistoryEditUnavailable => 'تعديل القراءة غير متاح في هذه المرحلة.';

  @override
  String get readingHistoryAddPreviousMonth => 'إضافة قراءة لشهر سابق';

  @override
  String get readingHistoryDeleteUnavailable => 'حذف القراءة غير متاح في هذه المرحلة.';

  @override
  String get analyticsBrandName => 'استهلاك الكهرباء';

  @override
  String get analyticsTitle => 'تحليلات الاستهلاك والأجهزة';

  @override
  String get analyticsSubtitle => 'متابعة دقيقة للأحمال وشرائح الفاتورة المنزلية';

  @override
  String get analyticsOctober2023 => 'أكتوبر 2023';

  @override
  String get analyticsSelectPeriod => 'اختيار الشهر';

  @override
  String get analyticsCurrentTier => 'الوضع الحالي للشريحة';

  @override
  String analyticsTierTemplate(int tier) {
    return 'الشريحة $tier';
  }

  @override
  String get analyticsStableConsumption => 'معدل الاستهلاك مستقر ضمن النطاق المتوقع';

  @override
  String get analyticsEstimatedBalance => 'الرصيد التقديري';

  @override
  String get analyticsCurrencyUnit => 'ج.م';

  @override
  String get analyticsDailyAverage => 'متوسط يومي';

  @override
  String get analyticsKwhUnit => 'ك.و.س';

  @override
  String get analyticsDailyCost => 'التكلفة اليومية';

  @override
  String get analyticsDailyCostUnit => 'ج.م / يوم';

  @override
  String get analyticsEfficiency => 'مؤشر الكفاءة';

  @override
  String get analyticsVeryGood => 'جيد جداً';

  @override
  String get analyticsLoadError => 'تعذر تحميل بيانات التحليلات.';

  @override
  String get retry => 'إعادة المحاولة';

  @override
  String get analyticsChartTitle => 'توزيع الاستهلاك الزمني';

  @override
  String get analyticsChartSubtitle => 'معدلات الاستهلاك خلال الأسبوع الحالي';

  @override
  String get analyticsPeriodDaily => 'يومي';

  @override
  String get analyticsPeriodMonthly => 'شهري';

  @override
  String get analyticsPeriodCompare => 'مقارنة الفترات';

  @override
  String get analyticsMonthlyUnavailable => 'البيانات الشهرية غير متاحة حتى الآن.';

  @override
  String get analyticsCompareUnavailable => 'مقارنة الفترات غير متاحة حتى الآن.';

  @override
  String get analyticsPeakPrefix => 'ذروة الاستهلاك: ';

  @override
  String analyticsPeakSuffixTemplate(Object weekday, Object unit) {
    return '$unit يوم $weekday بسبب تشغيل التكييف لفترة مطولة';
  }

  @override
  String get analyticsLegendPeak => 'ذروة الاستهلاك';

  @override
  String get analyticsLegendModerate => 'استهلاك معتدل';

  @override
  String get analyticsLegendEconomical => 'اقتصادي';

  @override
  String get analyticsNoDailyData => 'لا تتوفر بيانات استهلاك يومية.';

  @override
  String analyticsChartPointTemplate(Object weekday, Object value) {
    return '$weekday: $value ك.و.س';
  }

  @override
  String get analyticsWeekdaySaturday => 'السبت';

  @override
  String get analyticsWeekdaySunday => 'الأحد';

  @override
  String get analyticsWeekdayMonday => 'الاثنين';

  @override
  String get analyticsWeekdayTuesday => 'الثلاثاء';

  @override
  String get analyticsWeekdayWednesday => 'الأربعاء';

  @override
  String get analyticsWeekdayThursday => 'الخميس';

  @override
  String get analyticsWeekdayFriday => 'الجمعة';

  @override
  String get analyticsApplianceDistributionTitle => 'توزيع استهلاك الأجهزة';

  @override
  String get analyticsApplianceDistributionSubtitle => 'الحصة النسبية لكل جهاز من إجمالي الفاتورة';

  @override
  String analyticsActiveDevicesTemplate(int count) {
    return '$count أجهزة نشطة';
  }

  @override
  String get analyticsMonthlyKwhUnit => 'ك.و.س/شهر';

  @override
  String analyticsMonthlyConsumptionTotalTemplate(Object amount, Object unit) {
    return 'إجمالي الاستهلاك الشهري $amount $unit';
  }

  @override
  String analyticsPercentTemplate(Object percent) {
    return '$percent٪';
  }

  @override
  String get analyticsApplianceLivingRoomAc => 'تكييف غرفة المعيشة';

  @override
  String get analyticsApplianceRefrigerator => 'الثلاجة المنزلية';

  @override
  String get analyticsApplianceWaterHeater => 'سخان المياه الكهربائي';

  @override
  String get analyticsApplianceWashingMachine => 'الغسالة الفول أوتوماتيك';

  @override
  String get analyticsApplianceLightingTv => 'إضاءة وشاشات';

  @override
  String get analyticsSavingsTeaserTitle => 'محاكي التوفير';

  @override
  String analyticsSavingsTeaserPrefix(Object hours) {
    return 'قلل تشغيل التكييف بمقدار $hours ساعة يومياً لتوفر ما يصل إلى ';
  }

  @override
  String get analyticsSavingsTeaserSuffix => ' شهرياً مع البقاء في حدود الشريحة الحالية.';

  @override
  String get analyticsSavingsTeaserCta => 'تجربة المحاكي الآن';

  @override
  String get budgetManagementTitle => 'إدارة الميزانية الشهرية';

  @override
  String get budgetManagementSubtitle => 'ضبط حد الإنفاق وتنبيهات الاستهلاك التلقائية';

  @override
  String get budgetInfoTooltip => 'معلومات الميزانية';

  @override
  String get budgetInfoUnavailable => 'معلومات الميزانية غير متاحة بعد.';

  @override
  String get budgetLoadError => 'تعذر تحميل بيانات الميزانية.';

  @override
  String get budgetScenarioNormal => 'طبيعي (<80%)';

  @override
  String get budgetScenarioWarning => 'تحذيري (81%)';

  @override
  String get budgetScenarioCritical => 'حرج (100%+)';

  @override
  String get budgetStatusNormal => 'استهلاك مثالي ومستقر';

  @override
  String get budgetStatusWarning => 'مستوى استهلاك حذر';

  @override
  String get budgetStatusCritical => 'تجاوز حرج للسقف';

  @override
  String get budgetStatusMessageNormal => 'ممتاز: استهلاكك ضمن المعدل الآمن للميزانية!';

  @override
  String get budgetStatusMessageWarning => 'تنبيه: تجاوزت 80% من الميزانية الشهرية المحددة!';

  @override
  String get budgetStatusMessageCritical => 'تحذير حرج: لقد تخطيت سقف الميزانية المحدد!';

  @override
  String budgetConsumedPercent(int percent) {
    return '$percent٪ مستهلك';
  }

  @override
  String get budgetZeroAmount => '0 ج.م';

  @override
  String budgetAmountWithCurrency(Object amount) {
    return '$amount ج.م';
  }

  @override
  String budgetWarningThreshold(Object amount) {
    return 'حد التنبيه ($amount ج.م)';
  }

  @override
  String get budgetMetricCap => 'سقف الميزانية';

  @override
  String get budgetMetricCurrentEstimate => 'التقديري الحالي';

  @override
  String get budgetMetricAvailable => 'المتبقي المتاح';

  @override
  String get budgetMetricOverrun => 'المبلغ المتجاوز';

  @override
  String get budgetCurrencyUnit => 'ج.م';

  @override
  String budgetMetricCurrencyPercent(Object currency, int percent) {
    return '$currency ($percent٪)';
  }

  @override
  String get budgetDailyNoteNormal =>
      'معدل الإنفاق الحالي يوفر لك هامش أمان مالي مريح حتى نهاية الشهر.';

  @override
  String budgetDailyNoteWarning(int days) {
    return 'معدل الصرف اليومي مرتفع: قد تصل إلى سقف الميزانية خلال $days أيام قادمة إذا استمر نفس نسق التشغيل.';
  }

  @override
  String get budgetDailyNoteWarningUnavailable => 'الإنفاق يقترب من سقف الميزانية.';

  @override
  String budgetDailyNoteCritical(Object amount) {
    return 'تم تجاوز الميزانية بمقدار $amount ج.م. قلل تشغيل الأجهزة غير الضرورية.';
  }

  @override
  String get budgetDailyNoteCriticalUnavailable => 'تم تجاوز سقف الميزانية.';

  @override
  String get budgetProjectionTitle => 'التنبؤ بنهاية الدورة';

  @override
  String get budgetProjectionSafeBadge => 'توقع آمن';

  @override
  String get budgetProjectionOverBudgetBadge => 'تجاوز الميزانية';

  @override
  String get budgetProjectionEstimateLabel =>
      'التكلفة التقديرية المتوقعة عند نهاية الدورة الحالية:';

  @override
  String get budgetProjectionWithinBudget => '(في حدود الميزانية)';

  @override
  String budgetProjectionSurplus(Object amount) {
    return 'يوفر فائضاً تقديرياً يبلغ $amount ج.م لميزانيتك';
  }

  @override
  String get budgetSettingsTitle => 'إعدادات الميزانية والتنبيهات';

  @override
  String get budgetActiveCycleBadge => 'دورة نشطة';

  @override
  String get budgetMonthlyCapLabel => 'سقف الميزانية الشهري';

  @override
  String get budgetMaximumSpendingHint => 'الحد الأقصى للإنفاق';

  @override
  String get budgetDecreaseCap => 'خفض سقف الميزانية';

  @override
  String get budgetIncreaseCap => 'زيادة سقف الميزانية';

  @override
  String get budgetCycleStartLabel => 'يوم بداية الدورة الشهرية (قراءة العداد)';

  @override
  String budgetCycleDayTitle(int day) {
    return '$day من كل شهر';
  }

  @override
  String get budgetCycleDayFirstDescription => 'التقويم المالي القياسي';

  @override
  String get budgetCycleDayFifteenthDescription => 'منتصف الشهر الميلادي';

  @override
  String get budgetAlertPreferencesTitle => 'تفضيلات الإشعارات المسبقة';

  @override
  String get budgetAlertPreventiveTitle => 'تنبيه وقائي مبكر (80%)';

  @override
  String get budgetAlertPreventiveDescription =>
      'إشعار عند الاقتراب من السقف لتفادي الشريحة الأعلى';

  @override
  String get budgetAlertBreachTitle => 'تنبيه تجاوز السقف (100%)';

  @override
  String get budgetAlertBreachDescription => 'إشعار عاجل وفوري فور تخطي الحد المالي المرصود';

  @override
  String get budgetSettingsSaveButton => 'حفظ تعديلات الميزانية';

  @override
  String get budgetPreviewSettingsUpdated =>
      'تم تحديث الإعدادات في المعاينة فقط، ولم يتم حفظها بشكل دائم.';

  @override
  String get budgetHouseholdTipTitle => 'نصيحة ترشيد ذكية لدورتك';

  @override
  String budgetHouseholdTipBody(String appliances, int hours, String amount) {
    return 'تقليل تشغيل $appliances بمقدار $hours ساعة يومياً يوفر نحو $amount شهرياً من فاتورتك الإجمالية.';
  }

  @override
  String get budgetHouseholdTipWaterHeater => 'سخان المياه';

  @override
  String get budgetHouseholdTipAirConditioner => 'التكييف';

  @override
  String get budgetHouseholdTipAnd => ' و';

  @override
  String get appliancesScreenTitle => 'إدارة الأجهزة الكهربائية';

  @override
  String get appliancesScreenSubtitle => 'متابعة كفاءة واستهلاك الأجهزة المنزلية';

  @override
  String get appliancesFormAddTitle => 'إضافة جهاز كهربائي جديد';

  @override
  String get appliancesFormEditTitle => 'تعديل الجهاز';

  @override
  String get appliancesFormDescription => 'أدخل تفاصيل الجهاز في الحقول التالية.';

  @override
  String get appliancesNameLabel => 'اسم الجهاز';

  @override
  String get appliancesNameHint => 'مثال: ميكروويف، مروحة سقف';

  @override
  String get appliancesCategoryLabel => 'فئة الجهاز';

  @override
  String get appliancesPowerLabel => 'قدرة الجهاز (واط)';

  @override
  String get appliancesPowerHint => '٨٠٠';

  @override
  String get appliancesHoursLabel => 'ساعات التشغيل يوميًا';

  @override
  String get appliancesHoursHint => '٤';

  @override
  String get appliancesDaysLabel => 'أيام التشغيل شهريًا';

  @override
  String get appliancesDaysHint => '٣٠';

  @override
  String get appliancesFormRequired => 'هذا الحقل مطلوب.';

  @override
  String get appliancesPowerValidation => 'أدخل قيمة من ١ إلى ١٠٬٠٠٠ واط.';

  @override
  String get appliancesHoursValidation => 'أدخل عددًا من ٠ إلى ٢٤ ساعة.';

  @override
  String get appliancesDaysValidation => 'أدخل عددًا صحيحًا من ١ إلى ٣١ يومًا.';

  @override
  String get appliancesFormSave => 'حفظ الجهاز';

  @override
  String get appliancesFormCancel => 'إلغاء';

  @override
  String get appliancesDraftReadyFeedback => 'بيانات الجهاز جاهزة. الحفظ غير متاح بعد.';

  @override
  String get appliancesBack => 'رجوع';

  @override
  String get appliancesAddShort => 'إضافة';

  @override
  String get appliancesAddButton => 'إضافة جهاز كهربائي جديد';

  @override
  String appliancesActiveCount(int count) {
    return '$count أجهزة مسجلة ونشطة';
  }

  @override
  String appliancesEfficiencyPercent(int percent) {
    return 'كفاءة الاستهلاك $percent%';
  }

  @override
  String get appliancesMonthlyConsumptionLabel => 'إجمالي الاستهلاك الشهري';

  @override
  String appliancesEstimatedCostTier(int tier) {
    return 'التكلفة التقديرية (الشريحة $tier)';
  }

  @override
  String get appliancesKwhPerMonth => 'ك.و.س/شهر';

  @override
  String get appliancesEgpUnit => 'ج.م';

  @override
  String appliancesLargestConsumer(String name, int percent) {
    return 'أكبر مستهلك: $name ($percent%)';
  }

  @override
  String get appliancesAnalyzeTiers => 'تحليل الشرائح';

  @override
  String appliancesFilterAll(int count) {
    return 'الكل ($count)';
  }

  @override
  String appliancesFilterCooling(int count) {
    return 'التبريد والتكييف ($count)';
  }

  @override
  String get appliancesFilterCoolingLabel => 'التبريد والتكييف';

  @override
  String get appliancesFilterKitchenCooking => 'المطبخ والطهي';

  @override
  String get appliancesFilterWaterLaundry => 'المياه والغسيل';

  @override
  String get appliancesCategoryCooling => 'التبريد والتكييف';

  @override
  String get appliancesCategoryHeating => 'التدفئة';

  @override
  String get appliancesCategoryRefrigeration => 'التبريد';

  @override
  String get appliancesCategoryLighting => 'الإضاءة';

  @override
  String get appliancesCategoryEntertainment => 'الترفيه';

  @override
  String get appliancesCategoryCooking => 'الطهي';

  @override
  String get appliancesCategoryWaterPumps => 'مضخات المياه';

  @override
  String get appliancesCategoryOther => 'أخرى';

  @override
  String get appliancesNameLivingRoomAc => 'تكييف غرفة المعيشة';

  @override
  String get appliancesNameRefrigerator => 'ثلاجة المنزل 18 قدم';

  @override
  String get appliancesNameWaterHeater => 'سخان المياه الكهربائي';

  @override
  String get appliancesNameWashingMachine => 'الغسالة الفول أوتوماتيك';

  @override
  String get appliancesNameLightingAndTv => 'إضاءة وشاشات ذكية';

  @override
  String get appliancesSpecificationAc => '1.5 حصان';

  @override
  String get appliancesSpecificationRefrigerator => 'نوفروست موفرة للطاقة';

  @override
  String get appliancesSpecificationWaterHeater => 'سعة 50 لتر';

  @override
  String get appliancesSpecificationWashingMachine => 'حمولة 7 كجم';

  @override
  String get appliancesSpecificationLightingAndTv => 'إضاءة LED ذكية + شاشة 55 بوصة';

  @override
  String get appliancesUsageAc => '8 ساعات يومياً (240 ساعة شهرياً)';

  @override
  String get appliancesUsageRefrigerator => 'تعمل باستمرار (24 ساعة بنظام التبادل)';

  @override
  String get appliancesUsageWaterHeater => 'ساعتان يومياً (مؤقت تشغيل)';

  @override
  String get appliancesUsageWashingMachine => '4 دورات أسبوعياً (ساعتان للدورة)';

  @override
  String get appliancesUsageLightingAndTv => '6 ساعات يومياً';

  @override
  String appliancesEfficiencyLabel(String label) {
    return 'كفاءة $label';
  }

  @override
  String appliancesPowerWatts(String power) {
    return '$power واط';
  }

  @override
  String appliancesMonthlyUsage(String amount) {
    return '$amount ك.و.س/شهر';
  }

  @override
  String appliancesMonthlyCost(String amount) {
    return '$amount ج.م/شهر';
  }

  @override
  String get appliancesStatusActive => 'نشط';

  @override
  String get appliancesWaterHeaterWarning => 'استهلاك مرتفع شتاءً';

  @override
  String get appliancesEditTooltip => 'تعديل الجهاز';

  @override
  String get appliancesDeleteTooltip => 'حذف الجهاز';

  @override
  String get appliancesEmptyTitle => 'لا توجد أجهزة مسجلة';

  @override
  String get appliancesEmptyDescription => 'أضف جهازاً لعرض استهلاكه الشهري التقديري.';

  @override
  String get appliancesLoadError => 'تعذر تحميل الأجهزة. حاول مرة أخرى لاحقاً.';

  @override
  String get settingsTitle => 'الإعدادات';

  @override
  String get settingsSubtitle => 'تخصيص الحساب وتفضيلات التطبيق';

  @override
  String get settingsNotificationsAction => 'الإشعارات';

  @override
  String get settingsProfileVerified => 'حساب شخصي موثق';

  @override
  String get settingsEditProfile => 'تعديل الملف الشخصي';

  @override
  String get settingsDefaultMeterLabel => 'العداد الافتراضي';

  @override
  String get settingsDefaultMeterName => 'عداد الشقة الرئيسي';

  @override
  String get settingsBillingSystemLabel => 'نظام الفاتورة';

  @override
  String get settingsBillingSystemValue => 'دفع شهري مؤجل';

  @override
  String get settingsAccountPreferencesTitle => 'تفضيلات الحساب والبيانات';

  @override
  String get settingsLinkedMeters => 'إدارة العدادات المرتبطة';

  @override
  String settingsMeterSummary(String meterNumber) {
    return 'عداد الشقة الرئيسي - $meterNumber';
  }

  @override
  String get settingsActiveMeter => 'عداد نشط';

  @override
  String get settingsTariffTitle => 'تعريفة وشرائح الكهرباء';

  @override
  String settingsTariffSummary(String period) {
    return 'التعريفة المنزلية الرسمية $period';
  }

  @override
  String settingsTariffTier(int tier) {
    return 'الشريحة $tier';
  }

  @override
  String get settingsAppearanceLanguageTitle => 'المظهر واللغة';

  @override
  String get settingsAppearanceMode => 'وضع المظهر';

  @override
  String get settingsLightModeActive => 'الوضع الفاتح نشط';

  @override
  String get settingsAppearanceLight => 'فاتح';

  @override
  String get settingsAppearanceDark => 'داكن';

  @override
  String get settingsAppearanceSystem => 'تلقائي';

  @override
  String get settingsLanguageLabel => 'لغة التطبيق';

  @override
  String get settingsLanguageDescription => 'واجهة النظام كاملة';

  @override
  String get settingsLanguageArabicEgypt => 'العربية (مصر)';

  @override
  String get settingsLanguageEnglishUs => 'الإنجليزية (الولايات المتحدة)';

  @override
  String get settingsCurrencyDigitsTitle => 'تنسيق العملة والأرقام';

  @override
  String get settingsCurrencyDigitsValue => 'الجنيه المصري (ج.م) - أرقام عربية غربية';

  @override
  String get settingsNotificationsTitle => 'الإشعارات والتنبيهات الذكية';

  @override
  String get settingsBudgetAlertTitle => 'تنبيهات تجاوز الميزانية';

  @override
  String get settingsBudgetAlertDescription => 'إشعار عند بلوغ 80% و 100% من الحد المحدد';

  @override
  String get settingsReadingReminderTitle => 'تذكير تسجيل القراءة الشهرية';

  @override
  String get settingsReadingReminderDescription => 'تنبيه دوري يوم 15 من كل شهر ميلادي';

  @override
  String get settingsTariffAlertsTitle => 'إشعارات الشرائح والترشيد';

  @override
  String get settingsTariffAlertsDescription => 'تنبيه عند اقتراب القفز لشريحة أعلى';

  @override
  String get settingsAboutTitle => 'عن التطبيق والدعم القانوني';

  @override
  String get settingsDisclaimerTitle => 'إخلاء مسؤولية رسمي:';

  @override
  String get settingsDisclaimerBody =>
      'هذا التطبيق أداة حسابية استرشادية مستقلة لمساعدة المستهلك، ولا يتبع رسمياً الشركة القابضة لكهرباء مصر أو مرفق الكهرباء (جهاز تنظيم مرفق الكهرباء وحماية المستهلك).';

  @override
  String get settingsPrivacyTerms => 'سياسة الخصوصية وشروط الاستخدام';

  @override
  String get settingsHelpSupport => 'المساعدة والدعم الفني';

  @override
  String get settingsHelpSupportDescription => 'الأسئلة الشائعة، التواصل مع فريق العمل';

  @override
  String get settingsLogout => 'تسجيل الخروج';

  @override
  String get settingsDeleteAccount => 'حذف الحساب والبيانات المسجلة نهائياً';

  @override
  String get settingsDarkModeActive => 'الوضع الداكن نشط';

  @override
  String get settingsSystemModeActive => 'بيتبع مظهر الجهاز';

  @override
  String get settingsLoadError => 'تعذر تحميل بيانات الإعدادات. حاول مرة أخرى لاحقاً.';

  @override
  String get tariffManagementTitle => 'الإعدادات';

  @override
  String get tariffManagementSubtitle => 'تخصيص الحساب وتفضيلات التطبيق';

  @override
  String get tariffManagementNotificationsTooltip => 'الإشعارات';

  @override
  String get tariffManagementDisclaimerTitle => 'تنبيه هام وإخلاء مسؤولية';

  @override
  String get tariffManagementDisclaimerBody =>
      'يقدم النظام أسعاراً استرشادية ونموذجاً قابلاً للتخصيص لأغراض الحساب والرقابة الشخصية، ولا يمثل تعريفة حكومية رسمية ملزمة.';

  @override
  String get tariffManagementActiveModel => 'نشطة ومطبقة افتراضياً';

  @override
  String get tariffManagementModelTitle => 'التعريفة الاسترشادية للاستهلاك المنزلي';

  @override
  String get tariffManagementModelSubtitle => '(نموذج تصاعدي قابل للتعديل ومخصص للتقدير الذاتي)';

  @override
  String get tariffManagementEffectiveDateLabel => 'تاريخ بدء السريان';

  @override
  String get tariffManagementCalculationMethodLabel => 'طريقة الحساب';

  @override
  String get tariffManagementCalculationMethodValue => 'تصاعدي (7 شرائح)';

  @override
  String get tariffManagementCurrentUsage => 'موقع استهلاكك التقديري الراهن:';

  @override
  String tariffManagementCurrentTierTemplate(Object tier, Object consumption) {
    return 'الشريحة $tier ($consumption ك.و.س)';
  }

  @override
  String get tariffManagementUsageZero => '0 ك.و.س';

  @override
  String get tariffManagementUsageHigh => '+650 ك.و.س';

  @override
  String get tariffManagementUsageCurrentMarker => 'أنت هنا';

  @override
  String get tariffManagementTiersTitle => 'هيكل وتفاصيل الشرائح التصاعدية';

  @override
  String tariffManagementTierCountTemplate(int count) {
    return '$count مستويات احتساب';
  }

  @override
  String get tariffManagementTierOne => 'الشريحة الأولى';

  @override
  String get tariffManagementTierTwo => 'الشريحة الثانية';

  @override
  String get tariffManagementTierThree => 'الشريحة الثالثة';

  @override
  String get tariffManagementTierFour => 'الشريحة الرابعة';

  @override
  String get tariffManagementTierFive => 'الشريحة الخامسة';

  @override
  String get tariffManagementTierSixAndSeven => 'الشريحة السادسة والسابعة';

  @override
  String tariffManagementRangeTemplate(Object start, Object end) {
    return 'من $start إلى $end ك.و.س';
  }

  @override
  String get tariffManagementAboveRange => 'أكثر من 650 ك.و.س (كثيف الاستهلاك)';

  @override
  String get tariffManagementCurrencyUnit => 'ج.م';

  @override
  String get tariffManagementPerKwh => 'لكل ك.و.س';

  @override
  String get tariffManagementCurrentRange => 'النطاق الحالي';

  @override
  String get tariffManagementActionsTitle => 'خيارات التعديل والتخصيص';

  @override
  String get tariffManagementEditTiers => 'تعديل قيم الشرائح والأسعار الحالية';

  @override
  String get tariffManagementNewModel => 'إنشاء نموذج تعريفة استرشادية جديدة';

  @override
  String get tariffManagementHistoryTitle => 'سجل إصدارات التعريفة السابقة';

  @override
  String get tariffManagementHistorySubtitle => 'للعمليات الحسابية التاريخية';

  @override
  String get tariffManagementHistoryBody =>
      'الاحتفاظ بالإصدارات يضمن دقة إعادة احتساب الفواتير السابقة وفق أسعار فترتها دون التأثير على القراءات المسجلة.';

  @override
  String tariffManagementReferenceVersionTemplate(Object start, Object end) {
    return 'إصدار استرشادي ($start - $end)';
  }

  @override
  String tariffManagementReferenceDetailsTemplate(int count, Object minimum, Object maximum) {
    return '$count شرائح • متوسط $minimum - $maximum ج.م';
  }

  @override
  String tariffManagementPersonalVersionTemplate(int year) {
    return 'إصدار تجريبي شخصي ($year)';
  }

  @override
  String tariffManagementPersonalDetailsTemplate(int count) {
    return '$count شرائح مبسطة • مخصص';
  }

  @override
  String get tariffManagementViewAction => 'عرض';

  @override
  String get tariffManagementEditTierFour => 'تعديل تعرفة الشريحة الرابعة';

  @override
  String get tariffManagementEditorDescription =>
      'يمكنك تخصيص سعر الكيلوواط/ساعة بما يناسب تسعيرتك المحلية أو حساباتك التقديرية.';

  @override
  String get tariffManagementPriceField => 'سعر الكيلوواط/ساعة (ج.م)';

  @override
  String get tariffManagementUpperLimitField => 'الحد الأعلى لاستهلاك الشريحة (ك.و.س)';

  @override
  String get tariffManagementDecreasePrice => 'خفض السعر';

  @override
  String get tariffManagementIncreasePrice => 'زيادة السعر';

  @override
  String get tariffManagementSave => 'حفظ التغييرات';

  @override
  String get tariffManagementCancel => 'إلغاء';

  @override
  String get tariffManagementActionUnavailable =>
      'هذا الإجراء غير متاح في النسخة التجريبية حالياً.';
}
