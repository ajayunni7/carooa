class Product {
  final int id;
  final String title; // Will map from backend's "name"
  final String description;
  final double price;
  final String thumbnail; // Will map from backend's "image_list"
  final int stock;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime manufacturingDate;
  final String tag;
  final String? size;
  final Category category;
  final List<ProductImage> imageList;

  Product({
    required this.id,
    required this.title,
    required this.description,
    required this.price,
    required this.thumbnail,
    required this.stock,
    required this.createdAt,
    required this.updatedAt,
    required this.manufacturingDate,
    required this.tag,
    this.size,
    required this.category,
    required this.imageList,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    try {
      // Handle image_list to get thumbnail
      String thumbnailUrl = '';
      final imageList = json['image_list'] as List<dynamic>? ?? [];
      if (imageList.isNotEmpty) {
        // Try to find main image first, otherwise use first image
        final mainImage = imageList.firstWhere(
          (img) => img['is_main'] == true,
          orElse: () => imageList.first,
        );
        thumbnailUrl = mainImage['image'] as String? ?? '';
      }

      return Product(
        id: json['id'] as int,
        title: json['name'] as String, // Map "name" to "title"
        description: json['description'] as String,
        price: double.parse(json['price'].toString()),
        thumbnail: thumbnailUrl, // Map from image_list
        stock: json['stock'] as int,
        createdAt: DateTime.parse(json['created_at'] as String),
        updatedAt: DateTime.parse(json['updated_at'] as String),
        manufacturingDate: DateTime.parse(json['manufacturing_date'] as String),
        tag: json['tag'] as String,
        size: json['size'] as String?,
        category: Category.fromJson(json['category'] as Map<String, dynamic>),
        imageList:
            (json['image_list'] as List<dynamic>)
                .map(
                  (img) => ProductImage.fromJson(img as Map<String, dynamic>),
                )
                .toList(),
      );
    } catch (e) {
      rethrow;
    }
  }
}

class Category {
  final int id;
  final String name;
  final String description;
  final String? image;
  final bool available;
  final DateTime createdAt;
  final DateTime updatedAt;
  final int? parent;

  Category({
    required this.id,
    required this.name,
    required this.description,
    this.image,
    required this.available,
    required this.createdAt,
    required this.updatedAt,
    this.parent,
  });

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      id: json['id'] as int,
      name: json['name'] as String,
      description:
          json['discription'] as String, // Note: backend has typo "discription"
      image: json['image'] as String?,
      available: json['available'] as bool,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
      parent: json['parent'] as int?,
    );
  }
}

class ProductImage {
  final int id;
  final String image;
  final bool isMain;

  ProductImage({required this.id, required this.image, required this.isMain});

  factory ProductImage.fromJson(Map<String, dynamic> json) {
    return ProductImage(
      id: json['id'] as int,
      image: json['image'] as String,
      isMain: json['is_main'] as bool,
    );
  }
}

// Add ProductResponse class for compatibility with existing search service
class ProductResponse {
  final List<Product> products;
  final int total;
  final int skip;
  final int limit;

  ProductResponse({
    required this.products,
    required this.total,
    required this.skip,
    required this.limit,
  });

  factory ProductResponse.fromJson(Map<String, dynamic> json) {
    // Handle both dummy API format and your backend format
    if (json.containsKey('products')) {
      // Dummy API format
      return ProductResponse(
        products:
            (json['products'] as List<dynamic>)
                .map((productJson) => Product.fromJson(productJson))
                .toList(),
        total: json['total'] as int? ?? 0,
        skip: json['skip'] as int? ?? 0,
        limit: json['limit'] as int? ?? 0,
      );
    } else if (json.containsKey('results')) {
      // Django REST Framework pagination format
      final results = json['results'] as List<dynamic>;
      return ProductResponse(
        products:
            results
                .map((productJson) => Product.fromJson(productJson))
                .toList(),
        total: json['count'] as int? ?? results.length,
        skip: 0,
        limit: results.length,
      );
    } else if (json is List) {
      // Direct array format
      final productList = json as List<dynamic>;
      return ProductResponse(
        products:
            productList
                .map((productJson) => Product.fromJson(productJson))
                .toList(),
        total: productList.length,
        skip: 0,
        limit: productList.length,
      );
    } else {
      // Fallback - treat as single product list
      return ProductResponse(products: [], total: 0, skip: 0, limit: 0);
    }
  }
}
