// core/constants/app_strings.dart
//
// All getters delegate to AppLocalizations.t(key) so the app switches
// language at runtime simply by calling LocaleProvider.setLocale().

import '../localization/app_localizations.dart';

class AppStrings {
  AppStrings._();

  // ── App General ──────────────────────────────────────────────────────────
  static String get appName            => AppLocalizations.t('appName');
  static String get appNameEn          => AppLocalizations.t('appNameEn');

  // ── Auth ─────────────────────────────────────────────────────────────────
  static String get login              => AppLocalizations.t('login');
  static String get logout             => AppLocalizations.t('logout');
  static String get register           => AppLocalizations.t('register');
  static String get email              => AppLocalizations.t('email');
  static String get password           => AppLocalizations.t('password');
  static String get forgotPassword     => AppLocalizations.t('forgotPassword');
  static String get loginWithGoogle    => AppLocalizations.t('loginWithGoogle');
  static String get noAccount          => AppLocalizations.t('noAccount');
  static String get alreadyHaveAccount => AppLocalizations.t('alreadyHaveAccount');
  static String get hasAccount         => AppLocalizations.t('hasAccount');
  static String get confirmPassword    => AppLocalizations.t('confirmPassword');
  static String get passwordMismatch   => AppLocalizations.t('passwordMismatch');
  static String get orDivider          => AppLocalizations.t('orDivider');
  static String get pin                => AppLocalizations.t('pin');
  static String get enterPin           => AppLocalizations.t('enterPin');

  // ── Navigation ───────────────────────────────────────────────────────────
  static String get navDashboard       => AppLocalizations.t('navDashboard');
  static String get navTransactions    => AppLocalizations.t('navTransactions');
  static String get navDebt            => AppLocalizations.t('navDebt');
  static String get navBudget          => AppLocalizations.t('navBudget');
  static String get navReports         => AppLocalizations.t('navReports');
  static String get navBills           => AppLocalizations.t('navBills');
  static String get navSettings        => AppLocalizations.t('navSettings');
  static String get welcomeBack        => AppLocalizations.t('welcomeBack');

  // ── Dashboard ────────────────────────────────────────────────────────────
  static String get totalBalance       => AppLocalizations.t('totalBalance');
  static String get totalIncome        => AppLocalizations.t('totalIncome');
  static String get totalExpense       => AppLocalizations.t('totalExpense');
  static String get recentTransactions => AppLocalizations.t('recentTransactions');
  static String get viewAll            => AppLocalizations.t('viewAll');
  static String get thisMonth          => AppLocalizations.t('thisMonth');

  // ── Transactions ─────────────────────────────────────────────────────────
  static String get income             => AppLocalizations.t('income');
  static String get expense            => AppLocalizations.t('expense');
  static String get addTransaction     => AppLocalizations.t('addTransaction');
  static String get editTransaction    => AppLocalizations.t('editTransaction');
  static String get deleteTransaction  => AppLocalizations.t('deleteTransaction');
  static String get amount             => AppLocalizations.t('amount');
  static String get category           => AppLocalizations.t('category');
  static String get note               => AppLocalizations.t('note');
  static String get date               => AppLocalizations.t('date');
  static String get noTransactions     => AppLocalizations.t('noTransactions');
  static String get allTransactions    => AppLocalizations.t('allTransactions');

  // ── Debt ─────────────────────────────────────────────────────────────────
  static String get debt               => AppLocalizations.t('debt');
  static String get lend               => AppLocalizations.t('lend');
  static String get borrow             => AppLocalizations.t('borrow');
  static String get addDebt            => AppLocalizations.t('addDebt');
  static String get editDebt           => AppLocalizations.t('editDebt');
  static String get markAsPaid         => AppLocalizations.t('markAsPaid');
  static String get dueDate            => AppLocalizations.t('dueDate');
  static String get personName         => AppLocalizations.t('personName');
  static String get noDebts            => AppLocalizations.t('noDebts');

  // ── Budget ───────────────────────────────────────────────────────────────
  static String get budget             => AppLocalizations.t('budget');
  static String get addBudget          => AppLocalizations.t('addBudget');
  static String get budgetLimit        => AppLocalizations.t('budgetLimit');
  static String get spent              => AppLocalizations.t('spent');
  static String get remaining          => AppLocalizations.t('remaining');
  static String get noBudgets          => AppLocalizations.t('noBudgets');

