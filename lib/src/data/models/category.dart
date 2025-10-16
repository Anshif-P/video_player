class CategoryModel {
  final int id;
  final String name;

  CategoryModel({required this.id, required this.name});

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    return CategoryModel(
      id: (json['id'] ?? json['category_id'] ?? 0) as int,
      name: (json['name'] ?? json['title'] ?? '').toString(),
    );
  }
}

