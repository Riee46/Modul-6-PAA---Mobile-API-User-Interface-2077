class ReviewModel {
  final String? id;
  final String bookingId;
  final int rating;
  final String comment;
  final Map<String, int>? categories;
  final DateTime? createdAt;
  final String? reply;

  ReviewModel({
    this.id,
    required this.bookingId,
    required this.rating,
    required this.comment,
    this.categories,
    this.createdAt,
    this.reply,
  });

  factory ReviewModel.fromJson(Map<String, dynamic> json) {
    return ReviewModel(
      id: json['_id'] as String?,
      bookingId: json['bookingId'] as String? ?? '',
      rating: json['rating'] as int? ?? 0,
      comment: json['comment'] as String? ?? '',
      categories: json['categories'] != null
          ? Map<String, int>.from(json['categories'])
          : null,
      createdAt: json['createdAt'] != null ? DateTime.parse(json['createdAt']) : null,
      reply: json['reply'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'bookingId': bookingId,
      'rating': rating,
      'comment': comment,
      if (categories != null) 'categories': categories,
    };
  }
}