  // ── Bills ────────────────────────────────────────────────────────────────
  static String get bills              => AppLocalizations.t('bills');
  static String get addBill            => AppLocalizations.t('addBill');
  static String get billTitle          => AppLocalizations.t('billTitle');
  static String get remindBefore       => AppLocalizations.t('remindBefore');
  static String get upcoming           => AppLocalizations.t('upcoming');
  static String get overdue            => AppLocalizations.t('overdue');
  static String get noBills            => AppLocalizations.t('noBills');

  // ── Categories ───────────────────────────────────────────────────────────
  static String get catFood            => AppLocalizations.t('catFood');
  static String get catTransport       => AppLocalizations.t('catTransport');
  static String get catShopping        => AppLocalizations.t('catShopping');
  static String get catHealth          => AppLocalizations.t('catHealth');
  static String get catEntertainment   => AppLocalizations.t('catEntertainment');
  static String get catUtilities       => AppLocalizations.t('catUtilities');
  static String get catEducation       => AppLocalizations.t('catEducation');
  static String get catOther           => AppLocalizations.t('catOther');
  static String get catSalary          => AppLocalizations.t('catSalary');
  static String get catBusiness        => AppLocalizations.t('catBusiness');
  static String get catInvestment      => AppLocalizations.t('catInvestment');
  static String get catGift            => AppLocalizations.t('catGift');

  // ── Settings ─────────────────────────────────────────────────────────────
  static String get settings           => AppLocalizations.t('settings');
  static String get language           => AppLocalizations.t('language');
  static String get currency           => AppLocalizations.t('currency');
  static String get theme              => AppLocalizations.t('theme');
  static String get darkMode           => AppLocalizations.t('darkMode');
  static String get lightMode          => AppLocalizations.t('lightMode');
  static String get notifications      => AppLocalizations.t('notifications');
  static String get profile            => AppLocalizations.t('profile');
  static String get changePin          => AppLocalizations.t('changePin');

  // ── Common Actions ───────────────────────────────────────────────────────
  static String get save               => AppLocalizations.t('save');
  static String get cancel             => AppLocalizations.t('cancel');
  static String get confirm            => AppLocalizations.t('confirm');
  static String get delete             => AppLocalizations.t('delete');
  static String get edit               => AppLocalizations.t('edit');
  static String get add                => AppLocalizations.t('add');
  static String get close              => AppLocalizations.t('close');
  static String get back               => AppLocalizations.t('back');
  static String get next               => AppLocalizations.t('next');
  static String get done               => AppLocalizations.t('done');
  static String get loading            => AppLocalizations.t('loading');
  static String get error              => AppLocalizations.t('error');
  static String get success            => AppLocalizations.t('success');
  static String get retry              => AppLocalizations.t('retry');
  static String get noData             => AppLocalizations.t('noData');

  // ── Validation ───────────────────────────────────────────────────────────
  static String get fieldRequired      => AppLocalizations.t('fieldRequired');
  static String get invalidEmail       => AppLocalizations.t('invalidEmail');
  static String get passwordTooShort   => AppLocalizations.t('passwordTooShort');
  static String get invalidAmount      => AppLocalizations.t('invalidAmount');

  // ── Filter Chips ─────────────────────────────────────────────────────────
  static String get filterToday        => AppLocalizations.t('filterToday');
  static String get filterWeek         => AppLocalizations.t('filterWeek');
  static String get filterMonth        => AppLocalizations.t('filterMonth');
  static String get filterAll          => AppLocalizations.t('filterAll');
  static String get search             => AppLocalizations.t('search');

  // ── Debt Extended ─────────────────────────────────────────────────────────
  static String get iOwe               => AppLocalizations.t('iOwe');
  static String get theyOwe            => AppLocalizations.t('theyOwe');
  static String get paid               => AppLocalizations.t('paid');
  static String get unpaid             => AppLocalizations.t('unpaid');
  static String get addExpense         => AppLocalizations.t('addExpense');
  static String get addIncome          => AppLocalizations.t('addIncome');
  static String get confirmPaid        => AppLocalizations.t('confirmPaid');

  // ── Budget Extended ───────────────────────────────────────────────────────
  static String get setBudget          => AppLocalizations.t('setBudget');
  static String get monthlyBudget      => AppLocalizations.t('monthlyBudget');
  static String get budgetUsed         => AppLocalizations.t('budgetUsed');
  static String get budgetRemaining    => AppLocalizations.t('budgetRemaining');
  static String get budgetExceeded     => AppLocalizations.t('budgetExceeded');
  static String get overall            => AppLocalizations.t('overall');

