class Product {
  final int id;
  final String name; // Will map from backend's "name"
  final String description;
  final double price;
  final String? image; // Will map from backend's "image_list"
  final int stock;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime manufacturingDate;
  final List<String> tags;
  final String? size;
  final List<String> sizes;
  final List<String> widths;
  final Category? category;
  final List<ProductImage> imageList;
  final String? pickupPostcode;
  final double? weight;

  Product({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    this.image,
    required this.stock,
    required this.createdAt,
    required this.updatedAt,
    required this.manufacturingDate,
    required this.tags,
    this.size,
    required this.sizes,
    required this.widths,
    required this.category,
    required this.imageList,
    this.pickupPostcode,
    this.weight,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    try {
      // Handle image_list to get thumbnail
      String? thumbnailUrl;
      final imageList = json['image_list'] as List<dynamic>? ?? [];
      if (imageList.isNotEmpty) {
        // Try to find main image first, otherwise use first image
        final mainImage = imageList.firstWhere(
          (img) => img['is_main'] == true,
          orElse: () => imageList.first,
        );
        thumbnailUrl = mainImage['image'] as String?;
      }

      // Handle tag field accepting list/string/null
      final dynamic rawTag = json['tag'];
      final List<String> tags =
          rawTag is List
              ? rawTag.map((e) => e.toString()).toList()
              : rawTag == null
              ? <String>[]
              : <String>[rawTag.toString()];

      // Handle sizes and widths, expecting them as lists of strings
      final List<String> sizes = (json['sizes'] as List<dynamic>? ?? [])
          .map((e) => e.toString())
          .toList();
      final List<String> widths = (json['widths'] as List<dynamic>? ?? [])
          .map((e) => e.toString())
          .toList();

      // Determine pickup postcode with vendor fallback
      String? pickupPostcode = json['pickup_postcode']?.toString();
      if ((pickupPostcode == null || pickupPostcode.isEmpty) &&
          json['vendor'] is Map<String, dynamic>) {
        final vendor = json['vendor'] as Map<String, dynamic>;
        final pickupLocations = vendor['pickup_locations'];
        if (pickupLocations is List && pickupLocations.isNotEmpty) {
          final firstLocation = pickupLocations.cast<Map<String, dynamic>?>()
              .firstWhere(
                (location) =>
                    location != null &&
                    (location['postal_code']?.toString().isNotEmpty ?? false),
                orElse: () => null,
              );
          if (firstLocation != null) {
            pickupPostcode = firstLocation['postal_code']?.toString();
          }
        }
      }

      return Product(
        id: json['id'] as int,
        name: json['name']?.toString() ?? 'No Name', // Handle potential null
        description:
            json['description']?.toString() ??
            'No Description', // Handle potential null
        price: double.parse((json['price'] ?? 0).toString()),
        image: thumbnailUrl, // Map from image_list
        stock: json['stock'] as int? ?? 0,
        createdAt: DateTime.parse(
          (json['created_at'] ?? DateTime.now().toIso8601String()) as String,
        ),
        updatedAt: DateTime.parse(
          (json['updated_at'] ?? DateTime.now().toIso8601String()) as String,
        ),
        manufacturingDate: DateTime.parse(
          (json['manufacturing_date'] ?? DateTime.now().toIso8601String())
              as String,
        ),
        tags: tags,
        size: json['size']?.toString(),
        sizes: sizes,
        widths: widths,
        category: Category.fromJson(json['category'] as Map<String, dynamic>),
        imageList:
            (json['image_list'] as List<dynamic>? ?? [])
                .map(
                  (img) => ProductImage.fromJson(img as Map<String, dynamic>),
                )
                .toList(),
        pickupPostcode: pickupPostcode,
        weight:
            json['weight'] != null
                ? double.tryParse(json['weight'].toString())
                : null,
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
      id: json['id'] as int? ?? 0,
      name: json['name']?.toString() ?? 'Unknown Category',
      description:
          (json['discription'] ?? json['description'] ?? 'No description')
              ?.toString() ??
          'No description', // Handle typo
      image: json['image']?.toString(),
      available: json['available'] as bool? ?? true,
      createdAt: DateTime.parse(
        (json['created_at'] ?? DateTime.now().toIso8601String()) as String,
      ),
      updatedAt: DateTime.parse(
        (json['updated_at'] ?? DateTime.now().toIso8601String()) as String,
      ),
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
      id: json['id'] as int? ?? 0,
      image: json['image']?.toString() ?? '',
      isMain: json['is_main'] as bool? ?? false,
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

  /// ✅ New method so your controller's `fromArray` calls work
  factory ProductResponse.fromArray(List<dynamic> array) {
    return ProductResponse(
      products: array.map((item) => Product.fromJson(item)).toList(),
      total: array.length,
      skip: 0,
      limit: array.length,
    );
  }
}
