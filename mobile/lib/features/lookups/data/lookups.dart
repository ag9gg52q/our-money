/// Listele folosite de formulare (nomenclatoarele gospodăriei și membrii ei).
library;

class Category {
  const Category({
    required this.id,
    required this.name,
    required this.isActive,
  });

  factory Category.fromJson(Map<String, dynamic> json) => Category(
    id: json['id'] as String,
    name: json['name'] as String,
    isActive: json['is_active'] as bool,
  );

  final String id;
  final String name;
  final bool isActive;
}

class Subcategory {
  const Subcategory({
    required this.id,
    required this.name,
    required this.isActive,
  });

  factory Subcategory.fromJson(Map<String, dynamic> json) => Subcategory(
    id: json['id'] as String,
    name: json['name'] as String,
    isActive: json['is_active'] as bool,
  );

  final String id;
  final String name;
  final bool isActive;
}

class IncomeSource {
  const IncomeSource({
    required this.id,
    required this.name,
    required this.isActive,
  });

  factory IncomeSource.fromJson(Map<String, dynamic> json) => IncomeSource(
    id: json['id'] as String,
    name: json['name'] as String,
    isActive: json['is_active'] as bool,
  );

  final String id;
  final String name;
  final bool isActive;
}

class Member {
  const Member({required this.id, required this.username});

  factory Member.fromJson(Map<String, dynamic> json) =>
      Member(id: json['id'] as String, username: json['username'] as String);

  final String id;
  final String username;
}
