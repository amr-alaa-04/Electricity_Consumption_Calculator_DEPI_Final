import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('ar', 'EG'),
    Locale('en'),
    Locale('en', 'US'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en_US, this message translates to:
  /// **'Electricity Consumption Calculator'**
  String get appTitle;

  /// No description provided for @showPassword.
  ///
  /// In en_US, this message translates to:
  /// **'Show password'**
  String get showPassword;

  /// No description provided for @hidePassword.
  ///
  /// In en_US, this message translates to:
  /// **'Hide password'**
  String get hidePassword;

  /// No description provided for @loading.
  ///
  /// In en_US, this message translates to:
  /// **'Loading'**
  String get loading;

  /// No description provided for @invalidNumber.
  ///
  /// In en_US, this message translates to:
  /// **'Enter a valid number'**
  String get invalidNumber;

  /// No description provided for @onboardingSkip.
  ///
  /// In en_US, this message translates to:
  /// **'Skip'**
  String get onboardingSkip;

  /// No description provided for @commonBack.
  ///
  /// In en_US, this message translates to:
  /// **'Back'**
  String get commonBack;

  /// No description provided for @onboardingOcrStatus.
  ///
  /// In en_US, this message translates to:
  /// **'Smart scanner (OCR)'**
  String get onboardingOcrStatus;

  /// No description provided for @onboardingAccuracy.
  ///
  /// In en_US, this message translates to:
  /// **'99.8% accurate'**
  String get onboardingAccuracy;

  /// No description provided for @onboardingCurrentMeter.
  ///
  /// In en_US, this message translates to:
  /// **'Current digital meter'**
  String get onboardingCurrentMeter;

  /// No description provided for @onboardingAutoRecognition.
  ///
  /// In en_US, this message translates to:
  /// **'Automatic number recognition'**
  String get onboardingAutoRecognition;

  /// No description provided for @onboardingCaptured.
  ///
  /// In en_US, this message translates to:
  /// **'Captured'**
  String get onboardingCaptured;

  /// No description provided for @onboardingTierInstant.
  ///
  /// In en_US, this message translates to:
  /// **'Instant tier calculation'**
  String get onboardingTierInstant;

  /// No description provided for @onboardingTierExampleTemplate.
  ///
  /// In en_US, this message translates to:
  /// **'Illustrative tier 4 (up to {limit} kWh)'**
  String onboardingTierExampleTemplate(Object limit);

  /// No description provided for @onboardingSampleTariffDisclaimer.
  ///
  /// In en_US, this message translates to:
  /// **'Sample Illustrative Tariff — Requires Verification against Official EgyptERA Schedules'**
  String get onboardingSampleTariffDisclaimer;

  /// No description provided for @onboardingTrackTitle.
  ///
  /// In en_US, this message translates to:
  /// **'Record your meter readings easily and accurately'**
  String get onboardingTrackTitle;

  /// No description provided for @onboardingTrackDescription.
  ///
  /// In en_US, this message translates to:
  /// **'Capture a photo with OCR, enter a reading by voice, or record it manually. Avoid accumulated bills and rough estimates.'**
  String get onboardingTrackDescription;

  /// No description provided for @onboardingCameraFeatureTitle.
  ///
  /// In en_US, this message translates to:
  /// **'Smart AI camera scanning'**
  String get onboardingCameraFeatureTitle;

  /// No description provided for @onboardingCameraFeatureDescription.
  ///
  /// In en_US, this message translates to:
  /// **'Quick capture for mechanical dial or digital display meters'**
  String get onboardingCameraFeatureDescription;

  /// No description provided for @onboardingVoiceFeatureTitle.
  ///
  /// In en_US, this message translates to:
  /// **'Quick voice entry for numbers'**
  String get onboardingVoiceFeatureTitle;

  /// No description provided for @onboardingVoiceFeatureDescription.
  ///
  /// In en_US, this message translates to:
  /// **'Speak the numbers directly without typing them by hand'**
  String get onboardingVoiceFeatureDescription;

  /// No description provided for @onboardingAlertFeatureTitle.
  ///
  /// In en_US, this message translates to:
  /// **'Alert for unusual readings'**
  String get onboardingAlertFeatureTitle;

  /// No description provided for @onboardingAlertFeatureDescription.
  ///
  /// In en_US, this message translates to:
  /// **'Compare usage patterns and avoid unexplained tier jumps'**
  String get onboardingAlertFeatureDescription;

  /// No description provided for @onboardingAccuracyLabel.
  ///
  /// In en_US, this message translates to:
  /// **'Accurate billing'**
  String get onboardingAccuracyLabel;

  /// No description provided for @onboardingNext.
  ///
  /// In en_US, this message translates to:
  /// **'Next'**
  String get onboardingNext;

  /// No description provided for @onboardingStepCount.
  ///
  /// In en_US, this message translates to:
  /// **'Step {current} of {total}'**
  String onboardingStepCount(int current, int total);

  /// No description provided for @onboardingPrevious.
  ///
  /// In en_US, this message translates to:
  /// **'Previous'**
  String get onboardingPrevious;

  /// No description provided for @onboardingBillTitle.
  ///
  /// In en_US, this message translates to:
  /// **'Accurate calculations with Egyptian electricity tiers'**
  String get onboardingBillTitle;

  /// No description provided for @onboardingBillDescription.
  ///
  /// In en_US, this message translates to:
  /// **'Estimate your cost using Egypt’s progressive electricity tiers and see your target tier before the bill arrives.'**
  String get onboardingBillDescription;

  /// No description provided for @onboardingBillIllustrativeDisclaimer.
  ///
  /// In en_US, this message translates to:
  /// **'Illustrative sample values only — not an official tariff or bill calculation.'**
  String get onboardingBillIllustrativeDisclaimer;

  /// No description provided for @onboardingBillTargetTier.
  ///
  /// In en_US, this message translates to:
  /// **'Current target tier'**
  String get onboardingBillTargetTier;

  /// No description provided for @onboardingBillActive.
  ///
  /// In en_US, this message translates to:
  /// **'Active now'**
  String get onboardingBillActive;

  /// No description provided for @onboardingBillEstimatedValue.
  ///
  /// In en_US, this message translates to:
  /// **'Estimated usage value'**
  String get onboardingBillEstimatedValue;

  /// No description provided for @onboardingBillCurrency.
  ///
  /// In en_US, this message translates to:
  /// **'EGP'**
  String get onboardingBillCurrency;

  /// No description provided for @onboardingBillEquivalentBalance.
  ///
  /// In en_US, this message translates to:
  /// **'Equivalent consumption'**
  String get onboardingBillEquivalentBalance;

  /// No description provided for @onboardingBillUsageUnit.
  ///
  /// In en_US, this message translates to:
  /// **'kWh'**
  String get onboardingBillUsageUnit;

  /// No description provided for @onboardingBillSafetyIndicator.
  ///
  /// In en_US, this message translates to:
  /// **'Tier safety indicator'**
  String get onboardingBillSafetyIndicator;

  /// No description provided for @onboardingBillFeesTitle.
  ///
  /// In en_US, this message translates to:
  /// **'Additional fees included'**
  String get onboardingBillFeesTitle;

  /// No description provided for @onboardingBillFeesDescription.
  ///
  /// In en_US, this message translates to:
  /// **'Support for service fees and government duties according to official updates.'**
  String get onboardingBillFeesDescription;

  /// No description provided for @onboardingBillProximityTitle.
  ///
  /// In en_US, this message translates to:
  /// **'Know when a tier may change'**
  String get onboardingBillProximityTitle;

  /// No description provided for @onboardingBillProximityDescription.
  ///
  /// In en_US, this message translates to:
  /// **'See how close you are to a higher priced tier and avoid unexpected charges.'**
  String get onboardingBillProximityDescription;

  /// No description provided for @onboardingBillSavingsTitle.
  ///
  /// In en_US, this message translates to:
  /// **'Personalized saving guidance'**
  String get onboardingBillSavingsTitle;

  /// No description provided for @onboardingBillSavingsDescription.
  ///
  /// In en_US, this message translates to:
  /// **'Tips to help avoid the next tier based on when high consumption appliances are used.'**
  String get onboardingBillSavingsDescription;

  /// No description provided for @onboardingBrandShort.
  ///
  /// In en_US, this message translates to:
  /// **'Electricity Tracker'**
  String get onboardingBrandShort;

  /// No description provided for @onboardingBudgetMonthly.
  ///
  /// In en_US, this message translates to:
  /// **'Estimated monthly budget'**
  String get onboardingBudgetMonthly;

  /// No description provided for @onboardingBudgetRemaining.
  ///
  /// In en_US, this message translates to:
  /// **'Remaining budget'**
  String get onboardingBudgetRemaining;

  /// No description provided for @onboardingBudgetCurrency.
  ///
  /// In en_US, this message translates to:
  /// **'EGP'**
  String get onboardingBudgetCurrency;

  /// No description provided for @onboardingApplianceAirConditioner.
  ///
  /// In en_US, this message translates to:
  /// **'AC'**
  String get onboardingApplianceAirConditioner;

  /// No description provided for @onboardingApplianceWaterHeater.
  ///
  /// In en_US, this message translates to:
  /// **'Heater'**
  String get onboardingApplianceWaterHeater;

  /// No description provided for @onboardingApplianceRefrigerator.
  ///
  /// In en_US, this message translates to:
  /// **'Fridge'**
  String get onboardingApplianceRefrigerator;

  /// No description provided for @onboardingApplianceAmount.
  ///
  /// In en_US, this message translates to:
  /// **'{amount} {currency}'**
  String onboardingApplianceAmount(Object amount, Object currency);

  /// No description provided for @onboardingBudgetTitle.
  ///
  /// In en_US, this message translates to:
  /// **'Track your budget and control appliance use'**
  String get onboardingBudgetTitle;

  /// No description provided for @onboardingBudgetDescription.
  ///
  /// In en_US, this message translates to:
  /// **'Set a monthly electricity budget, get an early alert when you reach 80%, and discover which appliances use the most energy.'**
  String get onboardingBudgetDescription;

  /// No description provided for @onboardingBudgetAlerts.
  ///
  /// In en_US, this message translates to:
  /// **'Get early alerts before your budget runs out or usage moves into a higher tier.'**
  String get onboardingBudgetAlerts;

  /// No description provided for @onboardingBudgetSimulator.
  ///
  /// In en_US, this message translates to:
  /// **'Explore usage scenarios to reduce your air conditioner hours each month.'**
  String get onboardingBudgetSimulator;

  /// No description provided for @onboardingBudgetStartNow.
  ///
  /// In en_US, this message translates to:
  /// **'Start now for free'**
  String get onboardingBudgetStartNow;

  /// No description provided for @onboardingBudgetDisclaimer.
  ///
  /// In en_US, this message translates to:
  /// **'Illustrative estimates to help you save based on Egypt’s official electricity tariffs.'**
  String get onboardingBudgetDisclaimer;

  /// No description provided for @welcomeSubtitle.
  ///
  /// In en_US, this message translates to:
  /// **'Your smart assistant for managing and tracking home bills'**
  String get welcomeSubtitle;

  /// No description provided for @welcomeLoginTitle.
  ///
  /// In en_US, this message translates to:
  /// **'Log in'**
  String get welcomeLoginTitle;

  /// No description provided for @welcomeLoginGreeting.
  ///
  /// In en_US, this message translates to:
  /// **'Welcome back. Enter your details to continue.'**
  String get welcomeLoginGreeting;

  /// No description provided for @welcomeIdentifierLabel.
  ///
  /// In en_US, this message translates to:
  /// **'Email or phone number'**
  String get welcomeIdentifierLabel;

  /// No description provided for @welcomeIdentifierHint.
  ///
  /// In en_US, this message translates to:
  /// **'name@example.com'**
  String get welcomeIdentifierHint;

  /// No description provided for @welcomePasswordLabel.
  ///
  /// In en_US, this message translates to:
  /// **'Password'**
  String get welcomePasswordLabel;

  /// No description provided for @welcomePasswordHint.
  ///
  /// In en_US, this message translates to:
  /// **'••••••••'**
  String get welcomePasswordHint;

  /// No description provided for @welcomeRememberMe.
  ///
  /// In en_US, this message translates to:
  /// **'Remember me'**
  String get welcomeRememberMe;

  /// No description provided for @welcomeForgotPassword.
  ///
  /// In en_US, this message translates to:
  /// **'Forgot password?'**
  String get welcomeForgotPassword;

  /// No description provided for @welcomeContinueDivider.
  ///
  /// In en_US, this message translates to:
  /// **'Or continue as a guest'**
  String get welcomeContinueDivider;

  /// No description provided for @welcomeGuest.
  ///
  /// In en_US, this message translates to:
  /// **'Continue as guest and try the calculator'**
  String get welcomeGuest;

  /// No description provided for @welcomeNoAccount.
  ///
  /// In en_US, this message translates to:
  /// **'Don’t have an account?'**
  String get welcomeNoAccount;

  /// No description provided for @welcomeCreateAccount.
  ///
  /// In en_US, this message translates to:
  /// **'Create a new account'**
  String get welcomeCreateAccount;

  /// No description provided for @welcomePrivacy.
  ///
  /// In en_US, this message translates to:
  /// **'Your meter data is stored locally and handled under Egyptian privacy policy.'**
  String get welcomePrivacy;

  /// No description provided for @createAccountTitle.
  ///
  /// In en_US, this message translates to:
  /// **'Create your account'**
  String get createAccountTitle;

  /// No description provided for @createAccountFullNameLabel.
  ///
  /// In en_US, this message translates to:
  /// **'Full Name'**
  String get createAccountFullNameLabel;

  /// No description provided for @createAccountFullNameHint.
  ///
  /// In en_US, this message translates to:
  /// **'Enter your full name'**
  String get createAccountFullNameHint;

  /// No description provided for @createAccountEmailLabel.
  ///
  /// In en_US, this message translates to:
  /// **'Email Address'**
  String get createAccountEmailLabel;

  /// No description provided for @createAccountEmailHint.
  ///
  /// In en_US, this message translates to:
  /// **'name@example.com'**
  String get createAccountEmailHint;

  /// No description provided for @createAccountPhoneLabel.
  ///
  /// In en_US, this message translates to:
  /// **'Phone Number'**
  String get createAccountPhoneLabel;

  /// No description provided for @createAccountPhoneHint.
  ///
  /// In en_US, this message translates to:
  /// **'+20 10 1234 5678'**
  String get createAccountPhoneHint;

  /// No description provided for @createAccountPasswordHint.
  ///
  /// In en_US, this message translates to:
  /// **'Create a password'**
  String get createAccountPasswordHint;

  /// No description provided for @createAccountConfirmPasswordLabel.
  ///
  /// In en_US, this message translates to:
  /// **'Confirm Password'**
  String get createAccountConfirmPasswordLabel;

  /// No description provided for @createAccountConfirmPasswordHint.
  ///
  /// In en_US, this message translates to:
  /// **'Re-enter your password'**
  String get createAccountConfirmPasswordHint;

  /// No description provided for @createAccountButton.
  ///
  /// In en_US, this message translates to:
  /// **'Create Account'**
  String get createAccountButton;

  /// No description provided for @createAccountBackToLogin.
  ///
  /// In en_US, this message translates to:
  /// **'Back to Login'**
  String get createAccountBackToLogin;

  /// No description provided for @homeBrand.
  ///
  /// In en_US, this message translates to:
  /// **'Electricity Tracker'**
  String get homeBrand;

  /// No description provided for @homeGovernment.
  ///
  /// In en_US, this message translates to:
  /// **'Arab Republic of Egypt'**
  String get homeGovernment;

  /// No description provided for @homeNotifications.
  ///
  /// In en_US, this message translates to:
  /// **'Notifications'**
  String get homeNotifications;

  /// No description provided for @homeDisclaimerTitle.
  ///
  /// In en_US, this message translates to:
  /// **'Notice:'**
  String get homeDisclaimerTitle;

  /// No description provided for @homeDisclaimer.
  ///
  /// In en_US, this message translates to:
  /// **'Illustrative estimates for personal tracking and tariff tiers, not an official electricity bill.'**
  String get homeDisclaimer;

  /// No description provided for @homeGreeting.
  ///
  /// In en_US, this message translates to:
  /// **'Hello, Ahmed Mostafa'**
  String get homeGreeting;

  /// No description provided for @homeGreetingDate.
  ///
  /// In en_US, this message translates to:
  /// **'Sunday, 15 October 2023'**
  String get homeGreetingDate;

  /// No description provided for @homeAvatarInitials.
  ///
  /// In en_US, this message translates to:
  /// **'AM'**
  String get homeAvatarInitials;

  /// No description provided for @homeSmartMeter.
  ///
  /// In en_US, this message translates to:
  /// **'Smart meter'**
  String get homeSmartMeter;

  /// No description provided for @homeCurrentConsumption.
  ///
  /// In en_US, this message translates to:
  /// **'Current month consumption'**
  String get homeCurrentConsumption;

  /// No description provided for @homeCurrentTierTemplate.
  ///
  /// In en_US, this message translates to:
  /// **'Tier four ({start}–{end} kWh)'**
  String homeCurrentTierTemplate(Object start, Object end);

  /// No description provided for @homeTotalEnergy.
  ///
  /// In en_US, this message translates to:
  /// **'Total energy consumed'**
  String get homeTotalEnergy;

  /// No description provided for @homeEstimatedBill.
  ///
  /// In en_US, this message translates to:
  /// **'Estimated bill'**
  String get homeEstimatedBill;

  /// No description provided for @homeEnergyUnit.
  ///
  /// In en_US, this message translates to:
  /// **'kWh'**
  String get homeEnergyUnit;

  /// No description provided for @homeCurrency.
  ///
  /// In en_US, this message translates to:
  /// **'EGP'**
  String get homeCurrency;

  /// No description provided for @homeMonthlyBudget.
  ///
  /// In en_US, this message translates to:
  /// **'Monthly budget'**
  String get homeMonthlyBudget;

  /// No description provided for @homeBudgetWarning.
  ///
  /// In en_US, this message translates to:
  /// **'Warning: over 80%'**
  String get homeBudgetWarning;

  /// No description provided for @homeBudgetSpent.
  ///
  /// In en_US, this message translates to:
  /// **'Spent'**
  String get homeBudgetSpent;

  /// No description provided for @homeBudgetLimit.
  ///
  /// In en_US, this message translates to:
  /// **'Maximum limit'**
  String get homeBudgetLimit;

  /// No description provided for @homeBudgetRemaining.
  ///
  /// In en_US, this message translates to:
  /// **'Remaining in this month’s budget:'**
  String get homeBudgetRemaining;

  /// No description provided for @homeQuickActions.
  ///
  /// In en_US, this message translates to:
  /// **'Quick actions'**
  String get homeQuickActions;

  /// No description provided for @homeMore.
  ///
  /// In en_US, this message translates to:
  /// **'More'**
  String get homeMore;

  /// No description provided for @homeActionRecordReading.
  ///
  /// In en_US, this message translates to:
  /// **'Record reading'**
  String get homeActionRecordReading;

  /// No description provided for @homeActionScanMeter.
  ///
  /// In en_US, this message translates to:
  /// **'Scan meter'**
  String get homeActionScanMeter;

  /// No description provided for @homeActionVoiceEntry.
  ///
  /// In en_US, this message translates to:
  /// **'Voice entry'**
  String get homeActionVoiceEntry;

  /// No description provided for @homeActionCalculateBill.
  ///
  /// In en_US, this message translates to:
  /// **'Calculate bill'**
  String get homeActionCalculateBill;

  /// No description provided for @homeConsumptionRate.
  ///
  /// In en_US, this message translates to:
  /// **'Consumption trend'**
  String get homeConsumptionRate;

  /// No description provided for @homeLastSevenDays.
  ///
  /// In en_US, this message translates to:
  /// **'Last 7 days (kWh)'**
  String get homeLastSevenDays;

  /// No description provided for @homeDaily.
  ///
  /// In en_US, this message translates to:
  /// **'Daily'**
  String get homeDaily;

  /// No description provided for @homeWeekly.
  ///
  /// In en_US, this message translates to:
  /// **'Weekly'**
  String get homeWeekly;

  /// No description provided for @homeMonthly.
  ///
  /// In en_US, this message translates to:
  /// **'Monthly'**
  String get homeMonthly;

  /// No description provided for @homeSaturday.
  ///
  /// In en_US, this message translates to:
  /// **'Sat'**
  String get homeSaturday;

  /// No description provided for @homeSunday.
  ///
  /// In en_US, this message translates to:
  /// **'Sun'**
  String get homeSunday;

  /// No description provided for @homeMonday.
  ///
  /// In en_US, this message translates to:
  /// **'Mon'**
  String get homeMonday;

  /// No description provided for @homeTuesday.
  ///
  /// In en_US, this message translates to:
  /// **'Tue'**
  String get homeTuesday;

  /// No description provided for @homeWednesday.
  ///
  /// In en_US, this message translates to:
  /// **'Wed'**
  String get homeWednesday;

  /// No description provided for @homeThursday.
  ///
  /// In en_US, this message translates to:
  /// **'Thu'**
  String get homeThursday;

  /// No description provided for @homeToday.
  ///
  /// In en_US, this message translates to:
  /// **'Today'**
  String get homeToday;

  /// No description provided for @homeTopAppliances.
  ///
  /// In en_US, this message translates to:
  /// **'Top consuming appliances'**
  String get homeTopAppliances;

  /// No description provided for @homeDetails.
  ///
  /// In en_US, this message translates to:
  /// **'Details'**
  String get homeDetails;

  /// No description provided for @homeAirConditioner.
  ///
  /// In en_US, this message translates to:
  /// **'Living room air conditioner'**
  String get homeAirConditioner;

  /// No description provided for @homeAirConditionerUsage.
  ///
  /// In en_US, this message translates to:
  /// **'Average 7 hours daily'**
  String get homeAirConditionerUsage;

  /// No description provided for @homeRefrigerator.
  ///
  /// In en_US, this message translates to:
  /// **'18 cubic foot refrigerator'**
  String get homeRefrigerator;

  /// No description provided for @homeRefrigeratorUsage.
  ///
  /// In en_US, this message translates to:
  /// **'Runs continuously'**
  String get homeRefrigeratorUsage;

  /// No description provided for @homeWaterHeater.
  ///
  /// In en_US, this message translates to:
  /// **'Electric water heater'**
  String get homeWaterHeater;

  /// No description provided for @homeWaterHeaterUsage.
  ///
  /// In en_US, this message translates to:
  /// **'2.5 hours daily'**
  String get homeWaterHeaterUsage;

  /// No description provided for @homeLastReading.
  ///
  /// In en_US, this message translates to:
  /// **'Last meter reading'**
  String get homeLastReading;

  /// No description provided for @homeReadingDate.
  ///
  /// In en_US, this message translates to:
  /// **'12 October'**
  String get homeReadingDate;

  /// No description provided for @homeNavHome.
  ///
  /// In en_US, this message translates to:
  /// **'Home'**
  String get homeNavHome;

  /// No description provided for @homeNavReadings.
  ///
  /// In en_US, this message translates to:
  /// **'Readings'**
  String get homeNavReadings;

  /// No description provided for @homeNavAnalytics.
  ///
  /// In en_US, this message translates to:
  /// **'Analytics'**
  String get homeNavAnalytics;

  /// No description provided for @homeNavAppliances.
  ///
  /// In en_US, this message translates to:
  /// **'Appliances'**
  String get homeNavAppliances;

  /// No description provided for @homeNavSettings.
  ///
  /// In en_US, this message translates to:
  /// **'Settings'**
  String get homeNavSettings;

  /// No description provided for @onboardingBillTierRangeTemplate.
  ///
  /// In en_US, this message translates to:
  /// **'Tier {tier} ({start}–{end} kWh)'**
  String onboardingBillTierRangeTemplate(Object tier, Object start, Object end);

  /// No description provided for @onboardingBillTierLabelTemplate.
  ///
  /// In en_US, this message translates to:
  /// **'Tier {tier}'**
  String onboardingBillTierLabelTemplate(Object tier);

  /// No description provided for @onboardingBillTierRateTemplate.
  ///
  /// In en_US, this message translates to:
  /// **'{rate} p'**
  String onboardingBillTierRateTemplate(Object rate);

  /// No description provided for @onboardingBillPaisaRateTemplate.
  ///
  /// In en_US, this message translates to:
  /// **'{rate} piastres/kWh'**
  String onboardingBillPaisaRateTemplate(Object rate);

  /// No description provided for @onboardingBillRemainingTemplate.
  ///
  /// In en_US, this message translates to:
  /// **'{amount} kWh left before tier {tier}'**
  String onboardingBillRemainingTemplate(Object amount, Object tier);

  /// No description provided for @onboardingBillThresholdTemplate.
  ///
  /// In en_US, this message translates to:
  /// **'{amount} kWh'**
  String onboardingBillThresholdTemplate(Object amount);

  /// No description provided for @onboardingBillCapacityTemplate.
  ///
  /// In en_US, this message translates to:
  /// **'{percent} of tier capacity'**
  String onboardingBillCapacityTemplate(Object percent);

  /// No description provided for @onboardingBudgetConsumedTemplate.
  ///
  /// In en_US, this message translates to:
  /// **'{percent} consumed'**
  String onboardingBudgetConsumedTemplate(Object percent);

  /// No description provided for @onboardingBudgetCapTemplate.
  ///
  /// In en_US, this message translates to:
  /// **'Budget cap: {amount} {currency}'**
  String onboardingBudgetCapTemplate(Object amount, Object currency);

  /// No description provided for @onboardingBudgetSavingsTemplate.
  ///
  /// In en_US, this message translates to:
  /// **'Save up to {amount} {currency} this month'**
  String onboardingBudgetSavingsTemplate(Object amount, Object currency);

  /// No description provided for @homeComparedPreviousTemplate.
  ///
  /// In en_US, this message translates to:
  /// **'{change} compared with last month'**
  String homeComparedPreviousTemplate(Object change);

  /// No description provided for @homeDaysRemainingTemplate.
  ///
  /// In en_US, this message translates to:
  /// **'{days} days remaining in the billing cycle'**
  String homeDaysRemainingTemplate(Object days);

  /// No description provided for @readingsBack.
  ///
  /// In en_US, this message translates to:
  /// **'Back'**
  String get readingsBack;

  /// No description provided for @readingsTitle.
  ///
  /// In en_US, this message translates to:
  /// **'Record a new reading'**
  String get readingsTitle;

  /// No description provided for @readingsActiveMeterLabel.
  ///
  /// In en_US, this message translates to:
  /// **'Active meter:'**
  String get readingsActiveMeterLabel;

  /// No description provided for @readingsActiveMeterName.
  ///
  /// In en_US, this message translates to:
  /// **'Main apartment meter'**
  String get readingsActiveMeterName;

  /// No description provided for @readingsNotificationsHelp.
  ///
  /// In en_US, this message translates to:
  /// **'Notifications and help'**
  String get readingsNotificationsHelp;

  /// No description provided for @readingsMethodManual.
  ///
  /// In en_US, this message translates to:
  /// **'Manual'**
  String get readingsMethodManual;

  /// No description provided for @readingsMethodCamera.
  ///
  /// In en_US, this message translates to:
  /// **'Scan with camera'**
  String get readingsMethodCamera;

  /// No description provided for @readingsMethodVoice.
  ///
  /// In en_US, this message translates to:
  /// **'Voice input'**
  String get readingsMethodVoice;

  /// No description provided for @readingsManualInputLabel.
  ///
  /// In en_US, this message translates to:
  /// **'Enter meter reading'**
  String get readingsManualInputLabel;

  /// No description provided for @readingsManualInputHint.
  ///
  /// In en_US, this message translates to:
  /// **'Enter the reading in kWh; decimals are supported'**
  String get readingsManualInputHint;

  /// No description provided for @readingsManualInputRequired.
  ///
  /// In en_US, this message translates to:
  /// **'Enter a meter reading.'**
  String get readingsManualInputRequired;

  /// No description provided for @readingsManualInputConfirm.
  ///
  /// In en_US, this message translates to:
  /// **'Use this reading'**
  String get readingsManualInputConfirm;

  /// No description provided for @readingsDetectedMeterScreen.
  ///
  /// In en_US, this message translates to:
  /// **'Detected meter display'**
  String get readingsDetectedMeterScreen;

  /// No description provided for @readingsFlash.
  ///
  /// In en_US, this message translates to:
  /// **'Flash'**
  String get readingsFlash;

  /// No description provided for @readingsRetake.
  ///
  /// In en_US, this message translates to:
  /// **'Retake'**
  String get readingsRetake;

  /// No description provided for @readingsOcrSuccess.
  ///
  /// In en_US, this message translates to:
  /// **'Reading detected successfully ({accuracy}% accuracy)'**
  String readingsOcrSuccess(int accuracy);

  /// No description provided for @readingsOcrVersion.
  ///
  /// In en_US, this message translates to:
  /// **'OCR v{version}'**
  String readingsOcrVersion(String version);

  /// No description provided for @readingsCurrentReading.
  ///
  /// In en_US, this message translates to:
  /// **'Current confirmed reading'**
  String get readingsCurrentReading;

  /// No description provided for @readingsEditableManually.
  ///
  /// In en_US, this message translates to:
  /// **'Can be edited manually'**
  String get readingsEditableManually;

  /// No description provided for @readingsEnergyUnitParenthetical.
  ///
  /// In en_US, this message translates to:
  /// **'(kWh)'**
  String get readingsEnergyUnitParenthetical;

  /// No description provided for @readingsPreviousReadingTemplate.
  ///
  /// In en_US, this message translates to:
  /// **'Previous reading ({date}):'**
  String readingsPreviousReadingTemplate(String date);

  /// No description provided for @readingsConsumptionDifference.
  ///
  /// In en_US, this message translates to:
  /// **'Net consumption difference:'**
  String get readingsConsumptionDifference;

  /// No description provided for @readingsTierTemplate.
  ///
  /// In en_US, this message translates to:
  /// **'(Tier {tier})'**
  String readingsTierTemplate(String tier);

  /// No description provided for @readingsVerificationStatus.
  ///
  /// In en_US, this message translates to:
  /// **'Reading is correct and consistent with your usual consumption rate'**
  String get readingsVerificationStatus;

  /// No description provided for @readingsDateTimeLabel.
  ///
  /// In en_US, this message translates to:
  /// **'Reading date and time'**
  String get readingsDateTimeLabel;

  /// No description provided for @readingsSelectDate.
  ///
  /// In en_US, this message translates to:
  /// **'Select reading date'**
  String get readingsSelectDate;

  /// No description provided for @readingsSelectTime.
  ///
  /// In en_US, this message translates to:
  /// **'Select reading time'**
  String get readingsSelectTime;

  /// No description provided for @readingsNotesLabel.
  ///
  /// In en_US, this message translates to:
  /// **'Additional notes (optional)'**
  String get readingsNotesLabel;

  /// No description provided for @readingsNotesHint.
  ///
  /// In en_US, this message translates to:
  /// **'Add a note about this reading...'**
  String get readingsNotesHint;

  /// No description provided for @readingsSampleNotes.
  ///
  /// In en_US, this message translates to:
  /// **'Regular mid-month reading'**
  String get readingsSampleNotes;

  /// No description provided for @readingsVoiceInvitation.
  ///
  /// In en_US, this message translates to:
  /// **'Or tap and speak to record the reading:'**
  String get readingsVoiceInvitation;

  /// No description provided for @readingsVoiceSamplePhrase.
  ///
  /// In en_US, this message translates to:
  /// **'\"Fourteen thousand eight hundred and ninety-two\"'**
  String get readingsVoiceSamplePhrase;

  /// No description provided for @readingsSafetyWarning.
  ///
  /// In en_US, this message translates to:
  /// **'Automatically extracted readings are not accepted without your review and manual confirmation to preserve the accuracy of tariff tier and monthly cost calculations.'**
  String get readingsSafetyWarning;

  /// No description provided for @readingsReviewConfirm.
  ///
  /// In en_US, this message translates to:
  /// **'Review and confirm reading'**
  String get readingsReviewConfirm;

  /// No description provided for @readingsConfirmationPreviewMessage.
  ///
  /// In en_US, this message translates to:
  /// **'This is a preview only; the reading was not saved.'**
  String get readingsConfirmationPreviewMessage;

  /// No description provided for @readingsVoiceTitle.
  ///
  /// In en_US, this message translates to:
  /// **'Voice reading input'**
  String get readingsVoiceTitle;

  /// No description provided for @readingsVoicePrompt.
  ///
  /// In en_US, this message translates to:
  /// **'Speak your meter reading after tapping the microphone.'**
  String get readingsVoicePrompt;

  /// No description provided for @readingsVoiceInitializing.
  ///
  /// In en_US, this message translates to:
  /// **'Preparing speech recognition…'**
  String get readingsVoiceInitializing;

  /// No description provided for @readingsVoiceUnavailable.
  ///
  /// In en_US, this message translates to:
  /// **'Speech recognition is unavailable on this device.'**
  String get readingsVoiceUnavailable;

  /// No description provided for @readingsVoicePermissionDenied.
  ///
  /// In en_US, this message translates to:
  /// **'Microphone or speech recognition permission was denied. Allow access in Settings, then try again.'**
  String get readingsVoicePermissionDenied;

  /// No description provided for @readingsVoiceError.
  ///
  /// In en_US, this message translates to:
  /// **'Speech recognition encountered an error. Please try again.'**
  String get readingsVoiceError;

  /// No description provided for @readingsVoiceNoNumberDetected.
  ///
  /// In en_US, this message translates to:
  /// **'No meter reading was found. Try speaking the reading again.'**
  String get readingsVoiceNoNumberDetected;

  /// No description provided for @readingsVoiceMultipleNumbersDetected.
  ///
  /// In en_US, this message translates to:
  /// **'More than one number was detected. Please say a single meter reading.'**
  String get readingsVoiceMultipleNumbersDetected;

  /// No description provided for @readingsVoiceInvalidDecimal.
  ///
  /// In en_US, this message translates to:
  /// **'The decimal reading was unclear. Please try again.'**
  String get readingsVoiceInvalidDecimal;

  /// No description provided for @readingsVoiceInvalidNumber.
  ///
  /// In en_US, this message translates to:
  /// **'The recognized reading is not a valid number. Please try again.'**
  String get readingsVoiceInvalidNumber;

  /// No description provided for @readingsVoiceStart.
  ///
  /// In en_US, this message translates to:
  /// **'Start listening'**
  String get readingsVoiceStart;

  /// No description provided for @readingsVoiceStop.
  ///
  /// In en_US, this message translates to:
  /// **'Stop listening'**
  String get readingsVoiceStop;

  /// No description provided for @readingsVoiceListening.
  ///
  /// In en_US, this message translates to:
  /// **'Listening… Speak now.'**
  String get readingsVoiceListening;

  /// No description provided for @readingsVoiceRecognizedText.
  ///
  /// In en_US, this message translates to:
  /// **'Recognized text'**
  String get readingsVoiceRecognizedText;

  /// No description provided for @readingsVoiceWaitingForText.
  ///
  /// In en_US, this message translates to:
  /// **'Your spoken words will appear here.'**
  String get readingsVoiceWaitingForText;

  /// No description provided for @readingsVoiceActiveLanguage.
  ///
  /// In en_US, this message translates to:
  /// **'Recognition language: {language} ({locale})'**
  String readingsVoiceActiveLanguage(String language, String locale);

  /// No description provided for @readingsVoiceLanguageArabic.
  ///
  /// In en_US, this message translates to:
  /// **'Arabic'**
  String get readingsVoiceLanguageArabic;

  /// No description provided for @readingsVoiceLanguageEnglish.
  ///
  /// In en_US, this message translates to:
  /// **'English'**
  String get readingsVoiceLanguageEnglish;

  /// No description provided for @readingsVoiceLanguageSelector.
  ///
  /// In en_US, this message translates to:
  /// **'Recognition language'**
  String get readingsVoiceLanguageSelector;

  /// No description provided for @readingsVoiceLanguageFallback.
  ///
  /// In en_US, this message translates to:
  /// **'{requestedLanguage} speech recognition is unavailable. Using {activeLanguage} instead.'**
  String readingsVoiceLanguageFallback(String requestedLanguage, String activeLanguage);

  /// No description provided for @readingsVoiceLanguagesUnsupported.
  ///
  /// In en_US, this message translates to:
  /// **'This device has no Arabic or English speech recognition language installed.'**
  String get readingsVoiceLanguagesUnsupported;

  /// No description provided for @readingsVoiceRetry.
  ///
  /// In en_US, this message translates to:
  /// **'Try again'**
  String get readingsVoiceRetry;

  /// No description provided for @billBreakdownTitle.
  ///
  /// In en_US, this message translates to:
  /// **'Estimated bill details'**
  String get billBreakdownTitle;

  /// No description provided for @billBreakdownBack.
  ///
  /// In en_US, this message translates to:
  /// **'Back'**
  String get billBreakdownBack;

  /// No description provided for @billBreakdownExportPdf.
  ///
  /// In en_US, this message translates to:
  /// **'Export PDF'**
  String get billBreakdownExportPdf;

  /// No description provided for @billBreakdownShare.
  ///
  /// In en_US, this message translates to:
  /// **'Share bill details'**
  String get billBreakdownShare;

  /// No description provided for @billBreakdownDisclaimerTitle.
  ///
  /// In en_US, this message translates to:
  /// **'Illustrative regulatory notice'**
  String get billBreakdownDisclaimerTitle;

  /// No description provided for @billBreakdownDisclaimerBody.
  ///
  /// In en_US, this message translates to:
  /// **'This app provides estimates of electricity consumption and cost for personal tracking only. It is not an official electricity bill issued by a distribution company.'**
  String get billBreakdownDisclaimerBody;

  /// No description provided for @billBreakdownActiveTierTemplate.
  ///
  /// In en_US, this message translates to:
  /// **'Tier {tier} (Active)'**
  String billBreakdownActiveTierTemplate(int tier);

  /// No description provided for @billBreakdownBillingPeriodTemplate.
  ///
  /// In en_US, this message translates to:
  /// **'{startDate} – {endDate} ({days} days)'**
  String billBreakdownBillingPeriodTemplate(Object startDate, Object endDate, int days);

  /// No description provided for @billBreakdownEstimatedTotal.
  ///
  /// In en_US, this message translates to:
  /// **'Estimated total cost'**
  String get billBreakdownEstimatedTotal;

  /// No description provided for @billBreakdownConsumptionTotal.
  ///
  /// In en_US, this message translates to:
  /// **'Total consumption'**
  String get billBreakdownConsumptionTotal;

  /// No description provided for @billBreakdownCalculationModel.
  ///
  /// In en_US, this message translates to:
  /// **'Calculation model'**
  String get billBreakdownCalculationModel;

  /// No description provided for @billBreakdownTariffModel.
  ///
  /// In en_US, this message translates to:
  /// **'Residential electricity tariff (progressive)'**
  String get billBreakdownTariffModel;

  /// No description provided for @billBreakdownSavingsTitle.
  ///
  /// In en_US, this message translates to:
  /// **'Smart tier-saving opportunity'**
  String get billBreakdownSavingsTitle;

  /// No description provided for @billBreakdownSavingsDescription.
  ///
  /// In en_US, this message translates to:
  /// **'Your current consumption is in tier {activeTier}. If you reduce {reduction} kWh, you could return to tier {targetTier} and save an estimated {savings} EGP.'**
  String billBreakdownSavingsDescription(
    int activeTier,
    int reduction,
    int targetTier,
    int savings,
  );

  /// No description provided for @billBreakdownSavingsEstimateNote.
  ///
  /// In en_US, this message translates to:
  /// **'Illustrative estimate only.'**
  String get billBreakdownSavingsEstimateNote;

  /// No description provided for @billBreakdownTariffSectionTitle.
  ///
  /// In en_US, this message translates to:
  /// **'Progressive tariff breakdown'**
  String get billBreakdownTariffSectionTitle;

  /// No description provided for @billBreakdownFeesTitle.
  ///
  /// In en_US, this message translates to:
  /// **'Additional fees and regulatory charges'**
  String get billBreakdownFeesTitle;

  /// No description provided for @billBreakdownCustomerServiceFeeForTier.
  ///
  /// In en_US, this message translates to:
  /// **'Customer service (for tier {tier})'**
  String billBreakdownCustomerServiceFeeForTier(int tier);

  /// No description provided for @billBreakdownMunicipalFees.
  ///
  /// In en_US, this message translates to:
  /// **'Municipal stamps and cleaning fees'**
  String get billBreakdownMunicipalFees;

  /// No description provided for @billBreakdownConsumptionSubtotalTemplate.
  ///
  /// In en_US, this message translates to:
  /// **'Energy consumption total ({usage} kWh)'**
  String billBreakdownConsumptionSubtotalTemplate(int usage);

  /// No description provided for @billBreakdownPreviousAccumulatedFees.
  ///
  /// In en_US, this message translates to:
  /// **'Previous stamps and accumulated differences'**
  String get billBreakdownPreviousAccumulatedFees;

  /// No description provided for @billBreakdownFinalEstimatedTotal.
  ///
  /// In en_US, this message translates to:
  /// **'Estimated total'**
  String get billBreakdownFinalEstimatedTotal;

  /// No description provided for @billBreakdownEditReading.
  ///
  /// In en_US, this message translates to:
  /// **'Edit reading details'**
  String get billBreakdownEditReading;

  /// No description provided for @billBreakdownSaveToHistory.
  ///
  /// In en_US, this message translates to:
  /// **'Save to history'**
  String get billBreakdownSaveToHistory;

  /// No description provided for @billBreakdownHistoryUnavailable.
  ///
  /// In en_US, this message translates to:
  /// **'Saving to history is not available yet.'**
  String get billBreakdownHistoryUnavailable;

  /// No description provided for @billBreakdownTariffSimulationLabel.
  ///
  /// In en_US, this message translates to:
  /// **'Simulation model'**
  String get billBreakdownTariffSimulationLabel;

  /// No description provided for @billBreakdownTierOne.
  ///
  /// In en_US, this message translates to:
  /// **'Tier one'**
  String get billBreakdownTierOne;

  /// No description provided for @billBreakdownTierTwo.
  ///
  /// In en_US, this message translates to:
  /// **'Tier two'**
  String get billBreakdownTierTwo;

  /// No description provided for @billBreakdownTierThree.
  ///
  /// In en_US, this message translates to:
  /// **'Tier three'**
  String get billBreakdownTierThree;

  /// No description provided for @billBreakdownTierFour.
  ///
  /// In en_US, this message translates to:
  /// **'Tier four'**
  String get billBreakdownTierFour;

  /// No description provided for @billBreakdownTierFive.
  ///
  /// In en_US, this message translates to:
  /// **'Tier five'**
  String get billBreakdownTierFive;

  /// No description provided for @billBreakdownTierRangeTemplate.
  ///
  /// In en_US, this message translates to:
  /// **'{start} – {end} kWh'**
  String billBreakdownTierRangeTemplate(Object start, Object end);

  /// No description provided for @billBreakdownTierAllocationRateTemplate.
  ///
  /// In en_US, this message translates to:
  /// **'{allocated} kWh × {rate} EGP/kWh'**
  String billBreakdownTierAllocationRateTemplate(Object allocated, Object rate);

  /// No description provided for @billBreakdownTierActiveBadge.
  ///
  /// In en_US, this message translates to:
  /// **'Current active tier'**
  String get billBreakdownTierActiveBadge;

  /// No description provided for @billBreakdownTierCompletedStatus.
  ///
  /// In en_US, this message translates to:
  /// **'Fully completed'**
  String get billBreakdownTierCompletedStatus;

  /// No description provided for @billBreakdownTierProgressTemplate.
  ///
  /// In en_US, this message translates to:
  /// **'{allocated} / {capacity} kWh'**
  String billBreakdownTierProgressTemplate(Object allocated, Object capacity);

  /// No description provided for @billBreakdownTierRemainingTemplate.
  ///
  /// In en_US, this message translates to:
  /// **'{amount} kWh remaining before tier {nextTier}'**
  String billBreakdownTierRemainingTemplate(Object amount, int nextTier);

  /// No description provided for @billBreakdownTierUpcomingStatus.
  ///
  /// In en_US, this message translates to:
  /// **'Not active in this cycle'**
  String get billBreakdownTierUpcomingStatus;

  /// No description provided for @billBreakdownTierUsageTemplate.
  ///
  /// In en_US, this message translates to:
  /// **'{amount} kWh'**
  String billBreakdownTierUsageTemplate(Object amount);

  /// No description provided for @readingHistoryTitle.
  ///
  /// In en_US, this message translates to:
  /// **'Reading history'**
  String get readingHistoryTitle;

  /// No description provided for @readingHistoryActivityTitle.
  ///
  /// In en_US, this message translates to:
  /// **'Periodic activity history'**
  String get readingHistoryActivityTitle;

  /// No description provided for @readingHistoryTotalCountTemplate.
  ///
  /// In en_US, this message translates to:
  /// **'Total readings: {count}'**
  String readingHistoryTotalCountTemplate(int count);

  /// No description provided for @readingHistoryUpdatedAutomatically.
  ///
  /// In en_US, this message translates to:
  /// **'Updated automatically'**
  String get readingHistoryUpdatedAutomatically;

  /// No description provided for @readingHistoryNextRecommendedReading.
  ///
  /// In en_US, this message translates to:
  /// **'Recommended next reading date'**
  String get readingHistoryNextRecommendedReading;

  /// No description provided for @readingHistoryDaysRemainingTemplate.
  ///
  /// In en_US, this message translates to:
  /// **'{days} days left to avoid automatically moving to higher tiers'**
  String readingHistoryDaysRemainingTemplate(int days);

  /// No description provided for @readingHistoryMonthJanuary.
  ///
  /// In en_US, this message translates to:
  /// **'January'**
  String get readingHistoryMonthJanuary;

  /// No description provided for @readingHistoryMonthFebruary.
  ///
  /// In en_US, this message translates to:
  /// **'February'**
  String get readingHistoryMonthFebruary;

  /// No description provided for @readingHistoryMonthMarch.
  ///
  /// In en_US, this message translates to:
  /// **'March'**
  String get readingHistoryMonthMarch;

  /// No description provided for @readingHistoryMonthApril.
  ///
  /// In en_US, this message translates to:
  /// **'April'**
  String get readingHistoryMonthApril;

  /// No description provided for @readingHistoryMonthMay.
  ///
  /// In en_US, this message translates to:
  /// **'May'**
  String get readingHistoryMonthMay;

  /// No description provided for @readingHistoryMonthJune.
  ///
  /// In en_US, this message translates to:
  /// **'June'**
  String get readingHistoryMonthJune;

  /// No description provided for @readingHistoryMonthJuly.
  ///
  /// In en_US, this message translates to:
  /// **'July'**
  String get readingHistoryMonthJuly;

  /// No description provided for @readingHistoryMonthAugust.
  ///
  /// In en_US, this message translates to:
  /// **'August'**
  String get readingHistoryMonthAugust;

  /// No description provided for @readingHistoryMonthSeptember.
  ///
  /// In en_US, this message translates to:
  /// **'September'**
  String get readingHistoryMonthSeptember;

  /// No description provided for @readingHistoryMonthOctober.
  ///
  /// In en_US, this message translates to:
  /// **'October'**
  String get readingHistoryMonthOctober;

  /// No description provided for @readingHistoryMonthNovember.
  ///
  /// In en_US, this message translates to:
  /// **'November'**
  String get readingHistoryMonthNovember;

  /// No description provided for @readingHistoryMonthDecember.
  ///
  /// In en_US, this message translates to:
  /// **'December'**
  String get readingHistoryMonthDecember;

  /// No description provided for @readingHistoryFilterTitle.
  ///
  /// In en_US, this message translates to:
  /// **'Filter history'**
  String get readingHistoryFilterTitle;

  /// No description provided for @readingHistoryCustomize.
  ///
  /// In en_US, this message translates to:
  /// **'Customize view'**
  String get readingHistoryCustomize;

  /// No description provided for @readingHistoryAllFilterTemplate.
  ///
  /// In en_US, this message translates to:
  /// **'All ({count})'**
  String readingHistoryAllFilterTemplate(int count);

  /// No description provided for @readingHistoryMeterFilter.
  ///
  /// In en_US, this message translates to:
  /// **'Main apartment meter'**
  String get readingHistoryMeterFilter;

  /// No description provided for @readingHistoryPeriodFilter.
  ///
  /// In en_US, this message translates to:
  /// **'Filter by date (month / year)'**
  String get readingHistoryPeriodFilter;

  /// No description provided for @readingHistorySelectedPeriodTemplate.
  ///
  /// In en_US, this message translates to:
  /// **'Cycle: {cycle}'**
  String readingHistorySelectedPeriodTemplate(Object cycle);

  /// No description provided for @readingHistoryCustomizeSheetTitle.
  ///
  /// In en_US, this message translates to:
  /// **'Customize history filters'**
  String get readingHistoryCustomizeSheetTitle;

  /// No description provided for @readingHistoryCustomizeSheetDescription.
  ///
  /// In en_US, this message translates to:
  /// **'Choose how to view the available readings.'**
  String get readingHistoryCustomizeSheetDescription;

  /// No description provided for @readingHistoryCustomizeMeterOption.
  ///
  /// In en_US, this message translates to:
  /// **'By main meter'**
  String get readingHistoryCustomizeMeterOption;

  /// No description provided for @readingHistoryCustomizePeriodOption.
  ///
  /// In en_US, this message translates to:
  /// **'By month and year'**
  String get readingHistoryCustomizePeriodOption;

  /// No description provided for @readingHistoryClearFilters.
  ///
  /// In en_US, this message translates to:
  /// **'Clear filters'**
  String get readingHistoryClearFilters;

  /// No description provided for @readingHistorySelectBillingPeriod.
  ///
  /// In en_US, this message translates to:
  /// **'Select billing period'**
  String get readingHistorySelectBillingPeriod;

  /// No description provided for @readingHistoryNoPeriodsAvailable.
  ///
  /// In en_US, this message translates to:
  /// **'No billing periods are available to filter.'**
  String get readingHistoryNoPeriodsAvailable;

  /// No description provided for @readingHistoryNoMatchingRecords.
  ///
  /// In en_US, this message translates to:
  /// **'No readings match the selected filters.'**
  String get readingHistoryNoMatchingRecords;

  /// No description provided for @readingHistoryLoading.
  ///
  /// In en_US, this message translates to:
  /// **'Loading reading history…'**
  String get readingHistoryLoading;

  /// No description provided for @readingHistoryLoadError.
  ///
  /// In en_US, this message translates to:
  /// **'Unable to load reading history.'**
  String get readingHistoryLoadError;

  /// No description provided for @readingHistoryRetry.
  ///
  /// In en_US, this message translates to:
  /// **'Retry'**
  String get readingHistoryRetry;

  /// No description provided for @readingHistorySeriesTitle.
  ///
  /// In en_US, this message translates to:
  /// **'Periodic reading history'**
  String get readingHistorySeriesTitle;

  /// No description provided for @readingHistoryDescendingOrder.
  ///
  /// In en_US, this message translates to:
  /// **'Newest first'**
  String get readingHistoryDescendingOrder;

  /// No description provided for @readingHistoryCycleTemplate.
  ///
  /// In en_US, this message translates to:
  /// **'Billing cycle {cycle}'**
  String readingHistoryCycleTemplate(Object cycle);

  /// No description provided for @readingHistoryLatestBadge.
  ///
  /// In en_US, this message translates to:
  /// **'Latest'**
  String get readingHistoryLatestBadge;

  /// No description provided for @readingHistoryMethodOcr.
  ///
  /// In en_US, this message translates to:
  /// **'Smart scan (OCR)'**
  String get readingHistoryMethodOcr;

  /// No description provided for @readingHistoryMethodManual.
  ///
  /// In en_US, this message translates to:
  /// **'Manual entry'**
  String get readingHistoryMethodManual;

  /// No description provided for @readingHistoryMethodVoice.
  ///
  /// In en_US, this message translates to:
  /// **'Voice input'**
  String get readingHistoryMethodVoice;

  /// No description provided for @readingHistoryMethodSimulator.
  ///
  /// In en_US, this message translates to:
  /// **'Simulator'**
  String get readingHistoryMethodSimulator;

  /// No description provided for @readingHistoryCurrentReadingLabel.
  ///
  /// In en_US, this message translates to:
  /// **'Current meter reading'**
  String get readingHistoryCurrentReadingLabel;

  /// No description provided for @readingHistoryNetMonthlyConsumptionLabel.
  ///
  /// In en_US, this message translates to:
  /// **'Net monthly consumption'**
  String get readingHistoryNetMonthlyConsumptionLabel;

  /// No description provided for @readingHistoryConsumptionDifferenceLabel.
  ///
  /// In en_US, this message translates to:
  /// **'Consumption difference'**
  String get readingHistoryConsumptionDifferenceLabel;

  /// No description provided for @readingHistoryEstimatedCostLabel.
  ///
  /// In en_US, this message translates to:
  /// **'Estimated cost:'**
  String get readingHistoryEstimatedCostLabel;

  /// No description provided for @readingHistoryShowDetails.
  ///
  /// In en_US, this message translates to:
  /// **'Show full details'**
  String get readingHistoryShowDetails;

  /// No description provided for @readingHistoryHideDetails.
  ///
  /// In en_US, this message translates to:
  /// **'Hide full details'**
  String get readingHistoryHideDetails;

  /// No description provided for @readingHistoryEditReading.
  ///
  /// In en_US, this message translates to:
  /// **'Edit reading'**
  String get readingHistoryEditReading;

  /// No description provided for @readingHistoryDeleteReading.
  ///
  /// In en_US, this message translates to:
  /// **'Delete reading'**
  String get readingHistoryDeleteReading;

  /// No description provided for @readingHistoryPreviousReadingLabel.
  ///
  /// In en_US, this message translates to:
  /// **'Previous reference reading:'**
  String get readingHistoryPreviousReadingLabel;

  /// No description provided for @readingHistoryPreviousReadingValueTemplate.
  ///
  /// In en_US, this message translates to:
  /// **'{value} {unit} ({date})'**
  String readingHistoryPreviousReadingValueTemplate(Object value, Object unit, Object date);

  /// No description provided for @readingHistoryDailyAverageLabel.
  ///
  /// In en_US, this message translates to:
  /// **'Average daily consumption:'**
  String get readingHistoryDailyAverageLabel;

  /// No description provided for @readingHistoryDailyAverageTemplate.
  ///
  /// In en_US, this message translates to:
  /// **'{amount} {unit} / day'**
  String readingHistoryDailyAverageTemplate(Object amount, Object unit);

  /// No description provided for @readingHistoryFeesLabel.
  ///
  /// In en_US, this message translates to:
  /// **'Sanitation and customer service fees:'**
  String get readingHistoryFeesLabel;

  /// No description provided for @readingHistoryFeesTemplate.
  ///
  /// In en_US, this message translates to:
  /// **'{amount} {currency}'**
  String readingHistoryFeesTemplate(Object amount, Object currency);

  /// No description provided for @readingHistoryAccuracyLabel.
  ///
  /// In en_US, this message translates to:
  /// **'Accuracy and reliability:'**
  String get readingHistoryAccuracyLabel;

  /// No description provided for @readingHistoryOcrVerifiedTemplate.
  ///
  /// In en_US, this message translates to:
  /// **'{percent}% image verified'**
  String readingHistoryOcrVerifiedTemplate(Object percent);

  /// No description provided for @readingHistoryConsumptionEfficiencyLabel.
  ///
  /// In en_US, this message translates to:
  /// **'Consumption efficiency vs. previous period:'**
  String get readingHistoryConsumptionEfficiencyLabel;

  /// No description provided for @readingHistoryConsumptionDecreaseTemplate.
  ///
  /// In en_US, this message translates to:
  /// **'Consumption decreased by {percent}%'**
  String readingHistoryConsumptionDecreaseTemplate(Object percent);

  /// No description provided for @readingHistorySummerPeakLabel.
  ///
  /// In en_US, this message translates to:
  /// **'Summer peak note:'**
  String get readingHistorySummerPeakLabel;

  /// No description provided for @readingHistoryTierTemplate.
  ///
  /// In en_US, this message translates to:
  /// **'Tier {tier}'**
  String readingHistoryTierTemplate(int tier);

  /// No description provided for @readingHistoryEditUnavailable.
  ///
  /// In en_US, this message translates to:
  /// **'Editing readings is not available in this phase.'**
  String get readingHistoryEditUnavailable;

  /// No description provided for @readingHistoryAddPreviousMonth.
  ///
  /// In en_US, this message translates to:
  /// **'Add reading for a previous month'**
  String get readingHistoryAddPreviousMonth;

  /// No description provided for @readingHistoryDeleteUnavailable.
  ///
  /// In en_US, this message translates to:
  /// **'Deleting readings is not available in this phase.'**
  String get readingHistoryDeleteUnavailable;

  /// No description provided for @analyticsBrandName.
  ///
  /// In en_US, this message translates to:
  /// **'Electricity Consumption'**
  String get analyticsBrandName;

  /// No description provided for @analyticsTitle.
  ///
  /// In en_US, this message translates to:
  /// **'Consumption and Appliance Analytics'**
  String get analyticsTitle;

  /// No description provided for @analyticsSubtitle.
  ///
  /// In en_US, this message translates to:
  /// **'Track household loads and residential tariff tiers'**
  String get analyticsSubtitle;

  /// No description provided for @analyticsOctober2023.
  ///
  /// In en_US, this message translates to:
  /// **'October 2023'**
  String get analyticsOctober2023;

  /// No description provided for @analyticsSelectPeriod.
  ///
  /// In en_US, this message translates to:
  /// **'Select month'**
  String get analyticsSelectPeriod;

  /// No description provided for @analyticsCurrentTier.
  ///
  /// In en_US, this message translates to:
  /// **'Current tariff tier'**
  String get analyticsCurrentTier;

  /// No description provided for @analyticsTierTemplate.
  ///
  /// In en_US, this message translates to:
  /// **'Tier {tier}'**
  String analyticsTierTemplate(int tier);

  /// No description provided for @analyticsStableConsumption.
  ///
  /// In en_US, this message translates to:
  /// **'Consumption is stable within the expected range'**
  String get analyticsStableConsumption;

  /// No description provided for @analyticsEstimatedBalance.
  ///
  /// In en_US, this message translates to:
  /// **'Estimated balance'**
  String get analyticsEstimatedBalance;

  /// No description provided for @analyticsCurrencyUnit.
  ///
  /// In en_US, this message translates to:
  /// **'EGP'**
  String get analyticsCurrencyUnit;

  /// No description provided for @analyticsDailyAverage.
  ///
  /// In en_US, this message translates to:
  /// **'Daily average'**
  String get analyticsDailyAverage;

  /// No description provided for @analyticsKwhUnit.
  ///
  /// In en_US, this message translates to:
  /// **'kWh'**
  String get analyticsKwhUnit;

  /// No description provided for @analyticsDailyCost.
  ///
  /// In en_US, this message translates to:
  /// **'Daily cost'**
  String get analyticsDailyCost;

  /// No description provided for @analyticsDailyCostUnit.
  ///
  /// In en_US, this message translates to:
  /// **'EGP / day'**
  String get analyticsDailyCostUnit;

  /// No description provided for @analyticsEfficiency.
  ///
  /// In en_US, this message translates to:
  /// **'Efficiency score'**
  String get analyticsEfficiency;

  /// No description provided for @analyticsVeryGood.
  ///
  /// In en_US, this message translates to:
  /// **'Very Good'**
  String get analyticsVeryGood;

  /// No description provided for @analyticsLoadError.
  ///
  /// In en_US, this message translates to:
  /// **'Analytics data could not be loaded.'**
  String get analyticsLoadError;

  /// No description provided for @retry.
  ///
  /// In en_US, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @analyticsChartTitle.
  ///
  /// In en_US, this message translates to:
  /// **'Consumption over time'**
  String get analyticsChartTitle;

  /// No description provided for @analyticsChartSubtitle.
  ///
  /// In en_US, this message translates to:
  /// **'Consumption rates during the current week'**
  String get analyticsChartSubtitle;

  /// No description provided for @analyticsPeriodDaily.
  ///
  /// In en_US, this message translates to:
  /// **'Daily'**
  String get analyticsPeriodDaily;

  /// No description provided for @analyticsPeriodMonthly.
  ///
  /// In en_US, this message translates to:
  /// **'Monthly'**
  String get analyticsPeriodMonthly;

  /// No description provided for @analyticsPeriodCompare.
  ///
  /// In en_US, this message translates to:
  /// **'Compare periods'**
  String get analyticsPeriodCompare;

  /// No description provided for @analyticsMonthlyUnavailable.
  ///
  /// In en_US, this message translates to:
  /// **'Monthly analytics data is not available yet.'**
  String get analyticsMonthlyUnavailable;

  /// No description provided for @analyticsCompareUnavailable.
  ///
  /// In en_US, this message translates to:
  /// **'Period comparison is not available yet.'**
  String get analyticsCompareUnavailable;

  /// No description provided for @analyticsPeakPrefix.
  ///
  /// In en_US, this message translates to:
  /// **'Peak consumption: '**
  String get analyticsPeakPrefix;

  /// No description provided for @analyticsPeakSuffixTemplate.
  ///
  /// In en_US, this message translates to:
  /// **'{unit} on {weekday} due to prolonged air-conditioner use'**
  String analyticsPeakSuffixTemplate(Object weekday, Object unit);

  /// No description provided for @analyticsLegendPeak.
  ///
  /// In en_US, this message translates to:
  /// **'Peak consumption'**
  String get analyticsLegendPeak;

  /// No description provided for @analyticsLegendModerate.
  ///
  /// In en_US, this message translates to:
  /// **'Moderate'**
  String get analyticsLegendModerate;

  /// No description provided for @analyticsLegendEconomical.
  ///
  /// In en_US, this message translates to:
  /// **'Economical'**
  String get analyticsLegendEconomical;

  /// No description provided for @analyticsNoDailyData.
  ///
  /// In en_US, this message translates to:
  /// **'Daily consumption data is unavailable.'**
  String get analyticsNoDailyData;

  /// No description provided for @analyticsChartPointTemplate.
  ///
  /// In en_US, this message translates to:
  /// **'{weekday}: {value} kWh'**
  String analyticsChartPointTemplate(Object weekday, Object value);

  /// No description provided for @analyticsWeekdaySaturday.
  ///
  /// In en_US, this message translates to:
  /// **'Saturday'**
  String get analyticsWeekdaySaturday;

  /// No description provided for @analyticsWeekdaySunday.
  ///
  /// In en_US, this message translates to:
  /// **'Sunday'**
  String get analyticsWeekdaySunday;

  /// No description provided for @analyticsWeekdayMonday.
  ///
  /// In en_US, this message translates to:
  /// **'Monday'**
  String get analyticsWeekdayMonday;

  /// No description provided for @analyticsWeekdayTuesday.
  ///
  /// In en_US, this message translates to:
  /// **'Tuesday'**
  String get analyticsWeekdayTuesday;

  /// No description provided for @analyticsWeekdayWednesday.
  ///
  /// In en_US, this message translates to:
  /// **'Wednesday'**
  String get analyticsWeekdayWednesday;

  /// No description provided for @analyticsWeekdayThursday.
  ///
  /// In en_US, this message translates to:
  /// **'Thursday'**
  String get analyticsWeekdayThursday;

  /// No description provided for @analyticsWeekdayFriday.
  ///
  /// In en_US, this message translates to:
  /// **'Friday'**
  String get analyticsWeekdayFriday;

  /// No description provided for @analyticsApplianceDistributionTitle.
  ///
  /// In en_US, this message translates to:
  /// **'Appliance consumption breakdown'**
  String get analyticsApplianceDistributionTitle;

  /// No description provided for @analyticsApplianceDistributionSubtitle.
  ///
  /// In en_US, this message translates to:
  /// **'Each appliance\'s share of your total bill'**
  String get analyticsApplianceDistributionSubtitle;

  /// No description provided for @analyticsActiveDevicesTemplate.
  ///
  /// In en_US, this message translates to:
  /// **'{count} active devices'**
  String analyticsActiveDevicesTemplate(int count);

  /// No description provided for @analyticsMonthlyKwhUnit.
  ///
  /// In en_US, this message translates to:
  /// **'kWh / month'**
  String get analyticsMonthlyKwhUnit;

  /// No description provided for @analyticsMonthlyConsumptionTotalTemplate.
  ///
  /// In en_US, this message translates to:
  /// **'Total monthly consumption: {amount} {unit}'**
  String analyticsMonthlyConsumptionTotalTemplate(Object amount, Object unit);

  /// No description provided for @analyticsPercentTemplate.
  ///
  /// In en_US, this message translates to:
  /// **'{percent}%'**
  String analyticsPercentTemplate(Object percent);

  /// No description provided for @analyticsApplianceLivingRoomAc.
  ///
  /// In en_US, this message translates to:
  /// **'Living room AC'**
  String get analyticsApplianceLivingRoomAc;

  /// No description provided for @analyticsApplianceRefrigerator.
  ///
  /// In en_US, this message translates to:
  /// **'Refrigerator'**
  String get analyticsApplianceRefrigerator;

  /// No description provided for @analyticsApplianceWaterHeater.
  ///
  /// In en_US, this message translates to:
  /// **'Water heater'**
  String get analyticsApplianceWaterHeater;

  /// No description provided for @analyticsApplianceWashingMachine.
  ///
  /// In en_US, this message translates to:
  /// **'Washing machine'**
  String get analyticsApplianceWashingMachine;

  /// No description provided for @analyticsApplianceLightingTv.
  ///
  /// In en_US, this message translates to:
  /// **'Lighting and TV'**
  String get analyticsApplianceLightingTv;

  /// No description provided for @analyticsSavingsTeaserTitle.
  ///
  /// In en_US, this message translates to:
  /// **'Savings simulator'**
  String get analyticsSavingsTeaserTitle;

  /// No description provided for @analyticsSavingsTeaserPrefix.
  ///
  /// In en_US, this message translates to:
  /// **'Reduce AC usage by {hours} hours daily to save up to '**
  String analyticsSavingsTeaserPrefix(Object hours);

  /// No description provided for @analyticsSavingsTeaserSuffix.
  ///
  /// In en_US, this message translates to:
  /// **' per month while staying within the current tariff tier.'**
  String get analyticsSavingsTeaserSuffix;

  /// No description provided for @analyticsSavingsTeaserCta.
  ///
  /// In en_US, this message translates to:
  /// **'Try simulator now'**
  String get analyticsSavingsTeaserCta;

  /// No description provided for @budgetManagementTitle.
  ///
  /// In en_US, this message translates to:
  /// **'Monthly Budget Management'**
  String get budgetManagementTitle;

  /// No description provided for @budgetManagementSubtitle.
  ///
  /// In en_US, this message translates to:
  /// **'Set a spending limit and automatic usage alerts'**
  String get budgetManagementSubtitle;

  /// No description provided for @budgetInfoTooltip.
  ///
  /// In en_US, this message translates to:
  /// **'Budget information'**
  String get budgetInfoTooltip;

  /// No description provided for @budgetInfoUnavailable.
  ///
  /// In en_US, this message translates to:
  /// **'Budget information is not available yet.'**
  String get budgetInfoUnavailable;

  /// No description provided for @budgetLoadError.
  ///
  /// In en_US, this message translates to:
  /// **'Budget data could not be loaded.'**
  String get budgetLoadError;

  /// No description provided for @budgetScenarioNormal.
  ///
  /// In en_US, this message translates to:
  /// **'Normal (<80%)'**
  String get budgetScenarioNormal;

  /// No description provided for @budgetScenarioWarning.
  ///
  /// In en_US, this message translates to:
  /// **'Warning (81%)'**
  String get budgetScenarioWarning;

  /// No description provided for @budgetScenarioCritical.
  ///
  /// In en_US, this message translates to:
  /// **'Critical (100%+)'**
  String get budgetScenarioCritical;

  /// No description provided for @budgetStatusNormal.
  ///
  /// In en_US, this message translates to:
  /// **'Ideal and stable consumption'**
  String get budgetStatusNormal;

  /// No description provided for @budgetStatusWarning.
  ///
  /// In en_US, this message translates to:
  /// **'Cautious consumption level'**
  String get budgetStatusWarning;

  /// No description provided for @budgetStatusCritical.
  ///
  /// In en_US, this message translates to:
  /// **'Critical budget limit exceeded'**
  String get budgetStatusCritical;

  /// No description provided for @budgetStatusMessageNormal.
  ///
  /// In en_US, this message translates to:
  /// **'Great: your consumption is within the budget’s safe range!'**
  String get budgetStatusMessageNormal;

  /// No description provided for @budgetStatusMessageWarning.
  ///
  /// In en_US, this message translates to:
  /// **'Alert: you have exceeded 80% of your monthly budget!'**
  String get budgetStatusMessageWarning;

  /// No description provided for @budgetStatusMessageCritical.
  ///
  /// In en_US, this message translates to:
  /// **'Critical warning: you have exceeded your budget limit!'**
  String get budgetStatusMessageCritical;

  /// No description provided for @budgetConsumedPercent.
  ///
  /// In en_US, this message translates to:
  /// **'{percent}% consumed'**
  String budgetConsumedPercent(int percent);

  /// No description provided for @budgetZeroAmount.
  ///
  /// In en_US, this message translates to:
  /// **'EGP 0'**
  String get budgetZeroAmount;

  /// No description provided for @budgetAmountWithCurrency.
  ///
  /// In en_US, this message translates to:
  /// **'EGP {amount}'**
  String budgetAmountWithCurrency(Object amount);

  /// No description provided for @budgetWarningThreshold.
  ///
  /// In en_US, this message translates to:
  /// **'Warning threshold (EGP {amount})'**
  String budgetWarningThreshold(Object amount);

  /// No description provided for @budgetMetricCap.
  ///
  /// In en_US, this message translates to:
  /// **'Budget cap'**
  String get budgetMetricCap;

  /// No description provided for @budgetMetricCurrentEstimate.
  ///
  /// In en_US, this message translates to:
  /// **'Current estimate'**
  String get budgetMetricCurrentEstimate;

  /// No description provided for @budgetMetricAvailable.
  ///
  /// In en_US, this message translates to:
  /// **'Available remaining'**
  String get budgetMetricAvailable;

  /// No description provided for @budgetMetricOverrun.
  ///
  /// In en_US, this message translates to:
  /// **'Amount over budget'**
  String get budgetMetricOverrun;

  /// No description provided for @budgetCurrencyUnit.
  ///
  /// In en_US, this message translates to:
  /// **'EGP'**
  String get budgetCurrencyUnit;

  /// No description provided for @budgetMetricCurrencyPercent.
  ///
  /// In en_US, this message translates to:
  /// **'{currency} ({percent}%)'**
  String budgetMetricCurrencyPercent(Object currency, int percent);

  /// No description provided for @budgetDailyNoteNormal.
  ///
  /// In en_US, this message translates to:
  /// **'Your current spending rate leaves a comfortable financial safety margin through the end of the month.'**
  String get budgetDailyNoteNormal;

  /// No description provided for @budgetDailyNoteWarning.
  ///
  /// In en_US, this message translates to:
  /// **'Spending is high. At the current pace, you may reach your budget cap in {days} days.'**
  String budgetDailyNoteWarning(int days);

  /// No description provided for @budgetDailyNoteWarningUnavailable.
  ///
  /// In en_US, this message translates to:
  /// **'Spending is approaching the budget cap.'**
  String get budgetDailyNoteWarningUnavailable;

  /// No description provided for @budgetDailyNoteCritical.
  ///
  /// In en_US, this message translates to:
  /// **'The budget is exceeded by EGP {amount}. Reduce unnecessary appliance use.'**
  String budgetDailyNoteCritical(Object amount);

  /// No description provided for @budgetDailyNoteCriticalUnavailable.
  ///
  /// In en_US, this message translates to:
  /// **'The budget cap has been exceeded.'**
  String get budgetDailyNoteCriticalUnavailable;

  /// No description provided for @budgetProjectionTitle.
  ///
  /// In en_US, this message translates to:
  /// **'End-of-cycle forecast'**
  String get budgetProjectionTitle;

  /// No description provided for @budgetProjectionSafeBadge.
  ///
  /// In en_US, this message translates to:
  /// **'Safe forecast'**
  String get budgetProjectionSafeBadge;

  /// No description provided for @budgetProjectionOverBudgetBadge.
  ///
  /// In en_US, this message translates to:
  /// **'Over budget'**
  String get budgetProjectionOverBudgetBadge;

  /// No description provided for @budgetProjectionEstimateLabel.
  ///
  /// In en_US, this message translates to:
  /// **'Estimated cost at the end of the current cycle:'**
  String get budgetProjectionEstimateLabel;

  /// No description provided for @budgetProjectionWithinBudget.
  ///
  /// In en_US, this message translates to:
  /// **'(within budget)'**
  String get budgetProjectionWithinBudget;

  /// No description provided for @budgetProjectionSurplus.
  ///
  /// In en_US, this message translates to:
  /// **'Estimated surplus of EGP {amount} for your budget'**
  String budgetProjectionSurplus(Object amount);

  /// No description provided for @budgetSettingsTitle.
  ///
  /// In en_US, this message translates to:
  /// **'Budget settings and alerts'**
  String get budgetSettingsTitle;

  /// No description provided for @budgetActiveCycleBadge.
  ///
  /// In en_US, this message translates to:
  /// **'Active cycle'**
  String get budgetActiveCycleBadge;

  /// No description provided for @budgetMonthlyCapLabel.
  ///
  /// In en_US, this message translates to:
  /// **'Monthly budget cap'**
  String get budgetMonthlyCapLabel;

  /// No description provided for @budgetMaximumSpendingHint.
  ///
  /// In en_US, this message translates to:
  /// **'Maximum spending limit'**
  String get budgetMaximumSpendingHint;

  /// No description provided for @budgetDecreaseCap.
  ///
  /// In en_US, this message translates to:
  /// **'Decrease budget cap'**
  String get budgetDecreaseCap;

  /// No description provided for @budgetIncreaseCap.
  ///
  /// In en_US, this message translates to:
  /// **'Increase budget cap'**
  String get budgetIncreaseCap;

  /// No description provided for @budgetCycleStartLabel.
  ///
  /// In en_US, this message translates to:
  /// **'Billing cycle start day'**
  String get budgetCycleStartLabel;

  /// No description provided for @budgetCycleDayTitle.
  ///
  /// In en_US, this message translates to:
  /// **'Day {day} of each month'**
  String budgetCycleDayTitle(int day);

  /// No description provided for @budgetCycleDayFirstDescription.
  ///
  /// In en_US, this message translates to:
  /// **'Standard calendar cycle'**
  String get budgetCycleDayFirstDescription;

  /// No description provided for @budgetCycleDayFifteenthDescription.
  ///
  /// In en_US, this message translates to:
  /// **'Mid-month cycle'**
  String get budgetCycleDayFifteenthDescription;

  /// No description provided for @budgetAlertPreferencesTitle.
  ///
  /// In en_US, this message translates to:
  /// **'Advance alert preferences'**
  String get budgetAlertPreferencesTitle;

  /// No description provided for @budgetAlertPreventiveTitle.
  ///
  /// In en_US, this message translates to:
  /// **'Early warning (80%)'**
  String get budgetAlertPreventiveTitle;

  /// No description provided for @budgetAlertPreventiveDescription.
  ///
  /// In en_US, this message translates to:
  /// **'Alert as you approach the cap to help avoid a higher tariff tier'**
  String get budgetAlertPreventiveDescription;

  /// No description provided for @budgetAlertBreachTitle.
  ///
  /// In en_US, this message translates to:
  /// **'Budget limit alert (100%)'**
  String get budgetAlertBreachTitle;

  /// No description provided for @budgetAlertBreachDescription.
  ///
  /// In en_US, this message translates to:
  /// **'Immediate alert when the tracked budget limit is exceeded'**
  String get budgetAlertBreachDescription;

  /// No description provided for @budgetSettingsSaveButton.
  ///
  /// In en_US, this message translates to:
  /// **'Save budget changes'**
  String get budgetSettingsSaveButton;

  /// No description provided for @budgetPreviewSettingsUpdated.
  ///
  /// In en_US, this message translates to:
  /// **'Settings updated for this preview only; nothing was saved permanently.'**
  String get budgetPreviewSettingsUpdated;

  /// No description provided for @budgetHouseholdTipTitle.
  ///
  /// In en_US, this message translates to:
  /// **'Smart savings tip for your cycle'**
  String get budgetHouseholdTipTitle;

  /// No description provided for @budgetHouseholdTipBody.
  ///
  /// In en_US, this message translates to:
  /// **'Reducing {appliances} use by {hours} hour daily can save about {amount} per month on your total bill.'**
  String budgetHouseholdTipBody(String appliances, int hours, String amount);

  /// No description provided for @budgetHouseholdTipWaterHeater.
  ///
  /// In en_US, this message translates to:
  /// **'water heater'**
  String get budgetHouseholdTipWaterHeater;

  /// No description provided for @budgetHouseholdTipAirConditioner.
  ///
  /// In en_US, this message translates to:
  /// **'air conditioner'**
  String get budgetHouseholdTipAirConditioner;

  /// No description provided for @budgetHouseholdTipAnd.
  ///
  /// In en_US, this message translates to:
  /// **' and '**
  String get budgetHouseholdTipAnd;

  /// No description provided for @appliancesScreenTitle.
  ///
  /// In en_US, this message translates to:
  /// **'Electrical appliances'**
  String get appliancesScreenTitle;

  /// No description provided for @appliancesScreenSubtitle.
  ///
  /// In en_US, this message translates to:
  /// **'Monitor household appliance efficiency and usage'**
  String get appliancesScreenSubtitle;

  /// No description provided for @appliancesFormAddTitle.
  ///
  /// In en_US, this message translates to:
  /// **'Add a new electrical appliance'**
  String get appliancesFormAddTitle;

  /// No description provided for @appliancesFormEditTitle.
  ///
  /// In en_US, this message translates to:
  /// **'Edit appliance'**
  String get appliancesFormEditTitle;

  /// No description provided for @appliancesFormDescription.
  ///
  /// In en_US, this message translates to:
  /// **'Enter the appliance details below.'**
  String get appliancesFormDescription;

  /// No description provided for @appliancesNameLabel.
  ///
  /// In en_US, this message translates to:
  /// **'Appliance name'**
  String get appliancesNameLabel;

  /// No description provided for @appliancesNameHint.
  ///
  /// In en_US, this message translates to:
  /// **'Example: microwave, ceiling fan'**
  String get appliancesNameHint;

  /// No description provided for @appliancesCategoryLabel.
  ///
  /// In en_US, this message translates to:
  /// **'Appliance category'**
  String get appliancesCategoryLabel;

  /// No description provided for @appliancesPowerLabel.
  ///
  /// In en_US, this message translates to:
  /// **'Power consumption (W)'**
  String get appliancesPowerLabel;

  /// No description provided for @appliancesPowerHint.
  ///
  /// In en_US, this message translates to:
  /// **'800'**
  String get appliancesPowerHint;

  /// No description provided for @appliancesHoursLabel.
  ///
  /// In en_US, this message translates to:
  /// **'Operating hours per day'**
  String get appliancesHoursLabel;

  /// No description provided for @appliancesHoursHint.
  ///
  /// In en_US, this message translates to:
  /// **'4'**
  String get appliancesHoursHint;

  /// No description provided for @appliancesDaysLabel.
  ///
  /// In en_US, this message translates to:
  /// **'Operating days per month'**
  String get appliancesDaysLabel;

  /// No description provided for @appliancesDaysHint.
  ///
  /// In en_US, this message translates to:
  /// **'30'**
  String get appliancesDaysHint;

  /// No description provided for @appliancesFormRequired.
  ///
  /// In en_US, this message translates to:
  /// **'This field is required.'**
  String get appliancesFormRequired;

  /// No description provided for @appliancesPowerValidation.
  ///
  /// In en_US, this message translates to:
  /// **'Enter a value from 1 to 10,000 W.'**
  String get appliancesPowerValidation;

  /// No description provided for @appliancesHoursValidation.
  ///
  /// In en_US, this message translates to:
  /// **'Enter a value from 0 to 24 hours.'**
  String get appliancesHoursValidation;

  /// No description provided for @appliancesDaysValidation.
  ///
  /// In en_US, this message translates to:
  /// **'Enter a whole number from 1 to 31 days.'**
  String get appliancesDaysValidation;

  /// No description provided for @appliancesFormSave.
  ///
  /// In en_US, this message translates to:
  /// **'Save appliance'**
  String get appliancesFormSave;

  /// No description provided for @appliancesFormCancel.
  ///
  /// In en_US, this message translates to:
  /// **'Cancel'**
  String get appliancesFormCancel;

  /// No description provided for @appliancesDraftReadyFeedback.
  ///
  /// In en_US, this message translates to:
  /// **'Appliance details are ready. Saving is not enabled yet.'**
  String get appliancesDraftReadyFeedback;

  /// No description provided for @appliancesBack.
  ///
  /// In en_US, this message translates to:
  /// **'Back'**
  String get appliancesBack;

  /// No description provided for @appliancesAddShort.
  ///
  /// In en_US, this message translates to:
  /// **'Add'**
  String get appliancesAddShort;

  /// No description provided for @appliancesAddButton.
  ///
  /// In en_US, this message translates to:
  /// **'Add a new electrical appliance'**
  String get appliancesAddButton;

  /// No description provided for @appliancesActiveCount.
  ///
  /// In en_US, this message translates to:
  /// **'{count} registered and active appliances'**
  String appliancesActiveCount(int count);

  /// No description provided for @appliancesEfficiencyPercent.
  ///
  /// In en_US, this message translates to:
  /// **'Consumption efficiency {percent}%'**
  String appliancesEfficiencyPercent(int percent);

  /// No description provided for @appliancesMonthlyConsumptionLabel.
  ///
  /// In en_US, this message translates to:
  /// **'Total monthly consumption'**
  String get appliancesMonthlyConsumptionLabel;

  /// No description provided for @appliancesEstimatedCostTier.
  ///
  /// In en_US, this message translates to:
  /// **'Estimated cost (Tier {tier})'**
  String appliancesEstimatedCostTier(int tier);

  /// No description provided for @appliancesKwhPerMonth.
  ///
  /// In en_US, this message translates to:
  /// **'kWh/month'**
  String get appliancesKwhPerMonth;

  /// No description provided for @appliancesEgpUnit.
  ///
  /// In en_US, this message translates to:
  /// **'EGP'**
  String get appliancesEgpUnit;

  /// No description provided for @appliancesLargestConsumer.
  ///
  /// In en_US, this message translates to:
  /// **'Largest consumer: {name} ({percent}%)'**
  String appliancesLargestConsumer(String name, int percent);

  /// No description provided for @appliancesAnalyzeTiers.
  ///
  /// In en_US, this message translates to:
  /// **'Analyze tariff tiers'**
  String get appliancesAnalyzeTiers;

  /// No description provided for @appliancesFilterAll.
  ///
  /// In en_US, this message translates to:
  /// **'All ({count})'**
  String appliancesFilterAll(int count);

  /// No description provided for @appliancesFilterCooling.
  ///
  /// In en_US, this message translates to:
  /// **'Cooling and air conditioning ({count})'**
  String appliancesFilterCooling(int count);

  /// No description provided for @appliancesFilterCoolingLabel.
  ///
  /// In en_US, this message translates to:
  /// **'Cooling and air conditioning'**
  String get appliancesFilterCoolingLabel;

  /// No description provided for @appliancesFilterKitchenCooking.
  ///
  /// In en_US, this message translates to:
  /// **'Kitchen and cooking'**
  String get appliancesFilterKitchenCooking;

  /// No description provided for @appliancesFilterWaterLaundry.
  ///
  /// In en_US, this message translates to:
  /// **'Water and laundry'**
  String get appliancesFilterWaterLaundry;

  /// No description provided for @appliancesCategoryCooling.
  ///
  /// In en_US, this message translates to:
  /// **'Cooling'**
  String get appliancesCategoryCooling;

  /// No description provided for @appliancesCategoryHeating.
  ///
  /// In en_US, this message translates to:
  /// **'Heating'**
  String get appliancesCategoryHeating;

  /// No description provided for @appliancesCategoryRefrigeration.
  ///
  /// In en_US, this message translates to:
  /// **'Refrigeration'**
  String get appliancesCategoryRefrigeration;

  /// No description provided for @appliancesCategoryLighting.
  ///
  /// In en_US, this message translates to:
  /// **'Lighting'**
  String get appliancesCategoryLighting;

  /// No description provided for @appliancesCategoryEntertainment.
  ///
  /// In en_US, this message translates to:
  /// **'Entertainment'**
  String get appliancesCategoryEntertainment;

  /// No description provided for @appliancesCategoryCooking.
  ///
  /// In en_US, this message translates to:
  /// **'Cooking'**
  String get appliancesCategoryCooking;

  /// No description provided for @appliancesCategoryWaterPumps.
  ///
  /// In en_US, this message translates to:
  /// **'Water pumps'**
  String get appliancesCategoryWaterPumps;

  /// No description provided for @appliancesCategoryOther.
  ///
  /// In en_US, this message translates to:
  /// **'Other'**
  String get appliancesCategoryOther;

  /// No description provided for @appliancesNameLivingRoomAc.
  ///
  /// In en_US, this message translates to:
  /// **'Living room air conditioner'**
  String get appliancesNameLivingRoomAc;

  /// No description provided for @appliancesNameRefrigerator.
  ///
  /// In en_US, this message translates to:
  /// **'Home refrigerator'**
  String get appliancesNameRefrigerator;

  /// No description provided for @appliancesNameWaterHeater.
  ///
  /// In en_US, this message translates to:
  /// **'Electric water heater'**
  String get appliancesNameWaterHeater;

  /// No description provided for @appliancesNameWashingMachine.
  ///
  /// In en_US, this message translates to:
  /// **'Automatic washing machine'**
  String get appliancesNameWashingMachine;

  /// No description provided for @appliancesNameLightingAndTv.
  ///
  /// In en_US, this message translates to:
  /// **'Lighting and smart TVs'**
  String get appliancesNameLightingAndTv;

  /// No description provided for @appliancesSpecificationAc.
  ///
  /// In en_US, this message translates to:
  /// **'1.5 HP'**
  String get appliancesSpecificationAc;

  /// No description provided for @appliancesSpecificationRefrigerator.
  ///
  /// In en_US, this message translates to:
  /// **'No-frost, energy-saving'**
  String get appliancesSpecificationRefrigerator;

  /// No description provided for @appliancesSpecificationWaterHeater.
  ///
  /// In en_US, this message translates to:
  /// **'50 L capacity'**
  String get appliancesSpecificationWaterHeater;

  /// No description provided for @appliancesSpecificationWashingMachine.
  ///
  /// In en_US, this message translates to:
  /// **'7 kg load'**
  String get appliancesSpecificationWashingMachine;

  /// No description provided for @appliancesSpecificationLightingAndTv.
  ///
  /// In en_US, this message translates to:
  /// **'Smart LED + 55-inch TV'**
  String get appliancesSpecificationLightingAndTv;

  /// No description provided for @appliancesUsageAc.
  ///
  /// In en_US, this message translates to:
  /// **'8 hours daily (240 hours/month)'**
  String get appliancesUsageAc;

  /// No description provided for @appliancesUsageRefrigerator.
  ///
  /// In en_US, this message translates to:
  /// **'Continuous operation (24-hour cycling)'**
  String get appliancesUsageRefrigerator;

  /// No description provided for @appliancesUsageWaterHeater.
  ///
  /// In en_US, this message translates to:
  /// **'2 hours daily (timer)'**
  String get appliancesUsageWaterHeater;

  /// No description provided for @appliancesUsageWashingMachine.
  ///
  /// In en_US, this message translates to:
  /// **'4 cycles weekly (2 hours per cycle)'**
  String get appliancesUsageWashingMachine;

  /// No description provided for @appliancesUsageLightingAndTv.
  ///
  /// In en_US, this message translates to:
  /// **'6 hours daily'**
  String get appliancesUsageLightingAndTv;

  /// No description provided for @appliancesEfficiencyLabel.
  ///
  /// In en_US, this message translates to:
  /// **'Efficiency {label}'**
  String appliancesEfficiencyLabel(String label);

  /// No description provided for @appliancesPowerWatts.
  ///
  /// In en_US, this message translates to:
  /// **'{power} W'**
  String appliancesPowerWatts(String power);

  /// No description provided for @appliancesMonthlyUsage.
  ///
  /// In en_US, this message translates to:
  /// **'{amount} kWh/month'**
  String appliancesMonthlyUsage(String amount);

  /// No description provided for @appliancesMonthlyCost.
  ///
  /// In en_US, this message translates to:
  /// **'{amount} EGP/month'**
  String appliancesMonthlyCost(String amount);

  /// No description provided for @appliancesStatusActive.
  ///
  /// In en_US, this message translates to:
  /// **'Active'**
  String get appliancesStatusActive;

  /// No description provided for @appliancesWaterHeaterWarning.
  ///
  /// In en_US, this message translates to:
  /// **'High consumption in winter'**
  String get appliancesWaterHeaterWarning;

  /// No description provided for @appliancesEditTooltip.
  ///
  /// In en_US, this message translates to:
  /// **'Edit appliance'**
  String get appliancesEditTooltip;

  /// No description provided for @appliancesDeleteTooltip.
  ///
  /// In en_US, this message translates to:
  /// **'Delete appliance'**
  String get appliancesDeleteTooltip;

  /// No description provided for @appliancesEmptyTitle.
  ///
  /// In en_US, this message translates to:
  /// **'No appliances registered'**
  String get appliancesEmptyTitle;

  /// No description provided for @appliancesEmptyDescription.
  ///
  /// In en_US, this message translates to:
  /// **'Add an appliance to see its estimated monthly consumption.'**
  String get appliancesEmptyDescription;

  /// No description provided for @appliancesLoadError.
  ///
  /// In en_US, this message translates to:
  /// **'Could not load appliances. Please try again later.'**
  String get appliancesLoadError;

  /// No description provided for @settingsTitle.
  ///
  /// In en_US, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @settingsSubtitle.
  ///
  /// In en_US, this message translates to:
  /// **'Customize your account and app preferences'**
  String get settingsSubtitle;

  /// No description provided for @settingsNotificationsAction.
  ///
  /// In en_US, this message translates to:
  /// **'Notifications'**
  String get settingsNotificationsAction;

  /// No description provided for @settingsProfileVerified.
  ///
  /// In en_US, this message translates to:
  /// **'Verified personal account'**
  String get settingsProfileVerified;

  /// No description provided for @settingsEditProfile.
  ///
  /// In en_US, this message translates to:
  /// **'Edit profile'**
  String get settingsEditProfile;

  /// No description provided for @settingsDefaultMeterLabel.
  ///
  /// In en_US, this message translates to:
  /// **'Default meter'**
  String get settingsDefaultMeterLabel;

  /// No description provided for @settingsDefaultMeterName.
  ///
  /// In en_US, this message translates to:
  /// **'Main apartment meter'**
  String get settingsDefaultMeterName;

  /// No description provided for @settingsBillingSystemLabel.
  ///
  /// In en_US, this message translates to:
  /// **'Billing system'**
  String get settingsBillingSystemLabel;

  /// No description provided for @settingsBillingSystemValue.
  ///
  /// In en_US, this message translates to:
  /// **'Monthly deferred payment'**
  String get settingsBillingSystemValue;

  /// No description provided for @settingsAccountPreferencesTitle.
  ///
  /// In en_US, this message translates to:
  /// **'Account and data preferences'**
  String get settingsAccountPreferencesTitle;

  /// No description provided for @settingsLinkedMeters.
  ///
  /// In en_US, this message translates to:
  /// **'Manage linked meters'**
  String get settingsLinkedMeters;

  /// No description provided for @settingsMeterSummary.
  ///
  /// In en_US, this message translates to:
  /// **'Main apartment meter - {meterNumber}'**
  String settingsMeterSummary(String meterNumber);

  /// No description provided for @settingsActiveMeter.
  ///
  /// In en_US, this message translates to:
  /// **'Active meter'**
  String get settingsActiveMeter;

  /// No description provided for @settingsTariffTitle.
  ///
  /// In en_US, this message translates to:
  /// **'Electricity tariff and tiers'**
  String get settingsTariffTitle;

  /// No description provided for @settingsTariffSummary.
  ///
  /// In en_US, this message translates to:
  /// **'Official residential tariff {period}'**
  String settingsTariffSummary(String period);

  /// No description provided for @settingsTariffTier.
  ///
  /// In en_US, this message translates to:
  /// **'Tier {tier}'**
  String settingsTariffTier(int tier);

  /// No description provided for @settingsAppearanceLanguageTitle.
  ///
  /// In en_US, this message translates to:
  /// **'Appearance and language'**
  String get settingsAppearanceLanguageTitle;

  /// No description provided for @settingsAppearanceMode.
  ///
  /// In en_US, this message translates to:
  /// **'Appearance mode'**
  String get settingsAppearanceMode;

  /// No description provided for @settingsLightModeActive.
  ///
  /// In en_US, this message translates to:
  /// **'Light mode is active'**
  String get settingsLightModeActive;

  /// No description provided for @settingsAppearanceLight.
  ///
  /// In en_US, this message translates to:
  /// **'Light'**
  String get settingsAppearanceLight;

  /// No description provided for @settingsAppearanceDark.
  ///
  /// In en_US, this message translates to:
  /// **'Dark'**
  String get settingsAppearanceDark;

  /// No description provided for @settingsAppearanceSystem.
  ///
  /// In en_US, this message translates to:
  /// **'System'**
  String get settingsAppearanceSystem;

  /// No description provided for @settingsLanguageLabel.
  ///
  /// In en_US, this message translates to:
  /// **'App language'**
  String get settingsLanguageLabel;

  /// No description provided for @settingsLanguageDescription.
  ///
  /// In en_US, this message translates to:
  /// **'Entire system interface'**
  String get settingsLanguageDescription;

  /// No description provided for @settingsLanguageArabicEgypt.
  ///
  /// In en_US, this message translates to:
  /// **'Arabic (Egypt)'**
  String get settingsLanguageArabicEgypt;

  /// No description provided for @settingsLanguageEnglishUs.
  ///
  /// In en_US, this message translates to:
  /// **'English (United States)'**
  String get settingsLanguageEnglishUs;

  /// No description provided for @settingsCurrencyDigitsTitle.
  ///
  /// In en_US, this message translates to:
  /// **'Currency and number format'**
  String get settingsCurrencyDigitsTitle;

  /// No description provided for @settingsCurrencyDigitsValue.
  ///
  /// In en_US, this message translates to:
  /// **'Egyptian pound (EGP) - Western Arabic digits'**
  String get settingsCurrencyDigitsValue;

  /// No description provided for @settingsNotificationsTitle.
  ///
  /// In en_US, this message translates to:
  /// **'Notifications and smart alerts'**
  String get settingsNotificationsTitle;

  /// No description provided for @settingsBudgetAlertTitle.
  ///
  /// In en_US, this message translates to:
  /// **'Budget overrun alerts'**
  String get settingsBudgetAlertTitle;

  /// No description provided for @settingsBudgetAlertDescription.
  ///
  /// In en_US, this message translates to:
  /// **'Notify at 80% and 100% of the set limit'**
  String get settingsBudgetAlertDescription;

  /// No description provided for @settingsReadingReminderTitle.
  ///
  /// In en_US, this message translates to:
  /// **'Monthly meter reading reminder'**
  String get settingsReadingReminderTitle;

  /// No description provided for @settingsReadingReminderDescription.
  ///
  /// In en_US, this message translates to:
  /// **'Recurring reminder on the 15th of each Gregorian month'**
  String get settingsReadingReminderDescription;

  /// No description provided for @settingsTariffAlertsTitle.
  ///
  /// In en_US, this message translates to:
  /// **'Tier and energy-saving alerts'**
  String get settingsTariffAlertsTitle;

  /// No description provided for @settingsTariffAlertsDescription.
  ///
  /// In en_US, this message translates to:
  /// **'Alert when approaching the next higher tier'**
  String get settingsTariffAlertsDescription;

  /// No description provided for @settingsAboutTitle.
  ///
  /// In en_US, this message translates to:
  /// **'About and legal support'**
  String get settingsAboutTitle;

  /// No description provided for @settingsDisclaimerTitle.
  ///
  /// In en_US, this message translates to:
  /// **'Official disclaimer:'**
  String get settingsDisclaimerTitle;

  /// No description provided for @settingsDisclaimerBody.
  ///
  /// In en_US, this message translates to:
  /// **'This app is an independent, indicative calculation tool to help consumers. It is not officially affiliated with the Egyptian Electricity Holding Company or the Electricity Utility (EgyptERA).'**
  String get settingsDisclaimerBody;

  /// No description provided for @settingsPrivacyTerms.
  ///
  /// In en_US, this message translates to:
  /// **'Privacy policy and terms of use'**
  String get settingsPrivacyTerms;

  /// No description provided for @settingsHelpSupport.
  ///
  /// In en_US, this message translates to:
  /// **'Help and technical support'**
  String get settingsHelpSupport;

  /// No description provided for @settingsHelpSupportDescription.
  ///
  /// In en_US, this message translates to:
  /// **'FAQs and contact the support team'**
  String get settingsHelpSupportDescription;

  /// No description provided for @settingsLogout.
  ///
  /// In en_US, this message translates to:
  /// **'Log out'**
  String get settingsLogout;

  /// No description provided for @settingsDeleteAccount.
  ///
  /// In en_US, this message translates to:
  /// **'Permanently delete account and recorded data'**
  String get settingsDeleteAccount;

  /// No description provided for @settingsDarkModeActive.
  ///
  /// In en_US, this message translates to:
  /// **'Dark mode is active'**
  String get settingsDarkModeActive;

  /// No description provided for @settingsSystemModeActive.
  ///
  /// In en_US, this message translates to:
  /// **'Following device appearance'**
  String get settingsSystemModeActive;

  /// No description provided for @settingsLoadError.
  ///
  /// In en_US, this message translates to:
  /// **'Could not load Settings. Please try again later.'**
  String get settingsLoadError;

  /// No description provided for @tariffManagementTitle.
  ///
  /// In en_US, this message translates to:
  /// **'Settings'**
  String get tariffManagementTitle;

  /// No description provided for @tariffManagementSubtitle.
  ///
  /// In en_US, this message translates to:
  /// **'Customize your account and app preferences'**
  String get tariffManagementSubtitle;

  /// No description provided for @tariffManagementNotificationsTooltip.
  ///
  /// In en_US, this message translates to:
  /// **'Notifications'**
  String get tariffManagementNotificationsTooltip;

  /// No description provided for @tariffManagementDisclaimerTitle.
  ///
  /// In en_US, this message translates to:
  /// **'Important notice and disclaimer'**
  String get tariffManagementDisclaimerTitle;

  /// No description provided for @tariffManagementDisclaimerBody.
  ///
  /// In en_US, this message translates to:
  /// **'This system provides indicative prices and a customizable model for personal calculation and monitoring. It is not an official, binding government tariff.'**
  String get tariffManagementDisclaimerBody;

  /// No description provided for @tariffManagementActiveModel.
  ///
  /// In en_US, this message translates to:
  /// **'Active and applied by default'**
  String get tariffManagementActiveModel;

  /// No description provided for @tariffManagementModelTitle.
  ///
  /// In en_US, this message translates to:
  /// **'Illustrative residential consumption tariff'**
  String get tariffManagementModelTitle;

  /// No description provided for @tariffManagementModelSubtitle.
  ///
  /// In en_US, this message translates to:
  /// **'(A progressive model for self-estimation that can be customized)'**
  String get tariffManagementModelSubtitle;

  /// No description provided for @tariffManagementEffectiveDateLabel.
  ///
  /// In en_US, this message translates to:
  /// **'Effective from'**
  String get tariffManagementEffectiveDateLabel;

  /// No description provided for @tariffManagementCalculationMethodLabel.
  ///
  /// In en_US, this message translates to:
  /// **'Calculation method'**
  String get tariffManagementCalculationMethodLabel;

  /// No description provided for @tariffManagementCalculationMethodValue.
  ///
  /// In en_US, this message translates to:
  /// **'Progressive (7 tiers)'**
  String get tariffManagementCalculationMethodValue;

  /// No description provided for @tariffManagementCurrentUsage.
  ///
  /// In en_US, this message translates to:
  /// **'Your estimated current consumption position:'**
  String get tariffManagementCurrentUsage;

  /// No description provided for @tariffManagementCurrentTierTemplate.
  ///
  /// In en_US, this message translates to:
  /// **'Tier {tier} ({consumption} kWh)'**
  String tariffManagementCurrentTierTemplate(Object tier, Object consumption);

  /// No description provided for @tariffManagementUsageZero.
  ///
  /// In en_US, this message translates to:
  /// **'0 kWh'**
  String get tariffManagementUsageZero;

  /// No description provided for @tariffManagementUsageHigh.
  ///
  /// In en_US, this message translates to:
  /// **'+650 kWh'**
  String get tariffManagementUsageHigh;

  /// No description provided for @tariffManagementUsageCurrentMarker.
  ///
  /// In en_US, this message translates to:
  /// **'You are here'**
  String get tariffManagementUsageCurrentMarker;

  /// No description provided for @tariffManagementTiersTitle.
  ///
  /// In en_US, this message translates to:
  /// **'Progressive tier structure and details'**
  String get tariffManagementTiersTitle;

  /// No description provided for @tariffManagementTierCountTemplate.
  ///
  /// In en_US, this message translates to:
  /// **'{count} calculation levels'**
  String tariffManagementTierCountTemplate(int count);

  /// No description provided for @tariffManagementTierOne.
  ///
  /// In en_US, this message translates to:
  /// **'Tier one'**
  String get tariffManagementTierOne;

  /// No description provided for @tariffManagementTierTwo.
  ///
  /// In en_US, this message translates to:
  /// **'Tier two'**
  String get tariffManagementTierTwo;

  /// No description provided for @tariffManagementTierThree.
  ///
  /// In en_US, this message translates to:
  /// **'Tier three'**
  String get tariffManagementTierThree;

  /// No description provided for @tariffManagementTierFour.
  ///
  /// In en_US, this message translates to:
  /// **'Tier four'**
  String get tariffManagementTierFour;

  /// No description provided for @tariffManagementTierFive.
  ///
  /// In en_US, this message translates to:
  /// **'Tier five'**
  String get tariffManagementTierFive;

  /// No description provided for @tariffManagementTierSixAndSeven.
  ///
  /// In en_US, this message translates to:
  /// **'Tiers six and seven'**
  String get tariffManagementTierSixAndSeven;

  /// No description provided for @tariffManagementRangeTemplate.
  ///
  /// In en_US, this message translates to:
  /// **'From {start} to {end} kWh'**
  String tariffManagementRangeTemplate(Object start, Object end);

  /// No description provided for @tariffManagementAboveRange.
  ///
  /// In en_US, this message translates to:
  /// **'Over 650 kWh (high consumption)'**
  String get tariffManagementAboveRange;

  /// No description provided for @tariffManagementCurrencyUnit.
  ///
  /// In en_US, this message translates to:
  /// **'EGP'**
  String get tariffManagementCurrencyUnit;

  /// No description provided for @tariffManagementPerKwh.
  ///
  /// In en_US, this message translates to:
  /// **'per kWh'**
  String get tariffManagementPerKwh;

  /// No description provided for @tariffManagementCurrentRange.
  ///
  /// In en_US, this message translates to:
  /// **'Current range'**
  String get tariffManagementCurrentRange;

  /// No description provided for @tariffManagementActionsTitle.
  ///
  /// In en_US, this message translates to:
  /// **'Edit and customize options'**
  String get tariffManagementActionsTitle;

  /// No description provided for @tariffManagementEditTiers.
  ///
  /// In en_US, this message translates to:
  /// **'Edit current tier values and prices'**
  String get tariffManagementEditTiers;

  /// No description provided for @tariffManagementNewModel.
  ///
  /// In en_US, this message translates to:
  /// **'Create a new illustrative tariff model'**
  String get tariffManagementNewModel;

  /// No description provided for @tariffManagementHistoryTitle.
  ///
  /// In en_US, this message translates to:
  /// **'Previous tariff versions'**
  String get tariffManagementHistoryTitle;

  /// No description provided for @tariffManagementHistorySubtitle.
  ///
  /// In en_US, this message translates to:
  /// **'For historical calculations'**
  String get tariffManagementHistorySubtitle;

  /// No description provided for @tariffManagementHistoryBody.
  ///
  /// In en_US, this message translates to:
  /// **'Keeping versions makes it possible to recalculate previous bills using the prices that applied at the time, without changing recorded readings.'**
  String get tariffManagementHistoryBody;

  /// No description provided for @tariffManagementReferenceVersionTemplate.
  ///
  /// In en_US, this message translates to:
  /// **'Illustrative version ({start} – {end})'**
  String tariffManagementReferenceVersionTemplate(Object start, Object end);

  /// No description provided for @tariffManagementReferenceDetailsTemplate.
  ///
  /// In en_US, this message translates to:
  /// **'{count} tiers • Average {minimum}–{maximum} EGP'**
  String tariffManagementReferenceDetailsTemplate(int count, Object minimum, Object maximum);

  /// No description provided for @tariffManagementPersonalVersionTemplate.
  ///
  /// In en_US, this message translates to:
  /// **'Personal sample version ({year})'**
  String tariffManagementPersonalVersionTemplate(int year);

  /// No description provided for @tariffManagementPersonalDetailsTemplate.
  ///
  /// In en_US, this message translates to:
  /// **'{count} simplified tiers • Custom'**
  String tariffManagementPersonalDetailsTemplate(int count);

  /// No description provided for @tariffManagementViewAction.
  ///
  /// In en_US, this message translates to:
  /// **'View'**
  String get tariffManagementViewAction;

  /// No description provided for @tariffManagementEditTierFour.
  ///
  /// In en_US, this message translates to:
  /// **'Edit tier four tariff'**
  String get tariffManagementEditTierFour;

  /// No description provided for @tariffManagementEditorDescription.
  ///
  /// In en_US, this message translates to:
  /// **'Customize the price per kilowatt-hour for your local or estimated tariff.'**
  String get tariffManagementEditorDescription;

  /// No description provided for @tariffManagementPriceField.
  ///
  /// In en_US, this message translates to:
  /// **'Price per kWh (EGP)'**
  String get tariffManagementPriceField;

  /// No description provided for @tariffManagementUpperLimitField.
  ///
  /// In en_US, this message translates to:
  /// **'Tier consumption upper limit (kWh)'**
  String get tariffManagementUpperLimitField;

  /// No description provided for @tariffManagementDecreasePrice.
  ///
  /// In en_US, this message translates to:
  /// **'Decrease price'**
  String get tariffManagementDecreasePrice;

  /// No description provided for @tariffManagementIncreasePrice.
  ///
  /// In en_US, this message translates to:
  /// **'Increase price'**
  String get tariffManagementIncreasePrice;

  /// No description provided for @tariffManagementSave.
  ///
  /// In en_US, this message translates to:
  /// **'Save changes'**
  String get tariffManagementSave;

  /// No description provided for @tariffManagementCancel.
  ///
  /// In en_US, this message translates to:
  /// **'Cancel'**
  String get tariffManagementCancel;

  /// No description provided for @tariffManagementActionUnavailable.
  ///
  /// In en_US, this message translates to:
  /// **'This demo action is not available yet.'**
  String get tariffManagementActionUnavailable;
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when language+country codes are specified.
  switch (locale.languageCode) {
    case 'ar':
      {
        switch (locale.countryCode) {
          case 'EG':
            return AppLocalizationsArEg();
        }
        break;
      }
    case 'en':
      {
        switch (locale.countryCode) {
          case 'US':
            return AppLocalizationsEnUs();
        }
        break;
      }
  }

  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