  // ── Reports ───────────────────────────────────────────────────────────────
  static String get reports            => AppLocalizations.t('reports');
  static String get monthlySummary     => AppLocalizations.t('monthlySummary');
  static String get categoryBreakdown  => AppLocalizations.t('categoryBreakdown');
  static String get spendingTrend      => AppLocalizations.t('spendingTrend');
  static String get chartTab           => AppLocalizations.t('chartTab');
  static String get summaryTab         => AppLocalizations.t('summaryTab');
  static String get noDataForPeriod    => AppLocalizations.t('noDataForPeriod');

  // ── Insights ──────────────────────────────────────────────────────────────
  static String get insight            => AppLocalizations.t('insight');
  static String get insightFood        => AppLocalizations.t('insightFood');
  static String get insightSaving      => AppLocalizations.t('insightSaving');
  static String get insightGood        => AppLocalizations.t('insightGood');

  // ── PIN ───────────────────────────────────────────────────────────────────
  static String get pinLock            => AppLocalizations.t('pinLock');
  static String get setPIN             => AppLocalizations.t('setPIN');
  static String get changePIN          => AppLocalizations.t('changePIN');
  static String get enterPIN           => AppLocalizations.t('enterPIN');
  static String get confirmPIN         => AppLocalizations.t('confirmPIN');
  static String get pinMismatch        => AppLocalizations.t('pinMismatch');
  static String get pinSaved           => AppLocalizations.t('pinSaved');

  // ── Exchange Rate ─────────────────────────────────────────────────────────
  static String get exchangeRate       => AppLocalizations.t('exchangeRate');
  static String get rateExample        => AppLocalizations.t('rateExample');

  // ── Bills Extended ────────────────────────────────────────────────────────
  static String get markAsPaidBill     => AppLocalizations.t('markAsPaidBill');
  static String get remindBeforeDays   => AppLocalizations.t('remindBeforeDays');
  static String get billOverdue        => AppLocalizations.t('billOverdue');
  static String get billUpcoming       => AppLocalizations.t('billUpcoming');
  static String get billPaid           => AppLocalizations.t('billPaid');

  // ── Confirm Dialogs ───────────────────────────────────────────────────────
  static String get confirmDelete      => AppLocalizations.t('confirmDelete');
  static String get yes                => AppLocalizations.t('yes');
  static String get no                 => AppLocalizations.t('no');

  // ── General ───────────────────────────────────────────────────────────────
  static String get lightModeStr       => AppLocalizations.t('lightModeStr');
  static String get confirmLogout      => AppLocalizations.t('confirmLogout');

  // ── Currency ─────────────────────────────────────────────────────────────
  static String get khr                => AppLocalizations.t('khr');
  static String get usd                => AppLocalizations.t('usd');
  static String get currencySymbolKhr  => AppLocalizations.t('currencySymbolKhr');
  static String get currencySymbolUsd  => AppLocalizations.t('currencySymbolUsd');

  // ── Language Switcher ─────────────────────────────────────────────────────
  static String get khmer              => AppLocalizations.t('khmer');
  static String get english            => AppLocalizations.t('english');
  static String get switchLanguage     => AppLocalizations.t('switchLanguage');

  // ── Theme & Appearance ────────────────────────────────────────────────────
  static String get systemMode         => AppLocalizations.t('systemMode');
  static String get customTheme        => AppLocalizations.t('customTheme');
  static String get themeColor         => AppLocalizations.t('themeColor');
  static String get pickColor          => AppLocalizations.t('pickColor');
  static String get appearance         => AppLocalizations.t('appearance');

  // ── Report Periods ────────────────────────────────────────────────────────
  static String get daily              => AppLocalizations.t('daily');
  static String get weekly             => AppLocalizations.t('weekly');
  static String get monthly            => AppLocalizations.t('monthly');
  static String get custom             => AppLocalizations.t('custom');
  static String get fromDate           => AppLocalizations.t('fromDate');
  static String get toDate             => AppLocalizations.t('toDate');
  static String get selectPeriod       => AppLocalizations.t('selectPeriod');

  // ── Detail Sheets ─────────────────────────────────────────────────────────
  static String get transactionDetail  => AppLocalizations.t('transactionDetail');
  static String get debtDetail         => AppLocalizations.t('debtDetail');
  static String get selectLanguage     => AppLocalizations.t('selectLanguage');
}
