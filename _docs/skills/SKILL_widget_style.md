# SKILL — Widget Style & Design System
# Finance App KH | UI Rules

---

## 🎯 Purpose
When building ANY widget or UI component for this app,
ALWAYS follow this design system. No exceptions.

---

## 🎨 Color Usage Rules

```dart
// ALWAYS import and use AppColors
import '../../core/constants/app_colors.dart';

// ✅ CORRECT
color: AppColors.primary
color: AppColors.income
color: AppColors.expense

// ❌ WRONG — never hardcode
color: Color(0xFFB5202E)
color: Colors.red
color: Colors.green
```

### Semantic Color Map:
| Use Case | Color |
|---|---|
| Primary actions, AppBar | `AppColors.primary` |
| Income amounts | `AppColors.income` |
| Expense amounts | `AppColors.expense` |
| I Owe debt | `AppColors.debtIOwe` |
| They Owe debt | `AppColors.debtTheyOwe` |
| Overdue items | `AppColors.expense` with 10% opacity background |
| Success state | `AppColors.income` |
| Dividers | `AppColors.divider` |
| Hint/secondary text | `AppColors.textSecondary` |

---

## 🔤 Typography Rules

```dart
// ALWAYS use AppTextStyles or Theme
import '../../core/theme/app_text_styles.dart';

// For Khmer labels, titles, buttons:
style: AppTextStyles.khmer(size: 14, weight: FontWeight.w600)

// For amounts, numbers, dates:
style: AppTextStyles.number(size: 20, weight: FontWeight.w700)

// For balance display:
style: AppTextStyles.balanceLarge(Colors.white)

// Via Theme (also acceptable):
style: Theme.of(context).textTheme.titleMedium
style: Theme.of(context).textTheme.bodySmall
```

### Font Size Scale:
| Use | Size |
|---|---|
| Balance / Hero amount | 32–36 |
| Card title amount | 20–24 |
| Section header | 16 |
| Body / list item label | 14 |
| Caption / hint | 12 |

---

## 📐 Spacing & Radius Rules

```dart
// ALWAYS use these values — never arbitrary numbers
// Spacing:
4.0   // xs — icon gaps, tiny padding
8.0   // sm — between small elements
16.0  // md — standard padding, card padding
24.0  // lg — between sections
32.0  // xl — large gaps
48.0  // xxl — hero sections

// Border Radius:
8.0   // small chips, tags
12.0  // text fields, small cards
16.0  // standard cards
24.0  // large cards, bottom sheets
100.0 // pills, avatars, FAB
```

---

## 🃏 Card Design Rules

```dart
// ✅ Standard card wrapper — always use this:
Container(
  margin: const EdgeInsets.only(bottom: 12),
  decoration: BoxDecoration(
    color: Theme.of(context).cardColor,
    borderRadius: BorderRadius.circular(16),
    boxShadow: [
      BoxShadow(
        color: Colors.black.withOpacity(0.04),
        blurRadius: 8,
        offset: const Offset(0, 2),
      ),
    ],
  ),
  child: Padding(
    padding: const EdgeInsets.all(16),
    child: ...,
  ),
)

// ✅ Gradient card (for BalanceCard only):
Container(
  decoration: BoxDecoration(
    gradient: AppColors.balanceGradient,
    borderRadius: BorderRadius.circular(24),
  ),
  ...
)
```

---

## 💳 BalanceCard Widget Spec

```dart
// widgets/cards/balance_card.dart

// Layout:
// ┌──────────────────────────────────────┐
// │  សមតុល្យសរុប              [Month ▾] │  ← Khmer label + month picker
// │                                      │
// │        $1,250.00                     │  ← large white number (count-up anim)
// │                                      │
// │  ↑ ចំណូល        ↓ ចំណាយ            │
// │  $2,000.00      $750.00              │
// └──────────────────────────────────────┘

// Rules:
// - Gradient background: AppColors.balanceGradient
// - All text: white
// - Balance uses count-up TweenAnimationBuilder
// - Income icon: Icons.arrow_upward (green tint)
// - Expense icon: Icons.arrow_downward (red tint)
// - BorderRadius: 24
// - Margin: horizontal 16, top 16
```

---

## 📋 TransactionTile Widget Spec

