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
    limit: (map['limit'] as num).toDouble(),
    categoryId: map['categoryId'],
    userId: map['userId'],
  );

  BudgetModel copyWith({
    String? id,
    int? month,
    int? year,
    double? limit,
    String? categoryId,
    String? userId,
  }) =>
      BudgetModel(
        id: id ?? this.id,
        month: month ?? this.month,
        year: year ?? this.year,
        limit: limit ?? this.limit,
        categoryId: categoryId ?? this.categoryId,
        userId: userId ?? this.userId,
      );
}
