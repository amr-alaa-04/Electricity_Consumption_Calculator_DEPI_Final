// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Electricity Consumption Calculator';

  @override
  String get showPassword => 'Show password';

  @override
  String get hidePassword => 'Hide password';

  @override
  String get loading => 'Loading';

  @override
  String get invalidNumber => 'Enter a valid number';

  @override
  String get onboardingSkip => 'Skip';

  @override
  String get commonBack => 'Back';

  @override
  String get onboardingOcrStatus => 'Smart scanner (OCR)';

  @override
  String get onboardingAccuracy => '99.8% accurate';

  @override
  String get onboardingCurrentMeter => 'Current digital meter';

  @override
  String get onboardingAutoRecognition => 'Automatic number recognition';

  @override
  String get onboardingCaptured => 'Captured';

  @override
  String get onboardingTierInstant => 'Instant tier calculation';

  @override
  String onboardingTierExampleTemplate(Object limit) {
    return 'Illustrative tier 4 (up to $limit kWh)';
  }

  @override
  String get onboardingSampleTariffDisclaimer =>
      'Sample Illustrative Tariff — Requires Verification against Official EgyptERA Schedules';

  @override
  String get onboardingTrackTitle => 'Record your meter readings easily and accurately';

  @override
  String get onboardingTrackDescription =>
      'Capture a photo with OCR, enter a reading by voice, or record it manually. Avoid accumulated bills and rough estimates.';

  @override
  String get onboardingCameraFeatureTitle => 'Smart AI camera scanning';

  @override
  String get onboardingCameraFeatureDescription =>
      'Quick capture for mechanical dial or digital display meters';

  @override
  String get onboardingVoiceFeatureTitle => 'Quick voice entry for numbers';

  @override
  String get onboardingVoiceFeatureDescription =>
      'Speak the numbers directly without typing them by hand';

  @override
  String get onboardingAlertFeatureTitle => 'Alert for unusual readings';

  @override
  String get onboardingAlertFeatureDescription =>
      'Compare usage patterns and avoid unexplained tier jumps';

  @override
  String get onboardingAccuracyLabel => 'Accurate billing';

  @override
  String get onboardingNext => 'Next';

  @override
  String onboardingStepCount(int current, int total) {
    return 'Step $current of $total';
  }

  @override
  String get onboardingPrevious => 'Previous';

  @override
  String get onboardingBillTitle => 'Accurate calculations with Egyptian electricity tiers';

  @override
  String get onboardingBillDescription =>
      'Estimate your cost using Egypt’s progressive electricity tiers and see your target tier before the bill arrives.';

  @override
  String get onboardingBillIllustrativeDisclaimer =>
      'Illustrative sample values only — not an official tariff or bill calculation.';

  @override
  String get onboardingBillTargetTier => 'Current target tier';

  @override
  String get onboardingBillActive => 'Active now';

  @override
  String get onboardingBillEstimatedValue => 'Estimated usage value';

  @override
  String get onboardingBillCurrency => 'EGP';

  @override
  String get onboardingBillEquivalentBalance => 'Equivalent consumption';

  @override
  String get onboardingBillUsageUnit => 'kWh';

  @override
  String get onboardingBillSafetyIndicator => 'Tier safety indicator';

  @override
  String get onboardingBillFeesTitle => 'Additional fees included';

  @override
  String get onboardingBillFeesDescription =>
      'Support for service fees and government duties according to official updates.';

  @override
  String get onboardingBillProximityTitle => 'Know when a tier may change';

  @override
  String get onboardingBillProximityDescription =>
      'See how close you are to a higher priced tier and avoid unexpected charges.';

  @override
  String get onboardingBillSavingsTitle => 'Personalized saving guidance';

  @override
  String get onboardingBillSavingsDescription =>
      'Tips to help avoid the next tier based on when high consumption appliances are used.';

  @override
  String get onboardingBrandShort => 'Electricity Tracker';

  @override
  String get onboardingBudgetMonthly => 'Estimated monthly budget';

  @override
  String get onboardingBudgetRemaining => 'Remaining budget';

  @override
  String get onboardingBudgetCurrency => 'EGP';

  @override
  String get onboardingApplianceAirConditioner => 'AC';

  @override
  String get onboardingApplianceWaterHeater => 'Heater';

  @override
  String get onboardingApplianceRefrigerator => 'Fridge';

  @override
  String onboardingApplianceAmount(Object amount, Object currency) {
    return '$amount $currency';
  }

  @override
  String get onboardingBudgetTitle => 'Track your budget and control appliance use';

  @override
  String get onboardingBudgetDescription =>
      'Set a monthly electricity budget, get an early alert when you reach 80%, and discover which appliances use the most energy.';

  @override
  String get onboardingBudgetAlerts =>
      'Get early alerts before your budget runs out or usage moves into a higher tier.';

  @override
  String get onboardingBudgetSimulator =>
      'Explore usage scenarios to reduce your air conditioner hours each month.';

  @override
  String get onboardingBudgetStartNow => 'Start now for free';

  @override
  String get onboardingBudgetDisclaimer =>
      'Illustrative estimates to help you save based on Egypt’s official electricity tariffs.';

  @override
  String get welcomeSubtitle => 'Your smart assistant for managing and tracking home bills';

  @override
  String get welcomeLoginTitle => 'Log in';

  @override
  String get welcomeLoginGreeting => 'Welcome back. Enter your details to continue.';

  @override
  String get welcomeIdentifierLabel => 'Email or phone number';

  @override
  String get welcomeIdentifierHint => 'name@example.com';

  @override
  String get welcomePasswordLabel => 'Password';

  @override
  String get welcomePasswordHint => '••••••••';

  @override
  String get welcomeRememberMe => 'Remember me';

  @override
  String get welcomeForgotPassword => 'Forgot password?';

  @override
  String get welcomeContinueDivider => 'Or continue as a guest';

  @override
  String get welcomeGuest => 'Continue as guest and try the calculator';

  @override
  String get welcomeNoAccount => 'Don’t have an account?';

  @override
  String get welcomeCreateAccount => 'Create a new account';

  @override
  String get welcomePrivacy =>
      'Your meter data is stored locally and handled under Egyptian privacy policy.';

  @override
  String get createAccountTitle => 'Create your account';

  @override
  String get createAccountFullNameLabel => 'Full Name';

  @override
  String get createAccountFullNameHint => 'Enter your full name';

  @override
  String get createAccountEmailLabel => 'Email Address';

  @override
  String get createAccountEmailHint => 'name@example.com';

  @override
  String get createAccountPhoneLabel => 'Phone Number';

  @override
  String get createAccountPhoneHint => '+20 10 1234 5678';

  @override
  String get createAccountPasswordHint => 'Create a password';

  @override
  String get createAccountConfirmPasswordLabel => 'Confirm Password';

  @override
  String get createAccountConfirmPasswordHint => 'Re-enter your password';

  @override
  String get createAccountButton => 'Create Account';

  @override
  String get createAccountBackToLogin => 'Back to Login';

  @override
  String get homeBrand => 'Electricity Tracker';

  @override
  String get homeGovernment => 'Arab Republic of Egypt';

  @override
  String get homeNotifications => 'Notifications';

  @override
  String get homeDisclaimerTitle => 'Notice:';

  @override
  String get homeDisclaimer =>
      'Illustrative estimates for personal tracking and tariff tiers, not an official electricity bill.';

  @override
  String get homeGreeting => 'Hello, Ahmed Mostafa';

  @override
  String get homeGreetingDate => 'Sunday, 15 October 2023';

  @override
  String get homeAvatarInitials => 'AM';

  @override
  String get homeSmartMeter => 'Smart meter';

  @override
  String get homeCurrentConsumption => 'Current month consumption';

  @override
  String homeCurrentTierTemplate(Object start, Object end) {
    return 'Tier four ($start–$end kWh)';
  }

  @override
  String get homeTotalEnergy => 'Total energy consumed';

  @override
  String get homeEstimatedBill => 'Estimated bill';

  @override
  String get homeEnergyUnit => 'kWh';

  @override
  String get homeCurrency => 'EGP';

  @override
  String get homeMonthlyBudget => 'Monthly budget';

  @override
  String get homeBudgetWarning => 'Warning: over 80%';

  @override
  String get homeBudgetSpent => 'Spent';

  @override
  String get homeBudgetLimit => 'Maximum limit';

  @override
  String get homeBudgetRemaining => 'Remaining in this month’s budget:';

  @override
  String get homeQuickActions => 'Quick actions';

  @override
  String get homeMore => 'More';

  @override
  String get homeActionRecordReading => 'Record reading';

  @override
  String get homeActionScanMeter => 'Scan meter';

  @override
  String get homeActionVoiceEntry => 'Voice entry';

  @override
  String get homeActionCalculateBill => 'Calculate bill';

  @override
  String get homeConsumptionRate => 'Consumption trend';

  @override
  String get homeLastSevenDays => 'Last 7 days (kWh)';

  @override
  String get homeDaily => 'Daily';

  @override
  String get homeWeekly => 'Weekly';

  @override
  String get homeMonthly => 'Monthly';

  @override
  String get homeSaturday => 'Sat';

  @override
  String get homeSunday => 'Sun';

  @override
  String get homeMonday => 'Mon';

  @override
  String get homeTuesday => 'Tue';

  @override
  String get homeWednesday => 'Wed';

  @override
  String get homeThursday => 'Thu';

  @override
  String get homeToday => 'Today';

  @override
  String get homeTopAppliances => 'Top consuming appliances';

  @override
  String get homeDetails => 'Details';

  @override
  String get homeAirConditioner => 'Living room air conditioner';

  @override
  String get homeAirConditionerUsage => 'Average 7 hours daily';

  @override
  String get homeRefrigerator => '18 cubic foot refrigerator';

  @override
  String get homeRefrigeratorUsage => 'Runs continuously';

  @override
  String get homeWaterHeater => 'Electric water heater';

  @override
  String get homeWaterHeaterUsage => '2.5 hours daily';

  @override
  String get homeLastReading => 'Last meter reading';

  @override
  String get homeReadingDate => '12 October';

  @override
  String get homeNavHome => 'Home';

  @override
  String get homeNavReadings => 'Readings';

  @override
  String get homeNavAnalytics => 'Analytics';

  @override
  String get homeNavAppliances => 'Appliances';

  @override
  String get homeNavSettings => 'Settings';

  @override
  String onboardingBillTierRangeTemplate(Object tier, Object start, Object end) {
    return 'Tier $tier ($start–$end kWh)';
  }

  @override
  String onboardingBillTierLabelTemplate(Object tier) {
    return 'Tier $tier';
  }

  @override
  String onboardingBillTierRateTemplate(Object rate) {
    return '$rate p';
  }

  @override
  String onboardingBillPaisaRateTemplate(Object rate) {
    return '$rate piastres/kWh';
  }

  @override
  String onboardingBillRemainingTemplate(Object amount, Object tier) {
    return '$amount kWh left before tier $tier';
  }

  @override
  String onboardingBillThresholdTemplate(Object amount) {
    return '$amount kWh';
  }

  @override
  String onboardingBillCapacityTemplate(Object percent) {
    return '$percent of tier capacity';
  }

  @override
  String onboardingBudgetConsumedTemplate(Object percent) {
    return '$percent consumed';
  }

  @override
  String onboardingBudgetCapTemplate(Object amount, Object currency) {
    return 'Budget cap: $amount $currency';
  }

  @override
  String onboardingBudgetSavingsTemplate(Object amount, Object currency) {
    return 'Save up to $amount $currency this month';
  }

  @override
  String homeComparedPreviousTemplate(Object change) {
    return '$change compared with last month';
  }

  @override
  String homeDaysRemainingTemplate(Object days) {
    return '$days days remaining in the billing cycle';
  }

  @override
  String get readingsBack => 'Back';

  @override
  String get readingsTitle => 'Record a new reading';

  @override
  String get readingsActiveMeterLabel => 'Active meter:';

  @override
  String get readingsActiveMeterName => 'Main apartment meter';

  @override
  String get readingsNotificationsHelp => 'Notifications and help';

  @override
  String get readingsMethodManual => 'Manual';

  @override
  String get readingsMethodCamera => 'Scan with camera';

  @override
  String get readingsMethodVoice => 'Voice input';

  @override
  String get readingsManualInputLabel => 'Enter meter reading';

  @override
  String get readingsManualInputHint => 'Enter the reading in kWh; decimals are supported';

  @override
  String get readingsManualInputRequired => 'Enter a meter reading.';

  @override
  String get readingsManualInputConfirm => 'Use this reading';

  @override
  String get readingsDetectedMeterScreen => 'Detected meter display';

  @override
  String get readingsFlash => 'Flash';

  @override
  String get readingsRetake => 'Retake';

  @override
  String readingsOcrSuccess(int accuracy) {
    return 'Reading detected successfully ($accuracy% accuracy)';
  }

  @override
  String readingsOcrVersion(String version) {
    return 'OCR v$version';
  }

  @override
  String get readingsCurrentReading => 'Current confirmed reading';

  @override
  String get readingsEditableManually => 'Can be edited manually';

  @override
  String get readingsEnergyUnitParenthetical => '(kWh)';

  @override
  String readingsPreviousReadingTemplate(String date) {
    return 'Previous reading ($date):';
  }

  @override
  String get readingsConsumptionDifference => 'Net consumption difference:';

  @override
  String readingsTierTemplate(String tier) {
    return '(Tier $tier)';
  }

  @override
  String get readingsVerificationStatus =>
      'Reading is correct and consistent with your usual consumption rate';

  @override
  String get readingsDateTimeLabel => 'Reading date and time';

  @override
  String get readingsSelectDate => 'Select reading date';

  @override
  String get readingsSelectTime => 'Select reading time';

  @override
  String get readingsNotesLabel => 'Additional notes (optional)';

  @override
  String get readingsNotesHint => 'Add a note about this reading...';

  @override
  String get readingsSampleNotes => 'Regular mid-month reading';

  @override
  String get readingsVoiceInvitation => 'Or tap and speak to record the reading:';

  @override
  String get readingsVoiceSamplePhrase => '\"Fourteen thousand eight hundred and ninety-two\"';

  @override
  String get readingsSafetyWarning =>
      'Automatically extracted readings are not accepted without your review and manual confirmation to preserve the accuracy of tariff tier and monthly cost calculations.';

  @override
  String get readingsReviewConfirm => 'Review and confirm reading';

  @override
  String get readingsConfirmationPreviewMessage =>
      'This is a preview only; the reading was not saved.';

  @override
  String get readingsVoiceTitle => 'Voice reading input';

  @override
  String get readingsVoicePrompt => 'Speak your meter reading after tapping the microphone.';

  @override
  String get readingsVoiceInitializing => 'Preparing speech recognition…';

  @override
  String get readingsVoiceUnavailable => 'Speech recognition is unavailable on this device.';

  @override
  String get readingsVoicePermissionDenied =>
      'Microphone or speech recognition permission was denied. Allow access in Settings, then try again.';

  @override
  String get readingsVoiceError => 'Speech recognition encountered an error. Please try again.';

  @override
  String get readingsVoiceNoNumberDetected =>
      'No meter reading was found. Try speaking the reading again.';

  @override
  String get readingsVoiceMultipleNumbersDetected =>
      'More than one number was detected. Please say a single meter reading.';

  @override
  String get readingsVoiceInvalidDecimal => 'The decimal reading was unclear. Please try again.';

  @override
  String get readingsVoiceInvalidNumber =>
      'The recognized reading is not a valid number. Please try again.';

  @override
  String get readingsVoiceStart => 'Start listening';

  @override
  String get readingsVoiceStop => 'Stop listening';

  @override
  String get readingsVoiceListening => 'Listening… Speak now.';

  @override
  String get readingsVoiceRecognizedText => 'Recognized text';

  @override
  String get readingsVoiceWaitingForText => 'Your spoken words will appear here.';

  @override
  String readingsVoiceActiveLanguage(String language, String locale) {
    return 'Recognition language: $language ($locale)';
  }

  @override
  String get readingsVoiceLanguageArabic => 'Arabic';

  @override
  String get readingsVoiceLanguageEnglish => 'English';

  @override
  String get readingsVoiceLanguageSelector => 'Recognition language';

  @override
  String readingsVoiceLanguageFallback(String requestedLanguage, String activeLanguage) {
    return '$requestedLanguage speech recognition is unavailable. Using $activeLanguage instead.';
  }

  @override
  String get readingsVoiceLanguagesUnsupported =>
      'This device has no Arabic or English speech recognition language installed.';

  @override
  String get readingsVoiceRetry => 'Try again';

  @override
  String get billBreakdownTitle => 'Estimated bill details';

  @override
  String get billBreakdownBack => 'Back';

  @override
  String get billBreakdownExportPdf => 'Export PDF';

  @override
  String get billBreakdownShare => 'Share bill details';

  @override
  String get billBreakdownDisclaimerTitle => 'Illustrative regulatory notice';

  @override
  String get billBreakdownDisclaimerBody =>
      'This app provides estimates of electricity consumption and cost for personal tracking only. It is not an official electricity bill issued by a distribution company.';

  @override
  String billBreakdownActiveTierTemplate(int tier) {
    return 'Tier $tier (Active)';
  }

  @override
  String billBreakdownBillingPeriodTemplate(Object startDate, Object endDate, int days) {
    return '$startDate – $endDate ($days days)';
  }

  @override
  String get billBreakdownEstimatedTotal => 'Estimated total cost';

  @override
  String get billBreakdownConsumptionTotal => 'Total consumption';

  @override
  String get billBreakdownCalculationModel => 'Calculation model';

  @override
  String get billBreakdownTariffModel => 'Residential electricity tariff (progressive)';

  @override
  String get billBreakdownSavingsTitle => 'Smart tier-saving opportunity';

  @override
  String billBreakdownSavingsDescription(
    int activeTier,
    int reduction,
    int targetTier,
    int savings,
  ) {
    return 'Your current consumption is in tier $activeTier. If you reduce $reduction kWh, you could return to tier $targetTier and save an estimated $savings EGP.';
  }

  @override
  String get billBreakdownSavingsEstimateNote => 'Illustrative estimate only.';

  @override
  String get billBreakdownTariffSectionTitle => 'Progressive tariff breakdown';

  @override
  String get billBreakdownFeesTitle => 'Additional fees and regulatory charges';

  @override
  String billBreakdownCustomerServiceFeeForTier(int tier) {
    return 'Customer service (for tier $tier)';
  }

  @override
  String get billBreakdownMunicipalFees => 'Municipal stamps and cleaning fees';

  @override
  String billBreakdownConsumptionSubtotalTemplate(int usage) {
    return 'Energy consumption total ($usage kWh)';
  }

  @override
  String get billBreakdownPreviousAccumulatedFees => 'Previous stamps and accumulated differences';

  @override
  String get billBreakdownFinalEstimatedTotal => 'Estimated total';

  @override
  String get billBreakdownEditReading => 'Edit reading details';

  @override
  String get billBreakdownSaveToHistory => 'Save to history';

  @override
  String get billBreakdownHistoryUnavailable => 'Saving to history is not available yet.';

  @override
  String get billBreakdownTariffSimulationLabel => 'Simulation model';

  @override
  String get billBreakdownTierOne => 'Tier one';

  @override
  String get billBreakdownTierTwo => 'Tier two';

  @override
  String get billBreakdownTierThree => 'Tier three';

  @override
  String get billBreakdownTierFour => 'Tier four';

  @override
  String get billBreakdownTierFive => 'Tier five';

  @override
  String billBreakdownTierRangeTemplate(Object start, Object end) {
    return '$start – $end kWh';
  }

  @override
  String billBreakdownTierAllocationRateTemplate(Object allocated, Object rate) {
    return '$allocated kWh × $rate EGP/kWh';
  }

  @override
  String get billBreakdownTierActiveBadge => 'Current active tier';

  @override
  String get billBreakdownTierCompletedStatus => 'Fully completed';

  @override
  String billBreakdownTierProgressTemplate(Object allocated, Object capacity) {
    return '$allocated / $capacity kWh';
  }

  @override
  String billBreakdownTierRemainingTemplate(Object amount, int nextTier) {
    return '$amount kWh remaining before tier $nextTier';
  }

  @override
  String get billBreakdownTierUpcomingStatus => 'Not active in this cycle';

  @override
  String billBreakdownTierUsageTemplate(Object amount) {
    return '$amount kWh';
  }

  @override
  String get readingHistoryTitle => 'Reading history';

  @override
  String get readingHistoryActivityTitle => 'Periodic activity history';

  @override
  String readingHistoryTotalCountTemplate(int count) {
    return 'Total readings: $count';
  }

  @override
  String get readingHistoryUpdatedAutomatically => 'Updated automatically';

  @override
  String get readingHistoryNextRecommendedReading => 'Recommended next reading date';

  @override
  String readingHistoryDaysRemainingTemplate(int days) {
    return '$days days left to avoid automatically moving to higher tiers';
  }

  @override
  String get readingHistoryMonthJanuary => 'January';

  @override
  String get readingHistoryMonthFebruary => 'February';

  @override
  String get readingHistoryMonthMarch => 'March';

  @override
  String get readingHistoryMonthApril => 'April';

  @override
  String get readingHistoryMonthMay => 'May';

  @override
  String get readingHistoryMonthJune => 'June';

  @override
  String get readingHistoryMonthJuly => 'July';

  @override
  String get readingHistoryMonthAugust => 'August';

  @override
  String get readingHistoryMonthSeptember => 'September';

  @override
  String get readingHistoryMonthOctober => 'October';

  @override
  String get readingHistoryMonthNovember => 'November';

  @override
  String get readingHistoryMonthDecember => 'December';

  @override
  String get readingHistoryFilterTitle => 'Filter history';

  @override
  String get readingHistoryCustomize => 'Customize view';

  @override
  String readingHistoryAllFilterTemplate(int count) {
    return 'All ($count)';
  }

  @override
  String get readingHistoryMeterFilter => 'Main apartment meter';

  @override
  String get readingHistoryPeriodFilter => 'Filter by date (month / year)';

  @override
  String readingHistorySelectedPeriodTemplate(Object cycle) {
    return 'Cycle: $cycle';
  }

  @override
  String get readingHistoryCustomizeSheetTitle => 'Customize history filters';

  @override
  String get readingHistoryCustomizeSheetDescription =>
      'Choose how to view the available readings.';

  @override
  String get readingHistoryCustomizeMeterOption => 'By main meter';

  @override
  String get readingHistoryCustomizePeriodOption => 'By month and year';

  @override
  String get readingHistoryClearFilters => 'Clear filters';

  @override
  String get readingHistorySelectBillingPeriod => 'Select billing period';

  @override
  String get readingHistoryNoPeriodsAvailable => 'No billing periods are available to filter.';

  @override
  String get readingHistoryNoMatchingRecords => 'No readings match the selected filters.';

  @override
  String get readingHistoryLoading => 'Loading reading history…';

  @override
  String get readingHistoryLoadError => 'Unable to load reading history.';

  @override
  String get readingHistoryRetry => 'Retry';

  @override
  String get readingHistorySeriesTitle => 'Periodic reading history';

  @override
  String get readingHistoryDescendingOrder => 'Newest first';

  @override
  String readingHistoryCycleTemplate(Object cycle) {
    return 'Billing cycle $cycle';
  }

  @override
  String get readingHistoryLatestBadge => 'Latest';

  @override
  String get readingHistoryMethodOcr => 'Smart scan (OCR)';

  @override
  String get readingHistoryMethodManual => 'Manual entry';

  @override
  String get readingHistoryMethodVoice => 'Voice input';

  @override
  String get readingHistoryMethodSimulator => 'Simulator';

  @override
  String get readingHistoryCurrentReadingLabel => 'Current meter reading';

  @override
  String get readingHistoryNetMonthlyConsumptionLabel => 'Net monthly consumption';

  @override
  String get readingHistoryConsumptionDifferenceLabel => 'Consumption difference';

  @override
  String get readingHistoryEstimatedCostLabel => 'Estimated cost:';

  @override
  String get readingHistoryShowDetails => 'Show full details';

  @override
  String get readingHistoryHideDetails => 'Hide full details';

  @override
  String get readingHistoryEditReading => 'Edit reading';

  @override
  String get readingHistoryDeleteReading => 'Delete reading';

  @override
  String get readingHistoryPreviousReadingLabel => 'Previous reference reading:';

  @override
  String readingHistoryPreviousReadingValueTemplate(Object value, Object unit, Object date) {
    return '$value $unit ($date)';
  }

  @override
  String get readingHistoryDailyAverageLabel => 'Average daily consumption:';

  @override
  String readingHistoryDailyAverageTemplate(Object amount, Object unit) {
    return '$amount $unit / day';
  }

  @override
  String get readingHistoryFeesLabel => 'Sanitation and customer service fees:';

  @override
  String readingHistoryFeesTemplate(Object amount, Object currency) {
    return '$amount $currency';
  }

  @override
  String get readingHistoryAccuracyLabel => 'Accuracy and reliability:';

  @override
  String readingHistoryOcrVerifiedTemplate(Object percent) {
    return '$percent% image verified';
  }

  @override
  String get readingHistoryConsumptionEfficiencyLabel =>
      'Consumption efficiency vs. previous period:';

  @override
  String readingHistoryConsumptionDecreaseTemplate(Object percent) {
    return 'Consumption decreased by $percent%';
  }

  @override
  String get readingHistorySummerPeakLabel => 'Summer peak note:';

  @override
  String readingHistoryTierTemplate(int tier) {
    return 'Tier $tier';
  }

  @override
  String get readingHistoryEditUnavailable => 'Editing readings is not available in this phase.';

  @override
  String get readingHistoryAddPreviousMonth => 'Add reading for a previous month';

  @override
  String get readingHistoryDeleteUnavailable => 'Deleting readings is not available in this phase.';

  @override
  String get analyticsBrandName => 'Electricity Consumption';

  @override
  String get analyticsTitle => 'Consumption and Appliance Analytics';

  @override
  String get analyticsSubtitle => 'Track household loads and residential tariff tiers';

  @override
  String get analyticsOctober2023 => 'October 2023';

  @override
  String get analyticsSelectPeriod => 'Select month';

  @override
  String get analyticsCurrentTier => 'Current tariff tier';

  @override
  String analyticsTierTemplate(int tier) {
    return 'Tier $tier';
  }

  @override
  String get analyticsStableConsumption => 'Consumption is stable within the expected range';

  @override
  String get analyticsEstimatedBalance => 'Estimated balance';

  @override
  String get analyticsCurrencyUnit => 'EGP';

  @override
  String get analyticsDailyAverage => 'Daily average';

  @override
  String get analyticsKwhUnit => 'kWh';

  @override
  String get analyticsDailyCost => 'Daily cost';

  @override
  String get analyticsDailyCostUnit => 'EGP / day';

  @override
  String get analyticsEfficiency => 'Efficiency score';

  @override
  String get analyticsVeryGood => 'Very Good';

  @override
  String get analyticsLoadError => 'Analytics data could not be loaded.';

  @override
  String get retry => 'Retry';

  @override
  String get analyticsChartTitle => 'Consumption over time';

  @override
  String get analyticsChartSubtitle => 'Consumption rates during the current week';

  @override
  String get analyticsPeriodDaily => 'Daily';

  @override
  String get analyticsPeriodMonthly => 'Monthly';

  @override
  String get analyticsPeriodCompare => 'Compare periods';

  @override
  String get analyticsMonthlyUnavailable => 'Monthly analytics data is not available yet.';

  @override
  String get analyticsCompareUnavailable => 'Period comparison is not available yet.';

  @override
  String get analyticsPeakPrefix => 'Peak consumption: ';

  @override
  String analyticsPeakSuffixTemplate(Object weekday, Object unit) {
    return '$unit on $weekday due to prolonged air-conditioner use';
  }

  @override
  String get analyticsLegendPeak => 'Peak consumption';

  @override
  String get analyticsLegendModerate => 'Moderate';

  @override
  String get analyticsLegendEconomical => 'Economical';

  @override
  String get analyticsNoDailyData => 'Daily consumption data is unavailable.';

  @override
  String analyticsChartPointTemplate(Object weekday, Object value) {
    return '$weekday: $value kWh';
  }

  @override
  String get analyticsWeekdaySaturday => 'Saturday';

  @override
  String get analyticsWeekdaySunday => 'Sunday';

  @override
  String get analyticsWeekdayMonday => 'Monday';

  @override
  String get analyticsWeekdayTuesday => 'Tuesday';

  @override
  String get analyticsWeekdayWednesday => 'Wednesday';

  @override
  String get analyticsWeekdayThursday => 'Thursday';

  @override
  String get analyticsWeekdayFriday => 'Friday';

  @override
  String get analyticsApplianceDistributionTitle => 'Appliance consumption breakdown';

  @override
  String get analyticsApplianceDistributionSubtitle => 'Each appliance\'s share of your total bill';

  @override
  String analyticsActiveDevicesTemplate(int count) {
    return '$count active devices';
  }

  @override
  String get analyticsMonthlyKwhUnit => 'kWh / month';

  @override
  String analyticsMonthlyConsumptionTotalTemplate(Object amount, Object unit) {
    return 'Total monthly consumption: $amount $unit';
  }

  @override
  String analyticsPercentTemplate(Object percent) {
    return '$percent%';
  }

  @override
  String get analyticsApplianceLivingRoomAc => 'Living room AC';

  @override
  String get analyticsApplianceRefrigerator => 'Refrigerator';

  @override
  String get analyticsApplianceWaterHeater => 'Water heater';

  @override
  String get analyticsApplianceWashingMachine => 'Washing machine';

  @override
  String get analyticsApplianceLightingTv => 'Lighting and TV';

  @override
  String get analyticsSavingsTeaserTitle => 'Savings simulator';

  @override
  String analyticsSavingsTeaserPrefix(Object hours) {
    return 'Reduce AC usage by $hours hours daily to save up to ';
  }

  @override
  String get analyticsSavingsTeaserSuffix =>
      ' per month while staying within the current tariff tier.';

  @override
  String get analyticsSavingsTeaserCta => 'Try simulator now';

  @override
  String get budgetManagementTitle => 'Monthly Budget Management';

  @override
  String get budgetManagementSubtitle => 'Set a spending limit and automatic usage alerts';

  @override
  String get budgetInfoTooltip => 'Budget information';

  @override
  String get budgetInfoUnavailable => 'Budget information is not available yet.';

  @override
  String get budgetLoadError => 'Budget data could not be loaded.';

  @override
  String get budgetScenarioNormal => 'Normal (<80%)';

  @override
  String get budgetScenarioWarning => 'Warning (81%)';

  @override
  String get budgetScenarioCritical => 'Critical (100%+)';

  @override
  String get budgetStatusNormal => 'Ideal and stable consumption';

  @override
  String get budgetStatusWarning => 'Cautious consumption level';

  @override
  String get budgetStatusCritical => 'Critical budget limit exceeded';

  @override
  String get budgetStatusMessageNormal =>
      'Great: your consumption is within the budget’s safe range!';

  @override
  String get budgetStatusMessageWarning => 'Alert: you have exceeded 80% of your monthly budget!';

  @override
  String get budgetStatusMessageCritical =>
      'Critical warning: you have exceeded your budget limit!';

  @override
  String budgetConsumedPercent(int percent) {
    return '$percent% consumed';
  }

  @override
  String get budgetZeroAmount => 'EGP 0';

  @override
  String budgetAmountWithCurrency(Object amount) {
    return 'EGP $amount';
  }

  @override
  String budgetWarningThreshold(Object amount) {
    return 'Warning threshold (EGP $amount)';
  }

  @override
  String get budgetMetricCap => 'Budget cap';

  @override
  String get budgetMetricCurrentEstimate => 'Current estimate';

  @override
  String get budgetMetricAvailable => 'Available remaining';

  @override
  String get budgetMetricOverrun => 'Amount over budget';

  @override
  String get budgetCurrencyUnit => 'EGP';

  @override
  String budgetMetricCurrencyPercent(Object currency, int percent) {
    return '$currency ($percent%)';
  }

  @override
  String get budgetDailyNoteNormal =>
      'Your current spending rate leaves a comfortable financial safety margin through the end of the month.';

  @override
  String budgetDailyNoteWarning(int days) {
    return 'Spending is high. At the current pace, you may reach your budget cap in $days days.';
  }

  @override
  String get budgetDailyNoteWarningUnavailable => 'Spending is approaching the budget cap.';

  @override
  String budgetDailyNoteCritical(Object amount) {
    return 'The budget is exceeded by EGP $amount. Reduce unnecessary appliance use.';
  }

  @override
  String get budgetDailyNoteCriticalUnavailable => 'The budget cap has been exceeded.';

  @override
  String get budgetProjectionTitle => 'End-of-cycle forecast';

  @override
  String get budgetProjectionSafeBadge => 'Safe forecast';

  @override
  String get budgetProjectionOverBudgetBadge => 'Over budget';

  @override
  String get budgetProjectionEstimateLabel => 'Estimated cost at the end of the current cycle:';

  @override
  String get budgetProjectionWithinBudget => '(within budget)';

  @override
  String budgetProjectionSurplus(Object amount) {
    return 'Estimated surplus of EGP $amount for your budget';
  }

  @override
  String get budgetSettingsTitle => 'Budget settings and alerts';

  @override
  String get budgetActiveCycleBadge => 'Active cycle';

  @override
  String get budgetMonthlyCapLabel => 'Monthly budget cap';

  @override
  String get budgetMaximumSpendingHint => 'Maximum spending limit';

  @override
  String get budgetDecreaseCap => 'Decrease budget cap';

  @override
  String get budgetIncreaseCap => 'Increase budget cap';

  @override
  String get budgetCycleStartLabel => 'Billing cycle start day';

  @override
  String budgetCycleDayTitle(int day) {
    return 'Day $day of each month';
  }

  @override
  String get budgetCycleDayFirstDescription => 'Standard calendar cycle';

  @override
  String get budgetCycleDayFifteenthDescription => 'Mid-month cycle';

  @override
  String get budgetAlertPreferencesTitle => 'Advance alert preferences';

  @override
  String get budgetAlertPreventiveTitle => 'Early warning (80%)';

  @override
  String get budgetAlertPreventiveDescription =>
      'Alert as you approach the cap to help avoid a higher tariff tier';

  @override
  String get budgetAlertBreachTitle => 'Budget limit alert (100%)';

  @override
  String get budgetAlertBreachDescription =>
      'Immediate alert when the tracked budget limit is exceeded';

  @override
  String get budgetSettingsSaveButton => 'Save budget changes';

  @override
  String get budgetPreviewSettingsUpdated =>
      'Settings updated for this preview only; nothing was saved permanently.';

  @override
  String get budgetHouseholdTipTitle => 'Smart savings tip for your cycle';

  @override
  String budgetHouseholdTipBody(String appliances, int hours, String amount) {
    return 'Reducing $appliances use by $hours hour daily can save about $amount per month on your total bill.';
  }

  @override
  String get budgetHouseholdTipWaterHeater => 'water heater';

  @override
  String get budgetHouseholdTipAirConditioner => 'air conditioner';

  @override
  String get budgetHouseholdTipAnd => ' and ';

  @override
  String get appliancesScreenTitle => 'Electrical appliances';

  @override
  String get appliancesScreenSubtitle => 'Monitor household appliance efficiency and usage';

  @override
  String get appliancesFormAddTitle => 'Add a new electrical appliance';

  @override
  String get appliancesFormEditTitle => 'Edit appliance';

  @override
  String get appliancesFormDescription => 'Enter the appliance details below.';

  @override
  String get appliancesNameLabel => 'Appliance name';

  @override
  String get appliancesNameHint => 'Example: microwave, ceiling fan';

  @override
  String get appliancesCategoryLabel => 'Appliance category';

  @override
  String get appliancesPowerLabel => 'Power consumption (W)';

  @override
  String get appliancesPowerHint => '800';

  @override
  String get appliancesHoursLabel => 'Operating hours per day';

  @override
  String get appliancesHoursHint => '4';

  @override
  String get appliancesDaysLabel => 'Operating days per month';

  @override
  String get appliancesDaysHint => '30';

  @override
  String get appliancesFormRequired => 'This field is required.';

  @override
  String get appliancesPowerValidation => 'Enter a value from 1 to 10,000 W.';

  @override
  String get appliancesHoursValidation => 'Enter a value from 0 to 24 hours.';

  @override
  String get appliancesDaysValidation => 'Enter a whole number from 1 to 31 days.';

  @override
  String get appliancesFormSave => 'Save appliance';

  @override
  String get appliancesFormCancel => 'Cancel';

  @override
  String get appliancesDraftReadyFeedback =>
      'Appliance details are ready. Saving is not enabled yet.';

  @override
  String get appliancesBack => 'Back';

  @override
  String get appliancesAddShort => 'Add';

  @override
  String get appliancesAddButton => 'Add a new electrical appliance';

  @override
  String appliancesActiveCount(int count) {
    return '$count registered and active appliances';
  }

  @override
  String appliancesEfficiencyPercent(int percent) {
    return 'Consumption efficiency $percent%';
  }

  @override
  String get appliancesMonthlyConsumptionLabel => 'Total monthly consumption';

  @override
  String appliancesEstimatedCostTier(int tier) {
    return 'Estimated cost (Tier $tier)';
  }

  @override
  String get appliancesKwhPerMonth => 'kWh/month';

  @override
  String get appliancesEgpUnit => 'EGP';

  @override
  String appliancesLargestConsumer(String name, int percent) {
    return 'Largest consumer: $name ($percent%)';
  }

  @override
  String get appliancesAnalyzeTiers => 'Analyze tariff tiers';

  @override
  String appliancesFilterAll(int count) {
    return 'All ($count)';
  }

  @override
  String appliancesFilterCooling(int count) {
    return 'Cooling and air conditioning ($count)';
  }

  @override
  String get appliancesFilterCoolingLabel => 'Cooling and air conditioning';

  @override
  String get appliancesFilterKitchenCooking => 'Kitchen and cooking';

  @override
  String get appliancesFilterWaterLaundry => 'Water and laundry';

  @override
  String get appliancesCategoryCooling => 'Cooling';

  @override
  String get appliancesCategoryHeating => 'Heating';

  @override
  String get appliancesCategoryRefrigeration => 'Refrigeration';

  @override
  String get appliancesCategoryLighting => 'Lighting';

  @override
  String get appliancesCategoryEntertainment => 'Entertainment';

  @override
  String get appliancesCategoryCooking => 'Cooking';

  @override
  String get appliancesCategoryWaterPumps => 'Water pumps';

  @override
  String get appliancesCategoryOther => 'Other';

  @override
  String get appliancesNameLivingRoomAc => 'Living room air conditioner';

  @override
  String get appliancesNameRefrigerator => 'Home refrigerator';

  @override
  String get appliancesNameWaterHeater => 'Electric water heater';

  @override
  String get appliancesNameWashingMachine => 'Automatic washing machine';

  @override
  String get appliancesNameLightingAndTv => 'Lighting and smart TVs';

  @override
  String get appliancesSpecificationAc => '1.5 HP';

  @override
  String get appliancesSpecificationRefrigerator => 'No-frost, energy-saving';

  @override
  String get appliancesSpecificationWaterHeater => '50 L capacity';

  @override
  String get appliancesSpecificationWashingMachine => '7 kg load';

  @override
  String get appliancesSpecificationLightingAndTv => 'Smart LED + 55-inch TV';

  @override
  String get appliancesUsageAc => '8 hours daily (240 hours/month)';

  @override
  String get appliancesUsageRefrigerator => 'Continuous operation (24-hour cycling)';

  @override
  String get appliancesUsageWaterHeater => '2 hours daily (timer)';

  @override
  String get appliancesUsageWashingMachine => '4 cycles weekly (2 hours per cycle)';

  @override
  String get appliancesUsageLightingAndTv => '6 hours daily';

  @override
  String appliancesEfficiencyLabel(String label) {
    return 'Efficiency $label';
  }

  @override
  String appliancesPowerWatts(String power) {
    return '$power W';
  }

  @override
  String appliancesMonthlyUsage(String amount) {
    return '$amount kWh/month';
  }

  @override
  String appliancesMonthlyCost(String amount) {
    return '$amount EGP/month';
  }

  @override
  String get appliancesStatusActive => 'Active';

  @override
  String get appliancesWaterHeaterWarning => 'High consumption in winter';

  @override
  String get appliancesEditTooltip => 'Edit appliance';

  @override
  String get appliancesDeleteTooltip => 'Delete appliance';

  @override
  String get appliancesEmptyTitle => 'No appliances registered';

  @override
  String get appliancesEmptyDescription =>
      'Add an appliance to see its estimated monthly consumption.';

  @override
  String get appliancesLoadError => 'Could not load appliances. Please try again later.';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsSubtitle => 'Customize your account and app preferences';

  @override
  String get settingsNotificationsAction => 'Notifications';

  @override
  String get settingsProfileVerified => 'Verified personal account';

  @override
  String get settingsEditProfile => 'Edit profile';

  @override
  String get settingsDefaultMeterLabel => 'Default meter';

  @override
  String get settingsDefaultMeterName => 'Main apartment meter';

  @override
  String get settingsBillingSystemLabel => 'Billing system';

  @override
  String get settingsBillingSystemValue => 'Monthly deferred payment';

  @override
  String get settingsAccountPreferencesTitle => 'Account and data preferences';

  @override
  String get settingsLinkedMeters => 'Manage linked meters';

  @override
  String settingsMeterSummary(String meterNumber) {
    return 'Main apartment meter - $meterNumber';
  }

  @override
  String get settingsActiveMeter => 'Active meter';

  @override
  String get settingsTariffTitle => 'Electricity tariff and tiers';

  @override
  String settingsTariffSummary(String period) {
    return 'Official residential tariff $period';
  }

  @override
  String settingsTariffTier(int tier) {
    return 'Tier $tier';
  }

  @override
  String get settingsAppearanceLanguageTitle => 'Appearance and language';

  @override
  String get settingsAppearanceMode => 'Appearance mode';

  @override
  String get settingsLightModeActive => 'Light mode is active';

  @override
  String get settingsAppearanceLight => 'Light';

  @override
  String get settingsAppearanceDark => 'Dark';

  @override
  String get settingsAppearanceSystem => 'System';

  @override
  String get settingsLanguageLabel => 'App language';

  @override
  String get settingsLanguageDescription => 'Entire system interface';

  @override
  String get settingsLanguageArabicEgypt => 'Arabic (Egypt)';

  @override
  String get settingsLanguageEnglishUs => 'English (United States)';

  @override
  String get settingsCurrencyDigitsTitle => 'Currency and number format';

  @override
  String get settingsCurrencyDigitsValue => 'Egyptian pound (EGP) - Western Arabic digits';

  @override
  String get settingsNotificationsTitle => 'Notifications and smart alerts';

  @override
  String get settingsBudgetAlertTitle => 'Budget overrun alerts';

  @override
  String get settingsBudgetAlertDescription => 'Notify at 80% and 100% of the set limit';

  @override
  String get settingsReadingReminderTitle => 'Monthly meter reading reminder';

  @override
  String get settingsReadingReminderDescription =>
      'Recurring reminder on the 15th of each Gregorian month';

  @override
  String get settingsTariffAlertsTitle => 'Tier and energy-saving alerts';

  @override
  String get settingsTariffAlertsDescription => 'Alert when approaching the next higher tier';

  @override
  String get settingsAboutTitle => 'About and legal support';

  @override
  String get settingsDisclaimerTitle => 'Official disclaimer:';

  @override
  String get settingsDisclaimerBody =>
      'This app is an independent, indicative calculation tool to help consumers. It is not officially affiliated with the Egyptian Electricity Holding Company or the Electricity Utility (EgyptERA).';

  @override
  String get settingsPrivacyTerms => 'Privacy policy and terms of use';

  @override
  String get settingsHelpSupport => 'Help and technical support';

  @override
  String get settingsHelpSupportDescription => 'FAQs and contact the support team';

  @override
  String get settingsLogout => 'Log out';

  @override
  String get settingsDeleteAccount => 'Permanently delete account and recorded data';

  @override
  String get settingsDarkModeActive => 'Dark mode is active';

  @override
  String get settingsSystemModeActive => 'Following device appearance';

  @override
  String get settingsLoadError => 'Could not load Settings. Please try again later.';

  @override
  String get tariffManagementTitle => 'Settings';

  @override
  String get tariffManagementSubtitle => 'Customize your account and app preferences';

  @override
  String get tariffManagementNotificationsTooltip => 'Notifications';

  @override
  String get tariffManagementDisclaimerTitle => 'Important notice and disclaimer';

  @override
  String get tariffManagementDisclaimerBody =>
      'This system provides indicative prices and a customizable model for personal calculation and monitoring. It is not an official, binding government tariff.';

  @override
  String get tariffManagementActiveModel => 'Active and applied by default';

  @override
  String get tariffManagementModelTitle => 'Illustrative residential consumption tariff';

  @override
  String get tariffManagementModelSubtitle =>
      '(A progressive model for self-estimation that can be customized)';

  @override
  String get tariffManagementEffectiveDateLabel => 'Effective from';

  @override
  String get tariffManagementCalculationMethodLabel => 'Calculation method';

  @override
  String get tariffManagementCalculationMethodValue => 'Progressive (7 tiers)';

  @override
  String get tariffManagementCurrentUsage => 'Your estimated current consumption position:';

  @override
  String tariffManagementCurrentTierTemplate(Object tier, Object consumption) {
    return 'Tier $tier ($consumption kWh)';
  }

  @override
  String get tariffManagementUsageZero => '0 kWh';

  @override
  String get tariffManagementUsageHigh => '+650 kWh';

  @override
  String get tariffManagementUsageCurrentMarker => 'You are here';

  @override
  String get tariffManagementTiersTitle => 'Progressive tier structure and details';

  @override
  String tariffManagementTierCountTemplate(int count) {
    return '$count calculation levels';
  }

  @override
  String get tariffManagementTierOne => 'Tier one';

  @override
  String get tariffManagementTierTwo => 'Tier two';

  @override
  String get tariffManagementTierThree => 'Tier three';

  @override
  String get tariffManagementTierFour => 'Tier four';

  @override
  String get tariffManagementTierFive => 'Tier five';

  @override
  String get tariffManagementTierSixAndSeven => 'Tiers six and seven';

  @override
  String tariffManagementRangeTemplate(Object start, Object end) {
    return 'From $start to $end kWh';
  }

  @override
  String get tariffManagementAboveRange => 'Over 650 kWh (high consumption)';

  @override
  String get tariffManagementCurrencyUnit => 'EGP';

  @override
  String get tariffManagementPerKwh => 'per kWh';

  @override
  String get tariffManagementCurrentRange => 'Current range';

  @override
  String get tariffManagementActionsTitle => 'Edit and customize options';

  @override
  String get tariffManagementEditTiers => 'Edit current tier values and prices';

  @override
  String get tariffManagementNewModel => 'Create a new illustrative tariff model';

  @override
  String get tariffManagementHistoryTitle => 'Previous tariff versions';

  @override
  String get tariffManagementHistorySubtitle => 'For historical calculations';

  @override
  String get tariffManagementHistoryBody =>
      'Keeping versions makes it possible to recalculate previous bills using the prices that applied at the time, without changing recorded readings.';

  @override
  String tariffManagementReferenceVersionTemplate(Object start, Object end) {
    return 'Illustrative version ($start – $end)';
  }

  @override
  String tariffManagementReferenceDetailsTemplate(int count, Object minimum, Object maximum) {
    return '$count tiers • Average $minimum–$maximum EGP';
  }

  @override
  String tariffManagementPersonalVersionTemplate(int year) {
    return 'Personal sample version ($year)';
  }

  @override
  String tariffManagementPersonalDetailsTemplate(int count) {
    return '$count simplified tiers • Custom';
  }

  @override
  String get tariffManagementViewAction => 'View';

  @override
  String get tariffManagementEditTierFour => 'Edit tier four tariff';

  @override
  String get tariffManagementEditorDescription =>
      'Customize the price per kilowatt-hour for your local or estimated tariff.';

  @override
  String get tariffManagementPriceField => 'Price per kWh (EGP)';

  @override
  String get tariffManagementUpperLimitField => 'Tier consumption upper limit (kWh)';

  @override
  String get tariffManagementDecreasePrice => 'Decrease price';

  @override
  String get tariffManagementIncreasePrice => 'Increase price';

  @override
  String get tariffManagementSave => 'Save changes';

  @override
  String get tariffManagementCancel => 'Cancel';

  @override
  String get tariffManagementActionUnavailable => 'This demo action is not available yet.';
}

