// core/localization/app_localizations.dart
//
// Static-singleton + Flutter LocalizationsDelegate approach.
// • AppStrings delegates every getter here via _t(km, en).
// • LocaleProvider calls AppLocalizations.setLocale() and notifies listeners.
// • MaterialApp rebuilds with the new locale → all widgets re-read AppStrings.

import 'package:flutter/material.dart';

// ─────────────────────────────────────────────────────────────────────────────
// String maps
// ─────────────────────────────────────────────────────────────────────────────

const Map<String, String> _km = {
  // App
  'appName': 'គ្រប់គ្រងហិរញ្ញវត្ថុ',
  'appNameEn': 'Finance KH',

  // Auth
  'login': 'ចូលគណនី',
  'logout': 'ចាកចេញ',
  'register': 'បង្កើតគណនី',
  'email': 'អ៊ីមែល',
  'password': 'ពាក្យសម្ងាត់',
  'forgotPassword': 'ភ្លេចពាក្យសម្ងាត់?',
  'loginWithGoogle': 'ចូលដោយ Google',
  'noAccount': 'មិនទាន់មានគណនី?',
  'alreadyHaveAccount': 'មានគណនីហើយ?',
  'hasAccount': 'មានគណនីរួចហើយ?',
  'confirmPassword': 'បញ្ជាក់ពាក្យសម្ងាត់',
  'passwordMismatch': 'ពាក្យសម្ងាត់មិនត្រូវគ្នា',
  'orDivider': 'ឬ',
  'pin': 'លេខកូដ PIN',
  'enterPin': 'បញ្ចូល PIN',

  // Navigation
  'navDashboard': 'ដើម',
  'navTransactions': 'ប្រវត្តិ',
  'navDebt': 'បំណុល',
  'navBudget': 'ថវិកា',
  'navReports': 'របាយ',
  'navBills': 'វិក្កយបត្រ',
  'navSettings': 'ការកំណត់',

  // Dashboard
  'totalBalance': 'សមតុល្យសរុប',
  'totalIncome': 'ចំណូលសរុប',
  'totalExpense': 'ចំណាយសរុប',
  'recentTransactions': 'ប្រតិបត្តិការថ្មីៗ',
  'viewAll': 'មើលទាំងអស់',
  'thisMonth': 'ខែនេះ',
  'welcomeBack': 'សូមស្វាគមន៍វិញ',

  // Transactions
  'income': 'ចំណូល',
  'expense': 'ចំណាយ',
  'addTransaction': 'បន្ថែមប្រតិបត្តិការ',
  'editTransaction': 'កែប្រែប្រតិបត្តិការ',
  'deleteTransaction': 'លុបប្រតិបត្តិការ',
  'amount': 'ចំនួនទឹកប្រាក់',
  'category': 'ប្រភេទ',
  'note': 'កំណត់ចំណាំ',
  'date': 'កាលបរិច្ឆេទ',
  'noTransactions': 'មិនទាន់មានប្រតិបត្តិការ',
  'allTransactions': 'ប្រតិបត្តិការទាំងអស់',
  'addExpense': 'បន្ថែមចំណាយ',
  'addIncome': 'បន្ថែមចំណូល',

  // Debt
  'debt': 'បំណុល',
  'lend': 'ខ្ចីទៅ',
  'borrow': 'ខ្ចីមក',
  'addDebt': 'បន្ថែមបំណុល',
  'editDebt': 'កែប្រែបំណុល',
  'markAsPaid': 'គិតថាបានបង់',
  'dueDate': 'ថ្ងៃផុតកំណត់',
  'personName': 'ឈ្មោះ',
  'noDebts': 'មិនទាន់មានបំណុល',
  'iOwe': 'ខ្ញុំជំពាក់',
  'theyOwe': 'គេជំពាក់ខ្ញុំ',
  'paid': 'បានសង',
  'unpaid': 'មិនទាន់សង',
  'confirmPaid': 'សម្គាល់ថាបានសងហើយ?',

  // Budget
  'budget': 'ថវិកា',
  'addBudget': 'កំណត់ថវិកា',
  'setBudget': 'កំណត់ថវិកា',
  'budgetLimit': 'ដែនកំណត់ថវិកា',
  'spent': 'បានចំណាយ',
  'remaining': 'នៅសល់',
  'noBudgets': 'មិនទាន់មានថវិកា',
  'monthlyBudget': 'ថវិការប្រចាំខែ',
  'budgetUsed': 'បានប្រើ',
  'budgetRemaining': 'នៅសល់',
  'budgetExceeded': 'លើសថវិកា!',
  'overall': 'ទូទៅ',

  // Bills
  'bills': 'វិក្កយបត្រ',
  'addBill': 'បន្ថែមវិក្កយបត្រ',
  'billTitle': 'ចំណងជើង',
  'remindBefore': 'រំឭកមុន',
  'upcoming': 'ខាងមុខ',
  'overdue': 'ហួសកំណត់',
  'noBills': 'មិនទាន់មានវិក្កយបត្រ',
  'markAsPaidBill': 'គិតថាបានបង់',
  'remindBeforeDays': 'ថ្ងៃ',
  'billOverdue': 'ហួសកំណត់',
  'billUpcoming': 'ជិតដល់',
  'billPaid': 'បានបង់',

  // Reports
  'reports': 'របាយការណ៍',
  'monthlySummary': 'សង្ខេបប្រចាំខែ',
  'categoryBreakdown': 'តាមប្រភេទ',
  'spendingTrend': 'និន្នាការចំណាយ',
  'chartTab': 'ក្រាហ្វ',
  'summaryTab': 'សង្ខេប',
  'noDataForPeriod': 'គ្មានទិន្នន័យសម្រាប់ខែនេះ',

  // Categories
  'catFood': 'អាហារ',
  'catTransport': 'ការធ្វើដំណើរ',
  'catShopping': 'ការទិញឥវ៉ាន់',
  'catHealth': 'សុខភាព',
  'catEntertainment': 'កម្សាន្ត',
  'catUtilities': 'សេវាសាធារណៈ',
  'catEducation': 'ការអប់រំ',
  'catOther': 'ផ្សេងៗ',
  'catSalary': 'ប្រាក់ខែ',
  'catBusiness': 'អាជីវកម្ម',
  'catInvestment': 'វិនិយោគ',
  'catGift': 'អំណោយ',

  // Settings
  'settings': 'ការកំណត់',
  'language': 'ភាសា',
  'currency': 'រូបិយប័ណ្ណ',
  'theme': 'រូបលក្ខណៈ',
  'darkMode': 'របៀបងងឹត',
  'lightMode': 'របៀបភ្លឺ',
  'lightModeStr': 'របៀបភ្លឺ',
  'notifications': 'ការជូនដំណឹង',
  'profile': 'ប្រវត្តិរូប',
  'changePin': 'ផ្លាស់ប្ដូរ PIN',
  'exchangeRate': 'អត្រាប្តូរប្រាក់',
  'rateExample': '\$1 = 4,000 ៛',

  // PIN
  'pinLock': 'ចាក់សោ PIN',
  'setPIN': 'កំណត់ PIN',
  'changePIN': 'ផ្លាស់ប្ដូរ PIN',
  'enterPIN': 'បញ្ចូល PIN',
  'confirmPIN': 'បញ្ជាក់ PIN',
  'pinMismatch': 'PIN មិនត្រូវគ្នា',
  'pinSaved': 'PIN បានរក្សាទុក',

  // Common actions
  'save': 'រក្សាទុក',
  'cancel': 'បោះបង់',
  'confirm': 'បញ្ជាក់',
  'delete': 'លុប',
  'edit': 'កែប្រែ',
  'add': 'បន្ថែម',
  'close': 'បិទ',
  'back': 'ត្រឡប់',
  'next': 'បន្ទាប់',
  'done': 'រួចរាល់',
  'loading': 'កំពុងទាញ...',
  'error': 'មានបញ្ហា',
  'success': 'ជោគជ័យ',
  'retry': 'ព្យាយាមម្ដងទៀត',
  'noData': 'គ្មានទិន្នន័យ',

  // Validation
  'fieldRequired': 'សូមបំពេញព័ត៌មាននេះ',
  'invalidEmail': 'អ៊ីមែលមិនត្រឹមត្រូវ',
  'passwordTooShort': 'ពាក្យសម្ងាត់ត្រូវមានយ៉ាងតិច ៦ តួអក្សរ',
  'invalidAmount': 'ចំនួនទឹកប្រាក់មិនត្រឹមត្រូវ',

  // Filters
  'filterToday': 'ថ្ងៃនេះ',
  'filterWeek': 'សប្តាហ៍នេះ',
  'filterMonth': 'ខែនេះ',
  'filterAll': 'ទាំងអស់',
  'search': 'ស្វែងរក',

  // Insights
  'insight': 'ការវិភាគ',
  'insightFood': 'អ្នកចំណាយច្រើនលើអាហារ',
  'insightSaving': 'ការសន្សំរបស់អ្នកថយចុះ',
  'insightGood': 'អ្នកគ្រប់គ្រងប្រាក់បានល្អ!',

  // Confirm dialogs
  'confirmDelete': 'តើអ្នកចង់លុបមែនទេ?',
  'confirmLogout': 'តើអ្នកចង់ចាកចេញ?',
  'yes': 'បាទ/ចាស',
  'no': 'ទេ',

  // Currency
  'khr': 'រៀល',
  'usd': 'ដុល្លារ',
  'currencySymbolKhr': '៛',
  'currencySymbolUsd': '\$',

  // Language picker
  'khmerLanguage': 'ភាសាខ្មែរ',
  'englishLanguage': 'English',
  'selectLanguage': 'ជ្រើសរើសភាសា',
  'khmer': 'ខ្មែរ',
  'english': 'English',
  'switchLanguage': 'ភាសា',

  // Theme & appearance
  'systemMode': 'ស្វ័យប្រវត្តិ',
  'customTheme': 'ពណ៌ផ្ទាល់ខ្លួន',
  'themeColor': 'ពណ៌ប្រធានបទ',
  'pickColor': 'ជ្រើសពណ៌',
  'appearance': 'រូបរាង',

  // Report periods
  'daily': 'ប្រចាំថ្ងៃ',
  'weekly': 'ប្រចាំសប្តាហ៍',
  'monthly': 'ប្រចាំខែ',
  'custom': 'កំណត់ពេល',
  'fromDate': 'ពី',
  'toDate': 'ដល់',
  'selectPeriod': 'ជ្រើសរើសពេលវេលា',

  // Detail sheet
  'transactionDetail': 'ព័ត៌មានប្រតិបត្តិការ',
  'debtDetail': 'ព័ត៌មានបំណុល',
};

