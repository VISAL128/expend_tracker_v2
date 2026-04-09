// models/bill_model.dart

import 'transaction_model.dart';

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
    amount: (map['amount'] as num).toDouble(),
    currency: Currency.values.byName(map['currency']),
    dueDate: DateTime.parse(map['dueDate']),
    remindBeforeDays: map['remindBeforeDays'],
    isPaid: map['isPaid'] ?? false,
    userId: map['userId'],
  );

  BillModel copyWith({
    String? id,
    String? title,
    double? amount,
    Currency? currency,
    DateTime? dueDate,
    int? remindBeforeDays,
    bool? isPaid,
    String? userId,
  }) =>
      BillModel(
        id: id ?? this.id,
        title: title ?? this.title,
        amount: amount ?? this.amount,
        currency: currency ?? this.currency,
        dueDate: dueDate ?? this.dueDate,
        remindBeforeDays: remindBeforeDays ?? this.remindBeforeDays,
        isPaid: isPaid ?? this.isPaid,
        userId: userId ?? this.userId,
      );
}