/// The translations for English, as used in the United States (`en_US`).
class AppLocalizationsEnUs extends AppLocalizationsEn {
  AppLocalizationsEnUs() : super('en_US');

  @override
  String get appTitle => 'Electricity Consumption Calculator';

  @override
  String get showPassword => 'Show password';

  @override
  String get hidePassword => 'Hide password';

  @override
  String get loading => 'Loading';

  @override
  String get invalidNumber => 'Enter a valid number';

  @override
  String get onboardingSkip => 'Skip';

  @override
  String get commonBack => 'Back';

  @override
  String get onboardingOcrStatus => 'Smart scanner (OCR)';

  @override
  String get onboardingAccuracy => '99.8% accurate';

  @override
  String get onboardingCurrentMeter => 'Current digital meter';

  @override
  String get onboardingAutoRecognition => 'Automatic number recognition';

  @override
  String get onboardingCaptured => 'Captured';

  @override
  String get onboardingTierInstant => 'Instant tier calculation';

  @override
  String onboardingTierExampleTemplate(Object limit) {
    return 'Illustrative tier 4 (up to $limit kWh)';
  }

  @override
  String get onboardingSampleTariffDisclaimer =>
      'Sample Illustrative Tariff — Requires Verification against Official EgyptERA Schedules';

  @override
  String get onboardingTrackTitle => 'Record your meter readings easily and accurately';

