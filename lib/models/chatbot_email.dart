class BotQuery {
  final String? id;
  final String typeOfQuery;
  final String imageUrl;
  final String locationOfProblem;
  final String descriptionOfProblem;
  final String followUp;
  final String refund;
  final String uid;
  final String progress;
  final DateTime? createdAt;

  BotQuery({
    this.id,
    required this.typeOfQuery,
    required this.imageUrl,
    required this.locationOfProblem,
    required this.descriptionOfProblem,
    required this.followUp,
    required this.refund,
    required this.uid,
    this.progress = 'pending',
    this.createdAt,
  });

  factory BotQuery.fromJson(Map<String, dynamic> json) {
    return BotQuery(
      id: json['id']?.toString(),
      typeOfQuery: json['type_of_query'] ?? '',
      imageUrl: json['image'] ?? '',
      locationOfProblem: json['location_of_problem'] ?? '',
      descriptionOfProblem: json['description_of_problem'] ?? '',
      followUp: json['follow_up'] ?? '',
      refund: json['refund'] ?? '',
      uid: json['uid'] ?? '',
      progress: json['progress'] ?? 'pending',
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'].toString())
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'type_of_query': typeOfQuery,
      'image': imageUrl,
      'location_of_problem': locationOfProblem,
      'description_of_problem': descriptionOfProblem,
      'follow_up': followUp,
      'refund': refund,
      'uid': uid,
      'progress': progress,
    };
  }

  @override
  String toString() {
    return 'BotQuery(id: $id, typeOfQuery: $typeOfQuery, progress: $progress, createdAt: $createdAt)';
  }
}
