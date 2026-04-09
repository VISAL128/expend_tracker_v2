# 03 — Data Models

## 💸 TransactionModel

```dart
// models/transaction_model.dart

enum TransactionType { expense, income }
enum Currency { usd, khr }

class TransactionModel {
  final String id;
  final double amount;
  final TransactionType type;
  final String categoryId;
  final String? note;
  final DateTime date;
  final Currency currency;
  final String userId;

  TransactionModel({
    required this.id,
    required this.amount,
    required this.type,
    required this.categoryId,
    this.note,
    required this.date,
    required this.currency,
    required this.userId,
  });

  Map<String, dynamic> toMap() => {
    'id': id,
    'amount': amount,
    'type': type.name,
    'categoryId': categoryId,
    'note': note,
    'date': date.toIso8601String(),
    'currency': currency.name,
    'userId': userId,
  };

  factory TransactionModel.fromMap(Map<String, dynamic> map) => TransactionModel(
    id: map['id'],
    amount: map['amount'],
    type: TransactionType.values.byName(map['type']),
    categoryId: map['categoryId'],
    note: map['note'],
    date: DateTime.parse(map['date']),
    currency: Currency.values.byName(map['currency']),
    userId: map['userId'],
  );
}
```

---

## 💰 DebtModel

```dart
// models/debt_model.dart

enum DebtType { iOwe, theyOwe }

class DebtModel {
  final String id;
  final String personName;
  final double amount;
  final Currency currency;
  final DebtType type;
  final DateTime dueDate;
  final String? note;
  final bool isPaid;
  final String userId;

  DebtModel({
    required this.id,
    required this.personName,
    required this.amount,
    required this.currency,
    required this.type,
    required this.dueDate,
    this.note,
    this.isPaid = false,
    required this.userId,
  });

  Map<String, dynamic> toMap() => {
    'id': id,
    'personName': personName,
    'amount': amount,
    'currency': currency.name,
    'type': type.name,
    'dueDate': dueDate.toIso8601String(),
    'note': note,
    'isPaid': isPaid,
    'userId': userId,
  };

  factory DebtModel.fromMap(Map<String, dynamic> map) => DebtModel(
    id: map['id'],
    personName: map['personName'],
    amount: map['amount'],
    currency: Currency.values.byName(map['currency']),
    type: DebtType.values.byName(map['type']),
    dueDate: DateTime.parse(map['dueDate']),
    note: map['note'],
    isPaid: map['isPaid'] ?? false,
    userId: map['userId'],
  );

  DebtModel copyWith({bool? isPaid}) => DebtModel(
    id: id,
    personName: personName,
    amount: amount,
    currency: currency,
    type: type,
    dueDate: dueDate,
    note: note,
    isPaid: isPaid ?? this.isPaid,
    userId: userId,
  );
}
```

---

## 📂 CategoryModel

```dart
// models/category_model.dart

class CategoryModel {
  final String id;
  final String nameKh;
  final String nameEn;
  final String icon;
  final int color;
  final bool isCustom;

  CategoryModel({
    required this.id,
    required this.nameKh,
    required this.nameEn,
    required this.icon,
    required this.color,
    this.isCustom = false,
  });

  Map<String, dynamic> toMap() => {
    'id': id,
    'nameKh': nameKh,
    'nameEn': nameEn,
    'icon': icon,
    'color': color,
    'isCustom': isCustom,
  };

  factory CategoryModel.fromMap(Map<String, dynamic> map) => CategoryModel(
    id: map['id'],
    nameKh: map['nameKh'],
    nameEn: map['nameEn'],
    icon: map['icon'],
    color: map['color'],
    isCustom: map['isCustom'] ?? false,
  );
}

// Default Categories
final List<CategoryModel> defaultCategories = [
  CategoryModel(id: 'food',          nameKh: 'អាហារ',        nameEn: 'Food',          icon: '🍚', color: 0xFFFF6B6B),
  CategoryModel(id: 'transport',     nameKh: 'ដឹកជញ្ជូន',   nameEn: 'Transport',     icon: '🛺', color: 0xFF4ECDC4),
  CategoryModel(id: 'rent',          nameKh: 'ផ្ទះជួល',      nameEn: 'Rent',          icon: '🏠', color: 0xFF45B7D1),
  CategoryModel(id: 'entertainment', nameKh: 'កម្សាន្ត',     nameEn: 'Entertainment', icon: '🎮', color: 0xFF96CEB4),
  CategoryModel(id: 'utilities',     nameKh: 'ទឹក/ភ្លើង',   nameEn: 'Utilities',     icon: '💡', color: 0xFFFFEAA7),
  CategoryModel(id: 'health',        nameKh: 'សុខភាព',       nameEn: 'Health',        icon: '🏥', color: 0xFFDDA0DD),
  CategoryModel(id: 'education',     nameKh: 'ការអប់រំ',     nameEn: 'Education',     icon: '📚', color: 0xFFFFB347),
  CategoryModel(id: 'salary',        nameKh: 'ប្រាក់ខែ',     nameEn: 'Salary',        icon: '💵', color: 0xFF98D8C8),
];
```