  @override
  String get onboardingTrackDescription =>
      'Capture a photo with OCR, enter a reading by voice, or record it manually. Avoid accumulated bills and rough estimates.';

  @override
  String get onboardingCameraFeatureTitle => 'Smart AI camera scanning';

  @override
  String get onboardingCameraFeatureDescription =>
      'Quick capture for mechanical dial or digital display meters';

  @override
  String get onboardingVoiceFeatureTitle => 'Quick voice entry for numbers';

  @override
  String get onboardingVoiceFeatureDescription =>
      'Speak the numbers directly without typing them by hand';

  @override
  String get onboardingAlertFeatureTitle => 'Alert for unusual readings';

  @override
  String get onboardingAlertFeatureDescription =>
      'Compare usage patterns and avoid unexplained tier jumps';

  @override
  String get onboardingAccuracyLabel => 'Accurate billing';

  @override
  String get onboardingNext => 'Next';

  @override
  String onboardingStepCount(int current, int total) {
    return 'Step $current of $total';
  }

  @override
  String get onboardingPrevious => 'Previous';

  @override
  String get onboardingBillTitle => 'Accurate calculations with Egyptian electricity tiers';

  @override
  String get onboardingBillDescription =>
      'Estimate your cost using Egypt’s progressive electricity tiers and see your target tier before the bill arrives.';

