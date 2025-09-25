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

  String? get resolvedImage {
    if (image == null || image!.isEmpty) {
      return null;
    }

    final parsed = Uri.tryParse(image!);
    if (parsed != null && parsed.hasScheme) {
      return image;
    }

    const baseUrl = 'http://127.0.0.1:8000';
    final sanitizedPath = image!.startsWith('/') ? image!.substring(1) : image!;
    return Uri.parse(baseUrl).resolve(sanitizedPath).toString();
  }
}
