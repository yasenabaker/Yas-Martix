class ReviewModel {
  /// Matches every product in the demo catalogue.
  static const String anyProduct = "*";

  final String id;

  /// The reviewed product, or [anyProduct] for the shared sample reviews.
  final String productId;

  /// Who wrote it (the account email). Empty for catalogue reviews.
  final String userId;
  final String userName;
  final String userImage;
  final double rating;
  final DateTime date;
  final String comment;

  /// Empty when the store has not replied.
  final String storeReply;

  const ReviewModel({
    required this.id,
    this.productId = anyProduct,
    this.userId = "",
    required this.userName,
    required this.userImage,
    required this.rating,
    required this.date,
    required this.comment,
    this.storeReply = "",
  });

  factory ReviewModel.fromJson(Map<String, dynamic> json) {
    return ReviewModel(
      id: json["id"] as String,
      productId: json["productId"] as String? ?? anyProduct,
      userId: json["userId"] as String? ?? "",
      userName: json["userName"] as String,
      userImage: json["userImage"] as String,
      rating: (json["rating"] as num).toDouble(),
      date: DateTime.parse(json["date"] as String),
      comment: json["comment"] as String,
      storeReply: json["storeReply"] as String? ?? "",
    );
  }

  bool isFor(String id) => productId == anyProduct || productId == id;
}