---

## 🧾 BudgetModel

```dart
// models/budget_model.dart

class BudgetModel {
  final String id;
  final int month;
  final int year;
  final double limit;
  final String? categoryId; // null = overall budget
  final String userId;

  BudgetModel({
    required this.id,
    required this.month,
    required this.year,
    required this.limit,
    this.categoryId,
    required this.userId,
  });

  Map<String, dynamic> toMap() => {
    'id': id,
    'month': month,
    'year': year,
    'limit': limit,
    'categoryId': categoryId,
    'userId': userId,
  };

  factory BudgetModel.fromMap(Map<String, dynamic> map) => BudgetModel(
    id: map['id'],
    month: map['month'],
    year: map['year'],
    limit: map['limit'],
    categoryId: map['categoryId'],
    userId: map['userId'],
  );
}
```

---

## 📅 BillModel

```dart
// models/bill_model.dart

class BillModel {
  final String id;
  final String title;
  final double amount;
  final Currency currency;
  final DateTime dueDate;
  final int remindBeforeDays;
  final bool isPaid;
  final String userId;

  BillModel({
    required this.id,
    required this.title,
    required this.amount,
    required this.currency,
    required this.dueDate,
    required this.remindBeforeDays,
    this.isPaid = false,
    required this.userId,
  });

  Map<String, dynamic> toMap() => {
    'id': id,
    'title': title,
    'amount': amount,
    'currency': currency.name,
    'dueDate': dueDate.toIso8601String(),
    'remindBeforeDays': remindBeforeDays,
    'isPaid': isPaid,
    'userId': userId,
  };

  factory BillModel.fromMap(Map<String, dynamic> map) => BillModel(
    id: map['id'],
    title: map['title'],
    amount: map['amount'],
    currency: Currency.values.byName(map['currency']),
    dueDate: DateTime.parse(map['dueDate']),
    remindBeforeDays: map['remindBeforeDays'],
    isPaid: map['isPaid'] ?? false,
    userId: map['userId'],
  );
}
```

---

## 🔥 Firestore Collection Map

```
users/{uid}/
  ├── transactions/{txnId}   → TransactionModel
  ├── debts/{debtId}         → DebtModel
  ├── categories/{catId}     → CategoryModel
  ├── budgets/{budgetId}     → BudgetModel
  └── bills/{billId}         → BillModel
```

---

## 🔄 Provider Classes Summary

| Provider | State | Key Methods |
|---|---|---|
| `TransactionProvider` | `List<TransactionModel>` | `add()`, `edit()`, `delete()`, `fetchAll()` |
| `DebtProvider` | `List<DebtModel>` | `add()`, `markPaid()`, `delete()` |
| `CategoryProvider` | `List<CategoryModel>` | `add()`, `edit()`, `delete()` |
| `BudgetProvider` | `List<BudgetModel>` | `set()`, `getUsage()` |
| `BillProvider` | `List<BillModel>` | `add()`, `markPaid()`, `delete()` |
