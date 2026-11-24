import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme.dart';
import '../../core/widgets/app_bottom_nav.dart';
import 'create_post_sheet.dart';
import 'forum_provider.dart';
import 'post_card.dart';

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
                  children: [for (final p in items) PostCard(post: p)],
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
