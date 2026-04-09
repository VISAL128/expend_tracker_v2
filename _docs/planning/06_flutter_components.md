# 06 — Flutter Components

## 🧱 Reusable Widget Library

All widgets live in `lib/widgets/`. Import and reuse across all screens.

---

## 📦 Common Widgets

### `AppButton`
```dart
// widgets/common/app_button.dart

class AppButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  final bool isLoading;
  final Color? color;
  final bool outlined;

  const AppButton({
    required this.label,
    required this.onTap,
    this.isLoading = false,
    this.color,
    this.outlined = false,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: outlined
        ? OutlinedButton(onPressed: onTap, child: _label())
        : ElevatedButton(onPressed: isLoading ? null : onTap, child: _label()),
    );
  }

  Widget _label() => isLoading
    ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
    : Text(label);
}
```

---

### `AppTextField`
```dart
// widgets/common/app_text_field.dart

class AppTextField extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final TextInputType keyboardType;
  final String? Function(String?)? validator;
  final Widget? prefix;
  final Widget? suffix;
  final bool obscureText;

  const AppTextField({
    required this.label,
    required this.controller,
    this.keyboardType = TextInputType.text,
    this.validator,
    this.prefix,
    this.suffix,
    this.obscureText = false,
  });

  @override
  Widget build(BuildContext context) => TextFormField(
    controller: controller,
    keyboardType: keyboardType,
    obscureText: obscureText,
    validator: validator,
    decoration: InputDecoration(
      labelText: label,
      prefixIcon: prefix,
      suffixIcon: suffix,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
    ),
  );
}
```

---

### `AppEmptyState`
```dart
// widgets/common/app_empty_state.dart

class AppEmptyState extends StatelessWidget {
  final String message;
  final String emoji;

  const AppEmptyState({required this.message, this.emoji = '📭'});

  @override
  Widget build(BuildContext context) => Center(
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(emoji, style: const TextStyle(fontSize: 48)),
        const SizedBox(height: 12),
        Text(message, style: Theme.of(context).textTheme.bodyMedium),
      ],
    ),
  );
}
```

---

### `ConfirmDialog`
```dart
// widgets/common/confirm_dialog.dart

Future<bool> showConfirmDialog(BuildContext context, String message) async {
  return await showDialog<bool>(
    context: context,
    builder: (_) => AlertDialog(
      title: Text(AppStrings.confirmDelete),
      content: Text(message),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context, false), child: Text(AppStrings.no)),
        ElevatedButton(onPressed: () => Navigator.pop(context, true), child: Text(AppStrings.yes)),
      ],
    ),
  ) ?? false;
}
```

---

## 💳 Card Widgets

### `BalanceCard`
```dart
// widgets/cards/balance_card.dart
// Shows: Balance, Income, Expense in a gradient card
```

### `TransactionTile`
```dart
// widgets/cards/transaction_tile.dart
// Shows: category icon, name, amount, date in a list tile
// Supports swipe-to-delete
```

### `DebtCard`
```dart
// widgets/cards/debt_card.dart
// Shows: person name, amount, due date, I Owe vs They Owe badge
// Overdue highlighted in red
```

### `BudgetProgressCard`
```dart
// widgets/cards/budget_progress_card.dart
// Shows: category, animated linear progress bar, amount used/limit
```

### `InsightCard`
```dart
// widgets/cards/insight_card.dart
// Shows: lightbulb icon + insight message
```

---

## 📊 Chart Widgets

### `CategoryPieChart`
```dart
// widgets/charts/category_pie_chart.dart
// Uses fl_chart PieChart
// Shows spending % per category with legend
```

### `MonthlyBarChart`
```dart
// widgets/charts/monthly_bar_chart.dart
// Uses fl_chart BarChart
// Shows income vs expense bars for last 6 months
```

---

## 🎬 Animation Widgets

### `FadeSlideIn`
```dart
// widgets/animations/fade_slide_in.dart

class FadeSlideIn extends StatelessWidget {
  final Widget child;
  final Duration delay;

  const FadeSlideIn({required this.child, this.delay = Duration.zero});

  @override
  Widget build(BuildContext context) => child
    .animate(delay: delay)
    .fadeIn(duration: 400.ms)
    .slideY(begin: 0.2, end: 0, duration: 400.ms, curve: Curves.easeOut);
}
```

### `StaggeredList`
```dart
// widgets/animations/staggered_list.dart
// Wraps a ListView.builder with staggered FadeSlideIn per item
// delay = index * 60ms

class StaggeredList extends StatelessWidget {
  final int itemCount;
  final Widget Function(BuildContext, int) itemBuilder;

  const StaggeredList({required this.itemCount, required this.itemBuilder});

  @override
  Widget build(BuildContext context) => ListView.builder(
    itemCount: itemCount,
    itemBuilder: (ctx, i) => FadeSlideIn(
      delay: Duration(milliseconds: i * 60),
      child: itemBuilder(ctx, i),
    ),
  );
}
```

---

## 🔢 Category Selector Widget

```dart
// widgets/common/category_selector.dart
// Horizontal scrollable row of category chips
// Highlights selected category
// Uses CategoryModel.icon + nameKh

class CategorySelector extends StatelessWidget {
  final List<CategoryModel> categories;
  final String? selectedId;
  final ValueChanged<String> onSelect;

  ...
}
```

---

## 💱 Amount Input Widget

```dart
// widgets/common/amount_input.dart
// Large font amount input
// Currency toggle button ($ / ៛)
// Formats number with commas as user types
```

---

## 📋 Widget Usage Map

| Screen | Widgets Used |
|---|---|
| Dashboard | `BalanceCard`, `StaggeredList`, `TransactionTile`, `InsightCard` |
| Add Transaction | `AmountInput`, `CategorySelector`, `AppTextField`, `AppButton` |
| History | `StaggeredList`, `TransactionTile`, `AppEmptyState` |
| Debt | `StaggeredList`, `DebtCard`, `AppEmptyState` |
| Budget | `BudgetProgressCard`, `StaggeredList` |
| Reports | `CategoryPieChart`, `MonthlyBarChart` |
| Settings | `AppButton`, toggle switches |
