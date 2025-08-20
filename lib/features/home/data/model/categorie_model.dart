// models/category_model.dart
class CategoryModel {
  final int id;
  final List<dynamic> subcategories;
  final String name;
  final String? description;
  final String? image;
  final bool available;
  final String createdAt;
  final String updatedAt;
  final int? parent;

  CategoryModel({
    required this.id,
    required this.subcategories,
    required this.name,
    this.description,
    this.image,
    required this.available,
    required this.createdAt,
    required this.updatedAt,
    this.parent,
  });

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    return CategoryModel(
      id: json['id'],
      subcategories: json['subcategories'] ?? [],
      name: json['name'],
      description: json['description'],
      image: json['image'],
      available: json['available'],
      createdAt: json['created_at'],
      updatedAt: json['updated_at'],
      parent: json['parent'],
    );
  }
}
