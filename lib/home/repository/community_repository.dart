import 'package:spazasure/models/community_post.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final communityRepositoryProvider =
    Provider((ref) => CommunityRepository());

class CommunityRepository {
  final SupabaseClient _supabase = Supabase.instance.client;

  Future<List<CommunityPost>> getPosts() async {
    try {
      final response = await _supabase
          .from('community_posts')
          .select()
          .order('created_at', ascending: false)
          .limit(100) as List;
      return response.map((e) => CommunityPost.fromMap(e)).toList();
    } on PostgrestException {
      throw Exception('Could not load posts. Please try again.');
    } catch (_) {
      throw Exception('Could not load posts. Please check your connection.');
    }
  }

  Future<void> createPost({
    required String userId,
    required String userName,
    required String avatarUrl,
    required String content,
  }) async {
    try {
      await _supabase.from('community_posts').insert({
        'user_id': userId,
        'user_name': userName,
        'avatar_url': avatarUrl,
        'content': content,
      });
    } on PostgrestException {
      throw Exception('Could not create post. Please try again.');
    } catch (_) {
      throw Exception('Could not create post. Please check your connection.');
    }
  }

  Future<void> deletePost(String postId) async {
    try {
      await _supabase.from('community_posts').delete().eq('id', postId);
    } on PostgrestException {
      throw Exception('Could not delete post. Please try again.');
    } catch (_) {
      throw Exception('Could not delete post. Please check your connection.');
    }
  }

  Future<List<CommunityComment>> getComments(String postId) async {
    try {
      final response = await _supabase
          .from('community_comments')
          .select()
          .eq('post_id', postId)
          .order('created_at', ascending: true) as List;
      return response.map((e) => CommunityComment.fromMap(e)).toList();
    } on PostgrestException {
      throw Exception('Could not load comments. Please try again.');
    } catch (_) {
      throw Exception('Could not load comments. Please check your connection.');
    }
  }

  Future<void> addComment({
    required String postId,
    required String userId,
    required String userName,
    required String avatarUrl,
    required String content,
  }) async {
    try {
      await _supabase.from('community_comments').insert({
        'post_id': postId,
        'user_id': userId,
        'user_name': userName,
        'avatar_url': avatarUrl,
        'content': content,
      });
    } on PostgrestException {
      throw Exception('Could not post comment. Please try again.');
    } catch (_) {
      throw Exception('Could not post comment. Please check your connection.');
    }
  }

  Future<void> deleteComment(String commentId) async {
    try {
      await _supabase
          .from('community_comments')
          .delete()
          .eq('id', commentId);
    } on PostgrestException {
      throw Exception('Could not delete comment. Please try again.');
    } catch (_) {
      throw Exception('Could not delete comment. Please check your connection.');
    }
  }
}