  @override
  String get onboardingBillIllustrativeDisclaimer =>
      'Illustrative sample values only — not an official tariff or bill calculation.';

  @override
  String get onboardingBillTargetTier => 'Current target tier';

  @override
  String get onboardingBillActive => 'Active now';

  @override
  String get onboardingBillEstimatedValue => 'Estimated usage value';

  @override
  String get onboardingBillCurrency => 'EGP';

  @override
  String get onboardingBillEquivalentBalance => 'Equivalent consumption';

  @override
  String get onboardingBillUsageUnit => 'kWh';

  @override
  String get onboardingBillSafetyIndicator => 'Tier safety indicator';

  @override
  String get onboardingBillFeesTitle => 'Additional fees included';

  @override
  String get onboardingBillFeesDescription =>
      'Support for service fees and government duties according to official updates.';

  @override
  String get onboardingBillProximityTitle => 'Know when a tier may change';

  @override
  String get onboardingBillProximityDescription =>
      'See how close you are to a higher priced tier and avoid unexpected charges.';

  @override
  String get onboardingBillSavingsTitle => 'Personalized saving guidance';

  @override
  String get onboardingBillSavingsDescription =>
      'Tips to help avoid the next tier based on when high consumption appliances are used.';

  @override
  String get onboardingBrandShort => 'Electricity Tracker';

