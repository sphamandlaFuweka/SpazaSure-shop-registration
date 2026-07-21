import 'package:spazasure/auth/controller/auth_notifier.dart';
import 'package:spazasure/home/repository/community_repository.dart';
import 'package:spazasure/models/community_post.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

final communityPostsProvider =
    AsyncNotifierProvider<CommunityNotifier, List<CommunityPost>>(
        CommunityNotifier.new);

final communityCommentsProvider = AsyncNotifierProviderFamily<
    CommentsNotifier, List<CommunityComment>, String>(
  CommentsNotifier.new,
);

class CommunityNotifier extends AsyncNotifier<List<CommunityPost>> {
  CommunityRepository get _repo => ref.read(communityRepositoryProvider);

  @override
  Future<List<CommunityPost>> build() => _repo.getPosts();

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() => _repo.getPosts());
  }

  Future<String?> addPost(String content) async {
    final user = ref.read(userProvider);
    if (user == null || content.trim().isEmpty) return null;
    try {
      await _repo.createPost(
        userId: user.uid,
        userName: user.displayName,
        avatarUrl: user.avatarUrl,
        content: content.trim(),
      );
      await refresh();
      return null;
    } on Exception catch (e) {
      return e.toString().replaceFirst('Exception: ', '');
    }
  }

  Future<String?> deletePost(String postId) async {
    try {
      await _repo.deletePost(postId);
      await refresh();
      return null;
    } on Exception catch (e) {
      return e.toString().replaceFirst('Exception: ', '');
    }
  }
}

class CommentsNotifier
    extends FamilyAsyncNotifier<List<CommunityComment>, String> {
  CommunityRepository get _repo => ref.read(communityRepositoryProvider);

  @override
  Future<List<CommunityComment>> build(String arg) =>
      _repo.getComments(arg);

  Future<String?> addComment(String content) async {
    final user = ref.read(userProvider);
    if (user == null || content.trim().isEmpty) return null;
    try {
      await _repo.addComment(
        postId: arg,
        userId: user.uid,
        userName: user.displayName,
        avatarUrl: user.avatarUrl,
        content: content.trim(),
      );
      state = await AsyncValue.guard(() => _repo.getComments(arg));
      ref.read(communityPostsProvider.notifier).refresh();
      return null;
    } on Exception catch (e) {
      return e.toString().replaceFirst('Exception: ', '');
    }
  }

  Future<String?> deleteComment(String commentId) async {
    try {
      await _repo.deleteComment(commentId);
      state = await AsyncValue.guard(() => _repo.getComments(arg));
      ref.read(communityPostsProvider.notifier).refresh();
      return null;
    } on Exception catch (e) {
      return e.toString().replaceFirst('Exception: ', '');
    }
  }
}