```dart
// widgets/cards/transaction_tile.dart

// Layout:
// ┌─────────────────────────────────────┐
// │  [🍚]  អាហារ              -$12.50  │
// │        កំណត់ចំណាំ...     20 មករា  │
// └─────────────────────────────────────┘

// Rules:
// - Category icon in colored circle (56x56, radius 14)
// - Category name: Khmer, size 14, weight 600
// - Note: secondary color, size 12, max 1 line
// - Amount: income = AppColors.income, expense = AppColors.expense
// - Date: secondary color, size 12
// - Support Dismissible for swipe-to-delete
// - onTap → navigate to detail screen
```

---

## 💰 DebtCard Widget Spec

```dart
// widgets/cards/debt_card.dart

// Layout:
// ┌─────────────────────────────────────┐
// │  [👤] សុខា           ខ្ញុំជំពាក់  │  ← badge: red=iOwe, blue=theyOwe
// │       $500.00                       │
// │       ផុតកំណត់: ២០ មករា  [សង]    │  ← due date + pay button
// └─────────────────────────────────────┘

// Rules:
// - iOwe badge: AppColors.debtIOwe background
// - theyOwe badge: AppColors.debtTheyOwe background
// - Overdue: red border + light red background
// - Mark paid button: small outlined button
// - Paid items: show with strikethrough + 50% opacity
```

---

## 📊 BudgetProgressCard Widget Spec

```dart
// widgets/cards/budget_progress_card.dart

// Layout:
// ┌─────────────────────────────────────┐
// │  [🍚] អាហារ              $300/$500 │
// │  ██████████░░░░░░░░░  60%          │
// └─────────────────────────────────────┘

// Rules:
// - Progress bar: animated with TweenAnimationBuilder
// - Under 80%: AppColors.primary color
// - 80–99%: Colors.orange
// - 100%+: AppColors.expense (red) + show warning icon
// - Percentage text right-aligned
```

---

## 🏷️ Filter Chip Row Rules

```dart
// Used in: History, Debt screens

// Layout: horizontal scrollable SingleChildScrollView
// Chips: FilterChip or ChoiceChip
// Selected: AppColors.primary background, white text
// Unselected: AppColors.divider background, textSecondary

Row(
  children: ['ថ្ងៃនេះ', 'សប្តាហ៍', 'ខែ', 'ទាំងអស់'].map((label) =>
    Padding(
      padding: const EdgeInsets.only(right: 8),
      child: FilterChip(
        label: Text(label, style: AppTextStyles.khmer(size: 12)),
        selected: _selectedFilter == label,
        onSelected: (_) => setState(() => _selectedFilter = label),
        selectedColor: AppColors.primary,
        labelStyle: TextStyle(
          color: _selectedFilter == label ? Colors.white : AppColors.textSecondary,
        ),
      ),
    ),
  ).toList(),
)
```

---

## 🔔 SnackBar Rules

```dart
// ALWAYS use this pattern for feedback:

// Success:
ScaffoldMessenger.of(context).showSnackBar(
  SnackBar(
    content: Text(message, style: AppTextStyles.khmer(size: 13, color: Colors.white)),
    backgroundColor: AppColors.income,
    behavior: SnackBarBehavior.floating,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    margin: const EdgeInsets.all(16),
  ),
);

// Error:
// Same but backgroundColor: AppColors.expense
```

---

## 🚫 Things Claude Must NEVER Do

1. ❌ Use `Colors.red`, `Colors.green`, `Colors.blue` directly
2. ❌ Hardcode any string — always use `AppStrings`
3. ❌ Use `Text('some english text')` — must use Khmer via AppStrings
4. ❌ Use arbitrary padding values like `padding: EdgeInsets.all(13)`
5. ❌ Skip loading/error/empty states
6. ❌ Use `Column` for long scrollable content — use `ListView` or `SingleChildScrollView`
7. ❌ Add `elevation` to cards — use `boxShadow` instead (cleaner look)
8. ❌ Skip `FadeSlideIn` on list items

---

## 📖 How Claude Should Use This SKILL

When user says: *"Build the TransactionTile widget"*
→ Claude reads this SKILL
→ Follows the TransactionTile spec exactly
→ Uses AppColors, AppTextStyles, AppStrings
→ Adds Dismissible swipe support
→ Returns complete ready-to-use Dart file