  @override
  String get onboardingBudgetMonthly => 'Estimated monthly budget';

  @override
  String get onboardingBudgetRemaining => 'Remaining budget';

  @override
  String get onboardingBudgetCurrency => 'EGP';

  @override
  String get onboardingApplianceAirConditioner => 'AC';

  @override
  String get onboardingApplianceWaterHeater => 'Heater';

  @override
  String get onboardingApplianceRefrigerator => 'Fridge';

  @override
  String onboardingApplianceAmount(Object amount, Object currency) {
    return '$amount $currency';
  }

  @override
  String get onboardingBudgetTitle => 'Track your budget and control appliance use';

  @override
  String get onboardingBudgetDescription =>
      'Set a monthly electricity budget, get an early alert when you reach 80%, and discover which appliances use the most energy.';

  @override
  String get onboardingBudgetAlerts =>
      'Get early alerts before your budget runs out or usage moves into a higher tier.';

  @override
  String get onboardingBudgetSimulator =>
      'Explore usage scenarios to reduce your air conditioner hours each month.';

  @override
  String get onboardingBudgetStartNow => 'Start now for free';

  @override
  String get onboardingBudgetDisclaimer =>
      'Illustrative estimates to help you save based on Egypt’s official electricity tariffs.';

  @override
  String get welcomeSubtitle => 'Your smart assistant for managing and tracking home bills';

  @override
  String get welcomeLoginTitle => 'Log in';

  @override
  String get welcomeLoginGreeting => 'Welcome back. Enter your details to continue.';

  @override
  String get welcomeIdentifierLabel => 'Email or phone number';

  @override
  String get welcomeIdentifierHint => 'name@example.com';

  @override
  String get welcomePasswordLabel => 'Password';

  @override
  String get welcomePasswordHint => '••••••••';

  @override
  String get welcomeRememberMe => 'Remember me';

  @override
  String get welcomeForgotPassword => 'Forgot password?';

  @override
  String get welcomeContinueDivider => 'Or continue as a guest';

  @override
  String get welcomeGuest => 'Continue as guest and try the calculator';

  @override
  String get welcomeNoAccount => 'Don’t have an account?';

  @override
  String get welcomeCreateAccount => 'Create a new account';

  @override
  String get welcomePrivacy =>
      'Your meter data is stored locally and handled under Egyptian privacy policy.';

  @override
  String get createAccountTitle => 'Create your account';

  @override
  String get createAccountFullNameLabel => 'Full Name';

  @override
  String get createAccountFullNameHint => 'Enter your full name';

  @override
  String get createAccountEmailLabel => 'Email Address';

  @override
  String get createAccountEmailHint => 'name@example.com';

  @override
  String get createAccountPhoneLabel => 'Phone Number';

  @override
  String get createAccountPhoneHint => '+20 10 1234 5678';

  @override
  String get createAccountPasswordHint => 'Create a password';

  @override
  String get createAccountConfirmPasswordLabel => 'Confirm Password';

  @override
  String get createAccountConfirmPasswordHint => 'Re-enter your password';

  @override
  String get createAccountButton => 'Create Account';

  @override
  String get createAccountBackToLogin => 'Back to Login';

  @override
  String get homeBrand => 'Electricity Tracker';

  @override
  String get homeGovernment => 'Arab Republic of Egypt';

  @override
  String get homeNotifications => 'Notifications';

  @override
  String get homeDisclaimerTitle => 'Notice:';

  @override
  String get homeDisclaimer =>
      'Illustrative estimates for personal tracking and tariff tiers, not an official electricity bill.';

  @override
  String get homeGreeting => 'Hello, Ahmed Mostafa';

  @override
  String get homeGreetingDate => 'Sunday, 15 October 2023';

  @override
  String get homeAvatarInitials => 'AM';

  @override
  String get homeSmartMeter => 'Smart meter';

  @override
  String get homeCurrentConsumption => 'Current month consumption';

  @override
  String homeCurrentTierTemplate(Object start, Object end) {
    return 'Tier four ($start–$end kWh)';
  }

  @override
  String get homeTotalEnergy => 'Total energy consumed';

  @override
  String get homeEstimatedBill => 'Estimated bill';

  @override
  String get homeEnergyUnit => 'kWh';

  @override
  String get homeCurrency => 'EGP';

  @override
  String get homeMonthlyBudget => 'Monthly budget';

  @override
  String get homeBudgetWarning => 'Warning: over 80%';

  @override
  String get homeBudgetSpent => 'Spent';

  @override
  String get homeBudgetLimit => 'Maximum limit';

  @override
  String get homeBudgetRemaining => 'Remaining in this month’s budget:';

  @override
  String get homeQuickActions => 'Quick actions';

  @override
  String get homeMore => 'More';

  @override
  String get homeActionRecordReading => 'Record reading';

  @override
  String get homeActionScanMeter => 'Scan meter';

  @override
  String get homeActionVoiceEntry => 'Voice entry';

  @override
  String get homeActionCalculateBill => 'Calculate bill';

  @override
  String get homeConsumptionRate => 'Consumption trend';

  @override
  String get homeLastSevenDays => 'Last 7 days (kWh)';

  @override
  String get homeDaily => 'Daily';

  @override
  String get homeWeekly => 'Weekly';

  @override
  String get homeMonthly => 'Monthly';

  @override
  String get homeSaturday => 'Sat';

  @override
  String get homeSunday => 'Sun';

  @override
  String get homeMonday => 'Mon';

  @override
  String get homeTuesday => 'Tue';

  @override
  String get homeWednesday => 'Wed';

  @override
  String get homeThursday => 'Thu';

  @override
  String get homeToday => 'Today';

  @override
  String get homeTopAppliances => 'Top consuming appliances';

  @override
  String get homeDetails => 'Details';

  @override
  String get homeAirConditioner => 'Living room air conditioner';

  @override
  String get homeAirConditionerUsage => 'Average 7 hours daily';

  @override
  String get homeRefrigerator => '18 cubic foot refrigerator';

  @override
  String get homeRefrigeratorUsage => 'Runs continuously';

  @override
  String get homeWaterHeater => 'Electric water heater';

  @override
  String get homeWaterHeaterUsage => '2.5 hours daily';

  @override
  String get homeLastReading => 'Last meter reading';

  @override
  String get homeReadingDate => '12 October';

  @override
  String get homeNavHome => 'Home';

  @override
  String get homeNavReadings => 'Readings';

  @override
  String get homeNavAnalytics => 'Analytics';

  @override
  String get homeNavAppliances => 'Appliances';

  @override
  String get homeNavSettings => 'Settings';

  @override
  String onboardingBillTierRangeTemplate(Object tier, Object start, Object end) {
    return 'Tier $tier ($start–$end kWh)';
  }

  @override
  String onboardingBillTierLabelTemplate(Object tier) {
    return 'Tier $tier';
  }

  @override
  String onboardingBillTierRateTemplate(Object rate) {
    return '$rate p';
  }

  @override
  String onboardingBillPaisaRateTemplate(Object rate) {
    return '$rate piastres/kWh';
  }

  @override
  String onboardingBillRemainingTemplate(Object amount, Object tier) {
    return '$amount kWh left before tier $tier';
  }

  @override
  String onboardingBillThresholdTemplate(Object amount) {
    return '$amount kWh';
  }

  @override
  String onboardingBillCapacityTemplate(Object percent) {
    return '$percent of tier capacity';
  }

  @override
  String onboardingBudgetConsumedTemplate(Object percent) {
    return '$percent consumed';
  }

  @override
  String onboardingBudgetCapTemplate(Object amount, Object currency) {
    return 'Budget cap: $amount $currency';
  }

  @override
  String onboardingBudgetSavingsTemplate(Object amount, Object currency) {
    return 'Save up to $amount $currency this month';
  }

  @override
  String homeComparedPreviousTemplate(Object change) {
    return '$change compared with last month';
  }

  @override
  String homeDaysRemainingTemplate(Object days) {
    return '$days days remaining in the billing cycle';
  }

  @override
  String get readingsBack => 'Back';

  @override
  String get readingsTitle => 'Record a new reading';

  @override
  String get readingsActiveMeterLabel => 'Active meter:';

  @override
  String get readingsActiveMeterName => 'Main apartment meter';

  @override
  String get readingsNotificationsHelp => 'Notifications and help';

  @override
  String get readingsMethodManual => 'Manual';

  @override
  String get readingsMethodCamera => 'Scan with camera';

  @override
  String get readingsMethodVoice => 'Voice input';

