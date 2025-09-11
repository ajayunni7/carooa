class Coupon_Model {
  final int id;
  final String name;
  final double discountValue;
  final double minPurchaseAmount;
  final DateTime startDate;
  final DateTime endDate;
  final bool activate;
  final int useageLimit;
  final List<int> applicableProducts;

  Coupon_Model({
    required this.id,
    required this.name,
    required this.discountValue,
    required this.minPurchaseAmount,
    required this.startDate,
    required this.endDate,
    required this.activate,
    required this.useageLimit,
    required this.applicableProducts,
  });
  factory Coupon_Model.fromJson(Map<String, dynamic> json) {
    return Coupon_Model(
      id: json['id'],
      name: json['name'],
      discountValue: double.parse(json['discount_value'].toString()),
      minPurchaseAmount: double.parse(json['min_purchase_amount'].toString()),
      startDate: DateTime.parse(json['start_date']),
      endDate: DateTime.parse(json['end_date']),
      activate: json['activate'],
      useageLimit: json['useage_limit'],
      applicableProducts: List<int>.from(json['applicable_products']),
    );
  }
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'discount_value': discountValue.toString(),
      'min_purchase_amount': minPurchaseAmount.toString(),
      'start_date': startDate.toIso8601String(),
      'end_date': endDate.toIso8601String(),
      'activate': activate,
      'useage_limit': useageLimit,
      'applicable_products': applicableProducts,
    };
  }
}
