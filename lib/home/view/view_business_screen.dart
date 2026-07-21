import 'package:spazasure/home/controller/map_notifier.dart';
import 'package:spazasure/home/controller/review_notifier.dart';
import 'package:spazasure/models/review.dart';
import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ViewBusinessScreen extends ConsumerStatefulWidget {
  const ViewBusinessScreen({super.key});

  @override
  ConsumerState<ViewBusinessScreen> createState() => _ViewBusinessScreenState();
}

class _ViewBusinessScreenState extends ConsumerState<ViewBusinessScreen> {
  int _currentSelected = 1;
  double _positionX = 16.0;

  final GlobalKey _key1 = GlobalKey();
  final GlobalKey _key2 = GlobalKey();

  _selectedTab(int id) {
    _currentSelected = id;
    GlobalKey? key;
    switch (id) {
      case 1:
        key = _key1;
        break;
      case 2:
        key = _key2;
        break;
    }
    _setWidgetPositionX(key!);
    setState(() {});
  }

  _setWidgetPositionX(GlobalKey selectedKey) {
    final RenderBox renderBox =
        selectedKey.currentContext!.findRenderObject() as RenderBox;
    final widgetPosition = renderBox.localToGlobal(Offset.zero);
    _positionX = widgetPosition.dx;
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _setWidgetPositionX(_key1);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('View Business')),
      body: Padding(
        padding: const EdgeInsets.all(14.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Builder(builder: (context) {
              final bannerUrl =
                  ref.watch(selectedStoreProvider)?.bannerUrl ?? '';
              return ClipRRect(
                borderRadius: BorderRadius.circular(8.0),
                child: bannerUrl.isNotEmpty
                    ? Image.network(
                        bannerUrl,
                        height: 220,
                        width: double.infinity,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(
                          height: 220,
                          width: double.infinity,
                          color: const Color(0xFFF0F0F0),
                          child: const Icon(Icons.storefront_outlined,
                              size: 48, color: Colors.grey),
                        ),
                      )
                    : Container(
                        height: 220,
                        width: double.infinity,
                        color: const Color(0xFFF0F0F0),
                        child: const Icon(Icons.storefront_outlined,
                            size: 48, color: Colors.grey),
                      ),
              );
            }),
            const SizedBox(height: 15.0),
            Stack(
              children: [
                Container(
                  margin: const EdgeInsets.only(left: 16.0, bottom: 10.0),
                  child: Row(
                    children: [
                      InkWell(
                        key: _key1,
                        onTap: () => _selectedTab(1),
                        child: Text(
                          'Personal info',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: _currentSelected == 1
                                ? Colors.black
                                : Colors.grey[600],
                          ),
                        ),
                      ),
                      const SizedBox(width: 10.0),
                      InkWell(
                        key: _key2,
                        onTap: () => _selectedTab(2),
                        child: Text(
                          'Reviews',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: _currentSelected == 2
                                ? Colors.black
                                : Colors.grey[600],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                AnimatedPositioned(
                  duration: const Duration(milliseconds: 300),
                  left: _positionX,
                  bottom: 4.0,
                  curve: Curves.fastOutSlowIn,
                  child: Container(
                    width: 30.0,
                    height: 4.0,
                    decoration: const ShapeDecoration(
                      shape: StadiumBorder(),
                      color: Colors.black,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16.0),
            Expanded(
              child: _currentSelected == 1
                  ? _buildPersonalInfoSection()
                  : _buildReviewsSection(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPersonalInfoSection() {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            ref.watch(selectedStoreProvider)?.business_name ?? '',
            style: const TextStyle(fontSize: 25, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8.0),
          Text(
            ref.watch(selectedStoreProvider)?.business_reg_no ?? '',
            style: const TextStyle(
                fontSize: 22, fontWeight: FontWeight.w700, color: Colors.black),
          ),
          const SizedBox(height: 8.0),
          const Text("verified",
              style: TextStyle(
                  fontSize: 18, fontWeight: FontWeight.w700, color: Colors.grey)),
          const SizedBox(height: 8.0),
          const Divider(thickness: 4),
          const SizedBox(height: 8.0),
          Row(children: [
            const Icon(Icons.person, color: Colors.black),
            const SizedBox(width: 8.0),
            Text(ref.watch(selectedStoreProvider)?.owner_name ?? '',
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
          ]),
          const SizedBox(height: 14.0),
          Row(children: [
            const Icon(Icons.email, color: Colors.black),
            const SizedBox(width: 8.0),
            Text(ref.watch(selectedStoreProvider)?.business_email ?? '',
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
          ]),
          const SizedBox(height: 14.0),
          Row(children: [
            const Icon(Icons.phone, color: Colors.black),
            const SizedBox(width: 8.0),
            Text(ref.watch(selectedStoreProvider)?.business_phone_no ?? '',
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
          ]),
          const SizedBox(height: 14.0),
          Row(children: [
            const Icon(Icons.location_city, color: Colors.black),
            const SizedBox(width: 8.0),
            Text(ref.watch(selectedStoreProvider)?.business_address ?? '',
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
          ]),
        ],
      ),
    );
  }

  Widget _buildReviewsSection() {
    final storeUid = ref.watch(selectedStoreProvider)?.uid ?? '';
    if (storeUid.isEmpty) {
      return const Center(child: Text('No store selected.'));
    }
    return _ReviewsSection(storeUid: storeUid);
  }
}

// â”€â”€ Reviews section â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
class _ReviewsSection extends ConsumerStatefulWidget {
  final String storeUid;
  const _ReviewsSection({required this.storeUid});

  @override
  ConsumerState<_ReviewsSection> createState() => _ReviewsSectionState();
}

class _ReviewsSectionState extends ConsumerState<_ReviewsSection> {
  final _commentController = TextEditingController();
  int _selectedRating = 0;
  bool _submitting = false;

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_selectedRating == 0) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Please select a rating')));
      return;
    }
    if (_commentController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please write a comment')));
      return;
    }
    setState(() => _submitting = true);
    final ok = await ref.read(reviewNotifierProvider.notifier).submitReview(
          storeUid: widget.storeUid,
          rating: _selectedRating,
          comment: _commentController.text.trim(),
        );
    if (mounted) {
      setState(() {
        _submitting = false;
        if (ok) {
          _selectedRating = 0;
          _commentController.clear();
        }
      });
    }
  }

  void _openReviewSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => Padding(
        padding: EdgeInsets.only(
          left: 16,
          right: 16,
          top: 20,
          bottom: MediaQuery.of(context).viewInsets.bottom + 24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // drag handle
            Center(
              child: Container(
                width: 40, height: 4,
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const Text('Leave a review',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
            const SizedBox(height: 12),
            // Star rating
            StatefulBuilder(
              builder: (ctx, setLocal) => Row(
                children: List.generate(5, (i) {
                  final star = i + 1;
                  return GestureDetector(
                    onTap: () {
                      setLocal(() => _selectedRating = star);
                      setState(() {});
                    },
                    child: Icon(
                      star <= _selectedRating ? Icons.star : Icons.star_border,
                      color: Colors.amber,
                      size: 34,
                    ),
                  );
                }),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _commentController,
              maxLines: 4,
              autofocus: true,
              decoration: InputDecoration(
                hintText: 'Write your commentâ€¦',
                filled: true,
                fillColor: const Color(0xFFF0F0F0),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: MaterialButton(
                color: Colors.black,
                padding: const EdgeInsets.symmetric(vertical: 14),
                onPressed: _submitting
                    ? null
                    : () async {
                        await _submit();
                        if (mounted) Navigator.pop(context);
                      },
                child: _submitting
                    ? const SizedBox(
                        height: 18, width: 18,
                        child: CircularProgressIndicator(
                            color: Colors.white, strokeWidth: 2))
                    : const Text('Submit Review',
                        style: TextStyle(color: Colors.white)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final reviewsAsync = ref.watch(reviewsProvider(widget.storeUid));
    final currentUserId = Supabase.instance.client.auth.currentUser?.id;

    return Stack(
      children: [
        // â”€â”€ Reviews list â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
        reviewsAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text('Error: $e')),
          data: (reviews) => reviews.isEmpty
              ? const Center(
                  child: Text('No reviews yet. Be the first!',
                      style: TextStyle(color: Colors.grey, fontSize: 15)))
              : ListView.separated(
                  padding: const EdgeInsets.only(bottom: 80),
                  itemCount: reviews.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (ctx, i) => ReviewCard(
                    review: reviews[i],
                    currentUserId: currentUserId,
                    storeUid: widget.storeUid,
                  ),
                ),
        ),

        // â”€â”€ Write a review button â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
        Positioned(
          bottom: 12,
          left: 0,
          right: 0,
          child: Center(
            child: ElevatedButton.icon(
              onPressed: _openReviewSheet,
              icon: const Icon(Icons.rate_review_outlined, size: 18),
              label: const Text('Write a Review'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.black,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                    horizontal: 24, vertical: 12),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30)),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// â”€â”€ Single review card â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
class ReviewCard extends ConsumerWidget {
  final ReviewModel review;
  final String? currentUserId;
  final String storeUid;

  const ReviewCard({
    super.key,
    required this.review,
    required this.currentUserId,
    required this.storeUid,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isOwner = currentUserId == review.userUid;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            backgroundColor: Colors.grey[300],
            child: Text(
              review.userName.isNotEmpty
                  ? review.userName[0].toUpperCase()
                  : '?',
              style: const TextStyle(
                  fontWeight: FontWeight.bold, color: Colors.black87),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(review.userName,
                        style: const TextStyle(fontWeight: FontWeight.w700)),
                    if (isOwner)
                      GestureDetector(
                        onTap: () async {
                          await ref
                              .read(reviewNotifierProvider.notifier)
                              .deleteReview(
                                reviewId: review.id,
                                storeUid: storeUid,
                              );
                        },
                        child: const Icon(Icons.delete_outline,
                            size: 18, color: Colors.grey),
                      ),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  children: List.generate(
                    5,
                    (i) => Icon(
                      i < review.rating ? Icons.star : Icons.star_border,
                      color: Colors.amber,
                      size: 16,
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Text(review.comment,
                    style: const TextStyle(fontSize: 14, color: Colors.black87)),
                const SizedBox(height: 4),
                Text(
                  '${review.createdAt.day}/${review.createdAt.month}/${review.createdAt.year}',
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
