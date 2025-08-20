// wishlist_model.dart
class WishlistItem {
  final int id;
  final List<int> products;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  WishlistItem({
    required this.id,
    required this.products,
    this.createdAt,
    this.updatedAt,
  });

  factory WishlistItem.fromJson(Map<String, dynamic> json) {
    return WishlistItem(
      id: json['id'] as int,
      products:
          (json['products'] as List<dynamic>)
              .map((item) => item as int)
              .toList(),
      createdAt:
          json['created_at'] != null
              ? DateTime.parse(json['created_at'] as String)
              : null,
      updatedAt:
          json['updated_at'] != null
              ? DateTime.parse(json['updated_at'] as String)
              : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'products': products,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  @override
  String toString() {
    return 'WishlistItem(id: $id, products: $products)';
  }
}
