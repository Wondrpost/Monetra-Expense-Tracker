class Category {
  final int id;
  final String name;
  final String type; // 'INCOME' | 'EXPENSE'
  final String? icon;

  const Category({
    required this.id,
    required this.name,
    required this.type,
    this.icon,
  });

  bool get isIncome => type == 'INCOME';

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      id: json['id'] as int,
      name: json['name'] as String,
      type: json['type'] as String,
      icon: json['icon'] as String?,
    );
  }
}