const Map<String, String> _en = {
  // App
  'appName': 'Finance KH',
  'appNameEn': 'Finance KH',

  // Auth
  'login': 'Log In',
  'logout': 'Log Out',
  'register': 'Register',
  'email': 'Email',
  'password': 'Password',
  'forgotPassword': 'Forgot Password?',
  'loginWithGoogle': 'Continue with Google',
  'noAccount': 'Don\'t have an account?',
  'alreadyHaveAccount': 'Already have an account?',
  'hasAccount': 'Already have an account?',
  'confirmPassword': 'Confirm Password',
  'passwordMismatch': 'Passwords do not match',
  'orDivider': 'or',
  'pin': 'PIN Code',
  'enterPin': 'Enter PIN',

  // Navigation
  'navDashboard': 'Home',
  'navTransactions': 'History',
  'navDebt': 'Debt',
  'navBudget': 'Budget',
  'navReports': 'Reports',
  'navBills': 'Bills',
  'navSettings': 'Settings',

  // Dashboard
  'totalBalance': 'Total Balance',
  'totalIncome': 'Total Income',
  'totalExpense': 'Total Expense',
  'recentTransactions': 'Recent Transactions',
  'viewAll': 'View All',
  'thisMonth': 'This Month',
  'welcomeBack': 'Welcome Back',

  // Transactions
  'income': 'Income',
  'expense': 'Expense',
  'addTransaction': 'Add Transaction',
  'editTransaction': 'Edit Transaction',
  'deleteTransaction': 'Delete Transaction',
  'amount': 'Amount',
  'category': 'Category',
  'note': 'Note',
  'date': 'Date',
  'noTransactions': 'No transactions yet',
  'allTransactions': 'All Transactions',
  'addExpense': 'Add Expense',
  'addIncome': 'Add Income',

  // Debt
  'debt': 'Debt',
  'lend': 'I Lent',
  'borrow': 'I Borrowed',
  'addDebt': 'Add Debt',
  'editDebt': 'Edit Debt',
  'markAsPaid': 'Mark as Paid',
  'dueDate': 'Due Date',
  'personName': 'Name',
  'noDebts': 'No debts yet',
  'iOwe': 'I Owe',
  'theyOwe': 'They Owe Me',
  'paid': 'Paid',
  'unpaid': 'Unpaid',
  'confirmPaid': 'Mark as paid?',

  // Budget
  'budget': 'Budget',
  'addBudget': 'Set Budget',
  'setBudget': 'Set Budget',
  'budgetLimit': 'Budget Limit',
  'spent': 'Spent',
  'remaining': 'Remaining',
  'noBudgets': 'No budgets set',
  'monthlyBudget': 'Monthly Budget',
  'budgetUsed': 'Used',
  'budgetRemaining': 'Remaining',
  'budgetExceeded': 'Budget Exceeded!',
  'overall': 'Overall',

  // Bills
  'bills': 'Bills',
  'addBill': 'Add Bill',
  'billTitle': 'Title',
  'remindBefore': 'Remind Before',
  'upcoming': 'Upcoming',
  'overdue': 'Overdue',
  'noBills': 'No bills yet',
  'markAsPaidBill': 'Mark Paid',
  'remindBeforeDays': 'days',
  'billOverdue': 'Overdue',
  'billUpcoming': 'Upcoming',
  'billPaid': 'Paid',

  // Reports
  'reports': 'Reports',
  'monthlySummary': 'Monthly Summary',
  'categoryBreakdown': 'By Category',
  'spendingTrend': 'Spending Trend',
  'chartTab': 'Chart',
  'summaryTab': 'Summary',
  'noDataForPeriod': 'No data for this period',

  // Categories
  'catFood': 'Food',
  'catTransport': 'Transport',
  'catShopping': 'Shopping',
  'catHealth': 'Health',
  'catEntertainment': 'Entertainment',
  'catUtilities': 'Utilities',
  'catEducation': 'Education',
  'catOther': 'Other',
  'catSalary': 'Salary',
  'catBusiness': 'Business',
  'catInvestment': 'Investment',
  'catGift': 'Gift',

  // Settings
  'settings': 'Settings',
  'language': 'Language',
  'currency': 'Currency',
  'theme': 'Theme',
  'darkMode': 'Dark Mode',
  'lightMode': 'Light Mode',
  'lightModeStr': 'Light Mode',
  'notifications': 'Notifications',
  'profile': 'Profile',
  'changePin': 'Change PIN',
  'exchangeRate': 'Exchange Rate',
  'rateExample': '\$1 = 4,000 ៛',

  // PIN
  'pinLock': 'PIN Lock',
  'setPIN': 'Set PIN',
  'changePIN': 'Change PIN',
  'enterPIN': 'Enter PIN',
  'confirmPIN': 'Confirm PIN',
  'pinMismatch': 'PIN does not match',
  'pinSaved': 'PIN saved',

  // Common actions
  'save': 'Save',
  'cancel': 'Cancel',
  'confirm': 'Confirm',
  'delete': 'Delete',
  'edit': 'Edit',
  'add': 'Add',
  'close': 'Close',
  'back': 'Back',
  'next': 'Next',
  'done': 'Done',
  'loading': 'Loading...',
  'error': 'Error',
  'success': 'Success',
  'retry': 'Retry',
  'noData': 'No data',

  // Validation
  'fieldRequired': 'This field is required',
  'invalidEmail': 'Invalid email address',
  'passwordTooShort': 'Password must be at least 6 characters',
  'invalidAmount': 'Invalid amount',

  // Filters
  'filterToday': 'Today',
  'filterWeek': 'This Week',
  'filterMonth': 'This Month',
  'filterAll': 'All',
  'search': 'Search',

  // Insights
  'insight': 'Insights',
  'insightFood': 'You spend a lot on food',
  'insightSaving': 'Your savings are decreasing',
  'insightGood': 'You manage money well!',

  // Confirm dialogs
  'confirmDelete': 'Are you sure you want to delete?',
  'confirmLogout': 'Are you sure you want to log out?',
  'yes': 'Yes',
  'no': 'No',

  // Currency
  'khr': 'KHR',
  'usd': 'USD',
  'currencySymbolKhr': '៛',
  'currencySymbolUsd': '\$',

  // Language picker
  'khmerLanguage': 'ភាសាខ្មែរ',
  'englishLanguage': 'English',
  'selectLanguage': 'Select Language',
  'khmer': 'ខ្មែរ',
  'english': 'English',
  'switchLanguage': 'Language',

  // Theme & appearance
  'systemMode': 'System',
  'customTheme': 'Custom',
  'themeColor': 'Theme Color',
  'pickColor': 'Pick Color',
  'appearance': 'Appearance',

  // Report periods
  'daily': 'Daily',
  'weekly': 'Weekly',
  'monthly': 'Monthly',
  'custom': 'Custom',
  'fromDate': 'From',
  'toDate': 'To',
  'selectPeriod': 'Select Period',

  // Detail sheet
  'transactionDetail': 'Transaction Detail',
  'debtDetail': 'Debt Detail',
};

// ─────────────────────────────────────────────────────────────────────────────
// AppLocalizations
// ─────────────────────────────────────────────────────────────────────────────

class AppLocalizations {
  AppLocalizations._();

  // ── Static locale state ───────────────────────────────────────────────────
  static String _lang = 'km'; // 'km' | 'en'

  static bool get isKhmer => _lang == 'km';

  /// Called by LocaleProvider to switch language globally.
  static void setLocale(Locale locale) {
    _lang = locale.languageCode == 'en' ? 'en' : 'km';
  }

  /// Translate a key, returns km or en string.
  static String t(String key) {
    final map = isKhmer ? _km : _en;
    return map[key] ?? _km[key] ?? key;
  }

  // ── Supported locales ─────────────────────────────────────────────────────
  static const supportedLocales = [
    Locale('km', 'KH'),
    Locale('en', 'US'),
  ];

  // ── Delegate ──────────────────────────────────────────────────────────────
  static const delegate = _AppLocalizationsDelegate();
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) =>
      ['km', 'en'].contains(locale.languageCode);

  @override
  Future<AppLocalizations> load(Locale locale) async {
    AppLocalizations.setLocale(locale);
    return AppLocalizations._();
  }

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}