  @override
  String get readingsManualInputLabel => 'Enter meter reading';

  @override
  String get readingsManualInputHint => 'Enter the reading in kWh; decimals are supported';

  @override
  String get readingsManualInputRequired => 'Enter a meter reading.';

  @override
  String get readingsManualInputConfirm => 'Use this reading';

  @override
  String get readingsDetectedMeterScreen => 'Detected meter display';

  @override
  String get readingsFlash => 'Flash';

  @override
  String get readingsRetake => 'Retake';

  @override
  String readingsOcrSuccess(int accuracy) {
    return 'Reading detected successfully ($accuracy% accuracy)';
  }

  @override
  String readingsOcrVersion(String version) {
    return 'OCR v$version';
  }

  @override
  String get readingsCurrentReading => 'Current confirmed reading';

  @override
  String get readingsEditableManually => 'Can be edited manually';

  @override
  String get readingsEnergyUnitParenthetical => '(kWh)';

  @override
  String readingsPreviousReadingTemplate(String date) {
    return 'Previous reading ($date):';
  }

  @override
  String get readingsConsumptionDifference => 'Net consumption difference:';

  @override
  String readingsTierTemplate(String tier) {
    return '(Tier $tier)';
  }

  @override
  String get readingsVerificationStatus =>
      'Reading is correct and consistent with your usual consumption rate';

  @override
  String get readingsDateTimeLabel => 'Reading date and time';

  @override
  String get readingsSelectDate => 'Select reading date';

  @override
  String get readingsSelectTime => 'Select reading time';

  @override
  String get readingsNotesLabel => 'Additional notes (optional)';

  @override
  String get readingsNotesHint => 'Add a note about this reading...';

  @override
  String get readingsSampleNotes => 'Regular mid-month reading';

  @override
  String get readingsVoiceInvitation => 'Or tap and speak to record the reading:';

  @override
  String get readingsVoiceSamplePhrase => '\"Fourteen thousand eight hundred and ninety-two\"';

  @override
  String get readingsSafetyWarning =>
      'Automatically extracted readings are not accepted without your review and manual confirmation to preserve the accuracy of tariff tier and monthly cost calculations.';

  @override
  String get readingsReviewConfirm => 'Review and confirm reading';

  @override
  String get readingsConfirmationPreviewMessage =>
      'This is a preview only; the reading was not saved.';

  @override
  String get readingsVoiceTitle => 'Voice reading input';

  @override
  String get readingsVoicePrompt => 'Speak your meter reading after tapping the microphone.';

  @override
  String get readingsVoiceInitializing => 'Preparing speech recognition…';

  @override
  String get readingsVoiceUnavailable => 'Speech recognition is unavailable on this device.';

  @override
  String get readingsVoicePermissionDenied =>
      'Microphone or speech recognition permission was denied. Allow access in Settings, then try again.';

  @override
  String get readingsVoiceError => 'Speech recognition encountered an error. Please try again.';

  @override
  String get readingsVoiceNoNumberDetected =>
      'No meter reading was found. Try speaking the reading again.';

  @override
  String get readingsVoiceMultipleNumbersDetected =>
      'More than one number was detected. Please say a single meter reading.';

  @override
  String get readingsVoiceInvalidDecimal => 'The decimal reading was unclear. Please try again.';

  @override
  String get readingsVoiceInvalidNumber =>
      'The recognized reading is not a valid number. Please try again.';

  @override
  String get readingsVoiceStart => 'Start listening';

  @override
  String get readingsVoiceStop => 'Stop listening';

  @override
  String get readingsVoiceListening => 'Listening… Speak now.';

  @override
  String get readingsVoiceRecognizedText => 'Recognized text';

  @override
  String get readingsVoiceWaitingForText => 'Your spoken words will appear here.';

  @override
  String readingsVoiceActiveLanguage(String language, String locale) {
    return 'Recognition language: $language ($locale)';
  }

  @override
  String get readingsVoiceLanguageArabic => 'Arabic';

  @override
  String get readingsVoiceLanguageEnglish => 'English';

  @override
  String get readingsVoiceLanguageSelector => 'Recognition language';

  @override
  String readingsVoiceLanguageFallback(String requestedLanguage, String activeLanguage) {
    return '$requestedLanguage speech recognition is unavailable. Using $activeLanguage instead.';
  }

  @override
  String get readingsVoiceLanguagesUnsupported =>
      'This device has no Arabic or English speech recognition language installed.';

  @override
  String get readingsVoiceRetry => 'Try again';

  @override
  String get billBreakdownTitle => 'Estimated bill details';

  @override
  String get billBreakdownBack => 'Back';

  @override
  String get billBreakdownExportPdf => 'Export PDF';

  @override
  String get billBreakdownShare => 'Share bill details';

  @override
  String get billBreakdownDisclaimerTitle => 'Illustrative regulatory notice';

  @override
  String get billBreakdownDisclaimerBody =>
      'This app provides estimates of electricity consumption and cost for personal tracking only. It is not an official electricity bill issued by a distribution company.';

  @override
  String billBreakdownActiveTierTemplate(int tier) {
    return 'Tier $tier (Active)';
  }

  @override
  String billBreakdownBillingPeriodTemplate(Object startDate, Object endDate, int days) {
    return '$startDate – $endDate ($days days)';
  }

  @override
  String get billBreakdownEstimatedTotal => 'Estimated total cost';

  @override
  String get billBreakdownConsumptionTotal => 'Total consumption';

  @override
  String get billBreakdownCalculationModel => 'Calculation model';

  @override
  String get billBreakdownTariffModel => 'Residential electricity tariff (progressive)';

  @override
  String get billBreakdownSavingsTitle => 'Smart tier-saving opportunity';

  @override
  String billBreakdownSavingsDescription(
    int activeTier,
    int reduction,
    int targetTier,
    int savings,
  ) {
    return 'Your current consumption is in tier $activeTier. If you reduce $reduction kWh, you could return to tier $targetTier and save an estimated $savings EGP.';
  }

  @override
  String get billBreakdownSavingsEstimateNote => 'Illustrative estimate only.';

  @override
  String get billBreakdownTariffSectionTitle => 'Progressive tariff breakdown';

  @override
  String get billBreakdownFeesTitle => 'Additional fees and regulatory charges';

  @override
  String billBreakdownCustomerServiceFeeForTier(int tier) {
    return 'Customer service (for tier $tier)';
  }

  @override
  String get billBreakdownMunicipalFees => 'Municipal stamps and cleaning fees';

  @override
  String billBreakdownConsumptionSubtotalTemplate(int usage) {
    return 'Energy consumption total ($usage kWh)';
  }

  @override
  String get billBreakdownPreviousAccumulatedFees => 'Previous stamps and accumulated differences';

  @override
  String get billBreakdownFinalEstimatedTotal => 'Estimated total';

  @override
  String get billBreakdownEditReading => 'Edit reading details';

  @override
  String get billBreakdownSaveToHistory => 'Save to history';

  @override
  String get billBreakdownHistoryUnavailable => 'Saving to history is not available yet.';

  @override
  String get billBreakdownTariffSimulationLabel => 'Simulation model';

  @override
  String get billBreakdownTierOne => 'Tier one';

  @override
  String get billBreakdownTierTwo => 'Tier two';

  @override
  String get billBreakdownTierThree => 'Tier three';

  @override
  String get billBreakdownTierFour => 'Tier four';

  @override
  String get billBreakdownTierFive => 'Tier five';

  @override
  String billBreakdownTierRangeTemplate(Object start, Object end) {
    return '$start – $end kWh';
  }

  @override
  String billBreakdownTierAllocationRateTemplate(Object allocated, Object rate) {
    return '$allocated kWh × $rate EGP/kWh';
  }

  @override
  String get billBreakdownTierActiveBadge => 'Current active tier';

  @override
  String get billBreakdownTierCompletedStatus => 'Fully completed';

  @override
  String billBreakdownTierProgressTemplate(Object allocated, Object capacity) {
    return '$allocated / $capacity kWh';
  }

  @override
  String billBreakdownTierRemainingTemplate(Object amount, int nextTier) {
    return '$amount kWh remaining before tier $nextTier';
  }

  @override
  String get billBreakdownTierUpcomingStatus => 'Not active in this cycle';

  @override
  String billBreakdownTierUsageTemplate(Object amount) {
    return '$amount kWh';
  }

  @override
  String get readingHistoryTitle => 'Reading history';

  @override
  String get readingHistoryActivityTitle => 'Periodic activity history';

  @override
  String readingHistoryTotalCountTemplate(int count) {
    return 'Total readings: $count';
  }

  @override
  String get readingHistoryUpdatedAutomatically => 'Updated automatically';

  @override
  String get readingHistoryNextRecommendedReading => 'Recommended next reading date';

  @override
  String readingHistoryDaysRemainingTemplate(int days) {
    return '$days days left to avoid automatically moving to higher tiers';
  }

  @override
  String get readingHistoryMonthJanuary => 'January';

  @override
  String get readingHistoryMonthFebruary => 'February';

  @override
  String get readingHistoryMonthMarch => 'March';

  @override
  String get readingHistoryMonthApril => 'April';

  @override
  String get readingHistoryMonthMay => 'May';

  @override
  String get readingHistoryMonthJune => 'June';

  @override
  String get readingHistoryMonthJuly => 'July';

  @override
  String get readingHistoryMonthAugust => 'August';

  @override
  String get readingHistoryMonthSeptember => 'September';

  @override
  String get readingHistoryMonthOctober => 'October';

  @override
  String get readingHistoryMonthNovember => 'November';

  @override
  String get readingHistoryMonthDecember => 'December';

  @override
  String get readingHistoryFilterTitle => 'Filter history';

  @override
  String get readingHistoryCustomize => 'Customize view';

  @override
  String readingHistoryAllFilterTemplate(int count) {
    return 'All ($count)';
  }

  @override
  String get readingHistoryMeterFilter => 'Main apartment meter';

  @override
  String get readingHistoryPeriodFilter => 'Filter by date (month / year)';

  @override
  String readingHistorySelectedPeriodTemplate(Object cycle) {
    return 'Cycle: $cycle';
  }

  @override
  String get readingHistoryCustomizeSheetTitle => 'Customize history filters';

  @override
  String get readingHistoryCustomizeSheetDescription =>
      'Choose how to view the available readings.';

  @override
  String get readingHistoryCustomizeMeterOption => 'By main meter';

  @override
  String get readingHistoryCustomizePeriodOption => 'By month and year';

  @override
  String get readingHistoryClearFilters => 'Clear filters';

  @override
  String get readingHistorySelectBillingPeriod => 'Select billing period';

  @override
  String get readingHistoryNoPeriodsAvailable => 'No billing periods are available to filter.';

  @override
  String get readingHistoryNoMatchingRecords => 'No readings match the selected filters.';

  @override
  String get readingHistoryLoading => 'Loading reading history…';

  @override
  String get readingHistoryLoadError => 'Unable to load reading history.';

  @override
  String get readingHistoryRetry => 'Retry';

  @override
  String get readingHistorySeriesTitle => 'Periodic reading history';

  @override
  String get readingHistoryDescendingOrder => 'Newest first';

  @override
  String readingHistoryCycleTemplate(Object cycle) {
    return 'Billing cycle $cycle';
  }

  @override
  String get readingHistoryLatestBadge => 'Latest';

  @override
  String get readingHistoryMethodOcr => 'Smart scan (OCR)';

  @override
  String get readingHistoryMethodManual => 'Manual entry';

  @override
  String get readingHistoryMethodVoice => 'Voice input';

  @override
  String get readingHistoryMethodSimulator => 'Simulator';

  @override
  String get readingHistoryCurrentReadingLabel => 'Current meter reading';

  @override
  String get readingHistoryNetMonthlyConsumptionLabel => 'Net monthly consumption';

  @override
  String get readingHistoryConsumptionDifferenceLabel => 'Consumption difference';

  @override
  String get readingHistoryEstimatedCostLabel => 'Estimated cost:';

  @override
  String get readingHistoryShowDetails => 'Show full details';

  @override
  String get readingHistoryHideDetails => 'Hide full details';

  @override
  String get readingHistoryEditReading => 'Edit reading';

  @override
  String get readingHistoryDeleteReading => 'Delete reading';

  @override
  String get readingHistoryPreviousReadingLabel => 'Previous reference reading:';

