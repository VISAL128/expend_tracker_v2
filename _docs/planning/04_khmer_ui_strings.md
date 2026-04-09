# 04 — Khmer UI Strings

## 📝 app_strings.dart

```dart
// core/constants/app_strings.dart

class AppStrings {
  // ── App ──────────────────────────────────────────
  static const appName        = 'គ្រប់គ្រងហិរញ្ញវត្ថុ';
  static const appNameEn      = 'Finance Manager';

  // ── Auth ─────────────────────────────────────────
  static const login          = 'ចូលគណនី';
  static const register       = 'បង្កើតគណនី';
  static const logout         = 'ចាកចេញ';
  static const email          = 'អ៊ីមែល';
  static const password       = 'ពាក្យសម្ងាត់';
  static const forgotPassword = 'ភ្លេចពាក្យសម្ងាត់?';
  static const loginWithGoogle= 'ចូលតាម Google';
  static const noAccount      = 'មិនមានគណនី?';
  static const hasAccount     = 'មានគណនីរួចហើយ?';

  // ── Dashboard ────────────────────────────────────
  static const balance        = 'សមតុល្យ';
  static const totalIncome    = 'ចំណូលសរុប';
  static const totalExpense   = 'ចំណាយសរុប';
  static const todaySummary   = 'សង្ខេបថ្ងៃនេះ';
  static const recentTxn      = 'ប្រតិបត្តិការថ្មីៗ';

  // ── Transactions ─────────────────────────────────
  static const addExpense     = 'បន្ថែមចំណាយ';
  static const addIncome      = 'បន្ថែមចំណូល';
  static const expense        = 'ចំណាយ';
  static const income         = 'ចំណូល';
  static const amount         = 'ចំនួនទឹកប្រាក់';
  static const category       = 'ប្រភេទ';
  static const note           = 'កំណត់ចំណាំ';
  static const date           = 'កាលបរិច្ឆេទ';
  static const save           = 'រក្សាទុក';
  static const cancel         = 'បោះបង់';
  static const edit           = 'កែប្រែ';
  static const delete         = 'លុប';
  static const history        = 'ប្រវត្តិ';
  static const allTransactions= 'ប្រតិបត្តិការទាំងអស់';
  static const noTransactions = 'មិនទាន់មានប្រតិបត្តិការ';

  // ── Filter ───────────────────────────────────────
  static const filterToday    = 'ថ្ងៃនេះ';
  static const filterWeek     = 'សប្តាហ៍នេះ';
  static const filterMonth    = 'ខែនេះ';
  static const filterAll      = 'ទាំងអស់';
  static const search         = 'ស្វែងរក';

  // ── Debt ─────────────────────────────────────────
  static const debt           = 'បំណុល';
  static const addDebt        = 'បន្ថែមបំណុល';
  static const iOwe           = 'ខ្ញុំជំពាក់';
  static const theyOwe        = 'គេជំពាក់ខ្ញុំ';
  static const personName     = 'ឈ្មោះ';
  static const dueDate        = 'កាលបរិច្ឆេទផុតកំណត់';
  static const markAsPaid     = 'សម្គាល់ថាបានសង';
  static const paid           = 'បានសង';
  static const unpaid         = 'មិនទាន់សង';
  static const noDebts        = 'មិនទាន់មានបំណុល';

  // ── Budget ───────────────────────────────────────
  static const budget         = 'ថវិកា';
  static const setBudget      = 'កំណត់ថវិកា';
  static const monthlyBudget  = 'ថវិការប្រចាំខែ';
  static const budgetLimit    = 'កំណត់上限';
  static const budgetUsed     = 'បានប្រើ';
  static const budgetRemaining= 'នៅសល់';
  static const budgetExceeded = 'លើសថវិកា!';

  // ── Bills ────────────────────────────────────────
  static const bills          = 'វិក្កយបត្រ';
  static const addBill        = 'បន្ថែមវិក្កយបត្រ';
  static const billTitle      = 'ចំណងជើង';
  static const remindBefore   = 'រំឮកមុន (ថ្ងៃ)';
  static const noBills        = 'មិនទាន់មានវិក្កយបត្រ';

  // ── Reports ──────────────────────────────────────
  static const reports        = 'របាយការណ៍';
  static const monthlySummary = 'សង្ខេបប្រចាំខែ';
  static const categoryBreakdown = 'តាមប្រភេទ';
  static const spendingTrend  = 'និន្នាការចំណាយ';

  // ── Categories ───────────────────────────────────
  static const categories     = 'ប្រភេទ';
  static const addCategory    = 'បន្ថែមប្រភេទ';
  static const food           = 'អាហារ';
  static const transport      = 'ដឹកជញ្ជូន';
  static const rent           = 'ផ្ទះជួល';
  static const entertainment  = 'កម្សាន្ត';
  static const utilities      = 'ទឹក/ភ្លើង';
  static const health         = 'សុខភាព';
  static const education      = 'ការអប់រំ';
  static const salary         = 'ប្រាក់ខែ';

  // ── Currency ─────────────────────────────────────
  static const currency       = 'រូបិយប័ណ្ណ';
  static const usd            = 'ដុល្លារ ($)';
  static const khr            = 'រៀល (៛)';
  static const exchangeRate   = 'អត្រាប្តូរប្រាក់';
  static const rateExample    = '\$1 = 4,000 ៛';

  // ── Settings ─────────────────────────────────────
  static const settings       = 'ការកំណត់';
  static const language       = 'ភាសា';
  static const darkMode       = 'របៀបងងឹត';
  static const pinLock        = 'ចាក់សោ PIN';
  static const setPIN         = 'កំណត់ PIN';
  static const changePIN      = 'ផ្លាស់ប្តូរ PIN';
  static const enterPIN       = 'បញ្ចូល PIN';
  static const backup         = 'បម្រុងទុក';
  static const restore        = 'ស្តារឡើងវិញ';

  // ── Notifications ────────────────────────────────
  static const reminder       = 'រំឮក';
  static const debtReminder   = 'រំឮកបំណុល';
  static const billReminder   = 'រំឮកវិក្កយបត្រ';

  // ── Validation ───────────────────────────────────
  static const required       = 'សូមបំពេញព័ត៌មាននេះ';
  static const invalidAmount  = 'ចំនួនទឹកប្រាក់មិនត្រឹមត្រូវ';
  static const invalidEmail   = 'អ៊ីមែលមិនត្រឹមត្រូវ';
  static const shortPassword  = 'ពាក្យសម្ងាត់យ៉ាងតិច 6 តួ';

  // ── Confirm Dialogs ──────────────────────────────
  static const confirmDelete  = 'តើអ្នកចង់លុបមែនទេ?';
  static const confirmPaid    = 'សម្គាល់ថាបានសងហើយ?';
  static const yes            = 'បាទ/ចាស';
  static const no             = 'ទេ';

  // ── AI Insight ───────────────────────────────────
  static const insight        = 'ការវិភាគ';
  static const insightFood    = 'អ្នកចំណាយច្រើនលើអាហារ';
  static const insightSaving  = 'ការសន្សំរបស់អ្នកថយចុះ';
  static const insightGood    = 'អ្នកគ្រប់គ្រងប្រាក់បានល្អ!';
}
```

