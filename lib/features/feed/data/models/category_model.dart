import '../../domain/entities/category.dart' as domain;

class CategoryModel extends domain.Category {
  CategoryModel({required super.id, required super.name});

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    return CategoryModel(
      id: (json['id'] ?? json['category_id'] ?? 0) as int,
      name: (json['name'] ?? json['title'] ?? '').toString(),
    );
  }
}

