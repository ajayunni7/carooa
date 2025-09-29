import 'dart:io' show Platform;

class BannerModel {
  final int id;
  final String title;
  final String image;
  final bool isActive;
  final DateTime? createdAt;

  BannerModel({
    required this.id,
    required this.title,
    required this.image,
    required this.isActive,
    this.createdAt,
  });

  factory BannerModel.fromJson(Map<String, dynamic> json) {
    return BannerModel(
      id: json['id'] as int,
      title: json['title'] as String? ?? '',
      image: json['image'] as String? ?? '',
      isActive: json['is_active'] as bool? ?? false,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'].toString())
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'image': image,
      'is_active': isActive,
      'created_at': createdAt?.toIso8601String(),
    };
  }

  String get resolvedImageUrl {
    if (Platform.isAndroid && image.contains('127.0.0.1')) {
      return image.replaceFirst('127.0.0.1', '10.0.2.2');
    }
    return image;
  }
}
