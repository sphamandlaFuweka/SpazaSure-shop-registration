import 'package:spazasure/dart_types/error.dart';
import 'package:spazasure/dart_types/types.dart';
import 'package:spazasure/models/review.dart';
import 'package:fpdart/fpdart.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final reviewRepositoryProvider = Provider((ref) => ReviewRepository());

class ReviewRepository {
  final SupabaseClient _supabase = Supabase.instance.client;

  Future<List<ReviewModel>> getReviews(String storeUid) async {
    try {
      final response = await _supabase
          .from('reviews')
          .select()
          .eq('store_uid', storeUid)
          .order('created_at', ascending: false);
      return (response as List)
          .map((e) => ReviewModel.fromMap(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      return [];
    }
  }

  FutureEither<ReviewModel> addReview(ReviewModel review) async {
    try {
      final response = await _supabase
          .from('reviews')
          .insert(review.toMap())
          .select()
          .single();
      return right(ReviewModel.fromMap(response));
    } catch (e) {
      return left(Failure(e.toString()));
    }
  }

  FutureEither<void> deleteReview(String reviewId) async {
    try {
      await _supabase.from('reviews').delete().eq('id', reviewId);
      return right(null);
    } catch (e) {
      return left(Failure(e.toString()));
    }
  }
}
