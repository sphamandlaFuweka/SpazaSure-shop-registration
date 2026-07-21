class ReviewModel {
  final String id;
  final String storeUid;
  final String userUid;
  final String userName;
  final int rating;
  final String comment;
  final DateTime createdAt;

  ReviewModel({
    required this.id,
    required this.storeUid,
    required this.userUid,
    required this.userName,
    required this.rating,
    required this.comment,
    required this.createdAt,
  });

  factory ReviewModel.fromMap(Map<String, dynamic> map) {
    return ReviewModel(
      id: map['id'] ?? '',
      storeUid: map['store_uid'] ?? '',
      userUid: map['user_uid'] ?? '',
      userName: map['user_name'] ?? '',
      rating: (map['rating'] as num?)?.toInt() ?? 1,
      comment: map['comment'] ?? '',
      createdAt: DateTime.parse(map['created_at']),
    );
  }

  Map<String, dynamic> toMap() => {
        'store_uid': storeUid,
        'user_uid': userUid,
        'user_name': userName,
        'rating': rating,
        'comment': comment,
      };
}
