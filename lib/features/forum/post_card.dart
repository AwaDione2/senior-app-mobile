import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme.dart';
import 'forum_provider.dart';

/// Shared between the general Forum and a single activity's own thread —
/// same card, same moderation badge either way.
class PostCard extends ConsumerWidget {
  const PostCard({super.key, required this.post});
  final ForumPost post;

  Future<void> _report(BuildContext context, WidgetRef ref) async {
    await ref.read(forumControllerProvider).report(post.id);
    if (context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Publication signalée')));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceMuted,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.tagBg,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(post.tag,
                    style: const TextStyle(
                        fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.primary)),
              ),
              const SizedBox(width: 8),
              Icon(_formatIcon(post.format), size: 15, color: AppColors.mutedText),
            ],
          ),
          const SizedBox(height: 8),
          Text(post.title,
              style: Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.copyWith(fontWeight: FontWeight.w700, fontSize: 16)),
          const SizedBox(height: 6),
          if (post.isPending) ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
              decoration: BoxDecoration(
                color: AppColors.pendingBg,
                borderRadius: BorderRadius.circular(999),
              ),
              child: const Text('En cours de vérification',
                  style: TextStyle(
                      fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.pendingText)),
            ),
            const SizedBox(height: 6),
            Text('${post.authorUsername} · visible après validation',
                style: Theme.of(context).textTheme.bodySmall),
          ] else
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('${post.authorUsername} · ${post.repliesCount} réponses',
                    style: Theme.of(context).textTheme.bodySmall),
                TextButton(
                  onPressed: () => _report(context, ref),
                  style: TextButton.styleFrom(
                    minimumSize: Size.zero,
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: const Text('Signaler', style: TextStyle(fontSize: 12)),
                ),
              ],
            ),
        ],
      ),
    );
  }

  IconData _formatIcon(String format) {
    switch (format) {
      case 'Photo':
        return Icons.image_outlined;
      case 'Audio':
        return Icons.mic_none_outlined;
      default:
        return Icons.article_outlined;
    }
  }
}
