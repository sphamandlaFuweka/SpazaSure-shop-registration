enum ActivityType { complaint, storeReport }

class UserActivity {
  final String id;
  final ActivityType type;
  final String title;
  final String? description;
  final String? location;
  final String progress;
  final String? followUp;
  final DateTime? createdAt;

  const UserActivity({
    required this.id,
    required this.type,
    required this.title,
    this.description,
    this.location,
    this.progress = 'pending',
    this.followUp,
    this.createdAt,
  });

  static UserActivity fromBotQuery(Map<String, dynamic> json) {
    return UserActivity(
      id: json['id']?.toString() ?? '',
      type: ActivityType.complaint,
      title: json['type_of_query'] ?? 'Complaint',
      description: json['description_of_problem'],
      location: json['location_of_problem'],
      progress: json['progress'] ?? 'pending',
      followUp: json['follow_up'],
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'].toString())
          : null,
    );
  }

  static UserActivity fromStoreReport(Map<String, dynamic> json) {
    return UserActivity(
      id: json['id']?.toString() ?? '',
      type: ActivityType.storeReport,
      title: json['category'] ?? 'Store Report',
      description: json['comment'],
      progress: json['progress'] ?? 'pending',
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'].toString())
          : null,
    );
  }
}
