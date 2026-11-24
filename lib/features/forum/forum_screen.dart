import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme.dart';
import '../../core/widgets/app_bottom_nav.dart';
import 'create_post_sheet.dart';
import 'forum_provider.dart';

/// Maquette : Ecran5-Forum.dc.html ("5 · Forum d'échange").
class ForumScreen extends ConsumerWidget {
  const ForumScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final posts = ref.watch(forumPostsProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 28, 24, 4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Forum d'échange", style: Theme.of(context).textTheme.headlineSmall),
                  const SizedBox(height: 6),
                  Text('Des expériences partagées entre pairs',
                      style: Theme.of(context).textTheme.bodyMedium),
                ],
              ),
            ),
            Expanded(
              child: posts.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (e, _) => Center(child: Text('Forum indisponible : $e')),
                data: (items) => ListView(
                  padding: const EdgeInsets.fromLTRB(24, 16, 24, 16),
                  children: [for (final p in items) _PostCard(post: p)],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 12),
              child: ElevatedButton(
                onPressed: () => showCreatePostSheet(context, ref),
                child: const Text('Partager une expérience'),
              ),
            ),
            const AppBottomNav(current: AppTab.groups),
          ],
        ),
      ),
    );
  }
}

class _PostCard extends ConsumerWidget {
  const _PostCard({required this.post});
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
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.borderStrong),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFFE6EEEC),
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
              style:
                  Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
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
