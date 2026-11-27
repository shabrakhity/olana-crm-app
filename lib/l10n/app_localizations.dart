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
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates = <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en')
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'Olana CRM'**
  String get appName;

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

  /// No description provided for @loginButton.
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get loginButton;

  /// No description provided for @noAccount.
  ///
  /// In en, this message translates to:
  /// **'Don\'t have an account? Sign up your company'**
  String get noAccount;

  /// No description provided for @dashboard.
  ///
  /// In en, this message translates to:
  /// **'Dashboard'**
  String get dashboard;

  /// No description provided for @leads.
  ///
  /// In en, this message translates to:
  /// **'Leads'**
  String get leads;

  /// No description provided for @tasks.
  ///
  /// In en, this message translates to:
  /// **'Tasks'**
  String get tasks;

  /// No description provided for @followups.
  ///
  /// In en, this message translates to:
  /// **'Follow-ups'**
  String get followups;

  /// No description provided for @team.
  ///
  /// In en, this message translates to:
  /// **'Team'**
  String get team;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @logout.
  ///
  /// In en, this message translates to:
  /// **'Logout'**
  String get logout;

  /// No description provided for @reports.
  ///
  /// In en, this message translates to:
  /// **'Reports'**
  String get reports;

  /// No description provided for @reactivation.
  ///
  /// In en, this message translates to:
  /// **'Reactivation'**
  String get reactivation;

  /// No description provided for @pricing.
  ///
  /// In en, this message translates to:
  /// **'Pricing'**
  String get pricing;

  /// No description provided for @login.
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get login;

  /// No description provided for @signup.
  ///
  /// In en, this message translates to:
  /// **'Sign Up'**
  String get signup;

  /// No description provided for @addLead.
  ///
  /// In en, this message translates to:
  /// **'Add New Lead'**
  String get addLead;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @name.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get name;

  /// No description provided for @phone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get phone;

  /// No description provided for @address.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get address;

  /// No description provided for @source.
  ///
  /// In en, this message translates to:
  /// **'Source'**
  String get source;

  /// No description provided for @status.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get status;

  /// No description provided for @nextFollowup.
  ///
  /// In en, this message translates to:
  /// **'Next Follow-up'**
  String get nextFollowup;

  /// No description provided for @notes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get notes;

  /// No description provided for @followupHistory.
  ///
  /// In en, this message translates to:
  /// **'Follow-up History'**
  String get followupHistory;

  /// No description provided for @totalLeads.
  ///
  /// In en, this message translates to:
  /// **'Total Leads'**
  String get totalLeads;

  /// No description provided for @closedDeals.
  ///
  /// In en, this message translates to:
  /// **'Closed Deals'**
  String get closedDeals;

  /// No description provided for @newLeads.
  ///
  /// In en, this message translates to:
  /// **'New Leads'**
  String get newLeads;

  /// No description provided for @dashboardTitle.
  ///
  /// In en, this message translates to:
  /// **'Dashboard'**
  String get dashboardTitle;

  /// No description provided for @overview.
  ///
  /// In en, this message translates to:
  /// **'Overview'**
  String get overview;

  /// No description provided for @statusDistribution.
  ///
  /// In en, this message translates to:
  /// **'Status Distribution (Percent + Count)'**
  String get statusDistribution;

  /// No description provided for @channelPerformance.
  ///
  /// In en, this message translates to:
  /// **'Channel Performance'**
  String get channelPerformance;

  /// No description provided for @leadSources.
  ///
  /// In en, this message translates to:
  /// **'Lead Sources (Count)'**
  String get leadSources;

  /// No description provided for @contactResults.
  ///
  /// In en, this message translates to:
  /// **'Contact Results (Count)'**
  String get contactResults;

  /// No description provided for @noData.
  ///
  /// In en, this message translates to:
  /// **'No data yet.'**
  String get noData;

  /// No description provided for @newStatus.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get newStatus;

  /// No description provided for @contactedStatus.
  ///
  /// In en, this message translates to:
  /// **'Contacted'**
  String get contactedStatus;

  /// No description provided for @qualifiedStatus.
  ///
  /// In en, this message translates to:
  /// **'Qualified'**
  String get qualifiedStatus;

  /// No description provided for @visitStatus.
  ///
  /// In en, this message translates to:
  /// **'Visit'**
  String get visitStatus;

  /// No description provided for @closedStatus.
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get closedStatus;

  /// No description provided for @whatsapp.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp'**
  String get whatsapp;

  /// No description provided for @call.
  ///
  /// In en, this message translates to:
  /// **'Call'**
  String get call;

  /// No description provided for @facebook.
  ///
  /// In en, this message translates to:
  /// **'Facebook'**
  String get facebook;

  /// No description provided for @instagram.
  ///
  /// In en, this message translates to:
  /// **'Instagram'**
  String get instagram;

  /// No description provided for @tiktok.
  ///
  /// In en, this message translates to:
  /// **'TikTok'**
  String get tiktok;

  /// No description provided for @google.
  ///
  /// In en, this message translates to:
  /// **'Google'**
  String get google;

  /// No description provided for @showroom.
  ///
  /// In en, this message translates to:
  /// **'Showroom'**
  String get showroom;

  /// No description provided for @referral.
  ///
  /// In en, this message translates to:
  /// **'Referral'**
  String get referral;

  /// No description provided for @other.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get other;

  /// No description provided for @contactedOutcome.
  ///
  /// In en, this message translates to:
  /// **'Contacted'**
  String get contactedOutcome;

  /// No description provided for @noAnswerOutcome.
  ///
  /// In en, this message translates to:
  /// **'No Answer'**
  String get noAnswerOutcome;

  /// No description provided for @requestedQuoteOutcome.
  ///
  /// In en, this message translates to:
  /// **'Requested Quote'**
  String get requestedQuoteOutcome;

  /// No description provided for @postponedOutcome.
  ///
  /// In en, this message translates to:
  /// **'Postponed'**
  String get postponedOutcome;

  /// No description provided for @interestedOutcome.
  ///
  /// In en, this message translates to:
  /// **'Interested'**
  String get interestedOutcome;

  /// No description provided for @notInterestedOutcome.
  ///
  /// In en, this message translates to:
  /// **'Not Interested'**
  String get notInterestedOutcome;

  /// No description provided for @leadCount.
  ///
  /// In en, this message translates to:
  /// **'{count} Lead(s)'**
  String leadCount(Object count);

  /// No description provided for @addLeadTitle.
  ///
  /// In en, this message translates to:
  /// **'Add New Lead'**
  String get addLeadTitle;

  /// No description provided for @customerName.
  ///
  /// In en, this message translates to:
  /// **'Customer Name'**
  String get customerName;

  /// No description provided for @phoneNumber.
  ///
  /// In en, this message translates to:
  /// **'Phone Number'**
  String get phoneNumber;

  /// No description provided for @isCustomerAware.
  ///
  /// In en, this message translates to:
  /// **'Is the customer aware of order specs?'**
  String get isCustomerAware;

  /// No description provided for @yesKnown.
  ///
  /// In en, this message translates to:
  /// **'Yes, known (data available)'**
  String get yesKnown;

  /// No description provided for @noNeedConsultation.
  ///
  /// In en, this message translates to:
  /// **'No, needs consultation/visit'**
  String get noNeedConsultation;

  /// No description provided for @requestDetails.
  ///
  /// In en, this message translates to:
  /// **'Order details (sizes, materials, design)'**
  String get requestDetails;

  /// No description provided for @requestDetailsHint.
  ///
  /// In en, this message translates to:
  /// **'e.g., Bedroom 3x4, white wood, modern design'**
  String get requestDetailsHint;

  /// No description provided for @customerSource.
  ///
  /// In en, this message translates to:
  /// **'Customer Source'**
  String get customerSource;

  /// No description provided for @sourceDetails.
  ///
  /// In en, this message translates to:
  /// **'Source Details (optional)'**
  String get sourceDetails;

  /// No description provided for @sourceDetailsHint.
  ///
  /// In en, this message translates to:
  /// **'e.g., Bedroom ad, Ramadan campaign, referral from Ahmed'**
  String get sourceDetailsHint;

  /// No description provided for @customerStatus.
  ///
  /// In en, this message translates to:
  /// **'Customer Status'**
  String get customerStatus;

  /// No description provided for @statusNew.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get statusNew;

  /// No description provided for @statusContacted.
  ///
  /// In en, this message translates to:
  /// **'Contacted'**
  String get statusContacted;

  /// No description provided for @statusQualified.
  ///
  /// In en, this message translates to:
  /// **'Qualified'**
  String get statusQualified;

  /// No description provided for @statusVisit.
  ///
  /// In en, this message translates to:
  /// **'Showroom Visit'**
  String get statusVisit;

  /// No description provided for @assignToSales.
  ///
  /// In en, this message translates to:
  /// **'Assign to Sales'**
  String get assignToSales;

  /// No description provided for @unknown.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get unknown;

  /// No description provided for @nextFollowupDate.
  ///
  /// In en, this message translates to:
  /// **'Next Follow-up Date *'**
  String get nextFollowupDate;

  /// No description provided for @pickFollowupDate.
  ///
  /// In en, this message translates to:
  /// **'Pick follow-up date (required)'**
  String get pickFollowupDate;

  /// No description provided for @required.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get required;

  /// No description provided for @saveCustomer.
  ///
  /// In en, this message translates to:
  /// **'Save Customer'**
  String get saveCustomer;

  /// No description provided for @pleaseEnterNameAndPhone.
  ///
  /// In en, this message translates to:
  /// **'Please enter name and phone'**
  String get pleaseEnterNameAndPhone;

  /// No description provided for @followupDateRequired.
  ///
  /// In en, this message translates to:
  /// **'Follow-up date is required — must set next step for every lead'**
  String get followupDateRequired;

  /// No description provided for @saveError.
  ///
  /// In en, this message translates to:
  /// **'Save error: {error}'**
  String saveError(Object error);

  /// No description provided for @leadDetailsTitle.
  ///
  /// In en, this message translates to:
  /// **'Lead Details'**
  String get leadDetailsTitle;

  /// No description provided for @overviewTab.
  ///
  /// In en, this message translates to:
  /// **'Overview'**
  String get overviewTab;

  /// No description provided for @notesTab.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get notesTab;

  /// No description provided for @historyTab.
  ///
  /// In en, this message translates to:
  /// **'Follow-up History'**
  String get historyTab;

  /// No description provided for @sourceLabel.
  ///
  /// In en, this message translates to:
  /// **'Source:'**
  String get sourceLabel;

  /// No description provided for @sourceDetailsLabel.
  ///
  /// In en, this message translates to:
  /// **'Source Details:'**
  String get sourceDetailsLabel;

  /// No description provided for @requestTypeLabel.
  ///
  /// In en, this message translates to:
  /// **'Request Type:'**
  String get requestTypeLabel;

  /// No description provided for @requestDetailsLabel.
  ///
  /// In en, this message translates to:
  /// **'Request Details:'**
  String get requestDetailsLabel;

  /// No description provided for @assignToSalesLabel.
  ///
  /// In en, this message translates to:
  /// **'Assign to Sales:'**
  String get assignToSalesLabel;

  /// No description provided for @selectSales.
  ///
  /// In en, this message translates to:
  /// **'Select Sales'**
  String get selectSales;

  /// No description provided for @customerStatusLabel.
  ///
  /// In en, this message translates to:
  /// **'Customer Status:'**
  String get customerStatusLabel;

  /// No description provided for @statusClosed.
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get statusClosed;

  /// No description provided for @statusLost.
  ///
  /// In en, this message translates to:
  /// **'Lost'**
  String get statusLost;

  /// No description provided for @statusFollowup.
  ///
  /// In en, this message translates to:
  /// **'Follow-up'**
  String get statusFollowup;

  /// No description provided for @nextFollowupLabel.
  ///
  /// In en, this message translates to:
  /// **'Next Follow-up:'**
  String get nextFollowupLabel;

  /// No description provided for @createdAtLabel.
  ///
  /// In en, this message translates to:
  /// **'Created At:'**
  String get createdAtLabel;

  /// No description provided for @notesAndFollowups.
  ///
  /// In en, this message translates to:
  /// **'Notes & Follow-ups'**
  String get notesAndFollowups;

  /// No description provided for @addNote.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get addNote;

  /// No description provided for @noNotes.
  ///
  /// In en, this message translates to:
  /// **'No notes yet.'**
  String get noNotes;

  /// No description provided for @noFollowups.
  ///
  /// In en, this message translates to:
  /// **'No follow-ups recorded.'**
  String get noFollowups;

  /// No description provided for @addNoteTitle.
  ///
  /// In en, this message translates to:
  /// **'Add Note'**
  String get addNoteTitle;

  /// No description provided for @noteHint.
  ///
  /// In en, this message translates to:
  /// **'Write your note here...'**
  String get noteHint;

  /// No description provided for @editLeadTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Lead Data'**
  String get editLeadTitle;

  /// No description provided for @addFollowupTitle.
  ///
  /// In en, this message translates to:
  /// **'Add New Follow-up'**
  String get addFollowupTitle;

  /// No description provided for @followupNote.
  ///
  /// In en, this message translates to:
  /// **'Follow-up Note'**
  String get followupNote;

  /// No description provided for @pickDate.
  ///
  /// In en, this message translates to:
  /// **'Pick a date'**
  String get pickDate;

  /// No description provided for @logContactTitle.
  ///
  /// In en, this message translates to:
  /// **'Log Contact'**
  String get logContactTitle;

  /// No description provided for @contactTypeLabel.
  ///
  /// In en, this message translates to:
  /// **'Contact Type'**
  String get contactTypeLabel;

  /// No description provided for @meeting.
  ///
  /// In en, this message translates to:
  /// **'Meeting'**
  String get meeting;

  /// No description provided for @outcomeLabel.
  ///
  /// In en, this message translates to:
  /// **'Outcome'**
  String get outcomeLabel;

  /// No description provided for @requestedQuote.
  ///
  /// In en, this message translates to:
  /// **'Requested Quote'**
  String get requestedQuote;

  /// No description provided for @postponed.
  ///
  /// In en, this message translates to:
  /// **'Postponed'**
  String get postponed;

  /// No description provided for @interested.
  ///
  /// In en, this message translates to:
  /// **'Interested'**
  String get interested;

  /// No description provided for @notInterested.
  ///
  /// In en, this message translates to:
  /// **'Not Interested'**
  String get notInterested;

  /// No description provided for @noteOptional.
  ///
  /// In en, this message translates to:
  /// **'Note (optional)'**
  String get noteOptional;

  /// No description provided for @nextFollowupOptional.
  ///
  /// In en, this message translates to:
  /// **'Next Follow-up (optional)'**
  String get nextFollowupOptional;

  /// No description provided for @autoFollowup.
  ///
  /// In en, this message translates to:
  /// **'Auto (after 3 days if no answer)'**
  String get autoFollowup;

  /// No description provided for @unsavedChanges.
  ///
  /// In en, this message translates to:
  /// **'Unsaved Changes'**
  String get unsavedChanges;

  /// No description provided for @confirmExit.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to exit?'**
  String get confirmExit;

  /// No description provided for @discard.
  ///
  /// In en, this message translates to:
  /// **'Exit without saving'**
  String get discard;

  /// No description provided for @saveAndExit.
  ///
  /// In en, this message translates to:
  /// **'Save and Exit'**
  String get saveAndExit;

  /// No description provided for @userDataError.
  ///
  /// In en, this message translates to:
  /// **'Cannot get user data'**
  String get userDataError;

  /// No description provided for @loadNotesError.
  ///
  /// In en, this message translates to:
  /// **'Failed to load notes: {error}'**
  String loadNotesError(Object error);

  /// No description provided for @cannotOpenDialer.
  ///
  /// In en, this message translates to:
  /// **'Cannot open dialer'**
  String get cannotOpenDialer;

  /// No description provided for @cannotOpenWhatsapp.
  ///
  /// In en, this message translates to:
  /// **'Cannot open WhatsApp'**
  String get cannotOpenWhatsapp;

  /// No description provided for @assignmentSuccess.
  ///
  /// In en, this message translates to:
  /// **'Lead assigned successfully!'**
  String get assignmentSuccess;

  /// No description provided for @assignmentError.
  ///
  /// In en, this message translates to:
  /// **'Assignment failed: {error}'**
  String assignmentError(Object error);

  /// No description provided for @requestTypeKnown.
  ///
  /// In en, this message translates to:
  /// **'Known (data available)'**
  String get requestTypeKnown;

  /// No description provided for @requestTypeUnknown.
  ///
  /// In en, this message translates to:
  /// **'Needs consultation/visit'**
  String get requestTypeUnknown;

  /// No description provided for @requestTypeUnspecified.
  ///
  /// In en, this message translates to:
  /// **'Unspecified'**
  String get requestTypeUnspecified;

  /// No description provided for @todayFollowups.
  ///
  /// In en, this message translates to:
  /// **'Today\'s Follow-ups'**
  String get todayFollowups;

  /// No description provided for @noFollowupsToday.
  ///
  /// In en, this message translates to:
  /// **'No follow-ups today. All good!'**
  String get noFollowupsToday;

  /// No description provided for @followupsLoadError.
  ///
  /// In en, this message translates to:
  /// **'Failed to load follow-ups'**
  String get followupsLoadError;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @overdue.
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get overdue;

  /// No description provided for @responsible.
  ///
  /// In en, this message translates to:
  /// **'Responsible:'**
  String get responsible;

  /// No description provided for @searchHint.
  ///
  /// In en, this message translates to:
  /// **'Search by name or number...'**
  String get searchHint;

  /// No description provided for @noMatchingResults.
  ///
  /// In en, this message translates to:
  /// **'No matching results.'**
  String get noMatchingResults;

  /// No description provided for @all.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get all;

  /// No description provided for @tasksTitle.
  ///
  /// In en, this message translates to:
  /// **'Tasks'**
  String get tasksTitle;

  /// No description provided for @addTaskTitle.
  ///
  /// In en, this message translates to:
  /// **'Add New Task'**
  String get addTaskTitle;

  /// No description provided for @taskTitleLabel.
  ///
  /// In en, this message translates to:
  /// **'Task Title'**
  String get taskTitleLabel;

  /// No description provided for @dueDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Due Date (optional)'**
  String get dueDateLabel;

  /// No description provided for @noTasks.
  ///
  /// In en, this message translates to:
  /// **'No tasks yet. Add a new task!'**
  String get noTasks;

  /// No description provided for @dueDate.
  ///
  /// In en, this message translates to:
  /// **'Due: {date}'**
  String dueDate(Object date);

  /// No description provided for @reportsTitle.
  ///
  /// In en, this message translates to:
  /// **'Reports'**
  String get reportsTitle;

  /// No description provided for @performanceSummary.
  ///
  /// In en, this message translates to:
  /// **'Performance Summary'**
  String get performanceSummary;

  /// No description provided for @teamPerformance.
  ///
  /// In en, this message translates to:
  /// **'Team Performance'**
  String get teamPerformance;

  /// No description provided for @conversionRate.
  ///
  /// In en, this message translates to:
  /// **'Conversion Rate'**
  String get conversionRate;

  /// No description provided for @totalLabel.
  ///
  /// In en, this message translates to:
  /// **'Total: {count}'**
  String totalLabel(Object count);

  /// No description provided for @closedLabel.
  ///
  /// In en, this message translates to:
  /// **'Closed: {count}'**
  String closedLabel(Object count);

  /// No description provided for @reactivationTitle.
  ///
  /// In en, this message translates to:
  /// **'Reactivation (Old Customers)'**
  String get reactivationTitle;

  /// No description provided for @uploadExcel.
  ///
  /// In en, this message translates to:
  /// **'Upload Excel File'**
  String get uploadExcel;

  /// No description provided for @uploadPrompt.
  ///
  /// In en, this message translates to:
  /// **'Upload a file to see the customers inside.'**
  String get uploadPrompt;

  /// No description provided for @foundCustomers.
  ///
  /// In en, this message translates to:
  /// **'Found {count} customers:'**
  String foundCustomers(Object count);

  /// No description provided for @saveCustomers.
  ///
  /// In en, this message translates to:
  /// **'Save {count} customers to system'**
  String saveCustomers(Object count);

  /// No description provided for @fileReadError.
  ///
  /// In en, this message translates to:
  /// **'File read error: {error}'**
  String fileReadError(Object error);

  /// No description provided for @saveSuccess.
  ///
  /// In en, this message translates to:
  /// **'Successfully saved {count} customers!'**
  String saveSuccess(Object count);

  /// No description provided for @adminDashboardTitle.
  ///
  /// In en, this message translates to:
  /// **'Admin Dashboard'**
  String get adminDashboardTitle;

  /// No description provided for @todayFollowupsStat.
  ///
  /// In en, this message translates to:
  /// **'Today\'s Follow-ups'**
  String get todayFollowupsStat;

  /// No description provided for @lostLeadsStat.
  ///
  /// In en, this message translates to:
  /// **'Lost Leads'**
  String get lostLeadsStat;

  /// No description provided for @teamPerformanceSoon.
  ///
  /// In en, this message translates to:
  /// **'Team Performance (Coming Soon)'**
  String get teamPerformanceSoon;

  /// No description provided for @pricingTitle.
  ///
  /// In en, this message translates to:
  /// **'Pricing Plans'**
  String get pricingTitle;

  /// No description provided for @choosePlan.
  ///
  /// In en, this message translates to:
  /// **'Choose the right plan for your company'**
  String get choosePlan;

  /// No description provided for @flexiblePlans.
  ///
  /// In en, this message translates to:
  /// **'Flexible plans for companies of all sizes.'**
  String get flexiblePlans;

  /// No description provided for @basicPlan.
  ///
  /// In en, this message translates to:
  /// **'Basic Plan'**
  String get basicPlan;

  /// No description provided for @professionalPlan.
  ///
  /// In en, this message translates to:
  /// **'Professional Plan'**
  String get professionalPlan;

  /// No description provided for @enterprisePlan.
  ///
  /// In en, this message translates to:
  /// **'Enterprise Plan'**
  String get enterprisePlan;

  /// No description provided for @aedMonth.
  ///
  /// In en, this message translates to:
  /// **'AED / month'**
  String get aedMonth;

  /// No description provided for @onRequest.
  ///
  /// In en, this message translates to:
  /// **'On Request'**
  String get onRequest;

  /// No description provided for @contactUs.
  ///
  /// In en, this message translates to:
  /// **'Contact Us'**
  String get contactUs;

  /// No description provided for @mostPopular.
  ///
  /// In en, this message translates to:
  /// **'Most Popular'**
  String get mostPopular;

  /// No description provided for @subscribeNow.
  ///
  /// In en, this message translates to:
  /// **'Subscribe Now'**
  String get subscribeNow;

  /// No description provided for @comingSoonPayment.
  ///
  /// In en, this message translates to:
  /// **'Coming soon: You will be redirected to payment page'**
  String get comingSoonPayment;

  /// No description provided for @feature1.
  ///
  /// In en, this message translates to:
  /// **'Up to 5 users'**
  String get feature1;

  /// No description provided for @feature2.
  ///
  /// In en, this message translates to:
  /// **'Leads & follow-ups management'**
  String get feature2;

  /// No description provided for @feature3.
  ///
  /// In en, this message translates to:
  /// **'Basic reports'**
  String get feature3;

  /// No description provided for @feature4.
  ///
  /// In en, this message translates to:
  /// **'Email support'**
  String get feature4;

  /// No description provided for @feature5.
  ///
  /// In en, this message translates to:
  /// **'Unlimited users'**
  String get feature5;

  /// No description provided for @feature6.
  ///
  /// In en, this message translates to:
  /// **'All Basic Plan features'**
  String get feature6;

  /// No description provided for @feature7.
  ///
  /// In en, this message translates to:
  /// **'Reactivation of old data'**
  String get feature7;

  /// No description provided for @feature8.
  ///
  /// In en, this message translates to:
  /// **'Advanced reports'**
  String get feature8;

  /// No description provided for @feature9.
  ///
  /// In en, this message translates to:
  /// **'Priority support'**
  String get feature9;

  /// No description provided for @feature10.
  ///
  /// In en, this message translates to:
  /// **'All Professional Plan features'**
  String get feature10;

  /// No description provided for @feature11.
  ///
  /// In en, this message translates to:
  /// **'Full customization based on your needs'**
  String get feature11;

  /// No description provided for @feature12.
  ///
  /// In en, this message translates to:
  /// **'Dedicated account manager'**
  String get feature12;

  /// No description provided for @feature13.
  ///
  /// In en, this message translates to:
  /// **'Team training'**
  String get feature13;

  /// No description provided for @teamManagementTitle.
  ///
  /// In en, this message translates to:
  /// **'Team Management'**
  String get teamManagementTitle;

  /// No description provided for @addNewMember.
  ///
  /// In en, this message translates to:
  /// **'Add New Member'**
  String get addNewMember;

  /// No description provided for @temporaryPassword.
  ///
  /// In en, this message translates to:
  /// **'Temporary Password'**
  String get temporaryPassword;

  /// No description provided for @role.
  ///
  /// In en, this message translates to:
  /// **'Role'**
  String get role;

  /// No description provided for @salesRole.
  ///
  /// In en, this message translates to:
  /// **'Sales'**
  String get salesRole;

  /// No description provided for @adminRole.
  ///
  /// In en, this message translates to:
  /// **'Admin'**
  String get adminRole;

  /// No description provided for @addMemberButton.
  ///
  /// In en, this message translates to:
  /// **'Add Member'**
  String get addMemberButton;

  /// No description provided for @fillAllFields.
  ///
  /// In en, this message translates to:
  /// **'Please fill all fields'**
  String get fillAllFields;

  /// No description provided for @memberAddedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Member added successfully!'**
  String get memberAddedSuccess;

  /// No description provided for @responseError.
  ///
  /// In en, this message translates to:
  /// **'Response error: {error}'**
  String responseError(Object error);

  /// No description provided for @superAdmin.
  ///
  /// In en, this message translates to:
  /// **'Super Admin'**
  String get superAdmin;

  /// No description provided for @companyData.
  ///
  /// In en, this message translates to:
  /// **'Company Data'**
  String get companyData;

  /// No description provided for @companyName.
  ///
  /// In en, this message translates to:
  /// **'Company Name'**
  String get companyName;

  /// No description provided for @saveCompanyName.
  ///
  /// In en, this message translates to:
  /// **'Save Company Name'**
  String get saveCompanyName;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @chooseLanguage.
  ///
  /// In en, this message translates to:
  /// **'Choose Language'**
  String get chooseLanguage;

  /// No description provided for @personalData.
  ///
  /// In en, this message translates to:
  /// **'Personal Data'**
  String get personalData;

  /// No description provided for @newPassword.
  ///
  /// In en, this message translates to:
  /// **'New Password'**
  String get newPassword;

  /// No description provided for @changePassword.
  ///
  /// In en, this message translates to:
  /// **'Change Password'**
  String get changePassword;

  /// No description provided for @exportData.
  ///
  /// In en, this message translates to:
  /// **'Export Data'**
  String get exportData;

  /// No description provided for @exportDescription.
  ///
  /// In en, this message translates to:
  /// **'You can download all customer data as an Excel (CSV) file.'**
  String get exportDescription;

  /// No description provided for @exportToCsv.
  ///
  /// In en, this message translates to:
  /// **'Export to CSV'**
  String get exportToCsv;

  /// No description provided for @companyNameUpdated.
  ///
  /// In en, this message translates to:
  /// **'Company name updated!'**
  String get companyNameUpdated;

  /// No description provided for @passwordChanged.
  ///
  /// In en, this message translates to:
  /// **'Password changed successfully!'**
  String get passwordChanged;

  /// No description provided for @exportSuccess.
  ///
  /// In en, this message translates to:
  /// **'Data exported successfully!'**
  String get exportSuccess;

  /// No description provided for @changeLanguageTooltip.
  ///
  /// In en, this message translates to:
  /// **'Change Language'**
  String get changeLanguageTooltip;

  /// No description provided for @arabic.
  ///
  /// In en, this message translates to:
  /// **'العربية'**
  String get arabic;

  /// No description provided for @english.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get english;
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


  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar': return AppLocalizationsAr();
    case 'en': return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.'
  );
}
