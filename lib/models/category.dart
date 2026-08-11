enum CategoryType {
  expense,
  income;

  String get value => name;

  static CategoryType fromString(String val) {
    return val.toLowerCase() == 'income' ? CategoryType.income : CategoryType.expense;
  }
}

class CategoryModel {
  final String id;
  final String name;
  final String icon;
  final CategoryType type;

  const CategoryModel({
    required this.id,
    required this.name,
    required this.icon,
    this.type = CategoryType.expense,
  });

  factory CategoryModel.fromMap(Map<String, dynamic> data, {String? documentId}) {
    return CategoryModel(
      id: documentId ?? data['\$id'] ?? data['id'] ?? '',
      name: data['name'] as String? ?? '',
      icon: data['icon'] as String? ?? '',
      type: CategoryType.fromString(data['type'] as String? ?? 'expense'),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'icon': icon,
      'type': type.value,
    };
  }
}
