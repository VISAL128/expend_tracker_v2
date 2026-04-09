# SKILL — Flutter Screen Template Pattern
# Finance App KH | Screen Structure

---

## 🎯 Purpose
When asked to build any screen, ALWAYS follow this exact structure.
Every screen in this app must be consistent, clean, and Khmer-first.

---

## 📐 Standard Screen Template

```dart
// screens/{feature}/{name}_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';

import '../../providers/{feature}_provider.dart';
import '../../core/constants/app_strings.dart';
import '../../core/constants/app_colors.dart';
import '../../widgets/common/app_empty_state.dart';
import '../../widgets/animations/fade_slide_in.dart';

class {Name}Screen extends StatefulWidget {
  const {Name}Screen({super.key});

  @override
  State<{Name}Screen> createState() => _{Name}ScreenState();
}

class _{Name}ScreenState extends State<{Name}Screen> {

  // ── Lifecycle ────────────────────────────────────
  @override
  void initState() {
    super.initState();
    // Load data after first frame
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadData());
  }

  Future<void> _loadData() async {
    // Example: context.read<{Feature}Provider>().fetchAll(userId);
  }

  // ── Actions ──────────────────────────────────────
  // Add action methods here (no logic in build())

  // ── Build ────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: _buildAppBar(),
      body: _buildBody(),
      floatingActionButton: _buildFAB(), // null if not needed
    );
  }

  // ── AppBar ───────────────────────────────────────
  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      title: Text(AppStrings.{screenTitle}),
      actions: [
        // optional action buttons
      ],
    );
  }

  // ── Body ─────────────────────────────────────────
  Widget _buildBody() {
    return Consumer<{Feature}Provider>(
      builder: (context, provider, _) {
        if (provider.isLoading) return _buildLoading();
        if (provider.error != null) return _buildError(provider.error!);
        if (provider.{items}.isEmpty) return _buildEmpty();
        return _buildList(provider.{items});
      },
    );
  }

  Widget _buildLoading() => const Center(
    child: CircularProgressIndicator(),
  );

  Widget _buildError(String error) => Center(
    child: Text(error, style: const TextStyle(color: AppColors.expense)),
  );

  Widget _buildEmpty() => const AppEmptyState(
    message: AppStrings.no{Items},
    emoji: '📭',
  );

  Widget _buildList(List<dynamic> items) => ListView.builder(
    padding: const EdgeInsets.all(16),
    itemCount: items.length,
    itemBuilder: (_, i) => FadeSlideIn(
      delay: Duration(milliseconds: i * 60),
      child: _buildItem(items[i]),
    ),
  );

  Widget _buildItem(dynamic item) {
    // Return a card/tile for each item
    return const SizedBox();
  }

  // ── FAB ──────────────────────────────────────────
  Widget? _buildFAB() => FloatingActionButton(
    onPressed: () => context.push('/{feature}/add'),
    backgroundColor: AppColors.primary,
    child: const Icon(Icons.add, color: Colors.white),
  );
}
```

---

## ✅ Rules Claude MUST Follow

### Structure Rules:
1. **Always** use `StatefulWidget` — even if currently stateless (may need state later)
2. **Always** load data in `initState` via `addPostFrameCallback`
3. **Always** split build into private methods: `_buildAppBar()`, `_buildBody()`, `_buildList()`, `_buildItem()`, `_buildEmpty()`, `_buildLoading()`, `_buildError()`
4. **Never** write logic directly inside `build()` method
5. **Always** use `Consumer<Provider>` inside body — not `context.watch` at top level
6. **Always** handle 3 states: loading, error, empty

### UI Rules:
7. **Always** use `AppStrings` for all text — never hardcode strings
8. **Always** use `AppColors` for all colors — never hardcode hex
9. **Always** wrap list items in `FadeSlideIn` with staggered delay
10. **Always** use Khmer text for labels, titles, empty states
11. **Always** add padding: `EdgeInsets.all(16)` for list, `EdgeInsets.symmetric(horizontal: 16)` for content

### Navigation Rules:
12. **Always** use `context.push()` for forward navigation
13. **Always** use `context.pop()` to go back — never `Navigator.pop()`
14. **Always** use `context.go()` for tab switching

---

## 📋 Screen-Specific Rules

### Dashboard Screen:
- Must NOT use AppBar (full custom header with gradient BalanceCard)
- Uses `SafeArea` at top
- Shows: BalanceCard → Income/Expense row → Recent Transactions (max 5)
- Has quick action buttons: Add Expense, Add Income, Add Debt

### Add/Edit Screens (Form Screens):
```dart
// Form screens use this structure instead:
class AddTransactionScreen extends StatefulWidget { ... }

class _AddTransactionScreenState extends State<AddTransactionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  // ... other controllers

  @override
  void dispose() {
    _amountController.dispose();
    // ... dispose all controllers
    super.dispose();
  }

  Future<void> _onSave() async {
    if (!_formKey.currentState!.validate()) return;
    // call provider
    // if success: context.pop()
    // if error: show SnackBar
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(AppStrings.addExpense)),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              // form fields
              const SizedBox(height: 24),
              AppButton(label: AppStrings.save, onTap: _onSave),
            ],
          ),
        ),
      ),
    );
  }
}
```

### List Screens (History, Debt, Bills):
- Always show filter chips at top
- Always show total summary at top
- Always use `StaggeredList` for animated items
- Always support swipe-to-delete with `Dismissible`

### Report Screen:
- Uses `DefaultTabController` with 2 tabs: Chart | Summary
- Month selector at top
- No FAB needed

---

## 📁 File Naming Convention

| Screen | File |
|---|---|
| Dashboard | `screens/dashboard/dashboard_screen.dart` |
| Add Transaction | `screens/transaction/add_transaction_screen.dart` |
| Transaction History | `screens/transaction/history_screen.dart` |
| Debt List | `screens/debt/debt_screen.dart` |
| Add Debt | `screens/debt/add_debt_screen.dart` |
| Budget | `screens/budget/budget_screen.dart` |
| Reports | `screens/reports/reports_screen.dart` |
| Settings | `screens/settings/settings_screen.dart` |

---

## 📖 How Claude Should Use This SKILL

When user says: *"Build the DebtScreen"*
→ Claude reads this SKILL
→ Follows StatefulWidget template
→ Uses Consumer<DebtProvider>
→ Handles loading/error/empty/list states
→ Uses AppStrings, AppColors
→ Wraps items in FadeSlideIn
→ Returns complete ready-to-use Dart file
