// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Olana CRM';

  @override
  String get email => 'Email';

  @override
  String get password => 'Password';

  @override
  String get loginButton => 'Login';

  @override
  String get noAccount => 'Don\'t have an account? Sign up your company';

  @override
  String get dashboard => 'Dashboard';

  @override
  String get leads => 'Leads';

  @override
  String get tasks => 'Tasks';

  @override
  String get followups => 'Follow-ups';

  @override
  String get team => 'Team';

  @override
  String get settings => 'Settings';

  @override
  String get logout => 'Logout';

  @override
  String get reports => 'Reports';

  @override
  String get reactivation => 'Reactivation';

  @override
  String get pricing => 'Pricing';

  @override
  String get login => 'Login';

  @override
  String get signup => 'Sign Up';

  @override
  String get addLead => 'Add New Lead';

  @override
  String get save => 'Save';

  @override
  String get cancel => 'Cancel';

  @override
  String get edit => 'Edit';

  @override
  String get delete => 'Delete';

  @override
  String get name => 'Name';

  @override
  String get phone => 'Phone';

  @override
  String get address => 'Address';

  @override
  String get source => 'Source';

  @override
  String get status => 'Status';

  @override
  String get nextFollowup => 'Next Follow-up';

  @override
  String get notes => 'Notes';

  @override
  String get followupHistory => 'Follow-up History';

  @override
  String get totalLeads => 'Total Leads';

  @override
  String get closedDeals => 'Closed Deals';

  @override
  String get newLeads => 'New Leads';

  @override
  String get dashboardTitle => 'Dashboard';

  @override
  String get overview => 'Overview';

  @override
  String get statusDistribution => 'Status Distribution (Percent + Count)';

  @override
  String get channelPerformance => 'Channel Performance';

  @override
  String get leadSources => 'Lead Sources (Count)';

  @override
  String get contactResults => 'Contact Results (Count)';

  @override
  String get noData => 'No data yet.';

  @override
  String get newStatus => 'New';

  @override
  String get contactedStatus => 'Contacted';

  @override
  String get qualifiedStatus => 'Qualified';

  @override
  String get visitStatus => 'Visit';

  @override
  String get closedStatus => 'Closed';

  @override
  String get whatsapp => 'WhatsApp';

  @override
  String get call => 'Call';

  @override
  String get facebook => 'Facebook';

  @override
  String get instagram => 'Instagram';

  @override
  String get tiktok => 'TikTok';

  @override
  String get google => 'Google';

  @override
  String get showroom => 'Showroom';

  @override
  String get referral => 'Referral';

  @override
  String get other => 'Other';

  @override
  String get contactedOutcome => 'Contacted';

  @override
  String get noAnswerOutcome => 'No Answer';

  @override
  String get requestedQuoteOutcome => 'Requested Quote';

  @override
  String get postponedOutcome => 'Postponed';

  @override
  String get interestedOutcome => 'Interested';

  @override
  String get notInterestedOutcome => 'Not Interested';

  @override
  String leadCount(Object count) {
    return '$count Lead(s)';
  }

  @override
  String get addLeadTitle => 'Add New Lead';

  @override
  String get customerName => 'Customer Name';

  @override
  String get phoneNumber => 'Phone Number';

  @override
  String get isCustomerAware => 'Is the customer aware of order specs?';

  @override
  String get yesKnown => 'Yes, known (data available)';

  @override
  String get noNeedConsultation => 'No, needs consultation/visit';

  @override
  String get requestDetails => 'Order details (sizes, materials, design)';

  @override
  String get requestDetailsHint => 'e.g., Bedroom 3x4, white wood, modern design';

  @override
  String get customerSource => 'Customer Source';

  @override
  String get sourceDetails => 'Source Details (optional)';

  @override
  String get sourceDetailsHint => 'e.g., Bedroom ad, Ramadan campaign, referral from Ahmed';

  @override
  String get customerStatus => 'Customer Status';

  @override
  String get statusNew => 'New';

  @override
  String get statusContacted => 'Contacted';

  @override
  String get statusQualified => 'Qualified';

  @override
  String get statusVisit => 'Showroom Visit';

  @override
  String get assignToSales => 'Assign to Sales';

  @override
  String get unknown => 'Unknown';

  @override
  String get nextFollowupDate => 'Next Follow-up Date *';

  @override
  String get pickFollowupDate => 'Pick follow-up date (required)';

  @override
  String get required => 'Required';

  @override
  String get saveCustomer => 'Save Customer';

  @override
  String get pleaseEnterNameAndPhone => 'Please enter name and phone';

  @override
  String get followupDateRequired => 'Follow-up date is required — must set next step for every lead';

  @override
  String saveError(Object error) {
    return 'Save error: $error';
  }

  @override
  String get leadDetailsTitle => 'Lead Details';

  @override
  String get overviewTab => 'Overview';

  @override
  String get notesTab => 'Notes';

  @override
  String get historyTab => 'Follow-up History';

  @override
  String get sourceLabel => 'Source:';

  @override
  String get sourceDetailsLabel => 'Source Details:';

  @override
  String get requestTypeLabel => 'Request Type:';

  @override
  String get requestDetailsLabel => 'Request Details:';

  @override
  String get assignToSalesLabel => 'Assign to Sales:';

  @override
  String get selectSales => 'Select Sales';

  @override
  String get customerStatusLabel => 'Customer Status:';

  @override
  String get statusClosed => 'Closed';

  @override
  String get statusLost => 'Lost';

  @override
  String get statusFollowup => 'Follow-up';

  @override
  String get nextFollowupLabel => 'Next Follow-up:';

  @override
  String get createdAtLabel => 'Created At:';

  @override
  String get notesAndFollowups => 'Notes & Follow-ups';

  @override
  String get addNote => 'Add';

  @override
  String get noNotes => 'No notes yet.';

  @override
  String get noFollowups => 'No follow-ups recorded.';

  @override
  String get addNoteTitle => 'Add Note';

  @override
  String get noteHint => 'Write your note here...';

  @override
  String get editLeadTitle => 'Edit Lead Data';

  @override
  String get addFollowupTitle => 'Add New Follow-up';

  @override
  String get followupNote => 'Follow-up Note';

  @override
  String get pickDate => 'Pick a date';

  @override
  String get logContactTitle => 'Log Contact';

  @override
  String get contactTypeLabel => 'Contact Type';

  @override
  String get meeting => 'Meeting';

  @override
  String get outcomeLabel => 'Outcome';

  @override
  String get requestedQuote => 'Requested Quote';

  @override
  String get postponed => 'Postponed';

  @override
  String get interested => 'Interested';

  @override
  String get notInterested => 'Not Interested';

  @override
  String get noteOptional => 'Note (optional)';

  @override
  String get nextFollowupOptional => 'Next Follow-up (optional)';

  @override
  String get autoFollowup => 'Auto (after 3 days if no answer)';

  @override
  String get unsavedChanges => 'Unsaved Changes';

  @override
  String get confirmExit => 'Are you sure you want to exit?';

  @override
  String get discard => 'Exit without saving';

  @override
  String get saveAndExit => 'Save and Exit';

  @override
  String get userDataError => 'Cannot get user data';

  @override
  String loadNotesError(Object error) {
    return 'Failed to load notes: $error';
  }

  @override
  String get cannotOpenDialer => 'Cannot open dialer';

  @override
  String get cannotOpenWhatsapp => 'Cannot open WhatsApp';

  @override
  String get assignmentSuccess => 'Lead assigned successfully!';

  @override
  String assignmentError(Object error) {
    return 'Assignment failed: $error';
  }

  @override
  String get requestTypeKnown => 'Known (data available)';

  @override
  String get requestTypeUnknown => 'Needs consultation/visit';

  @override
  String get requestTypeUnspecified => 'Unspecified';

  @override
  String get todayFollowups => 'Today\'s Follow-ups';

  @override
  String get noFollowupsToday => 'No follow-ups today. All good!';

  @override
  String get followupsLoadError => 'Failed to load follow-ups';

  @override
  String get retry => 'Retry';

  @override
  String get today => 'Today';

  @override
  String get overdue => 'Overdue';

  @override
  String get responsible => 'Responsible:';

  @override
  String get searchHint => 'Search by name or number...';

  @override
  String get noMatchingResults => 'No matching results.';

  @override
  String get all => 'All';

  @override
  String get tasksTitle => 'Tasks';

  @override
  String get addTaskTitle => 'Add New Task';

  @override
  String get taskTitleLabel => 'Task Title';

  @override
  String get dueDateLabel => 'Due Date (optional)';

  @override
  String get noTasks => 'No tasks yet. Add a new task!';

  @override
  String dueDate(Object date) {
    return 'Due: $date';
  }

  @override
  String get reportsTitle => 'Reports';

  @override
  String get performanceSummary => 'Performance Summary';

  @override
  String get teamPerformance => 'Team Performance';

  @override
  String get conversionRate => 'Conversion Rate';

  @override
  String totalLabel(Object count) {
    return 'Total: $count';
  }

  @override
  String closedLabel(Object count) {
    return 'Closed: $count';
  }

  @override
  String get reactivationTitle => 'Reactivation (Old Customers)';

  @override
  String get uploadExcel => 'Upload Excel File';

  @override
  String get uploadPrompt => 'Upload a file to see the customers inside.';

  @override
  String foundCustomers(Object count) {
    return 'Found $count customers:';
  }

  @override
  String saveCustomers(Object count) {
    return 'Save $count customers to system';
  }

  @override
  String fileReadError(Object error) {
    return 'File read error: $error';
  }

  @override
  String saveSuccess(Object count) {
    return 'Successfully saved $count customers!';
  }

  @override
  String get adminDashboardTitle => 'Admin Dashboard';

  @override
  String get todayFollowupsStat => 'Today\'s Follow-ups';

  @override
  String get lostLeadsStat => 'Lost Leads';

  @override
  String get teamPerformanceSoon => 'Team Performance (Coming Soon)';

  @override
  String get pricingTitle => 'Pricing Plans';

  @override
  String get choosePlan => 'Choose the right plan for your company';

  @override
  String get flexiblePlans => 'Flexible plans for companies of all sizes.';

  @override
  String get basicPlan => 'Basic Plan';

  @override
  String get professionalPlan => 'Professional Plan';

  @override
  String get enterprisePlan => 'Enterprise Plan';

  @override
  String get aedMonth => 'AED / month';

  @override
  String get onRequest => 'On Request';

  @override
  String get contactUs => 'Contact Us';

  @override
  String get mostPopular => 'Most Popular';

  @override
  String get subscribeNow => 'Subscribe Now';

  @override
  String get comingSoonPayment => 'Coming soon: You will be redirected to payment page';

  @override
  String get feature1 => 'Up to 5 users';

  @override
  String get feature2 => 'Leads & follow-ups management';

  @override
  String get feature3 => 'Basic reports';

  @override
  String get feature4 => 'Email support';

  @override
  String get feature5 => 'Unlimited users';

  @override
  String get feature6 => 'All Basic Plan features';

  @override
  String get feature7 => 'Reactivation of old data';

  @override
  String get feature8 => 'Advanced reports';

  @override
  String get feature9 => 'Priority support';

  @override
  String get feature10 => 'All Professional Plan features';

  @override
  String get feature11 => 'Full customization based on your needs';

  @override
  String get feature12 => 'Dedicated account manager';

  @override
  String get feature13 => 'Team training';

  @override
  String get teamManagementTitle => 'Team Management';

  @override
  String get addNewMember => 'Add New Member';

  @override
  String get temporaryPassword => 'Temporary Password';

  @override
  String get role => 'Role';

  @override
  String get salesRole => 'Sales';

  @override
  String get adminRole => 'Admin';

  @override
  String get addMemberButton => 'Add Member';

  @override
  String get fillAllFields => 'Please fill all fields';

  @override
  String get memberAddedSuccess => 'Member added successfully!';

  @override
  String responseError(Object error) {
    return 'Response error: $error';
  }

  @override
  String get superAdmin => 'Super Admin';

  @override
  String get companyData => 'Company Data';

  @override
  String get companyName => 'Company Name';

  @override
  String get saveCompanyName => 'Save Company Name';

  @override
  String get language => 'Language';

  @override
  String get chooseLanguage => 'Choose Language';

  @override
  String get personalData => 'Personal Data';

  @override
  String get newPassword => 'New Password';

  @override
  String get changePassword => 'Change Password';

  @override
  String get exportData => 'Export Data';

  @override
  String get exportDescription => 'You can download all customer data as an Excel (CSV) file.';

  @override
  String get exportToCsv => 'Export to CSV';

  @override
  String get companyNameUpdated => 'Company name updated!';

  @override
  String get passwordChanged => 'Password changed successfully!';

  @override
  String get exportSuccess => 'Data exported successfully!';

  @override
  String get changeLanguageTooltip => 'Change Language';

  @override
  String get arabic => 'العربية';

  @override
  String get english => 'English';
}
