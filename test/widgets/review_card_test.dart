import 'package:spazasure/home/view/view_business_screen.dart';
import 'package:spazasure/models/review.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

// Helper â€” wraps any widget with the minimum needed to render Material + Riverpod
Widget _wrap(Widget child) => ProviderScope(
      child: MaterialApp(home: Scaffold(body: child)),
    );

final _baseReview = ReviewModel(
  id: 'r1',
  storeUid: 'store1',
  userUid: 'user1',
  userName: 'Alice',
  rating: 4,
  comment: 'Great store!',
  createdAt: DateTime(2024, 6, 15),
);

void main() {
  group('ReviewCard', () {
    testWidgets('renders reviewer name and comment', (tester) async {
      await tester.pumpWidget(_wrap(ReviewCard(
        review: _baseReview,
        currentUserId: 'someone_else',
        storeUid: 'store1',
      )));

      expect(find.text('Alice'), findsOneWidget);
      expect(find.text('Great store!'), findsOneWidget);
    });

    testWidgets('renders formatted date', (tester) async {
      await tester.pumpWidget(_wrap(ReviewCard(
        review: _baseReview,
        currentUserId: null,
        storeUid: 'store1',
      )));

      expect(find.text('15/6/2024'), findsOneWidget);
    });

    testWidgets('shows first letter of username as avatar', (tester) async {
      await tester.pumpWidget(_wrap(ReviewCard(
        review: _baseReview,
        currentUserId: null,
        storeUid: 'store1',
      )));

      expect(find.text('A'), findsOneWidget);
    });

    testWidgets('shows ? avatar when username is empty', (tester) async {
      final review = ReviewModel(
        id: 'r2',
        storeUid: 'store1',
        userUid: 'user2',
        userName: '',
        rating: 3,
        comment: 'Okay',
        createdAt: DateTime(2024, 1, 1),
      );

      await tester.pumpWidget(_wrap(ReviewCard(
        review: review,
        currentUserId: null,
        storeUid: 'store1',
      )));

      expect(find.text('?'), findsOneWidget);
    });

    testWidgets('shows delete icon when current user owns the review',
        (tester) async {
      await tester.pumpWidget(_wrap(ReviewCard(
        review: _baseReview,
        currentUserId: 'user1', // matches review.userUid
        storeUid: 'store1',
      )));

      expect(find.byIcon(Icons.delete_outline), findsOneWidget);
    });

    testWidgets('hides delete icon when current user does not own the review',
        (tester) async {
      await tester.pumpWidget(_wrap(ReviewCard(
        review: _baseReview,
        currentUserId: 'someone_else',
        storeUid: 'store1',
      )));

      expect(find.byIcon(Icons.delete_outline), findsNothing);
    });

    testWidgets('hides delete icon when not signed in (null userId)',
        (tester) async {
      await tester.pumpWidget(_wrap(ReviewCard(
        review: _baseReview,
        currentUserId: null,
        storeUid: 'store1',
      )));

      expect(find.byIcon(Icons.delete_outline), findsNothing);
    });

    testWidgets('renders correct number of filled stars for rating 4',
        (tester) async {
      await tester.pumpWidget(_wrap(ReviewCard(
        review: _baseReview, // rating = 4
        currentUserId: null,
        storeUid: 'store1',
      )));

      expect(find.byIcon(Icons.star), findsNWidgets(4));
      expect(find.byIcon(Icons.star_border), findsNWidgets(1));
    });

    testWidgets('renders 5 filled stars for rating 5', (tester) async {
      final review = _baseReview;
      final fiveStar = ReviewModel(
        id: review.id,
        storeUid: review.storeUid,
        userUid: review.userUid,
        userName: review.userName,
        rating: 5,
        comment: review.comment,
        createdAt: review.createdAt,
      );

      await tester.pumpWidget(_wrap(ReviewCard(
        review: fiveStar,
        currentUserId: null,
        storeUid: 'store1',
      )));

      expect(find.byIcon(Icons.star), findsNWidgets(5));
      expect(find.byIcon(Icons.star_border), findsNothing);
    });
  });
}
