import 'package:spazasure/home/controller/chatbot_notifier.dart';
import 'package:spazasure/models/user_activity.dart';
import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

class MyQueriesScreen extends ConsumerWidget {
  const MyQueriesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final activityAsync = ref.watch(myActivityProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'My Queries',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
      ),
      backgroundColor: Colors.grey[100],
      body: activityAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, size: 48, color: Colors.red),
              const SizedBox(height: 12),
              Text('Could not load queries',
                  style: TextStyle(color: Colors.grey[600])),
              const SizedBox(height: 8),
              TextButton(
                onPressed: () => ref.invalidate(myActivityProvider),
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
        data: (items) {
          if (items.isEmpty) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.inbox_outlined,
                      size: 64, color: Colors.grey[400]),
                  const SizedBox(height: 16),
                  Text(
                    'Nothing submitted yet',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey[600],
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Lodge a complaint or report a store to see progress here',
                    style: TextStyle(fontSize: 13, color: Colors.grey[400]),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () async => ref.invalidate(myActivityProvider),
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
              itemCount: items.length + 1, // +1 for header
              separatorBuilder: (_, i) =>
                  i == 0 ? const SizedBox(height: 12) : const SizedBox(height: 10),
              itemBuilder: (context, index) {
                if (index == 0) return _ReviewBanner();
                return _ActivityCard(item: items[index - 1]);
              },
            ),
          );
        },
      ),
    );
  }
}

class _ReviewBanner extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 16),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.blue.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.blue.shade100),
      ),
      child: Row(
        children: [
          Icon(Icons.verified_user_outlined,
              size: 20, color: Colors.blue.shade700),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'All reports and complaints are reviewed by our team within 24â€“48 hours. '
              'We take every submission seriously.',
              style: TextStyle(
                  fontSize: 12,
                  color: Colors.blue.shade700,
                  height: 1.5),
            ),
          ),
        ],
      ),
    );
  }
}

class _ActivityCard extends StatelessWidget {
  final UserActivity item;
  const _ActivityCard({required this.item});

  String _formatDate(DateTime dt) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    return '${dt.day} ${months[dt.month - 1]} ${dt.year}';
  }

  @override
  Widget build(BuildContext context) {
    final status = _queryStatusFrom(item.progress);
    final isReport = item.type == ActivityType.storeReport;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                // Type pill
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: isReport
                        ? Colors.red.withValues(alpha: 0.1)
                        : Colors.blueGrey.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        isReport
                            ? Icons.store_outlined
                            : Icons.chat_bubble_outline,
                        size: 11,
                        color: isReport ? Colors.red[700] : Colors.blueGrey[700],
                      ),
                      const SizedBox(width: 4),
                      Text(
                        isReport ? 'Store report' : 'Complaint',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: isReport
                              ? Colors.red[700]
                              : Colors.blueGrey[700],
                        ),
                      ),
                    ],
                  ),
                ),
                const Spacer(),
                _StatusBadge(status: status),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              status.description,
              style: TextStyle(fontSize: 11, color: status.color, height: 1.4),
            ),
            const SizedBox(height: 8),
            const Divider(height: 1),
            const SizedBox(height: 10),
            Text(
              item.title.isEmpty
                  ? (isReport ? 'Store report' : 'Complaint')
                  : item.title,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            if (item.description != null &&
                item.description!.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(
                item.description!,
                style: TextStyle(fontSize: 13, color: Colors.grey[700]),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
            if (item.location != null && item.location!.isNotEmpty) ...[
              const SizedBox(height: 6),
              Row(
                children: [
                  Icon(Icons.location_on_outlined,
                      size: 13, color: Colors.grey[500]),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      item.location!,
                      style:
                          TextStyle(fontSize: 12, color: Colors.grey[500]),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                if (!isReport && item.followUp != null) ...[
                  Row(
                    children: [
                      Icon(Icons.loop, size: 12, color: Colors.grey[400]),
                      const SizedBox(width: 4),
                      Text(
                        'Follow-up: ${item.followUp!.isEmpty ? 'N/A' : item.followUp}',
                        style: TextStyle(
                            fontSize: 11, color: Colors.grey[500]),
                      ),
                    ],
                  ),
                ] else
                  const SizedBox.shrink(),
                if (item.createdAt != null)
                  Text(
                    _formatDate(item.createdAt!),
                    style: TextStyle(fontSize: 11, color: Colors.grey[400]),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final _QueryStatus status;
  const _StatusBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: status.color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: status.color.withValues(alpha: 0.4)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              color: status.color,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 5),
          Text(
            status.label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: status.color,
            ),
          ),
        ],
      ),
    );
  }
}

enum _QueryStatus { pending, underReview, reviewed, resolved }

_QueryStatus _queryStatusFrom(String raw) {
  switch (raw.toLowerCase().trim()) {
    case 'under_review':
    case 'under review':
      return _QueryStatus.underReview;
    case 'reviewed':
      return _QueryStatus.reviewed;
    case 'resolved':
      return _QueryStatus.resolved;
    default:
      return _QueryStatus.pending;
  }
}

extension _QueryStatusX on _QueryStatus {
  String get label {
    switch (this) {
      case _QueryStatus.pending:
        return 'Submitted';
      case _QueryStatus.underReview:
        return 'Under Review';
      case _QueryStatus.reviewed:
        return 'Reviewed';
      case _QueryStatus.resolved:
        return 'Resolved';
    }
  }

  String get description {
    switch (this) {
      case _QueryStatus.pending:
        return 'We\'ve received your submission and it\'s in the queue for review.';
      case _QueryStatus.underReview:
        return 'Our team is actively investigating this. We\'ll update you soon.';
      case _QueryStatus.reviewed:
        return 'Your submission has been reviewed. Action is being taken.';
      case _QueryStatus.resolved:
        return 'This has been resolved. Thank you for helping keep stores accountable.';
    }
  }

  Color get color {
    switch (this) {
      case _QueryStatus.pending:
        return Colors.grey;
      case _QueryStatus.underReview:
        return Colors.orange;
      case _QueryStatus.reviewed:
        return Colors.blue;
      case _QueryStatus.resolved:
        return Colors.green;
    }
  }
}
