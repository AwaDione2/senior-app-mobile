import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme.dart';
import '../forum/create_post_sheet.dart';
import '../forum/forum_provider.dart';
import '../forum/post_card.dart';
import 'activities_provider.dart';

/// The "espace par activité" from the owner's "comme des groupes WhatsApp"
/// idea — a dedicated, moderated thread per activity instead of a live,
/// unreviewed group chat (which would reopen the scam risk the Forum's
/// pre-publication review was built to close off). Reached after joining
/// an activity, from Accueil or Activités.
class ActivityThreadScreen extends ConsumerWidget {
  const ActivityThreadScreen({super.key, required this.activity});
  final GroupActivity activity;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final posts = ref.watch(activityPostsProvider(activity.id));

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 4),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    onPressed: () => context.pop(),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(activity.title, style: Theme.of(context).textTheme.headlineSmall),
                  const SizedBox(height: 4),
                  Text(
                    activity.coach != null ? '${activity.when} · ${activity.coach}' : activity.when,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            Expanded(
              child: posts.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (e, _) => Center(child: Text('Discussion indisponible : $e')),
                data: (items) => items.isEmpty
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Text(
                            "Personne n'a encore partagé ici — soyez le premier.",
                            style: Theme.of(context).textTheme.bodySmall,
                            textAlign: TextAlign.center,
                          ),
                        ),
                      )
                    : ListView(
                        padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
                        children: [for (final p in items) PostCard(post: p)],
                      ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
              child: ElevatedButton(
                onPressed: () => showCreatePostSheet(
                  context,
                  ref,
                  activityId: activity.id,
                  activityTag: activity.tag,
                ),
                child: const Text('Partager quelque chose'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
