import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_vi.dart';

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
    Locale('en'),
    Locale('vi'),
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'SmartDroneInspection'**
  String get appName;

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'SDI Customer'**
  String get appTitle;

  /// No description provided for @customerPortalSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Customer Portal'**
  String get customerPortalSubtitle;

  /// No description provided for @navDashboard.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navDashboard;

  /// No description provided for @navAssets.
  ///
  /// In en, this message translates to:
  /// **'Assets'**
  String get navAssets;

  /// No description provided for @navRequests.
  ///
  /// In en, this message translates to:
  /// **'Requests'**
  String get navRequests;

  /// No description provided for @navInspections.
  ///
  /// In en, this message translates to:
  /// **'Inspections'**
  String get navInspections;

  /// No description provided for @navAccount.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get navAccount;

  /// No description provided for @notFound.
  ///
  /// In en, this message translates to:
  /// **'Not found'**
  String get notFound;

  /// No description provided for @pageNotFound.
  ///
  /// In en, this message translates to:
  /// **'Page not found'**
  String get pageNotFound;

  /// No description provided for @nothingHereYet.
  ///
  /// In en, this message translates to:
  /// **'Nothing here yet'**
  String get nothingHereYet;

  /// No description provided for @somethingWentWrong.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get somethingWentWrong;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @confirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirm;

  /// No description provided for @refresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get refresh;

  /// No description provided for @search.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get search;

  /// No description provided for @all.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get all;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading…'**
  String get loading;

  /// No description provided for @submitting.
  ///
  /// In en, this message translates to:
  /// **'Submitting…'**
  String get submitting;

  /// No description provided for @saving.
  ///
  /// In en, this message translates to:
  /// **'Saving…'**
  String get saving;

  /// No description provided for @download.
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get download;

  /// No description provided for @viewDetails.
  ///
  /// In en, this message translates to:
  /// **'View details'**
  String get viewDetails;

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signIn;

  /// No description provided for @signInSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Manage assets, requests, reports, and payments.'**
  String get signInSubtitle;

  /// No description provided for @authRegisterSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Set up your Customer Portal account and verify your email.'**
  String get authRegisterSubtitle;

  /// No description provided for @authResetSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enter your registered email to receive a 6-digit reset code.'**
  String get authResetSubtitle;

  /// No description provided for @stepAccountDetails.
  ///
  /// In en, this message translates to:
  /// **'Account details'**
  String get stepAccountDetails;

  /// No description provided for @stepEmailVerification.
  ///
  /// In en, this message translates to:
  /// **'Verification'**
  String get stepEmailVerification;

  /// No description provided for @stepResetRequest.
  ///
  /// In en, this message translates to:
  /// **'Verify email'**
  String get stepResetRequest;

  /// No description provided for @stepResetVerify.
  ///
  /// In en, this message translates to:
  /// **'Reset password'**
  String get stepResetVerify;

  /// No description provided for @passwordCharsProgress.
  ///
  /// In en, this message translates to:
  /// **'{count}/15+ characters'**
  String passwordCharsProgress(Object count);

  /// No description provided for @signInWithGoogle.
  ///
  /// In en, this message translates to:
  /// **'Continue with Google'**
  String get signInWithGoogle;

  /// No description provided for @or.
  ///
  /// In en, this message translates to:
  /// **'or'**
  String get or;

  /// No description provided for @createAccount.
  ///
  /// In en, this message translates to:
  /// **'Create Customer account'**
  String get createAccount;

  /// No description provided for @alreadyHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'Already have an account? Sign in'**
  String get alreadyHaveAccount;

  /// No description provided for @forgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get forgotPassword;

  /// No description provided for @resetPassword.
  ///
  /// In en, this message translates to:
  /// **'Reset password'**
  String get resetPassword;

  /// No description provided for @sendResetOtp.
  ///
  /// In en, this message translates to:
  /// **'Send reset code'**
  String get sendResetOtp;

  /// No description provided for @otpCodeLabel.
  ///
  /// In en, this message translates to:
  /// **'6-digit verification code'**
  String get otpCodeLabel;

  /// No description provided for @sendOtp.
  ///
  /// In en, this message translates to:
  /// **'Send verification code'**
  String get sendOtp;

  /// No description provided for @verifyOtp.
  ///
  /// In en, this message translates to:
  /// **'Verify & continue'**
  String get verifyOtp;

  /// No description provided for @otpPrompt.
  ///
  /// In en, this message translates to:
  /// **'Enter the verification code sent to {email}.'**
  String otpPrompt(Object email);

  /// No description provided for @otpResendCountdown.
  ///
  /// In en, this message translates to:
  /// **'Resend in {seconds}s'**
  String otpResendCountdown(Object seconds);

  /// No description provided for @resendOtp.
  ///
  /// In en, this message translates to:
  /// **'Resend code'**
  String get resendOtp;

  /// No description provided for @fullName.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get fullName;

  /// No description provided for @phoneNumberOptional.
  ///
  /// In en, this message translates to:
  /// **'Phone number (optional)'**
  String get phoneNumberOptional;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @currentPassword.
  ///
  /// In en, this message translates to:
  /// **'Current password'**
  String get currentPassword;

  /// No description provided for @newPassword.
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get newPassword;

  /// No description provided for @newPasswordRequirement.
  ///
  /// In en, this message translates to:
  /// **'New password (15+ characters)'**
  String get newPasswordRequirement;

  /// No description provided for @confirmNewPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm new password'**
  String get confirmNewPassword;

  /// No description provided for @setNewPassword.
  ///
  /// In en, this message translates to:
  /// **'Set new password'**
  String get setNewPassword;

  /// No description provided for @passwordSetupNotice.
  ///
  /// In en, this message translates to:
  /// **'You must set a new password before continuing.'**
  String get passwordSetupNotice;

  /// No description provided for @passwordsDoNotMatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match.'**
  String get passwordsDoNotMatch;

  /// No description provided for @required.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get required;

  /// No description provided for @invalidEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address.'**
  String get invalidEmail;

  /// No description provided for @minimum15Characters.
  ///
  /// In en, this message translates to:
  /// **'Minimum 15 characters'**
  String get minimum15Characters;

  /// No description provided for @invalidCredentials.
  ///
  /// In en, this message translates to:
  /// **'Invalid email or password.'**
  String get invalidCredentials;

  /// No description provided for @customerOnlyAccessNotice.
  ///
  /// In en, this message translates to:
  /// **'This mobile app is exclusively for Customer accounts. Inspectors and Managers should use the web portal.'**
  String get customerOnlyAccessNotice;

  /// No description provided for @registrationSuccess.
  ///
  /// In en, this message translates to:
  /// **'Account created! You can now sign in.'**
  String get registrationSuccess;

  /// No description provided for @pendingAirspaceReviewNotice.
  ///
  /// In en, this message translates to:
  /// **'Registration submitted and pending airspace review. We will contact you after assessment.'**
  String get pendingAirspaceReviewNotice;

  /// No description provided for @passwordResetSuccess.
  ///
  /// In en, this message translates to:
  /// **'Password updated. Sign in with your new password.'**
  String get passwordResetSuccess;

  /// No description provided for @passwordChangedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Password changed. Please sign in again.'**
  String get passwordChangedSuccess;

  /// No description provided for @serverError.
  ///
  /// In en, this message translates to:
  /// **'Server error. Please try again.'**
  String get serverError;

  /// No description provided for @cannotReachServer.
  ///
  /// In en, this message translates to:
  /// **'Cannot reach the server. Check your connection.'**
  String get cannotReachServer;

  /// No description provided for @notFoundError.
  ///
  /// In en, this message translates to:
  /// **'Record not found.'**
  String get notFoundError;

  /// No description provided for @accessDeniedError.
  ///
  /// In en, this message translates to:
  /// **'You are not allowed to perform this action.'**
  String get accessDeniedError;

  /// No description provided for @dashboardTitle.
  ///
  /// In en, this message translates to:
  /// **'Customer Overview'**
  String get dashboardTitle;

  /// No description provided for @kpiRegisteredAssets.
  ///
  /// In en, this message translates to:
  /// **'Registered assets'**
  String get kpiRegisteredAssets;

  /// No description provided for @kpiInProgress.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get kpiInProgress;

  /// No description provided for @kpiOfficialReports.
  ///
  /// In en, this message translates to:
  /// **'Official reports'**
  String get kpiOfficialReports;

  /// No description provided for @kpiSettledFees.
  ///
  /// In en, this message translates to:
  /// **'Settled fees'**
  String get kpiSettledFees;

  /// No description provided for @quickActionNewRequest.
  ///
  /// In en, this message translates to:
  /// **'New request'**
  String get quickActionNewRequest;

  /// No description provided for @quickActionRegisterAsset.
  ///
  /// In en, this message translates to:
  /// **'Add asset'**
  String get quickActionRegisterAsset;

  /// No description provided for @recentInspectionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Recent inspections & fees'**
  String get recentInspectionsTitle;

  /// No description provided for @assetOverviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Asset overview'**
  String get assetOverviewTitle;

  /// No description provided for @viewAll.
  ///
  /// In en, this message translates to:
  /// **'View all'**
  String get viewAll;

  /// No description provided for @noInspectionsYet.
  ///
  /// In en, this message translates to:
  /// **'No inspections yet.'**
  String get noInspectionsYet;

  /// No description provided for @noAssetsYet.
  ///
  /// In en, this message translates to:
  /// **'No registered assets yet.'**
  String get noAssetsYet;

  /// No description provided for @assetsTitle.
  ///
  /// In en, this message translates to:
  /// **'Assets'**
  String get assetsTitle;

  /// No description provided for @searchAssetsHint.
  ///
  /// In en, this message translates to:
  /// **'Search by asset name, code, or location…'**
  String get searchAssetsHint;

  /// No description provided for @registerAsset.
  ///
  /// In en, this message translates to:
  /// **'Register asset'**
  String get registerAsset;

  /// No description provided for @editAsset.
  ///
  /// In en, this message translates to:
  /// **'Edit asset'**
  String get editAsset;

  /// No description provided for @retireAsset.
  ///
  /// In en, this message translates to:
  /// **'Retire asset'**
  String get retireAsset;

  /// No description provided for @retireAssetConfirm.
  ///
  /// In en, this message translates to:
  /// **'Retire \"{name}\"? Retired assets remain in history and cannot accept new requests.'**
  String retireAssetConfirm(Object name);

  /// No description provided for @assetRetiredSuccess.
  ///
  /// In en, this message translates to:
  /// **'Asset retired.'**
  String get assetRetiredSuccess;

  /// No description provided for @assetSavedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Asset saved.'**
  String get assetSavedSuccess;

  /// No description provided for @assetName.
  ///
  /// In en, this message translates to:
  /// **'Asset name'**
  String get assetName;

  /// No description provided for @assetCode.
  ///
  /// In en, this message translates to:
  /// **'Asset code'**
  String get assetCode;

  /// No description provided for @assetCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get assetCategory;

  /// No description provided for @assetLocation.
  ///
  /// In en, this message translates to:
  /// **'Location address / description'**
  String get assetLocation;

  /// No description provided for @assetDescription.
  ///
  /// In en, this message translates to:
  /// **'Technical description (optional)'**
  String get assetDescription;

  /// No description provided for @latitudeOptional.
  ///
  /// In en, this message translates to:
  /// **'Latitude (optional)'**
  String get latitudeOptional;

  /// No description provided for @longitudeOptional.
  ///
  /// In en, this message translates to:
  /// **'Longitude (optional)'**
  String get longitudeOptional;

  /// No description provided for @structureHeightMeters.
  ///
  /// In en, this message translates to:
  /// **'Structure height (m, optional)'**
  String get structureHeightMeters;

  /// No description provided for @footprintAreaSqm.
  ///
  /// In en, this message translates to:
  /// **'Footprint area (m², optional)'**
  String get footprintAreaSqm;

  /// No description provided for @inspectionItemsLabel.
  ///
  /// In en, this message translates to:
  /// **'Inspection checkpoints (comma-separated)'**
  String get inspectionItemsLabel;

  /// No description provided for @assetDocuments.
  ///
  /// In en, this message translates to:
  /// **'Asset documents'**
  String get assetDocuments;

  /// No description provided for @uploadDocument.
  ///
  /// In en, this message translates to:
  /// **'Upload document'**
  String get uploadDocument;

  /// No description provided for @documentUploaded.
  ///
  /// In en, this message translates to:
  /// **'Document uploaded.'**
  String get documentUploaded;

  /// No description provided for @noDocumentsYet.
  ///
  /// In en, this message translates to:
  /// **'No documents attached yet.'**
  String get noDocumentsYet;

  /// No description provided for @documentSavedTo.
  ///
  /// In en, this message translates to:
  /// **'Saved: {name}'**
  String documentSavedTo(Object name);

  /// No description provided for @assetStatusActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get assetStatusActive;

  /// No description provided for @assetStatusPendingReview.
  ///
  /// In en, this message translates to:
  /// **'Pending review'**
  String get assetStatusPendingReview;

  /// No description provided for @assetStatusInactive.
  ///
  /// In en, this message translates to:
  /// **'Inactive'**
  String get assetStatusInactive;

  /// No description provided for @assetStatusRejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get assetStatusRejected;

  /// No description provided for @assetStatusRetired.
  ///
  /// In en, this message translates to:
  /// **'Retired'**
  String get assetStatusRetired;

  /// No description provided for @requestsTitle.
  ///
  /// In en, this message translates to:
  /// **'Service Requests'**
  String get requestsTitle;

  /// No description provided for @searchRequestsHint.
  ///
  /// In en, this message translates to:
  /// **'Search by description or asset…'**
  String get searchRequestsHint;

  /// No description provided for @newServiceRequest.
  ///
  /// In en, this message translates to:
  /// **'New service request'**
  String get newServiceRequest;

  /// No description provided for @requestDetailsTitle.
  ///
  /// In en, this message translates to:
  /// **'Service Request'**
  String get requestDetailsTitle;

  /// No description provided for @selectAsset.
  ///
  /// In en, this message translates to:
  /// **'Select active asset'**
  String get selectAsset;

  /// No description provided for @noActiveAssetsForRequest.
  ///
  /// In en, this message translates to:
  /// **'Register an Active asset before creating a service request.'**
  String get noActiveAssetsForRequest;

  /// No description provided for @requestTypeLabel.
  ///
  /// In en, this message translates to:
  /// **'Service schedule'**
  String get requestTypeLabel;

  /// No description provided for @requestTypeOneTime.
  ///
  /// In en, this message translates to:
  /// **'One-time'**
  String get requestTypeOneTime;

  /// No description provided for @requestTypeRecurring.
  ///
  /// In en, this message translates to:
  /// **'Recurring'**
  String get requestTypeRecurring;

  /// No description provided for @preferredStartDate.
  ///
  /// In en, this message translates to:
  /// **'Preferred inspection date'**
  String get preferredStartDate;

  /// No description provided for @leadTime20DaysNotice.
  ///
  /// In en, this message translates to:
  /// **'Schedule at least {days} days ahead (earliest: {date}).'**
  String leadTime20DaysNotice(Object days, Object date);

  /// No description provided for @leadTime20DaysError.
  ///
  /// In en, this message translates to:
  /// **'Date must be at least 20 days from today.'**
  String get leadTime20DaysError;

  /// No description provided for @leadTimeDaysError.
  ///
  /// In en, this message translates to:
  /// **'Date must be at least {days} days from today.'**
  String leadTimeDaysError(Object days);

  /// No description provided for @timeWindowLabel.
  ///
  /// In en, this message translates to:
  /// **'Inspection hours'**
  String get timeWindowLabel;

  /// No description provided for @recurrenceMonthsLabel.
  ///
  /// In en, this message translates to:
  /// **'Repeat every (months)'**
  String get recurrenceMonthsLabel;

  /// No description provided for @occurrenceCountLabel.
  ///
  /// In en, this message translates to:
  /// **'Number of cycles'**
  String get occurrenceCountLabel;

  /// No description provided for @scopeDescriptionLabel.
  ///
  /// In en, this message translates to:
  /// **'Scope & inspection objectives'**
  String get scopeDescriptionLabel;

  /// No description provided for @requestCreatedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Service request submitted.'**
  String get requestCreatedSuccess;

  /// No description provided for @quoteSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Quotation'**
  String get quoteSectionTitle;

  /// No description provided for @noQuoteYet.
  ///
  /// In en, this message translates to:
  /// **'Manager is reviewing your request and will issue a quotation shortly.'**
  String get noQuoteYet;

  /// No description provided for @quoteScopeLabel.
  ///
  /// In en, this message translates to:
  /// **'Scope summary'**
  String get quoteScopeLabel;

  /// No description provided for @firstWindowLabel.
  ///
  /// In en, this message translates to:
  /// **'Proposed window'**
  String get firstWindowLabel;

  /// No description provided for @quoteAmountLabel.
  ///
  /// In en, this message translates to:
  /// **'Fee per inspection'**
  String get quoteAmountLabel;

  /// No description provided for @acceptQuote.
  ///
  /// In en, this message translates to:
  /// **'Accept quotation'**
  String get acceptQuote;

  /// No description provided for @acceptQuoteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Accept this quotation ({amount})? An inspection contract and occurrence schedule will be prepared.'**
  String acceptQuoteConfirm(Object amount);

  /// No description provided for @quoteAcceptedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Quotation accepted.'**
  String get quoteAcceptedSuccess;

  /// No description provided for @orderChatTitle.
  ///
  /// In en, this message translates to:
  /// **'Order Chat'**
  String get orderChatTitle;

  /// No description provided for @unreadMessagesBadge.
  ///
  /// In en, this message translates to:
  /// **'{count} unread'**
  String unreadMessagesBadge(Object count);

  /// No description provided for @typeMessageHint.
  ///
  /// In en, this message translates to:
  /// **'Write a message to Manager…'**
  String get typeMessageHint;

  /// No description provided for @noMessagesYet.
  ///
  /// In en, this message translates to:
  /// **'No messages yet. Ask questions about scope or pricing here.'**
  String get noMessagesYet;

  /// No description provided for @signedContractTitle.
  ///
  /// In en, this message translates to:
  /// **'Signed paper contract'**
  String get signedContractTitle;

  /// No description provided for @contractNotUploadedYet.
  ///
  /// In en, this message translates to:
  /// **'Pending signed paper contract scan from Manager.'**
  String get contractNotUploadedYet;

  /// No description provided for @downloadContract.
  ///
  /// In en, this message translates to:
  /// **'Download / Save contract'**
  String get downloadContract;

  /// No description provided for @contractLegalBasisButton.
  ///
  /// In en, this message translates to:
  /// **'Legal & e-signature basis'**
  String get contractLegalBasisButton;

  /// No description provided for @contractLegalBasisText.
  ///
  /// In en, this message translates to:
  /// **'Offline wet-signed contracts uploaded as verified scans comply with Vietnamese Electronic Transactions & Civil Code record-keeping requirements for commercial service execution.'**
  String get contractLegalBasisText;

  /// No description provided for @occurrencesTitle.
  ///
  /// In en, this message translates to:
  /// **'Scheduled occurrences'**
  String get occurrencesTitle;

  /// No description provided for @occurrenceNumber.
  ///
  /// In en, this message translates to:
  /// **'Occurrence #{index}'**
  String occurrenceNumber(Object index);

  /// No description provided for @openInspection.
  ///
  /// In en, this message translates to:
  /// **'Open inspection'**
  String get openInspection;

  /// No description provided for @pendingAssignment.
  ///
  /// In en, this message translates to:
  /// **'Pending dispatch'**
  String get pendingAssignment;

  /// No description provided for @requestStatusOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get requestStatusOpen;

  /// No description provided for @requestStatusQuoted.
  ///
  /// In en, this message translates to:
  /// **'Quoted'**
  String get requestStatusQuoted;

  /// No description provided for @requestStatusAccepted.
  ///
  /// In en, this message translates to:
  /// **'Accepted'**
  String get requestStatusAccepted;

  /// No description provided for @requestStatusContractSigned.
  ///
  /// In en, this message translates to:
  /// **'Contract signed'**
  String get requestStatusContractSigned;

  /// No description provided for @requestStatusAssigned.
  ///
  /// In en, this message translates to:
  /// **'Assigned'**
  String get requestStatusAssigned;

  /// No description provided for @requestStatusCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get requestStatusCancelled;

  /// No description provided for @inspectionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Inspections & Reports'**
  String get inspectionsTitle;

  /// No description provided for @filterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get filterAll;

  /// No description provided for @filterInProgress.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get filterInProgress;

  /// No description provided for @filterReportReady.
  ///
  /// In en, this message translates to:
  /// **'Report ready'**
  String get filterReportReady;

  /// No description provided for @filterActionNeeded.
  ///
  /// In en, this message translates to:
  /// **'Action needed'**
  String get filterActionNeeded;

  /// No description provided for @inspectionDetailTitle.
  ///
  /// In en, this message translates to:
  /// **'Inspection Detail'**
  String get inspectionDetailTitle;

  /// No description provided for @tabTracking.
  ///
  /// In en, this message translates to:
  /// **'Tracking'**
  String get tabTracking;

  /// No description provided for @tabOfficialReport.
  ///
  /// In en, this message translates to:
  /// **'Report'**
  String get tabOfficialReport;

  /// No description provided for @tabSettlement.
  ///
  /// In en, this message translates to:
  /// **'Settlement'**
  String get tabSettlement;

  /// No description provided for @progressMilestonesTitle.
  ///
  /// In en, this message translates to:
  /// **'Inspection lifecycle'**
  String get progressMilestonesTitle;

  /// No description provided for @milestoneMissionSetup.
  ///
  /// In en, this message translates to:
  /// **'Mission setup & dispatch'**
  String get milestoneMissionSetup;

  /// No description provided for @milestoneDroneFlight.
  ///
  /// In en, this message translates to:
  /// **'Drone aerial inspection'**
  String get milestoneDroneFlight;

  /// No description provided for @milestoneEvidenceAi.
  ///
  /// In en, this message translates to:
  /// **'Evidence intake & AI detection'**
  String get milestoneEvidenceAi;

  /// No description provided for @milestoneManagerReview.
  ///
  /// In en, this message translates to:
  /// **'Manager review'**
  String get milestoneManagerReview;

  /// No description provided for @milestonePublished.
  ///
  /// In en, this message translates to:
  /// **'Official report published'**
  String get milestonePublished;

  /// No description provided for @assignedDroneLabel.
  ///
  /// In en, this message translates to:
  /// **'Assigned drone'**
  String get assignedDroneLabel;

  /// No description provided for @inspectorLabel.
  ///
  /// In en, this message translates to:
  /// **'Inspector'**
  String get inspectorLabel;

  /// No description provided for @managerLabel.
  ///
  /// In en, this message translates to:
  /// **'Manager'**
  String get managerLabel;

  /// No description provided for @flightPermitLabel.
  ///
  /// In en, this message translates to:
  /// **'Flight permit'**
  String get flightPermitLabel;

  /// No description provided for @fieldSessionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Field sessions'**
  String get fieldSessionsTitle;

  /// No description provided for @noFieldSessionsYet.
  ///
  /// In en, this message translates to:
  /// **'No field sessions recorded yet.'**
  String get noFieldSessionsYet;

  /// No description provided for @evidenceGalleryTitle.
  ///
  /// In en, this message translates to:
  /// **'Captured evidence ({count})'**
  String evidenceGalleryTitle(Object count);

  /// No description provided for @noEvidenceYet.
  ///
  /// In en, this message translates to:
  /// **'No field evidence captured yet.'**
  String get noEvidenceYet;

  /// No description provided for @confirmedFindingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Defect findings ({count})'**
  String confirmedFindingsTitle(Object count);

  /// No description provided for @noFindingsYet.
  ///
  /// In en, this message translates to:
  /// **'No defect findings recorded.'**
  String get noFindingsYet;

  /// No description provided for @noteLabel.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get noteLabel;

  /// No description provided for @noReportVersionsYet.
  ///
  /// In en, this message translates to:
  /// **'The official report will appear here once published.'**
  String get noReportVersionsYet;

  /// No description provided for @reportVersionLabel.
  ///
  /// In en, this message translates to:
  /// **'Version v{version}'**
  String reportVersionLabel(Object version);

  /// No description provided for @aiExecutiveSummaryTitle.
  ///
  /// In en, this message translates to:
  /// **'AI Executive Summary'**
  String get aiExecutiveSummaryTitle;

  /// No description provided for @keyHighlightsLabel.
  ///
  /// In en, this message translates to:
  /// **'Key highlights'**
  String get keyHighlightsLabel;

  /// No description provided for @recommendedActionsLabel.
  ///
  /// In en, this message translates to:
  /// **'Recommended actions'**
  String get recommendedActionsLabel;

  /// No description provided for @overallRiskLabel.
  ///
  /// In en, this message translates to:
  /// **'Overall risk: {risk}'**
  String overallRiskLabel(Object risk);

  /// No description provided for @downloadOfficialPdf.
  ///
  /// In en, this message translates to:
  /// **'Download official PDF'**
  String get downloadOfficialPdf;

  /// No description provided for @reportUnpublishedNotice.
  ///
  /// In en, this message translates to:
  /// **'Report PDF download becomes available once Manager publishes this version.'**
  String get reportUnpublishedNotice;

  /// No description provided for @settlementStepAccept.
  ///
  /// In en, this message translates to:
  /// **'1. Accept official report'**
  String get settlementStepAccept;

  /// No description provided for @settlementStepPay.
  ///
  /// In en, this message translates to:
  /// **'2. Settle service fee'**
  String get settlementStepPay;

  /// No description provided for @settlementStepFulfilled.
  ///
  /// In en, this message translates to:
  /// **'3. Service fulfilled'**
  String get settlementStepFulfilled;

  /// No description provided for @serviceInvoiceTitle.
  ///
  /// In en, this message translates to:
  /// **'Service invoice'**
  String get serviceInvoiceTitle;

  /// No description provided for @amountToPay.
  ///
  /// In en, this message translates to:
  /// **'Amount due'**
  String get amountToPay;

  /// No description provided for @totalPaid.
  ///
  /// In en, this message translates to:
  /// **'Total paid'**
  String get totalPaid;

  /// No description provided for @settlementPaidAfterDeposit.
  ///
  /// In en, this message translates to:
  /// **'Balance paid after deposit'**
  String get settlementPaidAfterDeposit;

  /// No description provided for @acceptReport.
  ///
  /// In en, this message translates to:
  /// **'Accept report'**
  String get acceptReport;

  /// No description provided for @acceptReportConfirm.
  ///
  /// In en, this message translates to:
  /// **'Accepting official report v{version} locks deliverable acceptance and starts payment settlement.'**
  String acceptReportConfirm(Object version);

  /// No description provided for @reportAcceptedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Report accepted. Complete payment below.'**
  String get reportAcceptedSuccess;

  /// No description provided for @requestClarification.
  ///
  /// In en, this message translates to:
  /// **'Request clarification'**
  String get requestClarification;

  /// No description provided for @clarificationTitle.
  ///
  /// In en, this message translates to:
  /// **'Request clarification'**
  String get clarificationTitle;

  /// No description provided for @clarificationPolicyNote.
  ///
  /// In en, this message translates to:
  /// **'Maximum 2 clarification requests allowed before acceptance (current attempt: {attempt}/2).'**
  String clarificationPolicyNote(Object attempt);

  /// No description provided for @clarificationLimitReached.
  ///
  /// In en, this message translates to:
  /// **'Maximum of 2 clarification requests reached. Contact Manager directly for resolution.'**
  String get clarificationLimitReached;

  /// No description provided for @clarificationReasonHint.
  ///
  /// In en, this message translates to:
  /// **'Describe inaccurate defect locations, unclear photos, or severity questions…'**
  String get clarificationReasonHint;

  /// No description provided for @clarificationSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Clarification request submitted.'**
  String get clarificationSubmitted;

  /// No description provided for @payWithSepay.
  ///
  /// In en, this message translates to:
  /// **'Pay via Sepay (VietQR)'**
  String get payWithSepay;

  /// No description provided for @payWithVnpay.
  ///
  /// In en, this message translates to:
  /// **'Pay via VNPay'**
  String get payWithVnpay;

  /// No description provided for @net15Notice.
  ///
  /// In en, this message translates to:
  /// **'Net 15 payment term: Settle within 15 days to complete your service.'**
  String get net15Notice;

  /// No description provided for @paymentPaidBanner.
  ///
  /// In en, this message translates to:
  /// **'Payment confirmed! Inspection deliverables are officially verified and archived.'**
  String get paymentPaidBanner;

  /// No description provided for @sepayOrderReady.
  ///
  /// In en, this message translates to:
  /// **'Sepay Order #{orderCode} ready. Open checkout link or scan VietQR.'**
  String sepayOrderReady(Object orderCode);

  /// No description provided for @openPaymentLink.
  ///
  /// In en, this message translates to:
  /// **'Open checkout link'**
  String get openPaymentLink;

  /// No description provided for @refreshPaymentStatus.
  ///
  /// In en, this message translates to:
  /// **'Refresh status'**
  String get refreshPaymentStatus;

  /// No description provided for @sepayQrTitle.
  ///
  /// In en, this message translates to:
  /// **'Sepay VietQR'**
  String get sepayQrTitle;

  /// No description provided for @bankLabel.
  ///
  /// In en, this message translates to:
  /// **'Bank'**
  String get bankLabel;

  /// No description provided for @accountNumberLabel.
  ///
  /// In en, this message translates to:
  /// **'Account number'**
  String get accountNumberLabel;

  /// No description provided for @accountHolderLabel.
  ///
  /// In en, this message translates to:
  /// **'Account holder'**
  String get accountHolderLabel;

  /// No description provided for @transferContentLabel.
  ///
  /// In en, this message translates to:
  /// **'Transfer content'**
  String get transferContentLabel;

  /// No description provided for @copiedLabel.
  ///
  /// In en, this message translates to:
  /// **'Copied'**
  String get copiedLabel;

  /// No description provided for @copyLabel.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get copyLabel;

  /// No description provided for @qrUnavailableFallback.
  ///
  /// In en, this message translates to:
  /// **'QR unavailable'**
  String get qrUnavailableFallback;

  /// No description provided for @checkPaymentStatus.
  ///
  /// In en, this message translates to:
  /// **'Check status'**
  String get checkPaymentStatus;

  /// No description provided for @checkingPaymentStatus.
  ///
  /// In en, this message translates to:
  /// **'Checking…'**
  String get checkingPaymentStatus;

  /// No description provided for @resetPaymentOrder.
  ///
  /// In en, this message translates to:
  /// **'Reset order'**
  String get resetPaymentOrder;

  /// No description provided for @paymentOrderCleared.
  ///
  /// In en, this message translates to:
  /// **'Payment order cleared.'**
  String get paymentOrderCleared;

  /// No description provided for @inspectionStatusScheduled.
  ///
  /// In en, this message translates to:
  /// **'Scheduled'**
  String get inspectionStatusScheduled;

  /// No description provided for @inspectionStatusInProgress.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get inspectionStatusInProgress;

  /// No description provided for @inspectionStatusFieldCompleted.
  ///
  /// In en, this message translates to:
  /// **'Field completed'**
  String get inspectionStatusFieldCompleted;

  /// No description provided for @inspectionStatusUnderReview.
  ///
  /// In en, this message translates to:
  /// **'Under review'**
  String get inspectionStatusUnderReview;

  /// No description provided for @inspectionStatusCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get inspectionStatusCompleted;

  /// No description provided for @inspectionStatusCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get inspectionStatusCancelled;

  /// No description provided for @reportStatusDraft.
  ///
  /// In en, this message translates to:
  /// **'Draft'**
  String get reportStatusDraft;

  /// No description provided for @reportStatusSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Submitted'**
  String get reportStatusSubmitted;

  /// No description provided for @reportStatusReturned.
  ///
  /// In en, this message translates to:
  /// **'Returned'**
  String get reportStatusReturned;

  /// No description provided for @reportStatusPublished.
  ///
  /// In en, this message translates to:
  /// **'Published'**
  String get reportStatusPublished;

  /// No description provided for @reportStatusSuperseded.
  ///
  /// In en, this message translates to:
  /// **'Superseded'**
  String get reportStatusSuperseded;

  /// No description provided for @paymentStatusPaid.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get paymentStatusPaid;

  /// No description provided for @paymentStatusDue.
  ///
  /// In en, this message translates to:
  /// **'Payment due'**
  String get paymentStatusDue;

  /// No description provided for @paymentStatusPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get paymentStatusPending;

  /// No description provided for @paymentStatusNotApplicable.
  ///
  /// In en, this message translates to:
  /// **'Pending acceptance'**
  String get paymentStatusNotApplicable;

  /// No description provided for @severityCritical.
  ///
  /// In en, this message translates to:
  /// **'Critical'**
  String get severityCritical;

  /// No description provided for @severityHigh.
  ///
  /// In en, this message translates to:
  /// **'High'**
  String get severityHigh;

  /// No description provided for @severityMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get severityMedium;

  /// No description provided for @severityLow.
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get severityLow;

  /// No description provided for @fieldSessionStatusInProgress.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get fieldSessionStatusInProgress;

  /// No description provided for @fieldSessionStatusPostponed.
  ///
  /// In en, this message translates to:
  /// **'Postponed'**
  String get fieldSessionStatusPostponed;

  /// No description provided for @fieldSessionStatusAborted.
  ///
  /// In en, this message translates to:
  /// **'Aborted'**
  String get fieldSessionStatusAborted;

  /// No description provided for @fieldSessionStatusPlanned.
  ///
  /// In en, this message translates to:
  /// **'Planned'**
  String get fieldSessionStatusPlanned;

  /// No description provided for @fieldSessionStatusCompleted.
  ///
  /// In en, this message translates to:
  /// **'Field completed'**
  String get fieldSessionStatusCompleted;

  /// No description provided for @notificationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notificationsTitle;

  /// No description provided for @noNotificationsYet.
  ///
  /// In en, this message translates to:
  /// **'You are all caught up.'**
  String get noNotificationsYet;

  /// No description provided for @unreadOnly.
  ///
  /// In en, this message translates to:
  /// **'Unread only'**
  String get unreadOnly;

  /// No description provided for @unreadChatSection.
  ///
  /// In en, this message translates to:
  /// **'Unread order chat ({count})'**
  String unreadChatSection(Object count);

  /// No description provided for @accountTitle.
  ///
  /// In en, this message translates to:
  /// **'Account & Settings'**
  String get accountTitle;

  /// No description provided for @preferencesSection.
  ///
  /// In en, this message translates to:
  /// **'Preferences'**
  String get preferencesSection;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @languageVietnamese.
  ///
  /// In en, this message translates to:
  /// **'Tiếng Việt'**
  String get languageVietnamese;

  /// No description provided for @themeModeLabel.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get themeModeLabel;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System default'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @securitySection.
  ///
  /// In en, this message translates to:
  /// **'Security'**
  String get securitySection;

  /// No description provided for @changePassword.
  ///
  /// In en, this message translates to:
  /// **'Change password'**
  String get changePassword;

  /// No description provided for @logoutAllDevices.
  ///
  /// In en, this message translates to:
  /// **'Sign out all devices'**
  String get logoutAllDevices;

  /// No description provided for @logoutAllConfirm.
  ///
  /// In en, this message translates to:
  /// **'Sign out of every active session on web and mobile?'**
  String get logoutAllConfirm;

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOut;

  /// No description provided for @notSignedIn.
  ///
  /// In en, this message translates to:
  /// **'Not signed in.'**
  String get notSignedIn;

  /// No description provided for @userRoleCustomer.
  ///
  /// In en, this message translates to:
  /// **'Customer'**
  String get userRoleCustomer;

  /// No description provided for @userRoleManager.
  ///
  /// In en, this message translates to:
  /// **'Manager'**
  String get userRoleManager;

  /// No description provided for @userRoleAdmin.
  ///
  /// In en, this message translates to:
  /// **'Administrator'**
  String get userRoleAdmin;

  /// No description provided for @userRoleInspector.
  ///
  /// In en, this message translates to:
  /// **'Inspector'**
  String get userRoleInspector;

  /// No description provided for @verdictExpiredChip.
  ///
  /// In en, this message translates to:
  /// **'{count} verdicts expired'**
  String verdictExpiredChip(Object count);

  /// No description provided for @verdictExpiringSoonChip.
  ///
  /// In en, this message translates to:
  /// **'{count} verdicts expire in 14d'**
  String verdictExpiringSoonChip(Object count);

  /// No description provided for @paymentDueOn.
  ///
  /// In en, this message translates to:
  /// **'Due {date}'**
  String paymentDueOn(Object date);

  /// No description provided for @paymentOverdue.
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get paymentOverdue;

  /// No description provided for @paymentNoticePdf.
  ///
  /// In en, this message translates to:
  /// **'Notice PDF'**
  String get paymentNoticePdf;

  /// No description provided for @paymentReceiptPdf.
  ///
  /// In en, this message translates to:
  /// **'Receipt PDF'**
  String get paymentReceiptPdf;

  /// No description provided for @inspectionChatTitle.
  ///
  /// In en, this message translates to:
  /// **'Inspection chat'**
  String get inspectionChatTitle;

  /// No description provided for @typeInspectionMessageHint.
  ///
  /// In en, this message translates to:
  /// **'Message the inspector…'**
  String get typeInspectionMessageHint;

  /// No description provided for @attachFile.
  ///
  /// In en, this message translates to:
  /// **'Attach'**
  String get attachFile;

  /// No description provided for @knowledgeMatchesTitle.
  ///
  /// In en, this message translates to:
  /// **'Matched cases & standards'**
  String get knowledgeMatchesTitle;

  /// No description provided for @knowledgeMatchPercent.
  ///
  /// In en, this message translates to:
  /// **'{percent}% match'**
  String knowledgeMatchPercent(Object percent);

  /// No description provided for @knowledgeCasesCount.
  ///
  /// In en, this message translates to:
  /// **'{count} cases'**
  String knowledgeCasesCount(Object count);

  /// No description provided for @knowledgeStandardsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} standards'**
  String knowledgeStandardsCount(Object count);

  /// No description provided for @showDetails.
  ///
  /// In en, this message translates to:
  /// **'Show details'**
  String get showDetails;

  /// No description provided for @rateInspectorAction.
  ///
  /// In en, this message translates to:
  /// **'Rate Inspector'**
  String get rateInspectorAction;

  /// No description provided for @editRatingAction.
  ///
  /// In en, this message translates to:
  /// **'Edit rating'**
  String get editRatingAction;

  /// No description provided for @rateInspectorSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Rate inspection performance'**
  String get rateInspectorSubtitle;

  /// No description provided for @yourRatingLabel.
  ///
  /// In en, this message translates to:
  /// **'Your rating'**
  String get yourRatingLabel;

  /// No description provided for @ratingOverallLabel.
  ///
  /// In en, this message translates to:
  /// **'Overall'**
  String get ratingOverallLabel;

  /// No description provided for @ratingCriteriaEvidence.
  ///
  /// In en, this message translates to:
  /// **'Evidence & report'**
  String get ratingCriteriaEvidence;

  /// No description provided for @ratingCriteriaCommunication.
  ///
  /// In en, this message translates to:
  /// **'Communication'**
  String get ratingCriteriaCommunication;

  /// No description provided for @ratingCriteriaProfessionalism.
  ///
  /// In en, this message translates to:
  /// **'Professionalism'**
  String get ratingCriteriaProfessionalism;

  /// No description provided for @ratingCommentHint.
  ///
  /// In en, this message translates to:
  /// **'Comment (optional)'**
  String get ratingCommentHint;

  /// No description provided for @submitRatingAction.
  ///
  /// In en, this message translates to:
  /// **'Submit rating'**
  String get submitRatingAction;

  /// No description provided for @savingLabel.
  ///
  /// In en, this message translates to:
  /// **'Saving…'**
  String get savingLabel;

  /// No description provided for @ratingSavedMessage.
  ///
  /// In en, this message translates to:
  /// **'Rating saved.'**
  String get ratingSavedMessage;

  /// No description provided for @depositSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Contract deposit ({rate}%)'**
  String depositSectionTitle(Object rate);

  /// No description provided for @depositRequiredStatus.
  ///
  /// In en, this message translates to:
  /// **'Deposit required'**
  String get depositRequiredStatus;

  /// No description provided for @depositPaidStatus.
  ///
  /// In en, this message translates to:
  /// **'Deposit paid'**
  String get depositPaidStatus;

  /// No description provided for @depositNonRefundableNotice.
  ///
  /// In en, this message translates to:
  /// **'Online upfront deposit required after contract signing via Sepay VietQR or VNPay to unlock crew dispatch.'**
  String get depositNonRefundableNotice;

  /// No description provided for @depositPolicyQuoteLine.
  ///
  /// In en, this message translates to:
  /// **'Contract deposit ({rate}% · {amount}): the allocated deposit is included in an approved full refund.'**
  String depositPolicyQuoteLine(Object rate, Object amount);

  /// No description provided for @depositPaidBanner.
  ///
  /// In en, this message translates to:
  /// **'Online contract deposit confirmed! Crew dispatch is now unlocked.'**
  String get depositPaidBanner;

  /// No description provided for @downloadDepositReceipt.
  ///
  /// In en, this message translates to:
  /// **'Download deposit receipt'**
  String get downloadDepositReceipt;

  /// No description provided for @depositReceiptNumberLabel.
  ///
  /// In en, this message translates to:
  /// **'Payment reference'**
  String get depositReceiptNumberLabel;

  /// No description provided for @depositMethodLabel.
  ///
  /// In en, this message translates to:
  /// **'Method'**
  String get depositMethodLabel;

  /// No description provided for @cancelPendingDepositOrder.
  ///
  /// In en, this message translates to:
  /// **'Cancel pending order'**
  String get cancelPendingDepositOrder;

  /// No description provided for @viewReceiptAction.
  ///
  /// In en, this message translates to:
  /// **'View receipt'**
  String get viewReceiptAction;

  /// No description provided for @scheduleAwaitingCrewGuidance.
  ///
  /// In en, this message translates to:
  /// **'Deposit verified. No action is required right now — the Manager is assigning a qualified Inspector and drone to your schedule.'**
  String get scheduleAwaitingCrewGuidance;

  /// No description provided for @scheduleCrewAssignedGuidance.
  ///
  /// In en, this message translates to:
  /// **'Crew assigned. Open any assigned occurrence below to track flight progress and review deliverables.'**
  String get scheduleCrewAssignedGuidance;

  /// No description provided for @contractTotalLabel.
  ///
  /// In en, this message translates to:
  /// **'Contract total'**
  String get contractTotalLabel;

  /// No description provided for @depositPaidRateLabel.
  ///
  /// In en, this message translates to:
  /// **'Deposit paid ({rate}%)'**
  String depositPaidRateLabel(Object rate);

  /// No description provided for @requestReinspectionAction.
  ///
  /// In en, this message translates to:
  /// **'Request Re-inspection'**
  String get requestReinspectionAction;

  /// No description provided for @resetUnpaidOrderAction.
  ///
  /// In en, this message translates to:
  /// **'Reset unpaid payment order'**
  String get resetUnpaidOrderAction;

  /// No description provided for @resetUnpaidOrderSuccess.
  ///
  /// In en, this message translates to:
  /// **'Previous unpaid payment order cleared. You can choose a payment method again.'**
  String get resetUnpaidOrderSuccess;

  /// No description provided for @paymentVerificationFailedNotice.
  ///
  /// In en, this message translates to:
  /// **'Payment verification failed. Your invoice remains unpaid — please retry below.'**
  String get paymentVerificationFailedNotice;

  /// No description provided for @paymentSessionCancelledNotice.
  ///
  /// In en, this message translates to:
  /// **'The previous online payment session was cancelled or did not complete. Please select a payment method below to retry.'**
  String get paymentSessionCancelledNotice;

  /// No description provided for @paymentConfirmingNotice.
  ///
  /// In en, this message translates to:
  /// **'Confirming payment with gateway… Pull to refresh if status has not updated yet.'**
  String get paymentConfirmingNotice;

  /// No description provided for @enterClarificationReasonError.
  ///
  /// In en, this message translates to:
  /// **'Enter a reason before submitting.'**
  String get enterClarificationReasonError;

  /// No description provided for @reportPdfUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Report PDF is empty or unavailable.'**
  String get reportPdfUnavailable;

  /// No description provided for @paymentDocUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Payment document PDF is empty or unavailable.'**
  String get paymentDocUnavailable;

  /// No description provided for @vnpayInvalidUrl.
  ///
  /// In en, this message translates to:
  /// **'VNPay checkout link is invalid. Please try again.'**
  String get vnpayInvalidUrl;

  /// No description provided for @vnpayOpenFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not open the VNPay payment page.'**
  String get vnpayOpenFailed;

  /// No description provided for @advisoryNotApproval.
  ///
  /// In en, this message translates to:
  /// **'Advisory — not an approval'**
  String get advisoryNotApproval;

  /// No description provided for @flightOperationsSummaryTitle.
  ///
  /// In en, this message translates to:
  /// **'Flight operations summary'**
  String get flightOperationsSummaryTitle;

  /// No description provided for @flightSessionsCompletedSummary.
  ///
  /// In en, this message translates to:
  /// **'{completed}/{total} sessions completed'**
  String flightSessionsCompletedSummary(Object completed, Object total);

  /// No description provided for @reinspectionDeliverableBanner.
  ///
  /// In en, this message translates to:
  /// **'This is a re-inspection deliverable verifying confirmed target defects from the prior inspection.'**
  String get reinspectionDeliverableBanner;

  /// No description provided for @inspectionCancelledNotice.
  ///
  /// In en, this message translates to:
  /// **'This inspection has been cancelled.'**
  String get inspectionCancelledNotice;

  /// No description provided for @inspectionAbortedNotice.
  ///
  /// In en, this message translates to:
  /// **'Field inspection was aborted before completion. Review the session notes or contact Management in order chat.'**
  String get inspectionAbortedNotice;

  /// No description provided for @occurrenceStatusCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get occurrenceStatusCancelled;

  /// No description provided for @occurrenceStatusAssigned.
  ///
  /// In en, this message translates to:
  /// **'Assigned'**
  String get occurrenceStatusAssigned;

  /// No description provided for @reportAcceptedPill.
  ///
  /// In en, this message translates to:
  /// **'Report accepted'**
  String get reportAcceptedPill;

  /// No description provided for @scheduleAllCancelledGuidance.
  ///
  /// In en, this message translates to:
  /// **'All inspection flights in this request have been cancelled.'**
  String get scheduleAllCancelledGuidance;

  /// No description provided for @schedulePaymentDueGuidance.
  ///
  /// In en, this message translates to:
  /// **'Inspection deliverable(s) are ready for settlement. Open the relevant flight below or view Finance History to complete payment.'**
  String get schedulePaymentDueGuidance;

  /// No description provided for @schedulePartialDispatchGuidance.
  ///
  /// In en, this message translates to:
  /// **'Some flights have been dispatched while remaining occurrences are still being scheduled by the Manager.'**
  String get schedulePartialDispatchGuidance;

  /// No description provided for @reinspectionRequestBanner.
  ///
  /// In en, this message translates to:
  /// **'Post-remediation re-inspection: locked to a one-time survey for the source inspection asset.'**
  String get reinspectionRequestBanner;

  /// No description provided for @assetAlreadyHasActiveRequest.
  ///
  /// In en, this message translates to:
  /// **'This asset already has an active service request.'**
  String get assetAlreadyHasActiveRequest;

  /// No description provided for @selectAssetSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search active assets…'**
  String get selectAssetSearchHint;

  /// No description provided for @activeRequestTag.
  ///
  /// In en, this message translates to:
  /// **'Active request'**
  String get activeRequestTag;

  /// No description provided for @markAllReadAction.
  ///
  /// In en, this message translates to:
  /// **'Mark all read'**
  String get markAllReadAction;

  /// No description provided for @allNotificationsMarkedRead.
  ///
  /// In en, this message translates to:
  /// **'All notifications marked as read.'**
  String get allNotificationsMarkedRead;

  /// No description provided for @searchNotificationsHint.
  ///
  /// In en, this message translates to:
  /// **'Search notifications…'**
  String get searchNotificationsHint;

  /// No description provided for @unreadInspectionChatSection.
  ///
  /// In en, this message translates to:
  /// **'Unread inspection chat ({count})'**
  String unreadInspectionChatSection(Object count);

  /// No description provided for @loadMore.
  ///
  /// In en, this message translates to:
  /// **'Load more'**
  String get loadMore;

  /// No description provided for @financeHistoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Payment & Finance History'**
  String get financeHistoryTitle;

  /// No description provided for @financeHistorySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Contract deposits, receipts, and flight settlements'**
  String get financeHistorySubtitle;

  /// No description provided for @contractDepositsSection.
  ///
  /// In en, this message translates to:
  /// **'Contract deposits'**
  String get contractDepositsSection;

  /// No description provided for @flightSettlementsSection.
  ///
  /// In en, this message translates to:
  /// **'Flight settlements'**
  String get flightSettlementsSection;

  /// No description provided for @noFinanceHistoryYet.
  ///
  /// In en, this message translates to:
  /// **'No payment or deposit records yet.'**
  String get noFinanceHistoryYet;

  /// No description provided for @openContractAction.
  ///
  /// In en, this message translates to:
  /// **'Open contract'**
  String get openContractAction;

  /// No description provided for @refundStatusLabel.
  ///
  /// In en, this message translates to:
  /// **'Refund: {status}'**
  String refundStatusLabel(Object status);

  /// No description provided for @refundedAmountLabel.
  ///
  /// In en, this message translates to:
  /// **'Refunded: {amount}'**
  String refundedAmountLabel(Object amount);

  /// No description provided for @documentTypeLabel.
  ///
  /// In en, this message translates to:
  /// **'Document type'**
  String get documentTypeLabel;

  /// No description provided for @docTypeOwnership.
  ///
  /// In en, this message translates to:
  /// **'Ownership certificate'**
  String get docTypeOwnership;

  /// No description provided for @docTypeInspectionHistory.
  ///
  /// In en, this message translates to:
  /// **'Inspection history'**
  String get docTypeInspectionHistory;

  /// No description provided for @docTypeMaintenanceRecord.
  ///
  /// In en, this message translates to:
  /// **'Maintenance record'**
  String get docTypeMaintenanceRecord;

  /// No description provided for @docTypeOther.
  ///
  /// In en, this message translates to:
  /// **'Other document'**
  String get docTypeOther;

  /// No description provided for @airspaceNoFlyBlocked.
  ///
  /// In en, this message translates to:
  /// **'Coordinates fall inside a strict no-fly zone ({zone}). Choose coordinates outside prohibited airspace.'**
  String airspaceNoFlyBlocked(Object zone);

  /// No description provided for @airspaceRestrictedWarning.
  ///
  /// In en, this message translates to:
  /// **'Restricted airspace ({zone}): a valid flight permit is required before operations (MSG28 advisory).'**
  String airspaceRestrictedWarning(Object zone);

  /// No description provided for @airspaceClearNote.
  ///
  /// In en, this message translates to:
  /// **'Outside published static no-fly/restricted zones (verify current NOTAM before flight).'**
  String get airspaceClearNote;

  /// No description provided for @editProfileAction.
  ///
  /// In en, this message translates to:
  /// **'Edit profile'**
  String get editProfileAction;

  /// No description provided for @profileSavedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Profile updated.'**
  String get profileSavedSuccess;

  /// No description provided for @avatarUrlOptional.
  ///
  /// In en, this message translates to:
  /// **'Avatar URL (optional)'**
  String get avatarUrlOptional;

  /// No description provided for @invalidCoordinatesError.
  ///
  /// In en, this message translates to:
  /// **'Enter both valid latitude (-90..90) and longitude (-180..180).'**
  String get invalidCoordinatesError;

  /// No description provided for @uncategorizedCategory.
  ///
  /// In en, this message translates to:
  /// **'Uncategorized / General'**
  String get uncategorizedCategory;

  /// No description provided for @quoteCycleTotalLabel.
  ///
  /// In en, this message translates to:
  /// **'Cycle total ({count} buildings)'**
  String quoteCycleTotalLabel(Object count);

  /// No description provided for @quoteTotalContractLabel.
  ///
  /// In en, this message translates to:
  /// **'Estimated contract total'**
  String get quoteTotalContractLabel;

  /// No description provided for @quoteBreakdownByBuilding.
  ///
  /// In en, this message translates to:
  /// **'Breakdown by building'**
  String get quoteBreakdownByBuilding;

  /// No description provided for @quoteSharedFeeLabel.
  ///
  /// In en, this message translates to:
  /// **'Shared contract fees (pro-rata)'**
  String get quoteSharedFeeLabel;

  /// No description provided for @quoteAllocatedSharedFee.
  ///
  /// In en, this message translates to:
  /// **'Allocated shared fee'**
  String get quoteAllocatedSharedFee;

  /// No description provided for @quoteItemsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} items'**
  String quoteItemsCount(Object count);

  /// No description provided for @quoteMediaMinimums.
  ///
  /// In en, this message translates to:
  /// **'Minimum photos {photos} · Minimum videos {videos}'**
  String quoteMediaMinimums(int photos, int videos);

  /// No description provided for @newCustomerPrompt.
  ///
  /// In en, this message translates to:
  /// **'New here?'**
  String get newCustomerPrompt;

  /// No description provided for @assetDetailTitle.
  ///
  /// In en, this message translates to:
  /// **'Asset Detail'**
  String get assetDetailTitle;

  /// No description provided for @requestInspectionAction.
  ///
  /// In en, this message translates to:
  /// **'Request inspection'**
  String get requestInspectionAction;

  /// No description provided for @technicalSpecsTitle.
  ///
  /// In en, this message translates to:
  /// **'Specifications & boundary'**
  String get technicalSpecsTitle;

  /// No description provided for @heightLabel.
  ///
  /// In en, this message translates to:
  /// **'Height'**
  String get heightLabel;

  /// No description provided for @footprintLabel.
  ///
  /// In en, this message translates to:
  /// **'Footprint area'**
  String get footprintLabel;

  /// No description provided for @coordinatesLabel.
  ///
  /// In en, this message translates to:
  /// **'Coordinates'**
  String get coordinatesLabel;

  /// No description provided for @inspectionCheckpointsTitle.
  ///
  /// In en, this message translates to:
  /// **'Inspection checkpoints'**
  String get inspectionCheckpointsTitle;

  /// No description provided for @descriptionLabel.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get descriptionLabel;

  /// No description provided for @documentsAndPhotosTitle.
  ///
  /// In en, this message translates to:
  /// **'Documents & photos'**
  String get documentsAndPhotosTitle;

  /// No description provided for @docTypeAssetPhoto.
  ///
  /// In en, this message translates to:
  /// **'Asset photo'**
  String get docTypeAssetPhoto;

  /// No description provided for @lineItemsSummaryTitle.
  ///
  /// In en, this message translates to:
  /// **'Line items ({count})'**
  String lineItemsSummaryTitle(int count);

  /// No description provided for @quoteAwaitingNotice.
  ///
  /// In en, this message translates to:
  /// **'Manager is reviewing your scope and will send a quotation shortly.'**
  String get quoteAwaitingNotice;

  /// No description provided for @contractReadyAfterAccept.
  ///
  /// In en, this message translates to:
  /// **'Signed contract will be uploaded after you accept the quotation.'**
  String get contractReadyAfterAccept;

  /// No description provided for @stepContractShort.
  ///
  /// In en, this message translates to:
  /// **'Contract'**
  String get stepContractShort;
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
      <String>['en', 'vi'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'vi':
      return AppLocalizationsVi();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