---

## 💱 Currency Formatting

```dart
// core/utils/currency_formatter.dart

import 'package:intl/intl.dart';

class CurrencyFormatter {
  static const double defaultRate = 4000;

  static String formatUSD(double amount) {
    return NumberFormat.currency(symbol: '\$', decimalDigits: 2).format(amount);
  }

  static String formatKHR(double amount) {
    return NumberFormat.currency(symbol: '៛', decimalDigits: 0).format(amount);
  }

  static String format(double amount, Currency currency) {
    return currency == Currency.usd
        ? formatUSD(amount)
        : formatKHR(amount);
  }

  static double convertToKHR(double usd, double rate) => usd * rate;
  static double convertToUSD(double khr, double rate) => khr / rate;
}
```

---

## 📅 Date Formatting (Khmer)

```dart
// core/utils/date_formatter.dart

import 'package:intl/intl.dart';

class DateFormatter {
  // Example: ២០ មករា ២០២៥
  static String formatKhmer(DateTime date) {
    return DateFormat('dd MMMM yyyy', 'km').format(date);
  }

  // Example: 20 Jan 2025
  static String formatShort(DateTime date) {
    return DateFormat('dd MMM yyyy').format(date);
  }

  // Example: Today, Yesterday, or date
  static String formatRelative(DateTime date) {
    final now = DateTime.now();
    final diff = now.difference(date).inDays;
    if (diff == 0) return AppStrings.filterToday;
    if (diff == 1) return 'ម្សិលមិញ';
    return formatShort(date);
  }
}
```