  @override
  String readingHistoryPreviousReadingValueTemplate(Object value, Object unit, Object date) {
    return '$value $unit ($date)';
  }

  @override
  String get readingHistoryDailyAverageLabel => 'Average daily consumption:';

  @override
  String readingHistoryDailyAverageTemplate(Object amount, Object unit) {
    return '$amount $unit / day';
  }

  @override
  String get readingHistoryFeesLabel => 'Sanitation and customer service fees:';

  @override
  String readingHistoryFeesTemplate(Object amount, Object currency) {
    return '$amount $currency';
  }

  @override
  String get readingHistoryAccuracyLabel => 'Accuracy and reliability:';

  @override
  String readingHistoryOcrVerifiedTemplate(Object percent) {
    return '$percent% image verified';
  }

  @override
  String get readingHistoryConsumptionEfficiencyLabel =>
      'Consumption efficiency vs. previous period:';

  @override
  String readingHistoryConsumptionDecreaseTemplate(Object percent) {
    return 'Consumption decreased by $percent%';
  }

  @override
  String get readingHistorySummerPeakLabel => 'Summer peak note:';

  @override
  String readingHistoryTierTemplate(int tier) {
    return 'Tier $tier';
  }

  @override
  String get readingHistoryEditUnavailable => 'Editing readings is not available in this phase.';

  @override
  String get readingHistoryAddPreviousMonth => 'Add reading for a previous month';

  @override
  String get readingHistoryDeleteUnavailable => 'Deleting readings is not available in this phase.';

  @override
  String get analyticsBrandName => 'Electricity Consumption';

  @override
  String get analyticsTitle => 'Consumption and Appliance Analytics';

  @override
  String get analyticsSubtitle => 'Track household loads and residential tariff tiers';

  @override
  String get analyticsOctober2023 => 'October 2023';

  @override
  String get analyticsSelectPeriod => 'Select month';

  @override
  String get analyticsCurrentTier => 'Current tariff tier';

  @override
  String analyticsTierTemplate(int tier) {
    return 'Tier $tier';
  }

  @override
  String get analyticsStableConsumption => 'Consumption is stable within the expected range';

  @override
  String get analyticsEstimatedBalance => 'Estimated balance';

  @override
  String get analyticsCurrencyUnit => 'EGP';

  @override
  String get analyticsDailyAverage => 'Daily average';

  @override
  String get analyticsKwhUnit => 'kWh';

  @override
  String get analyticsDailyCost => 'Daily cost';

  @override
  String get analyticsDailyCostUnit => 'EGP / day';

  @override
  String get analyticsEfficiency => 'Efficiency score';

  @override
  String get analyticsVeryGood => 'Very Good';

  @override
  String get analyticsLoadError => 'Analytics data could not be loaded.';

  @override
  String get retry => 'Retry';

  @override
  String get analyticsChartTitle => 'Consumption over time';

  @override
  String get analyticsChartSubtitle => 'Consumption rates during the current week';

  @override
  String get analyticsPeriodDaily => 'Daily';

  @override
  String get analyticsPeriodMonthly => 'Monthly';

  @override
  String get analyticsPeriodCompare => 'Compare periods';

  @override
  String get analyticsMonthlyUnavailable => 'Monthly analytics data is not available yet.';

  @override
  String get analyticsCompareUnavailable => 'Period comparison is not available yet.';

  @override
  String get analyticsPeakPrefix => 'Peak consumption: ';

  @override
  String analyticsPeakSuffixTemplate(Object weekday, Object unit) {
    return '$unit on $weekday due to prolonged air-conditioner use';
  }

  @override
  String get analyticsLegendPeak => 'Peak consumption';

  @override
  String get analyticsLegendModerate => 'Moderate';

  @override
  String get analyticsLegendEconomical => 'Economical';

  @override
  String get analyticsNoDailyData => 'Daily consumption data is unavailable.';

  @override
  String analyticsChartPointTemplate(Object weekday, Object value) {
    return '$weekday: $value kWh';
  }

  @override
  String get analyticsWeekdaySaturday => 'Saturday';

  @override
  String get analyticsWeekdaySunday => 'Sunday';

  @override
  String get analyticsWeekdayMonday => 'Monday';

  @override
  String get analyticsWeekdayTuesday => 'Tuesday';

  @override
  String get analyticsWeekdayWednesday => 'Wednesday';

  @override
  String get analyticsWeekdayThursday => 'Thursday';

  @override
  String get analyticsWeekdayFriday => 'Friday';

  @override
  String get analyticsApplianceDistributionTitle => 'Appliance consumption breakdown';

  @override
  String get analyticsApplianceDistributionSubtitle => 'Each appliance\'s share of your total bill';

  @override
  String analyticsActiveDevicesTemplate(int count) {
    return '$count active devices';
  }

  @override
  String get analyticsMonthlyKwhUnit => 'kWh / month';

  @override
  String analyticsMonthlyConsumptionTotalTemplate(Object amount, Object unit) {
    return 'Total monthly consumption: $amount $unit';
  }

  @override
  String analyticsPercentTemplate(Object percent) {
    return '$percent%';
  }

  @override
  String get analyticsApplianceLivingRoomAc => 'Living room AC';

  @override
  String get analyticsApplianceRefrigerator => 'Refrigerator';

  @override
  String get analyticsApplianceWaterHeater => 'Water heater';

  @override
  String get analyticsApplianceWashingMachine => 'Washing machine';

  @override
  String get analyticsApplianceLightingTv => 'Lighting and TV';

  @override
  String get analyticsSavingsTeaserTitle => 'Savings simulator';

  @override
  String analyticsSavingsTeaserPrefix(Object hours) {
    return 'Reduce AC usage by $hours hours daily to save up to ';
  }

  @override
  String get analyticsSavingsTeaserSuffix =>
      ' per month while staying within the current tariff tier.';

  @override
  String get analyticsSavingsTeaserCta => 'Try simulator now';

  @override
  String get budgetManagementTitle => 'Monthly Budget Management';

  @override
  String get budgetManagementSubtitle => 'Set a spending limit and automatic usage alerts';

  @override
  String get budgetInfoTooltip => 'Budget information';

  @override
  String get budgetInfoUnavailable => 'Budget information is not available yet.';

  @override
  String get budgetLoadError => 'Budget data could not be loaded.';

  @override
  String get budgetScenarioNormal => 'Normal (<80%)';

  @override
  String get budgetScenarioWarning => 'Warning (81%)';

  @override
  String get budgetScenarioCritical => 'Critical (100%+)';

  @override
  String get budgetStatusNormal => 'Ideal and stable consumption';

  @override
  String get budgetStatusWarning => 'Cautious consumption level';

  @override
  String get budgetStatusCritical => 'Critical budget limit exceeded';

  @override
  String get budgetStatusMessageNormal =>
      'Great: your consumption is within the budget’s safe range!';

  @override
  String get budgetStatusMessageWarning => 'Alert: you have exceeded 80% of your monthly budget!';

  @override
  String get budgetStatusMessageCritical =>
      'Critical warning: you have exceeded your budget limit!';

  @override
  String budgetConsumedPercent(int percent) {
    return '$percent% consumed';
  }

  @override
  String get budgetZeroAmount => 'EGP 0';

  @override
  String budgetAmountWithCurrency(Object amount) {
    return 'EGP $amount';
  }

  @override
  String budgetWarningThreshold(Object amount) {
    return 'Warning threshold (EGP $amount)';
  }

  @override
  String get budgetMetricCap => 'Budget cap';

  @override
  String get budgetMetricCurrentEstimate => 'Current estimate';

  @override
  String get budgetMetricAvailable => 'Available remaining';

  @override
  String get budgetMetricOverrun => 'Amount over budget';

  @override
  String get budgetCurrencyUnit => 'EGP';

  @override
  String budgetMetricCurrencyPercent(Object currency, int percent) {
    return '$currency ($percent%)';
  }

  @override
  String get budgetDailyNoteNormal =>
      'Your current spending rate leaves a comfortable financial safety margin through the end of the month.';

  @override
  String budgetDailyNoteWarning(int days) {
    return 'Spending is high. At the current pace, you may reach your budget cap in $days days.';
  }

  @override
  String get budgetDailyNoteWarningUnavailable => 'Spending is approaching the budget cap.';

  @override
  String budgetDailyNoteCritical(Object amount) {
    return 'The budget is exceeded by EGP $amount. Reduce unnecessary appliance use.';
  }

  @override
  String get budgetDailyNoteCriticalUnavailable => 'The budget cap has been exceeded.';

  @override
  String get budgetProjectionTitle => 'End-of-cycle forecast';

  @override
  String get budgetProjectionSafeBadge => 'Safe forecast';

  @override
  String get budgetProjectionOverBudgetBadge => 'Over budget';

  @override
  String get budgetProjectionEstimateLabel => 'Estimated cost at the end of the current cycle:';

  @override
  String get budgetProjectionWithinBudget => '(within budget)';

  @override
  String budgetProjectionSurplus(Object amount) {
    return 'Estimated surplus of EGP $amount for your budget';
  }

  @override
  String get budgetSettingsTitle => 'Budget settings and alerts';

  @override
  String get budgetActiveCycleBadge => 'Active cycle';

  @override
  String get budgetMonthlyCapLabel => 'Monthly budget cap';

  @override
  String get budgetMaximumSpendingHint => 'Maximum spending limit';

  @override
  String get budgetDecreaseCap => 'Decrease budget cap';

  @override
  String get budgetIncreaseCap => 'Increase budget cap';

  @override
  String get budgetCycleStartLabel => 'Billing cycle start day';

  @override
  String budgetCycleDayTitle(int day) {
    return 'Day $day of each month';
  }

  @override
  String get budgetCycleDayFirstDescription => 'Standard calendar cycle';

  @override
  String get budgetCycleDayFifteenthDescription => 'Mid-month cycle';

  @override
  String get budgetAlertPreferencesTitle => 'Advance alert preferences';

  @override
  String get budgetAlertPreventiveTitle => 'Early warning (80%)';

  @override
  String get budgetAlertPreventiveDescription =>
      'Alert as you approach the cap to help avoid a higher tariff tier';

  @override
  String get budgetAlertBreachTitle => 'Budget limit alert (100%)';

  @override
  String get budgetAlertBreachDescription =>
      'Immediate alert when the tracked budget limit is exceeded';

  @override
  String get budgetSettingsSaveButton => 'Save budget changes';

  @override
  String get budgetPreviewSettingsUpdated =>
      'Settings updated for this preview only; nothing was saved permanently.';

  @override
  String get budgetHouseholdTipTitle => 'Smart savings tip for your cycle';

  @override
  String budgetHouseholdTipBody(String appliances, int hours, String amount) {
    return 'Reducing $appliances use by $hours hour daily can save about $amount per month on your total bill.';
  }

  @override
  String get budgetHouseholdTipWaterHeater => 'water heater';

  @override
  String get budgetHouseholdTipAirConditioner => 'air conditioner';

  @override
  String get budgetHouseholdTipAnd => ' and ';

  @override
  String get appliancesScreenTitle => 'Electrical appliances';

  @override
  String get appliancesScreenSubtitle => 'Monitor household appliance efficiency and usage';

  @override
  String get appliancesFormAddTitle => 'Add a new electrical appliance';

  @override
  String get appliancesFormEditTitle => 'Edit appliance';

  @override
  String get appliancesFormDescription => 'Enter the appliance details below.';

  @override
  String get appliancesNameLabel => 'Appliance name';

  @override
  String get appliancesNameHint => 'Example: microwave, ceiling fan';

  @override
  String get appliancesCategoryLabel => 'Appliance category';

  @override
  String get appliancesPowerLabel => 'Power consumption (W)';

  @override
  String get appliancesPowerHint => '800';

  @override
  String get appliancesHoursLabel => 'Operating hours per day';

  @override
  String get appliancesHoursHint => '4';

  @override
  String get appliancesDaysLabel => 'Operating days per month';

  @override
  String get appliancesDaysHint => '30';

  @override
  String get appliancesFormRequired => 'This field is required.';

  @override
  String get appliancesPowerValidation => 'Enter a value from 1 to 10,000 W.';

  @override
  String get appliancesHoursValidation => 'Enter a value from 0 to 24 hours.';

  @override
  String get appliancesDaysValidation => 'Enter a whole number from 1 to 31 days.';

