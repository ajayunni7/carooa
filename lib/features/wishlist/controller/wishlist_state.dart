import 'package:caracess/features/search/data/models/product_model.dart';

class WishlistState {
  final List<Product> items;

  const WishlistState({this.items = const []});

  WishlistState copyWith({List<Product>? items}) {
    return WishlistState(items: items ?? this.items);
  }
}
