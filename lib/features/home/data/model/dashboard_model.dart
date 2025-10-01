import 'package:caracess/data/models/product_model.dart';

class DashboardProduct {
  final int id;
  final String name;
  final String description;
  final double price;
  final int stock;
  final int? categoryId;
  final bool isFeatured;
  final bool isBestSeller;
  final bool isTopRated;
  final bool isNew;
  final List<int> compatibleVariantYears;
  final String? imageUrl;

  const DashboardProduct({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.stock,
    required this.categoryId,
    required this.isFeatured,
    required this.isBestSeller,
    required this.isTopRated,
    required this.isNew,
    required this.compatibleVariantYears,
    required this.imageUrl,
  });

  String get displayPrice => '₹${price.toStringAsFixed(0)}';

  bool get hasImage => imageUrl != null && imageUrl!.isNotEmpty;

  Product toProduct() {
    final now = DateTime.now();
    final category = Category(
      id: categoryId ?? 0,
      name: 'Category',
      description: description,
      image: null,
      available: true,
      createdAt: now,
      updatedAt: now,
      parent: null,
    );

    return Product(
      id: id,
      name: name,
      description: description,
      price: price,
      image: imageUrl,
      stock: stock,
      createdAt: now,
      updatedAt: now,
      manufacturingDate: now,
      tags: const [],
      size: null,
      sizes: const [],
      widths: const [],
      category: category,
      imageList: const [],
    );
  }

  factory DashboardProduct.fromJson(Map<String, dynamic> json) {
    final images = (json['images'] as List<dynamic>?) ?? const [];
    String? imageUrl;
    if (images.isNotEmpty) {
      Map<String, dynamic>? mainImage;
      for (final image in images) {
        if (image is Map<String, dynamic> && image['is_main'] == true) {
          mainImage = image;
          break;
        }
      }

      final selectedImage =
          (mainImage ?? images.first) as Map<String, dynamic>;
      imageUrl = selectedImage['image'] as String?;
    }

    return DashboardProduct(
      id: json['id'] as int,
      name: (json['name'] ?? '') as String,
      description: (json['description'] ?? '') as String,
      price: double.tryParse((json['price'] ?? '0').toString()) ?? 0,
      stock: json['stock'] as int? ?? 0,
      categoryId: json['category'] as int?,
      isFeatured: json['is_featured'] as bool? ?? false,
      isBestSeller: json['is_best_seller'] as bool? ?? false,
      isTopRated: json['is_top_rated'] as bool? ?? false,
      isNew: json['is_new'] as bool? ?? false,
      compatibleVariantYears: ((json['compatible_varient_year'] ?? [])
              as List<dynamic>)
          .map((year) => int.tryParse(year.toString()) ?? 0)
          .where((year) => year != 0)
          .toList(growable: false),
      imageUrl: imageUrl,
    );
  }
}

class DashboardSections {
  final List<DashboardProduct> dealsForYou;
  final List<DashboardProduct> bestSellersTopRated;
  final List<DashboardProduct> newProducts;
  final List<DashboardProduct> bigSavings;
  final List<DashboardProduct> picksForYou;

  const DashboardSections({
    required this.dealsForYou,
    required this.bestSellersTopRated,
    required this.newProducts,
    required this.bigSavings,
    required this.picksForYou,
  });

  factory DashboardSections.fromJson(Map<String, dynamic> json) {
    List<DashboardProduct> parseList(String key) {
      final list = json[key];
      if (list is List) {
        return list
            .whereType<Map<String, dynamic>>()
            .map(DashboardProduct.fromJson)
            .toList(growable: false);
      }
      return const [];
    }

    return DashboardSections(
      dealsForYou: parseList('deals_for_you'),
      bestSellersTopRated: parseList('best_sellers_top_rated'),
      newProducts: parseList('new_products'),
      bigSavings: parseList('big_savings'),
      picksForYou: parseList('picks_for_you'),
    );
  }

  DashboardSections copyWith({
    List<DashboardProduct>? dealsForYou,
    List<DashboardProduct>? bestSellersTopRated,
    List<DashboardProduct>? newProducts,
    List<DashboardProduct>? bigSavings,
    List<DashboardProduct>? picksForYou,
  }) {
    return DashboardSections(
      dealsForYou: dealsForYou ?? this.dealsForYou,
      bestSellersTopRated: bestSellersTopRated ?? this.bestSellersTopRated,
      newProducts: newProducts ?? this.newProducts,
      bigSavings: bigSavings ?? this.bigSavings,
      picksForYou: picksForYou ?? this.picksForYou,
    );
  }

  bool get isEmpty =>
      dealsForYou.isEmpty &&
      bestSellersTopRated.isEmpty &&
      newProducts.isEmpty &&
      bigSavings.isEmpty &&
      picksForYou.isEmpty;

  bool get hasSmartPicks => picksForYou.isNotEmpty;
}