  @override
  String get appliancesFormSave => 'Save appliance';

  @override
  String get appliancesFormCancel => 'Cancel';

  @override
  String get appliancesDraftReadyFeedback =>
      'Appliance details are ready. Saving is not enabled yet.';

  @override
  String get appliancesBack => 'Back';

  @override
  String get appliancesAddShort => 'Add';

  @override
  String get appliancesAddButton => 'Add a new electrical appliance';

  @override
  String appliancesActiveCount(int count) {
    return '$count registered and active appliances';
  }

  @override
  String appliancesEfficiencyPercent(int percent) {
    return 'Consumption efficiency $percent%';
  }

  @override
  String get appliancesMonthlyConsumptionLabel => 'Total monthly consumption';

  @override
  String appliancesEstimatedCostTier(int tier) {
    return 'Estimated cost (Tier $tier)';
  }

  @override
  String get appliancesKwhPerMonth => 'kWh/month';

  @override
  String get appliancesEgpUnit => 'EGP';

  @override
  String appliancesLargestConsumer(String name, int percent) {
    return 'Largest consumer: $name ($percent%)';
  }

  @override
  String get appliancesAnalyzeTiers => 'Analyze tariff tiers';

  @override
  String appliancesFilterAll(int count) {
    return 'All ($count)';
  }

  @override
  String appliancesFilterCooling(int count) {
    return 'Cooling and air conditioning ($count)';
  }

  @override
  String get appliancesFilterCoolingLabel => 'Cooling and air conditioning';

  @override
  String get appliancesFilterKitchenCooking => 'Kitchen and cooking';

  @override
  String get appliancesFilterWaterLaundry => 'Water and laundry';

  @override
  String get appliancesCategoryCooling => 'Cooling';

  @override
  String get appliancesCategoryHeating => 'Heating';

  @override
  String get appliancesCategoryRefrigeration => 'Refrigeration';

  @override
  String get appliancesCategoryLighting => 'Lighting';

  @override
  String get appliancesCategoryEntertainment => 'Entertainment';

  @override
  String get appliancesCategoryCooking => 'Cooking';

  @override
  String get appliancesCategoryWaterPumps => 'Water pumps';

  @override
  String get appliancesCategoryOther => 'Other';

  @override
  String get appliancesNameLivingRoomAc => 'Living room air conditioner';

  @override
  String get appliancesNameRefrigerator => 'Home refrigerator';

  @override
  String get appliancesNameWaterHeater => 'Electric water heater';

  @override
  String get appliancesNameWashingMachine => 'Automatic washing machine';

  @override
  String get appliancesNameLightingAndTv => 'Lighting and smart TVs';

  @override
  String get appliancesSpecificationAc => '1.5 HP';

  @override
  String get appliancesSpecificationRefrigerator => 'No-frost, energy-saving';

  @override
  String get appliancesSpecificationWaterHeater => '50 L capacity';

  @override
  String get appliancesSpecificationWashingMachine => '7 kg load';

  @override
  String get appliancesSpecificationLightingAndTv => 'Smart LED + 55-inch TV';

  @override
  String get appliancesUsageAc => '8 hours daily (240 hours/month)';

  @override
  String get appliancesUsageRefrigerator => 'Continuous operation (24-hour cycling)';

  @override
  String get appliancesUsageWaterHeater => '2 hours daily (timer)';

  @override
  String get appliancesUsageWashingMachine => '4 cycles weekly (2 hours per cycle)';

  @override
  String get appliancesUsageLightingAndTv => '6 hours daily';

  @override
  String appliancesEfficiencyLabel(String label) {
    return 'Efficiency $label';
  }

  @override
  String appliancesPowerWatts(String power) {
    return '$power W';
  }

  @override
  String appliancesMonthlyUsage(String amount) {
    return '$amount kWh/month';
  }

  @override
  String appliancesMonthlyCost(String amount) {
    return '$amount EGP/month';
  }

  @override
  String get appliancesStatusActive => 'Active';

  @override
  String get appliancesWaterHeaterWarning => 'High consumption in winter';

  @override
  String get appliancesEditTooltip => 'Edit appliance';

  @override
  String get appliancesDeleteTooltip => 'Delete appliance';

  @override
  String get appliancesEmptyTitle => 'No appliances registered';

  @override
  String get appliancesEmptyDescription =>
      'Add an appliance to see its estimated monthly consumption.';

  @override
  String get appliancesLoadError => 'Could not load appliances. Please try again later.';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsSubtitle => 'Customize your account and app preferences';

  @override
  String get settingsNotificationsAction => 'Notifications';

  @override
  String get settingsProfileVerified => 'Verified personal account';

  @override
  String get settingsEditProfile => 'Edit profile';

  @override
  String get settingsDefaultMeterLabel => 'Default meter';

  @override
  String get settingsDefaultMeterName => 'Main apartment meter';

  @override
  String get settingsBillingSystemLabel => 'Billing system';

  @override
  String get settingsBillingSystemValue => 'Monthly deferred payment';

  @override
  String get settingsAccountPreferencesTitle => 'Account and data preferences';

  @override
  String get settingsLinkedMeters => 'Manage linked meters';

  @override
  String settingsMeterSummary(String meterNumber) {
    return 'Main apartment meter - $meterNumber';
  }

  @override
  String get settingsActiveMeter => 'Active meter';

  @override
  String get settingsTariffTitle => 'Electricity tariff and tiers';

  @override
  String settingsTariffSummary(String period) {
    return 'Official residential tariff $period';
  }

  @override
  String settingsTariffTier(int tier) {
    return 'Tier $tier';
  }

  @override
  String get settingsAppearanceLanguageTitle => 'Appearance and language';

  @override
  String get settingsAppearanceMode => 'Appearance mode';

  @override
  String get settingsLightModeActive => 'Light mode is active';

  @override
  String get settingsAppearanceLight => 'Light';

  @override
  String get settingsAppearanceDark => 'Dark';

  @override
  String get settingsAppearanceSystem => 'System';

  @override
  String get settingsLanguageLabel => 'App language';

  @override
  String get settingsLanguageDescription => 'Entire system interface';

  @override
  String get settingsLanguageArabicEgypt => 'Arabic (Egypt)';

  @override
  String get settingsLanguageEnglishUs => 'English (United States)';

  @override
  String get settingsCurrencyDigitsTitle => 'Currency and number format';

  @override
  String get settingsCurrencyDigitsValue => 'Egyptian pound (EGP) - Western Arabic digits';

  @override
  String get settingsNotificationsTitle => 'Notifications and smart alerts';

  @override
  String get settingsBudgetAlertTitle => 'Budget overrun alerts';

  @override
  String get settingsBudgetAlertDescription => 'Notify at 80% and 100% of the set limit';

  @override
  String get settingsReadingReminderTitle => 'Monthly meter reading reminder';

  @override
  String get settingsReadingReminderDescription =>
      'Recurring reminder on the 15th of each Gregorian month';

  @override
  String get settingsTariffAlertsTitle => 'Tier and energy-saving alerts';

  @override
  String get settingsTariffAlertsDescription => 'Alert when approaching the next higher tier';

  @override
  String get settingsAboutTitle => 'About and legal support';

  @override
  String get settingsDisclaimerTitle => 'Official disclaimer:';

  @override
  String get settingsDisclaimerBody =>
      'This app is an independent, indicative calculation tool to help consumers. It is not officially affiliated with the Egyptian Electricity Holding Company or the Electricity Utility (EgyptERA).';

  @override
  String get settingsPrivacyTerms => 'Privacy policy and terms of use';

  @override
  String get settingsHelpSupport => 'Help and technical support';

  @override
  String get settingsHelpSupportDescription => 'FAQs and contact the support team';

  @override
  String get settingsLogout => 'Log out';

  @override
  String get settingsDeleteAccount => 'Permanently delete account and recorded data';

  @override
  String get settingsDarkModeActive => 'Dark mode is active';

  @override
  String get settingsSystemModeActive => 'Following device appearance';

  @override
  String get settingsLoadError => 'Could not load Settings. Please try again later.';

  @override
  String get tariffManagementTitle => 'Settings';

  @override
  String get tariffManagementSubtitle => 'Customize your account and app preferences';

  @override
  String get tariffManagementNotificationsTooltip => 'Notifications';

  @override
  String get tariffManagementDisclaimerTitle => 'Important notice and disclaimer';

  @override
  String get tariffManagementDisclaimerBody =>
      'This system provides indicative prices and a customizable model for personal calculation and monitoring. It is not an official, binding government tariff.';

  @override
  String get tariffManagementActiveModel => 'Active and applied by default';

  @override
  String get tariffManagementModelTitle => 'Illustrative residential consumption tariff';

  @override
  String get tariffManagementModelSubtitle =>
      '(A progressive model for self-estimation that can be customized)';

  @override
  String get tariffManagementEffectiveDateLabel => 'Effective from';

  @override
  String get tariffManagementCalculationMethodLabel => 'Calculation method';

  @override
  String get tariffManagementCalculationMethodValue => 'Progressive (7 tiers)';

  @override
  String get tariffManagementCurrentUsage => 'Your estimated current consumption position:';

  @override
  String tariffManagementCurrentTierTemplate(Object tier, Object consumption) {
    return 'Tier $tier ($consumption kWh)';
  }

  @override
  String get tariffManagementUsageZero => '0 kWh';

  @override
  String get tariffManagementUsageHigh => '+650 kWh';

  @override
  String get tariffManagementUsageCurrentMarker => 'You are here';

  @override
  String get tariffManagementTiersTitle => 'Progressive tier structure and details';

  @override
  String tariffManagementTierCountTemplate(int count) {
    return '$count calculation levels';
  }

  @override
  String get tariffManagementTierOne => 'Tier one';

  @override
  String get tariffManagementTierTwo => 'Tier two';

  @override
  String get tariffManagementTierThree => 'Tier three';

  @override
  String get tariffManagementTierFour => 'Tier four';

  @override
  String get tariffManagementTierFive => 'Tier five';

  @override
  String get tariffManagementTierSixAndSeven => 'Tiers six and seven';

  @override
  String tariffManagementRangeTemplate(Object start, Object end) {
    return 'From $start to $end kWh';
  }

  @override
  String get tariffManagementAboveRange => 'Over 650 kWh (high consumption)';

  @override
  String get tariffManagementCurrencyUnit => 'EGP';

  @override
  String get tariffManagementPerKwh => 'per kWh';

  @override
  String get tariffManagementCurrentRange => 'Current range';

  @override
  String get tariffManagementActionsTitle => 'Edit and customize options';

  @override
  String get tariffManagementEditTiers => 'Edit current tier values and prices';

  @override
  String get tariffManagementNewModel => 'Create a new illustrative tariff model';

  @override
  String get tariffManagementHistoryTitle => 'Previous tariff versions';

  @override
  String get tariffManagementHistorySubtitle => 'For historical calculations';

  @override
  String get tariffManagementHistoryBody =>
      'Keeping versions makes it possible to recalculate previous bills using the prices that applied at the time, without changing recorded readings.';

  @override
  String tariffManagementReferenceVersionTemplate(Object start, Object end) {
    return 'Illustrative version ($start – $end)';
  }

  @override
  String tariffManagementReferenceDetailsTemplate(int count, Object minimum, Object maximum) {
    return '$count tiers • Average $minimum–$maximum EGP';
  }

  @override
  String tariffManagementPersonalVersionTemplate(int year) {
    return 'Personal sample version ($year)';
  }

  @override
  String tariffManagementPersonalDetailsTemplate(int count) {
    return '$count simplified tiers • Custom';
  }

  @override
  String get tariffManagementViewAction => 'View';

  @override
  String get tariffManagementEditTierFour => 'Edit tier four tariff';

  @override
  String get tariffManagementEditorDescription =>
      'Customize the price per kilowatt-hour for your local or estimated tariff.';

  @override
  String get tariffManagementPriceField => 'Price per kWh (EGP)';

  @override
  String get tariffManagementUpperLimitField => 'Tier consumption upper limit (kWh)';

  @override
  String get tariffManagementDecreasePrice => 'Decrease price';

  @override
  String get tariffManagementIncreasePrice => 'Increase price';

  @override
  String get tariffManagementSave => 'Save changes';

  @override
  String get tariffManagementCancel => 'Cancel';

  @override
  String get tariffManagementActionUnavailable => 'This demo action is not available yet.';
}
