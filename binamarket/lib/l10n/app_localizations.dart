import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';
import 'app_localizations_fr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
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
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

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
    Locale('en'),
    Locale('fr'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'BinaMarket'**
  String get appTitle;

  /// No description provided for @currencyDa.
  ///
  /// In en, this message translates to:
  /// **'DA'**
  String get currencyDa;

  /// No description provided for @phaseStudiesPermits.
  ///
  /// In en, this message translates to:
  /// **'Studies & Permits'**
  String get phaseStudiesPermits;

  /// No description provided for @phaseFoundations.
  ///
  /// In en, this message translates to:
  /// **'Foundations'**
  String get phaseFoundations;

  /// No description provided for @phaseStructuralWork.
  ///
  /// In en, this message translates to:
  /// **'Structural Work'**
  String get phaseStructuralWork;

  /// No description provided for @phaseRoofingWaterproofing.
  ///
  /// In en, this message translates to:
  /// **'Roofing & Waterproofing'**
  String get phaseRoofingWaterproofing;

  /// No description provided for @phaseSecondFix.
  ///
  /// In en, this message translates to:
  /// **'Second Fix'**
  String get phaseSecondFix;

  /// No description provided for @phaseFinishesExterior.
  ///
  /// In en, this message translates to:
  /// **'Finishes & Exterior'**
  String get phaseFinishesExterior;

  /// No description provided for @buildingTypeHouse.
  ///
  /// In en, this message translates to:
  /// **'House'**
  String get buildingTypeHouse;

  /// No description provided for @buildingTypeVilla.
  ///
  /// In en, this message translates to:
  /// **'Villa'**
  String get buildingTypeVilla;

  /// No description provided for @buildingTypeBuilding.
  ///
  /// In en, this message translates to:
  /// **'Building'**
  String get buildingTypeBuilding;

  /// No description provided for @buildingTypeCommercial.
  ///
  /// In en, this message translates to:
  /// **'Commercial'**
  String get buildingTypeCommercial;

  /// No description provided for @orderStatusDraft.
  ///
  /// In en, this message translates to:
  /// **'Draft'**
  String get orderStatusDraft;

  /// No description provided for @orderStatusPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get orderStatusPending;

  /// No description provided for @orderStatusConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Confirmed'**
  String get orderStatusConfirmed;

  /// No description provided for @orderStatusShipped.
  ///
  /// In en, this message translates to:
  /// **'Shipped'**
  String get orderStatusShipped;

  /// No description provided for @orderStatusDelivered.
  ///
  /// In en, this message translates to:
  /// **'Delivered'**
  String get orderStatusDelivered;

  /// No description provided for @orderStatusCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get orderStatusCancelled;

  /// No description provided for @deliveryMethodDirect.
  ///
  /// In en, this message translates to:
  /// **'Direct Delivery'**
  String get deliveryMethodDirect;

  /// No description provided for @deliveryMethodPickup.
  ///
  /// In en, this message translates to:
  /// **'Supplier Pickup'**
  String get deliveryMethodPickup;

  /// No description provided for @paymentMethodEdahabia.
  ///
  /// In en, this message translates to:
  /// **'Edahabia'**
  String get paymentMethodEdahabia;

  /// No description provided for @paymentMethodCib.
  ///
  /// In en, this message translates to:
  /// **'CIB'**
  String get paymentMethodCib;

  /// No description provided for @paymentMethodCash.
  ///
  /// In en, this message translates to:
  /// **'Cash on Delivery'**
  String get paymentMethodCash;

  /// No description provided for @serviceTypePlan.
  ///
  /// In en, this message translates to:
  /// **'Architectural Plan'**
  String get serviceTypePlan;

  /// No description provided for @serviceTypeVisit.
  ///
  /// In en, this message translates to:
  /// **'Site Visit'**
  String get serviceTypeVisit;

  /// No description provided for @serviceTypeStudy.
  ///
  /// In en, this message translates to:
  /// **'Technical Study'**
  String get serviceTypeStudy;

  /// No description provided for @serviceTypeSupervision.
  ///
  /// In en, this message translates to:
  /// **'Site Supervision'**
  String get serviceTypeSupervision;

  /// No description provided for @expenseSourceManual.
  ///
  /// In en, this message translates to:
  /// **'Manual'**
  String get expenseSourceManual;

  /// No description provided for @expenseSourceOrder.
  ///
  /// In en, this message translates to:
  /// **'Order'**
  String get expenseSourceOrder;

  /// No description provided for @categoryAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get categoryAll;

  /// No description provided for @categoryCement.
  ///
  /// In en, this message translates to:
  /// **'Cement'**
  String get categoryCement;

  /// No description provided for @categorySteel.
  ///
  /// In en, this message translates to:
  /// **'Steel'**
  String get categorySteel;

  /// No description provided for @categoryAggregates.
  ///
  /// In en, this message translates to:
  /// **'Aggregates'**
  String get categoryAggregates;

  /// No description provided for @categoryBricks.
  ///
  /// In en, this message translates to:
  /// **'Bricks'**
  String get categoryBricks;

  /// No description provided for @materialPortlandCement.
  ///
  /// In en, this message translates to:
  /// **'Portland Cement'**
  String get materialPortlandCement;

  /// No description provided for @materialRebarSteel.
  ///
  /// In en, this message translates to:
  /// **'Rebar Steel'**
  String get materialRebarSteel;

  /// No description provided for @materialHollowBricks.
  ///
  /// In en, this message translates to:
  /// **'Hollow Bricks'**
  String get materialHollowBricks;

  /// No description provided for @materialWashedSand.
  ///
  /// In en, this message translates to:
  /// **'Washed Sand'**
  String get materialWashedSand;

  /// No description provided for @materialGravel.
  ///
  /// In en, this message translates to:
  /// **'Gravel'**
  String get materialGravel;

  /// No description provided for @notifCategoryExperts.
  ///
  /// In en, this message translates to:
  /// **'Experts'**
  String get notifCategoryExperts;

  /// No description provided for @notifCategorySite.
  ///
  /// In en, this message translates to:
  /// **'Site'**
  String get notifCategorySite;

  /// No description provided for @notifCategoryQuotesOrders.
  ///
  /// In en, this message translates to:
  /// **'Quotes & Orders'**
  String get notifCategoryQuotesOrders;

  /// No description provided for @navProject.
  ///
  /// In en, this message translates to:
  /// **'Project'**
  String get navProject;

  /// No description provided for @navMarket.
  ///
  /// In en, this message translates to:
  /// **'Market'**
  String get navMarket;

  /// No description provided for @navPremium.
  ///
  /// In en, this message translates to:
  /// **'Premium'**
  String get navPremium;

  /// No description provided for @navProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get navProfile;

  /// No description provided for @headerNewProject.
  ///
  /// In en, this message translates to:
  /// **'+ New Project'**
  String get headerNewProject;

  /// No description provided for @headerNoProjectsYet.
  ///
  /// In en, this message translates to:
  /// **'No Projects Yet'**
  String get headerNoProjectsYet;

  /// No description provided for @headerNotificationsTooltip.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get headerNotificationsTooltip;

  /// No description provided for @welcomeHeadline.
  ///
  /// In en, this message translates to:
  /// **'Let\'s Build Algeria'**
  String get welcomeHeadline;

  /// No description provided for @welcomeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Plan, budget, and build your construction project.'**
  String get welcomeSubtitle;

  /// No description provided for @welcomeGetStarted.
  ///
  /// In en, this message translates to:
  /// **'Get Started'**
  String get welcomeGetStarted;

  /// No description provided for @welcomeSignIn.
  ///
  /// In en, this message translates to:
  /// **'Sign In'**
  String get welcomeSignIn;

  /// No description provided for @loginSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Your construction site with peace of mind'**
  String get loginSubtitle;

  /// No description provided for @loginTabSignIn.
  ///
  /// In en, this message translates to:
  /// **'Sign In'**
  String get loginTabSignIn;

  /// No description provided for @loginTabCreateAccount.
  ///
  /// In en, this message translates to:
  /// **'Create Account'**
  String get loginTabCreateAccount;

  /// No description provided for @loginFooter.
  ///
  /// In en, this message translates to:
  /// **'BinaMarket • Built for Algeria\'s builders'**
  String get loginFooter;

  /// No description provided for @loginPhoneOrEmail.
  ///
  /// In en, this message translates to:
  /// **'Phone or Email'**
  String get loginPhoneOrEmail;

  /// No description provided for @loginPhoneOrEmailHint.
  ///
  /// In en, this message translates to:
  /// **'0550 12 34 56 or name@domain.dz'**
  String get loginPhoneOrEmailHint;

  /// No description provided for @loginRequired.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get loginRequired;

  /// No description provided for @loginPassword.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get loginPassword;

  /// No description provided for @loginForgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get loginForgotPassword;

  /// No description provided for @loginMin6Chars.
  ///
  /// In en, this message translates to:
  /// **'Minimum 6 characters'**
  String get loginMin6Chars;

  /// No description provided for @loginDirectAccessInfo.
  ///
  /// In en, this message translates to:
  /// **'Direct access to your site quotes, material orders, and negotiated contractor rates.'**
  String get loginDirectAccessInfo;

  /// No description provided for @loginFullName.
  ///
  /// In en, this message translates to:
  /// **'Full Name'**
  String get loginFullName;

  /// No description provided for @loginInvalidContact.
  ///
  /// In en, this message translates to:
  /// **'Invalid contact'**
  String get loginInvalidContact;

  /// No description provided for @loginPasswordMin8Hint.
  ///
  /// In en, this message translates to:
  /// **'8 characters min.'**
  String get loginPasswordMin8Hint;

  /// No description provided for @loginSecurityLevel.
  ///
  /// In en, this message translates to:
  /// **'Security level'**
  String get loginSecurityLevel;

  /// No description provided for @loginStrengthWeak.
  ///
  /// In en, this message translates to:
  /// **'Weak'**
  String get loginStrengthWeak;

  /// No description provided for @loginStrengthMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get loginStrengthMedium;

  /// No description provided for @loginStrengthStrong.
  ///
  /// In en, this message translates to:
  /// **'Strong'**
  String get loginStrengthStrong;

  /// No description provided for @loginWilayaHint.
  ///
  /// In en, this message translates to:
  /// **'Wilaya'**
  String get loginWilayaHint;

  /// No description provided for @loginCommuneHint.
  ///
  /// In en, this message translates to:
  /// **'Commune'**
  String get loginCommuneHint;

  /// No description provided for @loginExactAddressInfo.
  ///
  /// In en, this message translates to:
  /// **'Exact street address is never required.'**
  String get loginExactAddressInfo;

  /// No description provided for @loginCreateMyAccount.
  ///
  /// In en, this message translates to:
  /// **'Create My Account'**
  String get loginCreateMyAccount;

  /// No description provided for @langChooseTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose Language'**
  String get langChooseTitle;

  /// No description provided for @langChooseSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Select the display language'**
  String get langChooseSubtitle;

  /// No description provided for @langEnglishSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Default (LTR reading direction)'**
  String get langEnglishSubtitle;

  /// No description provided for @langFrenchSubtitle.
  ///
  /// In en, this message translates to:
  /// **'french language (LTR)'**
  String get langFrenchSubtitle;

  /// No description provided for @langArabicSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Right-to-left reading (RTL)'**
  String get langArabicSubtitle;

  /// No description provided for @langApplyChanges.
  ///
  /// In en, this message translates to:
  /// **'apply Changes'**
  String get langApplyChanges;

  /// No description provided for @langActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get langActive;

  /// No description provided for @unitSqm.
  ///
  /// In en, this message translates to:
  /// **'m²'**
  String get unitSqm;

  /// No description provided for @createProjectTitle.
  ///
  /// In en, this message translates to:
  /// **'New Project'**
  String get createProjectTitle;

  /// No description provided for @createProjectStep1Of2.
  ///
  /// In en, this message translates to:
  /// **'STEP 1 OF 2'**
  String get createProjectStep1Of2;

  /// No description provided for @createProject50Complete.
  ///
  /// In en, this message translates to:
  /// **'50% complete'**
  String get createProject50Complete;

  /// No description provided for @createProjectSiteSpecs.
  ///
  /// In en, this message translates to:
  /// **'Site Specifications'**
  String get createProjectSiteSpecs;

  /// No description provided for @createProjectBuildingType.
  ///
  /// In en, this message translates to:
  /// **'BUILDING TYPE'**
  String get createProjectBuildingType;

  /// No description provided for @createProjectHouseSub.
  ///
  /// In en, this message translates to:
  /// **'GF+1, Villa'**
  String get createProjectHouseSub;

  /// No description provided for @createProjectSchool.
  ///
  /// In en, this message translates to:
  /// **'School'**
  String get createProjectSchool;

  /// No description provided for @createProjectSchoolSub.
  ///
  /// In en, this message translates to:
  /// **'Educational'**
  String get createProjectSchoolSub;

  /// No description provided for @createProjectBuildingSub.
  ///
  /// In en, this message translates to:
  /// **'Commercial'**
  String get createProjectBuildingSub;

  /// No description provided for @createProjectNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Project Name'**
  String get createProjectNameLabel;

  /// No description provided for @createProjectNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Family Villa - Boumerdès'**
  String get createProjectNameHint;

  /// No description provided for @createProjectNameError.
  ///
  /// In en, this message translates to:
  /// **'Enter a project name'**
  String get createProjectNameError;

  /// No description provided for @createProjectWilayaLabel.
  ///
  /// In en, this message translates to:
  /// **'Site Wilaya'**
  String get createProjectWilayaLabel;

  /// No description provided for @createProjectWilayaHint.
  ///
  /// In en, this message translates to:
  /// **'Select Wilaya'**
  String get createProjectWilayaHint;

  /// No description provided for @createProjectLandArea.
  ///
  /// In en, this message translates to:
  /// **'Land Area'**
  String get createProjectLandArea;

  /// No description provided for @createProjectBudget.
  ///
  /// In en, this message translates to:
  /// **'Allocated Budget'**
  String get createProjectBudget;

  /// No description provided for @createProjectEstimateInfo.
  ///
  /// In en, this message translates to:
  /// **'We estimate total cost and distribute your budget across phases based on material rates in your wilaya.'**
  String get createProjectEstimateInfo;

  /// No description provided for @createProjectSubmit.
  ///
  /// In en, this message translates to:
  /// **'Estimate My Project'**
  String get createProjectSubmit;

  /// No description provided for @createProjectBreakdownPreview.
  ///
  /// In en, this message translates to:
  /// **'Phase Breakdown Preview'**
  String get createProjectBreakdownPreview;

  /// No description provided for @createProjectAuto.
  ///
  /// In en, this message translates to:
  /// **'AUTO'**
  String get createProjectAuto;

  /// No description provided for @createProjectStructuralShort.
  ///
  /// In en, this message translates to:
  /// **'Structural'**
  String get createProjectStructuralShort;

  /// No description provided for @createProjectSecondFixShort.
  ///
  /// In en, this message translates to:
  /// **'Second Fix'**
  String get createProjectSecondFixShort;

  /// No description provided for @createProjectFinishesShort.
  ///
  /// In en, this message translates to:
  /// **'Finishes'**
  String get createProjectFinishesShort;

  /// No description provided for @trackAddExpenseTitle.
  ///
  /// In en, this message translates to:
  /// **'Add Site Expense'**
  String get trackAddExpenseTitle;

  /// No description provided for @trackExpenseDescLabel.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get trackExpenseDescLabel;

  /// No description provided for @trackExpenseDescHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Steel Rebar 12mm'**
  String get trackExpenseDescHint;

  /// No description provided for @trackExpenseAmountLabel.
  ///
  /// In en, this message translates to:
  /// **'Amount (DA)'**
  String get trackExpenseAmountLabel;

  /// No description provided for @trackExpenseAmountHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. 65000'**
  String get trackExpenseAmountHint;

  /// No description provided for @trackExpenseCategoryLabel.
  ///
  /// In en, this message translates to:
  /// **'Phase / Category'**
  String get trackExpenseCategoryLabel;

  /// No description provided for @commonCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get commonCancel;

  /// No description provided for @commonAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get commonAdd;

  /// No description provided for @commonAlgeria.
  ///
  /// In en, this message translates to:
  /// **'Algeria'**
  String get commonAlgeria;

  /// No description provided for @commonGeneral.
  ///
  /// In en, this message translates to:
  /// **'General'**
  String get commonGeneral;

  /// No description provided for @trackNoProjectsTitle.
  ///
  /// In en, this message translates to:
  /// **'No Projects Yet'**
  String get trackNoProjectsTitle;

  /// No description provided for @trackNoProjectsDesc.
  ///
  /// In en, this message translates to:
  /// **'Create your first construction project to track your budget, phases, and material expenses.'**
  String get trackNoProjectsDesc;

  /// No description provided for @trackCreateFirstProject.
  ///
  /// In en, this message translates to:
  /// **'Create First Project'**
  String get trackCreateFirstProject;

  /// No description provided for @trackWilayaPrefix.
  ///
  /// In en, this message translates to:
  /// **'Wilaya {code} – {name}'**
  String trackWilayaPrefix(String code, String name);

  /// No description provided for @trackNewLot.
  ///
  /// In en, this message translates to:
  /// **'New Lot'**
  String get trackNewLot;

  /// No description provided for @trackBudgetLabel.
  ///
  /// In en, this message translates to:
  /// **'BUDGET'**
  String get trackBudgetLabel;

  /// No description provided for @trackSpentLabel.
  ///
  /// In en, this message translates to:
  /// **'SPENT'**
  String get trackSpentLabel;

  /// No description provided for @trackRemainingLabel.
  ///
  /// In en, this message translates to:
  /// **'REMAINING'**
  String get trackRemainingLabel;

  /// No description provided for @trackSegmentBudget.
  ///
  /// In en, this message translates to:
  /// **'Budget'**
  String get trackSegmentBudget;

  /// No description provided for @trackSegmentRoadmap.
  ///
  /// In en, this message translates to:
  /// **'Roadmap'**
  String get trackSegmentRoadmap;

  /// No description provided for @trackSegmentTracking.
  ///
  /// In en, this message translates to:
  /// **'Tracking'**
  String get trackSegmentTracking;

  /// No description provided for @trackForecastRange.
  ///
  /// In en, this message translates to:
  /// **'FORECAST RANGE'**
  String get trackForecastRange;

  /// No description provided for @trackOnBudget.
  ///
  /// In en, this message translates to:
  /// **'On Budget'**
  String get trackOnBudget;

  /// No description provided for @trackIndicativeEstimate.
  ///
  /// In en, this message translates to:
  /// **'Indicative estimate based on {wilaya} market rates.'**
  String trackIndicativeEstimate(String wilaya);

  /// No description provided for @trackPhaseBreakdown.
  ///
  /// In en, this message translates to:
  /// **'Phase Breakdown'**
  String get trackPhaseBreakdown;

  /// No description provided for @trackKeyStagesCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 key stage} other{{count} key stages}}'**
  String trackKeyStagesCount(int count);

  /// No description provided for @trackCalculateNeeds.
  ///
  /// In en, this message translates to:
  /// **'Calculate Material Needs'**
  String get trackCalculateNeeds;

  /// No description provided for @trackSiteRoadmap.
  ///
  /// In en, this message translates to:
  /// **'Site Roadmap'**
  String get trackSiteRoadmap;

  /// No description provided for @trackPhasesDoneOf.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} done'**
  String trackPhasesDoneOf(int done, int total);

  /// No description provided for @trackPhaseDone.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get trackPhaseDone;

  /// No description provided for @trackPhaseInProgress.
  ///
  /// In en, this message translates to:
  /// **'In Progress'**
  String get trackPhaseInProgress;

  /// No description provided for @trackPhaseUpcoming.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get trackPhaseUpcoming;

  /// No description provided for @trackMarkCompleted.
  ///
  /// In en, this message translates to:
  /// **'Mark as Completed'**
  String get trackMarkCompleted;

  /// No description provided for @trackViewMaterialsForStage.
  ///
  /// In en, this message translates to:
  /// **'View materials for this stage'**
  String get trackViewMaterialsForStage;

  /// No description provided for @trackOverallProgress.
  ///
  /// In en, this message translates to:
  /// **'Overall Site Progress'**
  String get trackOverallProgress;

  /// No description provided for @trackPhaseBudgetAlert.
  ///
  /// In en, this message translates to:
  /// **'Phase Budget Alert'**
  String get trackPhaseBudgetAlert;

  /// No description provided for @trackPhaseBudgetAlertDesc.
  ///
  /// In en, this message translates to:
  /// **'{phase} is at {percent}% of its allocated budget.'**
  String trackPhaseBudgetAlertDesc(String phase, int percent);

  /// No description provided for @trackRecentExpenses.
  ///
  /// In en, this message translates to:
  /// **'Recent Expenses'**
  String get trackRecentExpenses;

  /// No description provided for @trackNoExpensesYet.
  ///
  /// In en, this message translates to:
  /// **'No expenses recorded yet.'**
  String get trackNoExpensesYet;

  /// No description provided for @trackSiteExpenseFallback.
  ///
  /// In en, this message translates to:
  /// **'Site Expense'**
  String get trackSiteExpenseFallback;

  /// No description provided for @calcFormulaTitle.
  ///
  /// In en, this message translates to:
  /// **'How Quantities Are Estimated'**
  String get calcFormulaTitle;

  /// No description provided for @calcFormulaBody.
  ///
  /// In en, this message translates to:
  /// **'Material quantities are scaled from standard Algerian structural work ratios per built m², multiplied by the number of floors and your chosen waste & cutting margin.'**
  String get calcFormulaBody;

  /// No description provided for @calcGotIt.
  ///
  /// In en, this message translates to:
  /// **'Got it'**
  String get calcGotIt;

  /// No description provided for @calcNoActiveProject.
  ///
  /// In en, this message translates to:
  /// **'No active project'**
  String get calcNoActiveProject;

  /// No description provided for @calcEstimateSaved.
  ///
  /// In en, this message translates to:
  /// **'Material estimate saved to project.'**
  String get calcEstimateSaved;

  /// No description provided for @calcTitle.
  ///
  /// In en, this message translates to:
  /// **'Material Calculator'**
  String get calcTitle;

  /// No description provided for @calcNeedsEstimation.
  ///
  /// In en, this message translates to:
  /// **'Needs Estimation'**
  String get calcNeedsEstimation;

  /// No description provided for @calcCalibratedPerSqm.
  ///
  /// In en, this message translates to:
  /// **'Calibrated per built m²'**
  String get calcCalibratedPerSqm;

  /// No description provided for @calcStructuralMasonry.
  ///
  /// In en, this message translates to:
  /// **'STRUCTURAL & MASONRY'**
  String get calcStructuralMasonry;

  /// No description provided for @calcViewingOffersFor.
  ///
  /// In en, this message translates to:
  /// **'Viewing marketplace offers for {material}'**
  String calcViewingOffersFor(String material);

  /// No description provided for @calcSelectProjectFirst.
  ///
  /// In en, this message translates to:
  /// **'Please create or select a project first.'**
  String get calcSelectProjectFirst;

  /// No description provided for @calcOpeningAllOffers.
  ///
  /// In en, this message translates to:
  /// **'Opening marketplace offers for this estimate'**
  String get calcOpeningAllOffers;

  /// No description provided for @calcParamsTitle.
  ///
  /// In en, this message translates to:
  /// **'Calculation Parameters'**
  String get calcParamsTitle;

  /// No description provided for @calcHelpTooltip.
  ///
  /// In en, this message translates to:
  /// **'Calculation help'**
  String get calcHelpTooltip;

  /// No description provided for @calcBuiltGroundArea.
  ///
  /// In en, this message translates to:
  /// **'Built Ground Area'**
  String get calcBuiltGroundArea;

  /// No description provided for @calcGrossArea.
  ///
  /// In en, this message translates to:
  /// **'GROSS AREA'**
  String get calcGrossArea;

  /// No description provided for @calcNumLevels.
  ///
  /// In en, this message translates to:
  /// **'Number of Levels (Floors)'**
  String get calcNumLevels;

  /// No description provided for @calcStructureTag.
  ///
  /// In en, this message translates to:
  /// **'Structure'**
  String get calcStructureTag;

  /// No description provided for @calcWasteMargin.
  ///
  /// In en, this message translates to:
  /// **'Waste & Cutting Margin'**
  String get calcWasteMargin;

  /// No description provided for @calcSiteAccuracyTag.
  ///
  /// In en, this message translates to:
  /// **'Site accuracy'**
  String get calcSiteAccuracyTag;

  /// No description provided for @calcRecommendedMargin.
  ///
  /// In en, this message translates to:
  /// **'Recommended for Algerian sites: 50% to 70%'**
  String get calcRecommendedMargin;

  /// No description provided for @calcCalculateNeeds.
  ///
  /// In en, this message translates to:
  /// **'Calculate Needs'**
  String get calcCalculateNeeds;

  /// No description provided for @calcEstimatedBudget.
  ///
  /// In en, this message translates to:
  /// **'ESTIMATED MATERIALS BUDGET'**
  String get calcEstimatedBudget;

  /// No description provided for @calcAlgerianDinar.
  ///
  /// In en, this message translates to:
  /// **'Algerian Dinar'**
  String get calcAlgerianDinar;

  /// No description provided for @calcStructuralRatioNote.
  ///
  /// In en, this message translates to:
  /// **'Represents ~42% of estimated structural work cost for this building size.'**
  String get calcStructuralRatioNote;

  /// No description provided for @calcDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'Indicative estimate based on average DZD market rates. It does not replace a formal assessment by a civil engineer or an approved engineering office (DPA).'**
  String get calcDisclaimer;

  /// No description provided for @calcSavedButton.
  ///
  /// In en, this message translates to:
  /// **'Estimate Saved!'**
  String get calcSavedButton;

  /// No description provided for @calcSaveToProject.
  ///
  /// In en, this message translates to:
  /// **'Save to Project'**
  String get calcSaveToProject;

  /// No description provided for @calcViewOffers.
  ///
  /// In en, this message translates to:
  /// **'View Offers'**
  String get calcViewOffers;

  /// No description provided for @storeSelectProjectFirst.
  ///
  /// In en, this message translates to:
  /// **'Please create or select a project first.'**
  String get storeSelectProjectFirst;

  /// No description provided for @storeAddedToCart.
  ///
  /// In en, this message translates to:
  /// **'Added {product} to cart ({count, plural, =1{1 item} other{{count} items}}).'**
  String storeAddedToCart(String product, int count);

  /// No description provided for @storeDeliveryBanner.
  ///
  /// In en, this message translates to:
  /// **'Wilaya {code} – {name} ({project})'**
  String storeDeliveryBanner(String code, String name, String project);

  /// No description provided for @storeNoProjectBanner.
  ///
  /// In en, this message translates to:
  /// **'Select or create a project for delivery'**
  String get storeNoProjectBanner;

  /// No description provided for @storeActiveDeliveryTo.
  ///
  /// In en, this message translates to:
  /// **'ACTIVE DELIVERY TO'**
  String get storeActiveDeliveryTo;

  /// No description provided for @storeChange.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get storeChange;

  /// No description provided for @storeSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Cement, bricks, steel...'**
  String get storeSearchHint;

  /// No description provided for @storeFiltersCount.
  ///
  /// In en, this message translates to:
  /// **'Filters ({count})'**
  String storeFiltersCount(int count);

  /// No description provided for @storeFilters.
  ///
  /// In en, this message translates to:
  /// **'Filters'**
  String get storeFilters;

  /// No description provided for @storeSortPriceAsc.
  ///
  /// In en, this message translates to:
  /// **'Sort: Price ↑'**
  String get storeSortPriceAsc;

  /// No description provided for @storeSortPriceDesc.
  ///
  /// In en, this message translates to:
  /// **'Sort: Price ↓'**
  String get storeSortPriceDesc;

  /// No description provided for @storeInStock.
  ///
  /// In en, this message translates to:
  /// **'In Stock'**
  String get storeInStock;

  /// No description provided for @storeInStockCount.
  ///
  /// In en, this message translates to:
  /// **'In stock ({count} {unit})'**
  String storeInStockCount(int count, String unit);

  /// No description provided for @storeUnitFallback.
  ///
  /// In en, this message translates to:
  /// **'units'**
  String get storeUnitFallback;

  /// No description provided for @storeUnitSingleFallback.
  ///
  /// In en, this message translates to:
  /// **'unit'**
  String get storeUnitSingleFallback;

  /// No description provided for @storeTempOut.
  ///
  /// In en, this message translates to:
  /// **'Temporarily out'**
  String get storeTempOut;

  /// No description provided for @storeDeliveryAvailable.
  ///
  /// In en, this message translates to:
  /// **'Delivery available'**
  String get storeDeliveryAvailable;

  /// No description provided for @storeEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No matching materials'**
  String get storeEmptyTitle;

  /// No description provided for @storeEmptySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Try clearing your search or expanding the price range.'**
  String get storeEmptySubtitle;

  /// No description provided for @storeResetFilters.
  ///
  /// In en, this message translates to:
  /// **'Reset Filters'**
  String get storeResetFilters;

  /// No description provided for @storeMaterialCategories.
  ///
  /// In en, this message translates to:
  /// **'Material Categories'**
  String get storeMaterialCategories;

  /// No description provided for @storeTradesCount.
  ///
  /// In en, this message translates to:
  /// **'{count} TRADES'**
  String storeTradesCount(int count);

  /// No description provided for @storeFilterTitle.
  ///
  /// In en, this message translates to:
  /// **'Filter Materials'**
  String get storeFilterTitle;

  /// No description provided for @storeReset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get storeReset;

  /// No description provided for @storePriceRangeLabel.
  ///
  /// In en, this message translates to:
  /// **'Price Range (DA)'**
  String get storePriceRangeLabel;

  /// No description provided for @storePriceRangeValue.
  ///
  /// In en, this message translates to:
  /// **'{min} to {max} DA'**
  String storePriceRangeValue(String min, String max);

  /// No description provided for @storeFilterInStockTitle.
  ///
  /// In en, this message translates to:
  /// **'In Stock Only'**
  String get storeFilterInStockTitle;

  /// No description provided for @storeFilterInStockSub.
  ///
  /// In en, this message translates to:
  /// **'Immediate availability at depot'**
  String get storeFilterInStockSub;

  /// No description provided for @storeFilterDeliveryTitle.
  ///
  /// In en, this message translates to:
  /// **'Delivery to My Wilaya'**
  String get storeFilterDeliveryTitle;

  /// No description provided for @storeFilterDeliverySub.
  ///
  /// In en, this message translates to:
  /// **'Boumerdès (35) and nearby communes'**
  String get storeFilterDeliverySub;

  /// No description provided for @storeFilterVerifiedTitle.
  ///
  /// In en, this message translates to:
  /// **'Verified Suppliers'**
  String get storeFilterVerifiedTitle;

  /// No description provided for @storeFilterVerifiedSub.
  ///
  /// In en, this message translates to:
  /// **'Commercial register & quality certified'**
  String get storeFilterVerifiedSub;

  /// No description provided for @storeApplyFilters.
  ///
  /// In en, this message translates to:
  /// **'Apply Filters'**
  String get storeApplyFilters;

  /// No description provided for @deliveryConfirmOrderBtn.
  ///
  /// In en, this message translates to:
  /// **'Confirm Order ({amount} DA)'**
  String deliveryConfirmOrderBtn(String amount);

  /// No description provided for @deliveryMySiteCart.
  ///
  /// In en, this message translates to:
  /// **'My Site Cart'**
  String get deliveryMySiteCart;

  /// No description provided for @deliveryStep1Of2.
  ///
  /// In en, this message translates to:
  /// **'STEP 1/2'**
  String get deliveryStep1Of2;

  /// No description provided for @deliverySummaryStepLabel.
  ///
  /// In en, this message translates to:
  /// **'1. Summary & Delivery'**
  String get deliverySummaryStepLabel;

  /// No description provided for @deliverySupplierFallback.
  ///
  /// In en, this message translates to:
  /// **'BinaMarket Supplier'**
  String get deliverySupplierFallback;

  /// No description provided for @deliveryWilayaLabel.
  ///
  /// In en, this message translates to:
  /// **'Wilaya {name}'**
  String deliveryWilayaLabel(String name);

  /// No description provided for @deliveryVerified.
  ///
  /// In en, this message translates to:
  /// **'Verified'**
  String get deliveryVerified;

  /// No description provided for @deliveryQuantity.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get deliveryQuantity;

  /// No description provided for @deliveryMethodTitle.
  ///
  /// In en, this message translates to:
  /// **'Delivery Method'**
  String get deliveryMethodTitle;

  /// No description provided for @deliveryDestinationSite.
  ///
  /// In en, this message translates to:
  /// **'DESTINATION SITE'**
  String get deliveryDestinationSite;

  /// No description provided for @deliveryAddressHint.
  ///
  /// In en, this message translates to:
  /// **'Delivery street / site address'**
  String get deliveryAddressHint;

  /// No description provided for @deliveryTruckAvailable.
  ///
  /// In en, this message translates to:
  /// **'15t dump truck delivery available'**
  String get deliveryTruckAvailable;

  /// No description provided for @deliveryWilayaUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Delivery unavailable in this wilaya'**
  String get deliveryWilayaUnavailable;

  /// No description provided for @deliveryDirectTitle.
  ///
  /// In en, this message translates to:
  /// **'Direct site delivery'**
  String get deliveryDirectTitle;

  /// No description provided for @deliveryDirectDetail.
  ///
  /// In en, this message translates to:
  /// **'Estimated time: 24 to 48h'**
  String get deliveryDirectDetail;

  /// No description provided for @deliveryPickupTitle.
  ///
  /// In en, this message translates to:
  /// **'Supplier pickup'**
  String get deliveryPickupTitle;

  /// No description provided for @deliveryPickupDetail.
  ///
  /// In en, this message translates to:
  /// **'{wilaya} Depot • Ready in 4h'**
  String deliveryPickupDetail(String wilaya);

  /// No description provided for @deliveryFreePrice.
  ///
  /// In en, this message translates to:
  /// **'0 DA'**
  String get deliveryFreePrice;

  /// No description provided for @deliveryAssignProjectHub.
  ///
  /// In en, this message translates to:
  /// **'Assign to Project Hub'**
  String get deliveryAssignProjectHub;

  /// No description provided for @deliveryAssignProjectDesc.
  ///
  /// In en, this message translates to:
  /// **'Link this supply order to automatically deduct the amount from the execution phase.'**
  String get deliveryAssignProjectDesc;

  /// No description provided for @deliveryActivePhaseFallback.
  ///
  /// In en, this message translates to:
  /// **'Active Phase'**
  String get deliveryActivePhaseFallback;

  /// No description provided for @deliveryPaymentOnDeliveryTitle.
  ///
  /// In en, this message translates to:
  /// **'Payment on Delivery'**
  String get deliveryPaymentOnDeliveryTitle;

  /// No description provided for @deliveryPaymentOnDeliveryDesc.
  ///
  /// In en, this message translates to:
  /// **'Payment arranged directly with the supplier on-site (Cash, Certified Check, or Bank Transfer).'**
  String get deliveryPaymentOnDeliveryDesc;

  /// No description provided for @deliveryOrderSummary.
  ///
  /// In en, this message translates to:
  /// **'Order Summary'**
  String get deliveryOrderSummary;

  /// No description provided for @deliveryMaterialsSubtotal.
  ///
  /// In en, this message translates to:
  /// **'Materials subtotal ({count, plural, =1{1 item} other{{count} items}})'**
  String deliveryMaterialsSubtotal(int count);

  /// No description provided for @deliveryLogisticsFee.
  ///
  /// In en, this message translates to:
  /// **'Logistics & truck fee'**
  String get deliveryLogisticsFee;

  /// No description provided for @deliveryOrderTotal.
  ///
  /// In en, this message translates to:
  /// **'ORDER TOTAL'**
  String get deliveryOrderTotal;

  /// No description provided for @deliveryRemainingImpact.
  ///
  /// In en, this message translates to:
  /// **'Remaining budget impact'**
  String get deliveryRemainingImpact;

  /// No description provided for @deliveryBudgetRemainsPct.
  ///
  /// In en, this message translates to:
  /// **'{percent}% of project budget remains.'**
  String deliveryBudgetRemainsPct(int percent);

  /// No description provided for @deliveryCartEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Your cart is empty'**
  String get deliveryCartEmptyTitle;

  /// No description provided for @deliveryNoProjectTitle.
  ///
  /// In en, this message translates to:
  /// **'No active project yet'**
  String get deliveryNoProjectTitle;

  /// No description provided for @deliveryCartEmptyDesc.
  ///
  /// In en, this message translates to:
  /// **'Select the aggregates, binders, and steel needed for your floor slab.'**
  String get deliveryCartEmptyDesc;

  /// No description provided for @deliveryNoProjectDesc.
  ///
  /// In en, this message translates to:
  /// **'Create a construction project first to order materials and schedule deliveries to your site.'**
  String get deliveryNoProjectDesc;

  /// No description provided for @deliveryBrowseHint.
  ///
  /// In en, this message translates to:
  /// **'Browse the marketplace to add materials.'**
  String get deliveryBrowseHint;

  /// No description provided for @deliveryBrowseMaterials.
  ///
  /// In en, this message translates to:
  /// **'Browse Materials'**
  String get deliveryBrowseMaterials;

  /// No description provided for @deliveryChoosePayment.
  ///
  /// In en, this message translates to:
  /// **'Choose Payment Method'**
  String get deliveryChoosePayment;

  /// No description provided for @deliveryTotalToPay.
  ///
  /// In en, this message translates to:
  /// **'Total to pay: {amount} DA'**
  String deliveryTotalToPay(String amount);

  /// No description provided for @deliveryEdahabiaTitle.
  ///
  /// In en, this message translates to:
  /// **'Edahabia (Algérie Poste)'**
  String get deliveryEdahabiaTitle;

  /// No description provided for @deliveryEdahabiaSub.
  ///
  /// In en, this message translates to:
  /// **'Pay with your Edahabia card / RIP'**
  String get deliveryEdahabiaSub;

  /// No description provided for @deliveryCibTitle.
  ///
  /// In en, this message translates to:
  /// **'CIB Bank Card'**
  String get deliveryCibTitle;

  /// No description provided for @deliveryCibSub.
  ///
  /// In en, this message translates to:
  /// **'Pay with your Algerian CIB card / RIP'**
  String get deliveryCibSub;

  /// No description provided for @deliveryCashTitle.
  ///
  /// In en, this message translates to:
  /// **'Cash on Delivery (By Hand)'**
  String get deliveryCashTitle;

  /// No description provided for @deliveryCashSub.
  ///
  /// In en, this message translates to:
  /// **'Pay in cash when materials arrive on site'**
  String get deliveryCashSub;

  /// No description provided for @deliveryEdahabiaDetails.
  ///
  /// In en, this message translates to:
  /// **'Edahabia Card & RIP Details'**
  String get deliveryEdahabiaDetails;

  /// No description provided for @deliveryCibDetails.
  ///
  /// In en, this message translates to:
  /// **'CIB Card & RIP Details'**
  String get deliveryCibDetails;

  /// No description provided for @deliveryCardRipHint.
  ///
  /// In en, this message translates to:
  /// **'RIP / Card Number (16–20 digits)'**
  String get deliveryCardRipHint;

  /// No description provided for @deliveryCardRipError.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid card or RIP number'**
  String get deliveryCardRipError;

  /// No description provided for @deliveryCardHolderHint.
  ///
  /// In en, this message translates to:
  /// **'Cardholder Full Name'**
  String get deliveryCardHolderHint;

  /// No description provided for @deliveryCardHolderError.
  ///
  /// In en, this message translates to:
  /// **'Enter cardholder name'**
  String get deliveryCardHolderError;

  /// No description provided for @deliveryCardExpiryHint.
  ///
  /// In en, this message translates to:
  /// **'MM/YY'**
  String get deliveryCardExpiryHint;

  /// No description provided for @deliveryCardCvvHint.
  ///
  /// In en, this message translates to:
  /// **'CVV'**
  String get deliveryCardCvvHint;

  /// No description provided for @deliveryCardCvvError.
  ///
  /// In en, this message translates to:
  /// **'3 digits'**
  String get deliveryCardCvvError;

  /// No description provided for @deliveryCashNote.
  ///
  /// In en, this message translates to:
  /// **'Pay in cash directly upon unloading and quality verification at your site.'**
  String get deliveryCashNote;

  /// No description provided for @deliveryEdahabiaShort.
  ///
  /// In en, this message translates to:
  /// **'Edahabia Card / RIP'**
  String get deliveryEdahabiaShort;

  /// No description provided for @deliveryCibShort.
  ///
  /// In en, this message translates to:
  /// **'CIB Bank Card / RIP'**
  String get deliveryCibShort;

  /// No description provided for @deliveryPayConfirmBtn.
  ///
  /// In en, this message translates to:
  /// **'Pay & Confirm ({amount} DA)'**
  String deliveryPayConfirmBtn(String amount);

  /// No description provided for @deliveryConfirmCashBtn.
  ///
  /// In en, this message translates to:
  /// **'Confirm Cash Order'**
  String get deliveryConfirmCashBtn;

  /// No description provided for @deliveryOrderSentTitle.
  ///
  /// In en, this message translates to:
  /// **'Order Sent Successfully!'**
  String get deliveryOrderSentTitle;

  /// No description provided for @deliveryOrderConfirmedBadge.
  ///
  /// In en, this message translates to:
  /// **'{orderNumber} • Order Confirmed'**
  String deliveryOrderConfirmedBadge(String orderNumber);

  /// No description provided for @deliveryOrderSentDesc.
  ///
  /// In en, this message translates to:
  /// **'The preparation slip has been sent to the depot. The logistics manager will call you to confirm truck access.'**
  String get deliveryOrderSentDesc;

  /// No description provided for @deliveryEstDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Estimated delivery date'**
  String get deliveryEstDateLabel;

  /// No description provided for @deliveryEstDateDirect.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow, 08:30 - 11:30'**
  String get deliveryEstDateDirect;

  /// No description provided for @deliveryEstDatePickup.
  ///
  /// In en, this message translates to:
  /// **'Pickup within 4h'**
  String get deliveryEstDatePickup;

  /// No description provided for @deliveryLocationLabel.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get deliveryLocationLabel;

  /// No description provided for @deliveryPaymentMethodLabel.
  ///
  /// In en, this message translates to:
  /// **'Payment method'**
  String get deliveryPaymentMethodLabel;

  /// No description provided for @deliveryTotalDueLabel.
  ///
  /// In en, this message translates to:
  /// **'Total due'**
  String get deliveryTotalDueLabel;

  /// No description provided for @deliveryViewInTracker.
  ///
  /// In en, this message translates to:
  /// **'View in Project Tracker'**
  String get deliveryViewInTracker;

  /// No description provided for @deliveryContinueShopping.
  ///
  /// In en, this message translates to:
  /// **'Continue Shopping'**
  String get deliveryContinueShopping;

  /// No description provided for @profileMemberType.
  ///
  /// In en, this message translates to:
  /// **'Individual Member'**
  String get profileMemberType;

  /// No description provided for @profileProjectsSection.
  ///
  /// In en, this message translates to:
  /// **'Projects & Construction'**
  String get profileProjectsSection;

  /// No description provided for @profileActiveCount.
  ///
  /// In en, this message translates to:
  /// **'{count} active'**
  String profileActiveCount(int count);

  /// No description provided for @profileMyProjects.
  ///
  /// In en, this message translates to:
  /// **'My Projects'**
  String get profileMyProjects;

  /// No description provided for @profileNewProject.
  ///
  /// In en, this message translates to:
  /// **'+ New Construction Project'**
  String get profileNewProject;

  /// No description provided for @profileQuotesOrders.
  ///
  /// In en, this message translates to:
  /// **'Quotes & Market Orders'**
  String get profileQuotesOrders;

  /// No description provided for @profileScheduledDeliveries.
  ///
  /// In en, this message translates to:
  /// **'2 scheduled deliveries'**
  String get profileScheduledDeliveries;

  /// No description provided for @profileAppPreferences.
  ///
  /// In en, this message translates to:
  /// **'App Preferences'**
  String get profileAppPreferences;

  /// No description provided for @profileLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get profileLanguage;

  /// No description provided for @profileDefaultWilaya.
  ///
  /// In en, this message translates to:
  /// **'Default Wilaya'**
  String get profileDefaultWilaya;

  /// No description provided for @profileNotificationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Construction Notification'**
  String get profileNotificationsTitle;

  /// No description provided for @profileNotificationsSub.
  ///
  /// In en, this message translates to:
  /// **'Delivery reminders & budget alerts'**
  String get profileNotificationsSub;

  /// No description provided for @profileSupportSection.
  ///
  /// In en, this message translates to:
  /// **'Support & legal'**
  String get profileSupportSection;

  /// No description provided for @profileHelpSupport.
  ///
  /// In en, this message translates to:
  /// **'Help & Technical Support'**
  String get profileHelpSupport;

  /// No description provided for @profileHelpSupportSub.
  ///
  /// In en, this message translates to:
  /// **'Construction FAQ , direct contact'**
  String get profileHelpSupportSub;

  /// No description provided for @profileAbout.
  ///
  /// In en, this message translates to:
  /// **'About BinaaMarket'**
  String get profileAbout;

  /// No description provided for @profileAboutSub.
  ///
  /// In en, this message translates to:
  /// **'Version 1.00.0 • Made for Algeria '**
  String get profileAboutSub;

  /// No description provided for @profileSignOut.
  ///
  /// In en, this message translates to:
  /// **'Sign Out'**
  String get profileSignOut;

  /// No description provided for @profileFooter.
  ///
  /// In en, this message translates to:
  /// **'BinaaMarket • Building Algeria with confidence'**
  String get profileFooter;

  /// No description provided for @personalInfoTitle.
  ///
  /// In en, this message translates to:
  /// **'Personal Information'**
  String get personalInfoTitle;

  /// No description provided for @personalInfoUpdated.
  ///
  /// In en, this message translates to:
  /// **'Personal information updated successfully.'**
  String get personalInfoUpdated;

  /// No description provided for @personalInfoUpdateFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to update personal information.'**
  String get personalInfoUpdateFailed;

  /// No description provided for @personalInfoFullNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Full Name'**
  String get personalInfoFullNameLabel;

  /// No description provided for @personalInfoFullNameError.
  ///
  /// In en, this message translates to:
  /// **'Please Enter your full name '**
  String get personalInfoFullNameError;

  /// No description provided for @personalInfoPhoneLabel.
  ///
  /// In en, this message translates to:
  /// **'Phone Number (+213)'**
  String get personalInfoPhoneLabel;

  /// No description provided for @personalInfoEmailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email Address'**
  String get personalInfoEmailLabel;

  /// No description provided for @personalInfoAddressLabel.
  ///
  /// In en, this message translates to:
  /// **'Default Site / Address'**
  String get personalInfoAddressLabel;

  /// No description provided for @personalInfoSaveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save Changes'**
  String get personalInfoSaveChanges;

  /// No description provided for @personalInfoPrivacyNotice.
  ///
  /// In en, this message translates to:
  /// **'Your details are strictly protected. They are only shared with material depots and contractors you explicitly approve on a quote.'**
  String get personalInfoPrivacyNotice;

  /// No description provided for @wilayaPickerTitle.
  ///
  /// In en, this message translates to:
  /// **'Select Default Wilaya'**
  String get wilayaPickerTitle;

  /// No description provided for @wilayaPickerSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Tap on the map or choose from the list'**
  String get wilayaPickerSubtitle;

  /// No description provided for @wilayaPickerSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search by name or code (e.g. 43, Mila)...'**
  String get wilayaPickerSearchHint;

  /// No description provided for @wilayaPickerConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm ({code} - {name})'**
  String wilayaPickerConfirm(String code, String name);

  /// No description provided for @notifFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get notifFilterAll;

  /// No description provided for @notifFilterQuotesOrders.
  ///
  /// In en, this message translates to:
  /// **'Quotes & Orders'**
  String get notifFilterQuotesOrders;

  /// No description provided for @notifFilterExperts.
  ///
  /// In en, this message translates to:
  /// **'DPA/CTC Experts'**
  String get notifFilterExperts;

  /// No description provided for @notifFilterSite.
  ///
  /// In en, this message translates to:
  /// **'Site'**
  String get notifFilterSite;

  /// No description provided for @notifActionView.
  ///
  /// In en, this message translates to:
  /// **'View'**
  String get notifActionView;

  /// No description provided for @notifActionSlipDetails.
  ///
  /// In en, this message translates to:
  /// **'Slip Details'**
  String get notifActionSlipDetails;

  /// No description provided for @notifActionDetails.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get notifActionDetails;

  /// No description provided for @notifTitle.
  ///
  /// In en, this message translates to:
  /// **'Activities & Alerts'**
  String get notifTitle;

  /// No description provided for @notifUnreadCount.
  ///
  /// In en, this message translates to:
  /// **'{count} unread'**
  String notifUnreadCount(int count);

  /// No description provided for @notifUpToDate.
  ///
  /// In en, this message translates to:
  /// **'Up to date'**
  String get notifUpToDate;

  /// No description provided for @notifMarkAll.
  ///
  /// In en, this message translates to:
  /// **'Mark all'**
  String get notifMarkAll;

  /// No description provided for @notifAllRead.
  ///
  /// In en, this message translates to:
  /// **'All read'**
  String get notifAllRead;

  /// No description provided for @notifSectionToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get notifSectionToday;

  /// No description provided for @notifSectionYesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get notifSectionYesterday;

  /// No description provided for @notifSectionThisWeek.
  ///
  /// In en, this message translates to:
  /// **'This Week'**
  String get notifSectionThisWeek;

  /// No description provided for @notifSyncNotePrefix.
  ///
  /// In en, this message translates to:
  /// **'All your alerts and contract milestones are automatically synced with your site log '**
  String get notifSyncNotePrefix;

  /// No description provided for @premiumSubmitFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to submit request. Please try again.'**
  String get premiumSubmitFailed;

  /// No description provided for @premiumTabCatalog.
  ///
  /// In en, this message translates to:
  /// **'Experts Catalog'**
  String get premiumTabCatalog;

  /// No description provided for @premiumTabRequest.
  ///
  /// In en, this message translates to:
  /// **'Request Form'**
  String get premiumTabRequest;

  /// No description provided for @premiumDpaCertifiedCaps.
  ///
  /// In en, this message translates to:
  /// **'DPA CERTIFIED'**
  String get premiumDpaCertifiedCaps;

  /// No description provided for @premiumBadge.
  ///
  /// In en, this message translates to:
  /// **'BinaMarket Premium'**
  String get premiumBadge;

  /// No description provided for @premiumHeroTitle.
  ///
  /// In en, this message translates to:
  /// **'Work with Certified Experts'**
  String get premiumHeroTitle;

  /// No description provided for @premiumHeroSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Certified support to secure your blueprints, technical compliance, and construction budget.'**
  String get premiumHeroSubtitle;

  /// No description provided for @premiumMetricArchitects.
  ///
  /// In en, this message translates to:
  /// **'Architects Board'**
  String get premiumMetricArchitects;

  /// No description provided for @premiumMetricResponse.
  ///
  /// In en, this message translates to:
  /// **'Response Time'**
  String get premiumMetricResponse;

  /// No description provided for @premiumMetricQuote.
  ///
  /// In en, this message translates to:
  /// **'Initial Quote'**
  String get premiumMetricQuote;

  /// No description provided for @premiumKeyServices.
  ///
  /// In en, this message translates to:
  /// **'Our Key Services'**
  String get premiumKeyServices;

  /// No description provided for @premiumModulesCount.
  ///
  /// In en, this message translates to:
  /// **'{count} modules'**
  String premiumModulesCount(int count);

  /// No description provided for @premiumRecommendedPros.
  ///
  /// In en, this message translates to:
  /// **'Recommended Professionals'**
  String get premiumRecommendedPros;

  /// No description provided for @premiumRecommendedWilayas.
  ///
  /// In en, this message translates to:
  /// **'Boumerdès (35) & Algiers (16)'**
  String get premiumRecommendedWilayas;

  /// No description provided for @premiumRequestBtn.
  ///
  /// In en, this message translates to:
  /// **'Request'**
  String get premiumRequestBtn;

  /// No description provided for @premiumCustomService.
  ///
  /// In en, this message translates to:
  /// **'CUSTOM SERVICE'**
  String get premiumCustomService;

  /// No description provided for @premiumRequestExpert.
  ///
  /// In en, this message translates to:
  /// **'Request an Expert'**
  String get premiumRequestExpert;

  /// No description provided for @premiumCloseTooltip.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get premiumCloseTooltip;

  /// No description provided for @premiumSelectedService.
  ///
  /// In en, this message translates to:
  /// **'Selected service'**
  String get premiumSelectedService;

  /// No description provided for @premiumDpaCertified.
  ///
  /// In en, this message translates to:
  /// **'DPA Certified'**
  String get premiumDpaCertified;

  /// No description provided for @premiumTargetProject.
  ///
  /// In en, this message translates to:
  /// **'Target project'**
  String get premiumTargetProject;

  /// No description provided for @premiumOtherSite.
  ///
  /// In en, this message translates to:
  /// **'Other unlisted site'**
  String get premiumOtherSite;

  /// No description provided for @premiumNeedsDetails.
  ///
  /// In en, this message translates to:
  /// **'Details about your needs'**
  String get premiumNeedsDetails;

  /// No description provided for @premiumEditableExample.
  ///
  /// In en, this message translates to:
  /// **'Editable example'**
  String get premiumEditableExample;

  /// No description provided for @premiumNeedsHint.
  ///
  /// In en, this message translates to:
  /// **'Briefly describe your needs'**
  String get premiumNeedsHint;

  /// No description provided for @premiumCallbackMethod.
  ///
  /// In en, this message translates to:
  /// **'Preferred callback method'**
  String get premiumCallbackMethod;

  /// No description provided for @premiumWhatsapp.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp'**
  String get premiumWhatsapp;

  /// No description provided for @premiumPricingNote.
  ///
  /// In en, this message translates to:
  /// **'Pricing is provided directly with no obligation by the certified professional before any work begins.'**
  String get premiumPricingNote;

  /// No description provided for @premiumSendRequest.
  ///
  /// In en, this message translates to:
  /// **'Send Request'**
  String get premiumSendRequest;

  /// No description provided for @premiumRequestSentTitle.
  ///
  /// In en, this message translates to:
  /// **'Request Sent!'**
  String get premiumRequestSentTitle;

  /// No description provided for @premiumRequestSentDesc.
  ///
  /// In en, this message translates to:
  /// **'A certified professional will contact you within 24 business hours.'**
  String get premiumRequestSentDesc;

  /// No description provided for @premiumCloseAction.
  ///
  /// In en, this message translates to:
  /// **'CLOSE'**
  String get premiumCloseAction;

  /// No description provided for @premiumAvailable.
  ///
  /// In en, this message translates to:
  /// **'Available'**
  String get premiumAvailable;

  /// No description provided for @premiumAllAlgeria.
  ///
  /// In en, this message translates to:
  /// **'All Algeria'**
  String get premiumAllAlgeria;

  /// No description provided for @premiumServiceArchPlans.
  ///
  /// In en, this message translates to:
  /// **'Architectural Plans'**
  String get premiumServiceArchPlans;

  /// No description provided for @premiumServiceProConsult.
  ///
  /// In en, this message translates to:
  /// **'Professional Consultation'**
  String get premiumServiceProConsult;

  /// No description provided for @premiumBoardArchitectFallback.
  ///
  /// In en, this message translates to:
  /// **'Board-Certified DPA Architect'**
  String get premiumBoardArchitectFallback;

  /// No description provided for @premiumCivilEngFallback.
  ///
  /// In en, this message translates to:
  /// **'Civil Engineering Specialist'**
  String get premiumCivilEngFallback;

  /// No description provided for @errorGeneric.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get errorGeneric;

  /// No description provided for @errorSelectProject.
  ///
  /// In en, this message translates to:
  /// **'Please create or select a project first.'**
  String get errorSelectProject;

  /// No description provided for @errorInvalidQuantity.
  ///
  /// In en, this message translates to:
  /// **'Quantity must be greater than 0.'**
  String get errorInvalidQuantity;

  /// No description provided for @errorEmptyOrder.
  ///
  /// In en, this message translates to:
  /// **'Cannot place an empty order.'**
  String get errorEmptyOrder;

  /// No description provided for @errorDeliveryUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Direct delivery is not available in this wilaya.'**
  String get errorDeliveryUnavailable;

  /// No description provided for @authContinueWithGoogle.
  ///
  /// In en, this message translates to:
  /// **'Continue with Google'**
  String get authContinueWithGoogle;

  /// No description provided for @authContinueAsGuest.
  ///
  /// In en, this message translates to:
  /// **'Continue as guest'**
  String get authContinueAsGuest;

  /// No description provided for @authSmsTitle.
  ///
  /// In en, this message translates to:
  /// **'Verify phone number'**
  String get authSmsTitle;

  /// No description provided for @authSmsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enter the 6-digit SMS code sent to {phone}.'**
  String authSmsSubtitle(String phone);

  /// No description provided for @authSmsCodeHint.
  ///
  /// In en, this message translates to:
  /// **'6-digit code'**
  String get authSmsCodeHint;

  /// No description provided for @authSmsVerifyBtn.
  ///
  /// In en, this message translates to:
  /// **'Verify & Continue'**
  String get authSmsVerifyBtn;

  /// No description provided for @authSmsResendBtn.
  ///
  /// In en, this message translates to:
  /// **'Resend code'**
  String get authSmsResendBtn;

  /// No description provided for @authErrorInvalidEmail.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid email address.'**
  String get authErrorInvalidEmail;

  /// No description provided for @authErrorWeakPassword.
  ///
  /// In en, this message translates to:
  /// **'Password is too weak. Use at least 6 characters.'**
  String get authErrorWeakPassword;

  /// No description provided for @authErrorEmailAlreadyInUse.
  ///
  /// In en, this message translates to:
  /// **'An account already exists for this email.'**
  String get authErrorEmailAlreadyInUse;

  /// No description provided for @authErrorInvalidCredential.
  ///
  /// In en, this message translates to:
  /// **'Incorrect email or password.'**
  String get authErrorInvalidCredential;

  /// No description provided for @authErrorInvalidPhone.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid Algerian phone number (+213 or 0...).'**
  String get authErrorInvalidPhone;

  /// No description provided for @authErrorInvalidSmsCode.
  ///
  /// In en, this message translates to:
  /// **'Incorrect or expired SMS verification code.'**
  String get authErrorInvalidSmsCode;

  /// No description provided for @authErrorTooManyRequests.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Please wait a moment and try again.'**
  String get authErrorTooManyRequests;

  /// No description provided for @authErrorNetwork.
  ///
  /// In en, this message translates to:
  /// **'Network error. Check your connection and try again.'**
  String get authErrorNetwork;

  /// No description provided for @authErrorCancelled.
  ///
  /// In en, this message translates to:
  /// **'Sign-in was cancelled.'**
  String get authErrorCancelled;

  /// No description provided for @authErrorGoogleNotConfigured.
  ///
  /// In en, this message translates to:
  /// **'Google Sign-In is not configured for this build.'**
  String get authErrorGoogleNotConfigured;

  /// No description provided for @authErrorRequiresRecentLogin.
  ///
  /// In en, this message translates to:
  /// **'For security, please sign out and sign in again before changing your email or phone.'**
  String get authErrorRequiresRecentLogin;

  /// No description provided for @authErrorCredentialAlreadyInUse.
  ///
  /// In en, this message translates to:
  /// **'This phone number or email is already linked to another account.'**
  String get authErrorCredentialAlreadyInUse;

  /// No description provided for @authEmailVerificationSent.
  ///
  /// In en, this message translates to:
  /// **'Verification email sent to {email}. Check your inbox to confirm the change.'**
  String authEmailVerificationSent(String email);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en', 'fr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
    case 'fr':
      return AppLocalizationsFr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
