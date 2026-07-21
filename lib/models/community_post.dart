class CommunityPost {
  final String id;
  final String userId;
  final String userName;
  final String avatarUrl;
  final String content;
  final DateTime createdAt;
  final int commentCount;

  const CommunityPost({
    required this.id,
    required this.userId,
    required this.userName,
    required this.avatarUrl,
    required this.content,
    required this.createdAt,
    this.commentCount = 0,
  });

  factory CommunityPost.fromMap(Map<String, dynamic> map) {
    return CommunityPost(
      id: map['id'] as String,
      userId: map['user_id'] as String,
      userName: map['user_name'] as String,
      avatarUrl: map['avatar_url'] as String? ?? '',
      content: map['content'] as String,
      createdAt: DateTime.parse(map['created_at'] as String),
      commentCount: map['comment_count'] as int? ?? 0,
    );
  }
}

class CommunityComment {
  final String id;
  final String postId;
  final String userId;
  final String userName;
  final String avatarUrl;
  final String content;
  final DateTime createdAt;

  const CommunityComment({
    required this.id,
    required this.postId,
    required this.userId,
    required this.userName,
    required this.avatarUrl,
    required this.content,
    required this.createdAt,
  });

  factory CommunityComment.fromMap(Map<String, dynamic> map) {
    return CommunityComment(
      id: map['id'] as String,
      postId: map['post_id'] as String,
      userId: map['user_id'] as String,
      userName: map['user_name'] as String,
      avatarUrl: map['avatar_url'] as String? ?? '',
      content: map['content'] as String,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }
}
