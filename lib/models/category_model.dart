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

  CategoryModel copyWith({
    String? id,
    String? nameKh,
    String? nameEn,
    String? icon,
    int? color,
    bool? isCustom,
  }) =>
      CategoryModel(
        id: id ?? this.id,
        nameKh: nameKh ?? this.nameKh,
        nameEn: nameEn ?? this.nameEn,
        icon: icon ?? this.icon,
        color: color ?? this.color,
        isCustom: isCustom ?? this.isCustom,
      );
}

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
