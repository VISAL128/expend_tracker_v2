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
    amount: (map['amount'] as num).toDouble(),
    type: TransactionType.values.byName(map['type']),
    categoryId: map['categoryId'],
    note: map['note'],
    date: DateTime.parse(map['date']),
    currency: Currency.values.byName(map['currency']),
    userId: map['userId'],
  );

  TransactionModel copyWith({
    String? id,
    double? amount,
    TransactionType? type,
    String? categoryId,
    String? note,
    DateTime? date,
    Currency? currency,
    String? userId,
  }) =>
      TransactionModel(
        id: id ?? this.id,
        amount: amount ?? this.amount,
        type: type ?? this.type,
        categoryId: categoryId ?? this.categoryId,
        note: note ?? this.note,
        date: date ?? this.date,
        currency: currency ?? this.currency,
        userId: userId ?? this.userId,
      );
}
