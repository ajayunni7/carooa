class WishlistItem {
  final int id;
  final int user;
  final List<int> products;
  final String createdAt;

  WishlistItem({
    required this.id,
    required this.user,
    required this.products,
    required this.createdAt,
  });

  factory WishlistItem.fromJson(Map<String, dynamic> json) {
    try {
      print('🔍 WishlistItem.fromJson called with: $json');

      final id = json['id'] as int;
      final user = json['user'] as int;
      final products = List<int>.from(json['products']);
      final createdAt = json['created_at'].toString();

      print(
        '✅ Parsed successfully: id=$id, user=$user, products=$products, createdAt=$createdAt',
      );

      return WishlistItem(
        id: id,
        user: user,
        products: products,
        createdAt: createdAt,
      );
    } catch (e) {
      print('❌ Error parsing WishlistItem: $e');
      print('❌ JSON data: $json');
      rethrow;
    }
  }
}

class WishlistResponse {
  final List<WishlistItem> items;

  WishlistResponse({required this.items});

  factory WishlistResponse.fromJson(List<dynamic> json) {
    return WishlistResponse(
      items: json.map((item) => WishlistItem.fromJson(item)).toList(),
    );
  }
}
