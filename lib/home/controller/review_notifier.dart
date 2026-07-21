import 'package:spazasure/auth/controller/auth_notifier.dart';
import 'package:spazasure/home/repository/review_repo.dart';
import 'package:spazasure/models/review.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final reviewsProvider =
    FutureProvider.family<List<ReviewModel>, String>((ref, storeUid) {
  return ref.read(reviewRepositoryProvider).getReviews(storeUid);
});

final reviewNotifierProvider =
    StateNotifierProvider<ReviewNotifier, AsyncValue<void>>(
  (ref) => ReviewNotifier(ref),
);

class ReviewNotifier extends StateNotifier<AsyncValue<void>> {
  final Ref _ref;
  ReviewNotifier(this._ref) : super(const AsyncValue.data(null));

  Future<bool> submitReview({
    required String storeUid,
    required int rating,
    required String comment,
  }) async {
    final user = Supabase.instance.client.auth.currentUser;
    if (user == null) return false;

    final userModel = _ref.read(userProvider);
    final displayName = userModel?.displayName ?? 'Anonymous';

    state = const AsyncValue.loading();

    final review = ReviewModel(
      id: '',
      storeUid: storeUid,
      userUid: user.id,
      userName: displayName,
      rating: rating,
      comment: comment,
      createdAt: DateTime.now(),
    );

    final result = await _ref.read(reviewRepositoryProvider).addReview(review);

    return result.fold(
      (l) {
        state = AsyncValue.error(l.message, StackTrace.current);
        return false;
      },
      (r) {
        state = const AsyncValue.data(null);
        _ref.invalidate(reviewsProvider(storeUid));
        return true;
      },
    );
  }

  Future<bool> deleteReview({
    required String reviewId,
    required String storeUid,
  }) async {
    final result =
        await _ref.read(reviewRepositoryProvider).deleteReview(reviewId);
    return result.fold(
      (l) => false,
      (r) {
        _ref.invalidate(reviewsProvider(storeUid));
        return true;
      },
    );
  }
}
