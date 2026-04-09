// models/debt_model.dart

import 'transaction_model.dart';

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
    amount: (map['amount'] as num).toDouble(),
    currency: Currency.values.byName(map['currency']),
    type: DebtType.values.byName(map['type']),
    dueDate: DateTime.parse(map['dueDate']),
    note: map['note'],
    isPaid: map['isPaid'] ?? false,
    userId: map['userId'],
  );

  DebtModel copyWith({
    String? id,
    String? personName,
    double? amount,
    Currency? currency,
    DebtType? type,
    DateTime? dueDate,
    String? note,
    bool? isPaid,
    String? userId,
  }) =>
      DebtModel(
        id: id ?? this.id,
        personName: personName ?? this.personName,
        amount: amount ?? this.amount,
        currency: currency ?? this.currency,
        type: type ?? this.type,
        dueDate: dueDate ?? this.dueDate,
        note: note ?? this.note,
        isPaid: isPaid ?? this.isPaid,
        userId: userId ?? this.userId,
      );
}
