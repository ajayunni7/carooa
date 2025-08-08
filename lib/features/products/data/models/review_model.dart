class Review {
  final int id;
  final int productId;
  final String user;
  final double rating;
  final String comment;

  Review({
    required this.id,
    required this.productId,
    required this.user,
    required this.rating,
    required this.comment,
  });

  factory Review.fromJson(Map<String, dynamic> json) {
    return Review(
      id: json['id'],
      productId: json['product'],
      user: json['user'],
      rating: double.parse(json['rating'].toString()),
      comment: json['comment'],
    );
  }
}
