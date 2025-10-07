class ShippingOption {
  final String courierName;
  final double rate;
  final String estimatedDelivery;
  final int courierCompanyId;

  ShippingOption({
    required this.courierName,
    required this.rate,
    required this.estimatedDelivery,
    required this.courierCompanyId,
  });

  factory ShippingOption.fromJson(Map<String, dynamic> json) {
    return ShippingOption(
      courierName: json['courier_name']?.toString() ??
          json['courierName']?.toString() ??
          json['name']?.toString() ??
          'Unknown Courier',
      rate: _parseRate(json),
      estimatedDelivery: json['etd']?.toString() ??
          json['estimated_delivery']?.toString() ??
          json['estimatedDelivery']?.toString() ??
          json['delivery_date']?.toString() ??
          '',
      courierCompanyId: int.tryParse(
            json['courier_company_id']?.toString() ??
                json['courierCompanyId']?.toString() ??
                json['company_id']?.toString() ??
                json['id']?.toString() ??
                '0',
          ) ??
          0,
    );
  }

  static double _parseRate(Map<String, dynamic> json) {
    final possibleKeys = [
      'rate',
      'price',
      'total_charge',
      'charges',
      'amount',
    ];

    for (final key in possibleKeys) {
      final value = json[key];
      if (value != null) {
        final parsed = double.tryParse(value.toString());
        if (parsed != null) {
          return parsed;
        }
      }
    }

    return 0.0;
  }
}

class ShippingOptionsResponse {
  final List<ShippingOption> options;

  ShippingOptionsResponse({required this.options});

  factory ShippingOptionsResponse.fromJson(Map<String, dynamic> json) {
    final optionsJson = ShippingOptionsResponse._extractOptionsList(json);
    final options = optionsJson
        .map((optionJson) => ShippingOption.fromJson(optionJson as Map<String, dynamic>))
        .toList();
    return ShippingOptionsResponse(options: options);
  }

  static List<dynamic> _extractOptionsList(dynamic data) {
    if (data is List) {
      return data;
    }

    if (data is Map<String, dynamic>) {
      final knownKeys = [
        'options',
        'rates',
        'data',
        'results',
        'couriers',
        'shipping_rates',
      ];

      for (final key in knownKeys) {
        final value = data[key];
        if (value is List) {
          return value;
        }
      }

      // Some APIs wrap list under nested map (e.g., { data: { rates: [] } })
      for (final value in data.values) {
        if (value is Map<String, dynamic>) {
          final nested = _extractOptionsList(value);
          if (nested.isNotEmpty) {
            return nested;
          }
        }
      }
    }

    return const [];
  }
}
